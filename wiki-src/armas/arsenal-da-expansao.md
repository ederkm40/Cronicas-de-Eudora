---
titulo: Arsenal da expansão
resumo: 76 armas orientadas a dados, em 18 comportamentos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 50
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Cada arma usa um **comportamento** reutilizável (o código) e uma linha de dados (`data/armas.json`). No nível N, cada atributo vale `base × (1 + crescimento × (N − 1))`, mais os **marcos** (somas) dos níveis 3 e 5. Nível máximo: 5. Com o nível 5 e a passiva pedida, a arma pode **evoluir**. As armas só aparecem em partidas com classe.

Todas as armas de ataque causam dano numa partida real (teste `test_todas_as_armas_causam_dano`); as de suporte (Estandarte dos mortos e Lanterna de almas) não atacam e são conferidas na suíte `lacaios`.

| Comportamento | Armas | Lista |
|---|---|---|
| [[armas/comportamento-projetil\|Projétil]] | 10 | Arco longo, Besta pesada, Arco venenoso, Cajado de brasas, Orbe glacial, Foco arcano, Adagas de arremesso, Leque de lâminas, Lança rúnica, Dardos de sombra |
| [[armas/comportamento-corte\|Corte em arco]] | 6 | Espada rúnica, Lâminas gêmeas, Machado de guerra, Garras ferais, Punhos elementais, Foice sombria ({TESTADO}, 0.9-alpha, só na prévia) |
| [[armas/comportamento-orbita\|Órbita]] | 4 | Escudos orbitais, Esferas de fogo, Anel de raios, Ossos giratórios |
| [[armas/comportamento-aura\|Aura]] | 4 | Aura sagrada, Aura de gelo, Círculo rúnico, Aura de espinhos |
| [[armas/comportamento-nova\|Nova (explosão ao redor)]] | 4 | Martelo sísmico, Maré crescente, Nova de sangue, Pulso do chi |
| [[armas/comportamento-zona\|Zona persistente]] | 4 | Grimório das sombras, Poça venenosa, Campo de brasas, Redemoinho |
| [[armas/comportamento-feixe\|Feixe]] | 3 | Raio de luz, Feixe arcano, Jato de água |
| [[armas/comportamento-cadeia\|Cadeia]] | 3 | Cetro do trovão, Corrente de almas, Correntes tumulares ({TESTADO}, 0.9-alpha, só na prévia) |
| [[armas/comportamento-impacto\|Impacto avisado]] | 4 | Chuva de fogo, Tempestade de gelo, Pilar de terra, Julgamento |
| [[armas/comportamento-invocacao\|Invocação]] | 5 | Legião de ossos, Lobos espirituais, Espírito de luz, Enxame de vespas, Dragonete |
| [[armas/comportamento-torre\|Torre / totem]] | 4 | Torre balística, Totem de raio, Caldeirão alquímico, Torre de gelo |
| [[armas/comportamento-armadilha\|Armadilha]] | 3 | Mina de fogo, Armadilha de espinhos, Runa explosiva |
| [[armas/comportamento-barreira\|Barreira]] | 3 | Barreira arcana, Égide sagrada, Muralha de pedra |
| [[armas/comportamento-transformacao\|Transformação]] | 5 | Forma bestial, Avatar flamejante, Forma dragontina, Fúria berserker, Forma espectral |
| [[armas/comportamento-lacaio\|Lacaios (0.9-alpha)]] ({TESTADO}, 0.9-alpha, só na prévia) | 11 | Cripta de ossos ({TESTADO}, 0.9-alpha, só na prévia), Aljava óssea ({TESTADO}, 0.9-alpha, só na prévia), Grimório espectral ({TESTADO}, 0.9-alpha, só na prévia), Lamento espectral ({TESTADO}, 0.9-alpha, só na prévia), Pedra tumular ({TESTADO}, 0.9-alpha, só na prévia), Estandarte dos mortos ({TESTADO}, 0.9-alpha, só na prévia), Jaula do carniçal ({TESTADO}, 0.9-alpha, só na prévia), Carcaças voláteis ({TESTADO}, 0.9-alpha, só na prévia), Foice do ceifador ({TESTADO}, 0.9-alpha, só na prévia), Lanterna de almas ({TESTADO}, 0.9-alpha, só na prévia), Autômato de cobre ({TESTADO}, 0.9-alpha, só na prévia) |
| [[armas/comportamento-restos\|Detonar restos (0.9-alpha)]] ({TESTADO}, 0.9-alpha, só na prévia) | 1 | Ruptura de restos ({TESTADO}, 0.9-alpha, só na prévia) |
| [[armas/comportamento-reanimar\|Reanimar inimigos (0.9-alpha)]] ({TESTADO}, 0.9-alpha, só na prévia) | 1 | Sino dos mortos ({TESTADO}, 0.9-alpha, só na prévia) |
| [[armas/comportamento-sacrificio\|Sacrifício (0.9-alpha)]] ({TESTADO}, 0.9-alpha, só na prévia) | 1 | Adaga ritual ({TESTADO}, 0.9-alpha, só na prévia) |
