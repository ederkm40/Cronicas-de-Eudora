# 0.11-alpha: medições de desempenho

Cena de estresse (`scenes/benchmark.tscn`), com as regras de `docs/versoes/0.11-alpha/RELATORIO.md` (seção "Bloco B").

**Cenário:**

- Necromante na Necrópole, semente fixa;
- horda de 240 inimigos, chefe imortal, cerca de 20 lacaios;
- 3 janelas de 10 s depois de 5 s de aquecimento.

**Ambiente:** todas as medições daqui foram feitas na sessão do Claude Code, numa máquina **sem placa de vídeo** (renderização por software). Servem para comparar versões no mesmo ambiente, não para prever o desempenho num celular físico. **Celular físico não foi validado.**

## Arquivos

| Pasta | O que é |
|---|---|
| `local/` | executável de desenvolvimento (build "debug"), Mesa llvmpipe, `opengl3`, xvfb; commit com o áudio da 0.11 (`tools/desempenho/medir_local.sh`) |
| `web/` | QA exportado (build "release") no Chrome com SwiftShader (WebGL 2), sob xvfb; medido **antes** do bloco de áudio (commit `0c0db861`); um JSON por perfil. Capturas da cena em `../capturas/desempenho_web_<perfil>.png` |
| `linha_de_base.json` | linha de base do **CI** (Mesa llvmpipe no GitHub Actions), tirada do log do workflow 47472929509 (commit `50f4883`) |

## Resultados

### Executável de desenvolvimento (local, com áudio)

Todas as medições foram estáveis, com horda de 240.

| Perfil | Janela | FPS médio | 1% mais lentos | P95 | P99 | Draw calls | Objetos | CV |
|---|---|---|---|---|---|---|---|---|
| computador | 1366×768 | 28,8 | 19,9 | 45,2 ms | 48,8 ms | 99 | 420 | 5,2% |
| celular-retrato | 412×915 | 45,5 | 28,3 | 28,1 ms | 32,8 ms | 105 | 426 | 3,2% |
| celular-paisagem | 915×412 | 41,8 | 26,1 | 31,8 ms | 35,8 ms | 101 | 421 | 2,3% |

### Navegador (QA exportado, Chrome, antes do áudio)

Todas as medições foram estáveis, com horda de 240 e 0 erros no console.

| Perfil | Janela real | FPS médio | P95 | Draw calls |
|---|---|---|---|---|
| computador | 1366×768 | 24,1 | 50,5 ms | 98 |
| celular-retrato | 1081×2401 (412×915 a DPR 2,625) | 14,8 | 77,2 ms | 103 |
| celular-paisagem | 2401×1081 | 14,7 | 78,6 ms | 100 |

Nos perfis de celular, o navegador desenha 6,6 vezes mais pixels que no computador. Na renderização por software, esse é o custo dominante.

### CI (GitHub Actions): linha de base

Fonte: workflow 47472929509, commit `50f4883`, QA exportado, Chrome com WebGL 2 em Mesa llvmpipe (ANGLE). Todas as medições foram estáveis, com horda de 240.

| Perfil | Janela real | FPS médio | 1% mais lentos | P95 | Draw calls | CV |
|---|---|---|---|---|---|---|
| computador | 1366×768 | 19,3 | 14,8 | 59,8 ms | 99 | 1,1% |
| celular-retrato | 1081×2401 | 11,5 | 6,8 | 96,8 ms | 104 | 2,0% |
| celular-paisagem | 2401×1081 | 11,3 | 9,0 | 100,6 ms | 100 | 1,4% |

**Variação entre máquinas do CI:** na primeira rodada do PR (workflow 47470467743), o perfil computador deu **24,8 FPS**; na rodada da linha de base, **19,3 FPS** (−22%). Cada rodada era estável, mas a máquina do GitHub muda de uma rodada para outra. Por isso:

- o aviso por tempo é dado a partir de 25% de piora, e a falha só a partir de 50%;
- draw calls e objetos, que não dependem da máquina, são os limites mais justos (+10% e +25%).

Se aparecerem avisos de tempo sem mudança no código, rode de novo antes de concluir algo.

## O áudio custou desempenho?

**Não, dentro do que dá para medir aqui.** Primeiro, uma medição local feita antes do áudio, comparada com a medição com áudio pelo próprio comparador:

- draw calls: +2% (sem aviso);
- objetos: +8% (sem aviso);
- tempo de quadro: só **1 aviso**, o P95 do celular-paisagem (+33%).

Depois, o commit **sem** o áudio (`0c0db861`) foi medido de novo, na mesma hora e na mesma máquina:

| Celular-paisagem | FPS | P95 | Objetos |
|---|---|---|---|
| sem áudio, medição antiga | 51,8 | 23,9 ms | 391 |
| sem áudio, medido de novo (2×) | 40,3 / 37,9 | 31,9 / 33,7 ms | 422 / 422 |
| com áudio (3×) | 41,8 / 37,5 / 40,5 | 31,8 / 34,0 / 33,0 ms | 421 / 421 / 422 |

**Conclusão:**

- A diferença vinha da medição antiga, não do áudio. A medição antiga é de outro momento da máquina e de uma versão anterior da cena, que ainda não esperava a música ficar pronta. A causa exata não foi isolada.
- O áudio da partida roda na thread de áudio do motor. A geração da música termina antes da medição começar.

É por isso que o comparador **só avisa, nunca reprova,** por tempo quando o ambiente pode ter mudado. As falhas por tempo valem só entre medições estáveis no mesmo ambiente, que é o caso do CI contra a linha de base do CI.
