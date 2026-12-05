#!/usr/bin/env bash
# Mede o desempenho localmente com a cena de estresse (scenes/benchmark.tscn), nos 3 formatos
# de tela dos testes de navegador, e grava um JSON por formato em <saida>/<perfil>.json.
#
# Uso: GODOT=<executável> bash tools/desempenho/medir_local.sh [saida] [segundos_por_janela]
# Precisa de uma tela (xvfb-run é usado se existir) e do renderizador de compatibilidade
# (opengl3). O resultado é do executável de desenvolvimento (build "debug"), não do jogo
# exportado no navegador: serve para comparar mudanças na mesma máquina, não com o CI.
set -euo pipefail
GODOT="${GODOT:?defina GODOT com o caminho do executável do Godot 4.7.2}"
SAIDA="${1:-/tmp/eudora-desempenho}"
SEGUNDOS="${2:-10}"
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
mkdir -p "$SAIDA"
TELA=()
if command -v xvfb-run >/dev/null 2>&1; then TELA=(xvfb-run -a -s "-screen 0 1920x1080x24"); fi
for perfil in "computador 1366x768" "celular-retrato 412x915" "celular-paisagem 915x412"; do
  set -- $perfil
  echo "== $1 ($2)"
  "${TELA[@]}" "$GODOT" --path "$RAIZ" --rendering-driver opengl3 --resolution "$2" \
    res://scenes/benchmark.tscn -- --sair-ao-fim --segundos="$SEGUNDOS" 2>&1 \
    | grep '^BENCHMARK_RESULTADO ' | sed 's/^BENCHMARK_RESULTADO //' > "$SAIDA/$1.json"
  python3 -c "import json,sys; r=json.load(open(sys.argv[1]))['resultado']; print('   fps %.1f | quadro p95 %.1f ms | draw calls %d | estável %s' % (r['fps_medio'], r['quadro_ms_p95'], r['draw_calls_mediana'], r['estavel']))" "$SAIDA/$1.json"
done
echo "Resultados em $SAIDA"
