#!/usr/bin/env bash
# Prova isolada do godot-debug-menu (0.11-alpha). Monta, FORA do repositório, uma cópia do jogo
# (o commit atual, via git archive) com o addon num commit fixo e o autoload "DebugMenu" ligado.
# O jogo do repositório não muda: nada é instalado em addons/ nem no project.godot dele.
#   Fonte oficial: https://github.com/godot-extended-libraries/godot-debug-menu
#   Commit testado: ff12461 (19/11/2025), plugin.cfg versão 1.2.0, licença MIT
#
# Uso: bash prototipos/debug_menu/preparar.sh [pasta-de-saída]   (padrão: /tmp/eudora-debug-menu)
set -euo pipefail
REPO="https://github.com/godot-extended-libraries/godot-debug-menu"
COMMIT="ff124615a7da981722b3927343b9965a6a156718"
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
SAIDA="${1:-/tmp/eudora-debug-menu}"
rm -rf "$SAIDA"
mkdir -p "$SAIDA"
git -C "$RAIZ" archive HEAD | tar -x -C "$SAIDA"
TMP="$(mktemp -d)"
git clone --quiet --filter=blob:none "$REPO" "$TMP/dm"
git -C "$TMP/dm" checkout --quiet "$COMMIT"
mkdir -p "$SAIDA/addons"
cp -r "$TMP/dm/addons/debug_menu" "$SAIDA/addons/debug_menu"
echo "$COMMIT" > "$SAIDA/addons/.commit"
rm -rf "$TMP"
# O que o plugin.gd faria no editor: o autoload DebugMenu (a ação F3 é criada pelo próprio addon).
python3 - "$SAIDA/project.godot" <<'PY'
import sys
caminho = sys.argv[1]
texto = open(caminho, encoding="utf-8").read()
linha = 'DebugMenu="*res://addons/debug_menu/debug_menu.tscn"\n'
if "[autoload]" in texto:
    texto = texto.replace("[autoload]\n", "[autoload]\n\n" + linha, 1)
else:
    texto += "\n[autoload]\n\n" + linha
open(caminho, "w", encoding="utf-8").write(texto)
PY
echo "Cópia do jogo com o godot-debug-menu ($COMMIT) em $SAIDA"
