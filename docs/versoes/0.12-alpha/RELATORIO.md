# 0.12-alpha: Robustez técnica, otimização de desempenho e escalabilidade

| | |
|---|---|
| **Data** | 06/12/2026 |
| **Branch** | `claude/robustez-tecnica-performance-0-12` (a partir do `main` `56b0377a`) |
| **Pull Request** | [ederkm40/Cronicas-de-Eudora#42](https://github.com/ederkm40/Cronicas-de-Eudora/pull/42) |
| **Decisão** | 0024 |
| **Save** | sem mudança (perfil e `GameSettings` iguais à 0.11) |
| **Mecânica e equilíbrio** | sem mudança (provado por equivalência bit a bit, abaixo) |
| **Situação** | `PUBLICADO` após integração do PR #42 no commit `f4ac721` e workflow pós-merge #47719043483 concluído com sucesso. A música continua `PENDENTE_DE_APROVACAO` (escuta do proprietário) |

Outros documentos desta etapa:

- `desempenho/README.md`: números, cenários e A/B intercalado;
- `desempenho/ab_intercalado.md`: as tabelas completas do A/B;
- `docs/decisoes/0024-robustez-otimizacoes-exatas-e-medicao.md`.

## Objetivo

Melhorias reais de código, não só relatório:

1. reduzir o custo da geração da música sem mudar o som;
2. criar cenários de estresse combinados, reproduzíveis e com métricas completas;
3. separar regressão de variação da máquina nas medições;
4. dividir `enemy_manager.gd` e `minion_army.gd` sem mudar comportamento;
5. otimizar o que a medição mostrar que vale a pena.

Regras da etapa:

- sem plugin, dependência nem serviço pago;
- sem reduzir inimigos ou efeitos;
- sem mudar mecânica, equilíbrio nem save.

## Resultado em resumo

| Parte | Entregue | Situação |
|---|---|---|
| Música | geração 29% mais barata, maior passo de ~76 para ~7 ms, 27 MB a menos de memória residual; som igual à 0.11 (≤ 1 LSB, RMS por camada igual) | `TESTADO` (`robustez`, `audio`) |
| Cenários de estresse | 7 cenários + o da 0.11; cargas reais com sorteio fixo; métricas por sistema, nós, memória, recuperação | `TESTADO`; medidos nesta sessão |
| Medição confiável | CPU, núcleos e calibração no relatório; comparador com INCONCLUSIVO e ruído medido; CPU do runner no CI | `TESTADO` (15 testes do comparador); a linha de base 0.12 sai do CI deste PR |
| Refatoração | `EnemyManager` 927 → 676 linhas (+ `EnemyBehaviors` 243, `EnemyGrid` 123); `MinionArmy` 947 → 864 (+ `MinionTargeting` 127) | `TESTADO`; resultado idêntico |
| Otimizações | estados com máscara de bits, caches por tipo, grade densa, arquétipo e cor dos lacaios em cache | `TESTADO`; medidas por A/B intercalado |

## 1. Música

**Problema (auditoria pós-0.11):** gerar as 5 peças custava ~4,4 s de CPU. A conversão para 16 bits e o cálculo do volume eram feitos de uma vez por camada: um passo chegava a 70–116 ms, mesmo com orçamento de 2,5 ms. Sobravam 38,5 MB de notas em cache depois de tudo pronto.

**O que mudou** (`scripts/audio/music_synth.gd`, `music_director.gd`):

- mistura sem desvio por amostra (uma faixa direta e outra do laço);
- o sino usa a recorrência de senoide amortecida, reiniciada a cada fatia pela fórmula exata;
- instrumentos com laços especializados (coro, flauta, dois osciladores, um oscilador) e envelope só no ataque e no fim;
- tabelas de onda montadas aos poucos (até 3 harmônicos por chamada);
- volume em pedaços (`CHUNK × 3`) e conversão em pedaços (`CONVERT_CHUNK` = 8.192 amostras); o WAV final é montado à mão;
- notas soltas quando a peça fica pronta;
- ordem de geração: trilha, derrota, vitória, evento, chefe;
- orçamento maior (6 ms) só quando há uma peça esperando (`_pending`).

**Medição** (5 rodadas intercaladas 0.11/0.12, `desempenho/musica_ab.txt`):

| | 0.11 | 0.12 |
|---|---|---|
| CPU total (mediana) | 4.401 ms (3.837–5.657) | 3.105 ms (3.077–3.894) |
| Maior passo com 2,5 ms de orçamento (mediana) | 76,5 ms (70,3–116,0) | 7,1 ms (5,3–19,2) |
| Pico de memória | 39,2 MB | 24,7 MB |
| Memória que sobra | 38,5 MB | 11,5 MB |

**O som não mudou:** as amostras de 16 bits diferem da 0.11 em no máximo 1 LSB. O RMS de cada camada é igual (teste `test_musica_igual_a_011`, tolerância 0,5%). Os 8 estados, as transições, os volumes, os barramentos e a Sala de música passam nos 13 testes da suíte `audio`. **Nenhuma aprovação de ouvido foi feita ou simulada.**

**Avaliados e não adotados:**

- QOA e ADPCM: a codificação é uma chamada única de ~66 ms por camada, e a decodificação ficaria na thread principal (Web sem threads);
- cache em disco: no Web, o IDBFS espelha os arquivos na memória.

## 2. Cenários de estresse

`scripts/benchmark/stress_scenarios.gd` (catálogo) e `stress_loads.gd` (cargas). Uso:

```bash
GODOT=<godot> bash tools/desempenho/medir_cenarios.sh <pasta> 1366x768
```

| # | Cenário | Carga |
|---|---|---|
| 1 | Normal | Mago, Planície, 2 armas, 80 inimigos |
| 2 | Carga elevada | Mago, Caldeira, 5 armas com níveis extras, 180 inimigos, elites, projéteis, 8 poças, explosões, reações, estados, baús, música, Fenda |
| 3 | Extremo | Necromante, Necrópole, 300 inimigos, chefe, 36 lacaios, todas as cargas no máximo |
| 4 | Combate prolongado | a carga elevada por 6 janelas de 15 s |
| 5 | Recuperação | calmo → carga extrema → mata tudo de uma vez → mede a volta |
| 6 | Lacaios e inimigos | 36 lacaios contra 300 inimigos |
| 7 | Efeitos, projéteis e reações | Mago elemental, 200 inimigos, 20 projéteis/s, 20 poças, 30 explosões/s, 60 reações/s |

Cada cenário registra:

- FPS médio, mínimo e dos 1% mais lentos;
- P50, P95 e P99 do quadro;
- memória;
- entidades, projéteis e efeitos;
- tempo de cada sistema (`SystemTimings`);
- nós criados e removidos e objetos do motor;
- na recuperação, o tempo de volta e as sobras.

O jogo não tem nós de partícula (os efeitos são MultiMesh). O relatório diz isso em `particulas_obs`, em vez de inventar um número.

Resultados: `desempenho/README.md`. Em resumo:

- todos os cenários ficaram estáveis (CV de 0,8% a 5,9%);
- o combate prolongado não piora ao longo das 6 janelas nem acumula nós;
- a recuperação não deixa sobras além dos lacaios temporários (que duram 20 s) e dos orbes.

## 3. Medição confiável (CI de 14,8 a 24,8 FPS)

**Causa encontrada:** a máquina varia sozinha. A calibração da CPU (carga fixa de GDScript) foi de **5,91 a 9,92 ms** em 14 rodadas desta sessão, na mesma máquina e com o mesmo código. É 1,68×, a mesma razão do CI.

Numa rodada "antes" e outra "depois" feitas em sequência, sistemas que não mudaram saíram 10% a 16% mais lentos. Comparar em sequência mede a máquina.

**O que mudou:**

- **No relatório:** a medição grava a CPU, o número de núcleos e a calibração (`BenchmarkStats.calibrate`, o mínimo de 5 rodadas). Nos navegadores do CI, a CPU vem do Node, que roda na mesma máquina.
- **No comparador** (`comparar_desempenho.py`):
  - ruído = max(5%, 2·√(CVa² + CVb²));
  - **INCONCLUSIVO** quando a CPU, os núcleos ou a calibração (±15%) mudam, quando faltam esses dados ou quando a medição é instável;
  - **FALHA** só acima de 50%, com as duas medições estáveis e o mesmo ambiente;
  - **MELHORA** separada de OK.
- **No workflow:** usa a linha de base mais recente e sempre imprime uma linha de base proposta. A da 0.11 não tem CPU: os tempos comparados com ela saem INCONCLUSIVO (draw calls e objetos continuam sendo comparados). A linha de base 0.12 foi gerada como proposta neste PR, mas ainda não foi adotada; depende de decisão explícita do proprietário.
- **No método local:** A/B intercalado sem tela (`desempenho/ab_intercalado.md`).

**O FPS do CI e o desta sessão não são FPS de celular.** As duas máquinas renderizam por software.

## 4. Refatoração

| Arquivo | 0.11 | 0.12 | Responsabilidade |
|---|---|---|---|
| `enemy_manager.gd` | 927 | 676 | dados, laço do quadro, nascimento, consultas, dano |
| `combat/enemy_behaviors.gd` | — | 243 | comportamento de cada tipo (mesmo código) |
| `combat/enemy_grid.gd` | — | 123 | grade espacial |
| `combat/minion_army.gd` | 947 | 864 | estado do exército, regras, invocação, dano |
| `combat/minion_targeting.gd` | — | 127 | alvos, dano sofrido, iscas e presas (mesmo código) |

Divisão feita sem fragmentar demais:

- os arrays e os membros que os testes e os outros sistemas usam continuam no lugar;
- as funções movidas foram transcritas por script (com o prefixo do dono), não reescritas.

O `EnemyManager` continua com 20 métodos públicos.

**Prova de que nada mudou:**

1. Partida de sorteio fixo, 1.500 quadros, código antigo contra novo. Em 3 cenários sem lacaios (normal, carga elevada, efeitos e reações), as posições, a vida, os ids, os acúmulos e os temporizadores dos estados ficaram **idênticos bit a bit** (mesmo hash).
2. A simulação longa (5 min) dá os mesmos números de jogo nas 5 marcas de tempo: nível, inimigos, orbes, projéteis, nós e mortes. A memória ficou 0,7 MB menor.
3. Testes dedicados (`tests/suites/robustez.gd`, 13 testes):
   - a máscara de estados contra a versão que percorre tudo (3.000 operações sorteadas);
   - as consultas contra a regra do JSON;
   - a grade contra a conta com todos os inimigos (modo denso e dicionário);
   - `hit_at` contra a conta direta (400 pontos);
   - os comportamentos extraídos (investida, volátil, tecelão);
   - o catálogo e as cargas dos cenários;
   - os tempos por sistema;
   - a música (impressão RMS, cache, passos curtos, ordem e orçamento).
4. Todas as suítes anteriores (lacaios, necrópole, inimigos e chefe, elementos…) passam sem mudança.

**Limite da prova:** cenários com lacaios **não se repetem** nem no mesmo código, porque `MinionArmy._slot` usa o relógio real (`Time.get_ticks_msec`). Para eles, a prova são os testes de lacaios e os de equivalência das partes.

## 5. Otimizações e números (A/B intercalado)

Método: sem tela, alternando antes e depois, 5 repetições por cenário (2 janelas de 8 s). Vale a mediana. Os sistemas que não mudaram servem de controle (ficaram em ±10%).

### 5.1 Inimigos, estados e habilidades (`desempenho/ab_intercalado.md`, rodada 1)

| Cenário | Inimigos | Desenho dos inimigos | Habilidades | Lacaios | Dano sofrido (lacaios) |
|---|---|---|---|---|---|
| Extremo | 5,16 → 4,40 ms (−14,8%) | 0,69 → 0,47 (−32%) | 0,17 → 0,18 (controle) | 1,57 → 1,23 (−21%) | 0,27 → 0,09 (−65%) |
| Lacaios e inimigos | 4,08 → 2,94 (−28%) | 0,64 → 0,42 (−35%) | 0,15 → 0,16 (controle) | 1,33 → 1,16 (−12,5%) | 0,22 → 0,08 (−66%) |
| Carga elevada | 2,48 → 2,00 (−20%) | 0,39 → 0,25 (−35%) | 0,31 → 0,14 (−54%) | — | — |
| Efeitos e reações | 3,02 → 2,89 (−4,5%) | 0,44 → 0,31 (−30%) | 0,77 → 0,36 (−53%) | — | — |

De onde vem cada ganho:

- **Desenho dos inimigos:** a cor de cada tipo em cache, em vez de `EnemyTypes.info(kind).color` por inimigo por quadro.
- **Habilidades e dano sofrido pelos lacaios:** o raio de cada tipo em cache. `body_radius` era um dicionário por consulta, e as consultas por área fazem uma por inimigo.
- **Inimigos:** a máscara de estados, os caches e a grade densa. Em "efeitos e reações" quase todos os inimigos têm estados ativos, então a máscara ajuda menos (−4,5%, dentro do ruído).

### 5.2 Lacaios (rodada 2)

Antes: o código com a rodada 1. Depois: com `MinionTargeting`, o arquétipo e a cor em cache e o raio sem chamada. 4 + 4 rodadas.

| Cenário | Lacaios (total) | Comportamento | Desenho | Controle (inimigos, mundo) |
|---|---|---|---|---|
| Extremo | 1,15 → 0,94 ms (−18%) | 0,64 → 0,55 (−13%) | 0,30 → 0,24 (−21%) | −1,2% / +0,4% |
| Lacaios e inimigos | 1,33 → 1,06 ms (−20%) | 0,74 → 0,63 (−15%) | 0,35 → 0,26 (−24%) | −0,8% / −2,3% |

Somando as duas rodadas, os lacaios no extremo foram de ~1,57 para ~0,94 ms por quadro (cerca de −40%, comparando medianas de rodadas diferentes, cada uma intercalada).

### O que isso significa no quadro

Nesta máquina, os scripts do jogo somam 2 a 14 ms de um quadro de 26 a 61 ms. O resto é a renderização por software (llvmpipe), que nenhuma otimização de GDScript alcança.

- Na rodada com tela, o FPS médio da cena não muda de forma mensurável: a variação da máquina é maior que o ganho.
- Sem tela, o quadro do extremo caiu de 8,26 para 7,61 ms (mediana, −7,9%), e o de lacaios e inimigos de 7,32 para 6,91 ms (−5,6%). O quadro sem tela tem piso de ~6,9 ms (o ritmo do motor), então esse valor subestima o ganho.
- Num aparelho com GPU, a parte dos scripts pesa proporcionalmente mais.
- **Não foi medido em celular.**

**Não feito** (sem benefício demonstrável ou sem garantia de resultado idêntico):

- grade em `nearest` e `indices_in_radius`;
- mudar o MultiMesh;
- reduzir qualquer quantidade.

## Arquivos

- **Novos:**
  - `scripts/system_timings.gd`;
  - `scripts/combat/enemy_behaviors.gd`, `enemy_grid.gd`, `minion_targeting.gd`;
  - `scripts/benchmark/stress_scenarios.gd`, `stress_loads.gd`;
  - `tests/suites/robustez.gd`;
  - `tools/desempenho/medir_cenarios.sh`, `resumir_cenarios.py`;
  - `docs/decisoes/0024-…`;
  - `docs/versoes/0.12-alpha/`.
- **Alterados:**
  - música: `scripts/audio/music_synth.gd`, `music_director.gd`;
  - inimigos e lacaios: `scripts/enemy_manager.gd`, `combat/enemy_status.gd`, `combat/minion_army.gd`, `combat/minion_renderer.gd`;
  - medição: `scripts/benchmark/stress_benchmark.gd`, `benchmark_stats.gd`;
  - 29 scripts com `_process` → `_tick` + `SystemTimings` (mesma lógica);
  - ferramentas e CI: `tools/desempenho/comparar_desempenho.py` (+ testes), `tools/e2e/testes/desempenho.spec.js`, `.github/workflows/publicar.yml`;
  - testes: `tests/run_tests.gd`, `tests/smoke_test.gd`;
  - documentação: os documentos desta etapa.
- **Formatação:** `scripts/xp_orbs.gd` só recebeu a formatação do `gdformat` (espaços antes de `##`).

## Testes e resultados reais (nesta sessão)

| Verificação | Resultado |
|---|---|
| `gdlint` e `gdformat --check` (todos os `.gd` alterados) | OK |
| Importação (`--import`) | OK, sem erros |
| `run_tests` | **335 testes, 8.356 verificações, 0 falhas** (0.11: 322 testes) |
| `robustez` (nova) | 13 testes, 349 verificações, 0 falhas |
| `smoke_test` (padrão; Mago + Brejo; Necromante + Necrópole) | OK nos 3 |
| `long_simulation` (300 s) | OK; números de jogo idênticos aos do código antigo |
| Equivalência bit a bit (3 cenários, 1.500 quadros) | idêntica |
| `test_comparar_desempenho.py` | 15 testes OK |
| `test_wiki.py` / `test_montar_site.py` | 14 OK / 7 OK |
| Catálogos / licenças | 0 desatualizados / OK, 0 avisos |
| 7 cenários com tela (antes e depois) | todos estáveis |
| A/B intercalado | ver seção 5 |
| Playwright (QA e produção, 3 perfis), exportação Web, medição no navegador | CI: 44 + 14 + 3 OK (ver abaixo) |

### CI do PR

Workflow "Publicar" do commit `ff05b35`: **"Testar e exportar" e "Publicar" com sucesso.**

- **Lint e formatação:**
  - `gdlint`: sem problemas;
  - `gdformat --check`: os 43 arquivos alterados desde `56b0377` sem mudança.
- **Testes do jogo:** `run_tests` 335 testes, 8.356 verificações, 0 falhas. Smoke e cena de estresse (perfil padrão) OK.
- **Builds Web:** a build de produção não contém a ponte de testes nem a cena de medição.
- **Playwright** (WebGL 2 em ANGLE/Mesa llvmpipe nos 3 perfis):
  - QA: 44 testes OK;
  - produção: 14 OK;
  - medição: 3 OK.
- **Prévia verificada no ar:** https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-42/ (jogo e Wiki respondem com o commit `ff05b35`).
- **Medição no navegador** (CPU AMD EPYC 9V74, 4 núcleos; renderização por software; **não é FPS de celular**):

  | Perfil | Tela | Calibração | FPS médio | 1% mais lentos | Quadro médio | P95 | CV |
  |---|---|---|---|---|---|---|---|
  | computador | 1366×768 | 8,2 ms | 18,3 | 12,2 | 54,6 ms | 61,7 ms | 2,0% |
  | celular-retrato | 1081×2401 | 8,3 ms | 11,2 | 6,4 | 88,9 ms | 101,0 ms | 2,6% |
  | celular-paisagem | 2401×1081 | 8,1 ms | 11,2 | 9,3 | 89,5 ms | 102,2 ms | 2,7% |

- **Comparação com a linha de base 0.11:**
  - **Tempos: INCONCLUSIVO** nos 3 perfis. A base 0.11 não registrou CPU nem núcleos.
    - As variações ficaram entre +1,0% e +5,1% no quadro médio, dentro da faixa que a própria máquina varia. Não são prova de piora nem de melhora.
    - O ganho medido da 0.12 está no tempo por sistema (seção 5), não no FPS com renderização por software.
  - **Draw calls:** OK (+0% a +1%).
  - **Objetos:** OK (+5,5% a +6,3%, cerca de 25 objetos a mais; o limite de aviso é +25%).
    - A causa não foi isolada.
    - Os novos objetos auxiliares por partida (`EnemyBehaviors`, `EnemyGrid`, `MinionTargeting`, `SystemTimings`) explicam só alguns deles.
- **Linha de base proposta:** gravada em `desempenho/linha_de_base_proposta.json` (do CI do PR, já com CPU e calibração).
  - Ela **não** é usada pelo CI enquanto não for renomeada para `linha_de_base.json`.
  - Decisão do proprietário.

## Problemas encontrados e corrigidos

- **Cópias de array:** `(dict[k] as PackedFloat32Array).append()` modifica uma cópia. Isso travou a geração (tabela vazia) e zerou os tempos por sistema. Corrigido lendo para uma variável, alterando e devolvendo.
- **Fim da recuperação nunca marcado:** um `return` antecipado pulava o registro. Corrigida a ordem.
- **Patch próprio com defeito,** pego antes de aplicar: na extração de `MinionTargeting`, o membro `guarding` colidia com a variável local de mesmo nome, e a comparação ficava sempre verdadeira. Mantido o nome `_guarding`.
- **Testes novos:** uma chamada errada da separação e um limite errado de passos do volume. Ambos corrigidos.

## Limitações conhecidas

- **Celular físico não testado.** Todos os números são de máquinas sem placa de vídeo. O workflow pós-merge #47719043483 publicou a 0.12-alpha, mas não substitui validação em aparelho real.
- Cenários com lacaios não se repetem bit a bit (relógio real em `_slot`); não foi mudado para não mexer na mecânica.
- **"Volta ao normal" é um número frágil:** depois da matança, sobram lacaios temporários, e o quadro fica em 1,21–1,25 × o calmo, em cima do limite. Deu 1,7 s numa rodada e 8,6 s na outra. Vale como verificação de sobras, não como tempo.
- A linha de base do CI ainda é a da 0.11 (sem CPU). Até a 0.12 ser versionada, os tempos do CI saem INCONCLUSIVO.
- A medição no navegador continua sendo só do cenário "padrao" (os 7 cenários rodam localmente): rodá-los no CI aumentaria o custo de cada execução em vários minutos.
- **Avisos "ObjectDB instances leaked at exit"** no fim dos testes e da cena de estresse. Investigados com `--verbose`:
  - são só objetos de áudio que estavam tocando no instante em que o programa fecha (`AudioStreamWAV`, `AudioStreamSynchronized` e os seus *playbacks*: a trilha e algum efeito sonoro);
  - acontecem também no `main` (smoke test: `main` vazou em 1 de 3 rodadas, com 10 objetos; esta branch em 2 de 3, com 12 e 17). Com 3 rodadas não dá para dizer se a frequência mudou;
  - não há vazamento durante a partida: a simulação longa termina com +31,4 MB nos dois códigos;
  - não foi corrigido nesta etapa (é o encerramento do programa com som tocando, não o jogo).

## Riscos

- **Exatidão:** baixo risco, pela equivalência bit a bit e pelos testes. O ponto mais delicado é a grade densa: em inimigos muito espalhados (> 65.536 células) volta ao dicionário, e isso tem teste.
- **Manutenção:** os caches por tipo assumem que os atributos de um tipo de inimigo não mudam durante a partida, o que é verdade hoje (só `EnemyTypes` os define). Se um dia um tipo mudar de atributo no meio da partida, o cache precisa ser limpo.
- **Medição:** o INCONCLUSIVO pode esconder uma regressão real quando o runner muda de CPU. Nesse caso, a comparação precisa ser refeita no mesmo ambiente.
