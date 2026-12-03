# Relatório da 0.5-alpha: Expansão integrada de Crônicas de Eudora

| | |
|---|---|
| **Data** | 03/12/2026 |
| **Branch** | `claude/bold-clarke-aixtws` (a partir do `main` `7954a67`, com o PR #14 integrado) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/15 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-15/ |
| **Situação** | Em revisão. Nada desta etapa está na versão oficial: só o proprietário faz o merge |
| **Decisões técnicas** | 0015 (conteúdo em dados), 0016 (motor elemental, ficha e `RunExpansion`), 0017 (save v2) |

## Objetivo

Pedido do proprietário: "Expansão máxima e integrada de Crônicas de Eudora". Implementar, de forma integrada, testável e documentada: 12 classes com 3 subclasses cada; arsenal orientado a dados com comportamentos reutilizáveis, evoluções e sinergias; 11 elementos mais o Físico, com estados e reações; defesa completa; baús, relíquias e equipamento persistente; inimigos e chefes modulares; biomas, obstáculos, eventos, missões, dificuldades e maldições; progressão permanente (Ecos, desbloqueios, maestria, conquistas, bestiário, coleção, cosméticos); interface para celular e computador com um dedo; save versionado; documentação e Wiki.

Restrições respeitadas: em branch, sem merge, sem serviços pagos, sem converter para 2D, sem remover funcionalidades, sem apagar dados de jogadores, sem copiar a identidade de outros jogos, nada marcado como testado sem teste.

## O que mudou

### Conteúdo (todo em `data/*.json`, 14 arquivos)

| Sistema | Quantidade |
|---|---|
| Elementos (com o Físico) | 12 |
| Estados elementais | 13 (11 dos elementos + Atordoado e Vulnerável) |
| Reações | 12 |
| Classes / subclasses | 12 / 36 |
| Personagens | 13 (o original e um por classe) |
| Comportamentos de arma | 14 (projétil, corte, órbita, aura, nova, zona, feixe, cadeia, impacto, invocação, torre, armadilha, barreira, transformação) |
| Armas de dados | 60, cada uma com evolução |
| Passivas de dados | 33 (21 gerais e 12 afinidades elementais) |
| Relíquias | 16 (3 espaços por partida) |
| Equipamento persistente | 5 raridades, 5 espaços, 26 afixos, 4 conjuntos, 11 únicos; inventário de 60 |
| Inimigos de dados | 30 (9 comportamentos, 2 novos: investida e invocador) |
| Chefes | 5 variantes (uma por bioma), com fases |
| Biomas | 5 |
| Dificuldades / maldições | 3 / 8 |
| Missões | 12 |
| Conquistas | 30 (10 Ecos cada, uma vez) |
| Cosméticos | 12 |

As tabelas completas, geradas dos dados, estão na Wiki (páginas da expansão) e em `docs/design/catalogos/40-expansao-dados.md`.

### Como funciona na partida

- **Sem classe** (o padrão), a partida é a original: Raio arcano, 7 melhorias, 4 espaços de arma, planície, Sentinela do Eco. Nenhum número da partida original mudou: as simulações de equilíbrio deram os mesmos resultados.
- **Com classe** (escolhida em Personagens): começa com a arma da classe; a ficha (`StatSheet`) soma classe, personagem, passivas, relíquias, equipamento e modificadores; o level-up oferece também as 60 armas e 33 passivas, com peso maior para as afins; 6 espaços de arma; no **nível 8**, escolha de subclasse (arma de assinatura num espaço extra; a 2ª e a 3ª pedem maestria 2 e 4).
- **Elementos**: cada golpe tem elemento; resistência, vulnerabilidade e imunidade por inimigo; estados com acúmulo; 12 reações (ex.: Eletrocução, Estilhaço, Eclipse, Sobrecarga). Os chefes não congelam.
- **Defesa**: chance de esquiva (até 60%), redução de dano (até 75%), armadura (`30/(30+armadura)`), resistência elemental (até 60%), escudo com recarga, regeneração, roubo de vida, espinhos e barreiras.
- **Saque**: baú no chão a cada 75 s (12% secretos e lendários), baú raro ou melhor ao completar uma Fenda do Eco, baú lendário e um equipamento ao vencer o chefe. O baú abre ao encostar e oferece até 3 opções (relíquia, arma, equipamento, passiva, cura, Ecos). Raridade com pesos 62/26/9,5/2,5, melhorada pela sorte.
- **Mundo**: bioma escolhido em Missões, com chão, inimigos próprios, obstáculos que bloqueiam, perigos (lama e gelo deixam 30% mais lento; fogo e sombra causam 5/s) e altares (curam 30%). O chefe muda por bioma. Dificuldade (Aprendiz, Viajante, Lenda) e maldições acumuláveis que aumentam a recompensa.
- **Fim de partida**: missão concluída dá Ecos; maestria da classe (1 ponto por 10 s, 1 por 50 abates, 30 pela vitória; 100 pontos por nível, até 10); bestiário; conquistas; equipamento achado vai para o inventário; biomas liberados por vitórias. A tela de resultados mostra linhas extras (classe, bioma, reações, baús, relíquias, missão, maestria, conquistas).

### Interface (menu)

A tela inicial ganhou uma grade 2×3 com botões de 96 px de altura: Personagens, Missões, Loja, Equipamento, Coleção e Configurações. Tudo funciona com um toque:

- **Personagens**: classes (livres ou compradas com Ecos) e as subclasses de cada uma, com o nível de maestria pedido.
- **Missões**: missão, bioma (bloqueado até as vitórias pedidas), dificuldade (Lenda pede uma vitória) e maldições (liga e desliga).
- **Equipamento**: espaços equipados, inventário (toque para equipar; reciclar vira Ecos) e cosméticos (comprar e vestir).
- **Coleção**: conquistas, maestria, bestiário, relíquias vistas e arsenal.

A tela de combate **não ganhou elementos fixos novos** (teste `test_hud_nao_ganha_elementos_novos`). Baú e subclasse usam o mesmo painel de cartões do level-up.

### Save

Versão 2 com a seção `perfil` (decisão 0017). Migração da versão 1 sem perder nada; arquivo de versão futura nunca é salvo; perfil inválido vira um perfil seguro.

## Arquivos

- **Dados:** `data/` (14 JSON).
- **Novos scripts:** `scripts/content/` (ContentDB, ContentValidator), `scripts/combat/` (EnemyStatus, ElementalCombat, WeaponStats, StatSheet, SkillRuntime, SkillEntities), `scripts/run/` (RunLoadout, ChestOffers, WorldChests, WorldObstacles, RunExpansion), `scripts/profile/` (PlayerProfile, Equipment, RunRewards), `scripts/ui/` (MenuList, ClassPanel, RunOptionsPanel, EquipmentPanel, CollectionPanel).
- **Alterados:** `enemy_types.gd`, `enemy_manager.gd`, `enemy_renderer.gd`, `boss_controller.gd`, `weapon_catalog.gd`, `upgrades.gd`, `level_up_offers.gd`, `player.gd`, `meta_progress.gd`, `run_setup.gd`, `main.gd`, `results_screen.gd`, `main_menu.gd`, `export_presets.cfg`, `.github/workflows/publicar.yml`.
- **Testes:** 7 suítes novas (`catalogo`, `elementos`, `armas_de_dados`, `classes`, `saque_e_equipamento`, `perfil_e_mundo`, `interface_expansao`), ajustes em 3 antigas, `smoke_test.gd` com `--classe=` e `--bioma=`, `long_simulation.gd` com `--classe=` e `--bioma=`.
- **Ferramentas:** `tools/catalogo/gerar_catalogos.py` (Wiki e catálogo a partir dos dados; `--verificar` no CI).
- **Documentação:** este relatório, decisões 0015 a 0017, `docs/TECNICO.md`, `docs/CHANGELOG.md`, `docs/IA/*`, Documento Mestre, 45 páginas novas da Wiki, notas nas páginas de categoria e o histórico de prompts.

Diferença em relação ao `main` (scripts, dados, testes e ferramentas): 92 arquivos, cerca de 11.000 linhas acrescentadas e 66 removidas.

## Testes e resultados reais (locais, Godot 4.7.2 headless, este servidor)

| Verificação | Resultado |
|---|---|
| `tests/run_tests.gd` | **TESTES: OK**: 168 testes, 5.391 verificações, 0 falhas (antes desta etapa: 86 testes) |
| `gdlint` em `scripts/` e `tests/` | sem problemas |
| `gdformat --check` | os arquivos desta etapa passam; `progression.gd` e `xp_orbs.gd` (não alterados) acusam diferença na versão local 4.5.0. O CI é a referência |
| `smoke_test.gd` (sem classe, pelo menu) | **SMOKE TEST: OK** |
| `smoke_test.gd -- --classe=mago --bioma=brejo` | **SMOKE TEST: OK**: 4 armas de dados, 2.636 de dano delas em 60 s, 14 reações, baú forçado aberto e escolhido, relatório de fim gerado |
| `smoke_test.gd` com as 12 classes | 9 OK em todas as tentativas. Clérigo: o roteiro de teclado espera 1,5 m em 0,5 s e o Clérigo, mais lento, andou 1,45 m. Monge: numa rodada não subiu de nível em 60 s. **Paladino: não matava nada** (corrigido, ver Problemas) |
| `long_simulation.gd -- --segundos=300` (sem classe) | **SIMULAÇÃO LONGA: OK**: média 2,04 ms, p95 5,51 ms, p99 7,47 ms; memória +16,7 MB |
| `long_simulation.gd -- --segundos=300 --classe=mago --bioma=caldeira` | **OK**: média 0,65 ms, p95 2,20 ms, p99 3,11 ms; 3 mortes e reinícios; memória +15,1 MB |
| `long_simulation.gd -- --segundos=300 --classe=necromante --bioma=santuario --invulneravel` | **OK**: média 2,87 ms, p95 5,06 ms, p99 7,51 ms; 300 inimigos, 400 orbes, 100 efeitos; nível 42 |
| mesma, sem classe e `--invulneravel` (comparação) | **OK**: média 3,81 ms, p95 6,68 ms, p99 7,78 ms |
| `balance_simulation.gd` (`dps`, `partida`, `chefe`) | **BALANCEAMENTO: OK** nos três; números da partida original iguais aos de antes (ex.: Coroa de cinzas 342/s; partida: derrota aos 10:12 no nível 14; chefe derrotado em 180,5 s) |
| `tools/wiki/test_wiki.py` | OK (14 testes); Wiki gerada com 133 páginas |
| `tools/site/test_montar_site.py` | OK (7 testes) |
| `tools/catalogo/gerar_catalogos.py --verificar` | 46 arquivos em dia |

Tempo por quadro medido na CPU deste servidor, não num celular.

### O que os testes cobrem, item a item

- Todo elemento aplica o seu estado; todas as 12 reações disparam; resistência, vulnerabilidade e imunidade; chefe não congela.
- Todas as 60 armas causam dano numa partida real; todos os 14 comportamentos têm arma; evolução de arma de dados.
- Todas as 12 classes abrem partida; a arma inicial de cada uma mata inimigos sozinha; as 36 subclasses são oferecidas, escolhidas, entram na ficha e dão a arma de assinatura.
- Os 5 biomas montam a partida (chão, inimigos no sorteio, chefe e ataques).
- Baús (pesos, sorte, 3 opções, abrir ao encostar, chefe deixa lendário), relíquias (limite de 3), equipamento (afixos, conjuntos, equipar, reciclar, ficha), save v2 (migração, versão futura, perfil inválido), conquistas, missões, dificuldade e maldições, obstáculos e altar, investida e invocador, interface do menu.

### CI do PR #15 (commit `27c48c4`)

| Etapa | Resultado |
|---|---|
| `Testar e exportar` | sucesso: gdlint, `gdformat --check` nos 49 arquivos alterados, 168 testes / 5.391 verificações / 0 falhas, os dois smoke tests (sem classe e com Mago no Brejo), simulação longa, catálogos em dia (46 arquivos) |
| Playwright, build Web QA | 33 aprovados, 3 pulados (perfis computador, celular em pé e celular deitado; WebGL 2 em Mesa/llvmpipe) |
| Playwright, build de produção | 11 aprovados, 1 pulado |
| `Publicar` | sucesso; prévia **verificada no ar** (jogo e Wiki respondem com o commit `27c48c4`) |

## Problemas encontrados e corrigidos nesta etapa

1. **Paladino sem dano no começo.** A arma inicial era a Égide sagrada (barreira), que sozinha não matou nenhum inimigo em 60 s. A arma inicial passou a ser o Raio de luz; a Égide continua entre as afins. Novo teste: `test_arma_inicial_de_toda_classe_mata` (reprova a configuração antiga).
2. **Baú e level-up no mesmo quadro** podiam abrir dois painéis e deixar a partida pausada. Agora o level-up vem antes, o baú espera e a partida só continua depois dos dois. Novo teste: `test_bau_e_level_up_juntos_um_de_cada_vez`.
3. **Estilhaço nunca disparava** (o congelamento zerava os acúmulos antes da checagem). A regra agora confere o congelamento e descongela o alvo.
4. **Teste de esquiva dependia do acaso.** Agora usa semente fixa e 50 golpes.

## Limitações e pendências (honestas)

- **Equilíbrio provisório.** As classes, sobretudo as de invocação, sobem de nível muito mais rápido que a partida original (Necromante invulnerável chegou ao nível 42 em 5 min; sem classe, ao nível 4). `balance_simulation.gd` ainda não tem modo com classe. Os números de dados devem ser ajustados depois de jogar.
- **Não testado em celular físico nem por pessoas.** Os perfis móveis do Playwright rodam emulados no Chromium do CI.
- **Arte provisória**: inimigos de dados usam formas simples com cor; projéteis e invocações são esferas.
- **Elites não deixam baú** (só o tempo, a Fenda e o chefe).
- **`EnemyManager`**: 848 linhas e 19 métodos públicos (limite 20). O próximo sistema de inimigos deve ir numa classe auxiliar (decisão 0013).
- Aviso do Godot ao sair dos testes: "ObjectDB instances leaked at exit" (2 a 13). Não afeta os resultados; não investigado a fundo.
- O design de todo o conteúdo continua `PROPOSTO_NAO_APROVADO` até o proprietário aprovar. Nomes, quantidades e números podem mudar.

## Commits e PR

Commits na branch (do mais antigo para o mais novo): `b123b5b` (catálogos, motor elemental, armas, classes, baús, save v2), `0ad53b9` (validador, painéis, efeitos de classe, suítes, smoke com classe), `b7de00f` (merge do histórico antigo da branch, sem mudar arquivos), `781b2ef` (testes de estados e reações), `6376bf9` (testes de subclasses e biomas), `ce5ce40` (Wiki e catálogo gerados), `9a3fbd7` (baú × level-up, Paladino, simulação com classe) e os commits de documentação.

O link do PR, o resultado do CI (Playwright nos 3 perfis) e o link da prévia ficam registrados em `docs/IA/ESTADO_ATUAL.md` depois que o workflow terminar.
