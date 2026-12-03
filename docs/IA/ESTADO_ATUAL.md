# Estado atual do projeto

*Atualizado pelo Claude Code a cada entrega. Última atualização: 03/12/2026, PR #21 integrado; workflow pós-merge ainda em execução.*

| | |
|---|---|
| **Versão oficial** | **0.5-alpha** "Expansão integrada" (PRs #15 e #16; Wiki e changelog no PR #17; README no PR #18) |
| **Commit do `main`** | `2565e41` |
| **Publicado** | jogo e Wiki oficiais da 0.5-alpha (https://ederkm40.github.io/Cronicas-de-Eudora/ e `/wiki/`). Build de produção **sem** a ponte de testes (decisão 0011) |
| **Proteção da `main`** | checks obrigatórios: `Testar e exportar` e `Publicar` |
| **Etapa integrada, publicação pendente** | 0.6-alpha: identidade das classes, combate avançado e builds (`docs/versoes/0.6-alpha/RELATORIO.md`, decisão 0018) |
| **Fase** | 1, protótipo |

## PR desta etapa

- PR da 0.6-alpha: https://github.com/ederkm40/Cronicas-de-Eudora/pull/21
- Prévia: https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-21/ (Wiki: https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-21/wiki/)
- CI do PR verde no commit `f44aa37`: 199 testes, 5.700 verificações, 0 falhas; dois smoke tests e simulação longa OK; Playwright QA 33 aprovados e 3 pulados, produção 11 aprovados e 1 pulado, nos três perfis (computador, celular em pé, celular deitado), WebGL 2 em Mesa/llvmpipe; prévia verificada no ar pelo workflow; PR integrado no commit `2565e41`, com workflow pós-merge ainda em execução.

## Em revisão, não publicado: 0.6-alpha

Tudo `implementado e testado` (testes automáticos). Design `PROPOSTO_NAO_APROVADO`. Sem classe, a partida continua idêntica ao `main` (três simulações de referência iguais).

| Sistema | Arquivos | Situação |
|---|---|---|
| Recurso e habilidade de classe (12), posto, recarga, disparo na esquiva | `scripts/run/class_mechanics.gd`, `skill_runtime.gd` (`set_ability`, `cast`), `data/classes.json` (`mecanica`) | testado: cada classe (`identidade_das_classes`) |
| Especialização das 36 subclasses; efeitos `habilidade` (com gatilho), `postura`, `ganho_de_carga` | `data/classes.json` (`especializacao`), `run_loadout.gd` | testado: cada subclasse |
| Invocações temporárias, barreira e transformação sob demanda | `skill_entities.gd`, `skill_runtime.gd` | testado |
| 22 sinergias de build, 6 essências de elite | `data/builds.json`, `build_synergies.gd`, `run_build.gd` | testado (`builds_e_recompensas`) |
| Baú de elite (3 escolhas, raridade pelo risco), baús do tempo a 120 s com classe | `chest_offers.gd`, `run_expansion.gd` | testado |
| HUD (medidor), pausa (build), cartões (dicas), resultados | `hud.gd`, `pause_menu.gd`, `level_up_offers.gd` | testado (Godot); Playwright no CI |
| Modo `classes` da simulação de equilíbrio e resumo | `tests/balance_simulation.gd`, `tests/class_balance.gd`, `tools/balanco/resumo_classes.py` | usado: 200+ partidas nesta etapa |
| Correções: cascata de explosões, habilidade no meio do golpe | `run_loadout.gd` (`_in_burst`), `class_mechanics.gd` (fila) | testado |

## Publicado: expansão integrada (0.5-alpha)

| Sistema | Arquivos | Situação |
|---|---|---|
| Conteúdo em dados (15 JSON com `builds.json` da 0.6), validador | `data/`, `scripts/content/` | testado (`catalogo`) |
| 12 elementos, 13 estados, 12 reações | `enemy_status.gd`, `elemental_combat.gd` | testado (`elementos`) |
| 60 armas em 14 comportamentos, evoluções | `skill_runtime.gd`, `skill_entities.gd`, `weapon_stats.gd`, `weapon_catalog.gd` | testado (`armas_de_dados`) |
| Ficha por fontes, 33 passivas, defesa | `stat_sheet.gd`, `upgrades.gd`, `player.gd` | testado |
| 12 classes, 36 subclasses, 13 personagens | `run_loadout.gd`, `data/classes.json` | testado (`classes`) |
| Baús, relíquias, equipamento persistente | `chest_offers.gd`, `world_chests.gd`, `equipment.gd` | testado (`saque_e_equipamento`) |
| 30 inimigos, 5 chefes por bioma, 5 biomas | `enemy_types.gd`, `enemy_manager.gd`, `boss_controller.gd`, `world_obstacles.gd` | testado (`perfil_e_mundo`) |
| Dificuldades, maldições, missões, conquistas, maestria, bestiário, cosméticos | `run_setup.gd`, `run_rewards.gd`, `player_profile.gd` | testado |
| Save v2 (perfil) | `meta_progress.gd`, `player_profile.gd` | testado |
| Menu: Personagens, Missões, Equipamento, Coleção | `scripts/ui/`, `main_menu.gd` | testado; Playwright no CI |

## Sistemas do jogo (no `main`)

| Sistema | Arquivo | Situação |
|---|---|---|
| Joystick flutuante, WASD e setas, retomada depois da pausa | `floating_joystick.gd`, `player.gd` | publicado |
| Câmera isométrica | `camera_rig.gd` | publicado |
| Orbes, progressão, 6 melhorias, level-up com pausa | `xp_orbs.gd`, `progression.gd`, `upgrades.gd`, `level_up_panel.gd` | publicado |
| Raio arcano, Aura de brasas, Lâmina orbital | `weapon_catalog.gd`, `arsenal.gd`, `auto_weapon.gd`, `aura_weapon.gd`, `orbit_blades.gd` | publicado |
| Ofertas com armas, troca e bloqueio | `level_up_offers.gd` | publicado |
| 5 tipos de inimigo e mistura por tempo | `enemy_types.gd`, `enemy_manager.gd`, `enemy_renderer.gd` (desenho), `enemy_projectiles.gd`, `ground_effects.gd` | publicado |
| Sentinela do Eco aos 10 min | `boss_controller.gd` | publicado |
| Esquiva (duplo toque e Espaço) | `floating_joystick.gd`, `player.gd` | publicado |
| Vitória, derrota, resultados, reinício limpo | `main.gd`, `results_screen.gd`, `run_stats.gd` | publicado |
| Ecos e 4 melhorias permanentes, save validado | `meta_progress.gd` | publicado |

## Menu inicial (0.5-alpha Parte 1, PR #14, no `main`)

| Sistema | Arquivo | Situação |
|---|---|---|
| Menu inicial: JOGAR, Personagens, Missões, Loja, Configurações; cena inicial do jogo | `main_menu.gd`, `scenes/menu.tscn` | implementado e testado (Godot e Playwright no CI); não testado em celular físico |
| Voltar único: Esc, Android, navegador (não sai mais da página) | `back_navigation.gd` | implementado e testado (Playwright `page.goBack()`); não testado em celular físico |
| Configurações e loja compartilhadas | `settings_panel.gd`, `shop_panel.gd` | implementado e testado |
| Pacote personagem + missão para a partida | `run_setup.gd` | só os atuais (`padrao`) |
| Encerrar partida (pausa), Voltar ao menu (resultados) | `pause_menu.gd`, `results_screen.gd`, `main.gd` | implementado e testado |
| Botão de pausa visível e estilo comum de botões | `ui_style.gd`, `hud.gd` | implementado; o proprietário não tinha achado o botão antigo |

## 0.4-alpha (PR #10, publicado)

Mecânicas novas: **propostas experimentais** até o proprietário dizer que ficam (o merge integrou o código). A personalização mobile já era aprovada.

| Sistema | Arquivo | Situação |
|---|---|---|
| Pausa com configurações (mão, joystick fixo/flutuante, tamanho, altura, som, tremor, números), salvas em `user://configuracoes.json`; modo canhoto espelhado | `pause_menu.gd`, `game_settings.gd`, `hud.gd`, `floating_joystick.gd` | implementado e testado (Godot e Playwright, 3 perfis); **não testado em celular físico** |
| Som procedural (12 sons), números de dano (chefe e elites), estouro por abate, tremor | `sound_bank.gd`, `combat_feedback.gd`, `game_feel.gd`, `camera_rig.gd` | implementado e testado; **som não ouvido por pessoa** |
| Evoluções: Raio em cadeia, Coroa de cinzas, Vendaval de lâminas; Pacto do eco | `weapon_catalog.gd`, `arsenal.gd`, `level_up_offers.gd`, armas, `upgrades.gd` | implementado e testado |
| Estados: queimadura, lentidão, empurrão, escudo, vulnerabilidade | `enemy_manager.gd` | implementado e testado |
| Tecelão, Semeador (poças), elites Veloz/Blindado/Gerador | `enemy_types.gd`, `enemy_manager.gd`, `hazard_zones.gd` | implementado e testado |
| Chefe atordoado depois da investida (+50%) e Prisão de ecos | `boss_controller.gd` | implementado e testado; o piloto venceu 3/3 (pode ter ficado fácil) |
| Eventos: elites, Fenda do Eco, Maré e Calmaria | `event_director.gd` | implementado e testado; fenda não medida (o piloto não entra) |
| Câmera deitada com 11 m de altura visível | `camera_rig.gd` | implementado; não testado em aparelho |

## Incompleto, ausente e limitações

- Equilíbrio das classes medido só com piloto automático (2 sementes, variação grande).
  - Diferença de poder vem das armas da 0.5 de área contra a horda densa.
  - Mago, Assassino e Engenheiro morrem cedo nos biomas difíceis.
- Com classe, o orbe fundido (limite de 400 orbes) pode dar dezenas de níveis de uma vez: até 41 numa simulação. Decisão do proprietário pendente (orbes distantes).
- Partida com classe muito mais forte que a original (abates e níveis); os baús do tempo passaram a 120 s para conter a inflação.
- `EnemyManager`: 848 linhas e 19 de 20 métodos públicos (não mudou na 0.6).
- Não testado em celular físico nem por pessoas; FPS no celular não medido.
- Ações contextuais (mobile) continuam não implementadas.
- Sem arte final (as habilidades usam os efeitos das armas); som provisório.

## Estado dos testes

- 0.6-alpha (local): **199 testes, 5.700 verificações, 0 falhas**; smoke sem classe e com `--classe=mago --bioma=brejo` OK; simulação longa sem classe e com `--classe=druida` OK; equilíbrio sem classe idêntico ao `main` `52ecb6e` (dps, partida, chefe); `gdlint`/`gdformat` OK; Wiki, site e catálogos OK. Playwright no CI: QA 33/3 pulados, produção 11/1 pulado.
- 0.5-alpha: `docs/versoes/0.5-alpha-expansao/RELATORIO.md` (171 testes no fechamento do PR #16).
- Históricos: `docs/versoes/` (não repetidos nem alterados).
