#!/usr/bin/env python3
"""Gera a versão pública (index.html + curso.json) a partir do app de estudo.

Uso:
    python3 ferramentas/publicar.py FONTE.html AJUSTES.json [PASTA_SAIDA]

FONTE.html   o app completo, com os blocos <script type="application/json"
             id="curso"> e id="fases"> embutidos.
AJUSTES.json ajustes da versão pública (fica fora do repositório):
  "curso":   campos do curso trocados direto (id, curso, rodape...)
  "grupos":  prefixo do grupo de um tópico -> nome público do grupo
             (também troca os "niveis" da Carreira por fase)
  "topicos": título original de um tópico -> título público
  "textos":  pares [antigo, novo] trocados no HTML inteiro
  "proibidos": termos que não podem sobrar na saída (sem diferenciar
             maiúsculas); títulos e grupos originais trocados entram
             sozinhos, com maiúsculas exatas

O script também tira o manifesto de permissões do app instalado e esconde o
assistente quando a página roda fora do Claude (no GitHub Pages ele não tem
IA à disposição). Se algum termo proibido sobrar, nada é gravado.
"""
import json
import re
import sys
from pathlib import Path


def bloco(html, ident):
    m = re.search(r'(<script type="application/json" id="%s">)(.*?)(</script>)' % ident, html, re.S)
    if not m:
        sys.exit(f"bloco JSON id={ident} não encontrado")
    return m


def dump(obj):
    # mesmo formato do app: compacto, sem escapar acentos, e "</" protegido
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":")).replace("</", "\\u003c/").replace("<", "\\u003c")


def grupo_publico(lv, grupos):
    for pref, novo in grupos.items():
        if lv == pref or lv.startswith(pref + " "):
            return novo
    return lv


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    fonte, ajustes = Path(sys.argv[1]), Path(sys.argv[2])
    saida = Path(sys.argv[3]) if len(sys.argv) > 3 else Path(__file__).resolve().parent.parent
    html = fonte.read_text(encoding="utf-8")
    aj = json.loads(ajustes.read_text(encoding="utf-8"))
    grupos, titulos = aj.get("grupos", {}), aj.get("topicos", {})
    proibidos = list(aj.get("proibidos", []))
    originais = []  # títulos e grupos originais: conferidos com maiúsculas exatas

    # curso
    m = bloco(html, "curso")
    curso = json.loads(m.group(2))
    id_original = curso.get("id")
    curso.update(aj.get("curso", {}))
    faltam = []
    for t in curso.get("topicos", []):
        if t["t"] in titulos:
            if titulos[t["t"]] != t["t"]:
                originais.append(t["t"])
            t["t"] = titulos[t["t"]]
        elif titulos:
            faltam.append(t["t"])
        novo = grupo_publico(t.get("lv", ""), grupos)
        if novo != t.get("lv"):
            originais.append(t["lv"])
        t["lv"] = novo
    if faltam:
        sys.exit("tópicos sem título público em AJUSTES.json:\n  " + "\n  ".join(faltam))
    html = html[: m.start(2)] + dump(curso) + html[m.end(2):]

    # fases (Carreira por fase aponta para os grupos de tópicos)
    if 'id="fases"' in html:
        m = bloco(html, "fases")
        fases = json.loads(m.group(2))
        for c in fases.get("carreira", []):
            c["niveis"] = [grupos.get(n, n) for n in c.get("niveis", [])]
        html = html[: m.start(2)] + dump(fases) + html[m.end(2):]

    # chave do progresso salvo: o id público ganha a chave antiga do app
    if id_original and id_original != curso["id"]:
        html = html.replace(f"k.id==='{id_original}'", f"k.id==='{curso['id']}'")

    for antigo, novo in aj.get("textos", []):
        html = html.replace(antigo, novo)

    # manifesto de permissões só serve no app instalado
    html = re.sub(r'<script type="application/json" id="claude-artifacts-manifest">.*?</script>\n?', "", html, flags=re.S)

    # assistente: sem o Claude (GitHub Pages), some com elegância
    web = ('<script>if(!window.claude&&!window.trilhaNativo)document.documentElement.classList.add("web")</script>\n'
           '<style>html.web #iaFab,html.web #iaB,html.web #ia{display:none!important}</style>\n')
    html = html.replace("</head>", web + "</head>", 1)

    baixo = html.lower()
    sobrou = sorted({p for p in proibidos if p and p.lower() in baixo} | {p for p in originais if p in html})
    if sobrou:
        sys.exit("termos proibidos na saída, nada foi gravado:\n  " + "\n  ".join(sobrou))

    saida.mkdir(parents=True, exist_ok=True)
    (saida / "index.html").write_text(html, encoding="utf-8")
    (saida / "curso.json").write_text(json.dumps(curso, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"ok: {saida/'index.html'} ({len(html)//1024} KB), {len(curso['desafios'])} desafios, {len(curso.get('topicos', []))} tópicos")


if __name__ == "__main__":
    main()
