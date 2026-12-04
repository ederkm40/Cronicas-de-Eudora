# 0.9-alpha: A Arte dos Mortos

*Relatório técnico do Claude Code. Estado: **PUBLICADO** (PR #30 integrado no commit `2118564`; deploy confirmado pelo workflow #47367514712; ver "Publicação" no fim). Mecânicas novas e números: design `PROPOSTO_NAO_APROVADO`.*

| | |
|---|---|
| **Branch** | `claude/bold-clarke-aixtws` (a sessão na nuvem só pode enviar para ela) |
| **Base** | `main` `02a4a70` (0.8-alpha publicada e documentada) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/30 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-30/ (Wiki candidata: `/previews/pr-30/wiki/`) |
| **Decisão técnica** | 0021 |
| **Pesquisa** | [Estudo comparativo das referências](ESTUDO_COMPARATIVO_REFERENCIAS.md) · [Referências de inspiração](../../design/REFERENCIAS_DE_INSPIRACAO.md) |

## Objetivo

1. **Pesquisar a fundo as cinco referências** e transformar a pesquisa em ideias originais:
   - Vampire Survivors;
   - Diablo IV;
   - Path of Exile;
   - Path of Exile 2;
   - Sobreviventes de Eldora.

   A pesquisa inclui inventários com fonte, patch e critério, divergências, as 8 perguntas e a matriz de oportunidades. As referências viram uma diretriz permanente do projeto.
2. **Necromancia de verdade:**
   - lacaios variados com comportamento;
   - recurso de almas;
   - restos de inimigos;
   - reanimação, sacrifício e explosão;
   - ressurreição limitada, sem laços infinitos;
   - as builds Exército, Comandante espectral, Ceifador de almas, Sacrifício profano, Mestre das maldições e Necromante elemental.
3. **Aprofundar o jogo inteiro** sem transformar toda classe em necromante:
   - armas, passivas, relíquias, sinergias e equipamento com efeitos reais;
   - inimigos novos;
   - um chefe com janela;
   - um bioma completo;
   - progressão.
4. **Testar de verdade:**
   - lacaios;
   - matriz das 12 classes e 36 subclasses;
   - smoke;
   - simulações de 5 minutos;
   - equilíbrio contra a 0.8 com as mesmas sementes;
   - Playwright no CI.

## Auditoria: o que já existia e não foi refeito

- **Invocações (0.6):** a habilidade do Necromante e algumas armas criavam entidades temporárias em `SkillEntities`, sem vida, sem alvo e sem morte. **Continuam funcionando** para quem não usa a regra nova. A habilidade de comportamento `invocacao` com a chave `lacaio` passa a criar lacaios de verdade.
- **Almas do Necromante (0.6):** o recurso de classe que enche com abates e dispara a habilidade. **Não mudou.** Os fragmentos de alma da 0.9 são outro recurso, da partida, ligado aos lacaios.
- **Elementos, estados e reações (0.5):** reaproveitados. Os lacaios aplicam estados (o Espectro resfria; o Lobo faz sangrar) e podem mudar de elemento por regra.
- **Sinergias em dados (0.6), relíquias e baús (0.5 e 0.7), eventos regionais em dados (0.8), fases de chefe em dados (0.8):** reaproveitados. A sinergia nova é só dados. O evento da Necrópole é só dados. As fases do Rei sem túmulo são só dados.
- **Equipamento persistente (0.5):** os únicos tinham só atributos. Agora um único com `efeitos` funciona na partida.
- **`EnemyManager`:** no limite de 20 métodos públicos. O exército ficou fora dele (decisão 0021).
- **Save v3 (0.7):** suficiente. Sem migração.

## Mudanças

### Exército de lacaios

- **13 tipos de lacaio** em `data/invocacoes.json`, com tabela completa na página da Wiki [Lacaios](../../../wiki-src/combate/lacaios.md):
  - Guerreiro esqueleto;
  - Arqueiro esqueleto;
  - Mago espectral;
  - Espectro;
  - Guardião tumular;
  - Estandarte ósseo;
  - Carniçal;
  - Carcaça volátil;
  - Ceifador;
  - Lanterna de almas;
  - Revenante;
  - Lobo espiritual;
  - Autômato de cobre.
- **Cada tipo tem:**
  - vida e dano relativos à arma;
  - armadura;
  - alvo preferido (próximo, elite, distante, ameaça ao jogador, grupo denso);
  - comportamento;
  - limite próprio;
  - tempo para reerguer;
  - silhueta.
- **Teto total de 36 lacaios.**
- **Permanentes e temporários:**
  - a arma de lacaio mantém os permanentes;
  - quem cai volta sozinho, ou na hora por 2 fragmentos.
- **Inimigos ferem os lacaios:** metade do contato, no máximo 4 inimigos por lacaio.

### Fragmentos de alma, Maré e restos

- **Fragmentos:**
  - ganho: 0,06 por abate, 0,35 por abate de lacaio, 4 por elite e 10 por chefe;
  - a Lanterna e o Ceifador geram mais;
  - com 30, a **Maré de almas**: +50% de dano, mais cadência e velocidade por 6 s, e 50% de cura nos lacaios.
- **Restos:**
  - até 24 no chão, por 9 s;
  - servem para detonar, reanimar e alimentar o Carniçal;
  - **lacaios nunca deixam restos**.

### Armas, passivas e regras

- **4 comportamentos novos:**
  - `lacaio`;
  - `restos` (Ruptura de restos);
  - `reanimar` (Sino dos mortos);
  - `sacrificio` (Adaga ritual).
- **16 armas, cada uma com evolução:**
  - 11 de lacaio;
  - Ruptura de restos;
  - Sino dos mortos;
  - Adaga ritual;
  - Foice sombria (corte);
  - Correntes tumulares (cadeia).
- **4 passivas:**
  - Domínio dos mortos;
  - Ossos reforçados;
  - Marcha fúnebre;
  - Ceifa de almas.
- **Efeito `lacaios` com 9 regras.** Ver a tabela no estudo comparativo, seção 5.2.
- **9 relíquias com regra de lacaio,** uma delas regional (Lanterna do coveiro).
- **6 sinergias:**
  - Exército;
  - Ceifador de almas;
  - Sacrifício profano;
  - Mestre das maldições;
  - Necromante elemental;
  - Cortejo fúnebre.

  O "Comandante espectral" é a combinação de magos espectrais com o Estandarte e o Senhor dos ossos.
- **Equipamento:**
  - conjunto do Ossário, com 4 peças (3 com regra);
  - afixos "de comando" e "ósseo";
  - únicos com efeitos passam a contar na partida.
- **Atributos novos:**
  - `dano_lacaio`;
  - `vida_lacaio`;
  - `velocidade_lacaio`;
  - `fragmentos`.

### Classes (sem transformar todas em necromantes)

- **Afinidades de lacaio:**

  | Classe | Armas afins novas |
  |---|---|
  | Necromante | 9 armas da 0.9 |
  | Engenheiro | Autômato |
  | Clérigo | Lanterna |
  | Cavaleiro | Lamento espectral |
  | Paladino | Estandarte |
  | Druida | Carniçal |
  | Arqueiro | Aljava óssea |
  | Assassino | Foice sombria, que não é de lacaio |

- **Subclasses:**
  - **Senhor dos ossos:** assinatura Cripta de ossos;
  - **Ceifador:** +30% de fragmentos e fragmentos por dano dos lacaios;
  - **Lich:** lacaios de gelo;
  - **Mestre das feras:** lobos espirituais com vida;
  - a habilidade do Necromante cria guerreiros temporários de verdade.

### Mundo

- **Necrópole Silente** (6º bioma; liberada ao vencer no Brejo Sombrio):
  - lápides;
  - covas que deixam lento;
  - som ambiente;
  - evento **Sinos fúnebres**: tocar os sinos enquanto as mãos da cripta prendem. O evento dá um baú e a relíquia regional.
- **6 inimigos:**

  | Inimigo | Comportamento |
  |---|---|
  | Caçador de ossos | novo: caça lacaios |
  | Drenador de almas | novo: drena a vida do jogador |
  | Falange de lápides | novo: mais forte em grupo |
  | Carniceiro tumular | tanque |
  | Vela errante | explosivo |
  | Coveiro profano | invocador |

  Formas novas: espectral, escudo, quadrúpede.
- **Rei sem túmulo:**
  - 3 fases;
  - resiste a sombra e gelo; é vulnerável a luz e fogo;
  - ataque novo: o **Ritual**. Ele canaliza 3,5 s, vulnerável, drena os lacaios a até 7 m e chama 3 servos. Com 8% da vida máxima em dano, quebra e fica atordoado. Se não quebrar, cura-se em 5% e explode.

### Progressão e interface

- **Missões:**
  - General dos mortos;
  - Maré de almas;
  - Silêncio na Necrópole.
- **Conquistas:**
  - Legião eterna;
  - Sineiro;
  - Descanso eterno.
- **Perfil:** contador `lacaios`.
- **HUD:** o texto do exército aparece junto do medidor da classe (ou no lugar dele, se a classe não tiver mecânica).
- **Resultados:** invocados, caídos, reerguidos, restos detonados, revenantes e marés.
- **Validador de conteúdo:** referências de lacaio, regras e efeitos de únicos e relíquias.
- **Wiki gerada:**
  - página Lacaios;
  - 4 comportamentos;
  - marcas "só na prévia" nas entradas da 0.9 (trocadas por `PUBLICADO` na sincronização da publicação).

## Pesquisa das referências

Feita em 04/12/2026 e registrada em [ESTUDO_COMPARATIVO_REFERENCIAS.md](ESTUDO_COMPARATIVO_REFERENCIAS.md).

- **Vampire Survivors 1.16:** 225 personagens, 187 armas-base, 135 evoluções, 26 uniões, 64 relíquias, 22 arcanas e 15 darkanas. Via API MediaWiki, com `revid`.
- **Diablo IV, Temporada 16, patch 3.3.0:**
  - 8 classes, 381 únicos e 13 míticos, 371 aspectos, 506 afixos;
  - Necromante: 23 habilidades e 161 modificadores, 35 únicos e 39 aspectos.
- **Path of Exile 3.30.0e:** 565 gemas ativas, 274 suportes, 216 transfiguradas, 1.242 únicos.
- **Path of Exile 2 0.5.5e:** 421 entradas de gema, 558 suportes, 447 únicos, 45 gemas de lacaio.
- **Sobreviventes de Eldora 0.8** (materiais internos): 11 personagens, 14 armas, 6 relíquias e 47 tipos de inimigo. Sobretudo tetos e travas contra recursão.

**Limitações de acesso registradas e não contornadas:**
- `poewiki.net` e `poe2wiki.net` responderam 403 (proteção contra robôs). Usados o poedb e o poe2db.
- O site oficial do Diablo IV é montado por JavaScript.

**Divergências registradas:**
- "28 esqueletos" no D4 não foi reproduzido (máximo de 22);
- 180% contra 110% na explosão de cadáver;
- contradições internas da wiki do VS;
- critérios de únicos no PoE.

### Oportunidades

A matriz completa está no estudo comparativo, seção 7. Entraram nesta versão as 11 de prioridade A:
- lacaios com papel;
- restos;
- fragmentos e maré;
- fila de reerguer;
- regras;
- sacrifício;
- travas;
- inimigos que reagem;
- chefe com ritual;
- bioma;
- invocações fora da necromancia.

Ficaram para depois, com justificativa na seção 9:
- esquiva de comando;
- três formas por arma;
- runas de arma;
- catalisador;
- presságios;
- juramentos;
- vínculo de elite.

## Save

Sem mudança de formato (`MetaProgress.VERSION` continua 3). O contador `lacaios`, as missões e conquistas e o desbloqueio da Necrópole usam as estruturas existentes do perfil. Um save da 0.8 abre sem migração.

## Arquivos

- **Novos:**
  - `scripts/combat/minion_army.gd`, `minion_behaviors.gd` e `minion_renderer.gd`;
  - `data/invocacoes.json`;
  - `tests/suites/lacaios.gd`, `necropole.gd` e `matriz_de_classes.gd`;
  - `docs/design/REFERENCIAS_DE_INSPIRACAO.md`;
  - `docs/versoes/0.9-alpha/*`;
  - `docs/decisoes/0021-lacaios-como-exercito-proprio.md`;
  - `wiki-src/desenvolvimento/referencias.md`;
  - páginas geradas da Wiki: `combate/lacaios.md` e `armas/comportamento-*.md`.
- **Alterados (código):**
  - `scripts/enemy_manager.gd`, `enemy_types.gd`, `enemy_renderer.gd`, `boss_controller.gd`, `sound_bank.gd`;
  - `scripts/combat/skill_runtime.gd` e `skill_entities.gd`;
  - `scripts/run/run_expansion.gd`, `run_loadout.gd`, `world_obstacles.gd`;
  - `scripts/profile/equipment.gd` e `run_rewards.gd`;
  - `scripts/ui/selection_info.gd`;
  - `scripts/content/content_validator.gd`.
- **Alterados (dados):** `data/armas.json`, `passivas.json`, `reliquias.json`, `builds.json`, `equipamentos.json`, `classes.json`, `inimigos.json`, `biomas.json`, `chefes.json`, `missoes.json` e `conquistas.json`.
- **Alterados (testes e ferramentas):**
  - `tests/run_tests.gd`, `smoke_test.gd`;
  - suítes `catalogo`, `interface_expansao`, `selecao`, `armas_de_dados`, `identidade_das_classes`;
  - `tools/catalogo/gerar_catalogos.py`.
- **Documentação:**
  - `README.md`, `AGENTS.md`, `CLAUDE.md`;
  - `docs/TECNICO.md`, `ROADMAP.md`, `CHANGELOG.md`;
  - `docs/IA/*`;
  - Documento Mestre e README dos catálogos;
  - Wiki de desenvolvimento: versões, painel e prompts.

## Testes e resultados reais

Comandos com `G=Godot_v4.7.2-stable_linux.x86_64`, rodados nesta sessão:

| Verificação | Comando | Resultado |
|---|---|---|
| Lint e formatação | `gdlint scripts tests` e `gdformat --check` nos `.gd` alterados | sem problemas (29 arquivos conferidos) |
| Suítes | `$G --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd` | **295 testes, 7.521 verificações, 0 falhas** |
| Lacaios | suíte `lacaios` (nova) | 20 testes |
| Necrópole | suíte `necropole` (nova) | 11 testes |
| Matriz de classes | suíte `matriz_de_classes` (nova) | 3 testes; as 36 subclasses com lacaios rodaram |
| Smoke sem classe | `smoke_test.gd` | SMOKE TEST: OK |
| Smoke com classe | `-- --classe=necromante --bioma=necropole`, `--classe=guerreiro --bioma=necropole`, `--classe=mago --bioma=brejo` | OK nos três. Necromante: 48 lacaios invocados (11 caídos, 7 reerguidos), 77 abates, 25 restos detonados, 26 revenantes, 2 marés em 60 s |
| Simulação longa | `long_simulation.gd -- --segundos=300` (sem classe; Necromante na Necrópole; Necromante na Planície) | OK sem classe e na Necrópole; na Planície o piloto não morreu (critério da simulação), ver "Desempenho" |
| Wiki e site | `tools/wiki/test_wiki.py`, `tools/site/test_montar_site.py` | 14 e 7 testes OK |
| Catálogos | `gerar_catalogos.py --verificar` | 54 arquivos, 0 desatualizados |

### Equilíbrio sem classe (referência: deve ser idêntico à 0.8)

| Modo | 0.8 (referência) | 0.9 (esta branch) |
|---|---|---|
| dps | Coroa de cinzas 311/s | Coroa de cinzas 311/s |
| partida | derrota aos 10:38, nível 20, 2.008 abates | derrota aos 10:38, nível 20, 2.008 abates |
| chefe | derrotado em 263,5 s | derrotado em 263,5 s |

Idêntico nos três modos: a partida sem classe não mudou.

### Equilíbrio com classe: 0.8 × 0.9 com as mesmas sementes

Comando, rodado no `main` `02a4a70` e nesta branch:

`balance_simulation.gd -- --modo=classes --classes=necromante,guerreiro,mago,arqueiro --subclasses=todas --biomas=planicie --sementes=1 --segundos=300`

O Arqueiro foi repetido com `--sementes=2,3`. É o mesmo piloto automático, sem pessoas. Dano por segundo médio da partida:

| Classe / subclasse | 0.8 | 0.9 | Observação |
|---|---|---|---|
| Necromante / Senhor dos ossos | 162/s (nível 7; o piloto não chegou à subclasse) | **926/s** (nível 9; 114 mil de dano de lacaios) | Lacaios de verdade. **Possivelmente forte demais** |
| Necromante / Lich | 162/s (mesma partida sem subclasse) | 377/s | — |
| Necromante / Ceifador de almas | 162/s (idem) | 236/s | — |
| Mago / Piromante | 1.980/s | 1.917/s | Topo nas duas versões |
| Mago / Criomante | 1.138/s | 923/s | — |
| Mago / Tempestário | 588/s | 436/s | — |
| Guerreiro / Berserker | 70/s | 42/s | O piloto quase não abate com o Guerreiro nas duas versões |
| Guerreiro / Cavaleiro rúnico | 6/s (sem subclasse) | 48/s | — |
| Guerreiro / Guardião | 6/s (sem subclasse) | 230/s (sem subclasse) | — |
| Arqueiro / Atirador de elite (sementes 1, 2, 3) | 222, 236, 265/s; 0 derrotas | 241, 320, 145/s; 2 derrotas | — |
| Arqueiro / Mestre das feras (1, 2, 3) | 748, 411, 348/s; 1 derrota | 202, 602, 337/s; 0 derrotas | Dano dos lobos: média de 10,1 mil → **16,4 mil** |
| Arqueiro / Patrulheiro (1, 2, 3) | 547, 172, 538/s; 1 derrota | 260, 311, 332/s; 1 derrota | — |

**Leitura:**

- **Necromante:** é a classe que mais muda, como era a meta. O Senhor dos ossos ficou entre os mais fortes. Na semente 1, 926/s fica abaixo do Piromante (1.917/s), mas muito acima da 0.8. É o primeiro candidato a ajuste, com mais sementes e com pessoas.
- **Mesma semente não quer dizer mesma partida.** Com 16 armas novas, o sorteio das ofertas muda.
  - As melhores partidas de Arqueiro da 0.8 vieram de achar o Pilar de terra (cerca de 70 mil de dano) ou a Poça venenosa (87 mil). Na 0.9, o piloto não os achou nessas sementes.
  - A média do Arqueiro caiu de cerca de 387/s para 305/s, mas a faixa de cada versão se sobrepõe à da outra.
  - É o efeito de **diluir o conjunto de ofertas** (76 armas em vez de 60), não de uma mudança nas armas antigas, que estão iguais.
- **Mestre das feras:** os lobos agora têm vida e podem cair, mas causam **mais** dano (16,4 mil contra 10,1 mil em média).
- **Guerreiro:** o piloto joga mal com ele nas duas versões (poucos abates). O número não diz muito sobre a classe.
- **Conclusão honesta:** 1 a 3 sementes não bastam para decidir números. **Não mexi** nos valores de design por causa dessas rodadas.
- **Ficam como pendências:**
  - medir com mais sementes;
  - decidir se as armas de lacaio devem aparecer menos para classes sem afinidade;
  - revisar o Senhor dos ossos e o ganho de fragmentos.

### Desempenho comparado com a 0.8

Simulação longa de 300 s, rodada em sequência (uma de cada vez) no `main` `02a4a70` e nesta branch, na mesma máquina. Os números são tempo de CPU por quadro, sem renderização: **não** representam um celular.

| Cenário | Versão | Média | p95 | p99 | Nós na árvore | Memória | Resultado |
|---|---|---|---|---|---|---|---|
| Sem classe | 0.8 | 2,26 ms | 6,60 ms | 7,59 ms | 337 | +18,4 MB | OK |
| Sem classe | 0.9 | 2,47 ms | 7,42 ms | 9,66 ms | 345 | +19,1 MB | OK |
| Necromante na Planície | 0.8 | 2,19 ms | 5,94 ms | 7,58 ms | 336 | +18,8 MB | OK (2 mortes) |
| Necromante na Planície | 0.9 | 3,10 ms | 7,27 ms | 11,11 ms | 392 | +18,5 MB | **o piloto não morreu** (ver abaixo) |
| Necromante na Necrópole | 0.9 | 2,55 ms | 6,85 ms | 9,00 ms | 445 | +21,9 MB | OK |

**Leitura:**

- **Sem classe:**
  - A diferença de tempo está dentro da variação entre rodadas: nesta mesma branch, uma rodada anterior deu média de 2,09 ms.
  - Há 8 nós a mais. Seis são os MultiMesh dos 6 tipos de inimigo novos, porque o `EnemyRenderer` cria um por tipo desde a 0.5. Os outros 2 são o nó do exército e o do desenho.
  - O desenho dos lacaios passou a criar as formas **só quando aparecem**. Antes, eram 23 nós a mais.
- **Necromante:**
  - Na 0.9 ele tem um exército de verdade: até 22 lacaios vivos ao mesmo tempo no smoke, e o p99 fica em cerca de 11 ms.
  - Na Planície, o piloto **não morreu em 300 s**, e a simulação longa exige pelo menos uma morte para testar o reinício. Por isso ela marcou "FALHOU". Não houve erro de execução: é mais um sinal de que o Necromante ficou forte (ver o equilíbrio).
  - O CI roda a simulação longa sem classe, que passou.

## Problemas encontrados e corrigidos

- **Lacaio temporário criado por habilidade não tinha arma de origem:** quebrava ao ler `w.s`. O lacaio agora guarda `src`, que serve de reserva.
- **Arquivo do exército passou de 1.000 linhas** (limite do `gdlint`): os comportamentos foram separados em `MinionBehaviors`.
- **A ficha de atributos era reescrita a cada 0,25 s** pela guarda compartilhada, e a ficha recalcula todas as armas. Agora só muda quando o Guardião aparece ou some.
- **Testes com contagem fixa de lacaios** falhavam no Necromante, que ganha +1 invocação. Os testes passaram a calcular o esperado.
- **Teste do baú da Necrópole:** o baú abria sozinho no mesmo quadro. O teste conta também os baús pendentes.
- **O desenho dos lacaios criava 15 nós mesmo sem lacaios** (uma forma por tipo), e a partida sem classe ficava com 23 nós a mais que a 0.8. Agora cada forma só é criada quando aparece, e a diferença caiu para 8.

## Limitações conhecidas

- **Sem teste em celular físico.** Sem teste com pessoas.
- **Equilíbrio** medido só por piloto automático. O ganho de fragmentos pode estar generoso: 2 marés em 60 s no smoke do Necromante. É o primeiro ajuste candidato.
- **Lápides:** desenhadas como placas, mas colidem como círculos.
- **Sem arte final:** lacaios e inimigos novos são formas simples, com cor e silhueta próprias, feitas no código (sem assets de terceiros).
- **Sons** (sino, mãos da cripta, ambiente) gerados por código e não ouvidos por uma pessoa.
- **Sem comando de lacaio:** tudo é automático. A esquiva de comando ficou para depois (ver o estudo).
- **Necromante forte:** o Senhor dos ossos chegou a 926/s numa semente, e o piloto não morreu em 300 s na Planície.
- **Mais armas diluem as ofertas:** para classes sem afinidade, as armas de lacaio entram no sorteio e tornam menos provável achar uma arma específica.
- **`MinionArmy`** está com cerca de 930 linhas. Comportamentos novos devem ir para `MinionBehaviors`.

## Pendências do proprietário

- Aprovar ou mudar o design (`PROPOSTO_NAO_APROVADO`):
  - necromancia;
  - 13 tipos de lacaio;
  - fragmentos e Maré;
  - restos;
  - regras;
  - Necrópole;
  - inimigos;
  - Rei sem túmulo;
  - números.
- Testar a prévia no celular:
  - uma partida de Necromante na Necrópole (é preciso vencer no Brejo antes, ou usar um perfil que já tenha vencido);
  - um Arqueiro Mestre das feras;
  - um Engenheiro com o Autômato.
- ~~Merge do PR e publicação~~: feitos pelo proprietário (ver abaixo).

## Publicação

- **PR #30** integrado pelo proprietário em 04/12/2026, por squash, no commit `2118564` do `main`.
- **CI do PR** (commit `192fdda`): "Testar e exportar" e "Publicar" com sucesso; Playwright QA 44 aprovados e 7 pulados, produção 14 aprovados e 1 pulado; WebGL 2 em Mesa/llvmpipe nos 3 perfis; prévia verificada no ar.
- **Deploy oficial:** workflow [#47367514712](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47367514712) no `main`. "Testar e exportar" e "Publicar" com sucesso. No `main`: 295 testes, 7.521 verificações, 0 falhas; smoke e simulação longa OK; Playwright QA 44 aprovados e 7 pulados, produção 14 aprovados e 1 pulado. O passo de verificação registrou: "Verificado: jogo (index.html, .js, .pck, .wasm) e Wiki respondem com o commit 2118564."
- **Sincronização:** um PR só de documentação marcou a 0.9 como `PUBLICADO` (Wiki, `site.json`, catálogos gerados, estado e continuidade). O design continua `PROPOSTO_NAO_APROVADO`: publicar não é aprovar.
