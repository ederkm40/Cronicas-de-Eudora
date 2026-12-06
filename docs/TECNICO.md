# Documentação técnica

Estado de referência: versão oficial **0.7-alpha — Vertical slice e HUD mobile responsivo**, integrada pelo PR #23 e publicada após o workflow #47254078083. Documentação editorial sincronizada pelos PRs #25 e #26; publicação documental concluída com sucesso pelo workflow #47259587322. Godot 4.7.2, GDScript, renderizador Compatibility (WebGL 2 no navegador), exportação Web sem threads.

## Visão geral

Duas cenas, cada uma com um único nó que monta tudo em código: `scenes/menu.tscn` (`MainMenu`, a cena inicial desde a 0.5, PR #14) e `scenes/main.tscn` (`scripts/main.gd`, a partida). Cada sistema é uma classe (`class_name`) num arquivo próprio.

```
Main (main.gd)
├── WorldEnvironment, DirectionalLight3D, chão com grade (shader)
├── GroundEffects (ground_effects.gd)      avisos e anéis no chão: arrays + 3 MultiMesh
├── Player (player.gd)                     personagem, vida, movimento, esquiva
├── CameraRig (camera_rig.gd)              câmera isométrica que segue o jogador
├── EnemyManager (enemy_manager.gd)        todos os inimigos e o corpo do chefe: arrays paralelos
│   └── EnemyRenderer (enemy_renderer.gd)  desenho dos inimigos: 1 MultiMesh por tipo
├── EnemyProjectiles (enemy_projectiles.gd) projéteis do Lançador e do chefe: arrays + 1 MultiMesh
├── BossController (boss_controller.gd)    máquina de estados do Sentinela do Eco
├── AutoWeapon (auto_weapon.gd)            Raio arcano (arma inicial): arrays + 1 MultiMesh
├── AuraWeapon (aura_weapon.gd)            Aura de brasas: 1 malha com shader
├── OrbitBlades (orbit_blades.gd)          Lâmina orbital: 1 MultiMesh (lâminas + rastro) e o anel da órbita
├── XpOrbManager (xp_orbs.gd)              orbes de experiência: arrays + 1 MultiMesh
├── HazardZones (hazard_zones.gd)          0.4: poças de cinzas do Semeador (arrays; desenho por GroundEffects)
├── EventDirector (event_director.gd)      0.4: elites, Fenda do Eco, Maré e Calmaria
├── SoundBank (sound_bank.gd)              0.4: sons gerados no código, 10 vozes
├── CombatFeedback (combat_feedback.gd)    0.4: números de dano (24 Label3D reaproveitados)
├── GameFeel (game_feel.gd)                0.4: liga sinais a som, tremor, números e estouros
├── (web_bridge.gd)                      ponte de testes: só na build "Web QA" (ver Builds)
└── CanvasLayer
    ├── FloatingJoystick                   joystick flutuante e duplo toque (esquiva)
    ├── Hud                                tempo, abates, vida, XP, armas, chefe, avisos, esquiva
    ├── LevelUpPanel                       ofertas do level-up, troca e bloqueio (funciona pausado)
    ├── ResultsScreen                      vitória/derrota, resumo e loja permanente (funciona pausado)
    └── PauseMenu                          0.4: pausa com as configurações (funciona pausado)

Objetos sem nó (RefCounted):
  Progression (progression.gd)        XP, nível, níveis pendentes
  Upgrades (upgrades.gd)              melhorias passivas: definições, níveis e efeitos
  WeaponCatalog (weapon_catalog.gd)   definição das armas e atributos por nível (só dados)
  Arsenal (arsenal.gd)                armas do jogador na partida e seus níveis (estado)
  LevelUpOffers (level_up_offers.gd)  sorteio das ofertas, troca e bloqueio
  EnemyTypes (enemy_types.gd)         atributos dos tipos de inimigo e a mistura por tempo
  RunStats (run_stats.gd)             estatísticas reais da partida
  MetaProgress (meta_progress.gd)     Ecos e melhorias permanentes, salvos em user://
  GameSettings (game_settings.gd)     0.4: configurações do jogador, salvas em user://configuracoes.json
```

## Ciclo da partida

1. `EnemyManager.damage(índice, dano, arma)` desconta a resistência do tipo, registra o dano em `RunStats` e, se a vida zerar, emite `enemy_killed(posição, tipo, xp)`.
2. `Main` conta o abate e cria um orbe com a XP do tipo (Errante 1, Espreitador 1, Couraçado 4, Lançador 2, Volátil 2). Um Volátil que explode sozinho não conta abate nem deixa orbe.
3. `XpOrbManager` puxa os orbes a menos de `magnet_radius` (3 m) e coleta a menos de `collect_radius` (0,6 m). `Progression.add_xp()` sobe de nível e acumula `pending_level_ups`. **Cada nível ganho recupera 12% da vida máxima** (`Main.level_up_heal`).
4. No início do quadro seguinte, `Main._open_level_up()` pede até 3 ofertas a `LevelUpOffers`, pausa (`SceneTree.paused`), desliga o joystick e abre o `LevelUpPanel`.
5. O jogador escolhe um cartão, troca as opções ou bloqueia um cartão. A escolha passa por `Main.apply_offer()`, que aplica e sincroniza as armas.
6. Aos 9 min 50 s aparece um aviso; aos 10 min (`Main.encounter_time` = 600 s) começa o **encontro final**: o Sentinela do Eco surge na borda de cima da tela, a barra dele aparece e as hordas caem para 30% do ritmo e novos Lançadores deixam de nascer. A partida **não termina** aos 10 minutos.
7. Derrotar o chefe → vitória: a partida congela (pausa) e abre a `ResultsScreen`. Morrer → derrota: a mesma tela, sem pausa (a horda para porque o jogador morreu).
8. No fim, `MetaProgress.record_run()` soma os Ecos e salva. "Jogar de novo" despausa e recarrega a cena: todo o estado da partida (inimigos, projéteis, efeitos, armas, ofertas, estatísticas) é recriado do zero. Só o arquivo de progresso permanece.

### Curva de experiência

`Progression.requirement(nível) = round(4 × nível^1,35)`: 4, 10, 18, 26, 35… (nível 10 → 90). Sem mudança nesta versão.

### Pausa

Pausa nativa (`SceneTree.paused`). Só `LevelUpPanel`, `ResultsScreen`, `FloatingJoystick` e a ponte de testes usam `PROCESS_MODE_ALWAYS`. Com a pausa, o jogador não recebe teclas (a esquiva pelo Espaço não funciona no menu) e o joystick fica desligado (sem movimento e sem duplo toque), mas continua acompanhando o dedo que já estava nele: ao retomar, esse dedo volta a controlar a partir da posição atual; se foi solto durante a pausa, o joystick volta neutro. Toques que começam durante a pausa não viram joystick, e a pausa zera os gestos de esquiva. A tela de escolha fica travada por 0,35 s depois de abrir.

## Armas

Separação: **definição** (`WeaponCatalog`, só dados) → **estado** (`Arsenal`: quais armas e em que nível, um espaço por arma, 4 espaços) → **execução e visual** (um nó por arma) → **colisão** (consultas do `EnemyManager`) → **dano** (`EnemyManager.damage`, com a arma como origem). Para criar uma arma nova: definição no catálogo, um nó que usa as consultas do `EnemyManager`, e a ligação em `Main._sync_weapons()`.

| Arma | Tipo | Como acerta | Nível 1 → 5 |
|---|---|---|---|
| Raio arcano (inicial) | projétil | atira no inimigo mais próximo a até 11 m; **mira o chefe quando ele está ao alcance**; colisão pela grade espacial | só melhora pelas passivas |
| Aura de brasas | aura | um pulso a cada intervalo acerta todos os inimigos cujo corpo toca o círculo (nunca por quadro) | dano 6 → 14 · raio 2,2 → 3,2 m · pulso 0,6 → 0,45 s |
| Lâmina orbital | orbital | lâminas giram em volta do jogador; cada inimigo só pode ser cortado de novo depois de 0,35 s, mesmo com várias lâminas passando | dano 14 → 26 · lâminas 1 → 4 · raio 1,9 → 2,5 m · giro 3,2 → 4,0 rad/s |

Tabela completa em `WeaponCatalog.DEFINITIONS`. Visual: a aura é um disco com shader (borda de brasas e uma onda que sai do centro a cada pulso); a lâmina é um prisma claro com rastro e um anel fino mostrando a órbita; os inimigos piscam em branco ao levar dano.

### Melhorias passivas e sinergias

Recalculadas a partir dos valores base em `Upgrades.refresh()`, que também aplica os bônus permanentes.

| Melhoria | Efeito | Limite |
|---|---|---|
| Poder arcano | +20% de dano de **todas** as armas | 10 |
| Cadência | +15% de velocidade do Raio **e dos pulsos da Aura** | 8 |
| Núcleo vital | +25% de vida máxima e cura 25 | 8 |
| Passos ligeiros | +15% de velocidade de movimento | 5 |
| Projétil adicional | +1 projétil do Raio por disparo (leque de 10°) | 4 |
| Campo de ruptura | +20% de alcance do Raio e **+10% de raio da Aura** | 5 |

## Ofertas do level-up (`LevelUpOffers`)

- **Válidas:** arma não adquirida com espaço livre (aparece como "NOVA ARMA"), arma adquirida abaixo do nível 5 ("ARMA · Nv. n » n+1", com a mudança de cada atributo), melhoria abaixo do limite ("MELHORIA · n/limite"). Nada bloqueado.
- **Sorteio ponderado, sem repetição:** arma nova peso 2,2 nas 6 primeiras telas e 1,4 depois; evolução de arma 1,4; Núcleo vital 2,0 quando a vida está abaixo de 50%; o resto 1,0.
- **Menos de 3 válidas:** a tela mostra só as que existem. **Nenhuma válida:** o nível conta e o jogador recupera 25 de vida, sem abrir a tela.
- **Trocar opções:** 2 por partida (+1 por nível da melhoria permanente Renovação). Gasta uma troca, não consome o nível, e evita repetir as opções da tela quando há alternativas. Tecla R.
- **Bloquear:** 2 por partida. Tira a opção da partida inteira e põe outra no lugar do cartão. Recusado se for a última opção válida. Troca e bloqueio são independentes.

## Inimigos (`EnemyTypes` + `EnemyManager`)

Todos vivem nos mesmos arrays paralelos do `EnemyManager` (posição, vida, vida máxima, velocidade, empurrão, tipo, estado, temporizador, recarga da lâmina, piscada, aviso ligado e id estável). O desenho fica no `EnemyRenderer`, filho do `EnemyManager`: um `MultiMesh` por tipo, com tamanho (elites maiores) e cor por instância. A cada quadro, o `EnemyManager` calcula a cor de cada inimigo (piscada de dano, brilho dos avisos, estados) num `PackedColorArray` e chama `EnemyRenderer.draw()` uma vez, passando os arrays (só leitura, sem cópia). A forma de cada tipo está em `EnemyRenderer.make_mesh()`. Se um ponto está na tela: `CameraRig.is_on_screen(ponto, centro, metade, margem)`.

Divisão (0.12): o `EnemyManager` fica com os dados, o laço do quadro (`_move`), o nascimento, as consultas e o dano. O comportamento de cada tipo (investida, falange, drenador, invocador, tecelão, semeador, lançador, volátil, elite gerador, reposição) está em `EnemyBehaviors` (`combat/enemy_behaviors.gd`). A grade está em `EnemyGrid` (`combat/enemy_grid.gd`). Os lacaios seguem o mesmo padrão: `MinionArmy` (estado e regras), `MinionBehaviors` (ações por comportamento), `MinionTargeting` (alvos, dano sofrido, iscas) e `MinionRenderer`.

| Tipo | Vida | Velocidade | Contato | Comportamento |
|---|---|---|---|---|
| Errante (comum) | 1× | 2,2 m/s | 9/s | persegue |
| Espreitador (rápido) | 0,45× | 4,3 m/s | 7/s | mira à frente do jogador e acelera (×1,3) a menos de 4 m |
| Couraçado (resistente) | 5× | 1,35 m/s | 15/s | ignora 35% do dano; quase não é empurrado pelos outros |
| Lançador (atirador) | 1,2× | 2,4 m/s | 6/s | fica entre 6 e 8,5 m, anda de lado, para e brilha 0,55 s antes de atirar (8 de dano, 6,5 m/s, a cada ~3,2 s); só atira de dentro da tela |
| Volátil (explosivo) | 0,9× | 3,0 m/s | 6/s | a menos de 1,9 m acende o pavio: para, pisca e mostra o círculo no chão; 0,85 s depois explode (26 de dano, raio 2,4 m). Pode ser eliminado antes |

"Vida" multiplica a vida base de 20, que cresce **35% por minuto** de partida. Mistura por tempo (`EnemyTypes.SCHEDULE`): o Espreitador entra aos 45 s, o Couraçado aos 100 s, o Lançador aos 150 s e o Volátil aos 210 s, cada um com peso crescente até um máximo (0,45, 0,22, 0,15 e 0,2, contra 1 do Errante). A leva cresce +1 inimigo a cada 30 s. Limite: 300 inimigos (o chefe não conta).

## Encontro final: Sentinela do Eco (`BossController`)

O corpo do chefe é um inimigo do tipo `CHEFE` dentro do `EnemyManager` (assim todas as armas o acertam do mesmo jeito; o índice dele é mantido ao remover outros). O `BossController` só decide o comportamento, com uma máquina de estados:

`PERSEGUIR (2,2 s) → ataque (rodízio) → RECUPERAR (1,4 s, parado e vulnerável) → PERSEGUIR`

| Ataque | Aviso | Golpe |
|---|---|---|
| Investida | faixa vermelha no chão na direção do jogador, 1 s | atravessa 9 m a 16 m/s; 28 de dano se encostar |
| Erupção | círculos no chão (onde o jogador está, onde vai estar e 2 ao redor), 1,1 s | 30 de dano se o jogador estiver em algum círculo |
| Rajada | o chefe brilha em lilás, 0,7 s | anel de 14 projéteis (12 de dano cada) |

Vida 3.800. Abaixo de 50%: fase 2 (aviso no HUD, avisos e pausas 25% mais curtos, 4 erupções ao redor do jogador em vez de 2, rajada dupla e 6 reforços: Voláteis e Espreitadores). Contato: 24/s. Recompensa: a vitória e 40 Ecos.

## Esquiva

- **Celular:** duplo toque no joystick (`FloatingJoystick`). Um toque curto (até 0,22 s e 28 unidades de arrasto) seguido, em até 0,32 s e a até 140 unidades, de um segundo toque. Se o segundo toque arrasta 40 unidades em até 0,3 s (peteleco), a esquiva vai na direção do arrasto; se é curto, vai para onde o personagem está indo (ou para a frente dele, parado). Um gesto arma uma esquiva só.
- **Computador:** tecla **Espaço** (não conflita com WASD, setas, 1-3 e R).
- **Efeito:** 4 m em 0,18 s, 0,32 s sem levar dano (contato, projéteis, explosões e ataques do chefe), recarga de 1,4 s. Feedback: o personagem fica ciano translúcido, um anel sai do chão e o indicador "Esquiva pronta" no rodapé.
- Os tempos usam o relógio do jogo (soma dos `delta`), então valem igual nos testes.

## Resultados e estatísticas (`RunStats`, `ResultsScreen`)

`RunStats` conta no momento em que acontece: dano por arma e por tipo de inimigo (só a vida realmente tirada), abates por arma e por tipo, dano recebido por origem, esquivas, explosões, momento em que o chefe surgiu e caiu, dano dado e recebido no encontro. A tela mostra tempo, nível, abates, dano causado e recebido, esquivas, chefes derrotados, tempo contra o chefe, armas com nível/dano/abates e melhorias com níveis.

## Progressão permanente (`MetaProgress`)

- Arquivo `user://progresso.json`, com campo `versao` (atual: 1). No navegador, `user://` fica no armazenamento do site (IndexedDB).
- Salvamento: grava num `.tmp` e renomeia. Versão 0 (sem o campo `versao`) é migrada. **Não havia save antes da 0.3**: a migração está pronta e testada para o futuro.
- Leitura com validação (manutenção pós-0.3):
  - **Estrutura inválida** (JSON inválido, raiz que não é objeto, `versao` que não é número ou é negativa, `estatisticas` ou `melhorias` que não são objetos): cópia `.corrompido` e começo do zero.
  - **Campo inválido** (tipo errado, negativo, fracionado, nível acima do limite): cópia `.corrompido`; só o campo vira valor seguro (0, o inteiro abaixo ou o limite); o resto é mantido. `load_note` = `ajustado`.
  - Os motivos ficam em `MetaProgress.load_issues` e saem no console (`push_warning`). Nenhum valor inválido causa erro de execução.
  - **Versão mais nova:** só leitura, tolerante a tipos desconhecidos; nunca salva por cima.
  - O original só é substituído no próximo salvamento, depois da cópia. Campos desconhecidos são mantidos ao salvar.
- Recompensa: 1 Eco a cada 20 s, 1 a cada 15 abates, 40 por chefe derrotado.
- Loja (na tela de resultados): Vigor ancestral (+8% de vida por nível, 5 níveis), Fúria latente (+5% de dano, 5), Atração do eco (+20% no raio do ímã dos orbes, 3), Renovação (+1 troca de opções, 2). Os preços estão em `MetaProgress.UPGRADES`.

## Desempenho

Nada repetido vira nó: inimigos, projéteis (do jogador e dos inimigos), orbes, lâminas e efeitos no chão ficam em `Packed*Array` e são desenhados por `MultiMesh`. A remoção troca com o último elemento (sem criar nem destruir objetos). Efeitos no chão têm limite de 160 (o mais antigo é substituído); projéteis inimigos, de 240.

- **Grade espacial (`EnemyGrid`, 0.12):** montada uma vez por quadro com ordenação nativa (células de 1,5 m). O começo de cada célula fica num array denso que cobre só o retângulo ocupado, com volta a um dicionário se os inimigos estiverem espalhados demais. Usada na separação entre inimigos e na colisão dos projéteis (`hit_at`). `nearest` e `indices_in_radius` continuam lineares: a grade fica velha dentro do quadro (mortes trocam índices).
- **Caches por tipo (0.12):** raio, dano de contato, cor e comportamento de cada tipo de inimigo; arquétipo e cor de cada tipo de lacaio. O laço do quadro não consulta dicionários de dados.
- **Estados elementais (0.12):** máscara de bits por inimigo em `EnemyStatus`; quem não tem estado não percorre a lista.
- **Tempo por sistema (`SystemTimings`, 0.12):** cada sistema chama `begin()`/`end()` no `_process`. Desligado no jogo (custa a leitura de uma variável); a cena de estresse liga.
- **Regra das otimizações:** só entram as que não mudam resultado. A prova é a suíte `tests/suites/robustez.gd` e a equivalência bit a bit em partida de sorteio fixo (ver `docs/versoes/0.12-alpha/RELATORIO.md`).
- **Aura:** uma passada pelos inimigos por pulso, não por quadro. **Lâmina:** uma passada por quadro para achar quem está perto do anel, e só esses são comparados com as lâminas.
- **Ciclo de vida:** tudo é filho de `Main`; "Jogar de novo" recarrega a cena e libera tudo. Os testes conferem que a partida anterior é liberada e que a nova começa sem inimigos, projéteis, efeitos, chefe, armas extras ou estatísticas antigas.

Medições: ver `docs/versoes/0.3-alpha/RELATORIO.md`, `docs/versoes/0.4-alpha/RELATORIO.md` e `docs/versoes/manutencao-pos-0.4/RELATORIO.md`. São tempos de CPU do servidor de testes, sem renderização: **não** representam um celular.

## Testes

| Arquivo | O que cobre |
|---|---|
| `tests/run_tests.gd` + `tests/suites/` | 86 testes em 7 suítes até a Parte 1 da 0.5 (171 em 14 suítes com a expansão, ver seção 0.5-alpha): menu (13, 0.5); progressão (os 16 da 0.2); armas e ofertas (9); inimigos e chefe (8, com o desenho por tipo); esquiva, encerramento e progressão permanente (9); save e joystick (11, com a Atração do eco); despertar (20, 0.4) |
| `tests/smoke_test.gd` | abre o menu e toca em JOGAR; 60 s de partida: joystick, tecla D, Espaço, coleta, ofertas escolhidas, pausa; 0.4: elite e fenda forçados, pausa por Esc, sons e estouros; 0.5: encerramento que resolve todas as escolhas pendentes e confere a partida retomada |
| `tests/long_simulation.gd` | partida longa (`--segundos=N`, `--invulneravel`): tempo por quadro, máximos, nós e memória, com reinícios |
| `tests/balance_simulation.gd` | **não roda no CI**: comparação de armas (`--modo=dps`), partida com piloto (`--modo=partida`) e encontro final (`--modo=chefe`) |

No CI, os scripts do Godot rodam por `tools/ci/rodar_godot.sh`, que **falha se aparecer erro de script no log** (o Godot nem sempre muda o código de saída quando um script quebra no meio).

Ganchos de teste: `EnemyManager.spawning_enabled`, `spawn_at()`, `Player.invulnerable`, `scripted_input`, `Main.start_encounter()`, `Main.apply_offer()`, `Main.encounter_time`, `MetaProgress.path` e `GameSettings.path` (os testes usam arquivos próprios).

### Verificação estática do GDScript (gdtoolkit 4.5.0)

Decisão [0009](decisoes/0009-ferramentas-qa-web.md). Instalado só no runner, com versões fixadas em `requirements-ci.txt`. Roda por `tools/ci/verificar_gdscript.sh`:

| Modo | O que faz |
|---|---|
| `lint` | `gdlint scripts tests` com as regras padrão da versão 4.5.0, sem exceções (`gdlint --dump-default-config` mostra a lista) |
| `formato <commit-base>` | `gdformat --check` só nos `.gd` adicionados ou alterados desde o ponto comum com o commit-base (PR: base do PR; `main`: commit anterior ao envio) |

As regras que exigiram ajustes no código existente foram `max-line-length` (100 caracteres), `class-definitions-order` (constantes antes de variáveis) e `max-returns` (no máximo 6 `return` por função). O ajuste não mudou a lógica: o texto de `Upgrades.describe_next` foi conferido nas 67 combinações.

### Testes de navegador (Playwright 1.65.1)

Em `tools/e2e/`, com guia de manutenção em `tools/e2e/README.md`. Abrem o **jogo exportado de verdade**, servido em `127.0.0.1:8060`, no Chromium, em 3 perfis: computador 1366 × 768, Pixel 7 em pé (412 × 915, toque) e Pixel 7 deitado (915 × 412, toque).

| Verificação | Como |
|---|---|
| Motor iniciado | a página do Godot remove `#status` quando o `startGame()` termina; em caso de erro, o teste mostra `#status-notice` |
| Versão do motor | "Godot Engine v4.7.2" no console |
| WebGL 2 | `getContext("webgl2")`; o renderizador é impresso no log |
| Arquivos essenciais | `index.html`, `.js`, `.wasm` e `.pck` com 200 e nenhuma requisição falhando |
| Canvas | visível, dentro da tela, ocupando a janela, com resolução interna válida |
| Jogo rodando | a imagem do canvas muda com o tempo |
| Sem erros | nenhuma exceção nem `console.error` |
| Toque e orientação | nos perfis de celular |
| Jogabilidade (`jogabilidade.spec.js`) | joystick arrastado, duplo toque (e toques espaçados que não esquivam), Espaço, level-up tocando em Trocar/Bloquear/cartão, vitória contra o chefe e derrota com "Jogar de novo" tocado. Roda na build "Web QA", cuja ponte de testes só lê o estado e prepara situações; inclui a retomada do joystick com o dedo pressionado |
| Produção sem ponte (`producao.spec.js`) | build "Web" aberta normalmente e com `?teste=1`: sem `window.__eudora` nem `window.__eudoraComandos`, comandos escritos na página não são lidos, o jogo roda |

**Renderizador:** dentro do `xvfb-run`, com `--use-angle=gl`, o Chromium usa Mesa/llvmpipe (OpenGL 4.5). Sem tela virtual, cai no SwiftShader, que não mostra as atualizações de MultiMesh. **A emulação de Pixel 7 não equivale a um celular físico.**

## Builds: produção e QA

| Build | Preset | O que tem | Onde vai |
|---|---|---|---|
| **Produção** | `Web` (`export_presets.cfg`, `exclude_filter` tira `scripts/web_bridge.gd`) | o jogo, sem a ponte de testes | site oficial e prévias dos PRs (`tools/ci/construir_parte.sh`) |
| **QA** | `Web QA` (funcionalidade de exportação `qa`) | o jogo + a ponte de testes `scripts/web_bridge.gd` | só os testes do Playwright no CI (`tools/ci/construir_qa.sh`, em `$RUNNER_TEMP/qa`); nunca sai do job "Testar e exportar" |

`main.gd` só carrega a ponte quando o jogo roda no navegador **e** tem a funcionalidade `qa`; a ponte não tem `class_name`, então nada no jogo depende dela. `tools/ci/verificar_producao.sh` confere no CI que o `.pck` de produção não contém `scripts/web_bridge` (e que o de QA contém, para a verificação não passar por engano). O Playwright roda duas vezes: na QA (`E2E_MODO=qa`: `jogo.spec.js` e `jogabilidade.spec.js`) e na produção (`E2E_MODO=producao`: `jogo.spec.js` e `producao.spec.js`).

## Publicação, Wiki e prévias

Workflow `.github/workflows/publicar.yml` (decisão [0006](decisoes/0006-publicacao-gh-pages-previas.md)). O site fica no branch `gh-pages`, e o GitHub Pages precisa usar *Deploy from a branch → gh-pages / (root)*.

| Evento | Job `testar` | Job `publicar` / `remover-previa` |
|---|---|---|
| Push no `main` (ou execução manual no `main`) | Godot, Python + gdtoolkit, Node 22 + Playwright → `gdlint` → `gdformat --check` (alterados) → importa → `run_tests` → smoke → simulação de 5 min → testes da Wiki (com Node obrigatório) e do site → exporta e gera a Wiki → servidor local → Playwright (3 perfis) → guarda a montagem | publica o jogo na raiz e a Wiki em `/wiki/`; remove prévias de PRs que já não estão abertos; verifica no ar |
| Pull Request do próprio repositório (aberto ou novo envio) | o mesmo, com o commit da branch | publica em `/previews/pr-N/` (jogo + Wiki com faixa de prévia), sem tocar na raiz; comenta o endereço e a verificação no PR |
| Pull Request fechado ou integrado | — | `remover-previa` apaga `/previews/pr-N/` |
| Pull Request de fork | testa com permissão só de leitura | nunca publica |

Garantias:

- **Uma publicação por vez:** grupo de concorrência `gh-pages`, sem cancelar a que está rodando.
- **Convergência:** antes de publicar uma prévia, o workflow confere em `publicacao.json` se a raiz corresponde ao `main` atual. Se não corresponder (por exemplo, porque uma publicação do `main` foi cancelada na fila), reconstrói a raiz a partir do `main`.
- **Verificação real:** `tools/ci/verificar_publicacao.sh` espera o `versao.json` do endereço mostrar o commit publicado e testa `index.html`, `.js`, `.pck`, `.wasm` e a Wiki. Se o endereço não abrir, **o job `Publicar` termina como falha**: o PR fica com o check vermelho. O resumo da execução e o comentário do PR são publicados mesmo assim, com o motivo e o endereço.
- **Segurança:** permissões mínimas por job, sem `pull_request_target`, sem segredos. Forks não publicam.

Os nomes dos jobs **`Testar e exportar`** e **`Publicar`** são os checks obrigatórios da proteção da `main`. Não renomeie.

Ferramentas de publicação (Python 3 e shell, sem dependências externas):

| Arquivo | Papel |
|---|---|
| `tools/ci/instalar_godot.sh` | baixa o Godot `GODOT_VERSION` e os modelos Web |
| `tools/ci/construir_parte.sh` | exporta o jogo, gera a Wiki e grava `versao.json` |
| `tools/site/montar_site.py` | aplica a parte no site: `oficial`, `previa`, `remover`, `limpar` |
| `tools/ci/abrir_gh_pages.sh`, `enviar_gh_pages.sh` | baixam e enviam o branch `gh-pages` |
| `tools/wiki/build_wiki.py`, `markdown_mini.py` | geram a Wiki (decisão [0007](decisoes/0007-wiki-gerador-proprio.md)) |

### Wiki

- Fontes em `wiki-src/`, uma página por arquivo `.md`, com cabeçalho `titulo/resumo/estado/versao/ordem`. A sintaxe está em `wiki-src/README.md`.
- Links internos `[[caminho]]` são validados: link quebrado, estado desconhecido, artigo sem título ou diretiva desconhecida **fazem a geração falhar**.
- Busca no navegador sobre `search-index.json` (`wiki-src/assets/busca.js`), sem servidor.
- A geração é determinística (mesmas fontes = mesmos arquivos) e nunca altera as fontes.
- `docs/CHANGELOG.md`, `docs/versoes/*/RELATORIO.md` e `docs/decisoes/*.md` aparecem como páginas somente leitura do painel de desenvolvimento.
- `docs/`, `tools/` e `wiki-src/` têm `.gdignore`, então não entram no `.pck` do jogo.

## 0.4-alpha: O Despertar de Eudora (PR #10)

### Dano e estados nos inimigos

`EnemyManager.damage()` chama `_hurt(índice, dano, arma, piscar)`. Ordem: armadura do elite Blindado (+0,3 de resistência, até 0,75) → escudo do Tecelão (×0,6) → chefe exposto (×1,5) → `RunStats` → morte. Golpes no chefe e em elites emitem `important_hit(posição, dano, exposto)`; mortes de elites emitem `elite_killed(posição, tipo, modificador)`.

Estados por inimigo, em arrays paralelos (trocados com o último na remoção, como os outros):

| Array | Estado | Origem | Regra |
|---|---|---|---|
| `_burn`, `_burn_dps` | queimadura | Coroa de cinzas | dano por segundo sem piscar, fonte `aura_de_brasas`; renova o tempo e fica com o maior dano |
| `_slow` | lentidão | Vendaval de lâminas | velocidade ×0,55 enquanto durar; o chefe é imune |
| `_knock` | empurrão | Raio, Vendaval | velocidade extra somada ao movimento, cai ×9/s; Couraçado e elites ×0,3; o chefe é imune |
| `_shielded` | escudo | Tecelão | recalculado a cada quadro (`_update_weavers`): quem está a até `weaver_radius` (3,5 m) de um Tecelão; nem Tecelões nem o chefe |
| `_elite` | modificador | `spawn_at(..., elite)` | 0 nenhum · 1 Veloz · 2 Blindado · 3 Gerador |

`apply_effects(índice, queimadura_por_s, segundos, lentidão_s, empurrão)` aplica estados; `status_of(índice)` devolve as marcas `STATUS_BURN | SLOW | SHIELD | ELITE` (usadas pelos testes e pela cor). Cor por instância: elite dourado pulsante, queimando laranja, lento azul, com escudo ciano, chefe exposto branco pulsante.

### Tipos novos

`EnemyTypes`: `TECELAO` (6) e `SEMEADOR` (7), `COUNT` = 8. Tecelão: vida ×2, 1,9 m/s, contato 5, XP 3, fica entre 7 e 9,5 m (`_keep_distance`). Semeador: vida ×1,6, 2,1 m/s, contato 6, XP 3; a cada `sower_interval` (4,5 s) chama `HazardZones.add()`. `HazardZones`: até 20 poças, raio 1,6 m, 5 s, ativas depois de 0,6 s, 12 de dano por segundo no jogador (fonte "Semeador").

Elites: vida ×`ELITE_HP` (5), escala ×1,45, contato ×1,5; Veloz ×1,5 de velocidade; Gerador chama 2 Errantes a cada `elite_spawner_interval` (7 s). Recompensa (em `Main`): orbe de 12, cura de 15, `stats.elites_killed`.

### Evoluções

`WeaponCatalog.EVOLUTIONS` (id, arma, nome, descrição, nível da arma, passivas exigidas). `Arsenal.can_evolve()` / `evolve()` / `is_evolved()`. `LevelUpOffers` inclui as evoluções disponíveis em `valid_ids()` com peso 5 (`KIND_EVOLUTION`); o `LevelUpPanel` usa borda dourada. `Main._sync_weapons()` liga `AutoWeapon.chain_enabled`, `AuraWeapon.evolved` e `OrbitBlades.evolved`.

| Evolução | Requisitos | Código |
|---|---|---|
| Raio em cadeia | Raio + Projétil adicional 2 + Poder arcano 3 | `AutoWeapon._strike()`: `chain_targets` 2 vizinhos a até `chain_range` 4 m, `chain_damage_share` 0,6; 3 e ×1,25 se o alvo queimava |
| Coroa de cinzas | Aura 5 + Cadência 2 | raio ×1,15; cada pulso aplica queimadura de 40% do dano por 3 s; `crown` no shader |
| Vendaval de lâminas | Lâmina 5 + Passos ligeiros 2 | +2 lâminas (máximo 6); raio + 0,9·sen(1,6·t); corte aplica lentidão de 1,5 s e empurrão de 4 m/s para fora |

O Raio sempre empurra o alvo (`knockback` 1,2 m/s). **Pacto do eco** (`Upgrades.PACT`, até 3): dano ×(1 + 0,25·n), `xp_multiplier` 1 + 0,15·n, `Player.damage_taken_multiplier` 1 + 0,2·n. A XP extra passa por `Main._on_xp_collected()`, que guarda as frações.

### Chefe

`BossController`: estados novos `ATORDOADO` e `PREPARAR_PRISAO`. Ciclo dos ataques: investida → erupção → rajada → prisão. Fim da investida → `_set_vulnerable(true)` (`EnemyManager.boss_vulnerable`, sinal `vulnerability_changed`) e 2 s (`stun_time`) atordoado; depois volta a perseguir. Prisão: `prison_cells` 10 círculos a `prison_radius` 3,6 m do jogador, 2 vizinhos de fora (saída), aviso de `prison_windup` 1,3 s, 26 de dano. `attack_warned` sai no início de cada aviso (som). Primeiro reforço da fase 2: Tecelão.

### Eventos (`EventDirector`)

Usa `EnemyManager.elapsed`. Só começa eventos com `spawning_enabled` e antes de `stop()` (chamado no encontro final e no fim da partida). Define `spawn_rate_multiplier` a cada quadro: `base_rate` × maré (2,5) ou calmaria (0,25) × fenda (2, com o jogador dentro).

| Evento | Primeiro | Intervalo | Regra |
|---|---|---|---|
| Elite | 120 s | 75 s | `spawn_elite()`: tipo por `EnemyTypes.pick`, modificador aleatório, borda da tela |
| Fenda do Eco | 150 s | 165 s | raio 2,4 m; 6 s dentro em até 25 s → `rift_completed` (Main dá um nível e cura 20%); senão `rift_failed` |
| Maré | 240 s | 180 s | 15 s ×2,5, depois 10 s de calmaria ×0,25 |

### Configurações, pausa e joystick

`GameSettings` (versão 1, `user://configuracoes.json`, `static var path` para os testes): `mao`, `joystick_modo`, `joystick_tamanho` (0,8/1,0/1,25), `joystick_altura` (0,84/0,76/0,66 da tela), `som`, `tremor`, `numeros_dano`. Valor inválido volta ao padrão; arquivo inválido vira `.corrompido`. Gravação por arquivo temporário e renomeação.

`PauseMenu` (sempre ativo): botões que trocam cada opção, salvam e emitem `settings_changed`; Continuar, Esc ou P fecham. `Main.open_pause()` não abre por cima do level-up nem do fim de partida. `Main._apply_settings()` chama `FloatingJoystick.configure(escala, fixo, âncora)`, `Hud.set_left_handed()`, `CameraRig.shake_enabled`, `SoundBank.enabled`, `CombatFeedback.enabled`.

`FloatingJoystick`: no modo fixo o centro é `size × fixed_anchor` (x 0,72 destro, 0,28 canhoto); o centro não acompanha o dedo. `blocked_rects` (o botão de pausa, atualizado a cada quadro por `Main`) ignora toques que começam ali. O duplo toque é o mesmo em todos os modos.

`CameraRig`: em paisagem usa `KEEP_HEIGHT` com `landscape_view_height` 11 m (antes mostrava uma faixa fina); `shake(força, segundos)` desloca `h_offset`/`v_offset`.

### Som e retorno visual

`SoundBank` gera 12 `AudioStreamWAV` (16 bits, 22.050 Hz, mono) no `_ready()`, cada um a partir de uma função `_wave_<nome>`. Nenhum arquivo de áudio. 10 `AudioStreamPlayer` em rodízio; `MIN_GAP` por som evita repetição no mesmo instante. `GameFeel` conecta: abate (som + estouro colorido no chão, até 6 por quadro), golpe importante (som + número), explosão (som + tremor), dano ≥ 6 no jogador (som + tremor), esquiva, nível, orbe, aviso e fase do chefe. `CombatFeedback`: 24 `Label3D` reaproveitados, 0,7 s, sobem 1,4 m.

### Ponte de QA

`web_bridge.gd` (só na build Web QA) informa também `pausa` (aberta, retângulos do botão II, da opção "mão" e de Continuar, `canhoto`) e `joystick_ativo`.

## 0.5-alpha, Parte 1: menu inicial (PR #14)

### Fluxo entre cenas

```
menu.tscn (MainMenu) --JOGAR--> RunSetup.current = escolha --> main.tscn (partida)
main.tscn --resultados: "Jogar de novo"--> reload_current_scene() (mesma escolha)
main.tscn --resultados: "Voltar ao menu"--> menu.tscn
```

- `project.godot`: `run/main_scene` = `res://scenes/menu.tscn`.
- `RunSetup` (`run_setup.gd`): `character_id` e `mission_id` (`&"padrao"` por enquanto). `static var current` guarda a escolha entre as cenas; a partida lê com `RunSetup.take()`, que devolve a escolha ou a padrão (testes que abrem `main.tscn` direto). Nada é salvo em arquivo nesta parte.
- `MainMenu` (`main_menu.gd`): telas `inicio`, `personagens`, `missoes`, `loja`, `configuracoes`. Uma visível por vez (`show_screen`), `back()` volta à inicial. JOGAR (150 de altura, pulso de brilho de 0,9 s) chama `start_run()`, que só troca de cena uma vez. Personagens e Missões mostram só a opção atual, com números lidos do código (`Player.base_max_hp`, `Player.move_speed`, `WeaponCatalog.BOLT`, `main.gd encounter_time`, por `Script.get_property_default_value`).

### Componentes compartilhados

| Componente | Usado em | O que faz |
|---|---|---|
| `SettingsPanel` | pausa e menu | as 7 opções de `GameSettings`; cada toque troca, salva e emite `settings_changed`. As duas telas leem o mesmo arquivo |
| `ShopPanel` | menu e resultados | as 4 melhorias permanentes; compra, salva e emite `purchased` |
| `UiStyle` | menu, pausa, resultados, botão de pausa | botões `StyleBoxFlat` (fundo, borda de 2, cantos de 14) em 3 tipos: `NORMAL`, `PRIMARY` (dourado: JOGAR, Continuar, Jogar de novo), `QUIET` (Voltar, Encerrar) |
| `BackNavigation` | menu e partida | um sinal `back_requested` para Esc, `NOTIFICATION_WM_GO_BACK_REQUEST` (Android) e o voltar do navegador |

**Voltar do navegador:** no primeiro toque, `history.pushState` cria uma entrada extra (uma por página, marcada em `window.__eudoraHistorico`). O evento `popstate` (ouvinte criado com `JavaScriptBridge.create_callback` e removido em `_exit_tree`) põe outra entrada no lugar e emite o sinal. Sem o primeiro toque, o Chrome ignoraria a entrada. Todo `eval` termina com `void 0`.

**Na partida:** voltar abre a pausa, ou fecha se já estiver aberta. No level-up e nos resultados não faz nada. O Esc continua com o `_unhandled_input` da partida (`handle_escape = false`). **No menu:** Esc ou voltar levam à tela inicial; na inicial, nada acontece.

### Pausa e resultados

- Pausa: `SettingsPanel`, Continuar e **Encerrar partida**. O primeiro toque troca o texto para "Toque de novo para encerrar", e reabrir a pausa cancela. O segundo chama `Main.quit_run()`: a partida termina como derrota (`record_run`, os Ecos contam), fica congelada (`paused`) e os resultados mostram "Partida encerrada". `result_data()` ganhou `quit`.
- Resultados: Jogar de novo (dourado), Voltar ao menu (`menu_requested` → `Main.go_to_menu()`, que despausa e troca de cena) e Loja (página com o `ShopPanel`).
- Botão de pausa do HUD: `UiStyle` `NORMAL`, 92 × 76, fonte 34. Na 0.4 era o botão padrão do Godot, 76 × 64, cinza sobre o chão cinza.

### Ponte de QA e testes

- `web_bridge.gd` também funciona no menu: `tela` = `"menu"`, com `menu.{id, tela, jogar, botoes, voltar, ecos, mao, canhoto, comprar_vigor, vigor}` e o comando `ecos:N`. Na partida: `tela` = `"partida"`, mais `resultados.menu`, `resultados.titulo` e `pausa.encerrar`.
- Godot: `tests/suites/menu.gd` (13 testes). O smoke test começa pelo menu e toca em JOGAR.
- Playwright: `menu.spec.js` (3 testes: telas e voltar do navegador; configuração e compra valendo na partida, encerrar e voltar ao menu; voltar do navegador na partida). `abrirPartida` passa pelo menu e toca em JOGAR.

## 0.5-alpha: expansão integrada (publicada)

Relatório: `docs/versoes/0.5-alpha-expansao/RELATORIO.md`. Decisões 0015 (dados), 0016 (motor elemental, ficha, `RunExpansion`) e 0017 (save v2). Tabelas completas: `docs/design/catalogos/40-expansao-dados.md` (gerado).

### Dados (`data/*.json` → `ContentDB`)

| Arquivo | Tabelas |
|---|---|
| `elementos.json` | `elementos` (12), `estados` (13), `reacoes` (12) |
| `classes.json` | `classes` (12, cada uma com 3 `subclasses`) |
| `personagens.json` | `personagens` (13) |
| `armas.json` | `comportamentos` (14), `armas` (60) |
| `passivas.json` | `passivas` (33) |
| `reliquias.json` | `espacos_reliquia` (3), `reliquias` (16) |
| `equipamentos.json` | `raridades`, `espacos`, `afixos`, `conjuntos`, `unicos`, `inventario_max` |
| `inimigos.json` | `comportamentos_inimigos` (9), `inimigos` (30) |
| `chefes.json` | `ataques`, `chefes` (5) |
| `biomas.json` | `biomas` (5) |
| `dificuldades.json` | `dificuldades` (3), `maldicoes` (8) |
| `missoes.json`, `conquistas.json`, `cosmeticos.json` | `missoes` (12); `conquistas` (30), `recompensa_conquista` (10); `cosmeticos` (12) |

`ContentDB.list/entry/table/ids`, `element_index/element_id/element_color`. `ContentValidator.validate()` devolve a lista de problemas (vazia = tudo certo). O export inclui `data/*.json`.

### Partida com classe (`RunExpansion`, filho do `main`)

```
main._ready → expansion.build(main, ui)
  RunLoadout     ficha (StatSheet) por fontes: classe, subclasse, personagem, passivas, reliquias,
                 equipamento, modificadores; efeitos (ao_abater, ao_acertar, ao_esquivar,
                 ao_receber_dano, vida_baixa, executar, potencia_estado); subclasse no nível 8
  SkillRuntime   armas de dados (14 comportamentos) + SkillEntities (MultiMesh, até 600 esferas)
  WorldChests    baú a cada 75 s (× maldição), 12% secretos; abre ao encostar
  ChestOffers    raridade (pesos 62/26/9,5/2,5 × (1+sorte)^i); até 3 opções
  WorldObstacles blocos de 16 m com semente: obstáculo, perigo (lama/gelo ×0,7; fogo/sombra 5/s), altar (30%)
  bioma          chão, EnemyTypes.biome_kinds, variante do chefe (nome, cor, vida, ordem de ataques, resistências)
  modificadores  dificuldade e maldições → EnemyManager.hp/damage/amount_multiplier, Player, ímã, baús
main: abate → expansion.on_enemy_killed; fenda → on_rift_completed (baú raro+); chefe → on_boss_died
      (baú lendário + equipamento); fim → expansion.finish → RunRewards.apply (perfil, missão,
      maestria, conquistas, bestiário, itens)
```

- Sem classe (`RunSetup.class_id == ""`) nada disso altera a partida: Raio arcano, ofertas originais, 4 espaços, **sem baús** (`chests.enabled = false`; `on_rift_completed` e `on_boss_died` retornam cedo) e, na Planície, **arena original** (`RunExpansion.is_original_arena()`: sem obstáculos, chão original, sem `randi()` extra, que deslocaria o sorteio). As três simulações de equilíbrio sem classe são idênticas às do `main` `7954a67`.
- Com classe: arma inicial da classe (`RunExpansion.starting_weapon`), 6 espaços, ofertas de dados (`LevelUpOffers.data_pool`) com peso por afinidade, subclasse oferecida no nível 8 como cartão `subclasse:<id>`.
- O level-up sempre vem antes do baú; o baú espera (`main._process` e `RunExpansion._process`). `RunExpansion.pending_chests()` diz quantos baús esperam.

### Laços sobre inimigos com mortes em cadeia

`EnemyManager._remove` troca o morto pelo último e encolhe os arrays. Um golpe que mata pode disparar explosões e reações que matam outros, então um laço que guardou índices (de `indices_in_radius` ou de uma varredura) precisa conferir `i < enemies.count` antes de cada acesso, e guardar a posição antes de causar dano. Regra aplicada em `EnemyManager._move`, `SkillRuntime` (corte, feixe, barreira), `SkillEntities` (zonas, órbitas) e `ElementalCombat` (área, salto); testada por `test_mortes_em_cadeia_nao_quebram_os_lacos` e `test_morte_por_estado_em_cadeia_no_movimento`.

### Armas de dados

Atributo no nível N = `base × (1 + crescimento × (N − 1))`, mais os `marcos` (somas) até N; nível máximo 5. Evolução: nível 5 + passiva pedida (`requer`), aplica `mult` e `soma`. `WeaponCatalog` expõe armas e evoluções de dados junto das originais (`is_data_weapon`, `data_ids`, `all_evolutions`). As melhorias originais (Poder arcano, Cadência, Projétil adicional, Campo de ruptura) valem também para as armas de dados (`global_damage`, `global_rate`, `extra_projectiles`, `global_area`). Crítico: chance base 5%, dano base 150%.

### Elementos

`EnemyManager.hit_element(i, dano, elemento)` → `ElementalCombat.strike`: resistência/vulnerabilidade do tipo → reação (se o alvo tem o estado pedido) → estado do elemento (potência × `potencia_estado`) → `_hurt`. Estados em `EnemyStatus` (arrays por inimigo × estado): dano contínuo, lentidão, congelamento (3 acúmulos de Resfriado; chefes não congelam), perda de armadura, dano recebido, dano de contato, salto do Eletrizado (30%), detonação da Marca arcana (5 acúmulos, 150% em 2,2 m). Reações contadas em `reactions_by_id`.

### Defesa do jogador (`Player._mitigate`)

Ordem: esquiva por chance (máx. 60%) → redução (máx. 75%) → armadura `× 30/(30+armadura)` → resistência elemental fora do contato (máx. 60%) → escudo. Mais regeneração, roubo de vida, espinhos (a cada 0,5 s) e barreiras.

### Perfil e save v2

`MetaProgress.VERSION` = 2; seção `perfil` → `PlayerProfile` (desbloqueios, maestria 100 pontos/nível até 10, contadores, bestiário, inventário até 60, equipados). Versão futura: somente leitura, nunca salva.

### Menu

Grade 2×3 (botões de 96): Personagens (`ClassPanel`), Missões (`RunOptionsPanel`), Loja, Equipamento (`EquipmentPanel`), Coleção (`CollectionPanel`), Configurações. Os painéis usam `MenuList` (seções e opções de um toque, estados `normal`, `escolhido`, `bloqueado`).

### Testes e ferramentas

- Suítes: `catalogo` (10), `elementos` (16), `armas_de_dados` (12), `classes` (13), `saque_e_equipamento` (12), `perfil_e_mundo` (13), `interface_expansao` (9). Total: 171 testes.
- `smoke_test.gd -- --classe=<id> [--bioma=<id>]`: partida com classe pelo menu, baú forçado aos 30 s, relatório de fim. O CI roda com `--classe=mago --bioma=brejo`.
- **Encerramento do smoke (sem e com classe):** aos 59,8 s força um level-up (com classe, também um baú ao lado do jogador); depois dos 60 s solta os controles e espera até 15 s, escolhendo só cartões destravados (intervalo de 0,35 s), até não haver pausa, painel aberto, level-up pendente nem baú pendente; depois confere que o tempo de jogo avança em 10 quadros (partida retomada). A tecla D conta só o tempo sem pausa. Se o jogador morrer, o relatório avisa que as fases seguintes não rodaram.
- `long_simulation.gd -- --classe=<id> [--bioma=<id>]`.
- `tools/catalogo/gerar_catalogos.py`: gera 45 páginas de catálogo da Wiki e o catálogo 40 a partir dos dados; a Wiki publicada totaliza 140 páginas. `--verificar` no CI.

## 0.6-alpha: identidade das classes, combate avançado e builds (publicada)

- Relatório: `docs/versoes/0.6-alpha/RELATORIO.md`.
- Decisão técnica: 0018.
- Tabelas geradas: `docs/design/catalogos/40-expansao-dados.md`.

### Mecânica de classe (`ClassMechanics`, filho do `RunExpansion`)

```
data/classes.json  classe.mecanica = {recurso, maximo, ganho{fonte: valor}, disparo, recarga, habilidade}
                   subclasse.especializacao.mecanica: as chaves de "ganho" e "habilidade" substituem as da classe
ClassMechanics     charge, rank (níveis 1/6/12/18/24), cooldown, casts, gained_by_source
  ganchos          on_enemy_killed (elite: +50% do máximo), on_reaction, on_struck, on_damaged, on_dodged
  movimento        acima de 0,4 m/s conta "movendo"; abaixo, "parado" (por segundo, só com o jogo correndo)
  disparo          cheio + recarga zerada → automático; com disparo "esquiva", na próxima esquiva, no
                   ponto de chegada (depois de dodge_duration)
  fila             habilidade e efeitos saem no quadro seguinte (_queued): os ganchos chegam no meio de
                   um golpe, e uma morte ali trocaria os índices em uso (bug visto na 0.6)
SkillRuntime       set_ability(id, def, posto) → entrada {"ability": true} fora da lista de armas;
                   cast(w): aura/nova/corte/feixe/cadeia instantâneos; barreira → escudo + empurrão;
                   transformação → começa; invocação → SkillEntities.summon (temporária, com "time");
                   demais → fire
```

- Ids no `RunStats`: `hab:<classe>` para a habilidade e `efeito:N` para os efeitos com gatilho.
- Recarga padrão de 10 s (`mecanica.recarga`).
- Antes dos ajustes do lote 1, a habilidade disparava até 54 vezes em 10 min. Por isso os ganhos foram reduzidos: abate ×0,35, acerto ×0,5 e reação ×0,6.

### Efeitos novos (`RunLoadout.effects_list`)

| Tipo | Campos | Quem trata |
|---|---|---|
| `habilidade` | `gatilho` (`ao_abater`, `ao_reagir`, `ao_esquivar`, `ao_receber_dano`, `habilidade_de_classe`), `chance`, `recarga`, `habilidade` (formato de arma) | `ClassMechanics._run_effects` |
| `postura` | `modo` (`parado`/`movendo`), `atributos` | `RunLoadout._tick_stance` (fonte `postura` da ficha) |
| `ganho_de_carga` | `fonte`, `valor` | `ClassMechanics.rebuild` |

Explosões de gatilho do 0.5 (`ao_abater`, `ao_receber_dano`):
- dano × (1 + `BURST_GROWTH_PER_LEVEL` × (nível − 1)), com `BURST_GROWTH_PER_LEVEL` = 0,05 (era 0,08);
- a trava `_in_burst` impede que abates causados por uma explosão disparem outra (antes: cascata, com 48 mil abates em 10 min).

### Builds (`RunBuild`, `BuildSynergies`, `data/builds.json`)

- `RunBuild` (no `RunLoadout`) guarda armas (com evolução), essências (até 3) e sinergias ativas.
- `refresh()` só roda com classe. Ele roda ao mudar armas (`RunExpansion.sync_weapons`), subclasse, relíquia ou essência.
- Sinergia ativa:
  - soma `atributos` na fonte `sinergias`;
  - soma `efeitos` à lista;
  - emite `synergy_activated` (aviso na tela).
- Requisitos: `classe`, `subclasse`, `elementos` {elemento: n}, `comportamentos` {comportamento: n}, `elementos_distintos`, `evolucoes`, `reliquias`, `essencias`.
- `LevelUpOffers.synergy_hint` acrescenta " · ativa: X" ao cartão da arma.

### Baú de elite (`ChestOffers._prepare_elite`)

- Com classe, `main._on_elite_killed` → `RunExpansion.on_elite_killed`: +50% do recurso e um baú com fonte `elite_<veloz|blindado|gerador>`.
- Opções:
  1. essência do tipo, ou `carga` ("Eco da elite": dispara a habilidade) se não há essência possível;
  2. +1 numa arma possuída;
  3. equipamento.
- Raridade: `raro`, ou `epico` com `reward_multiplier` ≥ 1,3.
- Baús do tempo com classe: `CLASS_CHEST_INTERVAL` = 120 s (era 75 s).

### Interface

- **HUD:** medidor do recurso ao lado da esquiva (`Hud.set_class_meter`), escondido sem classe. Avisos de posto, de recurso cheio e de sinergia.
- **Pausa:** resumo da build em 3 linhas (`PauseMenu.build_text`).
- **Cartões:**
  - subclasse: especialização e assinatura;
  - arma: sinergia que ativaria;
  - essência: atributos.
- **Resultados:** usos da habilidade, sinergias e essências.

### Simulação de equilíbrio com classe

```
godot --headless --path . --fixed-fps 60 --script res://tests/balance_simulation.gd -- \
  --modo=classes --classes=todas|mago,... --subclasses=todas|uma --biomas=planicie,... \
  --sementes=1,2 --segundos=600
python3 tools/balanco/resumo_classes.py saida*.txt
```

- Cada partida imprime uma linha `DADOS_CLASSE {json}` com:
  - classe, subclasse, bioma, semente e resultado;
  - tempo, nível, XP, abates e DPS;
  - dano por fonte (armas, habilidade, efeitos, invocações);
  - usos da habilidade, posto e reações;
  - baús (de elite), relíquias, essências e sinergias;
  - dano recebido (por fonte), vida máxima e esquivas.
- O piloto escolhe: a subclasse pedida, depois evoluções, armas que já tem, armas afins e passivas. Nos baús prefere essência > relíquia > arma > equipamento.
- No modo `classes` (o modo `partida`, referência sem classe, não mudou), o piloto busca orbes até 30 m, com peso 2,5. Com o piloto original, as habilidades abatiam longe e o XP ficava no chão: o Mago chegou ao nível 5 com 2.248 abates.
- Partida presa na pausa: registra o estado dos painéis e segue para a próxima.

## 0.7-alpha: vertical slice e HUD mobile responsivo (publicada)

- Relatório: `docs/versoes/0.7-alpha/RELATORIO.md`. Decisão técnica: 0019.

### Layout por modo de tela (`UiLayout`, `scripts/ui/ui_layout.gd`)

```
modo              celular_retrato | celular_paisagem (toque e lado curto CSS < 600) | tablet | computador
fator             em pé: largura lógica = clamp(largura_css × 1,55, 560, 720)
                  deitado: altura lógica 720 (celular) ou 860 (tablet/computador)
                  × escala do jogador (0,9 / 1 / 1,15 / 1,3) → Window.content_scale_factor
margens           safe_margins(): área segura do sistema só no Android/iOS; mínimo 16
quem chama        Main._apply_settings e _on_screen_resized; MainMenu._apply_scale (coluna mínima)
```

### HUD (`Hud`, reescrito)

- **Blocos** (`key_controls()`): `topo` (pausa 88×72, vida "atual / máximo", "Nv N", XP, tempo e abates), `chefe`, `evento`, `arsenal`, `aviso`, `rodape` e `depuracao`.
- **`wide`** (celular deitado, tablet, computador): o chefe e os avisos vão para `_boss_slot`, no meio da barra do topo.
- **`relayout()`** roda ao mudar a janela ou a escala e reposiciona os blocos na área visível.
- **`touch_blocked_rects()`:** o joystick ignora toques nesses retângulos.
- **Avisos:** no máximo 3 (`BANNER_MAX`); cada um dura pelo menos `BANNER_MIN_SECONDS` (2 s) × `message_multiplier`; 0 = fixo.
- **`set_accessibility({contraste, depuracao, mensagens})`.**
- **`bar_ratio("xp"|"chefe")`** substitui `xp_bar_ratio` e `boss_bar_ratio`.
- **`ArsenalStrip`:** ícone de 48 a 64 px (`fit_width`), sigla `short_name`, "n/m" ou "EVO", borda na cor do elemento e o último ícone "Build". O sinal `details_requested` chama `Main.open_details()`.
- **`BuildReport`:** `weapon_entries(arsenal)` alimenta o arsenal; `sections(game)` alimenta o `BuildDetailsPanel` (Armas, Classe, Passivas, Sinergias e relíquias); `evolution_text` diz a evolução e o que falta.
- **Painéis** (`PauseMenu`, `LevelUpPanel`, `ResultsScreen`, `BuildDetailsPanel`): medem a área visível em `_fit()`, usam rolagem vertical e trocam para lado a lado quando a tela é larga.

### Configurações v2 (`GameSettings.VERSION` = 2)

- **Chaves novas:** `escala_interface`, `alto_contraste`, `efeitos_reduzidos`, `mensagens` e `depuracao`. A v1 recebe os padrões.
- **`ui_scale()`** e **`accessibility()`** alimentam o `UiLayout` e o HUD.
- **Efeitos reduzidos:**
  - `GroundEffects.reduced` limita a 12 anéis (`reduced_rings`); o resto é pulado e o alfa cai pela metade; avisos de perigo nunca;
  - `GameFeel`: 2 estouros por quadro;
  - `CameraRig.shake_scale` = 0,5.

### Ressonância (`ClassMechanics`, `mecanica.ressonancia` em `data/classes.json`)

```
on_struck(id)      golpe de arma (não ids com ":", que são habilidade/ecos/efeitos) → resonance[elemento] += 1
resonant_elements  [ressonancia_fixa] + elementos por contagem; vazio → padrao ("arcano"); 1 + ecos_extras
fire()             habilidade + _resonate(): cada eco é a habilidade virtual "res:<elemento>"
                   ("devolve" → recurso += fração × máximo, até 90%); repeticoes/intervalo → _repeats
efeito             tipo "ressonancia": ecos_extras, potencia (dano × (1 + p)), devolve (soma)
especialização     ressonancia_fixa, ressonancia_repeticoes, disparo, recarga
```

### Evento regional (`RegionEvent`, `evento_regional` em `data/biomas.json`)

- **Ciclo:** `setup(dados, semente)`; começa aos `inicio` s e depois a cada `intervalo` s (`start()` direto nos testes).
- **Lírios:** `quantidade` lírios a `distancia` m do jogador, num único MultiMesh (`MAX_LILIES` = 8). Coleta a 1,3 m. Coletar todos em `duracao` s emite `finished(true)`.
- **Bolhas:** a cada `bolhas.intervalo` s, uma bolha a até 5 m do jogador, com `warn_disc` por `atraso` s; depois estoura (`raio`, `dano`).
- **`stop()`** no encontro final.
- **`hud_text()`, `progress()`** vão para o HUD.
- **`RunExpansion`:**
  - `_on_region_finished`: com sucesso, baú `regiao` (raridade ≥ `recompensa.raridade_minima`);
  - `_apply_ambience(ambiente)`: neblina, luz e fundo do `WorldEnvironment`;
  - `SoundBank.play_ambience(som_ambiente)`: laço de 4 s gerado e guardado em cache, −26 dB.
- **Sem `evento_regional`** (outros biomas, partida sem classe), o nó fica parado.

### Relíquias regionais, de classe e save v3

- **`data/reliquias.json`:** `regiao` (só no baú da região até ser liberada) e `classes` (`RunLoadout.can_add_relic`).
- **`ChestOffers.unlocked_relics`** vem do perfil.
- **`MetaProgress.VERSION` = 3:** migração 2 → 3 cria `perfil.reliquias_liberadas`.
- **`RunRewards._region_rewards`:**
  - contador `regiao_<bioma>`;
  - `ecos_primeira_vez` na primeira conclusão;
  - vitória com `region_relic` → libera no perfil.
- **Relatório:** `region_first`, `region_ecos`, `region_unlock`.

### Testes e ferramentas

- **`tests/suites/hud_responsivo.gd`** (13) e **`tests/suites/vertical_slice.gd`** (17).
- **`tests/captura_telas.gd`:** captura com `xvfb-run` e `--rendering-driver opengl3`; estados `combate`, `lirios`, `chefe`, `levelup`, `bau`, `pausa`, `detalhes`, `resultados`.
- **Ponte de QA:**
  - `hud` no estado: `modo`, `largo`, `blocos`, `armas` e `detalhes`;
  - comandos `armas`, `horda:N` e `fenda`.
- **Playwright:** `hud.spec.js` (QA) e o teste de 320×568 em `producao.spec.js`.
- **Smoke com classe num bioma com evento:** começa o evento aos 35 s e coleta os lírios depois de 39 s.

## 0.8-alpha: seleção corrigida, menu no celular e regiões (publicada, PR #28)

- Relatório: `docs/versoes/0.8-alpha/RELATORIO.md`. Decisão técnica: 0020.
- Nada desta seção está publicado antes do merge e do deploy oficial.

### Resumo da seleção (`SelectionInfo`, `SummaryCard`)

- **`scripts/ui/selection_info.gd`:** funções estáticas que montam o resumo do personagem (`character`) e da missão (`mission`). Leem `RunSetup`, `MetaProgress` e `ContentDB`. É a única fonte dos textos do resumo.
- **`scripts/ui/summary_card.gd`:** mostra o dicionário. A borda e a faixa mudam com o estado: escolhido, disponível, concluído e bloqueado. O botão de ação só aparece para desbloquear uma classe.
- **`ClassPanel.shown_id` e `RunOptionsPanel.shown_mission`:** o que o resumo mostra. Tocar numa classe bloqueada só a mostra; a compra é no botão do resumo. Ao abrir a tela, `sync_with_setup()` volta o resumo para a escolha atual.
- **Números:**

  | Valor | Conta |
  |---|---|
  | Vida inicial | `Player.BASE_MAX_HP` × Loja (Vigor) × maldições × (1 + `vida_max` do personagem, da classe, da passiva e do equipamento) |
  | Velocidade | `Player.BASE_SPEED` × (1 + `velocidade`) |
  | Hora do chefe | constante `ENCOUNTER_TIME` de `main.gd` |

- **Missões:**
  - objetivo pelo `tipo`;
  - condições: bioma, dificuldade, chefe do bioma e aviso quando a escolha não serve à missão;
  - recompensa;
  - progresso: contador `missao_<id>`;
  - bloqueio: `vencer_lenda` pede Lenda liberada; `vencer_bioma_X` pede o bioma X.

### Menu por largura (`MainMenu`)

- **Celular em pé:** coluna `NARROW_COLUMN` = 500 e largura lógica mínima de 540. Nos outros modos, 600 e 640.
- **Tela larga** (lógica ≥ `WIDE_SPLIT` = 1.280): em Personagens e Missões, o resumo vai para uma coluna à esquerda, com rolagem própria (`_fit_split`). Em pé, volta para o alto da lista.
- **Depois de um toque na lista,** a tela rola até o resumo (`scroll_to`). Um controle mais alto que a área fica com o topo à vista.

### Jogador: lentidão e queimadura

- **`apply_slow(fator, s)`:** vale a lentidão mais forte, e o tempo renova.
- **`apply_burn(dps, s, fonte)`:** pulsos a cada 0,5 s, que passam pela defesa normal. Invulnerável não queima.

### Evento regional genérico (`RegionEvent`)

Chaves opcionais em `evento_regional`. Os padrões são os do Brejo, que não mudou.

| Chave | Campos |
|---|---|
| `coleta` | nome, plural, cor, brilho, forma "cristal", som |
| `bolhas` | nome, cor, som, `lento` {fator, duracao}, `queimadura` {dps, duracao} |
| outras | `som_pontual` ("" = nenhum), `sucesso`, `falha` |

| Região | Evento | Coleta | Perigo | Relíquia |
|---|---|---|---|---|
| Picos Gélidos | Cristais de geada | 5 cristais em 22 s | estalactite: raio 1,8 m, 10 de dano, 45% mais lento por 1,5 s | Coração de geada |
| Caldeira de Cinzas | Núcleos de cinza | 4 núcleos em 24 s | gêiser: raio 2,4 m, 9 de dano, queimadura 4/s por 3 s | Brasa eterna |

Também ganharam ambiente (luz e neblina) e som contínuo próprios (`_ambience_picos` e `_ambience_caldeira`).

### Fases dos chefes (`BossController.phases`, `fases` em `data/chefes.json`)

- **Campos:** `limite` (fração da vida) e `tempo` (multiplica avisos e pausas; fase 2 = 0,75, como antes). Na 3ª fase também `ataque` (entra no rodízio, já como o próximo) e `reforcos`.
- **Sentinela do Eco:** 2 fases, como antes.
- **Chefes regionais:** 3ª fase com 25% da vida, `tempo` 0,65, Onda de choque e 4 reforços.
- **Onda de choque:**

  | Parâmetro | Valor |
  |---|---|
  | Aviso | 1,2 s, disco no chão e chefe brilhando |
  | Anel | 7 m/s até 12 m, borda de 1,2 m |
  | Dano | 24, uma vez por onda |
  | Esquiva | atravessa (invulnerável) |

- **HUD:** barra "· desespero" e aviso "entra em desespero! Cuidado com a onda de choque."

### Baú do desafio (`ChallengeChest`, filho do `RunExpansion`)

- **Quando:** só com classe; aos 240 s e depois a cada 180 s.
- **Onde:** baú selado a 9 m, que pulsa em vermelho e some em 45 s se ignorado.
- **Desafio:** encostar chama 3 elites (`EventDirector.spawn_elite`). Os abates de elite contam por 25 s.
- **Resultado:** venceu, baú `epico`; perdeu, `comum`. A fonte é `desafio` ("Baú do desafio · Épico").
- **HUD:** "Baú do desafio: elites 1/3 · 18 s", com barra de progresso.
- **Encontro final:** o desafio para.

### Save

- Continua na **versão 3**. Conclusões por missão em `perfil.contadores.missao_<id>`; o total `missoes` continua.
- Sem migração: um save da 0.7 abre igual. A 0.7 lendo um save da 0.8 só vê contadores a mais.

### Validador (`ContentValidator`)

- **`_check_regions`:** ordem dos limites e `tempo` das fases; ataque de fase; relíquia regional com a `regiao` do bioma; quantidade do evento (1–8); perigo com aviso antes.
- **`_check_references`:** personagem → classe (e atributos); relíquia → classes e região.

### Testes e ferramentas

- **Suítes novas:**

  | Suíte | Testes |
  |---|---|
  | `selecao` | 11 |
  | `telas_menu` | 6 |
  | `regioes_e_desafios` | 14 |

- **Smoke:** com classe, aos 50 s, o Baú do desafio é oferecido, aberto e vencido. Picos e Caldeira entram como biomas com evento.
- **`tests/captura_telas.gd`:** estados `menu:<tela>` e `menu:personagens_bloqueado`.
- **Ponte de QA no menu:**
  - comandos `ver:grupo:id` (rola até o cartão) e `topo`;
  - estado com `classe`, `missao`, `selecao`, `resumo_personagem`, `resumo_missao`, `acao`, `alvo`, `cartao_personagem` e `cartao_missao`;
  - na partida, `classe` e `missao`.
- **Playwright:** `selecao.spec.js`. Escolha real por toque e resumo no jogo exportado (Vida e Velocidade não zeradas). Classe e missão chegam à partida. O resumo cabe nas 7 resoluções.

## 0.9-alpha: A Arte dos Mortos (publicada, PR #30)

Design `PROPOSTO_NAO_APROVADO`. Decisão 0021. Sem classe, a partida não mudou (as três simulações de referência continuam iguais).

### Exército (`MinionArmy`, filho do `SkillRuntime` com o nome "Lacaios")

- **Lacaios num array de dicionários.** Cada um tem `arch`, `weapon`, `src` (a arma de origem), `pos`, `hp`, `max_hp`, `temp`, `time` (duração do temporário), `target`, `cd` (recarga do ataque) e `tint`.
  - Por quadro, cada lacaio escolhe um alvo pelo `alvo` do tipo e age pelo comportamento (`MinionBehaviors`).
  - O dano passa por `EnemyManager.damage(índice, dano, arma)`, com a arma de origem, para as estatísticas por fonte.
- **Tipos em `data/invocacoes.json` (`arquetipos`):** `vida` e `dano` (multiplicadores sobre a arma), `armadura`, `velocidade`, `alcance`, `intervalo`, `alvo` (`proximo`, `elite`, `distante`, `ameaca`, `denso`), `comportamento`, `limite`, `reerguer` (segundos), `intocavel`, `temporario`, `estado`, `atrair` e `forma`.
- **Teto global de 36** (`limite_total`). Com o teto cheio, `summon_temporary` e `raise_revenants` param de criar.
- **Arma `lacaio`:** `sync()` mantém o número de permanentes pedido por `quantidade` mais `invocacoes`, respeitando o `limite` do tipo.
  - Quem cai entra em `_queue` e volta depois de `reerguer` segundos.
  - Com fragmentos (`custo_reerguer`), volta na hora.
- **Inimigos ferem lacaios** com metade do contato, no máximo 4 inimigos por lacaio (`MAX_ATTACKERS`). O Caçador fere 4×. A cada 0,25 s, o exército escreve `decoys` e `hunt_points` no `EnemyManager`.
- **`_process` volta cedo** quando o exército está inativo e não há lacaios, restos nem fila.
- **Desenho:** `MinionRenderer`, com 15 formas em `MultiMesh`.

### Fragmentos e restos

- **Fragmentos** (`fragmentos` nos dados): `maximo` 30; ganho por `abate` 0,06, `abate_lacaio` 0,35, `elite` 4 e `chefe` 10; o atributo `fragmentos` multiplica o ganho.
  - Cheios, disparam a **maré**: `mare_dano` +50%, `mare_duracao` 6 s, `mare_cura` 50%.
  - Só há ganho quando a build tem lacaios ou restos (`active`).
- **Restos** (`restos`): no máximo 24 no chão, por 9 s. São criados em `on_enemy_killed` (chamado pelo `RunExpansion`) **só para inimigos**: lacaios não deixam restos.
- **Comportamentos de arma:** `restos` detona, `reanimar` ergue revenantes temporários e `sacrificio` faz o lacaio permanente mais ferido explodir (sem lacaio, gasta `custo` fragmentos numa explosão menor).

### Regras (`set_rules`)

- **O efeito `{"tipo": "lacaios", "regra": ...}`** é lido de relíquias, únicos, sinergias e subclasses. `RunExpansion.effects_changed` chama `army.set_rules(effects)`, que refaz as regras e chama `sync()`.
- **Regras** (`MinionArmy.RULES`), com os textos em `REGRAS_LACAIOS` do gerador de catálogos:
  - `elemento`;
  - `explodir_ao_morrer`;
  - `poucos_e_fortes`;
  - `almas_por_dano`;
  - `raio_salta`;
  - `rastro_venenoso`;
  - `guarda_compartilhada`;
  - `maldicao_fortalece`;
  - `restos_reerguem`.
- **`guarda_compartilhada`** escreve a fonte `guarda_tumular` na ficha só quando o estado muda. A ficha recalcula todas as armas, então mudar a cada quadro custaria caro.
- **Únicos com `efeitos`:** contam na partida via `Equipment.equipped_effects()` → `RunLoadout.equipment_effects`.

### Inimigos e chefe

- **`EnemyTypes`:** `CACADOR` = 102, `DRENADOR` = 103, `FALANGE` = 104.
  - **Caçador:** `_hunt_dir`, o lacaio mais próximo a até 12 m.
  - **Drenador:** `_drain`, 4 de vida por segundo a até 3 m, cura 2× o que drena e recua abaixo de 2,2 m.
  - **Falange:** `_phalanx`, ×1,5 de velocidade e de contato com 2 ou mais aliadas a até 2,5 m, conferido a cada 0,5 s.
- **Outros inimigos** desviam para as iscas (`_lure_dir`).
- **Método público novo:** `heal()`.
- **`BossController`:** estado `RITUAL`, com os `@export` `ritual_*`.
  - Fica em `ATTACK_IDS`, mas fora de `ATTACKS`; o chefe só o usa se os dados listarem `"ritual"`.
  - Lê `minions` (o exército) e drena os lacaios com `damage_area`.
  - Quebra com `ritual_break` (8%) da vida máxima em dano, conta `ritual_quebrado` e vai para `ATORDOADO`.

### Mundo e progressão

- **Necrópole** (`data/biomas.json`):
  - obstáculo `lapide` (BoxMesh; colisão circular);
  - perigo `cova` (lentidão);
  - evento `sinos_funebres` no `RegionEvent`, só com dados;
  - sons `sino` e `mao_da_cripta`;
  - ambiência `necropole`.
- **Missões:** tipos `lacaios` e `mares` em `RunRewards`. O contador `lacaios` vai para o perfil. Save continua v3.

### Testes e ferramentas

- **Suítes novas:**

  | Suíte | Testes |
  |---|---|
  | `lacaios` | 20 |
  | `necropole` | 11 |
  | `matriz_de_classes` | 3 (as 36 subclasses com lacaios) |

- **Smoke:** aos 20 s, o Necromante recebe Cripta de ossos, Ruptura de restos e Sino dos mortos. O resumo mostra invocados, restos detonados, revenantes e marés.
- **Validador:** `MINION_BEHAVIORS`, `MINION_TARGETS`, `_check_minions` e `_minion_ref`. Valida também os efeitos de únicos e relíquias.
- **Gerador de catálogos:**
  - página `combate/lacaios.md`;
  - marcas da 0.9 (`PUBLICADO`, desde a sincronização da publicação);
  - textos das regras.

## 0.10-alpha: decoração do chão, halo do chefe e protótipos (publicada, PR #35)

Decisão 0022. Relatório e medições em `docs/versoes/0.10-alpha/`.

### Decoração do chão (`BiomeDecor`, `scripts/run/biome_decor.gd`)

- **Quem cria:** `WorldObstacles.setup()`, se o bioma tem `"decoracao"` em `data/biomas.json`. Cada entrada tem `peca`, `por_bloco`, `cor` e `brilho` opcional. A arena original (sem classe, na Planície) não chama `setup`, então fica sem decoração.
- **Desenho:** uma camada por entrada, cada uma um `MultiMeshInstance3D` com capacidade `por_bloco × 9` e `custom_aabb` grande. Peça sem colisão e sem sombra.
- **Atualização:** `update_around(pos)` é chamado por `WorldObstacles._process`. Só refaz as transformações quando o jogador muda de bloco de 16 m (3×3 blocos, como os obstáculos).
- **Sorteio:** `RandomNumberGenerator` com `hash([seed_value, x, z, camada])`. Nunca usa o gerador global, para não mudar hordas e ofertas.
- **Peças** (`PIECES`, `piece_mesh()`): 11 formas compostas com `SurfaceTool.append_from`. A vela tem uma segunda superfície sem sombreamento (a chama).
- **Teto:** `MAX_PER_CHUNK` = 40 por peça e por bloco; o `ContentValidator._check_decor` recusa excesso e peça desconhecida.
- **Custo:** uma draw call por camada (2 a 4 por bioma) e cerca de 250 a 290 instâncias visíveis.

### Halo do chefe (`BossController.halo`)

- `TorusMesh` sem sombreamento e transparente, achatado no chão (y 0,05), que segue o chefe em `_process`.
- Visível de `spawn()` a `stop()`. Pulsa ±6%; `reduced_motion` (de "Efeitos reduzidos", em `Main._apply_settings`) deixa parado.

### Protótipos (`prototipos/`)

- **Isolamento:** `prototipos/.gdignore` deixa a pasta fora do projeto do jogo (`.pck`, testes, catálogos e importação).
- **Projetos:** cada protótipo é um projeto Godot próprio (Compatibility, Web sem threads), com `preparar.sh` que baixa o addon num commit fixo (não versionado) e uma bateria `--auto`/`?auto=1` que publica JSON em `window.__poc_resultados`.
- **Os dois de hoje:**
  - `protonscatter/`: mesma receita da Necrópole pelo ProtonScatter e pela alternativa própria (Poisson de Bridson + MultiMesh);
  - `sound_manager/`: o mesmo roteiro de áudio pelo Sound Manager e pelo `SoundBank` + `MusicaNativa`.
- **Lint:** o código próprio dos protótipos passa no `gdlint` e no `gdformat`; o CI não os confere.

### Testes

- Suíte `ambiente_visual` (8 testes):
  - todo bioma tem decoração válida;
  - as peças aparecem em volta do jogador com uma draw call por tipo;
  - mesma semente gera o mesmo cenário;
  - o sorteio global fica intacto;
  - a arena original continua sem decoração;
  - a decoração não entra na colisão;
  - o validador funciona;
  - o halo aparece e some com o chefe.
- O smoke com classe confere a decoração numa partida real.
- O passo do desafio do smoke passou a seguir a regra de "Laços sobre inimigos com mortes em cadeia".

## 0.11-alpha: licenças, medição de desempenho e áudio próprio (publicada)

Decisão 0023. Relatório: `docs/versoes/0.11-alpha/RELATORIO.md`; áudio em detalhe: `docs/versoes/0.11-alpha/AUDIO.md`.

### Licenças

- `data/licencas.json`: fonte única (jogo, motor, componentes, recursos próprios, ferramentas de desenvolvimento, protótipos).
- `LicensesPanel` (`scripts/ui/licenses_panel.gd`): tela do menu; textos do motor por `Engine.get_license_text()`, `get_copyright_info()` e `get_license_info()`.
- `tools/licencas/verificar_dependencias.py`: varre addons, plugins, `.gdextension`, mídia e pacotes; reprova o CI se algo não estiver no manifesto. Mídia sem origem = revisão manual.

### Medição de desempenho

- `scenes/benchmark.tscn` + `scripts/benchmark/stress_benchmark.gd` (sem `class_name`; fora da build de produção pelo `exclude_filter` do preset, conferido em `verificar_producao.sh`).
- Cenário: Necromante na Necrópole, semente fixa, invulnerável em círculo, 5 armas, horda alvo 240, chefe imortal (`_hp = 2e6`). Fases: preparar (≤ 25 s), aquecer 5 s, 3 janelas de 10 s.
- `BenchmarkStats`: média, P50/P95/P99, 1% pior, CV; `estavel` = ≥ 2 janelas e CV ≤ 0,15.
- Saída: linha `BENCHMARK_RESULTADO <json>`; na Web, `window.__eudora_benchmark`. Argumentos: `--sair-ao-fim`, `--janelas=`, `--segundos=`, `--aquecimento=`.
- `tools/desempenho/comparar_desempenho.py`: draw calls aviso +10%/falha +25%; objetos +25%/+60%; tempo 25%/50% pior (falha só com as duas medições estáveis e o mesmo ambiente); horda < 90% do alvo = falha.

### Áudio

- **Barramentos** (`AudioBuses`): Musica (reverb + `AudioEffectAmplify` para ducking), Efeitos, Ambiente (envia para Efeitos), Interface. `percent_to_db(p) = linear_to_db((p/100)²)`, 0 → −80 dB. "Som" desligado cala o Master.
- **`GameSettings` v3:** `volume_musica` 60, `volume_efeitos` 100, `volume_interface` 80; inteiros 0–100, passo 10.
- **`SoundBank` v2:** 13 categorias; 10 players de efeitos + 3 de interface + 1 de ambiente, fixos.
- **`MusicSynth`:** 22.050 Hz; gera em fatias (`step(budget_usec)`); saída `AudioStreamSynchronized` (uma faixa WAV 16 bits por camada). Custo total ≈ 3 s de CPU; ≈ 10 MB.
- **`MusicDirector`** (nó `DiretorDeMusica` na raiz, persistente): 2 decks; transição 2 s, camadas 1,5 s, entrada de vitória/derrota 0,4 s; prioridade 100 trava até `release()`; orçamento de geração 8 ms/quadro no menu, 2,5 ms na partida.
- **`MusicCues`** (criado pelo `Main`): combate ≥ 25 inimigos, intenso ≥ 110, histerese 0,7, verificação a cada 0,25 s.

## 0.12-alpha: robustez técnica e desempenho (em desenvolvimento)

Decisão 0024. Relatório: `docs/versoes/0.12-alpha/RELATORIO.md`; números: `docs/versoes/0.12-alpha/desempenho/README.md`. Sem mudança de mecânica, equilíbrio ou save.

### Música (`MusicSynth`, `MusicDirector`)

- Etapas por passo: notas → volume (pico, em pedaços de `CHUNK × 3`) → converter (pedaços de `CONVERT_CHUNK` = 8.192 amostras, cada um por `to_wav(...).data`) → pronto. O WAV final é montado à mão (16 bits, 22.050 Hz, laço).
- Tabelas de onda montadas aos poucos (`_table_step`, até 3 harmônicos por chamada). As notas em cache (`_notes`) são soltas quando a peça fica pronta (`cache_bytes()` mede).
- `MusicDirector.GENERATION_ORDER`: trilha, derrota, vitória, evento, chefe. Peça esperada (`_pending`): orçamento `pending_budget_usec` = 6.000 µs.
- Custo medido: 3,1 s de CPU (0,11: 4,4 s), maior passo com 2,5 ms de orçamento ≈ 7 ms (0,11: ≈ 76 ms), 11,5 MB residuais (0,11: 38,5 MB).

### Cenários de estresse

- `scripts/benchmark/stress_scenarios.gd`: `padrao` (o da 0.11, linha de base do CI: não mude) e 7 cenários (`suite()`). Campos documentados no topo do arquivo.
- `scripts/benchmark/stress_loads.gd`: cargas provocadas no tempo do jogo com sorteio fixo (projéteis, poças, explosões, reações, estados, sons, elites, baús, música, Fenda, lacaios temporários).
- `stress_benchmark.gd` (versão 2 do relatório): `--cenario=`; calibração da CPU (`BenchmarkStats.calibrate`, mínimo de 5 rodadas), `cpu` e `processadores` no ambiente; por janela: FPS mínimo, projéteis, `sistemas_ms` (média, P95, máximo), nós criados e removidos, contagens do motor; cenário de recuperação com fase calma, matança e volta ao normal.
- `tools/desempenho/medir_cenarios.sh` (todos os cenários, com tela ou `headless`) e `resumir_cenarios.py` (tabela e `--antes`).

### Comparação

- `comparar_desempenho.py`: níveis OK, MELHORA, AVISO (> 25%), FALHA (> 50%, estável e mesmo ambiente) e INCONCLUSIVO (ambiente diferente ou não registrado, ou instável). Ruído = max(5%, 2·√(CVa² + CVb²)). Mesmo ambiente = mesmos placa, renderizador, build, Web ou não, janela, CPU e núcleos, e calibração a ±15%.
- No CI (`desempenho.spec.js`), a CPU vem do Node (`os.cpus()`), porque o Godot não informa o modelo no Web. O workflow usa a linha de base mais recente em `docs/versoes/*/desempenho/` e sempre imprime a linha de base proposta.

## Limitações conhecidas

- **Sem teste em celular físico.** Os testes de navegador emulam toque e tela de Pixel 7 num Chromium de computador.
- **Equilíbrio medido só com piloto automático:** os números da versão vêm de simulações. Falta testar com pessoas (critério da fase 1).
- **Tela deitada:** na 0.4 a câmera passa a mostrar 11 m na vertical (antes, uma faixa fina). Na 0.7, o HUD e os painéis se reorganizam deitado (chefe e avisos no topo, cartões lado a lado). Não testado em aparelho.
- **Destro/canhoto e ajuste do joystick:** implementados na 0.4 (PR #10); não testados em celular físico.
- **Orbes distantes** ficam no chão até o jogador passar perto.
- **Expansão (0.5–0.6-alpha):** equilíbrio das classes provisório, medido só pelo piloto automático (modo `classes`). Com classe, a horda é destruída muito mais depressa que na partida original. Inimigos de dados têm formas simples.
- **Lacaios (0.9):** equilíbrio só por piloto automático; o ganho de fragmentos pode estar generoso; a colisão da lápide é circular; o som da Necrópole não foi ouvido por pessoa.
- **Som provisório (procedural) e sem arte final.** O som da 0.4 não foi ouvido por uma pessoa nesta etapa.
- **Decoração e halo (0.10):** a decoração não evita as áreas de perigo e não tem sombra; o halo tem cor única para os 6 chefes. Desempenho medido só em CPU (llvmpipe).
