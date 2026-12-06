#!/usr/bin/env bash
# Mede os cenários de estresse da 0.12-alpha (scripts/benchmark/stress_scenarios.gd) e grava
# um JSON por cenário em <saida>/<cenario>.json. Depois, resuma com:
#   python3 tools/desempenho/resumir_cenarios.py <saida>
#
# Uso: GODOT=<executável> bash tools/desempenho/medir_cenarios.sh [saida] [resolução] [cenários...]
#   resolução: padrão 1366x768 (o perfil "computador"); "headless" roda sem desenhar
#   (só CPU: serve para o teste funcional, não para medir o desenho).
#   cenários: padrão todos os da suíte (normal, carga_elevada, extremo, prolongado,
#   recuperacao, lacaios_e_inimigos, efeitos_e_reacoes).
# Variáveis opcionais: JANELAS, SEGUNDOS, AQUECIMENTO (encurtam a medição; o padrão é o do cenário).
# O resultado é do executável de desenvolvimento (build "debug"), não do jogo exportado:
# serve para comparar mudanças na mesma máquina, não com o CI nem com celulares.
set -euo pipefail
GODOT="${GODOT:?defina GODOT com o caminho do executável do Godot 4.7.2}"
SAIDA="${1:-/tmp/eudora-cenarios}"
RESOLUCAO="${2:-1366x768}"
shift $(( $# > 2 ? 2 : $# ))
CENARIOS=("$@")
if [ ${#CENARIOS[@]} -eq 0 ]; then
  CENARIOS=(normal carga_elevada extremo prolongado recuperacao lacaios_e_inimigos efeitos_e_reacoes)
fi
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
mkdir -p "$SAIDA"
EXTRA=()
[ -n "${JANELAS:-}" ] && EXTRA+=("--janelas=$JANELAS")
[ -n "${SEGUNDOS:-}" ] && EXTRA+=("--segundos=$SEGUNDOS")
[ -n "${AQUECIMENTO:-}" ] && EXTRA+=("--aquecimento=$AQUECIMENTO")
if [ "$RESOLUCAO" = "headless" ]; then
  EXEC=("$GODOT" --headless --path "$RAIZ")
else
  TELA=()
  if command -v xvfb-run >/dev/null 2>&1; then TELA=(xvfb-run -a -s "-screen 0 1920x1080x24"); fi
  EXEC=("${TELA[@]}" "$GODOT" --path "$RAIZ" --audio-driver Dummy --rendering-driver opengl3 \
    --resolution "$RESOLUCAO")
fi
falhas=0
for cenario in "${CENARIOS[@]}"; do
  echo "== $cenario"
  log="$SAIDA/$cenario.log"
  "${EXEC[@]}" res://scenes/benchmark.tscn -- --sair-ao-fim --cenario="$cenario" "${EXTRA[@]}" \
    > "$log" 2>&1 || true
  if grep -q '^BENCHMARK_RESULTADO ' "$log"; then
    grep '^BENCHMARK_RESULTADO ' "$log" | sed 's/^BENCHMARK_RESULTADO //' > "$SAIDA/$cenario.json"
  else
    echo "   sem resultado (veja $log)"
    falhas=$((falhas + 1))
  fi
  if grep -E '^(SCRIPT )?ERROR' "$log" >/dev/null; then
    echo "   erros no log:"; grep -E '^(SCRIPT )?ERROR' "$log" | sort | uniq -c | head -5
    falhas=$((falhas + 1))
  fi
done
echo "Resultados em $SAIDA"
exit $(( falhas > 0 ? 1 : 0 ))
