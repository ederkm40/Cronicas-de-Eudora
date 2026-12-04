#!/usr/bin/env bash
# Baixa o ProtonScatter num commit fixo para addons/proton_scatter (licença MIT, ver LICENSE.md).
# O addon NÃO fica no repositório do jogo: é baixado só para rodar este protótipo.
#   Fonte oficial: https://github.com/HungryProton/scatter (o nome do projeto é "ProtonScatter")
#   Commit testado: 7198cc0 (27/09/2026), plugin.cfg versão 4.2.0
set -euo pipefail
cd "$(dirname "$0")"
REPO="https://github.com/HungryProton/scatter"
COMMIT="7198cc00078ebde61307578137c3f35223c6e438"
if [ -f addons/proton_scatter/plugin.cfg ] && [ -f addons/.commit ] && [ "$(cat addons/.commit)" = "$COMMIT" ]; then
  echo "ProtonScatter já preparado ($COMMIT)."
  exit 0
fi
TMP="$(mktemp -d)"
git clone --quiet --filter=blob:none "$REPO" "$TMP/scatter"
git -C "$TMP/scatter" checkout --quiet "$COMMIT"
rm -rf addons
mkdir -p addons
cp -r "$TMP/scatter/addons/proton_scatter" addons/proton_scatter
cp "$TMP/scatter/LICENSE.md" addons/proton_scatter/LICENSE_REPOSITORIO.md
# Os exemplos do addon (12 MB de modelos .glb e um .blend) não são usados pelo protótipo.
rm -rf addons/proton_scatter/demos
echo "$COMMIT" > addons/.commit
rm -rf "$TMP"
echo "ProtonScatter preparado em addons/proton_scatter ($COMMIT)."
