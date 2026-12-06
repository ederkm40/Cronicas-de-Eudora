# Continuidade: como outra IA assume o projeto

> Estado atualizado em 05/12/2026: a versão oficial é a **0.11-alpha — Fundação técnica**, integrada pelo PR #38 no commit `cd37882` e publicada no GitHub Pages. O jogo e a Wiki oficiais foram confirmados no ar. A música aguarda aprovação de ouvido do proprietário e o teste em celular físico continua pendente; essas pendências não bloqueiam a publicação. Ver `docs/versoes/0.11-alpha/RELATORIO.md`.
>
> **Antes de pesquisar, instalar ou propor qualquer addon**, leia `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`: o que já foi avaliado, a decisão e o gatilho para reabrir. Não refaça pesquisas nem reabra ferramentas descartadas sem argumento novo. A auditoria mais recente (06/12/2026, depois da 0.11) está em `docs/ferramentas/AUDITORIA_TECNICA_INFRAESTRUTURA.md`; a que originou a 0.11 é `docs/ferramentas/AUDITORIA_E_PLANO_INFRAESTRUTURA.md` (histórico). Nunca confunda "o autor declara" com "testamos", nem "pesquisado" com "aprovado". Dependência nova = procedimento de 12 itens do registro + entrada em `data/licencas.json` **antes** de usar (o CI reprova o que não estiver lá).
>
> **Antes de planejar uma etapa de gameplay**, leia `docs/design/REFERENCIAS_DE_INSPIRACAO.md` e o estudo comparativo mais recente (`docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md`). As cinco referências fazem parte da filosofia do projeto.

## Último estado validado

- **0.12-alpha em PR (06/12/2026, `TESTADO`, sem merge).** Decisão 0024. Relatório `docs/versoes/0.12-alpha/RELATORIO.md`.
  - **Otimização só se for exata.** Prove com `tests/suites/robustez.gd` (equivalência) e, se mexer em inimigos ou estados, com a partida de sorteio fixo (antes contra depois, mesmo hash; método no relatório, seção 4). Cenários com lacaios não se repetem bit a bit (`MinionArmy._slot` usa o relógio real).
  - **Medir desempenho:**
    - os 7 cenários: `GODOT=<godot> bash tools/desempenho/medir_cenarios.sh <pasta> 1366x768`, depois `python3 tools/desempenho/resumir_cenarios.py <pasta> --antes <outra>`;
    - **para antes e depois, intercale** (antes, depois, antes…), sem tela, e olhe o tempo **por sistema** (`sistemas_ms`). A máquina chega a variar 1,68× entre rodadas; comparar em sequência mede a máquina.
  - **Comparador:** INCONCLUSIVO quando a CPU, os núcleos ou a calibração (±15%) mudam. A linha de base 0.12 proposta (CI do PR #42, commit `ff05b35`) está em `docs/versoes/0.12-alpha/desempenho/linha_de_base_proposta.json`; para adotá-la, o proprietário a renomeia para `docs/versoes/0.12-alpha/desempenho/linha_de_base.json`; o workflow pega a mais recente sozinho.
  - **Sistema novo com `_process`:** renomeie para `_tick` e envolva com `SystemTimings.begin()`/`end(&"<grupo>", clock)`.
  - **Inimigos:**
    - comportamento de tipo novo vai em `EnemyBehaviors`;
    - a grade fica em `EnemyGrid`;
    - atributos de tipo são lidos pelos caches `_k_*` do `EnemyManager` (preenchidos em `_append`). Se um tipo mudar de atributo no meio da partida, limpe o cache.
  - **Lacaios:** alvos, dano sofrido e iscas ficam em `MinionTargeting`. Use `_arch(m)` e `_base_color(m)` em vez de `MinionArmy.archetype(...)` no laço do quadro.
  - **Cenário "padrao"** (`stress_scenarios.gd`) é a linha de base do CI: não mude os números dele.

- **Auditoria técnica pós-0.11 (06/12/2026, PR aberto, só documentação).**
  - **Tempo de quadro no CI não serve de orçamento rígido:** o mesmo jogo deu de 14,8 a 24,8 FPS no perfil computador em 5 rodadas. Para julgar mudança de desempenho, compare **na mesma rodada** (com e sem a mudança) ou use draw calls e objetos, que são estáveis.
  - **Música:** gerar custa ~1 s de CPU e 2 a 7 MB por peça (medido). Antes de criar trilhas por bioma, faça a geração sob demanda.
  - **`minion_army.gd` (947 linhas) e `enemy_manager.gd` (927 linhas, 20 métodos públicos)** estão perto dos limites do `gdlint` (1.000 linhas, 20 métodos). Divida antes de crescer.
  - **GDExtension na Web** custa +6,1 MB de `.wasm` do motor (templates 4.7.2). Nenhuma ferramenta nativa entra sem uma prova desse custo.

- **0.11-alpha publicada (PR #38, commit `cd37882`).** Decisão 0023.
  - **Licenças:** tudo que vai para o jogo ou para o repositório e não é nosso entra em `data/licencas.json`. `python3 tools/licencas/verificar_dependencias.py` precisa dar OK. A tela Licenças lê o manifesto e o motor; não escreva licenças à mão na interface.
  - **Desempenho:** depois de mudar renderização, inimigos, efeitos ou lacaios, rode `GODOT=<godot> bash tools/desempenho/medir_local.sh <pasta>` e compare com `comparar_desempenho.py <linha_de_base> <pasta>`. No CI vale a linha de base `docs/versoes/0.11-alpha/desempenho/linha_de_base.json` (ambiente Mesa llvmpipe). Para atualizar a linha de base de propósito, copie `linha_de_base_proposta.json` do artefato "desempenho" e registre o motivo no relatório.
  - **A cena de estresse não tem `class_name`** e fica fora da produção (`exclude_filter`). Não a referencie de scripts do jogo.
  - **Som novo:** entradas em `SoundBank.CATEGORY_OF`, `LENGTHS`, `VOLUME_DB` (e `MIN_GAP`, se precisar) e uma função `_wave_<nome>`, ou `register()` em tempo de execução. Nunca crie `AudioStreamPlayer` solto: use o banco (players fixos) e o barramento certo (`AudioBuses`).
  - **Música:** composição só em `data/musica.json` (peças, camadas, estados, prioridades). Um estado novo = entrada em `estados` + regra em `MusicCues.desired_state()` + teste em `tests/suites/audio.gd`. Um instrumento novo = código em `MusicSynth`. A música aguarda a aprovação de ouvido do proprietário.
  - **Arrays empacotados são copiados ao escrever:** em laços de síntese, tire o buffer do dicionário antes de escrever e devolva depois (ver `MusicSynth`); do contrário o custo explode.
  - **godot-debug-menu descartado;** não reabrir sem argumento novo (ver `prototipos/debug_menu/README.md`).

- **0.10-alpha publicada, versão anterior (PR #35; smoke corrigido no PR #36).** Decisão 0022. Sem gameplay novo.
  - **Decoração do chão = dados.** Uma peça existente vai em `"decoracao"` do bioma (`data/biomas.json`). Uma peça nova entra em `BiomeDecor.PIECES` e `piece_mesh()`, com um teste em `tests/suites/ambiente_visual.gd`. Nunca use o gerador aleatório global na decoração: ela mudaria hordas e ofertas (há teste).
  - **Addon novo = protótipo isolado primeiro:**
    - `prototipos/<nome>/` como projeto separado;
    - `preparar.sh` com commit fixo, addon fora do git;
    - bateria `--auto`/`?auto=1` com JSON;
    - relatório com veredito.

    Não ponha addon de terceiros em `scripts/` nem em `addons/` do jogo sem aprovação: o CI passa `gdformat` em todo `.gd` alterado, e a nossa exportação Web está com `extensions_support=false` e `thread_support=false` (GDExtension na Web exigiria mudar a exportação do jogo inteiro).
  - **Vereditos propostos:**
    - ProtonScatter não entra no jogo (thread na Web, draw calls);
    - Sound Manager não agora (música gerada em código não troca, players sem teto).

    Música e volumes, quando aprovados, vão no próprio `SoundBank`, usando a `MusicaNativa` do protótipo.
  - **Próximas melhorias de legibilidade** (matriz do estudo visual): avisos atrás dos painéis, orbes discretos em massa, números de dano por faixa e silhueta dos chefes.
  - **Capturas reais:** `tests/captura_telas.gd` aceita `--classe`, `--bioma`, `--inimigos` e os estados `exercito`/`chefe_exercito`.

- **0.9-alpha publicada (PR #30).** Decisão 0021. Design ainda `PROPOSTO_NAO_APROVADO`.
  - **Lacaio novo = dados.** Uma entrada em `data/invocacoes.json`, com um comportamento existente: corpo a corpo, atirador, conjurador, espectro, guardião, estandarte, devorador, explosivo, ceifador ou lanterna. Depois, uma arma com `"comportamento": "lacaio"` e `"lacaio": "<tipo>"`.
  - **Comportamento de lacaio novo = código** em `MinionBehaviors` (não em `MinionArmy`, que tem cerca de 930 linhas), mais uma entrada em `ContentValidator.MINION_BEHAVIORS` e um teste em `tests/suites/lacaios.gd`. Uma forma nova vai no `MinionRenderer`.
  - **Regra nova** (efeito `lacaios`): exige código em `MinionArmy`, uma entrada em `MinionArmy.RULES`, o texto em `REGRAS_LACAIOS` (`tools/catalogo/gerar_catalogos.py`) e um teste.
  - **Nunca deixe um lacaio gerar restos** nem um revenante gerar outro: é a trava contra laço infinito, e há teste para ela.
  - **Os inimigos não conhecem os lacaios.** O exército escreve `decoys` e `hunt_points` no `EnemyManager` e fere os inimigos pela interface pública. Não ponha lógica de lacaio no `EnemyManager`; ele está no limite de 20 métodos públicos.
  - **Chefe com ritual:** `ATTACK_IDS["ritual"]` existe, mas o Ritual não está em `ATTACKS`, para a Sentinela não mudar. Um chefe novo o usa listando `"ritual"` nos dados.
  - **Ganho de fragmentos:** talvez generoso (2 marés em 60 s no smoke). É o primeiro ajuste candidato, em `data/invocacoes.json`.

- **0.8-alpha publicada (PR #28, commit `a427fdd`):**
  - seleção com fonte única (`SelectionInfo` + `SummaryCard`);
  - menu por largura (coluna de 500 em pé, resumo ao lado em tela larga);
  - eventos regionais em dados nos Picos e na Caldeira;
  - fases dos chefes lidas de `data/chefes.json` (3ª fase com Onda de choque);
  - `ChallengeChest`.

  Decisão 0020. Publicação confirmada pelo workflow #47321123103.
- **Resumo de personagem ou missão:** toda informação nova entra em `SelectionInfo`, nunca nos painéis. Nunca leia o padrão de `@export` com `get_property_default_value()`: no jogo exportado vem 0. Use uma constante.
- **Telas do menu:** a suíte `telas_menu` confere 7 telas × 7 resoluções. Um controle novo no menu precisa de fonte ≥ 20 e botão ≥ 64 lógicos.
- **Região nova com coleta e perigo = só dados** (chaves `coleta`, `bolhas.lento`/`queimadura`, `sucesso`/`falha` em `evento_regional`). Um chefe com mais fases também é só dados, enquanto usar ataques existentes.

- **Versão oficial:** 0.9-alpha — A Arte dos Mortos, publicada no GitHub Pages. A implementação entrou pelo PR #30 (`2118564`); a sincronização documental entrou pelo PR #31 (`5f6655f`). O workflow #47373699180 confirmou respostas HTTP 200 para o jogo, os arquivos de produção e a Wiki.
- **`main` após documentação:** PR #25 integrado no commit `fd6062e9fbf2c56e2569c338aba44470cba507c6`; workflow #47258389454 valida a republicação da Wiki e do site.
- **PR #23:** integrado. A 0.7-alpha inclui:
  - HUD responsivo por modo de tela (`UiLayout`), arsenal em ícones e painel de detalhes da build;
  - configurações v2 com acessibilidade;
  - vertical slice: ressonância do Mago e evento Lírios do eco no Brejo;
  - save v3.

  Decisão 0019; relatório em `docs/versoes/0.7-alpha/`. O design das mecânicas novas continua `PROPOSTO_NAO_APROVADO` até aprovação do proprietário.
- **HUD: todo bloco novo entra em `Hud.key_controls()`.**
  - A suíte `hud_responsivo` e o `hud.spec.js` conferem, em 7 resoluções, que os blocos ficam na tela, não se cobrem e têm texto ≥ 10,5 px reais.
  - Painéis novos medem a área visível em `_fit()`. Nunca assuma 720×1280: o `UiLayout` muda `content_scale_factor` com a janela e a escala do jogador.
  - Texto no HUD: fonte mínima de 20 lógicos.
- **Ver as telas de verdade:** `tests/captura_telas.gd` com `xvfb-run` e `--rendering-driver opengl3`. Sem tela, o Godot não renderiza.
- **Região de referência = dados** (`evento_regional`, `ambiente`, `som_ambiente`, `reliquia_regional` em `data/biomas.json`). Um tipo de evento diferente de lírios e bolhas precisa de código no `RegionEvent` (ou numa classe irmã) e de testes.
- **Ressonância = dados** (`mecanica.ressonancia`). Os ecos são habilidades virtuais `res:<elemento>`; ids com ":" não contam golpes.
- **Mecânica de classe = dados.** Uma habilidade nova é uma entrada no formato de arma em `mecanica.habilidade` ou num efeito `habilidade` com `gatilho`; não crie um script por habilidade. Uma fonte de ganho ou um gatilho novo precisa de código em `ClassMechanics` e de entrada nas listas do `ContentValidator`.
- **Ganchos de combate não podem matar no meio do golpe.** `ClassMechanics` põe a habilidade numa fila e solta no quadro seguinte. Faça o mesmo com qualquer efeito novo disparado por sinal de abate, reação ou acerto.
- **Equilíbrio com classe:** `balance_simulation.gd --modo=classes` + `tools/balanco/resumo_classes.py`. Compare lotes com o mesmo plano (classes, subclasses, sementes) e lembre que 2 sementes variam muito.
- **O plano antigo das Partes 2 a 4 do menu** (personagens, missões, loja ampliada) foi absorvido pela expansão: classes e personagens, missões, biomas, dificuldades, maldições, equipamento, cosméticos e coleção já estão no menu.
- **Conteúdo novo vai em `data/*.json`.** Depois de mudar dados, rode `python3 tools/catalogo/gerar_catalogos.py` (o CI confere com `--verificar`) e os testes. Um comportamento novo de arma ou de inimigo precisa de código e teste.
- **Partida sem classe = jogo original.** Não quebre isso: as simulações de equilíbrio e muitos testes antigos dependem disso. Sem classe não há baús e a Planície usa a arena original (`RunExpansion.is_original_arena()`). Para conferir, rode `balance_simulation.gd` nos três modos no `main` antigo e na branch, lado a lado: comparar com uma rodada da própria branch não prova nada (erro cometido no PR #15).
- **Laços sobre inimigos:** uma morte pode matar outros no mesmo quadro (explosões, reações), e `_remove` troca índices. Confira `i < enemies.count` antes de cada acesso num laço que guardou índices.
- **Smoke test:** o roteiro termina resolvendo todas as escolhas (level-up e baú) e confere que a partida voltou a correr. Um sistema novo que abra painel ou pause a partida precisa entrar em `_choices_pending()`.
- **Mecânicas da 0.4 e todo o conteúdo da expansão:** design `PROPOSTO_NAO_APROVADO` até o proprietário dizer o que fica.
- **Proteção da `main`:** checks `Testar e exportar` e `Publicar`. Mantenha esses nomes de job.
- **Branch da sessão:** a `claude/bold-clarke-aixtws` foi reaproveitada depois dos merges dos PRs #14 e #15 (squash). O `main` foi unido por merge (`b7de00f`, `b1f3682`), sem mudar arquivos, porque o `push --force` é bloqueado.

## Onde procurar antes de criar algo

1. **Código** (`scripts/`): a fonte de verdade sobre o que existe.
2. **`docs/TECNICO.md`**: como o que existe funciona, com os números.
3. **`docs/ROADMAP.md`**: o que está aprovado para entregar.
4. **`docs/design/DOCUMENTO_MESTRE_SISTEMAS.md`** e **`docs/design/catalogos/`**: design de todos os sistemas, com estados independentes de design (`PROPOSTO_NAO_APROVADO`, `APROVADO`, `REJEITADO`, `SUBSTITUÍDO`), implementação e validação. **Não autoriza implementar.** Consulte antes de propor um sistema, para não duplicar. Ao implementar algo, atualize os estados e os números a partir do código.
5. **`docs/decisoes/`**: decisões técnicas (0001–0021).
7. **`docs/design/REFERENCIAS_DE_INSPIRACAO.md`**: as cinco referências de inspiração e a regra de consulta.
6. **`data/*.json`** e **`docs/design/catalogos/40-expansao-dados.md`** (gerado): todo o conteúdo da expansão.

## Decisões importantes (detalhes em `docs/decisoes/`)

1–9: Godot 4.7.2/Compatibility/Web sem threads; projeto em texto; arrays + MultiMesh; pausa nativa; melhorias recalculadas; `gh-pages` com prévias; Wiki própria; Claude desenvolve e ChatGPT documenta; QA só no CI.
10. Arquitetura do combate 0.3 (item 9, a ponte por `?teste=1`, substituído pela 0011).
11. Build de produção (preset `Web`) sem a ponte de testes; build `Web QA` só no CI para o Playwright.
12. Gameplay da 0.4: estados em arrays do `EnemyManager`, um ponto de entrada para o dano (`_hurt`), evoluções como dados, `EventDirector` separado, configurações em arquivo próprio, som gerado no código.
13. O `EnemyManager` ganha classes auxiliares: o desenho fica no `EnemyRenderer` (arrays passados só para leitura, uma chamada por quadro); auxiliares nunca leem membros com `_` de outra classe.
14. Menu inicial em cena própria (`menu.tscn`, cena inicial); a escolha vai para a partida por `RunSetup.current` (`static`); `SettingsPanel`, `ShopPanel` e `UiStyle` compartilhados; `BackNavigation` junta Esc, voltar do Android e voltar do navegador.
15. Conteúdo em dados (`ContentDB`, `ContentValidator`), Wiki e catálogo gerados dos dados.
16. Estados em arrays (`EnemyStatus`), dano elemental por `ElementalCombat.strike`, ficha por fontes (`StatSheet`), armas por comportamento (`SkillRuntime`), expansão num nó (`RunExpansion`); baú nunca abre junto do level-up.
17. Save v2 com `perfil` (`PlayerProfile`), migração da v1, versão futura somente leitura.
18. Habilidade de classe como arma virtual (`SkillRuntime.set_ability/cast`), `ClassMechanics`, especialização em dados, efeitos com gatilho, sinergias em `data/builds.json`, baú de elite só com classe.
19. HUD responsivo por modo de tela (`UiLayout`), configurações v2 (acessibilidade), ressonância e evento regional em dados, relíquias regionais e de classe, save v3.
20. Seleção com fonte única (`SelectionInfo`), menu por largura, fases dos chefes e eventos regionais em dados, `ChallengeChest`; save continua v3 (contadores `missao_<id>`).
21. Lacaios como exército próprio (`MinionArmy`, `MinionBehaviors`, `MinionRenderer`), fora do `EnemyManager`; tipos, fragmentos e restos em `data/invocacoes.json`; efeito `lacaios` com regras; estado `RITUAL` do chefe; save continua v3.

## Pendências

- 0.8 (PR #28): aprovar ou mudar eventos e relíquias dos Picos e da Caldeira, 3ª fase dos chefes, Onda de choque e Baú do desafio; testar a prévia no celular; merge só com autorização. Planície e Santuário seguem sem evento regional.
- 0.7: as mecânicas novas permanecem `PROPOSTO_NAO_APROVADO` no eixo de design até decisão do proprietário. Teste humano em aparelhos físicos segue adiado. (Na 0.8, a Coleção passa a mostrar a região das relíquias regionais e Picos e Caldeira ganham eventos.)
- Decisão do proprietário sobre cada mecânica experimental da 0.4.
- Teste com pessoas em celulares físicos (equilíbrio, chefe — o piloto venceu 3/3 na 0.4 —, fenda, botão de pausa, joystick fixo, som) e FPS com a horda cheia.
- Classes: aprovar ou mudar mecânicas, especializações, sinergias, essências e baú de elite (design `PROPOSTO_NAO_APROVADO`); equilibrar o arsenal da 0.5 (armas de área contra a horda) com mais sementes e teste com pessoas; arte das habilidades e dos inimigos novos.
- `EnemyManager`: 19 de 20 métodos públicos, 848 de 1.000 linhas. Um sistema de inimigos grande deve vir numa classe auxiliar (decisão 0013).
- Orbes distantes ficam no chão e, com classe, o orbe fundido pode dar dezenas de níveis de uma vez (até 41 numa simulação): falta o proprietário decidir (sumir, fundir, puxar de longe ou limitar níveis por coleta).
- Nomes e quantidades da expansão dependem da aprovação do proprietário.
- Pesquisa nas fontes de referência do Documento Mestre (seção 38): ainda não consultadas.
- Wiki e changelog (ChatGPT): dados em `ENTREGA_PARA_CHATGPT.md`.

## Restrições

- Custo zero; dependências de desenvolvimento só no CI e fixadas; nada externo no jogo publicado.
- Nunca trabalhar no `main` nem fazer merge.
- Não alterar equilíbrio, conteúdo ou progressão sem uma etapa de gameplay aprovada. (A etapa 3 foi uma etapa de gameplay pedida pelo proprietário.)
- Testes usam arquivos próprios: `MetaProgress.path` e `GameSettings.path`. Testes que abrem `main.tscn` direto recebem a escolha padrão (`RunSetup.take()`); os do Playwright abrem a partida tocando em JOGAR.
- Na sessão do Claude Code na nuvem: API do Pages, GraphQL, PyPI e npm podem estar bloqueados; `*.github.io` não abre; `push --force` e `git reset --hard` podem ser bloqueados. Use REST, Actions e logs.

## Comandos de teste

Ver `AGENTS.md`. No CI, o Playwright roda duas vezes: na build Web QA e na build de produção. Para rodar localmente, exporte as duas (`construir_parte.sh` e `construir_qa.sh`) e use `E2E_MODO=qa` ou `E2E_MODO=producao`.
