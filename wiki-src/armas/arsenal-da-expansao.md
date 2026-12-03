---
titulo: Arsenal da expansão
resumo: 60 armas orientadas a dados, em 14 comportamentos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 50
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Cada arma usa um **comportamento** reutilizável (o código) e uma linha de dados (`data/armas.json`). No nível N, cada atributo vale `base × (1 + crescimento × (N − 1))`, mais os **marcos** (somas) dos níveis 3 e 5. Nível máximo: 5. Com o nível 5 e a passiva pedida, a arma pode **evoluir**. As armas só aparecem em partidas com classe.

Todas as 60 armas causam dano numa partida real (teste `test_todas_as_armas_causam_dano`).

| Comportamento | Armas | Lista |
|---|---|---|
| [[armas/comportamento-projetil\|Projétil]] | 10 | Arco longo, Besta pesada, Arco venenoso, Cajado de brasas, Orbe glacial, Foco arcano, Adagas de arremesso, Leque de lâminas, Lança rúnica, Dardos de sombra |
| [[armas/comportamento-corte\|Corte em arco]] | 5 | Espada rúnica, Lâminas gêmeas, Machado de guerra, Garras ferais, Punhos elementais |
| [[armas/comportamento-orbita\|Órbita]] | 4 | Escudos orbitais, Esferas de fogo, Anel de raios, Ossos giratórios |
| [[armas/comportamento-aura\|Aura]] | 4 | Aura sagrada, Aura de gelo, Círculo rúnico, Aura de espinhos |
| [[armas/comportamento-nova\|Nova (explosão ao redor)]] | 4 | Martelo sísmico, Maré crescente, Nova de sangue, Pulso do chi |
| [[armas/comportamento-zona\|Zona persistente]] | 4 | Grimório das sombras, Poça venenosa, Campo de brasas, Redemoinho |
| [[armas/comportamento-feixe\|Feixe]] | 3 | Raio de luz, Feixe arcano, Jato de água |
| [[armas/comportamento-cadeia\|Cadeia]] | 2 | Cetro do trovão, Corrente de almas |
| [[armas/comportamento-impacto\|Impacto avisado]] | 4 | Chuva de fogo, Tempestade de gelo, Pilar de terra, Julgamento |
| [[armas/comportamento-invocacao\|Invocação]] | 5 | Legião de ossos, Lobos espirituais, Espírito de luz, Enxame de vespas, Dragonete |
| [[armas/comportamento-torre\|Torre / totem]] | 4 | Torre balística, Totem de raio, Caldeirão alquímico, Torre de gelo |
| [[armas/comportamento-armadilha\|Armadilha]] | 3 | Mina de fogo, Armadilha de espinhos, Runa explosiva |
| [[armas/comportamento-barreira\|Barreira]] | 3 | Barreira arcana, Égide sagrada, Muralha de pedra |
| [[armas/comportamento-transformacao\|Transformação]] | 5 | Forma bestial, Avatar flamejante, Forma dragontina, Fúria berserker, Forma espectral |
