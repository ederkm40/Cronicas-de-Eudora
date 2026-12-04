#!/usr/bin/env bash
# Prepara o protótipo de áudio:
#  1) baixa o Godot Sound Manager num commit fixo para addons/sound_manager (licença MIT);
#  2) copia o SoundBank atual do jogo (scripts/sound_bank.gd) para a comparação usar
#     exatamente os mesmos sons, sem duplicar o código no repositório.
#   Fonte oficial: https://github.com/nathanhoad/godot_sound_manager
#   Commit testado: 1c04158 (29/03/2026), versão 2.6.2
set -euo pipefail
cd "$(dirname "$0")"
cp ../../scripts/sound_bank.gd sound_bank.gd
REPO="https://github.com/nathanhoad/godot_sound_manager"
COMMIT="1c041582db806a0d0edad77111d1fb7a009346ef"
if [ -f addons/sound_manager/plugin.cfg ] && [ -f addons/.commit ] && [ "$(cat addons/.commit)" = "$COMMIT" ]; then
  echo "Sound Manager já preparado ($COMMIT)."
  exit 0
fi
TMP="$(mktemp -d)"
git clone --quiet --filter=blob:none "$REPO" "$TMP/sm"
git -C "$TMP/sm" checkout --quiet "$COMMIT"
rm -rf addons
mkdir -p addons
cp -r "$TMP/sm/addons/sound_manager" addons/sound_manager
# A versão em C# exige o Godot .NET (que não exporta para a Web); só a versão GDScript é usada.
rm -f addons/sound_manager/SoundManager.cs addons/sound_manager/SoundManager.cs.uid
echo "$COMMIT" > addons/.commit
rm -rf "$TMP"
echo "Sound Manager preparado em addons/sound_manager ($COMMIT)."
