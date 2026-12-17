#!/bin/bash
# Instala o app Trilha ADS no iPhone, pelo cabo ou pelo Wi-Fi (mesmo esquema do life-platform).
# Com a conta grátis da Apple o app vale 7 dias; rodar de novo renova o prazo
# (o progresso fica no iPhone e na pasta do iCloud Drive, não se perde).
#
# Precisa do Xcode com uma conta Apple em Ajustes › Contas e do iPhone pareado
# (Window › Devices and Simulators; marque "Connect via network" para não precisar de cabo).
# No iPhone, na primeira vez: Ajustes › Geral › VPN e Gerenciamento de Dispositivos › confiar no seu e-mail.
#
# Uso: ios/instalar-iphone.sh
# Variáveis opcionais: TRILHA_TEAM (time de assinatura), TRILHA_BUNDLE_ID, TRILHA_DEVICE (id do iPhone).
set -euo pipefail

ios="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
bundle_id="${TRILHA_BUNDLE_ID:-app.trilhaads.pessoal}"

team="${TRILHA_TEAM:-}"
if [[ -z "$team" ]]; then
    team="$(security find-certificate -a -c "Apple Development" -p 2>/dev/null \
        | openssl x509 -noout -subject 2>/dev/null | sed -n 's/.*OU *= *\([A-Z0-9]\{10\}\).*/\1/p' | head -n 1)"
fi
[[ -n "$team" ]] || { echo "Nenhuma conta Apple no Xcode (Xcode › Ajustes › Contas)." >&2; exit 1; }

device="${TRILHA_DEVICE:-}"
if [[ -z "$device" ]]; then
    list="$(mktemp)"
    xcrun devicectl list devices --json-output "$list" >/dev/null
    device="$(/usr/bin/python3 -c '
import json, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    props = d.get("hardwareProperties", {})
    conn = d.get("connectionProperties", {})
    if props.get("platform") == "iOS" and props.get("deviceType") == "iPhone" \
            and props.get("reality") == "physical" \
            and conn.get("pairingState") == "paired" and conn.get("tunnelState") != "unavailable":
        print(props.get("udid") or d["identifier"]); break
' "$list")"
    rm -f "$list"
fi
[[ -n "$device" ]] || { echo "Nenhum iPhone pareado por perto. Desbloqueie o iPhone (mesma rede ou cabo)." >&2; exit 1; }

derived="$ios/.build/iphone"
printf "Compilando para o iPhone (time %s)...\n" "$team"
xcodebuild \
    -project "$ios/TrilhaADS.xcodeproj" \
    -scheme TrilhaADS \
    -configuration Release \
    -destination "id=$device" \
    -derivedDataPath "$derived" \
    -allowProvisioningUpdates \
    -allowProvisioningDeviceRegistration \
    -quiet \
    build \
    DEVELOPMENT_TEAM="$team" CODE_SIGN_STYLE=Automatic TRILHA_BUNDLE_ID="$bundle_id"

printf "Instalando no iPhone...\n"
xcrun devicectl device install app --device "$device" "$derived/Build/Products/Release-iphoneos/TrilhaADS.app" >/dev/null
printf "Pronto: Trilha ADS instalado no iPhone. Vale por 7 dias; rode de novo para renovar.\n"
