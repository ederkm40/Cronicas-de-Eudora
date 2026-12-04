# 0.7-alpha: vertical slice e HUD mobile responsivo

*Relatório técnico do Claude Code. Estado: **em revisão** (PR aberto, CI verde, prévia verificada). Nada desta versão está publicado até o merge e o deploy oficial. Mecânicas e números: design `PROPOSTO_NAO_APROVADO`.*

| | |
|---|---|
| **Branch** | `claude/bold-clarke-aixtws`. É a branch da sessão: a sessão na nuvem só pode enviar para ela. Foi unida ao `main` `fec7a3e` antes de começar. O nome sugerido, `etapa-0-7-vertical-slice-mobile`, não foi usado por isso. |
| **Base** | `main` `fec7a3e` (0.6-alpha integrada) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/23 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-23/ (Wiki candidata: `/previews/pr-23/wiki/`) |
| **Decisão técnica** | 0019 |

## Objetivo

1. **HUD mobile responsivo** (obrigatório).
   - Layouts para celular em pé, celular deitado, tablet e computador.
   - Arsenal compacto.
   - Barra do chefe em destaque, sem cobrir nada.
   - FPS só na depuração.
   - Telas de pausa, level-up, baú, detalhes e resultados usáveis em telas estreitas.
   - Os controles atuais preservados.
2. **Vertical slice.**
   - Uma classe de referência (Mago) com recurso, habilidade e subclasses que jogam diferente.
   - Sinergia e relíquias novas com regras claras.
   - Baús com identidade de raridade.
   - Uma região de referência (Brejo Sombrio) com evento, perigo, recompensa, ambiente e som, ligada à progressão permanente.
3. **Acessibilidade salva:**
   - escala da interface;
   - contraste;
   - efeitos e tremor reduzidos;
   - informação não só por cor;
   - avisos que duram o bastante para ler.

## Mudanças

### HUD e telas

- **`UiLayout`** (`scripts/ui/ui_layout.gd`).
  - **Modo de tela** pelo tamanho em pixels CSS:
    - com toque e lado curto < 600: `celular_retrato` (em pé) ou `celular_paisagem` (deitado);
    - nos outros casos: `tablet` ou `computador`.
  - **Fator de conteúdo:**
    - em pé, a largura lógica é `clamp(largura_css × 1,55, 560, 720)`. Num 320×568 dá 560 px lógicos: o texto fica cerca de 29% maior que na 0.6, que usava 720;
    - deitado, a altura lógica é 720 no celular e 860 no tablet e no computador;
    - a escala do jogador multiplica o fator: pequena 0,9, normal 1, grande 1,15, máxima 1,3.
  - **Área segura:** lida só no Android e no iOS. Na Web, as margens são as mínimas (16), porque a página não usa `viewport-fit=cover`.
- **HUD** (`scripts/hud.gd`, reescrito).
  - **Painel de cima:** botão de pausa (88×72), vida com "atual / máximo", "Nv N", barra de XP, tempo e abates.
  - **Chefe:** nome, barra e porcentagem.
    - Em pé, fica abaixo do painel de cima.
    - Deitado, fica dentro do painel de cima, no meio.
  - **Evento:** texto e barra de progresso (Fenda do Eco ou evento regional).
  - **Avisos:** até 3 juntos, o mais novo em cima. Cada um fica na tela pelo menos 2 s × o multiplicador de duração (normal 1, longo 1,75). Deitado, os avisos sobem para a barra do topo.
  - **Rodapé:** medidor da classe (com texto: "cheia", "pronta: esquive!", o próximo eco) e esquiva. O rodapé quebra de linha na escala máxima.
  - **Depuração:** FPS e inimigos só com a opção ligada.
- **`ArsenalStrip`.**
  - Cada arma vira um ícone com sigla ("CB" = Cajado de brasas), nível "3/5" ou "EVO" e borda na cor do elemento.
  - Os ícones têm de 48 a 64 px e encolhem para caber, sem rolagem lateral.
  - O último ícone é "Build".
  - Tocar em qualquer ícone abre os detalhes. Os ícones bloqueiam o joystick: o toque não move nem esquiva.
- **`BuildDetailsPanel` + `BuildReport`.**
  - Painel com rolagem vertical. Abre pelo arsenal ou pelo botão "Ver build e armas" da pausa, e pausa o jogo.
  - Conteúdo:
    - armas: nome, sigla, nível, elemento, dano causado e evolução ("EVOLUÍDA", "PRONTA..." ou "evolui em X com: nível 5, Cadência 2");
    - espaços de arma;
    - classe, mecânica e ressonância;
    - passivas;
    - sinergias, essências e relíquias.
  - Fechar volta à pausa, se veio dela.
- **Telas estreitas:**
  - **Pausa:** conteúdo com rolagem. Os botões Continuar e Encerrar ficam em coluna abaixo de 760 px de largura. Deitado, as configurações vão em 2 colunas.
  - **Level-up e baú:**
    - em pé, coluna de até 640 px;
    - deitado, os 3 cartões lado a lado;
    - os cartões crescem com o texto, com rolagem.
  - **Resultados:** em pé, empilhados. Deitado, uma coluna lateral (título e botões) com a lista à direita. A loja tem rolagem.
- **Baús com identidade:**
  - o título diz a origem e a raridade ("Baú de elite · Raro", "Baú regional · Épico");
  - o subtítulo diz o que a raridade garante ("relíquia até épico, equipamento garantido");
  - a borda tem a cor da raridade.
- **Menu inicial:** deitado, JOGAR à esquerda e os 6 botões à direita; em pé, uma coluna (`MainMenu._fit_home`).
- **Correção:** o aviso de chefe usava sempre "Sentinela do Eco". Agora usa o nome do chefe do bioma.

### Acessibilidade (`GameSettings` versão 2)

| Chave | Valores | Efeito |
|---|---|---|
| `escala_interface` | pequena 0,9 · normal 1 · grande 1,15 · maxima 1,3 | multiplica o fator do `UiLayout` (menu e partida) |
| `alto_contraste` | sim/não | fundos do HUD e dos ícones mais opacos, bordas mais grossas |
| `efeitos_reduzidos` | sim/não | no máximo 12 anéis no chão (o resto é pulado e o alfa cai pela metade); 2 estouros de abate por quadro; tremor ×0,5. **Avisos de perigo nunca são reduzidos** |
| `mensagens` | normais 1 · longas 1,75 | duração mínima dos avisos |
| `depuracao` | sim/não | FPS e inimigos no HUD |

- **Migração:** um arquivo da versão 1 é lido e recebe os padrões das chaves novas, sem perder nada (`test_configuracoes_v1_migram_para_v2`).
- **Informação não só por cor:**
  - o nível e o "EVO" nos ícones são texto;
  - a vida tem números;
  - o chefe tem porcentagem;
  - o medidor diz o estado e o eco em texto;
  - os baús dizem a raridade.

### Vertical slice: Mago

| Peça | Regra | Valores |
|---|---|---|
| Ressonância | cada golpe de arma conta para o elemento da arma (`ClassMechanics.on_struck`; a própria habilidade e os ecos não contam). Quando a Ruptura arcana dispara, sai também o eco do elemento dominante e a contagem zera | sem golpes: eco Arcano |
| Eco de brasas (Fogo) | aura ao redor, repetida | 9 de dano, raio 3,2 m, a cada 0,6 s, 5 vezes, queimadura |
| Eco de geada (Gelo) | onda | 14 de dano, raio 5 m, resfriado |
| Eco de descarga (Raio) | cadeia | 20 de dano, 5 saltos, alcance 7 m, eletrizado |
| Refluxo (Arcano) | devolve recurso | 30% da Sobrecarga (limite de 90%) |
| Piromante | ressonância presa no fogo | brasas repetem 10 vezes |
| Criomante | dispara na **esquiva** (no ponto de chegada) | — |
| Tempestário | recarga mais curta | 6 s (era 10) |
| Sinergia Convergência | Mago com 3 elementos distintos nas armas | +5% de potência dos estados; +1 eco (os 2 elementos com mais golpes) |
| Relíquia Grimório ressonante (rara, só para o Mago) | ecos mais fortes e o Refluxo devolve mais | +5% de área; ecos +50%; devolução +15% |

- **Restrição de classe nas relíquias:** `classes` em `data/reliquias.json`, conferido por `RunLoadout.can_add_relic`.
- **Validação dos dados:** `ContentValidator` confere `ressonancia` e o elemento fixo das subclasses.

### Vertical slice: Brejo Sombrio

| Peça | Regra | Valores |
|---|---|---|
| Evento Lírios do eco (`RegionEvent`) | só com classe no Brejo. Brotam lírios em volta do jogador; coletar todos antes do tempo deixa um baú regional | início aos 75 s, depois a cada 150 s; 4 lírios a 7–13 m; 25 s; raio de coleta 1,3 m |
| Bolhas de lodo (risco) | enquanto o evento dura, uma bolha perto do jogador é **avisada no chão** e depois estoura | a cada 1,6 s; raio 2,2 m; aviso de 1,1 s; 12 de dano |
| Falha | o tempo acaba: os lírios murcham, sem baú, com aviso na tela | — |
| Baú regional | raridade mínima rara; prefere a relíquia da região | — |
| Relíquia Lírio do brejo (rara, regional) | regeneração; ao receber dano, nova de esporos venenosa | +0,6 de vida/s; esporos: 16 de dano, raio 3 m, recarga 4 s, envenenado |
| Ambiente | neblina, luz e fundo próprios | fundo #0a110d, luz #8fb39a (0,5), sol #c8e0b0, neblina #1c3326 (densidade 0,03) |
| Som | zumbido contínuo em laço (55 Hz, ruído e insetos, gerado por código, 4 s, −26 dB); coaxar a cada 3,5–8 s; sons de bolha e de lírio | respeita a opção "Som" |
| Encontro final | o evento para (`RegionEvent.stop`) | — |

- **Desenho:** os lírios usam um único `MultiMesh` (no máximo 8); as bolhas ficam num array. Nenhum nó é criado por lírio ou por bolha.
- **Pausa:** o evento pausa com a partida.

### Progressão permanente (save versão 3)

- **`perfil.reliquias_liberadas`:** a migração 2 → 3 cria a lista vazia e mantém todo o resto, inclusive campos desconhecidos.
- **Primeira vez que um evento regional é completado:** +20 Ecos. Contador `regiao_<bioma>`.
- **Vencer o chefe do Brejo:** libera o Lírio do brejo no perfil. Daí em diante ele pode sair em qualquer baú. Antes disso, só sai do baú regional.
- **Resultados e relatório da partida:** mostram os eventos completados e as recompensas.
- **Saves antigos:** a 0.6 abre um save v3 somente leitura (decisão 0017). Nada é apagado.

## Arquivos

- **Novos:**
  - `scripts/ui/ui_layout.gd`, `scripts/ui/arsenal_strip.gd`, `scripts/ui/build_details_panel.gd`;
  - `scripts/run/build_report.gd`, `scripts/run/region_event.gd`;
  - `tests/suites/hud_responsivo.gd` (13 testes), `tests/suites/vertical_slice.gd` (17);
  - `tests/captura_telas.gd` (ferramenta de captura, fora do CI);
  - `tools/e2e/testes/hud.spec.js`;
  - `docs/decisoes/0019-hud-responsivo-e-vertical-slice.md`.
- **Interface:**
  - `scripts/hud.gd` (reescrito);
  - `main.gd`, `pause_menu.gd` (reescrito), `level_up_panel.gd`, `results_screen.gd`;
  - `settings_panel.gd`, `shop_panel.gd`, `main_menu.gd`;
  - `game_settings.gd` (v2).
- **Efeitos:** `ground_effects.gd`, `camera_rig.gd`, `game_feel.gd`.
- **Expansão:**
  - `run/class_mechanics.gd` (ressonância), `run/run_expansion.gd` (região, ambiente, linhas do relatório);
  - `run/chest_offers.gd` (títulos, relíquia regional), `run/run_loadout.gd`;
  - `content/content_validator.gd`;
  - `sound_bank.gd`.
- **Perfil:** `meta_progress.gd` (v3), `profile/player_profile.gd`, `profile/run_rewards.gd`.
- **Dados:** `data/classes.json` (Mago), `data/builds.json` (Convergência), `data/reliquias.json` (2 relíquias), `data/biomas.json` (Brejo).
- **Testes e ferramentas:**
  - `tests/run_tests.gd`, `tests/smoke_test.gd` (evento regional);
  - ajustes de versão do save em 4 suítes;
  - `scripts/web_bridge.gd` (estado do HUD e comandos `armas`, `horda` e `fenda`);
  - `tools/e2e/playwright.config.js`, `tools/e2e/testes/producao.spec.js`;
  - `tools/catalogo/gerar_catalogos.py` (marca o que é novo da 0.7).
- **Gerados:**
  - `docs/design/catalogos/40-expansao-dados.md`;
  - `wiki-src/itens/reliquias.md`, `wiki-src/mapas/biomas.md`, `wiki-src/personagens/classe-mago.md`, `wiki-src/progressao/sinergias.md`.
  - Saem do gerador; nenhum artigo editorial foi escrito à mão.

## Testes e resultados reais (locais, nesta sessão)

Comandos com `G=Godot_v4.7.2-stable_linux.x86_64`, todos rodados aqui:

| Verificação | Comando | Resultado |
|---|---|---|
| Lint | `gdlint scripts tests` | sem problemas |
| Formatação | `gdformat --check` nos `.gd` alterados | sem problemas (2 arquivos antigos do `main`, não tocados, já estavam fora do padrão) |
| Importação | `$G --headless --path . --import` | OK |
| Suítes | `$G --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd` | **230 testes, 6.606 verificações, 0 falhas** (inclui o teste do menu em 5 tamanhos de tela) |
| HUD responsivo | suíte `hud_responsivo` | 13 testes em 320×568, 360×640, 390×844, 412×915, 720×1280, 915×412 e 1366×768, numa partida real |
| Vertical slice | suíte `vertical_slice` | 17 testes |
| Smoke sem classe | `smoke_test.gd` | SMOKE TEST: OK |
| Smoke da expansão | `smoke_test.gd -- --classe=mago --bioma=brejo` | OK; evento regional completo, 2 bolhas, ecos da ressonância |
| Smoke com outra classe | `smoke_test.gd -- --classe=guerreiro --bioma=planicie` | OK |
| Simulação longa | `long_simulation.gd -- --segundos=300` (sem classe; `--classe=mago --bioma=brejo`; `--invulneravel --armas-maximas`) | SIMULAÇÃO LONGA: OK nas três |
| Equilíbrio sem classe | `balance_simulation.gd --modo=dps\|partida\|chefe --semente=1` | ver abaixo |
| Wiki | `python3 tools/wiki/test_wiki.py` | 14 testes OK |
| Site | `python3 tools/site/test_montar_site.py` | 7 testes OK |
| Catálogos | `python3 tools/catalogo/gerar_catalogos.py --verificar` | 49 arquivos, 0 desatualizados |
| Wiki candidata | `python3 tools/wiki/build_wiki.py --saida …` | 140 páginas |
| Playwright | CI (QA e produção, 3 perfis) | QA 40 aprovados e 5 pulados; produção 14 aprovados e 1 pulado |

**O que a suíte `hud_responsivo` confere em cada resolução:**
- todos os blocos do HUD dentro da tela;
- nenhum par de blocos se cobrindo;
- o menor texto com pelo menos 10,5 px reais;
- ícones com pelo menos 22 px.

Situações testadas:
- combate intenso com 160 inimigos, fenda e avisos;
- chefe com 6 armas;
- level-up e baú;
- pausa e detalhes;
- resultados (vitória e derrota);
- escala máxima com alto contraste;
- avisos que não se apagam antes do tempo;
- toque no arsenal que não vira joystick;
- migração das configurações;
- efeitos reduzidos;
- depuração só com a opção.

**O que a suíte `vertical_slice` confere:**
- contagem por elemento e eco dominante;
- Refluxo;
- brasas que pulsam várias vezes;
- Piromante, Criomante e Tempestário;
- Convergência com dois ecos;
- Grimório (+50%, Refluxo 45%, não serve ao Guerreiro);
- medidor com o eco em texto e detalhes;
- lírios dando o baú regional com a relíquia da região;
- bolhas que só ferem depois do aviso;
- lírios que murcham sem recompensa;
- neblina e som no Brejo e nada disso na arena original;
- relíquia regional só no baú da região até ser liberada;
- recompensas no perfil;
- save v2 → v3;
- encontro final que encerra o evento.

### Playwright (novo nesta etapa)

- **`hud.spec.js` (build QA):**
  - nos 3 perfis, com horda, fenda e mais armas e depois com o chefe: os blocos do HUD e os ícones ficam na tela, sem se cobrir, e o HUD usa menos de metade da altura;
  - tocar num ícone do arsenal abre os detalhes, pausa e não esquiva; o botão de fechar volta ao jogo;
  - no perfil de celular em pé, a janela muda para 320×568, 360×640, 390×844 e 720×1280 durante a partida e o HUD é conferido em cada tamanho; o level-up também.
- **`producao.spec.js`:** a build publicada abre em 320×568, com o canvas na janela inteira e sem erros.
- **Ponte de testes:** a produção continua sem ela (testes já existentes).
- **Rodar aqui:** não foi possível, porque a sessão não tem os modelos de exportação Web do Godot. Os resultados vêm do CI (ver "CI do PR").

### Equilíbrio sem classe (referência: deve ser idêntico à 0.6)

| Modo | 0.6 (`main`) | 0.7 (esta branch) |
|---|---|---|
| dps | Coroa de cinzas 311/s | Coroa de cinzas 311/s |
| partida | derrota aos 10:38, nível 20, 2.008 abates | derrota aos 10:38, nível 20, 2.008 abates |
| chefe | derrotado em 263,5 s | derrotado em 263,5 s |

Idêntico nos três modos: a partida sem classe não mudou.

### Desempenho comparado com a 0.6

Simulação longa de 300 s, rodada lado a lado no `main` `fec7a3e` e nesta branch, na mesma máquina. Os números são tempo de CPU por quadro, sem renderização: **não** representam um celular.

| Cenário | Versão | Média | p95 | p99 | Nós na árvore | Memória (desde o início) |
|---|---|---|---|---|---|---|
| Sem classe | 0.6 | 1,88 ms | 4,54 ms | 5,52 ms | 246 | +16,3 MB |
| Sem classe | 0.7 | 1,93 ms | 4,67 ms | 5,72 ms | 335 | +18,3 MB |
| Invulnerável, armas máximas (pior caso) | 0.6 | 3,46 ms | 4,84 ms | 7,19 ms | 246 | +15,1 MB |
| Invulnerável, armas máximas (pior caso) | 0.7 | 3,45 ms | 4,71 ms | 6,75 ms | 335 | +16,2 MB |
| Mago no Brejo | 0.6 | 1,20 ms | 3,22 ms | 3,81 ms | 312 | +18,0 MB |
| Mago no Brejo | 0.7 | 0,87 ms | 1,97 ms | 2,79 ms | 393 | +19,9 MB |

**Leitura dos números:**
- **Sem classe**, a partida simulada é igual nas duas versões: os mesmos máximos (301 inimigos, 38 orbes), 2 mortes e nível 6. A diferença de tempo (+2,7% na média) está dentro da variação entre rodadas.
- **O HUD novo tem cerca de 90 nós fixos a mais:** ícones, painel de detalhes e caixas do topo. Esses nós não crescem durante a partida.
- **Mago no Brejo:** as partidas não são comparáveis quadro a quadro. Com a ressonância, o Mago limpa a horda mais depressa (no máximo 217 inimigos contra 300), por isso o tempo por quadro caiu.

### Mago: modo `classes` (piloto automático)

Comando, rodado no `main` `fec7a3e` e nesta branch:

```
balance_simulation.gd -- --modo=classes --classes=mago --subclasses=todas --biomas=planicie,brejo --sementes=1,2 --segundos=600
python3 tools/balanco/resumo_classes.py saida.log
```

São 12 partidas de até 10 min em cada lado.

| Recorte | 0.6: vivos aos 10 min | 0.7: vivos | 0.6: nível médio | 0.7: nível médio | 0.6: DPS | 0.7: DPS | 0.6: dano recebido | 0.7: dano recebido |
|---|---|---|---|---|---|---|---|---|
| Mago (todas) | 42% | 25% | 13,9 | 17,7 | 2.046 | 2.033 | 231 | 149 |
| Piromante | 25% | 25% | 16,5 | 18,0 | 3.341 | 3.601 | 445 | 154 |
| Criomante | 75% | 50% | 15,8 | 18,8 | 2.198 | 1.396 | 52 | 110 |
| Tempestário | 25% | 0% | 9,5 | 16,2 | 598 | 1.101 | 195 | 184 |
| Planície | 33% | 50% | 15,8 | 20,0 | 2.357 | 2.430 | 182 | 142 |
| Brejo | 50% | 0% | 12,0 | 15,3 | 1.734 | 1.636 | 279 | 156 |

**Leitura (piloto automático, só 2 sementes, variação grande):**
- **Na Planície o Mago melhorou:** mais vivos, mais nível, mais DPS, menos dano.
- **No Brejo o piloto morreu nas 6 partidas** (na 0.6, 3 de 6 chegaram aos 10 min).
  - **As bolhas não causaram as mortes:** nenhuma partida registrou dano de "Bolha de lodo". O dano veio de Lançadores e de contato.
  - **A diferença maior é o Criomante.** Na 0.6, a Nova glacial disparava sozinha e o protegia: 0 de dano nas duas partidas do Brejo. Agora ela só sai na esquiva, e o piloto morreu nas duas.
- **O Tempestário dobrou o DPS e chegou a níveis mais altos,** mas continua morrendo cedo.
- **Nenhum número foi ajustado:** o design é `PROPOSTO_NAO_APROVADO`. Ficam como candidatos a ajuste, para quando o proprietário decidir:
  - o disparo na esquiva do Criomante;
  - a dificuldade do Brejo para o Mago.

### CI do PR

Workflow do PR no commit `8b72feb` ([run 47247565508](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47247565508)): jobs `Testar e exportar` e `Publicar` verdes.

| Etapa no CI | Resultado |
|---|---|
| `gdlint` / `gdformat --check` | sem problemas (40 arquivos alterados) |
| `run_tests.gd` | 230 testes, 6.606 verificações, 0 falhas |
| Smoke sem classe e `--classe=mago --bioma=brejo` | SMOKE TEST: OK nos dois |
| `long_simulation.gd -- --segundos=300` | SIMULAÇÃO LONGA: OK |
| Wiki, site, catálogos | 14 e 7 testes OK; 49 arquivos, 0 desatualizados; Wiki com 140 páginas |
| Playwright QA (3 perfis) | **40 aprovados, 5 pulados** |
| Playwright produção (3 perfis) | **14 aprovados, 1 pulado** (sem ponte de testes; 320×568 OK) |
| Renderizador | WebGL 2: ANGLE (Mesa, llvmpipe) nos 3 perfis |
| Prévia | publicada e **verificada no ar** pelo workflow (jogo e Wiki com o commit `8b72feb`) |

**Falhas no caminho, corrigidas antes do verde:**
- **Smoke do Mago:** dependia de a Ruptura encher por acaso. Agora o roteiro enche o recurso aos 45 s.
- **Menu inicial deitado (defeito real, achado pelo `menu.spec`):** com a escala nova, a coluna única (cerca de 890 de altura) passava da altura lógica de 720 e deixava Loja e Configurações fora da tela. Agora, deitado, fica em duas colunas. O teste novo no Godot (`test_menu_cabe_em_todas_as_telas`) reprova sem a correção.
- **Dois limites errados no `hud.spec`:**
  - o número de ícones: são 3 armas mais o "Build";
  - o modo esperado em 720×1280 CSS: é tablet, não celular.

## Problemas encontrados e corrigidos

- **Texto abaixo de 10,5 px** em ícones e depuração (encontrado pela suíte): fontes mínimas de 20 lógicos.
- **Rótulo da classe invisível:** o corte de texto escondia o rótulo inteiro. O corte foi removido.
- **Celular deitado:** o aviso cobria o personagem. Os avisos subiram para a barra do topo.
- **Escala máxima estourava** as configurações e o rodapé: os rótulos agora quebram linha e o rodapé virou `HFlowContainer`.
- **Fechar os detalhes abertos pela pausa** voltava direto ao jogo. Agora volta à pausa.
- **Aviso do chefe** com nome fixo: agora usa o nome do chefe do bioma.
- **Smoke do Brejo:** coletar os lírios na hora encerrava o evento antes da primeira bolha. O roteiro espera 4 s antes de coletar.

## Limitações conhecidas

- **Sem teste em celular físico nem com pessoas.** As resoluções foram testadas no Godot (sem tela) e por emulação no Chromium (Pixel 7). FPS no celular não medido.
- **Área segura na Web:** a página não pede `viewport-fit=cover`. Num iPhone com recorte, o navegador já reserva a área; as margens do jogo ficam nas mínimas.
- **Som ambiente** gerado por código, não ouvido por uma pessoa nesta etapa.
- **Equilíbrio** do Mago, do evento e das relíquias medido só pelo piloto automático, com 2 sementes. No Brejo, o Mago do piloto morreu nas 6 partidas da 0.7 (na 0.6, 3 de 6 sobreviveram); o Criomante, que agora dispara na esquiva, perdeu a defesa automática.
- **Só uma região de referência:** os outros 4 biomas não têm evento regional.
- **A Coleção do menu não mostra as relíquias regionais liberadas:** elas aparecem só nos baús e nos resultados.
- **Baú com risco e recompensa só no evento do Brejo:** os baús comuns não ganharam uma escolha nova de risco.
- **Sem arte própria:** os lírios são prismas que brilham; as bolhas usam os discos de aviso.

## Pendências do proprietário

- Aprovar ou mudar o design:
  - ressonância e especializações do Mago;
  - Convergência;
  - Grimório e Lírio do brejo;
  - evento Lírios do eco e os números.
- Testar no próprio celular (em pé e deitado) a prévia do PR:
  - legibilidade na escala normal e na grande;
  - toque nos ícones do arsenal;
  - esquiva por duplo toque.
- Decidir se a próxima região de referência deve seguir o mesmo modelo (evento coletável com risco).
- Merge do PR: só com a sua autorização.
