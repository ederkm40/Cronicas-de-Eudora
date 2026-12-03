---
titulo: Reações elementais
resumo: As 12 combinações de estado e elemento.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 41
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Uma reação acontece quando um golpe de um elemento atinge um inimigo que já tem certo estado. O estado é consumido. O dano das reações cresce com o atributo *dano das reações*. O resultado aparece na tela de resultados ("Reações elementais").

| Reação | Estado no alvo | Elemento do golpe | Efeito |
|---|---|---|---|
| Eletrocução | Encharcado | Raio | Raio num alvo encharcado: descarga de 120% do golpe em 2,5 m. |
| Vapor | Encharcado | Fogo | Fogo num alvo encharcado: névoa que ofusca os inimigos em 3 m. |
| Lama | Encharcado | Terra | Terra num alvo encharcado: atordoa por 1,2 s. |
| Tempestade gélida | Encharcado | Gelo | Gelo num alvo encharcado: congela na hora. |
| Choque térmico | Queimadura | Gelo | Gelo num alvo queimando: estilhaça, 100% do golpe em 2 m. |
| Incêndio | Queimadura | Vento | Vento num alvo queimando: a queimadura se espalha em 3 m. |
| Explosão tóxica | Envenenado | Fogo | Fogo num alvo envenenado: 140% do golpe em 2,4 m. |
| Estilhaço | Resfriado | Físico | Golpe físico num alvo congelado: o golpe causa o dobro. |
| Eclipse | Amaldiçoado | Luz | Luz num alvo amaldiçoado: o golpe causa o dobro. |
| Hemorragia | Sangramento | Sombra | Sombra num alvo sangrando: +60% de dano e 15% vira cura. |
| Sobrecarga | Marca arcana | Raio | Raio num alvo com marca arcana: a marca detona na hora. |
| Tempestade de areia | Abalado | Vento | Vento num alvo abalado: espalha o Abalado em 3 m. |
