# Relatório da 0.6-alpha: Identidade das classes, combate avançado e progressão de builds

| | |
|---|---|
| **Data** | 03/12/2026 |
| **Branch** | `claude/bold-clarke-aixtws` (a partir do `main` `52ecb6e`, 0.5-alpha publicada) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/21 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-21/ (Wiki: https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-21/wiki/), verificada no ar pelo workflow no commit `0923179` |
| **Situação** | PR #21 integrado no commit `2565e41`; publicação oficial aguardando conclusão do workflow pós-merge |
| **Decisão técnica** | 0018 (habilidade de classe como arma virtual, sinergias em dados, baú de elite) |

## Objetivo

Pedido do proprietário: "ETAPA 0.6-ALPHA: IDENTIDADE DAS CLASSES, COMBATE AVANÇADO E PROGRESSÃO DE BUILDS". O prompt integral está em `wiki-src/desenvolvimento/prompts.md`.

As 12 classes e 36 subclasses deviam ganhar identidade de verdade. O pedido tinha cinco frentes:
- **Combate expressivo:** invocações, áreas, correntes, zonas, barreiras, transformações e reações, tudo com um dedo.
- **Recompensas de elite** com escolha.
- **Sinergias de build.**
- **Equilíbrio orientado por dados:** um modo com classe na simulação, sem mexer na partida sem classe.
- **Interface e documentação.**

## O que mudou

### 1. Mecânica de cada classe (recurso + habilidade)

Cada classe tem um **recurso** que enche com o estilo dela. Cheio, a **habilidade da classe** dispara sozinha. As classes de investida guardam a carga para a próxima esquiva, que continua a única ação do jogador; não há botão novo.

- Recarga mínima de 10 s entre usos.
- A habilidade sobe de posto nos níveis 1, 6, 12, 18 e 24.
- Abater um elite enche metade do recurso.
- O medidor fica ao lado da esquiva no HUD.

| Classe | Recurso (máximo) | Enche com | Habilidade | Comportamento | Disparo |
|---|---|---|---|---|---|
| Mago | Sobrecarga (24) | reação, abate | Ruptura arcana | nova (marca arcana) | automático |
| Clérigo | Fé (24) | abate, dano recebido | Bênção | barreira (escudo, cura, pulso) | automático |
| Assassino | Combo (8) | esquiva, abate | Golpe das sombras | nova | esquiva |
| Arqueiro | Foco (10) | parado, esquiva, abate | Saraivada | projétil perfurante | automático |
| Guerreiro | Fúria (20) | acerto, dano recebido, abate | Golpe giratório | corte | automático |
| Necromante | Almas (12) | abate | Exército dos mortos | invocação temporária | automático |
| Paladino | Juramento (24) | dano recebido, abate | Consagração | zona | automático |
| Engenheiro | Sucata (12) | abate, dano recebido | Torre de emergência + Placas de sucata | torre + barreira | automático |
| Monge | Chi (8) | esquiva, movimento | Rajada de golpes | nova | esquiva |
| Bárbaro | Sede (20) | abate, dano recebido | Fúria | transformação | automático |
| Cavaleiro | Ímpeto (10) | movimento, abate | Investida | nova | esquiva |
| Druida | Ciclo (18) | abate, tempo | Fúria da terra | zona | automático |

### 2. Especialização de cada subclasse (36)

Cada subclasse tem uma especialização com nome e descrição, que muda a mecânica da classe de pelo menos um destes jeitos:
- **troca a habilidade.** Exemplos: Piromante → Chuva de cinzas (impacto com queimadura); Senhor dos ossos → Legião; Metamorfo → Forma do urso; Mecânico arcano → Bobina de Tesla;
- **muda o ganho do recurso.** Exemplos: Patrulheiro enche andando; Oráculo, parado; Tempestário, por acerto;
- **acrescenta efeitos:**
  - **com gatilho** (`habilidade`): ao abater, ao reagir, ao esquivar, ao receber dano, junto com a habilidade da classe;
  - **posturas** (parado ou em movimento).

O teste `test_dados_das_mecanicas_e_especializacoes` confere que nenhuma das 36 é só cosmética. A tabela completa está em `docs/design/catalogos/40-expansao-dados.md` (gerado) e nas páginas de cada classe na Wiki.

### 3. Combate

- **Invocações temporárias:** esqueletos, lobos, dragonetes; somem no tempo e não ocupam vaga das invocações da arma.
- **Barreira instantânea:** escudo + empurrão.
- **Transformação** iniciada pela habilidade.
- **Zonas, cadeias, impactos e torres** disparados sob demanda.
- **Interação com a esquiva:**
  - o Assassino, o Monge e o Cavaleiro disparam no ponto de chegada;
  - Dançarino das sombras e Andarilho espiritual têm efeitos ao esquivar;
  - Arqueiro, Monge e Assassino ganham recurso esquivando.
- **Interação com reações:** o Mago enche a Sobrecarga com reações; Faísca, Nuvem alquímica e Rajada saem ao reagir.
- **Correção de cascata:** uma explosão "ao abater" não dispara outra explosão pelos abates que causou.
  - Antes: até 48 mil abates em 10 min.
  - O crescimento por nível dessas explosões caiu de 8% para 5% por nível. Elas eram 39% do dano do Mago.
- **Correção de índice:** a habilidade disparada no meio de um golpe (por uma reação ou um abate) matava inimigos e trocava os índices em uso. Agora ela sai no quadro seguinte.
  - Sintoma: "Out of bounds" em `EnemyStatus`.
  - Teste: `test_habilidade_sai_no_quadro_seguinte`.

### 4. Builds e sinergias (`data/builds.json`)

22 sinergias, com requisitos combinando:
- classe e subclasse;
- elementos e elementos distintos;
- comportamentos;
- evoluções, relíquias e essências.

Exemplos: Inferno (2 de fogo), Vapor (fogo + água), Luz sagrada (Clérigo/Paladino + 2 de luz), Legião (2 invocações), Prisma (3 elementos), Arma lendária (1 evolução), Colecionador (3 relíquias), Caçador de elites (3 essências).

Algumas sinergias aceleram o recurso. Exemplos: Pacto das almas (+0,3 de Almas por abate), Condutor, Fogo eterno.

Quando uma sinergia ativa:
- os atributos entram na ficha;
- aparece um aviso na tela;
- o cartão da arma no level-up diz qual sinergia ela ativaria;
- a pausa e os resultados mostram as ativas.

### 5. Recompensa de elite

- Só com classe. Todo elite deixa um **baú de elite** com três escolhas de natureza diferente:
  1. **essência** do tipo do elite (veloz: Pressa, Relâmpago; blindado: Couraça, Espinho; gerador: Colmeia, Eco), até 3 por partida. Sem essência possível, vira **Eco da elite**, que dispara a habilidade;
  2. **+1 nível** numa arma que já tem;
  3. **equipamento**.
- Raridade pelo risco: **raro**; **épico** quando o multiplicador de recompensa da dificuldade é ≥ 1,3.
- Contra a inflação de poder, os baús do tempo com classe passaram de 75 s para **120 s**.
- Sem classe: nada muda (orbes e cura, como antes).

### 6. Interface

- **HUD:** medidor do recurso (cor do elemento) ao lado da esquiva, com nome e posto.
- **Avisos:** novo posto, recurso cheio e sinergia ativada.
- **Pausa:** resumo da build (classe, subclasse, especialização, habilidade, sinergias, essências).
- **Cartões:** especialização e assinatura na subclasse, sinergia na arma, atributos na essência. O cabeçalho do baú de elite identifica o tipo.
- **Resultados:** usos da habilidade, sinergias e essências.
- A tela de combate não ganhou botões.

### 7. Ferramentas de equilíbrio

- **`balance_simulation.gd --modo=classes`:**
  - roda classe × subclasse × bioma × semente;
  - imprime uma linha `DADOS_CLASSE {json}` por partida: sobrevivência, nível, XP, abates, DPS, dano por fonte (armas, habilidade, efeitos, invocações), usos, reações, baús, essências, sinergias, dano recebido por fonte, maior fila de níveis.
- **`tools/balanco/resumo_classes.py`:** gera as tabelas por classe, subclasse e bioma e os alertas:
  - forte demais: DPS > 1,5× a mediana;
  - fraca: DPS < 0,6× a mediana;
  - sobrevivência < 50%;
  - subclasse sem impacto.
- **Piloto do modo classes:** busca orbes até 30 m, com peso 2,5. Com o piloto original, o XP ficava no chão: o Mago chegou ao nível 5 com 2.248 abates. O modo `partida`, referência sem classe, não mudou.

## Equilíbrio: dados e ajustes

Instrumento técnico: o piloto automático foge, coleta orbes, esquiva e escolhe por prioridade. **Não prova diversão nem equilíbrio humano.** Com 2 sementes, a variação entre lotes é grande; o Assassino, por exemplo, oscilou entre 933 e 1.775 de DPS. Os ajustes abaixo são direcionais.

**Lotes rodados** (600 s cada partida):
- **antes:** 67 partidas na Planície (12 classes × 3 subclasses × sementes 1 e 2);
- **depois:** 71 partidas na Planície;
- **confirmação:** 18 partidas de Engenheiro, Monge e Druida;
- **biomas:** 48 partidas (Brejo, Picos, Caldeira e Santuário);
- **Engenheiro nos biomas:** 8 partidas.

Tabelas: `equilibrio-antes-dos-ajustes.md`, `equilibrio-planicie.md` e `equilibrio-biomas.md`, nesta pasta.

### Ajustes feitos (com justificativa)

| Ajuste | Antes → depois | Por quê |
|---|---|---|
| Ganhos do recurso (todas as classes) | abate ×0,35, acerto ×0,5, reação ×0,6; recarga mínima de 10 s | no primeiro lote, a habilidade disparava até 54 vezes em 10 min (o Necromante) |
| Explosões de gatilho por nível | +8% → +5% por nível | "gatilho" era 1.084 de 2.748 DPS do Mago (39%), em bola de neve na horda densa |
| Engenheiro | vida +0 → +10%; armadura 0 → 2; Sucata 15 → 12; ganha Sucata ao receber dano (0,5); torre 15 → 18 de dano; Placas de sucata (escudo 30) junto da torre | 0% de sobrevivência (média de 3:18), morto por contato |
| Arqueiro | vida +0 → +10%; Foco também pela esquiva (+1) | 17% de sobrevivência |
| Monge | Chi 12 → 8; Rajada 52 → 80 | menor DPS (131) |
| Clérigo | Fé 30 → 24; Bênção 22 → 35 de dano | DPS 144 (o papel é sobreviver, mas a habilidade era só 11% do dano) |
| Cavaleiro | Investida 64 → 80 | DPS 222, 11,8 usos em 10 min |
| Assassino | Golpe das sombras 75 → 60 | habilidade era 38% do dano (a maior parte de uma classe sem invocação) |
| Druida | Fúria da terra 14 → 11 por pulso | habilidade passou a 26% do dano no lote seguinte |

### Antes e depois (Planície, médias)

O "depois" de Engenheiro, Monge e Druida é o lote de confirmação.

| Classe | Vivos | Tempo médio | DPS | Parte da habilidade | Usos da habilidade (depois) |
|---|---|---|---|---|---|
| Arqueiro | 17% → 33% | 05:38 → 06:58 | 457 → 451 | 14% → 17% | 34,2 |
| Assassino | 100% → 100% | 10:00 → 09:52 | 1.003 → 1.775 | 38% → 23% | 46,7 |
| Bárbaro | 100% → 83% | 10:00 → 09:49 | 530 → 453 | 23% → 28% | 33,2 |
| Cavaleiro | 50% → 50% | 08:08 → 07:17 | 222 → 374 | 11% → 8% | 11,0 |
| Clérigo | 100% → 100% | 10:00 → 10:00 | 144 → 169 | 11% → 19% | 15,2 |
| Druida | 100% → 100% (n = 1 antes) | 10:00 → 10:00 | 1.102 → 2.301 | 3% → 26% | 55,3 |
| Engenheiro | 0% → 100% | 03:18 → 10:00 | 254 → 730 | 11% → 12% | 50,7 |
| Guerreiro | 67% → 100% | 09:27 → 10:00 | 285 → 495 | 20% → 9% | 34,3 |
| Mago | 33% → 50% | 08:30 → 07:17 | 2.748 → 2.709 | 11% → 12% | 37,7 |
| Monge | 83% → 83% | 09:51 → 09:59 | 131 → 239 | 13% → 12% | 32,7 |
| Necromante | 100% → 100% | 10:00 → 10:00 | 552 → 1.119 | 37% → 32% | 55,7 |
| Paladino | 83% → 100% | 09:13 → 10:00 | 496 → 374 | 45% → 15% | 22,5 |

**Biomas** (uma subclasse por classe, semente 1): a sobrevivência média foi 58% no Brejo, 58% nos Picos, 67% na Caldeira e 42% no Santuário.
- Mago e Assassino não sobreviveram nos biomas (0%): vida baixa e combate de perto.
- O Engenheiro nos biomas teve 0% no lote antes do último ajuste. Depois dele (sementes 1 e 2, 8 partidas), 2 de 8 chegaram aos 10 min (25%): o Mecânico arcano no Brejo e no Santuário. O Alquimista morreu nas 4 partidas (entre 2:52 e 4:34).

### O que os dados mostram (e não foi resolvido nesta etapa)

- **A diferença de poder entre as classes vem sobretudo das armas da 0.5.** Exemplos: Pilar de terra no Druida; Anel de raios e Esferas de fogo no Mago.
  - Diante da horda densa, armas de área matam o que nasce: o Mago chega a 20 mil abates em 10 min.
  - A habilidade da classe responde por 8% a 32% do dano.
  - Mexer no arsenal inteiro é uma etapa própria de equilíbrio. Fica como recomendação.
- **Orbe fundido dá dezenas de níveis de uma vez.** Com classe, a horda morre tão depressa que os orbes chegam ao limite de 400 e se fundem.
  - Um Druida Metamorfo recebeu 41 níveis de uma vez e terminou no nível 81.
  - É o comportamento da 0.5 ("orbes distantes ficam no chão", pendente de decisão do proprietário).
  - Recomendação: puxar o orbe fundido de longe, ou limitar os níveis por coleta.
- **A partida com classe está muito mais forte que a original.** Com classe o jogador mata 5 a 10 vezes mais, sobe de nível mais rápido e ganha baús.
  - O Mago, por exemplo, chega ao nível 20 aos 3 min; sem classe, o nível 20 vem aos 10:38.
  - Isso é da 0.5. A 0.6 conteve a inflação nos baús (120 s) e nas explosões, mas não refez o ritmo.

## Partida sem classe (preservada)

As três simulações de referência rodaram lado a lado no `main` `52ecb6e` (worktree) e nesta branch, com saídas **idênticas**:
- **dps:** Coroa de cinzas 311/s, Vendaval de lâminas 87/s, Lâmina 5 + Passos 2 71/s;
- **partida:** derrota aos 10:38, nível 20, 2.008 abates, 57 esquivas;
- **chefe:** vitória, chefe derrotado em 263,5 s.

Sem classe não existem: recurso, medidor, habilidade, sinergia, essência, baú de elite, resumo na pausa e baús do tempo. Testes: `test_sem_classe_sem_mecanica`, `test_sem_classe_elite_nao_deixa_bau`.

## Arquivos

- **Novos:**
  - `scripts/run/class_mechanics.gd`, `scripts/run/build_synergies.gd`, `scripts/run/run_build.gd`;
  - `data/builds.json`;
  - `tests/class_balance.gd`, `tests/suites/identidade_das_classes.gd`, `tests/suites/builds_e_recompensas.gd`;
  - `tools/balanco/resumo_classes.py`;
  - `docs/decisoes/0018-...`, esta pasta;
  - páginas da Wiki: `personagens/mecanicas-das-classes`, `progressao/sinergias`, `itens/essencias-de-elite`.
- **Alterados:**
  - `data/classes.json` (versão 2: `mecanica`, `especializacao`, efeitos novos, ajustes);
  - `skill_runtime.gd` (`set_ability`, `cast`), `skill_entities.gd` (invocação temporária), `weapon_stats.gd` (`compute_from`);
  - `run_loadout.gd` (build, postura, trava de cascata, `BURST_GROWTH_PER_LEVEL`), `run_expansion.gd`, `chest_offers.gd` (baú de elite), `main.gd` (gancho do elite);
  - `hud.gd` (medidor), `pause_menu.gd` (build), `level_up_offers.gd` (dicas), `equipment.gd` (descrição de atributos);
  - `content_db.gd` e `content_validator.gd` (mecânicas, gatilhos, sinergias);
  - `balance_simulation.gd` (modo classes), `run_tests.gd` (2 suítes, `--suite=`), `classes.gd` (Piromante com Inferno);
  - `tools/catalogo/gerar_catalogos.py`: páginas novas, estado PUBLICADO para a 0.5 e TESTADO para a 0.6.
- **Documentação:**
  - `docs/TECNICO.md`, Documento Mestre (0.3.0), decisões, catálogo 40 (gerado), `docs/IA/*`, changelog;
  - Wiki: índices de categoria, testes e histórico de prompts.
- **`EnemyManager`:** não foi alterado.

## Testes e resultados reais (locais, nesta sessão)

| Verificação | Resultado |
|---|---|
| `run_tests.gd` | **199 testes, 5.700 verificações, 0 falhas** (suítes novas: `identidade_das_classes` 14 testes, `builds_e_recompensas` 14) |
| `smoke_test.gd` sem classe | SMOKE TEST: OK |
| `smoke_test.gd -- --classe=mago --bioma=brejo` | SMOKE TEST: OK |
| `long_simulation.gd -- --segundos=300` (sem classe e `--classe=druida`) | SIMULAÇÃO LONGA: OK nas duas |
| Equilíbrio sem classe (dps, partida, chefe) | idêntico ao `main` nos três |
| `gdlint` / `gdformat --check` (22 arquivos `.gd` novos ou alterados) | sem problemas |
| `tools/wiki/test_wiki.py`, `tools/site/test_montar_site.py` | OK |
| `gerar_catalogos.py --verificar` | 49 arquivos, 0 desatualizados |
| Wiki gerada | 136 páginas |
| Playwright no CI (computador + 2 perfis móveis emulados) | QA: 33 aprovados, 3 pulados; produção: 11 aprovados, 1 pulado; WebGL 2 em Mesa/llvmpipe |
| CI do PR (commit `0923179`) | verde: mesmos 199 testes, smoke e simulação longa; prévia publicada e verificada |

**Cobertura das suítes novas:**
- **`identidade_das_classes`:**
  - dados válidos e os 12 recursos diferentes;
  - a habilidade de **cada uma das 12 classes e das 36 subclasses** dispara e deixa marca no jogo (dano, escudo, invocação, transformação ou algo no chão);
  - recarga mínima, disparo na esquiva no ponto de chegada, posto pelo nível;
  - ganho andando e parado, posturas, efeitos com gatilho;
  - invocações temporárias, elite enche metade;
  - sem classe sem mecânica, medidor e resumo na pausa, disparo adiado.
- **`builds_e_recompensas`:**
  - sinergias pela composição, na ficha e com aviso;
  - dica no cartão da arma, especialização no cartão;
  - sinergia que acelera o recurso;
  - baú de elite: existe, tem 3 escolhas de natureza diferente, raridade pelo risco;
  - essências: atributos, limite, efeito na esquiva, Eco da elite;
  - sem classe sem baú de elite;
  - baús do tempo a cada 120 s;
  - resultados mostram a build.

## Problemas conhecidos e limitações

- **Equilíbrio só com piloto automático e 2 sementes.**
  - Variação grande entre lotes.
  - Mago, Assassino e Engenheiro morrem cedo nos biomas mais difíceis (Engenheiro: 25% depois do ajuste).
  - Druida, Mago, Assassino e Necromante ficam muito acima da mediana de DPS, por causa das armas da 0.5.
  - Falta teste com pessoas.
- **Orbe fundido:** até 41 níveis de uma vez (ver acima). A partida não trava (cada nível pede uma escolha), mas a sequência é longa.
  - O simulador contava isso como "partida presa". Corrigido: só é presa se nenhuma escolha acontecer em 10 s.
- **Sem teste em celular físico.** O medidor e os avisos novos só foram vistos no Godot headless e no Playwright do CI.
- **Formas e efeitos visuais:** as habilidades usam os efeitos das armas (esferas, discos e pulsos coloridos pelo elemento). Não há arte própria por habilidade.
- **Design `PROPOSTO_NAO_APROVADO`.** Mecânicas, especializações, sinergias, essências, baú de elite e números aguardam o proprietário.

## Pendências (com justificativa)

- **Equilíbrio do arsenal da 0.5** (DPS de área contra a horda): pede uma etapa própria, com mais sementes e teste com pessoas.
- **Decisão sobre orbes distantes e orbe fundido:** é do proprietário (já estava pendente na 0.5).
- **Arte própria das habilidades:** fora do escopo; não há arte final no projeto.
- **Teste em celular físico e com pessoas:** não é possível nesta sessão.
