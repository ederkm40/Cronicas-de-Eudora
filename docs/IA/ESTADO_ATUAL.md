# Estado atual do projeto

*Atualizado em 06/12/2026: 0.12-alpha em PR (não publicada). Versão oficial: 0.11-alpha.*

| | |
|---|---|
| **Versão oficial** | **0.11-alpha — Fundação técnica**: publicada após o PR [#38](https://github.com/ederkm40/Cronicas-de-Eudora/pull/38), commit `cd37882`; workflow pós-merge confirmou jogo e Wiki oficiais. Inclui licenças, medição de desempenho e áudio próprio. |
| **Versão anterior** | 0.10-alpha — Auditoria visual (PR #35, commit `c2151ad`; no ar desde o `main` `e491cf8`, workflow #47449311657) |
| **Publicado** | jogo e Wiki oficiais (https://ederkm40.github.io/Cronicas-de-Eudora/ e `/wiki/`). Build de produção **sem** a ponte de testes (decisão 0011) e sem a cena de medição (decisão 0023) |
| **Proteção da `main`** | checks obrigatórios: `Testar e exportar` e `Publicar` |
| **Pendências de validação** | Música `PENDENTE_DE_APROVACAO` (escuta do proprietário); celular físico ainda não testado. A publicação não depende dessas validações. |
| **Ferramentas** | `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md` (fonte principal) com as decisões aprovadas pelo proprietário; Wiki "Ferramentas avaliadas". Nenhum addon de terceiros no jogo |
| **Em análise** | Auditoria técnica pós-0.11 (`docs/ferramentas/AUDITORIA_TECNICA_INFRAESTRUTURA.md`, branch `claude/auditoria-ferramentas-infraestrutura`): nenhuma ferramenta para adotar; FrameGauge proposto para observação; tempo de quadro do CI varia 1,68× entre rodadas idênticas. Propostas `PROPOSTO_NAO_APROVADO` |
| **Em desenvolvimento** | **0.12-alpha — Robustez técnica e desempenho**: `TESTADO`, PR aberto, sem merge. Ver a seção abaixo |
| **Fase** | 1, protótipo |

## Referências de inspiração (diretriz permanente desde a 0.9)

Antes de planejar uma etapa de gameplay, leia `docs/design/REFERENCIAS_DE_INSPIRACAO.md` e `docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md`. São cinco referências: Vampire Survivors, Diablo IV, Path of Exile, Path of Exile 2 e Sobreviventes de Eldora (interna).

## 0.12-alpha: em PR (TESTADO, não publicada)

Relatório: `docs/versoes/0.12-alpha/RELATORIO.md` (números: `desempenho/README.md`). Decisão 0024. **Sem mudança de mecânica, equilíbrio, conteúdo ou save:** estado final idêntico bit a bit em partidas de sorteio fixo, código antigo contra novo.

| Item | Arquivos | Situação |
|---|---|---|
| Música mais barata (−29% de CPU, maior passo ~76 → ~7 ms, −27 MB residuais), mesmo som | `audio/music_synth.gd`, `audio/music_director.gd` | TESTADO (`robustez`, `audio`) |
| 7 cenários de estresse com cargas reais | `benchmark/stress_scenarios.gd`, `benchmark/stress_loads.gd`, `stress_benchmark.gd`, `tools/desempenho/medir_cenarios.sh`, `resumir_cenarios.py` | TESTADO; medidos |
| Tempo por sistema | `system_timings.gd` (+ 29 scripts com `_tick`) | TESTADO |
| Comparação que separa máquina de regressão (CPU, calibração, INCONCLUSIVO) | `tools/desempenho/comparar_desempenho.py`, `desempenho.spec.js`, workflow | TESTADO (15 testes); linha de base 0.12 proposta (`linha_de_base_proposta.json`), à espera do proprietário |
| `EnemyManager` dividido (927 → 676 linhas) | `enemy_manager.gd`, `combat/enemy_behaviors.gd`, `combat/enemy_grid.gd` | TESTADO |
| `MinionArmy` dividido (947 → 864 linhas) | `combat/minion_army.gd`, `combat/minion_targeting.gd` | TESTADO |
| Otimizações exatas (estados com máscara, caches por tipo, grade densa) | `combat/enemy_status.gd`, `enemy_manager.gd`, `combat/minion_army.gd`, `combat/minion_renderer.gd` | TESTADO; A/B intercalado |

## 0.11-alpha: publicada (PR #38, commit `cd37882`)

Relatório: `docs/versoes/0.11-alpha/RELATORIO.md` (e `AUDIO.md`, `desempenho/README.md`). Decisão 0023. `GameSettings` v3 (volumes; migração automática). Perfil sem mudança. Gameplay sem mudança (só sons: baú, derrota, música).

| Item | Arquivos | Situação |
|---|---|---|
| Manifesto de licenças e tela Licenças | `data/licencas.json`, `ui/licenses_panel.gd`, `main_menu.gd` | testado (`fundacao_tecnica`, `telas_menu`) |
| Verificação de dependências (local e CI) | `tools/licencas/verificar_dependencias.py` | testado; OK sem avisos |
| Cena de estresse e métricas | `scenes/benchmark.tscn`, `scripts/benchmark/` | testado; medida nativo e no Chrome (3 perfis) |
| Comparação com linha de base | `tools/desempenho/comparar_desempenho.py`, `desempenho.spec.js`, workflow | testado; a linha de base sai do CI |
| godot-debug-menu | `prototipos/debug_menu/` | **descartado** (prova isolada) |
| Barramentos e volumes | `audio/audio_buses.gd`, `game_settings.gd`, `settings_panel.gd` | testado (`audio`) |
| SoundBank v2 | `sound_bank.gd` | testado (`audio`) |
| Música gerada e adaptativa | `audio/music_synth.gd`, `audio/music_director.gd`, `audio/music_cues.gd`, `data/musica.json` | testado (`audio`, smoke); **aguarda escuta do proprietário** |
| Sala de música | `ui/music_room_panel.gd` | testado (`audio`, `telas_menu`) |

## 0.10-alpha: publicada (versão anterior) (PR #35)

Etapa sem gameplay novo. Relatório: `docs/versoes/0.10-alpha/RELATORIO.md` (e `ESTUDO_VISUAL.md`, `PROTONSCATTER.md`, `AUDIO.md`). Decisão 0022. Save sem mudança (versão 3). Sem classe, a partida continua idêntica à 0.9.

| Item | Arquivos | Situação |
|---|---|---|
| Auditoria visual (107 capturas reais, 3 perfis), 7 perguntas, matriz, identidade proposta | `docs/versoes/0.10-alpha/ESTUDO_VISUAL.md`, `capturas/`, `tests/captura_telas.gd` | feito; identidade `PROPOSTO_NAO_APROVADO` |
| Decoração do chão por bioma (MultiMesh por peça, sem colisão, semente própria) | `run/biome_decor.gd`, `run/world_obstacles.gd`, `data/biomas.json` ("decoracao"), `content/content_validator.gd` | testado (`ambiente_visual`, smoke com classe) |
| Halo do chefe (respeita "Efeitos reduzidos") | `boss_controller.gd`, `main.gd` | testado (`ambiente_visual`) |
| Protótipo ProtonScatter (Necrópole) | `prototipos/protonscatter/` | executável; medido no computador e no Chromium (3 perfis). Veredito proposto: **não adotar** |
| Protótipo Godot Sound Manager | `prototipos/sound_manager/` | executável; medido no computador e no Chromium (3 perfis). Veredito proposto: **não migrar agora** |
| Dialogic 2 e LimboAI | — | não instalados; avaliados com as demais ferramentas no registro (`docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`) |

## Publicada: 0.9-alpha (PR #30)

Publicada (merge `2118564`, workflow #47367514712). Testada por testes automáticos. Design novo ainda `PROPOSTO_NAO_APROVADO`: publicar não é aprovar o design. Sem classe, a partida continua idêntica à 0.8 (dps 311/s; derrota aos 10:38 com nível 20 e 2.008 abates; chefe em 263,5 s). Relatório: `docs/versoes/0.9-alpha/RELATORIO.md`. Decisão 0021. Save sem mudança (versão 3).

| Sistema | Arquivos | Situação |
|---|---|---|
| Exército de lacaios: 13 tipos com vida, papel, alvo e silhueta; teto de 36; fila de reerguer | `combat/minion_army.gd`, `combat/minion_behaviors.gd`, `combat/minion_renderer.gd`, `data/invocacoes.json` | testado (`lacaios`) |
| Fragmentos de alma e Maré de almas; restos de inimigos | `combat/minion_army.gd`, `run/run_expansion.gd` | testado (`lacaios`, smoke) |
| 4 comportamentos de arma (`lacaio`, `restos`, `reanimar`, `sacrificio`) e 16 armas com evolução | `combat/skill_runtime.gd`, `combat/skill_entities.gd`, `data/armas.json` | testado (`lacaios`, `armas_de_dados`) |
| Efeito `lacaios` com 9 regras (relíquias, únicos, sinergias, subclasses); únicos com efeitos na partida | `combat/minion_army.gd`, `run/run_loadout.gd`, `profile/equipment.gd`, `data/reliquias.json`, `data/builds.json`, `data/equipamentos.json` | testado |
| Atributos `dano_lacaio`, `vida_lacaio`, `velocidade_lacaio`, `fragmentos`; 4 passivas; conjunto do Ossário e 2 afixos | `data/passivas.json`, `data/equipamentos.json` | testado |
| Afinidades de lacaio em 8 classes; Senhor dos ossos, Ceifador, Lich e Mestre das feras ajustados | `data/classes.json` | testado (`matriz_de_classes`: 36 subclasses) |
| Inimigos: Caçador, Drenador, Falange (comportamentos novos) e mais 3 | `enemy_manager.gd`, `enemy_types.gd`, `enemy_renderer.gd`, `data/inimigos.json` | testado (`necropole`, smoke) |
| Rei sem túmulo com o estado Ritual | `boss_controller.gd`, `data/chefes.json` | testado (`necropole`) |
| Necrópole Silente: lápides, covas, Sinos fúnebres, som, relíquia regional; liberada ao vencer no Brejo | `data/biomas.json`, `run/world_obstacles.gd`, `sound_bank.gd` | testado (`necropole`, `selecao`, smoke); som não ouvido por pessoa |
| Missões e conquistas de lacaios; contador `lacaios` no perfil | `profile/run_rewards.gd`, `ui/selection_info.gd`, `data/missoes.json`, `data/conquistas.json` | testado |
| HUD: medidor do exército e linhas nos resultados | `run/run_expansion.gd` | testado (smoke); Playwright no CI |
| Validador: lacaios, regras, efeitos de únicos e relíquias | `content/content_validator.gd` | testado |
| Catálogos e Wiki gerados: página Lacaios e 4 comportamentos | `tools/catalogo/gerar_catalogos.py` | `--verificar` ok |

## Publicado: 0.8-alpha (PR #28)

Integrada no commit `a427fdd` e publicada pelo workflow [#47321123103](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47321123103). Publicada (merge `2118564`, workflow #47367514712). Testada por testes automáticos. Design novo ainda `PROPOSTO_NAO_APROVADO`: publicar não é aprovar o design. Sem classe, a partida continua idêntica ao `main` (simulações de referência). Relatório: `docs/versoes/0.8-alpha/RELATORIO.md`. Decisão 0020.

| Sistema | Arquivos | Situação |
|---|---|---|
| Resumo de personagem e missão com fonte única; estados escolhido, disponível, concluído e bloqueado; vida e velocidade reais; ver ≠ escolher | `ui/selection_info.gd`, `ui/summary_card.gd`, `ui/class_panel.gd`, `ui/run_options_panel.gd`, `ui/menu_list.gd`, `main_menu.gd`, `player.gd` | testado (`selecao`, Playwright `selecao.spec.js`) |
| Menu por largura: coluna de 500 em pé, resumo ao lado em tela larga | `main_menu.gd` | testado em 7 telas × 7 resoluções (`telas_menu`) |
| Conclusões por missão (`missao_<id>`, save v3 sem migração) | `profile/run_rewards.gd` | testado |
| Eventos Cristais de geada (Picos) e Núcleos de cinza (Caldeira); lentidão e queimadura no jogador; relíquias Coração de geada e Brasa eterna | `run/region_event.gd`, `player.gd`, `data/biomas.json`, `data/reliquias.json`, `sound_bank.gd` | testado (`regioes_e_desafios`, smoke); som não ouvido por pessoa |
| Fases dos chefes em dados; 3ª fase com Onda de choque e reforços | `boss_controller.gd`, `data/chefes.json`, `main.gd` | testado |
| Baú do desafio (só com classe) | `run/challenge_chest.gd`, `run/run_expansion.gd` | testado (suíte e smoke) |
| Validador: fases, regiões, referências de personagem e relíquia | `content/content_validator.gd` | testado |

## PR da 0.7 (publicada)

- PR da 0.7-alpha: https://github.com/ederkm40/Cronicas-de-Eudora/pull/23 (integrado em `0aeaebf342af2854b6df56187516d9dad36715db`).
- Prévia: https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-23/ (Wiki candidata: `/previews/pr-23/wiki/`). Confira no comentário automático do workflow se ela foi verificada no ar.

## Publicado: 0.7-alpha

Tudo `implementado e testado` (testes automáticos). Design `PROPOSTO_NAO_APROVADO`. Sem classe, a partida continua idêntica ao `main` (dps 311/s, derrota aos 10:38 com nível 20 e 2.008 abates, chefe em 263,5 s).

| Sistema | Arquivos | Situação |
|---|---|---|
| Layout por modo de tela e escala da interface | `scripts/ui/ui_layout.gd`, `main.gd`, `main_menu.gd` | testado em 7 resoluções (`hud_responsivo`); Playwright no CI |
| HUD reorganizado, arsenal em ícones, avisos com duração mínima, depuração opcional | `hud.gd`, `ui/arsenal_strip.gd` | testado |
| Painel de detalhes da build | `ui/build_details_panel.gd`, `run/build_report.gd` | testado (Godot e Playwright) |
| Pausa, level-up, baú e resultados em telas estreitas e deitadas | `pause_menu.gd`, `level_up_panel.gd`, `results_screen.gd` | testado |
| Configurações v2: escala, contraste, efeitos reduzidos, avisos longos, depuração | `game_settings.gd`, `settings_panel.gd`, `ground_effects.gd`, `camera_rig.gd`, `game_feel.gd` | testado (com migração da v1) |
| Mago: ressonância elemental, Piromante, Criomante e Tempestário | `run/class_mechanics.gd`, `data/classes.json` | testado (`vertical_slice`) |
| Sinergia Convergência, relíquias Grimório ressonante (só Mago) e Lírio do brejo (regional) | `data/builds.json`, `data/reliquias.json`, `run/run_loadout.gd`, `run/chest_offers.gd` | testado |
| Brejo: evento Lírios do eco (lírios, bolhas avisadas, baú regional), neblina, luz, som ambiente | `run/region_event.gd`, `run/run_expansion.gd`, `sound_bank.gd`, `data/biomas.json` | testado; som não ouvido por pessoa |
| Save v3: relíquias liberadas, Ecos na primeira conclusão do evento | `meta_progress.gd`, `profile/player_profile.gd`, `profile/run_rewards.gd` | testado (migração 2 → 3) |

## Publicado: 0.6-alpha (versão anterior)

Publicada pelo workflow do `main` `fec7a3e`. Design `PROPOSTO_NAO_APROVADO`. Sem classe, a partida continua idêntica ao `main` (três simulações de referência iguais).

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
- 0.8 (em revisão): Planície e Santuário sem evento regional; equilíbrio dos eventos, da 3ª fase e do Baú do desafio medido só por testes e smoke.
- 0.7: área segura da Web nas margens mínimas (a página não usa `viewport-fit=cover`).
- Sem arte final (as habilidades usam os efeitos das armas); som provisório.

## Estado dos testes

- 0.11-alpha (local): **322 testes, 8.007 verificações, 0 falhas**. Smoke OK (música em "combate_intenso", ≤ 2 decks). Simulação longa OK. Licenças, comparador, Wiki e site OK. `gdlint`/`gdformat` OK. CI do PR #38 (commit `50f4883`): Playwright QA 44 aprovados e 7 pulados, produção 14 e 1 pulado, medição 3 aprovados; prévia verificada no ar. Linha de base de desempenho versionada.
- 0.12-alpha (CI do PR #42, commit `ff05b35`): `gdlint`/`gdformat` OK; 335 testes, 8.356 verificações, 0 falhas; Playwright QA 44, produção 14 e medição 3 aprovados (WebGL 2 Mesa llvmpipe nos 3 perfis); prévia verificada no ar. Comparação com a base 0.11: tempos INCONCLUSIVO (a base não tem CPU), draw calls e objetos OK.
- 0.8-alpha (local): **261 testes, 7.340 verificações, 0 falhas, 0 pulados**. Smoke sem classe e com Mago/Brejo, Guerreiro/Picos e Arqueiro/Caldeira OK. Detalhes, equilíbrio, desempenho e CI no relatório da 0.8.
- 0.7-alpha (local): **230 testes, 6.606 verificações, 0 falhas**. Smoke sem classe, `--classe=mago --bioma=brejo` (com o evento regional) e `--classe=guerreiro` OK. Simulação longa de 300 s OK (sem classe, Mago no Brejo e pior caso). Equilíbrio sem classe idêntico ao `main` `fec7a3e`. Desempenho igual ao da 0.6 dentro da variação. `gdlint`/`gdformat` OK; Wiki, site e catálogos OK. Playwright no CI (commit `8b72feb`): QA 40 aprovados e 5 pulados, produção 14 aprovados e 1 pulado, três perfis, WebGL 2 em Mesa/llvmpipe; prévia verificada no ar.

- 0.6-alpha (local): **199 testes, 5.700 verificações, 0 falhas**; smoke sem classe e com `--classe=mago --bioma=brejo` OK; simulação longa sem classe e com `--classe=druida` OK; equilíbrio sem classe idêntico ao `main` `52ecb6e` (dps, partida, chefe); `gdlint`/`gdformat` OK; Wiki, site e catálogos OK. Playwright no CI: QA 33/3 pulados, produção 11/1 pulado.
- 0.5-alpha: `docs/versoes/0.5-alpha-expansao/RELATORIO.md` (171 testes no fechamento do PR #16).
- Históricos: `docs/versoes/` (não repetidos nem alterados).
