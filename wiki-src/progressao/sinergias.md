---
titulo: Sinergias de build
resumo: As 29 sinergias entre classe, subclasse, armas, elementos e itens (0.6-alpha).
estado: TESTADO
versao: 0.6-alpha
ordem: 45
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: novidade da **0.6-alpha**, publicada no jogo oficial e coberta por testes automáticos. Valores de equilíbrio são provisórios.

Nas partidas **com classe**, a composição da build ativa **sinergias**: bônus que aparecem sozinhos quando os requisitos são cumpridos e somem se deixarem de ser (por exemplo, ao trocar uma arma). Os requisitos combinam classe, subclasse, elementos e comportamentos das armas, evoluções, relíquias e [[itens/essencias-de-elite|essências de elite]]. Ao ativar, a tela mostra um aviso; o cartão de uma arma no level-up diz qual sinergia ela ativaria ("ativa: Inferno"); a pausa lista as sinergias ativas. Sem classe, não há sinergias. Testes: `tests/suites/builds_e_recompensas.gd`.

| Sinergia | Requisitos | Bônus | Descrição |
|---|---|---|---|
| Inferno | 2 armas de Fogo | +15% de dano de Fogo; +10% de potência dos estados | Duas armas de fogo: chamas mais fortes e queimaduras mais potentes. |
| Inverno | 2 armas de Gelo | +15% de dano de Gelo; +4% de redução de dano | Duas armas de gelo: mais dano de gelo e um pouco de proteção. |
| Tempestade | 2 armas de Raio | +15% de dano de Raio; +15% de dano das reações | Duas armas de raio: mais dano de raio e reações mais fortes. |
| Vapor | 1 arma de Fogo; 1 arma de Água | +25% de dano das reações | Fogo e água juntos: reações muito mais fortes. |
| Circuito | 1 arma de Água; 1 arma de Raio | +20% de dano das reações; +5% de cadência | Água e raio juntos: reações mais fortes e cadência maior. |
| Peste sombria | 1 arma de Veneno; 1 arma de Sombra | +20% de potência dos estados; +10% de duração | Veneno e sombra juntos: estados muito mais potentes. |
| Tempestade de areia | 1 arma de Terra; 1 arma de Vento | +15% de área | Terra e vento juntos: áreas maiores. |
| Luz sagrada | classe Clérigo ou Paladino; 2 armas de Luz | +1 de regeneração (vida/s); +12% de dano de Luz | Clérigo ou Paladino com duas armas de luz: regeneração e dano de luz. |
| Prisma elemental | 3 elementos diferentes nas armas | +12% de potência dos estados; +8% de área | Armas de três elementos diferentes: estados mais potentes e áreas maiores. |
| Legião | 2× Invocação | +1 de invocações | Duas armas de invocação: um companheiro a mais em cada uma. |
| Engenharia de campo | 1× Torre / totem; 1× Armadilha | +20% de duração; +5% de cadência | Torre e armadilha juntas: tudo dura mais e dispara mais rápido. |
| Mestre das lâminas | 2× Corte em arco | +10% de área; +12% de dano de Físico | Dois cortes: alcance e dano físico maiores. |
| Artilharia | 2× Projétil | +1 de projéteis | Dois projéteis: um projétil a mais em cada disparo. |
| Fortaleza | classe Guerreiro ou Paladino ou Cavaleiro; 1× Barreira | +3 de armadura; +0,3 de espinhos (dano) | Guerreiro, Paladino ou Cavaleiro com uma barreira: armadura e espinhos. |
| Olho de caçador | classe Arqueiro ou Assassino; 2× Projétil | +5% de chance de crítico; +25% de dano crítico | Arqueiro ou Assassino com dois projéteis: crítico e dano crítico. |
| Pacto das almas | classe Necromante; 2× Invocação | +10% de dano de Sombra Recurso da classe: +0,3 por abate. | Necromante com duas invocações: as almas enchem mais rápido. |
| Condutor | subclasse Tempestário; 2 armas de Raio | +10% de dano de Raio Recurso da classe: +1 por reação elemental. | Tempestário com duas armas de raio: reações enchem a Sobrecarga muito mais rápido. |
| Fogo eterno | subclasse Piromante; 3 armas de Fogo | +10% de dano de Fogo Recurso da classe: +0,5 por abate. | Piromante com três armas de fogo: a Chuva de cinzas cai com mais frequência. |
| Arma lendária | 1 arma(s) evoluída(s) | +10% de dano | Uma arma evoluída: +10% de dano. |
| Arsenal lendário | 2 arma(s) evoluída(s) | +10% de dano; +10% de área | Duas armas evoluídas: +10% de dano e de área. |
| Colecionador | 3 relíquias | +20% de sorte | Três relíquias: sorte maior nos baús. |
| Caçador de elites | 3 essências de elite | +5% de velocidade; +5% de chance de crítico | Três essências de elite: velocidade e crítico. |
| Convergência ({PUBLICADO}, 0.7-alpha) | classe Mago; 3 elementos diferentes nas armas | +5% de potência dos estados {"tipo": "ressonancia", "ecos_extras": 1} | Mago com armas de três elementos diferentes: a Ruptura solta os ecos dos dois elementos com mais ressonância. |
| Exército ({TESTADO}, 0.9-alpha, só na prévia) | 3× Lacaios (0.9-alpha) | +1 de invocações; +15% de dano dos lacaios | Três armas de lacaio: um lacaio a mais em cada uma e +15% de dano dos lacaios. |
| Ceifador de almas ({TESTADO}, 0.9-alpha, só na prévia) | 1× Lacaios (0.9-alpha); 1× Detonar restos (0.9-alpha) | +30% de fragmentos de alma ganhos Regra dos lacaios: a cada 400 de dano dos lacaios, 1 fragmento de alma. | Lacaio e detonação de restos: mais fragmentos, e o dano dos lacaios também gera almas. |
| Sacrifício profano ({TESTADO}, 0.9-alpha, só na prévia) | 1× Lacaios (0.9-alpha); 1× Sacrifício (0.9-alpha) | +15% de dano de Sangue; +1% de roubo de vida | Lacaio e sacrifício: sangue mais forte e roubo de vida. |
| Mestre das maldições ({TESTADO}, 0.9-alpha, só na prévia) | 2 armas de Sombra; 1× Lacaios (0.9-alpha) | +8% de potência dos estados Regra dos lacaios: os lacaios causam +30% de dano em amaldiçoados. Ao acertar: 5% de chance de aplicar Amaldiçoado. | Lacaio e duas armas de sombra: lacaios batem mais forte em amaldiçoados. |
| Necromante elemental ({TESTADO}, 0.9-alpha, só na prévia) | 1 arma de Raio; 2× Lacaios (0.9-alpha) | +8% de dano de Raio Regra dos lacaios: golpes dos lacaios têm 20% de chance de soltar um raio que salta 2 vezes. | Dois lacaios e uma arma de raio: os golpes dos lacaios soltam raios que saltam. |
| Cortejo fúnebre ({TESTADO}, 0.9-alpha, só na prévia) | 1× Detonar restos (0.9-alpha); 1× Reanimar inimigos (0.9-alpha) | +10% de duração Regra dos lacaios: cada abate tem 10% de chance de erguer um revenante por 6 s. | Detonar restos e reanimar: abates às vezes erguem revenantes sozinhos. |
