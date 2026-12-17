#!/bin/bash
# Compila o app para o Simulador do iPhone, sem assinatura (para conferir se compila).
set -euo pipefail
ios="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
xcodebuild -project "$ios/TrilhaADS.xcodeproj" -scheme TrilhaADS \
    -destination 'generic/platform=iOS Simulator' -derivedDataPath "$ios/.build/sim" \
    -quiet build CODE_SIGNING_ALLOWED=NO
printf 'App do simulador: %s\n' "$ios/.build/sim/Build/Products/Debug-iphonesimulator/TrilhaADS.app"
