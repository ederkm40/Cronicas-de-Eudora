# Estado atual do projeto

*Atualizado pelo Claude Code a cada entrega. Última atualização: 03/12/2026, correção pós-merge da 0.5-alpha (branch `claude/bold-clarke-aixtws`, PR #16 em revisão).*

| | |
|---|---|
| **Versão oficial** | a do `main`: 0.4-alpha "O Despertar de Eudora" com a manutenção pós-0.4 e o menu inicial (0.5-alpha Parte 1, PR #14) |
| **Commit do `main`** | `b660865`: 0.5-alpha integrada (PR #15). **O CI desse commit falhou no smoke test e não publicou**; a versão publicada continua a do `7954a67` (menu inicial, PR #14) |
| **Publicado** | jogo e Wiki oficiais do `7954a67` (https://ederkm40.github.io/Cronicas-de-Eudora/ e `/wiki/`). Nada da 0.5-alpha está publicado. A build oficial é a de produção, **sem** a ponte de testes (decisão 0011) |
| **Proteção da `main`** | checks obrigatórios: `Testar e exportar` e `Publicar` |
| **Etapa em revisão** | correção pós-merge da 0.5-alpha (seção "Correção pós-merge" de `docs/versoes/0.5-alpha-expansao/RELATORIO.md`): smoke test, partida sem classe original, laços com mortes em cadeia. PR e prévia: ver a seção "PR desta etapa" |
| **Fase** | 1, protótipo |

## PR desta etapa

- PR da correção: https://github.com/ederkm40/Cronicas-de-Eudora/pull/16
- Prévia: https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-16/ (verificada no ar pelo workflow no commit `398e307`; CI verde: Playwright QA 33 aprovados e 3 pulados, produção 11 aprovados e 1 pulado, WebGL 2 em Mesa/llvmpipe)
- PR da expansão (integrado em `b660865`): https://github.com/ederkm40/Cronicas-de-Eudora/pull/15. Prévia verificada no ar no commit `27c48c4`; CI verde: Playwright QA 33 aprovados e 3 pulados, produção 11 aprovados e 1 pulado. O CI do `main` falhou depois do merge (smoke test).

## No `main`, não publicado: expansão integrada (0.5-alpha)

Tudo `implementado e testado` (testes automáticos). Sem classe, a partida é a original (sem baús, arena original na Planície), conferido pelas simulações de equilíbrio depois da correção. Nada testado em celular físico ou por pessoas. O design é `PROPOSTO_NAO_APROVADO` até o proprietário aprovar.

| Sistema | Arquivos | Situação |
|---|---|---|
| Conteúdo em dados (14 JSON), validador | `data/`, `scripts/content/` | testado (`catalogo`) |
| 12 elementos, 13 estados, 12 reações | `scripts/combat/enemy_status.gd`, `elemental_combat.gd` | testado: cada estado e cada reação (`elementos`) |
| 60 armas em 14 comportamentos, evoluções | `skill_runtime.gd`, `skill_entities.gd`, `weapon_stats.gd`, `weapon_catalog.gd` | testado: todas causam dano (`armas_de_dados`) |
| Ficha por fontes, 33 passivas, defesa | `stat_sheet.gd`, `upgrades.gd`, `player.gd` | testado |
| 12 classes, 36 subclasses, 13 personagens | `scripts/run/run_loadout.gd`, `data/classes.json` | testado: todas, uma a uma (`classes`) |
| Baús, relíquias, equipamento persistente | `chest_offers.gd`, `world_chests.gd`, `scripts/profile/equipment.gd` | testado (`saque_e_equipamento`) |
| 30 inimigos, 5 chefes por bioma, 5 biomas, obstáculos | `enemy_types.gd`, `enemy_manager.gd`, `boss_controller.gd`, `world_obstacles.gd`, `run_expansion.gd` | testado: todos os biomas (`perfil_e_mundo`) |
| Dificuldades, maldições, missões, conquistas, maestria, bestiário, cosméticos | `run_setup.gd`, `run_rewards.gd`, `player_profile.gd` | testado |
| Save v2 (perfil) | `meta_progress.gd`, `player_profile.gd` | testado: migração, versão futura, perfil inválido |
| Menu: Personagens, Missões, Equipamento, Coleção | `scripts/ui/`, `main_menu.gd` | testado (`interface_expansao`); Playwright no CI |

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

- Expansão: equilíbrio provisório (classes com invocação sobem de nível muito mais rápido); `balance_simulation.gd` sem modo com classe; elites não deixam baú; formas provisórias.
- `EnemyManager`: 848 linhas e 19 de 20 métodos públicos depois da expansão.
- Não testado em celular físico nem por pessoas; FPS no celular não medido. O custo de CPU por quadro subiu de 10 a 20% em média e cerca de 33% no p99 em relação à 0.3.
- Equilíbrio medido só com piloto automático.
- Ações contextuais (mobile) continuam não implementadas.
- Orbes distantes ficam no chão.
- Sem arte final; som provisório.

## Estado dos testes

- Correção pós-merge: 171 testes, 5.435 verificações, 0 falhas; smoke sem classe 10/10; smoke com as 12 classes × 5 biomas 60/60 (3 mortes depois dos 40 s, avisadas); simulações longas sem erro; equilíbrio idêntico ao `7954a67`. CI do PR #16 verde (mesmos números, Playwright QA 33/3 pulados, produção 11/1 pulado).
- Expansão: `docs/versoes/0.5-alpha-expansao/RELATORIO.md`. Local: 168 testes do Godot, 5.391 verificações, 0 falhas; smoke (sem classe e com `--classe=mago --bioma=brejo`), simulação longa (sem e com classe) e balanceamento (dps, partida, chefe) OK; Wiki, site e catálogos OK.
- Parte 1 do menu: `docs/versoes/0.5-alpha-parte-1/RELATORIO.md`. Local: 86 testes do Godot, 4.704 verificações, 0 falhas; smoke (pelo menu) e simulação longa OK. Playwright no CI: QA 33 aprovados e 3 pulados; produção 11 aprovados e 1 pulado.
- Históricos: `docs/versoes/manutencao-pos-0.4/`, `0.4-alpha/`, `0.3-alpha/` e `manutencao-pos-0.3/` (não repetidos nem alterados).
