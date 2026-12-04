# 0.10-alpha: Auditoria visual e provas de conceito de ambiente e áudio

*Relatório técnico do Claude Code. Estado: **EM_DESENVOLVIMENTO** (PR aberto, sem merge). As melhorias visuais e a identidade proposta são `PROPOSTO_NAO_APROVADO`; os vereditos sobre os addons dependem do proprietário (`PENDENTE_DE_APROVACAO`).*

| | |
|---|---|
| **Branch** | `claude/auditoria-visual-0.10-1796406491` |
| **Base** | `main` `16fd806` (0.9-alpha publicada e documentada) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/35 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-35/ (Wiki candidata: `/previews/pr-35/wiki/`). Confira no comentário automático do workflow se ela foi verificada no ar. |
| **Decisão técnica** | [0022](../../decisoes/0022-decoracao-propria-e-addons-em-prototipos.md) |
| **Documentos da etapa** | [Estudo visual](ESTUDO_VISUAL.md) · [ProtonScatter](PROTONSCATTER.md) · [Áudio](AUDIO.md) · `capturas/` · `medicoes/` |

## Objetivo

Uma etapa **sem expansão de gameplay**. Os pontos pedidos:

1. Ler a documentação e o código, e registrar o estado real de cada sistema visual e de áudio.
2. Auditar visualmente o jogo **renderizado** nos três perfis (computador, celular retrato e paisagem), incluindo:
   - combate com muitos inimigos e efeitos;
   - chefe e lacaios na mesma cena;
   - todos os menus e telas da partida.
3. Responder às 7 perguntas da auditoria e montar a matriz de prioridades.
4. Provar ou descartar o **ProtonScatter** com uma demonstração executável (Web e celular incluídos).
5. Provar ou descartar o **Godot Sound Manager** com uma demonstração dos 8 itens pedidos, comparando com o áudio atual.
6. Fazer o inventário de arte e uma proposta de identidade visual, só com licenças CC0 ou MIT comprovadas.
7. Fazer mudanças concretas, sem forçar ferramentas inadequadas.

## Resultado em resumo

| Item | Resultado |
|---|---|
| Auditoria | **Feita**, com 107 capturas reais em 3 perfis; seleção em `capturas/`. Respostas, matriz e proposta em [ESTUDO_VISUAL.md](ESTUDO_VISUAL.md). |
| ProtonScatter | **Protótipo executável** (`prototipos/protonscatter/`), medido no computador e no Chromium (3 perfis). Funciona na Web **só sem thread**. Custa mais e não entrega mais: **não adotado**. Ver [PROTONSCATTER.md](PROTONSCATTER.md). |
| Sound Manager | **Protótipo executável** (`prototipos/sound_manager/`), medido no computador e no Chromium (3 perfis). **A troca de música falha com sons gerados em código**, e os players crescem sem teto: **não adotado agora**. Ver [AUDIO.md](AUDIO.md). |
| Mudanças no jogo | **Decoração do chão por bioma** (`BiomeDecor`, a alternativa própria vencedora do protótipo) e **halo do chefe**. |
| Arquitetura | Intacta. Nada funcional foi removido. A partida sem classe ficou idêntica à 0.9 (ver "Equilíbrio"). |
| Dialogic 2 e LimboAI | **Não instalados**. Observações de compatibilidade no fim de PROTONSCATTER.md. |

## Mudanças no jogo

### Decoração do chão por bioma (`scripts/run/biome_decor.gd`)

- **Peças:** pequenas e sem colisão: não bloqueiam, não ferem e não são clicáveis.
- **Catálogo:** 11 peças feitas em código com formas simples — tufo, pedrinha, flor, junco, cogumelo, cristal pequeno, brasa, runa, ossos, vela e cruz pequena.
- **Desenho:** um **MultiMesh por tipo de peça**, refeito só quando o jogador cruza a borda de um bloco de 16 m (3×3 blocos em volta, como os obstáculos).
- **Sorteio:** semente própria por bloco e por camada. O mesmo lugar sempre tem a mesma decoração e o **sorteio da partida não é tocado**.
- **Dados:** a lista de cada bioma fica em `data/biomas.json` ("decoracao": peça, quantidade por bloco, cor, brilho opcional), com teto de 40 por peça e por bloco. O `ContentValidator` recusa peça desconhecida ou excesso.
- **Arena original:** sem classe, na Planície, ela continua sem decoração (como já não tinha obstáculos).

| Bioma | Peças (quantidade por bloco de 16 m) |
|---|---|
| Planície do Eco | tufo 26, flor 8, pedrinha 6 |
| Brejo Sombrio | junco 16, cogumelo 6, tufo 10 |
| Picos | cristal pequeno 9, pedrinha clara 12 |
| Caldeira | pedrinha escura 14, brasa (brilho fraco) 7 |
| Santuário | runa (brilho fraco) 5, pedrinha 8, cristal pequeno 4 |
| Necrópole Silente | tufo seco 14, ossos 6, cruz pequena 5, vela (chama) 3 |

As cores são escuras e pouco saturadas, para não competir com inimigos (vermelho), orbes (ciano) e avisos.

**Antes e depois:** `capturas/biomas_antes.jpg` × `capturas/biomas_depois_decoracao.jpg`. Planície e Brejo deixaram de ser "dois verdes iguais".

### Halo do chefe (`scripts/boss_controller.gd`)

- **O que é:** um anel magenta transparente no chão, sob o chefe; aparece com ele e some quando ele para. Custa uma draw call.
- **Por quê:** na Necrópole, o Rei sem túmulo é verde como os inimigos-cone do bioma e sumia na horda (`capturas/auditoria_necropole_chefe_computador.jpg`).
- **Movimento:** pulsa devagar (±6%); com "Efeitos reduzidos" ligado, fica parado.

### Ferramenta de captura (`tests/captura_telas.gd`, fora do CI)

- **Novos parâmetros:** `--classe`, `--bioma` e `--inimigos`.
- **Novos estados:** `exercito` e `chefe_exercito` (Necromante com 5 armas de necromancia).
- **Horda:** mistura os inimigos do bioma com 3 elites.
- **Baús:** fecha os de elite que caem durante a espera (eles cobriam a cena).

## Arquivos

- **Novos (jogo):**
  - `scripts/run/biome_decor.gd`;
  - `tests/suites/ambiente_visual.gd` (8 testes).
- **Novos (protótipos, fora do `.pck`):**
  - `prototipos/.gdignore`;
  - `prototipos/protonscatter/*`;
  - `prototipos/sound_manager/*`.

  Os addons não são versionados: cada `preparar.sh` baixa um commit fixo.
- **Alterados (código):**
  - `scripts/run/world_obstacles.gd` (cria e atualiza a decoração);
  - `scripts/boss_controller.gd` (halo);
  - `scripts/main.gd` (halo respeita "Efeitos reduzidos");
  - `scripts/content/content_validator.gd` (`_check_decor`).
- **Alterados (dados):** `data/biomas.json` ("decoracao" nos 6 biomas).
- **Alterados (testes):**
  - `tests/run_tests.gd` (suíte nova);
  - `tests/smoke_test.gd` (confere a decoração numa partida real com classe, e corrige um laço que lia um inimigo já removido);
  - `tests/captura_telas.gd`.
- **Documentação:**
  - `docs/versoes/0.10-alpha/*` (este relatório, estudo visual, ProtonScatter, áudio, capturas e medições);
  - `docs/decisoes/0022-*`;
  - `docs/IA/*`;
  - `README.md`, `docs/ROADMAP.md`, `docs/TECNICO.md`;
  - Wiki de desenvolvimento (versões).

## Testes e resultados reais

Comandos com `G=Godot_v4.7.2-stable_linux.x86_64`, rodados nesta sessão na nuvem:

| Verificação | Comando | Resultado |
|---|---|---|
| Lint e formatação | `gdlint` e `gdformat --check` nos `.gd` alterados (jogo, testes e protótipos) | sem problemas |
| Suítes | `$G --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd` | **303 testes, 7.605 verificações, 0 falhas** (8 testes novos em `ambiente_visual`) |
| Smoke sem classe | `smoke_test.gd` | SMOKE TEST: OK |
| Smoke com classe | `-- --classe=mago --bioma=brejo`; `-- --classe=necromante --bioma=necropole` | OK nos dois. Decoração: 285 peças em 3 MultiMesh (Brejo); 247 em 4 (Necrópole) |
| Simulação longa | `long_simulation.gd -- --segundos=300` | SIMULAÇÃO LONGA: OK |
| Wiki e site | `tools/wiki/test_wiki.py`, `tools/site/test_montar_site.py` | OK, OK |
| Catálogos | `gerar_catalogos.py --verificar` | 54 arquivos, 0 desatualizados |
| Exportação Web dos protótipos | `--export-release Web` (sem threads) | sem erros; `.pck` de 585 KB (scatter) e 40 KB (áudio) |
| Playwright nos protótipos | script próprio no Chromium (ANGLE sobre Mesa llvmpipe), 3 perfis | as duas baterias terminaram nos 3 perfis, **0 erros no console**; ProtonScatter com thread não terminou (esperado na Web sem threads) |
| Playwright no jogo e exportação Web do jogo | CI do PR (3 perfis e verificação da prévia) | ver a seção "CI do PR" |

### Equilíbrio sem classe (referência: deve ser idêntico à 0.9)

| Modo | 0.9 (referência) | 0.10 (esta branch) |
|---|---|---|
| dps | Coroa de cinzas 311/s | Coroa de cinzas 311/s (todas as linhas iguais) |
| partida | derrota aos 10:38, nível 20, 2.008 abates | derrota aos 10:38, nível 20, 2.008 abates |
| chefe | derrotado em 263,5 s | derrotado em 263,5 s |

Idêntico nos três modos (`balance_simulation.gd --modo=dps|partida|chefe`): a decoração não existe na arena original e não usa o sorteio global.

### CI do PR

Workflow [#47425617624](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47425617624), commit `f6d81df`: "Testar e exportar" e "Publicar" com sucesso.

- No CI: 303 testes, 7.605 verificações, 0 falhas; dois smoke OK; simulação longa OK.
- **Playwright:**
  - build de QA: 44 aprovados e 7 pulados;
  - build de produção: 14 aprovados e 1 pulado;
  - WebGL 2 em `ANGLE (Mesa, llvmpipe)` nos 3 perfis (computador, celular em pé e deitado).
- **Exportação Web do jogo:** feita pelo CI.
- **Prévia verificada no ar:** "jogo (index.html, .js, .pck, .wasm) e Wiki respondem com o commit f6d81df".
- **Primeiro run** (commit `ff79e741`): falhou por um erro intermitente no smoke, corrigido em `84285d12` (ver abaixo).

## Problemas encontrados e corrigidos

- **Na Web, o ProtonScatter não termina com thread:** registrado e mantido no protótipo como teste. Sem thread, funciona.
- **Lambda capturando uma variável local no protótipo:** o fim da geração nunca era visto. Trocado por um campo da classe.
- **As cenas de "presets" do addon apontavam para os exemplos apagados:** a exportação dava erro. Elas foram excluídas no `export_presets.cfg` do protótipo.
- **Capturas de chefe cobertas pelo baú de elite:** as elites morriam na espera e o baú abria. A ferramenta de captura agora fecha o baú.
- **A decoração era pequena demais na tela do celular:** as peças sumiam na captura de retrato. A escala subiu (1,2× a 1,9×) e as peças continuam abaixo da altura dos inimigos.
- **O teste da decoração lia as posições do MultiMesh:** sem tela, o Godot não guarda essas posições. A decoração passou a guardar a primeira posição de cada camada.
- **Erro intermitente no CI** (`Out of bounds get index` no passo do desafio do smoke): um laço antigo do teste lia um inimigo que já tinha saído da lista quando uma morte levava outras junto. Corrigido no teste; o jogo não tinha o defeito.

## Limitações conhecidas

- **Sem aparelho físico:**
  - todo teste de celular foi emulação (Chromium com perfil Pixel 7, sem GPU);
  - os tempos de quadro são de renderização por CPU (llvmpipe) e não preveem um celular;
  - **Android não testado**.
- **Autoplay:** o bloqueio de som antes do toque não pôde ser reproduzido no Chromium automatizado. O jogo e o protótipo esperam o toque de qualquer forma.
- **Áudio:** os protótipos rodaram com o driver de áudio "Dummy" no computador da nuvem. Latência e qualidade não foram medidas, e ninguém ouviu os sons.
- **Memória na Web:** a exportação de release não informa a memória; não foi medida no navegador.
- **Decoração:**
  - fica por cima das áreas de perigo (sem exclusão);
  - não tem mancha de sombra;
  - as peças trocam de uma vez ao cruzar a borda do bloco (fora da tela).
- **Halo:** a cor é única (magenta) para os 6 chefes.
- **Problemas vistos e não corrigidos nesta etapa** (estão na matriz do estudo visual):
  - avisos da partida vazando por cima dos painéis;
  - orbes de XP em massa;
  - números de dano empilhados;
  - silhueta igual dos chefes.

## Pendências do proprietário

- Decidir os vereditos:
  - ProtonScatter **não** como dependência (talvez no editor, no futuro);
  - Sound Manager **não** agora (ideias para o próprio `SoundBank`).
- Aprovar ou mudar a identidade visual proposta ("Ecos sobre a penumbra"): paleta reservada, fogo × sangue e silhuetas.
- Escolher a próxima etapa curta de legibilidade (matriz do estudo visual).
- Dizer se aceita arte ou música externa CC0 no futuro.
- Testar a prévia num celular de verdade:
  - uma partida na Planície e outra na Necrópole, para olhar a decoração e o halo do chefe;
  - opcional: abrir os protótipos localmente (instruções nos relatórios deles).
