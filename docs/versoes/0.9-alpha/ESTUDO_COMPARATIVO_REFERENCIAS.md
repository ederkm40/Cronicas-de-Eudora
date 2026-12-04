# Estudo comparativo das referências: 0.9-alpha "A Arte dos Mortos"

*Pesquisa feita em **04/12/2026** (data conferida na sessão). Estado: **PESQUISA**. Nenhuma ideia daqui é design aprovado: tudo o que virou jogo na 0.9-alpha está marcado `PROPOSTO_NAO_APROVADO` no Documento Mestre.*

Este documento é a pesquisa aprofundada desta etapa. A referência **permanente** (as cinco referências, os links, os princípios e a regra de consulta) está em [`docs/design/REFERENCIAS_DE_INSPIRACAO.md`](../../design/REFERENCIAS_DE_INSPIRACAO.md).

**Regra de uso.** As referências servem para entender **princípios, escala e padrões**. Nada de nomes, textos, arte, ícones, personagens, mapas ou números de balanceamento delas foi levado para o jogo. Os nomes próprios citados aqui servem só para identificar a origem de cada dado. Os efeitos estão descritos com palavras próprias.

## Índice

1. [Fontes, datas e patches](#1-fontes-datas-e-patches)
2. [Inventário quantitativo comparado](#2-inventário-quantitativo-comparado)
3. [Critérios de contagem e divergências](#3-critérios-de-contagem-e-divergências)
4. [Estudo de invocações](#4-estudo-de-invocações)
5. [Estudo de itens, relíquias e poderes](#5-estudo-de-itens-relíquias-e-poderes)
6. [As 8 perguntas, por categoria](#6-as-8-perguntas-por-categoria)
7. [Matriz de oportunidades](#7-matriz-de-oportunidades)
8. [Ideias selecionadas e o que virou jogo](#8-ideias-selecionadas-e-o-que-virou-jogo)
9. [Ideias não selecionadas e por quê](#9-ideias-não-selecionadas-e-por-quê)
10. [Limitações de acesso](#10-limitações-de-acesso)
- Apêndice A: [Vampire Survivors e Diablo IV, relatório completo](#apêndice-a-vampire-survivors-e-diablo-iv)
- Apêndice B: [Path of Exile e Path of Exile 2, relatório completo](#apêndice-b-path-of-exile-e-path-of-exile-2)
- Apêndice C: [Sobreviventes de Eldora, relatório completo](#apêndice-c-sobreviventes-de-eldora)

## 1. Fontes, datas e patches

| Referência | Versão estudada | Fonte principal (lida nesta sessão) | Acesso |
|---|---|---|---|
| Vampire Survivors | **1.16** (28/08/2026; expansão "Legacy of the Bloodmoon") | API MediaWiki de `vampire.survivors.wiki` (`categorymembers`, `parse`), com o `revid` de cada página | HTTP 200 |
| Diablo IV | **Temporada 16, patch 3.3.0** (notas de 24/11/2026) | `d4guides.gg/en/database` (listagens "N entries" e filtros); `purediablo.com/diablo4/Necromancer_Skills` (13/06/2026) para conferir | HTTP 200. O site oficial da Blizzard é montado por JavaScript e não trouxe texto. Não houve contorno |
| Path of Exile | **3.30.0e** (liga Covens) | `poedb.tw/us/*` (cabeçalhos "Nome /N" e cartões de gema) | poedb: HTTP 200. **`poewiki.net`: 403 do próprio site (proteção contra robôs). Não houve contorno** |
| Path of Exile 2 | **0.5.5e** (1.0 anunciada para 11/12/2026) | `poe2db.tw/us/*`, incluindo `poe2db.tw/us/Minions` | poe2db: HTTP 200. **`poe2wiki.net`: 403 do próprio site. Não houve contorno** |
| Sobreviventes de Eldora | Versão 0.8 do jogo web | Cópia local dos **materiais internos fornecidos pelo proprietário** (código e documentação), lida sem executar nada | Interno. **Não existe endereço público de Wiki, e nenhum foi inventado** |

A lista completa de URLs, `revid` e datas está no fim de cada apêndice.

## 2. Inventário quantitativo comparado

Tudo foi contado nesta sessão. Os critérios estão na seção 3 e, linha por linha, nos apêndices. "—" quer dizer que a categoria não existe no jogo ou não foi contada.

| Categoria | Vampire Survivors 1.16 | Diablo IV 3.3.0 | Path of Exile 3.30 | Path of Exile 2 0.5.5e | Sobreviventes de Eldora 0.8 | **Crônicas de Eudora 0.9 (prévia)** |
|---|---|---|---|---|---|---|
| Personagens / classes | 225 personagens | 8 classes | 7 classes | 12 listadas (8 com ascendência) | 11 personagens | **12 classes + 13 personagens** |
| Especializações | — | Livro dos Mortos: 3 tipos × 3 variantes (Necromante) | 21 ascendências (+13 de liga) | 22 ascendências (23 com uma variante) | 22 (2 por personagem) | **36 subclasses** |
| Habilidades / armas | 187 armas-base | 198 habilidades ativas (23 do Necromante, com 161 modificadores) | 565 gemas ativas (303 sem Vaal e transfiguradas) | 421 entradas de gema de habilidade (402 nomes) | 14 armas | **76 armas** em **18 comportamentos** |
| Evoluções / uniões | 135 / 26 | — | 216 transfiguradas | — | 12 | **79 evoluções** |
| Modificadores de habilidade | — | 161 (Necromante); 1.600 registros de habilidade no total | 274 suportes | 558 entradas de suporte (403 famílias) | — | 37 passivas + sinergias |
| Passivas / itens passivos | 34 | 80 tabuleiros Paragon, 183 glifos | 702 notáveis, 49 keystones | 1.193 notáveis, 33 keystones | 11 | **37 passivas** |
| Itens únicos | — | 381 únicos + 13 míticos (35 do Necromante) | 1.242 (+373 variantes de liga) | 447 (+48 variantes) | — | **15 únicos** persistentes (4 novos; 3 com regra de lacaio) |
| Poderes lendários / aspectos | — | 371 aspectos (39 do Necromante) | — | — | — | — |
| Afixos | — | 506 | sem total confiável | sem total confiável | — | afixos de equipamento (2 novos) |
| Relíquias / cartas de regra | 64 relíquias; 22 arcanas + 15 darkanas | — | — | 7 bases de relíquia | 6 relíquias (2 espaços) | **29 relíquias** |
| Lacaios / invocações | 11 familiares | 4 tipos (guerreiro, mago, golem, exército) com variantes | 28 gemas de lacaio "base" (tag Minion) | 45 gemas com tag Minion; 11 companheiros; 37 suportes de lacaio | 1 arma de totem | **13 tipos de lacaio** |
| Inimigos | 392 entradas de bestiário | não contado | 1.727 entradas de monstro (com variantes) | 737 entradas | 47 tipos comuns | **36 tipos** |
| Chefes | 48 "Unique Boss" (3 medidas diferentes) | 15 ativos na temporada | 32 chefes de topo | não obtido | 10 | **6 chefes** |
| Mapas / estágios | 81 estágios | não contado | 164 nós no Atlas | 174 mapas de fim de jogo | 5 mapas | **6 biomas** |
| Sinergias | — | — | — | — | 11 | **29 sinergias** (6 novas de necromancia) |

**Leitura.** A diferença de escala é de uma a duas ordens de grandeza. O que dá para aprender com isso não é "ter 500 itens". É **como cada jogo mantém a variedade legível**:
- o Vampire Survivors com receitas e coleções;
- o Diablo IV com 3 escolhas por habilidade (1 transformação de 3 + 2 ajustes de 2);
- o Path of Exile com suportes que valem só para a habilidade em que estão;
- o Path of Exile 2 com papéis de lacaio e regras claras de morte e revive;
- Eldora com tetos, travas contra recursão e números num lugar só.

## 3. Critérios de contagem e divergências

**Critérios gerais.**
- Quando uma página da fonte declara um total, ele foi conferido contra as tabelas da própria página.
- Categorias de wiki contam **páginas**, não conteúdo; aparecem só como apoio.
- Bancos de dados (d4guides, poedb, poe2db) contam **entradas dos arquivos do jogo**, que podem incluir conteúdo legado, variantes e material ainda não lançado.
- Em Eldora, contei entradas dos objetos de configuração do código, não a documentação. Alguns documentos de lá estão desatualizados.
- Eudora: as contagens saem dos testes de catálogo (`tests/suites/catalogo.gd`), que conferem os números reais dos dados.

**Divergências identificadas (resumo; os detalhes estão nos apêndices):**

| Ponto | Divergência | Decisão |
|---|---|---|
| VS: personagens secretos das DLCs | A página diz 56; as listas somam 60 | Mantido o total declarado de 225 |
| VS: estágios-base | O texto diz 20; a tabela lista 24 | Vale a tabela |
| VS: chefes | 107 linhas de tabela, 87 páginas de categoria, 48 "Unique Boss" | Nenhuma é "a" contagem; as três foram registradas |
| VS: evoluções | Tabela com 135, categoria com 139 páginas | Vale a tabela (as 4 a mais devem ser redirecionamentos) |
| D4: limite de esqueletos | Uma fonte secundária fala em 28; as fontes lidas somam no máximo 22 | **Não reproduzido.** Registrado como 22 |
| D4: estilhaços da explosão de cadáver | 180% no d4guides (3.3.0); 110% no purediablo (13/06/2026) | Patches diferentes; vale o mais recente |
| D4: cura do guerreiro por golpe | 1% contra 2% | Rebalanceamento; vale o mais recente |
| D4: manuais de têmpera do Necromante | 26 pelo filtro, 39 no cabeçalho da classe | Registrado como divergência de filtro |
| PoE1: únicos | 1.242 (poedb, sem variantes) contra 1.146 a 1.449 em versões antigas de wikis | Depende de contar variantes e mapas; usado 1.242 |
| PoE1: transfiguradas | 216 pela página contra 210 pela heurística de nome | Vale a página |
| PoE2: ascendências | 22 ou 23, conforme se conte a variante de Lich | Registradas as duas |
| PoE2: bases de equipamento | 1.832 entradas brutas, infladas por classes não lançadas | Baixa confiança; não usado em comparação |
| Eldora: personagens e conquistas | Documentos falam em 10 personagens e 20 conquistas; o código tem 11 e 46 | Vale o código |

## 4. Estudo de invocações

### 4.1 Os padrões que aparecem nas quatro referências públicas

| Padrão | Onde aparece | O que resolve |
|---|---|---|
| **Morte do inimigo vira recurso** (cadáver → lacaio ou explosão) | D4 (3 habilidades de cadáver; guerreiros nascem de cadáver), PoE (zumbis, Unearth, detonação) | A horda deixa de ser só obstáculo e vira combustível |
| **Papéis distintos** (frente, distância, controle, suporte, campeão) | PoE2 (8 tipos de esqueleto), D4 (guerreiro, mago, golem) | O exército vira composição, não um número |
| **Morte do lacaio como efeito** (explodir, gerar recurso, disparar feitiço) | D4 (guerreiro "sacrifício"), PoE2 (disparo na morte do lacaio), PoE (suportes de explosão) | A perda deixa de ser só frustração |
| **Ressurreição com tempo**, não com recurso | PoE2 (revive automático; o relógio reinicia a cada nova morte), D4 (golem volta em 10 s) | Perder o exército no celular não pune demais |
| **Sacrifício gradual** (menos lacaios, herói mais forte) | D4 3.3.0 (Livro dos Mortos), PoE2 (trocar esqueleto por um buff que depende do tipo) | Uma decisão de identidade: exército ou herói |
| **Limite cheio vira suporte** | D4 (sacerdote temporário) | O excesso de invocação não é desperdício |
| **Lacaio herda poder do dono** | D4 (lacaios aplicam as maldições do jogador; magos contam como habilidade Core), PoE (auras compartilhadas) | Liga a build de armas à de lacaios |
| **Automatização como recompensa** | D4 (um anel dispara os tentáculos sozinho; habilidade de cadáver a cada 20 m) | Ideal para controles com poucos botões |
| **Movimento sem microgestão** | VS (familiares em 6 padrões de movimento, imunes a dano, sem ocupar espaço) | Variedade sem exigir comando |
| **Regras contra laço infinito** | PoE2 (o disparo na morte do lacaio não aceita feitiços que criam lacaios), Eldora ("eco nunca ecoa", cadeia limitada a 2 níveis) | Estabilidade e desempenho |
| **Tetos por fonte e teto global** | Eldora (teto por invocador e global; o mais antigo sai), D4 (limites por tipo) | Desempenho previsível e tela legível |

### 4.2 Classificação usada em Eudora

Cada tipo de lacaio de `data/invocacoes.json` foi pensado para preencher uma das categorias pedidas na etapa. Detalhes em [Lacaios](../../../wiki-src/combate/lacaios.md).

| Categoria | Lacaio de Eudora | Inspiração (princípio) | O que é original |
|---|---|---|---|
| Permanente de linha de frente | Guerreiro esqueleto | Guerreiros do D4, esqueletos do PoE2 | Volta sozinho da fila, ou na hora com fragmentos |
| À distância | Arqueiro esqueleto | Atirador do PoE2 | Prefere o inimigo mais distante ao alcance, atiradores primeiro |
| Dano em área | Mago espectral | Magos do D4 | Explosão **avisada** no grupo mais denso, como os ataques inimigos |
| Imune, aplica estado | Espectro | Familiares do VS (imunes a dano) | Atravessa a horda e aplica Resfriado, ligando-se às reações elementais |
| Guardião | Guardião tumular | Golem do D4 (provoca), PoE (golem que dá bônus) | Atrai os inimigos próximos e, com a relíquia certa, reduz o dano que o jogador recebe |
| Suporte que fortalece | Estandarte ósseo | Golem gigante do D4 (aura) | Não ataca: cura e fortalece os lacaios por perto |
| Consome recurso | Carniçal | Golem "devorador" do D4 | Come restos para se curar e crescer, competindo com a detonação e o sino |
| Explosivo | Carcaça volátil | Guerreiro "sacrifício" do D4 | Corre até o grupo, explode e volta pela fila |
| Campeão | Ceifador | Variante Ceifador do Livro dos Mortos | Arco largo e fragmentos extras por abate |
| Produz recurso | Lanterna de almas | Mago "de cadáver" do D4 (gera Essência) | Não luta: gera fragmentos e cura o jogador |
| Criado por morte, temporário | Revenante | Unearth do PoE2, simulacro do D4 | Nasce dos restos (sino) ou de abates (relíquia), e nunca deixa restos |
| Companheiro | Lobo espiritual | Companheiros do PoE2 | Usado pelo Mestre das feras (Arqueiro): fora da necromancia |
| Construção | Autômato de cobre | Totens do PoE, a arma de totem de Eldora | Usado pelo Engenheiro: mostra que "invocação" não é só necromancia |

## 5. Estudo de itens, relíquias e poderes

### 5.1 Como cada referência muda regras

| Referência | Estrutura | O que mais ensina |
|---|---|---|
| Vampire Survivors | 64 relíquias, cuja maioria **libera sistemas** (não números); 22 arcanas + 15 darkanas que mudam uma regra cada | Uma carta pode mudar a partida inteira (troca de recurso, defesa vira ataque, geometria, "espaço vazio dá poder") |
| Diablo IV | 381 únicos + 13 míticos; 371 aspectos (poder separado do item); 506 afixos; runas "condição + efeito" | O item de topo **transforma** uma habilidade (luvas que fazem os guerreiros golpear em arco; anel que explode a cada 6º ataque) |
| Path of Exile | 1.242 únicos; 274 suportes | O único bom **quebra uma regra** em vez de somar números |
| Path of Exile 2 | 447 únicos; 77 suportes de linhagem; 27 meta-gemas | Gatilhos por evento ("ao morrer o lacaio", "ao esquivar") com proteção contra laço |
| Eldora | 6 relíquias em 2 espaços; 11 sinergias | Toda relíquia tem 3 travas: recarga própria, teto e "não se realimenta" |

### 5.2 Classificação de efeitos por função

A tabela completa (dano, DoT, crítico, projétil, explosão, congelamento, maldição, roubo de vida, escudo, recarga, quantidade de invocações, custo, ao abater, ao morrer, ao acertar, condicional, transformação, automatização) está no Apêndice A, seção 4.4. Os padrões de únicos que habilitam builds estão no Apêndice B, seção 5.

**Conclusão aplicada na 0.9:** os efeitos novos de lacaio são **regras** (`tipo: "lacaios"`, campo `regra`), não números soltos. As 9 regras implementadas:

| Regra | O que faz | Tipo de mudança | Onde aparece |
|---|---|---|---|
| `elemento` | os lacaios passam a causar dano de um elemento | conversão | Cinza de pira; Lich (subclasse) |
| `explodir_ao_morrer` | cada lacaio que cai explode | morte = efeito | Cinza de pira |
| `poucos_e_fortes` | metade dos lacaios, cada um bem mais forte | especialização / troca | Coroa do lich |
| `almas_por_dano` | o dano dos lacaios gera fragmentos | lacaio produz recurso | Relicário das almas; Ceifador (subclasse) |
| `raio_salta` | golpes dos lacaios soltam um raio que salta | reação ao acerto | Bobina de cobre |
| `rastro_venenoso` | os lacaios deixam um rastro venenoso | geometria / DoT | Frasco de peste |
| `guarda_compartilhada` | com um Guardião de pé, o jogador recebe menos dano | defesa compartilhada | Elo tumular |
| `maldicao_fortalece` | os lacaios causam mais dano em amaldiçoados | lacaio herda o poder do dono | Sigilo da maldição |
| `restos_reerguem` | abates podem erguer revenantes temporários | criado por morte | Sino rachado; Lanterna do coveiro (relíquia regional) |

## 6. As 8 perguntas, por categoria

Respostas curtas. "Versão original" descreve o que Eudora fez ou pode fazer com palavras e regras próprias.

| Categoria | 1. O que a torna interessante | 2. Problema que resolve | 3. Decisão oferecida | 4. Variedade de builds | 5. Interação com sistemas existentes | 6. Adaptação ao ritmo de Eudora | 7. Versão original | 8. Custo e risco |
|---|---|---|---|---|---|---|---|---|
| **Lacaios permanentes com papéis** | O exército é uma composição | Invocação genérica, sem identidade | Que papel pegar na próxima oferta | Exército, guardião, campeão, suporte | Armas, evoluções, sinergias, ficha de atributos | Totalmente automático; limites pequenos; teto global de 36 | 13 tipos com alvo preferido e silhueta próprios | Médio; risco de desempenho (resolvido com MultiMesh e teto) |
| **Morte → restos → poder** | Cada abate vira munição | A horda não tem consequência | Detonar, reanimar ou alimentar o Carniçal | Ruptura, Sino, Carniçal disputam os mesmos restos | Elementos, eventos, chefe | Restos somem em poucos segundos e têm teto no chão | Restos coloridos com o tamanho de quem morreu | Baixo; risco de poluição visual (teto) |
| **Recurso de almas** | Acúmulo que vira explosão de poder | Picos de poder sem botão | Gastar para reerguer agora ou esperar a maré | Lanterna e Ceifador aceleram; relíquia converte dano | Mecânica de classe (Almas do Necromante continua separada) | Maré automática ao encher | Fragmentos de alma e a **Maré de almas** | Baixo; risco de ganho generoso demais (ver seção 8) |
| **Sacrifício** | A perda vira poder | Lacaio passivo e esquecível | Quando sacrificar | Sacrifício profano (sinergia) | Fragmentos, restos | Automático pela Adaga ritual | Sacrifica o lacaio permanente mais ferido, que volta pela fila; sem lacaio, gasta fragmentos | Médio; risco de ficar forte demais |
| **Ressurreição limitada** | Perder não é definitivo | Frustração no celular | Pagar fragmentos ou esperar | — | Fila de retorno, maré | Volta sozinha em alguns segundos | Fila de reerguer + "lacaios não deixam restos" | Baixo; laço infinito evitado por regra e testado |
| **Maldições** | Foco no alvo certo | Elites sem tática | Amaldiçoar e explorar | Mestre das maldições | Estado `amaldicoado`, reações | Aplicada por chance ao acertar | Sigilo da maldição: lacaios mais fortes em amaldiçoados | Baixo |
| **Itens que mudam regra** | Uma partida diferente | Ofertas de "+10%" esquecíveis | Aceitar a troca | Muito alta | Baú de elite, relíquia regional, conjuntos | 1 regra por relíquia; espaço limitado | 9 regras de lacaio em relíquias, únicos e subclasses | Médio; combinações fortes (testadas por regra) |
| **Gatilhos e automatização** | Ação sem botão | Pouca agência no ataque automático | Que evento alimenta o quê | Média | Esquiva, abates | 100% automático | Sino (reanimação periódica), Ruptura, maré | Médio; risco de cadeia (bloqueado) |
| **Inimigos que respondem** | A horda reage à build | Builds que nunca são contestadas | Proteger ou arriscar o exército | — | EnemyManager, chefes | Comportamentos legíveis | Caçador de ossos, Drenador de almas, Falange de lápides | Médio; risco de anular a build (valores moderados) |
| **Chefe com janela** | Momento de leitura e decisão | Chefe que só troca dano | Quebrar o ritual ou fugir | — | Fases em dados | Aviso visual e vulnerabilidade | Rei sem túmulo e o **Ritual** (quebra com 8% da vida em dano) | Médio |
| **Bioma com identidade** | Lugar novo para a build | Conteúdo que envelhece | Rota e evento | — | Eventos regionais, obstáculos, perigos | Desbloqueio por vitória | Necrópole Silente: lápides, covas, sinos fúnebres | Médio; CC0 e formas procedurais |

## 7. Matriz de oportunidades

Notas de 1 (baixo) a 5 (alto). "Risco" alto é ruim. Prioridade: **A** = entrou na 0.9; **B** = candidata a uma etapa próxima; **C** = arquivada.

| # | Oportunidade | Origem do princípio | Impacto | Originalidade | Reuso | Viabilidade | Risco | Prioridade |
|---|---|---|---|---|---|---|---|---|
| 1 | Lacaios com vida, papel e alvo preferido | D4, PoE2 | 5 | 3 | 4 | 4 | 3 | **A** |
| 2 | Restos de inimigos como recurso (detonar, reanimar, alimentar) | D4, PoE | 5 | 4 | 4 | 4 | 3 | **A** |
| 3 | Fragmentos de alma + Maré de almas | D4 (Essência), PoE2 (buff de pico) | 4 | 4 | 4 | 5 | 3 | **A** |
| 4 | Fila de reerguer com tempo e atalho pago | PoE2 (revive), D4 (golem) | 4 | 3 | 5 | 5 | 2 | **A** |
| 5 | Regras de lacaio em relíquias, únicos e subclasses | PoE (únicos que quebram regra), D4 (aspectos), VS (arcanas) | 5 | 4 | 5 | 4 | 4 | **A** |
| 6 | Sacrifício automático (Adaga ritual) | D4 (Livro dos Mortos), PoE2 | 4 | 3 | 4 | 4 | 4 | **A** |
| 7 | "Lacaios não deixam restos" e teto global | Eldora, PoE2 | 3 | 2 | 5 | 5 | 1 | **A** |
| 8 | Inimigos que reagem aos lacaios | Eldora (traços combináveis) | 4 | 4 | 4 | 4 | 3 | **A** |
| 9 | Chefe com ritual que drena lacaios e janela de quebra | Eldora (chefe com segurança), D4 | 4 | 4 | 4 | 4 | 3 | **A** |
| 10 | Bioma temático com evento próprio | Eldora, VS | 4 | 3 | 5 | 4 | 2 | **A** |
| 11 | Invocações fora da necromancia (lobos, autômatos) | PoE2 (companheiros), Eldora (totem) | 3 | 3 | 5 | 5 | 2 | **A** |
| 12 | Limite cheio vira suporte temporário | D4 (sacerdote) | 3 | 3 | 4 | 4 | 2 | B |
| 13 | Esquiva de comando (a esquiva aciona os lacaios) | D4 (comando), PoE2 | 4 | 4 | 4 | 3 | 4 | B |
| 14 | Três formas por arma no nível 3 | D4 (1 de 3 transformações) | 5 | 3 | 3 | 2 | 4 | B |
| 15 | Runas de arma (suporte local) | PoE (suportes), PoE2 (uso único) | 5 | 3 | 3 | 2 | 5 | B |
| 16 | Catalisador (medidor que dispara outra arma) | PoE2 (meta-gemas) | 4 | 4 | 4 | 3 | 4 | B |
| 17 | Vínculo de elite (aliado que copia um elite) | PoE (espectros) | 5 | 4 | 2 | 2 | 4 | C |
| 18 | Presságios (cartas de regra, uma por partida) | VS (arcanas) | 4 | 3 | 4 | 4 | 4 | B |
| 19 | Juramentos pré-partida (keystones) | PoE (keystones), Eldora (maldições opcionais) | 4 | 3 | 3 | 3 | 3 | B |
| 20 | Simulação de economia com perfis sintéticos | Eldora | 3 | 2 | 4 | 4 | 1 | B |

## 8. Ideias selecionadas e o que virou jogo

Tudo abaixo está implementado, conectado e coberto por testes executados (ver o [relatório da versão](RELATORIO.md)). Estado de design: `PROPOSTO_NAO_APROVADO`.

| Oportunidade | Implementação | Testes |
|---|---|---|
| 1. Lacaios com papel | `MinionArmy` + `MinionBehaviors` + `MinionRenderer`; 13 tipos em `data/invocacoes.json`; 4 comportamentos de arma novos (`lacaio`, `restos`, `reanimar`, `sacrificio`) e 16 armas | `tests/suites/lacaios.gd` |
| 2. Restos | Inimigos derrotados deixam restos (duração e teto em dados) quando a build tem lacaios ou restos; Ruptura de restos, Sino dos mortos, Carniçal | `lacaios.gd`, smoke |
| 3. Fragmentos e maré | Ganho por abate, por abate de lacaio, por elite e por chefe; maré ao encher | `lacaios.gd` |
| 4. Fila de reerguer | Lacaio permanente que cai volta sozinho, ou na hora com fragmentos | `lacaios.gd` |
| 5. Regras | 9 regras em 9 relíquias, 3 únicos, sinergias e subclasses (Ceifador, Lich) | `lacaios.gd`, `necropole.gd`, validador de conteúdo |
| 6. Sacrifício | Adaga ritual + sinergia Sacrifício profano | `lacaios.gd` |
| 7. Segurança | Teto global de 36; lacaios nunca deixam restos; validador rejeita lacaio sem tipo ou com regra desconhecida | `lacaios.gd`, `necropole.gd` |
| 8. Inimigos que reagem | Caçador de ossos, Drenador de almas, Falange de lápides (comportamentos novos do `EnemyManager`) | `necropole.gd`, smoke |
| 9. Chefe | Rei sem túmulo com o estado **Ritual** (drena lacaios, chama servos, fica vulnerável e quebra com dano concentrado). A Sentinela não mudou | `necropole.gd` |
| 10. Bioma | Necrópole Silente: lápides, covas, sinos fúnebres, som ambiente, 6 inimigos, relíquia regional; liberada ao vencer no Brejo | `necropole.gd`, `selecao.gd`, smoke |
| 11. Fora da necromancia | Mestre das feras (lobos) e Engenheiro (autômato); a matriz confere que **nem toda classe virou necromante** | `matriz_de_classes.gd` |

As builds pedidas existem como **sinergias** (ativadas pelos comportamentos e elementos da build):
- **Exército** (3 armas de lacaio);
- **Ceifador de almas** (lacaio + restos; o dano dos lacaios gera fragmentos);
- **Sacrifício profano** (lacaio + sacrifício);
- **Mestre das maldições** (lacaio + 2 armas de sombra; amaldiçoa e bate mais em amaldiçoados);
- **Necromante elemental** (2 lacaios + raio; golpes soltam raios que saltam);
- **Cortejo fúnebre** (restos + reanimação; abates erguem revenantes).

O "Comandante espectral" não virou sinergia própria. Ele é a combinação do Grimório espectral (magos) com o Estandarte dos mortos e a subclasse Senhor dos ossos.

**Ponto de atenção registrado:** no smoke de 60 s, o Necromante na Necrópole chegou a 2 marés. O ganho de fragmentos pode estar generoso. O valor **não** foi mudado nesta etapa, porque falta medir partidas inteiras com jogadores reais. Fica como item de balanceamento.

## 9. Ideias não selecionadas e por quê

| Ideia | Por que ficou de fora agora |
|---|---|
| Esquiva de comando | A esquiva já carrega "disparo na esquiva" e eventos de classe. Somar comando de lacaio arrisca transformar a esquiva em obrigação de dano. Precisa de teste de sensação no celular |
| Três formas por arma | Triplica arte, textos e testes de 76 armas. Bom candidato, mas para uma etapa dedicada |
| Runas de arma | Explosão combinatória de testes e de interface de oferta (escolher a arma-alvo numa tela pequena) |
| Catalisador | Exige uma camada nova de gatilhos com recarga interna. O risco de cadeia pede uma decisão técnica própria |
| Vínculo de elite | Exige rodar a IA de inimigos como aliados: custo alto no `EnemyManager`, que a etapa pede para não inchar |
| Limite cheio vira suporte | Útil, mas o teto global de 36 quase nunca enche nas simulações. Ganho baixo agora |
| Presságios / juramentos | Mexem na estrutura da partida inteira. Melhor depois de estabilizar o equilíbrio das 36 subclasses |
| Lacaio que veste itens / leva equipamento | Conflita com o equipamento persistente e com o save. Exigiria migração |
| Lacaio que copia o equipamento do dono | Mesmo motivo; e o "talismã que redireciona bônus" já está coberto pelos únicos com regra |
| Reserva de recurso (estilo Spirit) | Mais um recurso na tela do celular. Fragmentos + fila cobrem a necessidade com menos interface |
| Coleções com centenas de entradas | Contraria a regra do projeto de não criar conteúdo só para aumentar contagens |

## 10. Limitações de acesso

- `poewiki.net` e `poe2wiki.net` responderam **403 (proteção contra robôs do próprio site)**. Não houve tentativa de contorno. As contagens do PoE e do PoE2 vêm de `poedb.tw` e `poe2db.tw`, que contam entradas de arquivo.
- `diablo4.blizzard.com/pt-br` é montado por JavaScript e não trouxe texto utilizável.
- No D4, não foram contados regiões, masmorras, tipos de inimigo nem moedas.
- No PoE e no PoE2, não há total confiável de afixos e de nós da árvore. Os chefes do PoE2 não foram obtidos.
- O PoE2 está às vésperas da 1.0 (11/12/2026), e o poe2db pode misturar dados das duas versões.
- Eldora: nada foi executado. Assets de lá têm licença restritiva e **não foram nem serão** levados para Eudora.
- Percentuais das referências mudam em hotfix. Os números servem como fotografia de 04/12/2026.

---

## Apêndice A: Vampire Survivors e Diablo IV

*Relatório de pesquisa preservado como foi revisado nesta sessão. Os títulos internos foram rebaixados um nível.*

Para: Crônicas de Eudora (RPG de ação isométrico de hordas, mobile, Godot)
Data da consulta: **2026-12-04** (conferida com `date` na sessão)
Revisão: **2ª versão**. A rede da sessão foi ampliada e as contagens foram refeitas nas fontes originais. A 1ª versão usava apenas trechos de busca; as diferenças aparecem na coluna "Mudou?" e na seção 0.

### Método

- **Vampire Survivors (VS):** API MediaWiki pública de `vampire.survivors.wiki`.
  - `list=allcategories&acprop=size`: tamanho de cada categoria.
  - `list=categorymembers` com `cmlimit=500` e paginação: membros de cada categoria.
  - `action=parse`: texto e tabelas renderizadas das páginas. A revisão (`revid`) de cada página está na tabela.
  - As tabelas foram contadas com BeautifulSoup, linha por linha. A separação base/DLC cruza o nome de cada item com as categorias de DLC da wiki (`Category:Legacy of the Moonspell` etc.).
  - O que não pertence a nenhuma categoria de DLC foi contado como "jogo-base", o que inclui as atualizações gratuitas posteriores à 1.0.
  - A wiki também cobre o derivado *Vampire Crawlers* (categorias "Crawlers ..."). Esse conteúdo foi **excluído**.
- **Diablo IV (D4):**
  - Listagens do `d4guides.gg/en/database`, que trazem a linha "N entries" e aceitam filtros por URL (`?class=necromancer`, `?type=active`, `?category=core`, `?rarity=mythic_unique`). Todas indicam **Season 16 · Patch 3.3.0**, atualizadas entre 22/09 e 04/12/2026.
  - Páginas de habilidade individuais do d4guides.
  - `purediablo.com/diablo4/Necromancer_Skills`, editada em 13/06/2026, para conferir a estrutura e as divergências.
- **Acesso:**
  - Todas as URLs responderam HTTP 200, sem desafio anti-robô.
  - `diablo4.blizzard.com/pt-br` devolveu uma página montada por JavaScript, quase sem texto (9 caracteres). Não há dados utilizáveis sem executar o JS, e não tentei contornar.
  - `purediablo.com/diablo4/Book_of_the_Dead` não existe (404).
  - `purediablo.com/diablo4/Necromancer_Corpse_Skills` está desatualizada (editada em 25/07/2024).
- **Textos:** os efeitos estão descritos com palavras próprias. Nomes próprios aparecem só como identificadores de referência.
- **Confiança:**
  - **A** = contado ou lido diretamente na fonte nesta sessão.
  - **A/I** = lido na fonte, mas a fonte se contradiz internamente (explicado na linha).
  - **C** = inferência minha a partir de dados A.
  - **(CP)** = conhecimento prévio, não verificado.

---

### 0. O que mudou em relação à 1ª versão

| Item | 1ª versão (trechos de busca) | Agora (fonte original) | Causa da diferença |
|---|---|---|---|
| Versão de referência do VS | 1.14 | **1.16** (28/08/2026, lançamento da Legacy of the Bloodmoon); 1.15 em 06/06/2026 | A busca não mostrava a página Version History atual |
| Personagens jogáveis do VS | 165 (fandom, ≈ jul/2026) | **225** (56 base + 169 DLC) | O fandom é outra wiki, mais antiga; a 1.15 e a Bloodmoon acrescentaram personagens |
| Darkanas | 15 (explicação "12 + 3") | **15**, mas a explicação estava errada: 5 (1.11) + 1 (1.13) + 3 (1.14) + 3 (1.15) + 3 (inferido: Bloodmoon) | Corrigido pelo Version History |
| Relíquias | 44+ (Rogue Ranker) | **64** | A fonte secundária estava defasada e contava de outro jeito |
| Bestiário | 180 | **392** entradas únicas | A fonte secundária estava errada ou defasada |
| Evoluções / uniões | 121 / 44 (fonte fraca) | **135 / 26** (tabelas da página Weapons) | A fonte fraca estava errada |
| Armas básicas | 58 (jan/2024) | **187** | Defasagem de quase 3 anos |
| PowerUps | 14 / 19 / 22 | **27** (inclui os "selos") | Cronologia |
| Estágios | não levantado | **81** | — |
| Patch do D4 | Temporada 15, 3.2.4 | **Temporada 16, 3.3.0** | A Temporada 16 começou em 24/11/2026 |
| Habilidades do Necromante | "19 em 6 grupos" (antigo) | **23 ativas + 161 modificadores** | A árvore foi refeita em Lord of Hatred |
| "28 esqueletos" | aceito como máximo condicional | **não reproduzido**: as fontes desta sessão somam no máximo 22 | Ver 2.3 |
| Sacrifício | "menos lacaios ou menos dano" | confirmado, com os valores da Temporada 16 | — |
| Únicos e aspectos do Necromante | não levantado | **35 únicos, 39 aspectos** | — |

---

### 1. Vampire Survivors: inventário quantitativo

**Versão:** a página Version History (revid 95115) registra a **Patch 1.16, de 28/08/2026**, como a mais recente; a 1.16 só trouxe a expansão Legacy of the Bloodmoon. Consulta feita em 04/12/2026.

#### 1.1 Tabela de contagens

| Categoria | Quantidade | Base / DLC | Método e URL | Inclusões / exclusões | Conf. | Mudou? |
|---|---|---|---|---|---|---|
| Personagens jogáveis oficiais | **225** | Base 56 (34 padrão + 22 secretos); DLC 169 | Texto de `/w/Characters` (revid 98831); conferido somando as listas da página | Exclui NPCs/mercadores e personagens não lançados ("/Unused") | A/I | Sim (era 165) |
| ↳ por DLC (listas da página) | Moonspell 12, Foscari 8, Emergency Meeting 9, Operation Guns 12, Ode to Castlevania 96 (20 visíveis + 20 ocultos + 56 secretos), Emerald Diorama 16 (12 + 4 secretos), Ante Chamber 4, Bloodmoon 12 | soma = 169 | idem | — | A | Novo |
| ↳ observação | A página diz "56 secretos" nas DLCs, mas só Ode to Castlevania já tem 56, e a Emerald tem mais 4 (= 60). A página Expansions diz que Moonspell lançou com 8 personagens; a lista atual tem 12 (4 vieram depois) | — | — | — | A/I | — |
| Categoria `Characters` | 240 páginas (+5 subcategorias) | — | `categorymembers` | Inclui mercadores, NPCs, a página "Random" e duplicatas de duplas | A | Não usar como contagem |
| Armas-base (subíveis) | **187** | Base 49; Ode to Castlevania 70; Emerald 17; Operation Guns 11; Moonspell 10; Bloodmoon 10; Foscari 8; Emergency Meeting 8; Ante Chamber 4 | Linhas da tabela "Base Weapons" de `/w/Weapons` (revid 98802) × categorias de DLC | "Base" inclui armas de atualizações gratuitas | A | Sim (era 58) |
| Evoluções | **135** | Base 34; Ode to Castlevania 40; Emerald 23; Operation Guns 11; Moonspell 7; Emergency Meeting 7; Bloodmoon 5; Foscari 4; Ante Chamber 4 | Tabela "Evolutions" de `/w/Weapons` | A categoria `Evolutions` tem 139 páginas (diferença de 4, provavelmente redirecionamentos ou variantes) | A | Sim (era 121) |
| Uniões | **26** | Ode to Castlevania 18; base 3; Bloodmoon 3; Moonspell 1; Foscari 1 | Tabela "Unions" e categoria `Unions` (26) | — | A | Sim (era 44) |
| Presentes ("Gifts", armas) | 4 armas (categoria com 7, incluindo passivos-presente) | — | Tabela "Gifts" e categoria | Item extra vindo do baú, sob condição; não ocupa espaço | A | Novo |
| Armas "contraparte" | 21 | — | Tabela "Counterpart Weapons" | Versões duplicadas que algumas arcanas e personagens dão | A | Novo |
| Armas especiais | 21 (tabela) / 30 (categoria) | — | `/w/Weapons` e `Category:Special weapons` | A categoria inclui arcanas que funcionam como arma e itens consumíveis | A/I | Novo |
| Itens passivos | **34** + 1 passivo-presente da Bloodmoon | Base 21 (17 normais + 4 especiais); DLC 13 (Foscari 1, Emergency Meeting 8, Operation Guns 1, Ode to Castlevania 2, Ante Chamber 1) | Texto de `/w/Passive_items` (revid 97488) | O passivo da Bloodmoon é presente e não ocupa espaço | A | Confirmado |
| Familiares (ajudantes de IA) | **11** | Ode to Castlevania | Tabela "Familiars" de `/w/Passive_items` | Ver 3.1 | A | Novo |
| PowerUps (loja permanente) | **27** (inclui os selos) | — | Texto de `/w/PowerUps` (revid 98803); a categoria tem 25 páginas | — | A | Sim |
| Relíquias | **64** | — | Linhas da tabela de `/w/Relics` (revid 97380); categoria com 65 páginas − 1 página-índice | Inclui 13 "Aspects" sem efeito descrito em parte delas | A | Sim (era 44+) |
| Arcanas | **22** (0 a XXI) | base | Texto e tabela de `/w/Arcanas` (revid 98689); categoria com 23 − índice | — | A | Confirmado |
| Darkanas | **15** | 1.11: 5; 1.13: 1; 1.14: 3; 1.15: 3; restam 3 marcadas com nota "b" na tabela (provavelmente Bloodmoon) | Texto "currently 15", tabela com 15 linhas, Version History | A origem das 3 últimas é inferida | A + C | Explicação corrigida |
| Pickups | 37 listados + 8 "não listados" | — | `Category:Pickups` (38 − índice) e `Category:Unlisted pickups` | — | A | Novo |
| Entradas do bestiário | **392** únicas | `Base Game Enemies` 183 · `DLC Enemies` 237 (as categorias se sobrepõem a variantes) | Texto de `/w/Enemies` (revid 98716); `Category:Bestiary enemies` = 393 páginas | Exclui inimigos do Crawlers | A | Sim (era 180) |
| ↳ tabela geral de inimigos | 418 linhas (48 marcadas "Unique Boss", 6 "Boss") | — | Tabela "List of enemies" de `/w/Enemies` | Inclui variantes | A | Novo |
| Chefes | tabela "Boss": **107** linhas; `Category:Bosses` com 87 páginas + 7 "Special Bosses" | — | `/w/Enemies` e categorias | A tabela conta cada aparição ou variante; a categoria conta páginas | A/I | Novo |
| Estágios | **81** = 34 principais + 47 exclusivos do modo Aventura | Principais: 24 base + 10 DLC (Moonspell 1, Bloodmoon 1, Foscari 2, Emergency Meeting 1, Operation Guns 2, Ode to Castlevania 1, Emerald 1, Ante Chamber 1) | Texto e tabelas de `/w/Stages` (revid 99330) | O texto diz "20 estágios-base", mas a tabela já lista 24: texto defasado. Também cita "18 + 41" estágios de aventura, o que não fecha com 47 | A/I | Novo |
| Aventuras | 9 (+ página-índice) | — | `Category:Adventures` | — | A | Novo |
| DLCs | **8** (6 pagas, 2 gratuitas) | Moonspell 15/12/2022; Foscari 13/04/2023; Emergency Meeting 18/12/2023; Operation Guns 09/05/2024; Ode to Castlevania 31/10/2024; Emerald 10/04/2025 (gratuita); Ante Chamber 28/10/2025 (gratuita); Bloodmoon 28/08/2026 | `/w/Expansions` (revid 95620) e `Category:DLC` (8 subcategorias) | — | A | Confirmado |
| Colecionáveis (menu Coleção) | **512** no total; versão 1.0: 132; "EXTRA": 63; DLCs: 20, 20, 17, 25, 28, 156, 41, 10 | — | Texto de `/w/Collection` (revid 97376) | Armas, passivos, pickups, relíquias e arcanas | A | Novo |
| Conteúdo removido | 4 páginas (1 do Crawlers) | — | `Category:Removed content` | — | A | Novo |

**Contribuição de cada DLC segundo `/w/Expansions` (texto da wiki):**

| DLC | Personagens | Armas | Passivos | Estágios | Relíquias | Outros |
|---|---|---|---|---|---|---|
| Moonspell | 8 (no lançamento) | 13 | 1 | 1 | 1 | aventura |
| Foscari | 8 | 13 | 1 | 2 | 1 | aventura |
| Emergency Meeting | 9 | 15 | 9 | 1 | — | aventura |
| Operation Guns | 12 | 22 | 1 | 2 | — | 3 pickups |
| Ode to Castlevania | 96 | 126 | — | 1 | 11 | 6 seletores, 5 pickups |
| Emerald Diorama | 12 | 16 | — | 1 | 1 | grupos de personagens ("parties") |
| Ante Chamber | 4 | 8 | 1 | 1 | 1 | — |
| Bloodmoon | 12 | 16 | 1 | 1 | — | aventura |

Neste texto, "armas" soma armas-base e evoluções.

---

### 2. Diablo IV: inventário quantitativo

**Versão:** Season 16 ("Season of Tyrael's Gambit"), **Patch 3.3.0**. As notas da Blizzard saíram em 24/11/2026, segundo o feed do d4guides.

#### 2.1 Tabela geral (d4guides, linha "N entries" de cada listagem)

| Categoria | Quantidade | Recorte | URL | Critério | Conf. | Mudou? |
|---|---|---|---|---|---|---|
| Classes | **8** (Bárbaro, Druida, Necromante, Ladino, Feiticeiro, Spiritborn, Paladino, Warlock) | 3.3.0, 25/09/2026 | /en/database/classes | — | A | Confirmado |
| Recurso e mecânica de cada classe | Necromante: Essência + Livro dos Mortos. As outras 7 têm, cada uma, recurso próprio e um sistema exclusivo | — | idem | — | A | Novo |
| Itens únicos + míticos | **395** registros: 381 únicos + 13 míticos (sobra 1 registro sem raridade nos filtros) | 3.3.0, 02/12/2026 | /en/database/items, `?rarity=unique`, `?rarity=mythic_unique` | — | A/I | Novo |
| Únicos por classe | Bárbaro 28, Druida 36, Necromante **35**, Ladino 32, Feiticeiro 36, Spiritborn 23, Paladino 23, Warlock 38 (soma 251; os outros ≈144 servem a qualquer classe) | 3.3.0 | /en/database/classes | — | A + C | Novo |
| Míticos | **13** | 3.3.0 | `?rarity=mythic_unique` | Todos caem de qualquer chefe "uber" com a mesma chance; também podem ser fabricados | A | Confirmado |
| Aspectos (Códex de Poder) | **371**; 173 ofensivos; Necromante **39** (20 ofensivos, 2 defensivos, 9 utilitários, 6 de recurso, 2 de mobilidade) | 3.3.0, 03/12/2026 | /en/database/aspects (+ filtros) | — | A | Novo |
| Afixos | **506** | 3.3.0 | /en/database/affixes | Inclui afixos maiores | A | Novo |
| Manuais de têmpera | **184**; Necromante 26 pelo filtro de classe e 39 no cabeçalho da página da classe | 3.3.0 | /en/database/temper | A diferença deve vir de manuais genéricos que o cabeçalho conta | A/I | Novo |
| Gemas | **56** = 7 tipos × 8 qualidades | 3.3.0, 27/10/2026 | /en/database/gems | Cada gema tem 3 efeitos: arma, armadura, joia | A | Novo |
| Runas | **64** = 24 de ritual + 40 de invocação | 3.3.0 | /en/database/runes | A runa de ritual gera "oferenda" quando uma condição acontece; a de invocação gasta a oferenda para disparar um efeito | A | Novo |
| Palavras rúnicas | 19 | 3.3.0 | /en/database/runewords | Fabricadas no Cubo Horádrico | A | Novo |
| Tabuleiros Paragon | **80** (10 por classe) | 3.3.0 | /en/database/paragon-boards | — | A | Novo |
| Glifos | **183**; Necromante 23 | 3.3.0 | /en/database/glyphs | — | A | Novo |
| Registros de habilidade | **1.600**, dos quais **198** habilidades ativas; o resto são modificadores de escolha | 3.3.0 | /en/database/skills, `?type=active` | — | A | Novo |
| Mercenários | **4** (tanque, corpo a corpo, à distância, conjurador), com 28 habilidades cada | 3.3.0, 22/09/2026 | /en/database/mercenaries | Um luta ao lado; um segundo entra como reforço num gatilho escolhido | A | Confirmado |
| Chefes | **15** ativos na Temporada 16, dos quais 14 "uber"; mais chefes de mundo, de masmorra e da temporada | S16 | /en/bosses | — | A | Novo |
| Talismãs (sazonal) | 10 selos · 359 amuletos · 45 conjuntos | S16 | /en/database/talismans | — | A | Novo |
| Cubo Horádrico | 1.164 receitas, 118 grupos de receitas, 66 materiais/itens | 3.3.0 | /en/database/horadric-cube | — | A | Novo |
| Materiais de fabricação | 42 | 3.3.0 | /en/database/crafting-materials | — | A | Novo |
| Chaves de masmorra | 24 | 3.3.0 | /en/database/dungeon-keys | — | A | Novo |

**Não levantado:** regiões, número de masmorras, tipos de inimigo e moedas. Não há listagem com contagem nas fontes acessíveis. A página da Blizzard é montada por JavaScript, e a navegação do purediablo não traz contagem confiável.

#### 2.2 Necromante: habilidades (Patch 3.3.0)

Fonte: filtros de classe do d4guides (`?class=necromancer&type=...&category=...`), conferidos contra o purediablo (13/06/2026). O purediablo marca 69 grupos "Pick only 1", o que dá 23 habilidades × 3 grupos.

| Grupo | Ativas | Modificadores | Habilidades |
|---|---|---|---|
| Básicas (geram Essência) | 4 | 28 | Bone Splinters, Reap, Decompose, Hemorrhage |
| Core (gastam Essência) | 6 | 42 | Bone Spear, Blight, Sever, Blood Surge, Blood Lance, **Skeleton Mage** |
| Cadáver | 3 | 21 | Corpse Explosion, Corpse Tendrils, **Skeleton Warrior** |
| Macabro | 4 | 28 | Blood Mist, Bone Spirit, Bone Prison, **Golem** |
| Maldição | 2 | 14 | Iron Maiden, Decrepify |
| Suprema | 4 | 28 | **Army of the Dead**, Bone Storm, Blood Wave, Soulrift |
| **Total** | **23** | **161** | 184 registros |

**Estrutura de cada habilidade (A):** 7 modificadores divididos em 3 grupos exclusivos.
- 1º grupo: escolha 1 de 3 **transformações**, que mudam a regra da habilidade.
- 2º e 3º grupos: escolha 1 de 2 cada, com ajustes numéricos ou de estado.

O jogador faz, portanto, 3 escolhas por habilidade.

**Lacaios e cadáveres em detalhe (d4guides 3.3.0). Valores descritos, não copiados:**

| Habilidade | Base | Transformações (escolha 1 de 3) | Outros modificadores |
|---|---|---|---|
| Guerreiro esquelético (Cadáver) | **Passivo:** a cada 2 s, ergue um guerreiro a partir de um cadáver próximo, até **4**; cada um causa 65% por golpe. **Ativo (recarga de 10 s):** manda todos saltarem num alvo | (a) **mais 3** guerreiros no limite; (b) **"sacrifício":** guerreiros perdem 25% da vida por segundo em combate, explodem ao morrer (150%) e renascem a cada 0,5 s; (c) com o limite cheio, invocar cria um **sacerdote** temporário que dá +15% de chance de crítico aos lacaios e os cura por completo em 8 s | +25% de dano por 10 s após o comando, ou cura o jogador em 1% da vida a cada golpe; Vulnerável (30%) ou acúmulos de Determinação |
| Mago esquelético (Core, custa 30 de Essência) | Até **3** magos, 80% por ataque | (a) **mais 2** no limite; (b) passa a ser habilidade de Cadáver: exige cadáver, e cada mago ativo dá +50% de regeneração de Essência; (c) **singularidade:** gasta toda a Essência para criar 1 mago temporário cuja força e duração crescem com o que foi gasto | Dano que cresce com o tempo de vida do mago (15%→25%) ou +5% de crítico contra alvos atingidos; acúmulo de recurso conforme a variante do Livro, ou +30% contra alvos controlados |
| Golem (Macabro, recarga de 16 s) | **Passivo:** 1 golem (125%) que renasce 10 s após morrer. **Ativo:** salta, fica imparável, provoca, recebe −30% de dano e devolve espinhos por 6 s | (a) **3 golens menores** (60% do dano, +30% de velocidade de ataque); (b) **erupção** ao comandar (300%), e devora cadáveres próximos para reduzir a própria recarga; (c) **golem gigante** com aura que acelera os outros lacaios em 20% | Imparável também para o jogador por 3 s, ou +30% contra Vulneráveis; Enfraquecer ao atacar, ou acúmulos de recurso conforme a variante |
| Exército dos Mortos (Suprema, recarga de 60 s) | Durante 7 s surgem esqueletos que **explodem** perto de inimigos (120%) e atordoam por 2 s | (a) variante de **gelo** que congela; (b) esqueletos **convergem no alvo**, e cada explosão aumenta o dano das próximas; (c) enquanto ativo, lacaios recebem −90% de dano e causam +30% | +2% de dano por lacaio ativo, ou −20 s de recarga; invoca 1 esqueleto explosivo a cada 4 s de forma passiva, ou 50% de chance de deixar cadáver |
| Explosão de Cadáver (Cadáver) | Detona 1 cadáver (180%) | (a) vira **nuvem** de dano contínuo (escuridão); (b) vira **8 estilhaços** perfurantes (osso); (c) +50% de tamanho e de dano | Orbe de sangue (20%) ou +15 de Essência; detona +2 cadáveres, ou o cadáver pode ser usado mais 1 vez |
| Tentáculos de Cadáver (Cadáver, recarga de 11 s) | Desacelera 50% e depois **puxa** os inimigos para o cadáver | (a) **não consome** o cadáver e imobiliza depois de puxar; (b) lançado **no próprio jogador**, sem cadáver, e fortifica por inimigo atingido; (c) sem atraso e com dano maior | Crítico ou Vulnerável; Essência ou chance de efeito ao acertar |

**Livro dos Mortos (A, d4guides, guia revisado em 29/11/2026 para 3.3.0):**
- 3 tipos × 3 variantes.
  - Guerreiros: Escaramuçador, Defensor, Ceifador.
  - Magos: Sombra, Frio, Osso.
  - Golem: Osso, Sangue, Ferro.
- Desde Lord of Hatred, os três tipos são habilidades separadas na árvore. O Livro escolhe a variante ou o sacrifício.
- **Sacrifício na Temporada 16:** os lacaios continuam ativos, mas em menor número (no caso do golem, com menos dano), e o jogador ganha um bônus permanente. Exemplos:
  - Ceifadores: +40% de dano às habilidades Core.
  - Defensores: +100% de resistências.
  - Magos de osso: +40% de dano.
  - Magos de sombra: +40 de Essência máxima.
  - Magos de frio: 20% de redução de dano.
  - Golem de sangue: +40% de vida máxima.
- O mesmo guia diz que a 3.3.0 deixou o sacrifício "muito mais forte": até a build de lacaios sacrifica os Ceifadores, porque os magos agora contam como habilidade Core.

#### 2.3 Únicos e aspectos de lacaios do Necromante (A, d4guides 3.3.0)

| Item / aspecto | O que muda (descrito com minhas palavras) | Tipo de mudança |
|---|---|---|
| Coroa dos lacaios ("Undercrown") | +4 no limite de guerreiros e de magos, e mais dano de invocação | Quantidade |
| Luvas "Deathgrip" | +1 guerreiro, e os guerreiros passam a golpear em arco | Quantidade + **regra** (ataque em área) |
| Luvas "Hand of Naz" | +1 mago, e os magos viram arquimagos | **Transformação** |
| Anel "Ring of Mendeln" | A cada 6º ataque de cada lacaio, uma explosão física | **Regra** (gatilho por contagem) |
| Anel "Pact of Bone" | Velocidade de ataque e crítico para os lacaios, e um efeito quando um lacaio morre | **Ao morrer o lacaio** |
| Maça "Mace of King Leoric" | O golem **devora** um esqueleto a cada 8 s para se curar ou fortalecer | **Lacaio consome lacaio** |
| Calças "Blood Moon Breeches" | Lacaios têm chance de aplicar as maldições do jogador | **Lacaio herda poder do jogador** |
| Arma "Sanguivor" | O dano das invocações aplica uma maldição vampírica; consumir cadáver coleta "almas" | Conversão + recurso |
| Arma "The Mortacrux" | Consumir cadáver pode criar um simulacro esquelético temporário | **Criado por consumo** |
| Luvas "Howl from Below" | A Explosão de Cadáver vira um esqueleto explosivo que corre até o inimigo | **Transformação** (explosão vira lacaio) |
| Arma "Black River" | A Explosão de Cadáver consome até 4 cadáveres extras e fica mais forte | Consumo em massa |
| Anel "Ring of the Sacrilegious Soul" | Os Tentáculos ganham todos os modificadores e disparam sozinhos a cada 16 s | **Automatização** (ótimo para mobile) |
| Aspecto da Seleção Natural | Com 1 só tipo de lacaio ativo, esse tipo fica bem mais forte | **Especialização** |
| Aspecto do Grande Banquete | Invocações causam mais dano, mas cada lacaio **drena Essência** | **Manutenção / custo** |
| Aspecto Requiem | +10 de Essência máxima por lacaio ativo | **Lacaio produz recurso** |
| Aspecto Sacrificial | Bônus de sacrifício +80% | Reforça a troca |
| Aspecto da Defesa da Morte | +30% de vida para o jogador e os lacaios | Defesa compartilhada |
| Aspecto do Cadáver Rastejante | A cada 20 m percorridos, dispara uma habilidade de cadáver | **Gatilho por movimento** |
| Tabuleiro "Hulking Monstrosity" | Golem muito mais forte, e os sacrifícios de guerreiros e magos também mudam | Especialização |
| Tabuleiro "Cult Leader" | Lacaios convertem bônus de velocidade de ataque em dano | Conversão de atributo |
| Runa de ritual "Ur" | Gera oferenda quando um lacaio **mata ou morre** | Recurso por evento de lacaio |
| Runa de ritual "Nagu" | Gera oferenda por **manter** até 5 invocações vivas | Recurso por manutenção |

**Limite máximo de esqueletos (C):** somando o que esta sessão confirmou:
- Guerreiros: 4 + 3 (modificador) + 4 (coroa) + 1 (luvas) = 12.
- Magos: 3 + 2 + 4 + 1 = 10.
- Total: 22 esqueletos, mais 1 golem ou 3 golens menores.

O número de **28** da PC Gamer (1ª versão) não foi reproduzido. Pode vir de outro efeito, de outra versão ou de outra forma de contar.

#### 2.4 Divergências entre fontes (D4)

| Ponto | d4guides (3.3.0, 02/12/2026) | purediablo (13/06/2026) | Explicação |
|---|---|---|---|
| Dano por estilhaço da Explosão de Cadáver em forma de estilhaços | 180% (o changelog da página registra 100% → 180%) | 110% | Patches diferentes; vale o d4guides, que é o mais recente |
| Cura dos guerreiros por golpe | 1% da vida | 2% | Rebalanceamento posterior |
| Passivas-chave | não aparecem na listagem (só ativas e modificadores) | a introdução da página ainda cita "Key Passives" | Não confirmado se ainda existem como grupo na 3.3.0 |
| Página de cadáveres | — | Necromancer_Corpse_Skills, de 25/07/2024 (antes de Lord of Hatred) | Desatualizada; não usada para números |

---

### 3. Estudo de invocações (o mais importante)

#### 3.1 Familiares do Vampire Survivors (A, `/w/Passive_items`, tabela "Familiars")

Regras gerais, conforme a página:
- Os 11 familiares vêm da DLC Ode to Castlevania e são controlados por IA.
- Chegam por uma "forja de familiares" (seletor) ou por passivas de personagem.
- **Não ocupam espaço de passivo**, sobem de nível junto com o personagem e **não recebem dano**.
- Cada familiar tem armas próprias e opções de melhoria limitadas e sorteadas.
- **Pode haver cópias** do mesmo familiar.

| Comportamento de movimento | Quantos | Função | Ideia para Eudora |
|---|---|---|---|
| Corre em direção aos inimigos | 1 | Ataque avançado | Batedor |
| Fica perto dos inimigos | 1 | Pressão constante | Caçador |
| Fica perto do personagem | 6 | Escolta, aura | Guarda |
| Move-se no sentido oposto ao do jogador e distrai | 1 | Isca | Isca |
| Foge do personagem e distrai | 1 | Isca e espalha os inimigos | Isca |
| Segue o caminho percorrido pelo jogador | 1 | Rastro de dano | Rastro |

Seis padrões de movimento e nenhuma decisão de mira: é um modelo excelente para ataque automático.

Outros "lacaios" do VS (A, páginas das armas): uma arma de gatos que **consome pickups esquecidos no chão** e ganha efeitos com isso; duas armas de pássaros que **orbitam** o jogador e se fundem numa união. A categoria `Summoned minions` (18) agrupa entidades como o Esqueleto, que é inimigo: não são lacaios do jogador.

#### 3.2 Arquétipos (D4 + VS)

Legenda: **P** = permanente, **T** = temporária, **C** = condicionada, **M** = criada por morte, **G** = guardião, **E** = explosiva, **S** = suporte, **F** = fortalece outros, **Cons** = consome recurso, **Prod** = produz recurso.

| Arquétipo | Tipo | Alvo e comportamento | Limite e duração | Custo e manutenção | Renovação | Interações-chave |
|---|---|---|---|---|---|---|
| Guerreiro D4 | P, M | Corpo a corpo; comando salta no alvo | 4 (até 12) | Nasce de **cadáver**, de forma automática | Reposição automática a cada 2 s | Variantes de dano, tanque ou área; o sacrifício vira bônus |
| Guerreiro "sacrifício" D4 | T, E, M | Vida drena em combate, explode ao morrer | Ciclo de 0,5 s | Cadáver | Contínua | **A morte do lacaio é o ataque** |
| Sacerdote D4 | T, C, S, F | Surge quando o limite está cheio | 8 s | O excesso de invocação | — | Transforma desperdício em cura e crítico |
| Mago D4 | P, Cons | À distância | 3 (até 10) | 30 de Essência por invocação | Manual | Na 3.3.0 conta como habilidade Core |
| Mago "singularidade" D4 | T, Cons | 1 mago forte | Duração proporcional à Essência gasta | **Toda a Essência** | Manual | Converte recurso em tempo de vida |
| Mago "de cadáver" D4 | P, M, Prod | Exige cadáver | 3 | Cadáver | — | **Produz Essência** (regeneração por mago ativo) |
| Golem D4 | P, G | Provoca, fica imparável, devolve espinhos | 1 | Nenhum; renasce em 10 s | Automática | Ativo de comando com recarga de 16 s |
| 3 golens menores D4 | P | Mais ataques, menos dano | 3 | — | — | Troca de forma |
| Golem "devorador" D4 | P, Cons, E | Come cadáveres para reduzir a recarga | 1 | Cadáveres | — | Compete com outras habilidades pelos cadáveres |
| Golem gigante D4 | P, F | Aura que acelera os outros lacaios | 1 | — | — | Fortalece o exército |
| Exército dos Mortos D4 | T, E | Explosivos que convergem no alvo | 7 s, recarga de 60 s | — | — | Protege os lacaios (−90% de dano) numa variante |
| Simulacro D4 (único) | T, M | Criado ao consumir cadáver | Decai sozinho | Cadáver | — | Lacaio como subproduto |
| Familiar VS | P | 6 padrões de movimento | Ilimitado (cópias) | **Nenhum espaço** | — | Sobe de nível junto com o jogador |
| Gatos VS | P, Prod | Perseguem e consomem pickups | Por nível | Espaço de arma | — | **Lacaio que coleta** |
| Pássaros VS | P | Orbitam | 2 armas | Espaço de arma | — | Fundem-se numa união |

#### 3.3 Padrões de design confirmados

1. **Morte → cadáver → poder.** É o eixo inteiro do Necromante: 3 habilidades de cadáver, guerreiros que nascem de cadáver e itens que consomem cadáveres em massa.
2. **Três transformações por habilidade.** Cada habilidade oferece 3 formas que mudam a regra (por exemplo, a explosão vira nuvem, estilhaços ou fica maior). Com 23 habilidades, isso dá 69 decisões de regra.
3. **O limite cheio vira suporte** (sacerdote).
4. **O sacrifício é gradual** na 3.3.0: menos lacaios em troca de um bônus forte.
5. **O lacaio herda regras do jogador** (magos contam como Core; lacaios aplicam as maldições).
6. **Lacaio consome lacaio** (golem que devora esqueletos) e **lacaio que é munição** (explode ao morrer).
7. **Automatização como recompensa de item:** um anel que dispara os Tentáculos sozinhos. Para o mobile, é o padrão mais útil.
8. **VS:** familiares sem custo de espaço, imunes a dano e com padrões de movimento distintos. Toda a complexidade fica no movimento, nenhuma na microgestão.

#### 3.4 Adaptação a partidas curtas mobile (ataque automático + uma esquiva)

- **Sem botões de comando.** O "comando" do D4 (saltar no alvo, provocar) vira gatilho automático: a cada N segundos, ou **ao esquivar**.
- **Cadáver vira "cinza"** coletável. A coleta automática por ímã evita que o jogador precise mirar.
- **Limites pequenos e legíveis** (3 a 6 lacaios na tela), por causa do desempenho mobile e da leitura visual.
- As **3 transformações** viram cartas na tela de subida de nível. A primeira carta de cada sistema oferece a transformação; as seguintes oferecem números.

#### 3.5 Propostas ORIGINAIS de invocação para Eudora

| Proposta | Regra | Decisão | Custo | Risco |
|---|---|---|---|---|
| **Cinzas de Eudora** | Inimigos mortos deixam cinza por cerca de 4 s; cada cinza coletada ergue um lacaio (limite de 4) | Arriscar ir buscar ou ficar seguro | Baixo: reaproveita os pickups | Poluição visual; limitar a quantidade no chão |
| **Três votos** | A 1ª carta de lacaio oferece 3 formas: Guardião (provoca), Lâmina (dano, explode ao morrer) ou Lanterna (cura e acelera os outros) | Identidade da build no minuto 1 | Médio: 3 IAs simples | Equilíbrio |
| **Pacto de dissolução** | Cada vaga de lacaio abandonada dá +X% a um atributo do herói, cuja natureza depende da forma escolhida | Exército ou herói | Baixo | Feedback claro no HUD |
| **Arauto do excesso** | Com o limite cheio, a cinza seguinte cria um arauto temporário (8 s) que cura e acelera os lacaios | Recompensa coletar muito | Baixo | — |
| **Esquiva de comando** | Ao esquivar, os lacaios saltam para o ponto de onde o herói saiu e provocam ou explodem | Esquiva que também ataca | Médio | A esquiva pode virar obrigação de DPS |
| **Elo de vínculo** | Uma relíquia faz os lacaios contarem como a arma principal do herói e herdarem os efeitos dela | Ponte entre a build de armas e a de lacaios | Médio | Combinações fortes demais; testar com `balance_simulation` |
| **Familiares de padrão** | Companheiros sem vida e sem espaço, com 1 de 4 movimentos (batedor, guarda, isca, rastro) | Estratégia de posicionamento sem microgestão | Baixo/médio | Ruído visual |

---

### 4. Estudo de itens, relíquias e poderes

#### 4.1 Relíquias do VS por função (A, tabela de `/w/Relics`: 64 relíquias)

As contagens são minhas, agrupando a coluna "efeito".

| Função | Qtd. aprox. | Exemplos (descritos) |
|---|---|---|
| Liga um **modo ou sistema** (bestiário, mapa, modo rápido, modo infinito, modo invertido, quebra de limite, aventuras, grupos de personagens, eventos aleatórios, subida de nível aleatória, cartas) | ~15 | Uma relíquia liga as arcanas; outra liga as darkanas; outra libera o "limite quebrado" (subir armas além do máximo) |
| Libera **PowerUps** novos | 4 | Uma relíquia desbloqueia o PowerUp de "encanto" |
| **Transforma personagens** no nível 80 (forma mais forte que evolui a arma inicial) | 5 | — |
| Mapas de estágios específicos | 8 | — |
| Portões, discos e áreas da DLC de Castlevania (abrem regiões e pickups) | ~10 | — |
| Mercadores em todos os estágios | 2 | — |
| "Aspectos" (relíquias da Bloodmoon que **devolvem capacidades básicas**: ter barra de vida, mover-se, acumular XP, ouro etc.) | 13 | Apontam para um modo que começa sem regras e as reconquista |

**Leitura de design:** no VS, a metaprogressão é feita sobretudo de **liberar regras e sistemas**. Os números ficam para os PowerUps (27).

#### 4.2 Arcanas e darkanas: modificadores que mudam regras (A, tabela de `/w/Arcanas`)

Resumo das 22 + 15 cartas por **tipo de mudança**, com exemplos descritos:

| Tipo de regra | Exemplos (com minhas palavras) |
|---|---|
| **Troca de recurso** | Parar de ganhar XP e transformar as gemas em projéteis explosivos (com baús mais generosos em troca); a variante sombria faz o mesmo com ouro e faz o dano bater no ouro antes da vida |
| **Defesa vira ataque** | Curar também fere os inimigos próximos; armadura vira dano e reflexão; perder vida gera projéteis explosivos |
| **Geometria** | Projéteis ganham quiques ou atravessam paredes; projéteis passam a mirar o inimigo mais próximo |
| **Gatilho de movimento** | A recarga cai enquanto o jogador anda |
| **Oscilação** | Duração, área ou velocidade oscilam ±50% num ciclo de 10 s, com crescimento por nível |
| **Elemental** | Congelar causa explosões; matar inimigos congelados dá atributos |
| **Economia e risco** | Sorte, crescimento, ganância e maldição dobram em intervalos; um chefe extra com tesouro a cada minuto |
| **Espaço vazio** | Cada espaço de arma deixado vazio dá dano e recarga ("menos é mais") |
| **Duplicação** | Armas listadas ganham uma cópia ("contraparte"); chance de disparar duas vezes |
| **Mobilidade quebrada** | Atravessar paredes, aspirar baús, velocidade fixa |

#### 4.3 Estruturas comparadas

| Sistema | Jogo | Números (A) | Por que funciona |
|---|---|---|---|
| Armas + passivos com espaço limitado | VS | Até 6 armas; 187 armas-base, 135 evoluções, 26 uniões | Receitas criam metas no meio da partida |
| Presentes | VS | 4 armas + passivos-presente | Bônus fora do limite de espaço |
| Relíquias de sistema | VS | 64 | Metaprogressão que libera regras |
| Arcanas e darkanas | VS | 22 + 15 | 1 carta muda o jogo inteiro |
| PowerUps | VS | 27 | Progressão numérica entre partidas |
| Coleção | VS | 512 entradas | Meta de completar |
| Raridade | D4 | 381 únicos + 13 míticos | Itens de topo transformam habilidades |
| Aspectos | D4 | 371 (39 do Necromante) | Poder lendário separado do item |
| Afixos e têmpera | D4 | 506 afixos, 184 manuais | Personalização numérica controlada |
| Gemas | D4 | 7 tipos × 8 qualidades, 3 efeitos por encaixe | O mesmo item serve a três funções conforme o encaixe |
| Runas | D4 | 24 rituais (condição) + 40 invocações (efeito) | O jogador monta a regra "quando X, faça Y" |
| Paragon e glifos | D4 | 80 tabuleiros, 183 glifos | Progressão espacial longa |

#### 4.4 Classificação de efeitos por função (exemplos confirmados nesta sessão)

| Função | VS (arcanas e relíquias) | D4 (Necromante) | Muda regra? |
|---|---|---|---|
| Dano direto / área | Cartas de área e duração oscilantes | Aspectos de +X% | Não |
| DoT | — | A Explosão vira nuvem | **Sim** |
| Crítico | Liga o crítico em armas listadas | Sacerdote: crítico para os lacaios | Parcial |
| Projétil extra / perfuração / ricochete | Quiques; atravessar paredes | Estilhaços perfurantes | **Sim** |
| Explosão | Gemas explodem; o personagem explode ao levar dano | Guerreiros explodem ao morrer; Exército explosivo | **Sim** |
| Congelamento | Congelar → explosão | Exército de gelo congela | Parcial |
| Maldição | Maldição dobrada em ciclos | Lacaios aplicam maldições | **Sim** |
| Roubo de vida / cura | Cura que fere | Guerreiros curam o jogador | Parcial |
| Escudo / redução | — | Lacaios com −90% de dano durante a suprema | Não |
| Recarga | Recarga cai ao andar | O golem come cadáveres para reduzir a recarga | **Sim** |
| Quantidade de invocações | Cópias de familiares | +3, +2, +4, +1 no limite | Não |
| Custo / recurso | Troca XP ou ouro por dano | Mago "singularidade" gasta toda a Essência; lacaios drenam Essência | **Sim** |
| Ao abater | Matar congelados dá atributos | A morte gera cadáver | **Sim** |
| Ao morrer (lacaio) | — | Explosão; efeito de anel; runa de ritual | **Sim** |
| Ao acertar / por contagem | — | A cada 6º ataque, uma explosão | **Sim** |
| Condicional | Espaços vazios | Só 1 tipo de lacaio ativo | **Sim** |
| Transformação | Contrapartes; formas no nível 80 | 3 transformações por habilidade; arquimagos | **Sim** |
| Automatização | Atrair pickups a cada 2 min | Tentáculos automáticos a cada 16 s; habilidade de cadáver a cada 20 m andados | **Sim** |

#### 4.5 Por categoria: interesse, problema, decisão e versão ORIGINAL para Eudora

| Categoria | Interesse | Problema que resolve | Decisão | Proposta ORIGINAL | Custo | Risco |
|---|---|---|---|---|---|---|
| Transformações por habilidade | Mudar a regra com 1 toque | Melhorias que são só "+10%" | 1 de 3 formas | **Formas de arma**: cada arma, no nível 3, oferece 3 formas (por exemplo, projétil vira nuvem, estilhaços ou orbe) | Médio | Arte e testes ×3 |
| Evolução e união | Receita, descoberta | Escolhas repetitivas | Perseguir uma receita | **Ressonância**: arma no máximo + relíquia do mesmo elemento evolui no baú do chefe; nível máximo menor (5) para caber em 8 a 10 min | Médio | Não chegar a tempo |
| Cartas de regra | Partidas diferentes | Monotonia | 1 de 3 no início | **Presságios**: 8 a 12 cartas, uma por partida, cada uma muda 1 regra (troca de recurso, defesa que vira ataque, geometria) | Baixo/médio | Combinações quebradas |
| Relíquias de sistema | Progressão que abre conteúdo | Meta só numérica | — | Relíquias que liberam Presságios, lacaios, modo difícil e modo rápido | Baixo | Conteúdo escondido demais |
| Runas condição + efeito | Criatividade | Efeitos fixos | Montar gatilhos | **Selos**: 3 condições (esquivar, abater 20, ficar com pouca vida) × 4 efeitos = 12 combinações testáveis | Médio | Equilíbrio |
| Gemas de 3 encaixes | Um item, várias funções | Inventário cheio | Onde encaixar | 1 gema por partida: na arma dá dano, no amuleto dá um efeito | Baixo | — |
| Únicos que automatizam | Ideal para mobile | Falta de botões | — | Item raro do chefe: "a cada N passos, ergue um lacaio" | Baixo | — |
| Risco e recompensa | Escolha de dificuldade | Tédio do jogador forte | Subir o risco | **Juramento sombrio**: mais inimigos, mais ouro | Baixo | — |

---

### 5. As 10 melhores oportunidades de design para Eudora

1. **Morte → cinza → lacaio ou explosão** (o eixo de cadáveres do D4, com coleta automática).
2. **Três formas por sistema** (o padrão "1 de 3 transformações + 2 escolhas numéricas" do D4 3.3.0), oferecidas como cartas.
3. **Familiares de padrão** (estilo VS): sem vida, sem espaço, com movimento distinto (batedor, guarda, isca, rastro).
4. **Sacrifício gradual:** menos lacaios em troca de um herói mais forte.
5. **Limite cheio vira suporte** (arauto temporário).
6. **Esquiva de comando:** a esquiva aciona os lacaios.
7. **Presságios:** cartas de regra (troca de recurso, defesa que ataca, geometria, "espaço vazio dá poder").
8. **Relíquias que liberam sistemas** (64 no VS, maioria de regras e não de números).
9. **Elo de vínculo:** lacaios herdam a arma e as maldições do herói (como os magos que contam como Core).
10. **Automatização como recompensa** (gatilhos por tempo, passos ou abates), substituindo os botões do D4.

---

### 6. Fontes consultadas (04/12/2026)

| URL | Status | Uso |
|---|---|---|
| https://vampire.survivors.wiki/api.php (`allcategories`, `categorymembers`, `parse`) | 200 | Todas as contagens do VS |
| /w/Characters (revid 98831), /w/Weapons (98802), /w/Evolution (97369), /w/Passive_items (97488), /w/Relics (97380), /w/Arcanas (98689), /w/Stages (99330), /w/Enemies (98716), /w/Expansions (95620), /w/PowerUps (98803), /w/Pickups (97366), /w/Collection (97376), /w/Version_History (95115) | 200 via API | Tabelas e textos |
| /w/Gatti_Amari, /w/Peachone, /w/Vandalier, /w/Summon_Spirit, /w/Familiar_Forge, páginas de 4 darkanas | 200 via API | Comportamento de lacaios e origem das darkanas |
| `/w/Bosses` | Redireciona para /w/Enemies | — |
| `/w/Bestiary` | Redireciona para a relíquia do bestiário | — |
| https://d4guides.gg/en/database (e /items, /aspects, /gems, /runes, /runewords, /temper, /affixes, /talismans, /skills, /paragon-boards, /glyphs, /classes, /mercenaries, /crafting-materials, /horadric-cube, /dungeon-keys, + filtros) | 200 | Contagens do D4 (3.3.0) |
| https://d4guides.gg/en/database/classes/necromancer | 200 | Visão do Necromante (184 / 35 / 10 / 39 / 23 / 39) |
| https://d4guides.gg/en/database/skills/{skeleton-warrior, skeleton-mage, golem, army-of-the-dead, corpse-explosion, corpse-tendrils} | 200 | Detalhes dos lacaios |
| https://d4guides.gg/en/guides/guide-necromancer/necromancer-guide-playstyle-book-of-the-dead-and-builds | 200 (revisado em 29/11/2026) | Sacrifício na Temporada 16 |
| https://d4guides.gg/en/bosses | 200 | Chefes |
| https://www.purediablo.com/diablo4/Necromancer_Skills | 200 (editada em 13/06/2026) | Estrutura "Pick only 1"; divergências |
| https://www.purediablo.com/diablo4/Necromancer_Corpse_Skills | 200 (editada em 25/07/2024, desatualizada) | Só referência |
| https://www.purediablo.com/diablo4/Diablo_4_Wiki | 200 (editada em 20/09/2026; título ainda diz "Season 12") | Navegação |
| https://www.purediablo.com/diablo4/Book_of_the_Dead | 404 (página inexistente) | — |
| https://diablo4.blizzard.com/pt-br | 200, mas montada por JavaScript (sem conteúdo no HTML) | Não usada |
| Fontes secundárias da 1ª versão (fandom, Rogue Ranker, justgameguides, PC Gamer etc.) | Substituídas | Só para explicar divergências |

### 7. Limitações

- **Contradições internas da wiki do VS:**
  - Characters diz 56 secretos nas DLCs, mas as listas somam 60.
  - Stages diz "20 estágios-base", mas a tabela lista 24.
  - Os números de estágios de aventura não fecham (18 + 41 ≠ 47).
  - Registrei todos; o total oficial que a própria página declara (225 personagens, 81 estágios) foi mantido.
- **"Jogo-base" no VS** inclui conteúdo de atualizações gratuitas (inclusive da 1.13 à 1.15). A separação por DLC depende de a wiki ter categorizado cada página.
- **A origem das 3 últimas darkanas** (Bloodmoon) é inferida pela nota "b" da tabela.
- **Chefes do VS:** há 3 medidas diferentes (107 linhas de tabela, 87 páginas de categoria, 48 "Unique Boss"). Nenhuma é "a" contagem; depende do critério.
- **D4:**
  - As contagens são do d4guides, um banco de dados de terceiros. As entradas de "skills" misturam ativas e modificadores, e as de "temper" variam conforme o filtro.
  - Regiões, masmorras, tipos de inimigos e moedas não foram contados.
  - O site da Blizzard não pôde ser lido sem JavaScript.
- **"28 esqueletos"** não foi reproduzido (máximo calculado: 22).
- Os efeitos estão descritos com palavras próprias; percentuais podem mudar em hotfix.

---

## Apêndice B: Path of Exile e Path of Exile 2

*Relatório de pesquisa preservado como foi revisado nesta sessão. Os títulos internos foram rebaixados um nível.*

*Para "Crônicas de Eudora". Data da pesquisa: 04/12/2026 (UTC, conferida com `date`). Status: PESQUISA. Nada aqui é design aprovado.*

> **Revisão 2 (mesmo dia): o que mudou.** A rede da sessão foi ampliada e `poedb.tw` e `poe2db.tw` passaram a responder (HTTP 200). Refiz as contagens **lendo diretamente** as páginas dessas bases de dados. Marcas usadas no texto:
> - **[NOVO]**: dado novo, lido no poedb ou no poe2db.
> - **[SUBSTITUI]**: troca um número da revisão 1 que veio de trecho de busca.
> - **[MANTIDO]**: veio da revisão 1 e não foi reconferido.
>
> As wikis `www.poewiki.net` e `www.poe2wiki.net` continuam respondendo 403. Agora o bloqueio é do próprio site (proteção contra robôs), não do proxy. **Não houve tentativa de contornar.** Por isso a API MediaWiki não foi usada.
>
> **Método.** Baixei cada página com `curl` (HTTP 200). Depois um script Python (`-I`, que lê o HTML baixado e não executa nada dele) extraiu duas coisas:
> - os cabeçalhos de seção no formato "Nome /N", em que N é o número de entradas que o site mostra naquela lista;
> - os cartões de cada gema, com nome, cor e tags, para separar subtipos.
>
> **Critério.** Uma página de base de dados conta **entradas dos arquivos do jogo**. Isso pode incluir itens legados, variantes e conteúdo extraído dos arquivos antes do lançamento. Os critérios de cada linha estão na tabela.

### 0. Versões mostradas nas páginas

| Jogo | Versão atual segundo o site | Evidência |
|---|---|---|
| PoE1 | **3.30.0e**, liga **Covens (of Umbra)** | Lista "Version 3.30.0 … 3.30.0E" na página inicial do poedb.tw. Barra de ligas: Covens v3.30, Allflame v3.29, Mirage v3.28. **[SUBSTITUI]** a revisão 1, que supunha a 3.28 como a mais recente |
| PoE2 | **0.5.5e** no ar, liga "Runes of Aldur" v0.5 | Página inicial do poe2db.tw e página Version_0.5.5e (notas de correção) |
| PoE2 | **1.0.0 anunciada**, liga "Conquerors of Wraeclast", com lançamento completo em **11/12** | Página Version_1.0.0 do poe2db: "reveals new Shadow class, complete campaign … ahead of December 11 Full Release". **Atenção:** o poe2db pode já trazer dados da 1.0 extraídos dos arquivos (a Shadow aparece como classe sem ascendência) |

---

### 1. Números levantados

#### 1.1 Path of Exile (PoE1), poedb.tw, versão 3.30.0e

| Categoria | Quantidade | Página (URL) | Critério / inclusões / exclusões | Status |
|---|---|---|---|---|
| Gemas (todas) | **839** | poedb.tw/us/Gem ("Gems Summary /839") | Gemas ativas + de suporte que caem no jogo. Fora: "Unknown Support /71" e "Unknown Active /11" (internas ou não usadas, várias com "[UNUSED]") | [NOVO] |
| Gemas ativas | **565** | poedb.tw/us/Skill_Gems ("Skill Gems /565") | Inclui Vaal e transfiguradas. Bate com a minha classificação do resumo: 839 − 274 = 565 | [SUBSTITUI] 531 (wiki, via busca) |
| Ativas "base" (sem Vaal e sem transfigurada) | **303** | classificação do resumo /839 | Vaal = nome começa com "Vaal " (52). Transfigurada = "X of Y" com X entre as gemas (210 pela heurística) | [NOVO] (derivado) |
| Gemas de suporte | **274** | poedb.tw/us/Support_Gems ("Support Gems /274") | Inclui **38 Awakened** e cerca de **51 a 55 Exceptional** (51 suportes com a tag Exceptional; a tag aparece em 55 gemas) | [SUBSTITUI] 211 |
| Transfiguradas | **216** | poedb.tw/us/Transfigured_Gems ("/216") | Lista oficial do site. A heurística de nome deu 210 | [SUBSTITUI] 185/196. As fontes antigas estavam defasadas: 3.29 e 3.30 acrescentaram gemas |
| Ativas por tag (só as base; entre parênteses, Vaal e transfiguradas) | Minion 28 (+4 Vaal, +30 transf.); **Aura 27** (+9 Vaal, +3 transf.); **Curse 14** (Hex 11 + Mark 5, com sobreposição); **Totem 11** (+2, +8); **Trap 12** (+1, +15); **Mine 6** (+0, +3); Golem 6 (+11 transf.); Herald 5; Brand 6; Warcry 10 | tags dos cartões do resumo /839 | Conta gemas com a **tag**. A tag "Minion" também pega gemas que só interagem com lacaios (por exemplo Herald of Purity, as Offerings e Blink Arrow) | [NOVO] |
| Suportes por tag | Minion 20; Trigger 26; Aura 10; Trap 8; Mine 8; Totem 6 | idem | Tag do cartão | [NOVO] |
| Únicos | **1.242** = 289 armas + 365 armaduras + 588 outros; mais **373 "Foulborn"** (variantes de liga) | poedb.tw/us/Unique_item | Únicos **sem** as variantes Foulborn. Somando as páginas por classe de equipamento dá 1.224 (27 classes; mapas e outros ficam de fora). Há também "League Specific Unique /284" (únicos exclusivos de liga, já incluídos no total) | [SUBSTITUI] a faixa de 1.146 a 1.449. **Conclusão:** cerca de 1.240 únicos distintos; a wiki chega a cerca de 1.450 contando variantes e mapas |
| Bases de equipamento | **1.071** | soma das seções "<Classe> Item /N" em 27 páginas de classe (armas, armaduras, acessórios, aljavas, joias, joias abissais e frascos) | Pode incluir bases legadas e especiais. Exemplos: Body Armours 124, Amulets 99, Helmets 96, Shields 95, Boots 83, Gloves 80 | [NOVO] |
| Afixos | **não há página-índice.** Exemplos por classe: bancada de criação (Crafting Bench) com 170 em armaduras de corpo, 151 em anéis e 216 em armas corpo a corpo de uma mão; "One Hand Sword /90" | páginas de classe | A contagem total de afixos não pôde ser feita de forma confiável | [NOVO] (parcial) |
| Joias | 9 bases + **113 únicos**; joias abissais: 5 bases + 9 únicos; **Cluster:** 13 únicos, 568 passivas de cluster, 300 notáveis de cluster, 52 enchants; **Timeless:** 6 únicos, 376 passivas e 15 keystones alternativas | poedb.tw/us/Jewels, /Abyss_Jewels, /Cluster_Jewel, /Timeless_Jewel, /Keystone | Seções "/N" | [NOVO] |
| Frascos | **48 bases**, **45 únicos** | poedb.tw/us/Flasks | — | [NOVO] |
| Classes / ascendências | **7 / 21**, mais **13 "Bloodline"** (ascendências de liga) | poedb.tw/us/Ascendancy_class; /Bloodline_Ascendancy_class | Ascendências: Ranger (Warden, Deadeye, Pathfinder), Shadow (3), Witch (3), Marauder (3), Duelist (3), Templar (3) e Scion (Ascendant, Reliquarian, Luminary). Total de 161 passivas de ascendência e 101 de Bloodline | [SUBSTITUI] 7/19 (NC) |
| Passivas | **702 notáveis**, **49 keystones**, 61 maestrias; mais 29 notáveis só por unção | poedb.tw/us/Notable, /Keystone, /Passive_mastery | Total de nós da árvore: **não** obtido | [NOVO] (os 29 de unção: [MANTIDO]) |
| Monstros | **1.727** entradas | poedb.tw/us/Monster ("Monster /1727") | Inclui variantes e versões internas de cada monstro, não só espécies | [NOVO] |
| Chefes de topo (pinnacle) | **32** | poedb.tw/us/Pinnacle_boss | Entradas de monstro de chefe de topo; pode contar fases ou versões (por exemplo Uber) | [NOVO] |
| Mapas do Atlas | **164** nós: **116** mapas comuns (38 nas faixas 1 a 5, 32 nas faixas 6 a 10, 46 nas faixas 11 a 16) + **23** únicos + 25 especiais; mais 21 marcações de "anomalia" no desenho | poedb.tw/us/Atlas_of_Worlds (classes do SVG); /Maps ("Maps Unique /26") | Contei as classes CSS dos textos do mapa. "Especiais" = classe magicitem, de natureza não confirmada. A página /Maps lista 26 mapas únicos, contra 23 no desenho do Atlas | [NOVO] |
| Mecânicas de liga | 27 ligas com ícone na barra do poedb | barra de ligas | Não equivale ao total de mecânicas do núcleo | [NOVO] (indicativo) |
| Crafting | Fora da contagem | — | — | — |

#### 1.2 Path of Exile 2 (PoE2), poe2db.tw, versão 0.5.5e (com possíveis dados da 1.0)

| Categoria | Quantidade | Página (URL) | Critério / inclusões / exclusões | Status |
|---|---|---|---|---|
| Gemas de habilidade | **421 entradas / 402 nomes distintos** (o cabeçalho diz /422) | poe2db.tw/us/Skill_Gems ("Skill Gems Summary /421") | Inclui gemas de uma cor (189), de várias cores ou sem cor (232: as 20 de forma animal, as granadas) e habilidades **concedidas por únicos** (por exemplo, habilidades com nome de personagem). 16 nomes repetidos são versões diferentes | [SUBSTITUI] 240/166 |
| Gemas de suporte | **558 entradas / 403 famílias** (sem níveis I, II, III; 119 famílias têm níveis) | poe2db.tw/us/Support_Gems ("/558") | Inclui **77 Lineage** (suportes únicos, de linhagem) | [SUBSTITUI] cerca de 200 |
| Gemas de Spirit (persistentes) | **53** | poe2db.tw/us/Spirit_Gems | Reservam Spirit: auras, heralds, lacaios permanentes, companheiros, meta-gemas | [NOVO] |
| Meta-gemas | **27** com a tag Meta | tags do resumo | Exemplos: Cast on Critical, Cast on Elemental Ailment (que juntou as 3 antigas), Cast on Minion Death, Cast on Dodge, Cast on Block, Cast on Charm Use, totens de feitiço e de ancestral, as Invocations, Blasphemy, Spellslinger | [NOVO] |
| Persistentes | 121 gemas ativas e 36 suportes com a tag Persistent | idem; poe2db.tw/us/Persistent | A tag inclui gemas concedidas por itens | [NOVO] |
| Lacaios (gemas ativas com a tag Minion) | **45** | tags do resumo | Inclui Offerings, Sacrifice, Dark/Abyssal Pact, Cast on Minion Death e montaria, que interagem com lacaios mas não os criam | [NOVO] |
| Lacaios que criam corpo (seleção manual dos 45) | 8 tipos de esqueleto (Warrior, Reaver, Brute, Sniper, Frost Mage, Storm Mage, Arsonist, Cleric) + Raise Zombie, Bind Spectre, Tame Beast, Unearth, Raging Spirits, Ravenous Swarm, Summon Infernal Hound, Wolf Pack, Azmerian Wolf, Mist Raven, Cackling Companions, Wild Protector, Manifest Weapon, Demon Magus, Spirit Vessel, Ancestral Spirits… | idem | Classificação minha pelo nome e pela tag | [NOVO] |
| Companheiros | **11** com a tag Companion; 4 suportes de companheiro | resumo; poe2db.tw/us/Companion | — | [NOVO] |
| Suportes de lacaio | **37** com a tag Minion | resumo de suportes | — | [NOVO] |
| Nível do lacaio | **nível do lacaio = 2 × nível da gema** (gema 1 a 40 dá lacaio 2 a 80) | poe2db.tw/us/Minions ("Minion Gem Level /40") | — | [NOVO] |
| Únicos | **447** = 88 armas + 185 armaduras + 174 outros; mais **48 "Cultivated"** (variantes) | poe2db.tw/us/Unique_item | Soma por classe de item: 453 | [SUBSTITUI] 449 (que vinha da wiki; os valores são próximos) |
| Relíquias (Sanctum) | **7 bases**, **5 únicos** (a página tem outra lista com 6) | poe2db.tw/us/Relics | — | [NOVO] |
| Amuletos de efeito (Charms) / frascos | Charms: 13 bases e 12 únicos. Frascos: 18 bases e 6 únicos | /Charms, /Flasks | — | [NOVO] |
| Joias | 9 bases, **16 únicos**, 193 modificadores de joia, 32 profanados, 11 de corrupção | poe2db.tw/us/Jewels | — | [NOVO] |
| Bases de equipamento | **1.832 brutas** | soma de 33 páginas de classe | **Inflado:** inclui classes ainda sem únicos, provavelmente não lançadas (garras, adagas, manguais, armadilhas, espadas e machados de uma mão) e muitas variantes internas de armadura (Body Armours 369, Helmets 262) | [NOVO] (baixa confiabilidade) |
| Modificadores | Sem página-índice. Exemplos: Waystones 107 mods (mais 19 profanados); joias 193 | páginas de classe | — | [NOVO] (parcial) |
| Classes / ascendências | **12 classes listadas**, das quais **8 têm ascendência**: Ranger 2, Huntress 3, Monk 3, Witch 4 (inclui "Abyssal Lich"), Sorceress 3, Warrior 3, Mercenary 3, Druid 2 = **23** (22 sem a variante Abyssal Lich). Shadow, Marauder, Duelist e Templar aparecem **sem ascendência** | poe2db.tw/us/Ascendancy_class (/12; 209 passivas de ascendência) | A Shadow vem da revelação da 1.0 | [SUBSTITUI] 8/22 (confirmado; diferença só no critério da variante de Lich) |
| Passivas | **1.193 notáveis**, **33 keystones** (mais 161 notáveis e 8 keystones de joias Timeless) | poe2db.tw/us/Notable, /Keystone | Total de nós: não obtido | [SUBSTITUI] "até 1.500 nós" |
| Monstros | **737** entradas | poe2db.tw/us/Monster | Inclui variantes | [NOVO] |
| Mapas (Waystones) | **174** "EndGame Maps", 16 níveis de Waystone, 36 "Map Legends", 74 conteúdos de mapa | poe2db.tw/us/Waystones | — | [NOVO] |
| Chefes | **não obtido** (não existe a página Pinnacle_boss no poe2db; deu 404) | — | — | — |

#### 1.3 Comparação rápida (valor lido / critério)

| | PoE1 3.30 | PoE2 0.5.5e |
|---|---|---|
| Gemas ativas | 565 (303 base) | 421 entradas / 402 nomes |
| Suportes | 274 | 558 entradas / 403 famílias |
| Únicos (sem variantes) | 1.242 | 447 |
| Keystones | 49 | 33 |
| Notáveis | 702 | 1.193 |
| Ascendências | 21 (+13 de liga) | 23 (22 + variante) |
| Monstros (entradas) | 1.727 | 737 |

---

### 1.4 Regras de lacaio lidas no poe2db (Minions) [NOVO]

Resumo com palavras próprias das seções de regras da página poe2db.tw/us/Minions:

| Regra | O que diz | Lição para Eudora |
|---|---|---|
| **Lacaios que revivem** | Curam-se depois de um tempo sem sofrer dano e revivem sozinhos após um atraso. O atraso **volta ao começo sempre que outro lacaio que revive morre** | Ressurreição em cadeia pune o exército inteiro mal posicionado. É fácil de explicar com um único relógio no HUD |
| **Reformar** | Variante do reviver: o lacaio só volta quando acaba um temporizador de "reforma", ativo enquanto ele estiver morto | Dois ritmos: reviver por evento ou reformar por tempo |
| **Morte do lacaio** | Expirar ou ser dispensado conta como "morreu", mas **não** dispara efeitos de "ao ser morto". Só vida zerada conta como morto, e o próprio dono pode matá-lo | Regra clara contra abuso de gatilhos. Copiar o princípio, não o texto |
| **Comandos** | Alguns lacaios fazem ações especiais quando o jogador usa uma habilidade de comando | Em Eudora, o comando pode sair na esquiva, sem botão extra |
| **Oferendas** | Usam um esqueleto ativo para criar um espinho que dá buffs. O espinho é um lacaio que pode ser destruído, e o buff some se ele morrer | Buff que pode ser destruído = algo a proteger |
| **Almas umbrais** | Trocar um esqueleto por uma alma dá buff ao dono conforme o tipo: guerreiro dá dano de ataque, atirador dá velocidade de projétil, clérigo dá recarga de escudo, incendiário dá área, mago de tempestade dá dano de feitiço, mago de gelo dá escudo máximo, bruto dá acúmulo de atordoamento, saqueador dá velocidade | **Ótimo padrão:** o tipo de lacaio sacrificado define o bônus. É a base da proposta "Sacrifício na esquiva" |
| **Arconte da morte-viva** | Buff temporário: mais dano de lacaio, recarga muito mais rápida dos comandos, o dobro do limite de lacaios temporários. **Ao ganhar o buff, todos os mortos-vivos permanentes revivem** | Pico de poder com reset do exército. Combina com um "ultimate" de classe |
| **Lacaio temporário** | Passivas dão +2 ao limite de lacaios temporários | — |
| **Talismã necromântico** | Os bônus do amuleto vão para os lacaios, não para o dono | Padrão de "redirecionar o equipamento" |
| **Habilidade remota** | Totem, armadilha e clone contam como entidades remotas. Lacaios não contam | Separar as categorias evita interações confusas |

---

### 2. Por que as contagens de únicos divergem (PoE1) [atualizado]

**[NOVO]** O poedb (3.30) lista **1.242 únicos** (289 armas, 365 armaduras, 588 outros), **mais 373 variantes "Foulborn"**. A soma por classe de equipamento dá 1.224. Os valores da wiki da tabela abaixo (revisão 1, via busca) ficam entre essas contagens, conforme incluam ou não variantes e mapas.

| Fonte | Valor | O que provavelmente inclui |
|---|---|---|
| Timeline of unique items (poewiki) | 1.449 | Todos os únicos **já lançados**, inclusive mapas únicos e variantes de modificador listadas à parte, até a 3.27 |
| Unique item (poewiki), snapshot A | 1.337 | Contagem da própria página em outra data, ou sem mapas e variantes |
| Unique item (poewiki), snapshot B | 1.209 | Snapshot mais antigo do buscador |
| Fandom | 1.146 | Wiki abandonada pela comunidade em 2022/23 |

**Conclusão:** "cerca de 1.200 a 1.450" depende de três critérios: (a) contar variantes, (b) contar mapas únicos, (c) contar só o que ainda cai. Para o nosso uso basta a ordem de grandeza: **PoE1 tem cerca de 2,8 vezes mais únicos que PoE2** (1.242 contra 447 no poedb e no poe2db, sem variantes). **[NOVO]**

---

### 3. Estudo de lacaios e invocações

Os arquétipos abaixo vêm de conhecimento geral dos dois jogos, confirmado em parte pelos trechos (Raise Zombie, Spectre, Skeletal Warrior, Sniper, Brute, Cleric, Unearth, Spirit). Os valores exatos variam por patch e foram omitidos de propósito.

#### 3.1 Arquétipos

| Arquétipo (referência) | Função | Dano / defesa | Alcance e comportamento | Custo / limite | Duração | Morte e evolução | Categoria |
|---|---|---|---|---|---|---|---|
| Zumbi (PoE1 Raise Zombie) | Tanque corpo a corpo, "parede de carne" | Muita vida, dano físico lento | Segue o dono e ataca o mais próximo | Consome **cadáver** + mana. Limite baixo que cresce com o nível e as passivas | Permanente (PoE1). Na versão 2 virou temporário/curto, segundo o trecho de 20 s | Morre e precisa de outro cadáver | Permanente que consome recurso do mapa |
| Esqueleto guerreiro (PoE1 Summon Skeletons) | Enxame barato | Pouca vida, dano em volume | Corpo a corpo e agressivo | Só mana, sem cadáver. Limite médio | **Temporário** (cerca de 20 s no PoE1) | Recastar faz parte do ritmo | Temporária e repetível |
| Esqueletos especializados (PoE2: Warrior, Sniper/arqueiro, Brute, Cleric, Arsonist, Storm Mage) | Composição de **papéis**: linha de frente, à distância, controle (atordoa alvos "Primed"), suporte (cura e **revive** outros esqueletos) | Varia por papel | O arqueiro tem um disparo especial **sob comando** | **Reserva de Spirit** por esqueleto | Permanente, com **revive** automático após um tempo | Morrer custa um tempo de espera, não o recurso | Permanentes com ressurreição |
| Espectro (Raise Spectre) | **Copia um monstro morto** com as habilidades dele | O mesmo do monstro, escalado pelo nível da gema | IA do monstro original | Cadáver especial + reserva. Limite muito baixo (1 a 3) | Permanente. No PoE2 o espectro fica **"preso" à gema** | O jogador **coleciona** monstros | Permanente que copia o inimigo |
| Golem (PoE1) | 1 por tipo, com **bônus passivo para o dono** enquanto vive | Médio | Segue e luta | Mana. **Limite de 1 por elemento** | Permanente | Se morre, perde o bônus | Que fortalece o dono |
| Espírito furioso (Summon Raging Spirit / variações) | Rajadas temporárias, muito rápidas e frágeis | Alto dano por segundo, vida mínima | Corre até o alvo | Mana. Limite alto | Muito curto (segundos) | Morre sozinho | Temporária |
| Fantasmas de morte (Phantasms, por suporte ou único) | Surgem **ao matar** ou por chance | Médio | Igual ao arquétipo anterior | Grátis, ligado à chance | Curta | Gerados pela matança, como uma bola de neve | Criada por morte |
| Construtos de osso (PoE2 Unearth) | Transforma **cadáveres da área** em lacaios curtos | Baixo | Cone de alcance curto | Cadáveres. Limite alto (8 a 20) | Curta (12 a 15 s) | Converte "lixo" do chão em exército | Temporária que consome recurso |
| Fera domada / companheiro (PoE2 Tame Beast, Wolf Pack, companheiros) | Um animal forte que dura a partida inteira | Alto, porque é "1 lacaio = 1 herói" | Segue e luta | Reserva de Spirit alta | Permanente, com revive | Captura de um monstro raro, parecida com o espectro | Companheiro / guardião |
| Guardião animado (PoE1 Animate Guardian) | Lacaio que **veste itens** do jogador | Define-se pelos itens | Segue | Itens equipados nele | Permanente | Se morre, **perde os itens** (risco real) | Guardião |
| Armas animadas (PoE1 Animate Weapon) | Transforma armas do chão em lacaios | Médio | Corpo a corpo | Itens do chão | Temporário | Converte "lixo" do chão | Temporária que consome recurso |
| Lacaio explosivo (suportes e itens de "explodir ao morrer"; detonação de cadáver) | O lacaio é **munição** | O dano vem da vida do lacaio | Corre até o alvo e explode | Recast | Curta | **Morte = efeito** | Explosiva |
| Sacrifício (consumir lacaio ou cadáver para ganhar buff ou recurso) | Transforma lacaio em poder do dono | — | — | O próprio lacaio | — | Fecha o ciclo invocar → consumir | Que consome recurso |

#### 3.2 Modificadores que **mudam a função** (padrões)

- **O dono se torna o lacaio**: o dono não pode ter lacaios, mas ganha bônus por cada vaga não usada (padrão de "anti-invocador").
- **O lacaio vive enquanto algo existe**: dura enquanto o dono canaliza ou enquanto houver aura, e some fora disso.
- **Perde vida e ganha dano**: o lacaio perde X% da vida por segundo e ganha mais dano, o que vira uma bomba-relógio.
- **Converte dano**: o dano físico dos lacaios vira fogo ou frio, e eles passam a aplicar condições como queimar ou congelar.
- **Limite trocado por poder**: "limite de lacaios = 1, mas ele recebe o poder de todos" (padrão do companheiro único).
- **Compartilhar com o dono**: auras e roubo de vida do dono passam aos lacaios, ou ao contrário.
- **Gatilho por morte de lacaio**: Cast on Minion Death (PoE2). A morte do lacaio enche energia e conjura um feitiço. O trecho mostra uma restrição importante: **não aceita feitiços que criam lacaios**, para evitar laço infinito.

#### 3.3 Lições para Eudora (partida curta, mobile, ataque automático e uma esquiva)

1. Trocar **reserva** (Spirit) por um limite visível de "vagas de eco" (por exemplo 3). Uma invocação permanente ocupa vaga. Uma temporária não ocupa. A escolha fica visível no HUD, sem botão extra.
2. **Morte do inimigo como recurso** (cadáver → lacaio) combina com hordas: cada abate pode virar munição. É preciso um teto rígido por desempenho.
3. **Ressurreição com tempo de espera** resolve a frustração de perder o exército no mobile, porque a morte do lacaio custa tempo, não progresso.
4. **Papéis de esqueleto** (frente, distância, controle, cura) dão decisão de composição a cada oferta de nível.
5. Controle do lacaio sem botões: o comando especial (como o disparo do arqueiro) pode ser **amarrado à esquiva**, aproveitando o "disparo na esquiva" que já existe na 0.6.

---

### 4. Modularidade: suportes, auras, maldições, totens e armadilhas

| Regra que o suporte muda | Efeito de design | Decisão do jogador | Versão original para Eudora (sem botões) | Custo / risco |
|---|---|---|---|---|
| Mais projéteis | Cobertura em leque | Área ou foco | Já existe ("Projétil adicional") | — |
| Perfurar (pierce) | Atravessa fila | Bom em corredor | "Lança de eco": atravessa N inimigos | Baixo |
| Bifurcar (fork) | Divide ao acertar | Bom em grupos médios | "Estilhaço": no 1º acerto, divide em 2 a 45° | Médio (física e alvos) |
| Ricochete (chain) | Salta entre alvos | Bom em grupos espalhados | "Eco saltitante": salta para o inimigo mais próximo sem repetir | Médio |
| Área / duração | Escala espacial e temporal | — | Já existe (alcance / área) | — |
| Conversão (físico → elemento) | Muda as condições aplicadas | Escolher identidade elemental | "Afinidade": a arma passa a aplicar queimar, congelar ou choque | Médio (interage com a ressonância do Mago) |
| "Ao morrer" / "ao abater" | Bola de neve na horda | — | "Ao abater: 10% de chance de soltar um eco" | Baixo; precisa de teto |
| Gatilhos (Cast on X / meta-gemas do PoE2: crítico, morte de lacaio, condição elemental, abates corpo a corpo) | **Energia** acumulada por evento dispara outra habilidade | Que evento alimenta o quê | "Catalisador": um medidor que enche com X e dispara a arma Y quando cheio. Combina com o ataque automático | Médio; o nerf do Cast on Freeze mostra o risco de cadeias infinitas, então use tempo de recarga interno e "não dispara catalisador" |
| Aura (persistente, custa reserva) | Bônus em área contínua | Quanto do recurso gastar | Já há a "Aura". Expandir com auras de tipo diferente que ocupam vaga | Baixo |
| Maldição | Debuff que amplifica o dano recebido pelo alvo | Que tipo de dano ampliar | "Marca": o elite mais próximo recebe +X% de dano. Automática | Baixo |
| Totem | Dano **fora do personagem**, fixo no chão | Posicionamento | "Pilar": lançado na posição da esquiva e dura N s | Baixo; reaproveita invocação temporária |
| Armadilha / mina | Dano **atrasado** e por gatilho | Atrair a horda | "Runa": deixada ao esquivar, explode quando o inimigo pisa | Baixo; reforça a esquiva como ação tática |

**Princípio a extrair:** no PoE, a gema de suporte é uma **regra local** (vale só para a habilidade em que está ligada). No PoE2, cada suporte só pode ser usado **uma vez entre todas as habilidades**, o que força distribuir. Para Eudora, uma "Runa de arma" que se encaixa numa única arma repete esse dilema numa partida de 10 minutos.

---

### 5. Itens únicos que habilitam builds (padrões, descritos com palavras próprias)

Nomes não citados de propósito. Cada linha é um **padrão estrutural** recorrente nos dois jogos.

| Função | Padrão do único | O que desbloqueia | Versão original para Eudora |
|---|---|---|---|
| Quantidade de invocações | +1 ou +2 no limite de um tipo de lacaio, com penalidade em outro tipo | Especialização em um arquétipo | Relíquia: "+2 ecos, mas as armas causam −20%" |
| Transformação de lacaio | Um tipo de lacaio passa a ter outro comportamento (por exemplo, o esqueleto vira mago) | Nova build sem gema nova | Relíquia que troca o ataque da invocação de corpo a corpo para projétil |
| Ao abater / morrer | Inimigos mortos explodem com % da vida | Limpeza em cadeia na horda | Relíquia "Cinza viva": o abate explode em área pequena com teto por segundo |
| Conversão elemental | Todo o dano vira um elemento | Constrói em volta de uma condição | Relíquia "Coração de geada" (já existe na 0.8); generalizar como "Conversão" |
| Congelar / queimar / veneno | A condição escala de outro jeito (por exemplo, queimar acumula; veneno dura mais) | DoT como identidade | "Brasa eterna" (0.8) já segue esse padrão |
| Crítico | Os críticos aplicam efeito extra ou garantem condição | Build de crítico | "Ao critar: a próxima esquiva recarrega na hora" |
| Projétil / perfuração / ricochete | Projéteis voltam, ou perfuram todos | Build de projétil | Relíquia "Bumerangue": o projétil volta ao jogador |
| Roubo de vida / escudo / regeneração | A defesa vem do ataque | Sustento sem poção | "Cada 50 abates = escudo de 10% da vida" |
| Redução de dano | Troca uma defesa por outra (por exemplo, sem esquiva, mas com mais armadura) | **Keystone** de risco | "Sem esquiva: −40% de dano recebido" (remove a ação. É uma escolha forte e arriscada) |
| Recarga / duração | Habilidade sem tempo de recarga, mas com custo de vida | Ritmo diferente | "Habilidade de classe sem recarga, custa 5% da vida" |
| Custo / recurso | Paga com vida em vez de mana; reserva trocada | Mudar a economia | "Vagas de eco pagas com vida máxima" |
| Condicional | Bônus se X (vida cheia, parado, cercado) | Postura de jogo | "Cercado por 10 ou mais inimigos: +30% de área" |
| Alcance | Aura ou pulso maior, com menos dano | Controle | "Aura +50% de raio, −25% de dano" |

**O que torna esses itens interessantes:** eles **quebram uma regra** em vez de somar números. Uma oferta "+20%" é esquecida. Uma oferta "os lacaios explodem ao morrer" muda o jeito de jogar.

---

### 6. Tabela de avaliação por categoria (para Eudora)

| Categoria | O que torna interessante | Problema que resolve | Decisão oferecida | Variedade | Adaptação mobile (sem botões) | Proposta original | Custo | Risco |
|---|---|---|---|---|---|---|---|---|
| Lacaios permanentes com vagas | Exército que cresce | Classe invocadora sem identidade | Vaga para A ou B | Alta | Automáticos; vagas no HUD | **Vagas de eco** (3 a 5) | Médio | Desempenho (limite total de entidades) |
| Lacaios de cadáver | O abate vira recurso | Horda sem consequência | Gastar cadáveres agora ou esperar | Média | Automático no alcance | "Erguer": a cada N abates próximos, 1 servo curto | Baixo | Poluição visual |
| Lacaio copiado (espectro) | Coleção, "pegar" monstros | Pouca rejogabilidade | Qual elite capturar | Alta | Ao matar um elite: oferta "vincular" | **Vínculo de elite**: copia a habilidade de um elite por partida | Alto (IA dos inimigos como aliados) | Equilíbrio |
| Companheiro único | Afeto e identidade | Lacaios genéricos | Companheiro × enxame | Média | Automático | Fera da subclasse, com revive em 8 s | Médio | Baixo |
| Golem / bônus vivo | Proteger o lacaio dá recompensa | Lacaio sem importância | Proteger ou ignorar | Média | Automático | "Sentinela": +X% enquanto viva | Baixo | Baixo |
| Explosivos / sacrifício | Morte = efeito | Lacaio passivo e chato | Quando sacrificar | Média | Gatilho na esquiva: os ecos explodem | **Sacrifício na esquiva** | Baixo | Médio (fácil de ficar forte demais) |
| Suportes por arma | Combinação | Ofertas repetitivas | Onde encaixar a runa | Muito alta | Oferta escolhe a arma-alvo | **Runas de arma** (perfura, bifurca, ricocheteia, converte) | Médio | Explosão combinatória nos testes |
| Gatilhos e energia | Cadeia de efeitos | Ataque automático "plano" | Que evento alimenta | Alta | 100% automático | **Catalisador** com recarga interna | Médio | Laços: proibir que um catalisador dispare outro |
| Totem / armadilha | Combate indireto | Esquiva só defensiva | Posicionar a esquiva | Média | Deixado na esquiva | **Runa de esquiva** / pilar | Baixo | Baixo |
| Maldição / marca | Foco no elite | Elites sem tática | Quem marcar | Baixa | Automática no elite | **Marca** | Baixo | Baixo |
| Únicos que quebram regra | Uma partida diferente | Builds parecidas | Aceitar a penalidade | Muito alta | Oferta de baú | **Relíquias "lei"** (1 por partida) | Médio | Equilíbrio |
| Keystones | Identidade radical | Árvores lineares | Tudo ou nada | Alta | Meta-progressão | "Juramentos" pré-partida | Médio | Baixo |
| Ascendência / subclasse | Especialização | — | — | — | Já existe (36 subclasses) | Ligar cada uma a 1 arquétipo de lacaio ou suporte | — | — |
| Mecânicas de liga | Novidade temporária | Conteúdo envelhece | Ativar o evento | Alta | Eventos regionais (já existem) | Rodízio de evento | Médio | Baixo |
| Crafting | Controle fino | Aleatoriedade frustrante | Reroll / travar | Média | Entre partidas | "Reforjar relíquia" com Ecos | Médio | Economia |

---

### 7. As 10 melhores oportunidades (por impacto, custo e encaixe)

1. **Vagas de eco** (reserva no estilo Spirit, mas visível): permanentes ocupam vaga e temporárias não. É o maior ganho de identidade para invocadores.
2. **Runas de arma** (suporte local, como as gemas de suporte): perfura, bifurca, ricocheteia, converte. Cada runa vale em uma arma só, como a regra de "uso único" do PoE2.
3. **Catalisador** (padrão Cast on X / meta-gema): um medidor que enche com crítico, abate ou condição e dispara outra arma. Recarga interna e sem cadeia.
4. **Sacrifício na esquiva**: a esquiva detona ou consome os ecos para ganhar escudo ou dano. Dá uma segunda camada à única ação ativa. **[NOVO]** Inspirado nas "almas umbrais" do PoE2 (seção 1.4), o tipo de eco sacrificado define o bônus.
5. **Erguer dos abates** (padrão cadáver → lacaio curto, como Unearth e Raise Zombie): converte a horda em exército, com teto rígido.
6. **Vínculo de elite** (padrão espectro): ao matar um elite, a oferta é ganhar um aliado que copia a habilidade dele. Rejogabilidade alta, custo alto.
7. **Papéis de servo** (frente, distância, controle, cura e revive): composição decidida nas ofertas de nível. Revive com tempo de espera em vez de perder o servo. **[NOVO]** O PoE2 tem 8 tipos de esqueleto, e o relógio de revive volta ao começo a cada nova morte (seção 1.4).
8. **Relíquias "lei"** (únicos que quebram regra, com penalidade): uma por partida, no baú de elite. O jogo já tem a base em relíquias e no baú.
9. **Runa e pilar na esquiva** (armadilha ou totem): a esquiva deixa dano no chão, o que transforma posicionamento em ataque.
10. **Sentinela** (padrão golem): um servo que dá bônus ao jogador enquanto vive. Cria a decisão de proteger ou arriscar sem botão novo.

**Riscos transversais:** desempenho com muitas entidades na web (WebGL e mobile), legibilidade da tela com lacaios e efeitos, e laços infinitos de gatilho. Toda proposta precisa de teto rígido, de testes de limite (regra do CLAUDE.md) e de simulação de equilíbrio (`tests/balance_simulation.gd`).

---

### Fontes consultadas

#### Revisão 2 (leitura direta, HTTP 200, 04/12/2026)

| URL | O que foi lido |
|---|---|
| https://poedb.tw/us/ | versões 3.30.0 a 3.30.0e; barra de ligas |
| https://poedb.tw/us/Gem | Gems Summary /839; Unknown Support /71; Unknown Active /11; tags |
| https://poedb.tw/us/Skill_Gems ; https://poedb.tw/us/Support_Gems ; https://poedb.tw/us/Transfigured_Gems | 565 / 274 (38 Awakened) / 216 |
| https://poedb.tw/us/Unique_item ; https://poedb.tw/us/LeagueSpecific | 289 + 365 + 588; Foulborn /373; League Specific /284 |
| https://poedb.tw/us/<Classe> (27 páginas de classe, como Body_Armours, Rings, Flasks, Jewels, Abyss_Jewels) | bases e únicos por classe |
| https://poedb.tw/us/Cluster_Jewel ; https://poedb.tw/us/Timeless_Jewel ; https://poedb.tw/us/Keystone ; https://poedb.tw/us/Notable ; https://poedb.tw/us/Passive_mastery | joias e passivas |
| https://poedb.tw/us/Ascendancy_class ; https://poedb.tw/us/Bloodline_Ascendancy_class | 7 classes, 21 ascendências, 13 Bloodline |
| https://poedb.tw/us/Monster ; https://poedb.tw/us/Pinnacle_boss ; https://poedb.tw/us/Atlas_of_Worlds ; https://poedb.tw/us/Maps | monstros, chefes de topo, Atlas |
| https://poedb.tw/us/Minion, /Aura, /Curse, /Totem, /Trap, /Mine | páginas de **palavra-chave** (o "/N" conta gemas, mods e itens que **mencionam** a palavra, não os tipos). **Não** usadas para as contagens principais |
| https://poedb.tw/us/Version_3.30.0 | página da versão (sem data legível) |
| https://poe2db.tw/us/ ; https://poe2db.tw/us/Version_0.5.5e ; https://poe2db.tw/us/Version_1.0.0 | versões; 1.0 anunciada para 11/12 |
| https://poe2db.tw/us/Skill_Gems ; /Support_Gems ; /Spirit_Gems ; /Lineage_Supports ; /Meta ; /Persistent ; /Companion | gemas, com tags extraídas dos cartões |
| https://poe2db.tw/us/Minions | regras de lacaio; nível do lacaio = 2 × nível da gema |
| https://poe2db.tw/us/Unique_item ; /Relics ; /Charms ; /Flasks ; /Jewels ; /Waystones ; /Monster ; /Notable ; /Keystone ; /Ascendancy_class ; 29 páginas de classe | únicos, bases, mapas, passivas, ascendências |
| https://poe2db.tw/us/Pinnacle_boss | **404**: não existe |
| https://poe2db.tw/us/Minion | 302 (redireciona; usei /Minions) |

#### Wikis

| URL | Status |
|---|---|
| https://www.poewiki.net (API e páginas) | **403 do próprio site** (proteção contra robôs). Não contornado. Na revisão 1, estava fora da lista de rede |
| https://www.poe2wiki.net | **403 do próprio site**. Não contornado |

#### Revisão 1 (trechos de busca, só para histórico; números substituídos acima)

pathofexile.com (notas da 0.4.0 e da 0.5.0), game8.co, mobalytics.gg, maxroll.gg, timesaver.gg, slashskill.com, pcgamesn.com, sportskeeda.com, mein-mmo.de, outof.games, pathofexile.fandom.com, além dos trechos de poewiki.net e poe2wiki.net. Os detalhes estão no histórico desta pesquisa e em cada linha marcada [MANTIDO].

### Limitações

- **Wikis inacessíveis (403 anti-robô).** Não houve contagem por categoria MediaWiki nem consulta Cargo. As bases de dados contam **entradas de arquivo do jogo**, que podem incluir legados, variantes e conteúdo ainda não lançado.
- **PoE2 às vésperas da 1.0 (11/12).** O poe2db pode misturar a 0.5.5e com dados da 1.0. Sinais disso: a classe Shadow sem ascendência e bases de equipamento infladas.
- **Sem total confiável** de afixos (nos dois jogos), de nós totais da árvore e de chefes do PoE2. As bases do PoE2 estão superestimadas.
- **Páginas de palavra-chave** do poedb (Aura, Curse, Totem, Trap, Mine, Minion) contam **menções**, não tipos. Para essas categorias usei as **tags** dos cartões de gema. Um mesmo cartão pode ter mais de uma tag.
- Transfiguradas: 216 pela página do site, contra 210 pela heurística de nome. Ascendências do PoE2: 22 ou 23, conforme se conte a variante Abyssal Lich.
- As análises de design (seções 3 a 7) seguem com palavras próprias e sem números de gema exatos, exceto as regras da seção 1.4.

---

## Apêndice C: Sobreviventes de Eldora

*Relatório de pesquisa preservado como foi revisado nesta sessão. Os títulos internos foram rebaixados um nível.*

*Material de referência interna do proprietário. Data: 04/12/2026. Fonte lida: cópia local dos materiais internos fornecidos pelo proprietário (versão 0.8 do jogo web em JavaScript). Só leitura: nenhum script
de Eldora foi executado e nada foi alterado nem lá nem no repositório de Eudora.*

**Regra de uso deste documento.** Eldora é **outro jogo**, com identidade própria. Daqui saem **princípios e
mecânicas**, nunca nomes, textos, arte, ícones, sons ou identidade visual. Os nomes próprios de Eldora aparecem
abaixo **só** para indicar a origem de cada número; não devem ir para Eudora.

---

### 1. Inventário quantitativo

Critério geral: contei entradas de dados (chaves de objetos de configuração), não textos de documentação, porque
alguns docs de Eldora ficaram desatualizados (ex.: ECONOMIA.md e PROGRESSAO.md ainda falam de "10 heróis";
o código tem 11). Quando doc e código divergem, vale o código e a divergência é anotada.

| Conteúdo | Quantidade | Critério de contagem | Arquivo de origem |
|---|---:|---|---|
| Personagens jogáveis | **11** | entradas de `IDENTITY` (cada uma exige `HERO_BALANCE` e `ABILITIES`) | `js/config/heroes.js`; números em `js/config/balance.js` (`HERO_BALANCE`) |
| — gratuitos / por ouro / por conquista | 3 / 5 / 3 | `type` em `HERO_UNLOCKS` (ouro: 500, 800, 1.200, 1.600, 1.800) | `balance.js` (`HERO_UNLOCKS`) |
| Habilidades especiais (1 por personagem) | **11** | chaves de `ABILITIES` | `js/config/abilities.js` |
| Especializações (2 por personagem, escolhidas no nível 10 da partida) | **22** | linhas da tabela; `SPEC_RULES.choices = 2` | `docs/ESPECIALIZACOES.md`, `js/config/specializations.js` |
| Armas base | **14** | chaves de `TEXT` sem `evolved` (8 originais com 8 níveis + 6 da 0.6 com 5 níveis) | `js/config/weapons.js`, `WEAPON_BALANCE` |
| Armas evoluídas | **12** | chaves com `evolved: true` | `js/config/weapons.js`, `EVOLVED_WEAPON_BALANCE` |
| Receitas de evolução | **12** | entradas de `EVOLUTIONS` (2 armas originais não têm evolução) | `balance.js` (`EVOLUTIONS`) |
| Passivos | **11** (+3 recompensas de reserva) | chaves de `PASSIVE_BALANCE`; reservas em `FALLBACK_REWARDS` | `js/config/passives.js`, `balance.js` |
| Relíquias da partida | **6** (2 espaços) | chaves de `RELICS`; `RELIC_RULES.maxSlots = 2` | `js/config/relics.js` |
| Sinergias | **11** (4 da 0.3 + 7 da 0.6) | entradas de `SYNERGIES` | `balance.js` (`SYNERGIES`) |
| Tipos de inimigo comuns | **47** | entradas de `LOOK` com papel de criatura hostil (15 do mapa 1, 11 do mapa 2, 7 em cada um dos 3 biomas) | `js/config/enemies.js` |
| Criatura de evento (foge e dá saque) | 1 | `role: 'evento'` | `js/config/enemies.js`, `LUCK_CREATURE` em `balance.js` |
| Objetos destrutíveis tratados como inimigos | 3 | `role: 'objeto'` (rocha que explode, cristal instável, portal) | `js/config/enemies.js` |
| Chefes | **10** (2 por mapa: intermediário aos 05:00 e final aos 10:00) | chaves de `BOSS_LOOK` | `js/config/enemies.js`, `BOSS_BALANCE` |
| Comportamentos de IA | 7 | chaves de `BEHAVIORS` (perseguir, interceptar, tanque, à distância, investida, fugir, parado) | `js/ai/behaviors.js` |
| Tipos de ataque reutilizáveis de chefe | 8 | `circles, volley, nova, charge, fan, slam, summon, zones` | `docs/BIOMAS.md`, `js/ai/bosses.js` |
| Mapas / biomas | **5** | chaves de `MAPS` | `js/config/maps.js` |
| Dificuldades / maldições | 3 / 8 (até 3 por partida) | tabelas | `docs/DESAFIOS.md`, `js/config/modifiers.js` |
| Efeitos negativos no herói | 3 (+ "enfraquecido" aplicado em inimigos) | chaves de `STATUS_RULES` | `js/config/statuses.js` |
| Eventos especiais da partida | **6** | chaves de `SPECIAL_EVENTS` | `js/config/quests.js` |
| Eventos de mapa | 5 | cristais instáveis, portais, altar de pactos (4 pactos), criatura de saque, altar de purificação | `docs/MAPAS.md`, `docs/BIOMAS.md` |
| Missões secundárias | **9** (3 sorteadas por partida) | chaves de `QUESTS`; `QUEST_RULES.perRun = 3` | `js/config/quests.js` |
| Baús / raridades | 3 tipos / 4 raridades | `CHESTS`, `RARITY` | `balance.js` |
| Coletáveis no chão | 5 (+ moeda e 2 faixas de cristal de XP) | `PICKUP_BALANCE`, `DROPS`, `XP.gemTiers` | `balance.js` |
| Moedas permanentes | **1** (ouro), com 4 contadores (`balance`, `earned`, `spent`, `refunded`) | — | `docs/ECONOMIA.md`, `js/systems/economy.js` |
| Melhorias permanentes | **10** (60 níveis; 24.457 de ouro para tudo) | chaves de `PERMANENT_UPGRADES` | `balance.js`, `docs/ECONOMIA.md` |
| Armas liberadas por nível de perfil | 3 (níveis 2, 3 e 4) | `WEAPON_UNLOCKS` | `balance.js` |
| Nível de perfil / maestria por personagem | máx. 100 / 10 níveis | `PROFILE.maxLevel`, `MASTERY.thresholds` | `balance.js` |
| Conquistas | **46** (≈10.840 de ouro somados — cálculo meu sobre `ACHIEVEMENT_BALANCE`) | entradas de `LOOK` | `js/config/achievements.js` |
| Itens de coleção (só aparência) | **35** em 6 espaços (6 padrão + 29 obtíveis: 12 à venda, 9 pelo altar de doações, 8 por conquista) | entradas de `COSMETICS` | `js/config/cosmetics.js` |
| Altar de doações | 10 níveis, 40.000 de ouro no total | `LEGACY_LEVELS` | `js/config/cosmetics.js`, `docs/COLECAO.md` |
| Testes de regras (relatados) | 244 | README (não executei) | `README.md` |

Observações do inventário:
- A arte de inimigos sai de uma biblioteca de 97 recortes; vários tipos reaproveitam recortes e não têm animação.
- Os 3 biomas da 0.6 usam o mesmo tileset recolorido em tempo de execução; perigos e luzes são configuração.
- Os seis chefes da 0.6 são **só dados** executados por um único comportamento genérico (ver seção 2.8).

---

### 2. Sistemas de Eldora (descritos com minhas palavras)

#### 2.1 Ficha de atributos em camadas
Todos os bônus passam por uma ficha central com camadas nomeadas: personagem → permanentes → passivos → melhorias da
partida → sinergias → especialização → relíquias → maldições → temporários. Percentuais somam entre si e são
aplicados uma vez; bônus temporários fortes multiplicam no fim. Cada fonte tem um nome (`synergy:x`, `relic:y`), e
remover a fonte retira só a contribuição dela. Há tetos globais (recarga mínima 35%, redução de dano ≤ 60%,
crítico ≤ 100%, sorte ≤ 3). O resultado é recalculado só quando algo muda.

#### 2.2 Economia permanente (ouro)
- Uma única moeda. O ouro apanhado na partida só vira permanente **uma vez**, no fim, com id da partida para impedir
  crédito duplicado. Saldo validado pela invariante `saldo = ganho − gasto + reembolsado` antes de cada gravação.
- **Fórmula da partida:** coletado + sobrevivência (`8·min + min²`) + abates (0,02 cada) + bônus por chefe;
  derrota recebe 75%; vitória soma bônus fixo. O termo quadrático faz partidas curtas repetidas renderem **menos**
  ouro por minuto (anti-"farm" de partidas curtas).
- **Multiplicadores de risco:** dificuldade (×1 / ×1,5 / ×2) × (1 + maldições + bônus do mapa) × (1 + melhoria de
  prosperidade), com **teto ×3,5**.
- **Gastos:** melhorias (reembolsáveis 100% pelo valor efetivamente pago, guardado por nível), personagens (não
  reembolsável), coleção e doações (não reembolsáveis, só aparência).
- **Ralo de longo prazo:** depois que o jogador compra tudo (~50–60 partidas no perfil simulado), o ouro acumula sem
  uso; a resposta de Eldora foi a coleção cosmética e um altar de doações em 10 níveis (40.000 de ouro).
- Simulação de economia com perfis **hipotéticos** (iniciante/intermediário/experiente) usando as funções reais,
  medindo "primeira compra", "maior sequência sem nada comprável" e "partida em que tudo fica no máximo".

#### 2.3 Progressão permanente além do ouro
Nível de perfil (XP própria, paga ouro a cada nível e libera armas), maestria por personagem (10 níveis, só medalhas e
títulos), 46 conquistas calculadas a partir das estatísticas reais (não de contadores próprios, para não
dessincronizar), histórico das últimas 30 partidas. Personagens liberados por ouro **ou** por conquista.

#### 2.4 Construção da partida: armas, passivos, evoluções
- 6 espaços de arma + 6 de passivo, independentes. Repetir um item sobe o nível.
- **Família de arma:** a versão evoluída conta como a original (não dá para ter as duas; sinergias continuam valendo).
- **Evolução:** arma no nível máximo + passivo indicado (qualquer nível, **não consumido**) + abrir um baú elegível.
  Evoluções nunca aparecem na tela de nível. Passivos compartilhados entre duas evoluções criam escolha com custo.
- Cada evolução **muda o comportamento** (ex.: dois giros em sentidos opostos que deixam o alvo vulnerável; runas que
  acendem runas menores com cadeia limitada a um nível; projéteis que explodem no fim do alcance).
- Tela de nível nunca fica vazia: com menos de 3 opções válidas, entram recompensas de reserva (cura, ouro, +3% de
  dano acumulável).
- Bônus de quantidade (+projétil) só vale para armas compatíveis, com teto por arma.

#### 2.5 Relíquias (itens que mudam regras)
2 espaços, sem repetição, somem no fim da partida; o perfil só guarda **quais foram descobertas** (para conquistas).
Tipos de efeito presentes nas 6 relíquias:
1. **Eco:** ataques de uma categoria têm chance de se repetir após um atraso, com recarga por arma, fila máxima e
   "eco nunca ecoa".
2. **Troca com custo real:** mais vida e menos dano recebido em troca de velocidade.
3. **Gatilho de estado:** +dano enquanto a vida estiver abaixo de um limiar (liga/desliga uma camada; nunca consome
   vida).
4. **Reação ao acerto:** acertos de uma categoria soltam descarga em área; a descarga tem fonte própria e não gera
   outra (sem recursão), com recarga global.
5. **Sorte:** melhora a raridade de recompensas sem garantir as melhores.
6. **Encurtar efeitos negativos** (inclusive custos de pactos), sem mexer em dificuldade.
Fontes: chefe intermediário 75%, baú raro 6%, eventos 50%, missões 20%; no máximo 4 ofertas por partida; com os
espaços cheios a oferta vira ouro. A oferta pausa, mostra 2 opções e permite recusar.

#### 2.6 Sinergias
Ativadas automaticamente pelos requisitos; aparecem no HUD e nos resultados. Requisitos podem ser armas, passivos,
**relíquias** e **especializações**, nunca outras sinergias (sem ciclos). Bônus aditivos e moderados (10–20%),
normalmente por família de arma, sob os tetos da ficha.

#### 2.7 Baús e recompensas
- 3 tipos (comum, raro, de evolução) com pesos por raridade; raridade final usa `peso × sorte^rank`.
- Raridade define o conteúdo: 1 a 3 melhorias, faixa de moedas e cura percentual.
- A recompensa é sorteada **antes** da animação, simulando sobre uma cópia do inventário (as várias melhorias de um
  baú são sempre válidas entre si). Cliques repetidos não aplicam duas vezes; animação pulável.
- Baús nunca são descartados nem atraídos pelo ímã; uma seta aponta para baús fora da tela.
- Elites dão baú comum/raro; o chefe intermediário dá o baú de evolução; o final encerra a partida.
- Coletáveis raros: cura, ímã (atração escalonada pela distância), bomba (mata comuns, tira % de elites e chefes),
  velocidade e dano temporários (renovam, não acumulam).

#### 2.8 Inimigos e chefes
- **Traços de comportamento combináveis** com qualquer IA: efeito ao tocar (veneno, lentidão, queimadura), zona ao
  morrer, invocação (com teto por invocador), ataque em área sinalizado, resistência por tipo de dano (corpo a
  corpo, projétil, área), reação a evento do bioma.
- "Fichas de ataque": no máximo 2 inimigos avisando/investindo ao mesmo tempo e 6 atiradores à distância.
- Vagas reservadas para chefes, elites e invocações (nunca removem inimigos comuns arbitrariamente).
- **Chefe genérico por dados (`boss_kit`):** fases por fração de vida, sequência de ataques por fase, intervalo,
  velocidade e anúncio; troca de fase com pausa invulnerável e limpeza de projéteis; todo ataque com aviso ≥ 0,6 s;
  tempo máximo por estado (se travar, volta a perseguir); ao morrer, limpa as áreas e não ataca mais. Invocação
  respeita "lacaios vivos ≤ máximo"; se estiver perto do teto, o chefe troca a invocação por outro ataque.

#### 2.9 Mapas, biomas, eventos e missões
- Cada mapa: desbloqueio por vitória em mapa anterior, dificuldade recomendada, bônus de ouro do mapa (+10% a +20%),
  2 chefes, perigos próprios (zonas periódicas avisadas e nunca em cima do herói, piso escorregadio, fissuras em
  rodízio, erupções com um lado sempre livre, rochas que explodem) e um evento climático temporário.
- **Eventos especiais** (um por vez, nunca com chefe vivo nem perto do final): invasão de elites, portal que invoca
  até ser destruído, altar de pacto, tesouro guardado, ritual de "ficar no círculo", campeão que foge. Falhar não pune;
  só perde a recompensa.
- **Pactos:** benefício e custo mostrados antes de aceitar, mesma duração, recarga longa.
- **Reação em cadeia limitada:** cristais que explodem podem detonar vizinhos até 2 níveis.
- **Missões secundárias:** 3 sorteadas por partida, opcionais, recompensa pequena entregue uma vez.

#### 2.10 Invocações e "pets" em Eldora
Eldora **quase não tem invocações do jogador**. O que existe:
- uma arma do tipo "invocação" (totem parado que atira por alguns segundos; nível 5 dá um segundo totem; a evolução
  dá dois totens que também pulsam em área), com teto de 3 totens por arma (o mais antigo sai quando passa do teto);
- uma arma orbital (objetos que giram ao redor do herói);
- invocação é sobretudo **mecânica de inimigo** (invocadores com teto, chefes que chamam lacaios, portais).
Não há mortos-vivos aliados, cadáveres, almas como recurso, nem comando de exército. Ou seja, para necromancia Eldora
serve como fonte de **regras de segurança e limites**, não de conteúdo.

#### 2.11 Desafios e risco por recompensa
3 dificuldades desbloqueadas em sequência e 8 maldições opcionais (até 3) com efeito real e bônus de ouro. A
combinação é calculada uma vez no início, multiplicada em ordem documentada e limitada por teto. A tela de preparação
mostra cada parcela do multiplicador antes de começar.

#### 2.12 Coleção cosmética
Molduras, títulos, distintivos, cores da interface, efeitos de abate e de coleta. Só aparência, sem reembolso; obtida
por compra, conquista ou altar de doações. Ids estáveis gravados no salvamento.

---

### 3. O que Eudora pode aproveitar como PRINCÍPIO

Contexto: pelo `docs/IA/ESTADO_ATUAL.md` de Eudora, ela já tem classes com subclasses, relíquias, 22 sinergias,
baús de elite, invocações temporárias, fases de chefe em dados e a moeda "Ecos". As sugestões abaixo estão escritas
para encaixar nisso, sem copiar nada de Eldora.

#### 3.1 Necromancia e invocações (o foco da expansão)
Eldora dá as **salvaguardas**; o conteúdo necromântico precisa ser criado em Eudora.

1. **Teto por invocador e teto global separados.** Cada fonte de invocação tem limite próprio de servos vivos, e todas
   contam num teto global do jogador; quando passa do teto, o servo mais antigo se desfaz (padrão do totem). Isso evita
   exército infinito e mantém o desempenho previsível.
2. **Vagas reservadas.** Reservar vagas de entidade para servos do jogador, como Eldora reserva para chefes/elites:
   uma horda cheia nunca impede a invocação nem apaga inimigos para abrir espaço.
3. **"Recurso que nasce da morte" com cadeia limitada.** Princípio dos cristais em cadeia e da zona ao morrer: um
   inimigo morto pode deixar um resto (marca, essência) que vira servo ou explosão, mas **um servo nascido de um resto
   não gera novo resto** (mesma regra "eco nunca ecoa" / "descarga não gera descarga"). Profundidade de cadeia fixa e
   testada.
4. **Fonte de dano própria para os servos.** Todo dano de servo passa pelo mesmo funil de dano do jogo, mas com uma
   fonte identificada (para estatísticas de "dano por origem" e para que relíquias de reação não se realimentem).
5. **Família de invocação.** Tratar "servo evoluído" como da mesma família do servo base (sinergias continuam valendo,
   não dá para ter as duas versões ao mesmo tempo).
6. **Evolução que muda comportamento, não só número.** Ex. de princípio: o servo base persegue; o evoluído também
   deixa o alvo vulnerável, ou explode ao expirar, ou cria um servo menor uma única vez. Sempre com teto testado.
7. **Debuff com teto e sem acúmulo** (como o "enfraquecido" de Eldora: +20%, teto 30%): bom para uma marca
   necromântica que faz o alvo sofrer mais dano de servos.
8. **Inimigos que respondem à necromancia.** Reusar a ideia de resistência por tipo de dano: inimigos resistentes a
   dano de servos (forçando build mista) e invocadores inimigos com teto, para espelhar a mecânica do jogador.
9. **Chefe que lida com servos.** Usar fases em dados (Eudora já tem) com um ataque que limpa ou prende servos, sempre
   sinalizado, e troca automática de ataque quando o chefe já tem muitos lacaios.

#### 3.2 Itens que mudam regras (relíquias)
- **Taxonomia útil** de efeitos de relíquia: eco/repetição, troca com custo real, gatilho por estado (vida baixa),
  reação ao acerto em área, sorte, encurtar efeitos negativos. Para necromancia, cada tipo tem um análogo natural
  (ex.: chance de um servo ressurgir uma vez; servos mais fortes enquanto a vida do jogador está baixa; acertos de
  servos geram pulso; menos servos porém mais duráveis).
- **Toda relíquia com 3 travas:** recarga própria, fila/teto, e "não se realimenta".
- **Poucos espaços (2) e oferta com recusa.** Espaços cheios convertem a oferta em recurso, sem duplicar.
- **Fontes com probabilidade por origem** (chefe alto, baú raro baixo, evento médio, missão baixa) e teto de ofertas
  por partida.
- **Descoberta permanente sem poder permanente:** o perfil guarda só o que já foi encontrado (para coleção e
  conquistas); a relíquia em si vale só na partida.
- **Sinergias que pedem relíquia ou subclasse** (não só armas) e nunca dependem de outra sinergia.

#### 3.3 Baús e recompensas
- Sortear a recompensa **antes** da animação, sobre uma cópia do inventário, garante várias escolhas válidas entre si
  e torna a animação puramente visual (fácil de pular e de testar).
- Raridade = peso do baú × sorte^rank: uma única fórmula para "sorte" afetar baús, relíquias e coletáveis.
- Recompensas de reserva quando não há escolha válida (a tela nunca fica vazia).
- Baús nunca somem; indicador para baús fora da tela.
- Evolução exige um baú especial (do chefe intermediário): dá ao chefe do meio uma função clara na build.

#### 3.4 Economia de longo prazo (ouro/recursos)
- **Crédito único por partida** (id da partida) e invariante de saldo verificada antes de gravar.
- **Fórmula com termo quadrático no tempo** para que repetir partidas curtas renda menos por minuto.
- **Risco multiplica recompensa com teto** (dificuldade × maldições × bônus do mapa, teto fixo), mostrado em parcelas
  antes de começar.
- **Reembolso pelo valor efetivamente pago** (guardado por nível), para que mudanças de preço não prejudiquem quem já
  comprou; o que é aparência e desbloqueio não volta.
- **Custo exponencial suave** (`base × 1,35^nível`) com custos-base diferentes por impacto: bônus fortes (dano, vida)
  caros e longos; utilidades (coleta, XP) baratas.
- **Ralo de ouro para fim de jogo** sem poder de combate: coleção cosmética e doações por níveis. O problema que
  Eldora documentou (ouro acumulando sem uso depois de comprar tudo) é bom aviso para Eudora planejar desde já.
- **Simulação de economia com perfis sintéticos** usando as funções reais, medindo primeira compra, maior jejum sem
  compra e partida em que tudo fica no máximo. Eudora já tem `balance_simulation.gd`; um modo "economia" no mesmo
  espírito seria natural.
- **Maestria por personagem sem bônus de combate** (só títulos/medalhas) e conquistas calculadas a partir das
  estatísticas reais, nunca de contadores paralelos.

#### 3.5 Inimigos, chefes e biomas
- **Traços de comportamento combináveis** (efeito ao tocar, zona ao morrer, invocação, área sinalizada, resistência por
  tipo, reação ao clima) em vez de uma IA nova por inimigo.
- **"Fichas de ataque"**: limite de quantos inimigos podem estar avisando/investindo ao mesmo tempo, e de atiradores
  simultâneos. Mantém a horda justa e legível.
- **Perigos de bioma com regras de justiça**: aviso mínimo, nunca nascer em cima do jogador, sempre um lado livre,
  efeitos com piso (lentidão nunca abaixo de 50%) e teto de acúmulos.
- **Evento climático temporário** do bioma que fortalece só os inimigos daquele bioma por alguns segundos.
- **Chefe só de dados** com segurança contra travamento (tempo máximo por estado) e limpeza ao morrer.
- **Desbloqueio de regiões por "vencer qualquer uma das anteriores"** (dois caminhos), não por uma sequência rígida.

#### 3.6 Eventos e missões
- Eventos com estado (ativo → concluído/falhou), janela de tempo, limite por partida, um por vez, nunca com chefe vivo;
  falhar não pune. Tipos úteis para necromancia: "defender um ponto" (ritual), "destruir a fonte que invoca" (portal),
  "pacto com custo" (altar), "caçar um campeão que foge".
- Missões opcionais sorteadas por partida (3), compatíveis com a região, com recompensa pequena e única.

#### 3.7 Processo (como Eldora se protegeu)
- Números num lugar só e descrições geradas a partir deles (o texto nunca diverge do número). Eudora já segue isso com
  dados em JSON e `describe_next()`.
- Auditoria da versão anterior numa cópia limpa antes de mudar algo, com testes rodados um conjunto por vez.
- Medições de equilíbrio sempre marcadas como "robô/simulação, não jogadores".
- Simulação de dano por segundo de cada arma em três cenários (horda, chefe, longe) para garantir **papéis distintos**
  (nenhuma arma inútil; cada uma troca horda × chefe × distância) e regra testada "evolução sempre supera a origem".
- Teste de estresse com as combinações mais perigosas (eco + reação + 6 armas no máximo + 420 inimigos) para provar
  ausência de recursão.

---

### 4. Limitações desta pesquisa

- **Nada foi executado.** Contagens vêm da leitura de arquivos de configuração e docs; não importei os módulos nem rodei
  testes, simulações ou o jogo. Valores derivados (ex.: soma de ouro das conquistas, 29 cosméticos obtíveis) são
  contas minhas sobre os dados.
- **Lidos por inteiro:** README, ECONOMIA, RELIQUIAS-E-SINERGIAS, COLECAO, ARMAS, ESPECIALIZACOES, EQUIPAMENTOS,
  EVENTOS-E-MISSOES, BIOMAS, MAPAS, DESAFIOS, PROGRESSAO, BALANCEAMENTO-v0.6 e v0.8, PROBLEMAS-CONHECIDOS; e os
  arquivos de configuração `heroes`, `weapons`, `passives`, `relics`, `enemies`, `abilities`, `achievements`,
  `quests`, `statuses`, `cosmetics` e as seções principais de `balance.js`; `RunPerks.js` inteiro.
- **Lidos só em parte (cabeçalhos/trechos):** auditorias v0.1 a v0.7, `bosses.js`, `behaviors.js`, `Arsenal.js`,
  `GameScene.js`. **Não lidos:** BALANCEAMENTO-v0.7, TESTES-*, PERFORMANCE-*, MEMORIA, ACESSIBILIDADE, MOBILE,
  CONTROLES, INTERFACE, ANIMACOES, AUDIO, SALVAMENTO, ARQUITETURA, COMO-ADICIONAR, CHANGELOG (só os títulos),
  `maps.js` (só as chaves), `specializations.js`, `modifiers.js`, `SpecialEvents.js`, `MapEvents.js`, `saveSchema.js`
  e os testes. Os nomes dos 4 pactos do altar não estão em `maps.js` com o mesmo texto da documentação; usei a doc.
- **Contagem de inimigos:** os 47 tipos comuns foram contados por seção de comentário (versão/mapa) em `enemies.js`;
  não verifiquei em `WAVE_BALANCE` se todos realmente aparecem nas hordas.
- **Docs desatualizados em Eldora:** ECONOMIA/PROGRESSAO citam 10 heróis e 20 conquistas (estado da 0.4); o código da
  0.8 tem 11 e 46. Adotei o código.
- **Balanceamento de Eldora** vem de robô e simulação (dito pelos próprios docs), não de jogadores; não serve como
  número para Eudora, só como método.
- **Assets** (pacotes de pixel art, ícones e efeitos na raiz de Eldora) não foram examinados e têm licenças
  restritivas segundo o próprio README ("não redistribuir"); **não devem ser levados para Eudora**.
- Não comparei sistematicamente com o código de Eudora além do `ESTADO_ATUAL.md`; as sugestões da seção 3 precisam
  ser conferidas contra o que Eudora já implementa antes de virar tarefa.
