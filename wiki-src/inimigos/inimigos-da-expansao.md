---
titulo: Inimigos da expansão
resumo: 36 inimigos novos com resistências e vulnerabilidades.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 50
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Aparecem nos biomas da expansão, somados aos 8 tipos originais. Vida e velocidade são multiplicadores sobre a base. Resistências reduzem e vulnerabilidades aumentam o dano daquele elemento; imunidades impedem estados. Testes: `test_inimigos_de_dados_no_enemy_types`, `test_inimigos_tem_resistencia_e_vulnerabilidade`, `test_investida_e_invocador`.

| Inimigo | Comportamento | Papel | Vida | Veloc. | Contato | Resistências | Vulnerabilidades | Biomas |
|---|---|---|---|---|---|---|---|---|
| Lodoso | perseguir | massa | 1,4× | 1,8 | 9 | Veneno +50% | Fogo +30% | brejo |
| Sanguessuga | rapido | enxame | 0,5× | 4 | 8 | Sangue +50% | Luz +30% | brejo |
| Bruxa do pântano | distancia | atirador | 1,3× | 2,2 | 6 | Veneno +60% | Fogo +40% | brejo |
| Sapo inchado | explosivo | explosivo | 1× | 2,6 | 6 | — | Gelo +30% | brejo |
| Raiz errante | tanque | tanque | 4× | 1,3 | 14 | Terra +50%, Água +50% | Fogo +50% | brejo |
| Xamã lodoso | invocador | suporte | 2× | 1,8 | 5 | — | Luz +30% | brejo |
| Lobo de gelo | rapido | enxame | 0,6× | 4,4 | 8 | Gelo +70% | Fogo +50% | picos |
| Golem de neve | tanque | tanque | 5,5× | 1,2 | 16 | Gelo +80%, Físico +20% | Fogo +60% | picos |
| Arqueiro glacial | distancia | atirador | 1,2× | 2,4 | 6 | Gelo +50% | Fogo +30% | picos |
| Aparição da nevasca | perseguir | massa | 1× | 2,8 | 9 | Gelo +50%, Físico +30% | Luz +40% | picos |
| Carneiro das rochas | investida | investida | 2,4× | 2,2 | 14 | Terra +30% | Raio +30% | picos |
| Cristal vivo | tecelao | suporte | 2,2× | 1,8 | 5 | Arcano +40% | Terra +40% | picos |
| Diabrete de cinza | rapido | enxame | 0,5× | 4,2 | 8 | Fogo +80% | Água +50%, Gelo +30% | caldeira |
| Magmático | tanque | tanque | 5× | 1,3 | 16 | Fogo +90%, Terra +30% | Água +60% | caldeira |
| Salamandra | investida | investida | 1,6× | 2,6 | 11 | Fogo +60% | Gelo +50% | caldeira |
| Piromante caído | distancia | atirador | 1,4× | 2,2 | 6 | Fogo +50% | Água +40% | caldeira |
| Brasa viva | explosivo | explosivo | 0,8× | 3,2 | 6 | Fogo +70% | Água +50% | caldeira |
| Forjador | semeador | suporte | 2× | 2 | 7 | Fogo +40% | Água +30% | caldeira |
| Eco corrompido | perseguir | massa | 1,2× | 2,4 | 10 | Sombra +50% | Luz +50% | santuario |
| Sentinela quebrada | tanque | tanque | 5× | 1,4 | 15 | Físico +30%, Arcano +30% | Raio +50% | santuario |
| Vigia sem rosto | distancia | atirador | 1,4× | 2,3 | 6 | Arcano +50% | Sombra +30% | santuario |
| Sombra veloz | rapido | enxame | 0,5× | 4,6 | 8 | Sombra +70% | Luz +60% | santuario |
| Arauto do vazio | invocador | suporte | 2,4× | 1,8 | 5 | Sombra +50% | Luz +50% | santuario |
| Cavaleiro oco | investida | investida | 3× | 2,3 | 15 | Físico +30% | Luz +40% | santuario |
| Tecelão rúnico | tecelao | suporte | 2,4× | 1,9 | 5 | Arcano +60% | Físico +20% | santuario |
| Besouro couraçado | tanque | tanque | 3,5× | 1,6 | 12 | Físico +40% | Raio +50%, Veneno +30% | planicie, brejo |
| Javali do Eco | investida | investida | 2× | 2,4 | 13 | — | Fogo +20% | planicie |
| Invocador errante | invocador | suporte | 2× | 1,9 | 5 | Arcano +30% | Físico +20% | planicie |
| Vespa gigante | rapido | enxame | 0,6× | 4,5 | 7 | Veneno +50% | Vento +50% | brejo, planicie |
| Espírito tempestuoso | distancia | atirador | 1,3× | 2,6 | 6 | Raio +70% | Terra +50% | picos, caldeira |
| Caçador de ossos ({TESTADO}, 0.9-alpha, só na prévia) | cacador | caça lacaios | 1,6× | 3,6 | 9 | Físico +20% | Fogo +30%, Luz +20% | necropole |
| Drenador de almas ({TESTADO}, 0.9-alpha, só na prévia) | drenador | drena recursos | 1,8× | 2,4 | 4 | Sombra +60%, Físico +30% | Luz +50% | necropole |
| Falange de lápides ({TESTADO}, 0.9-alpha, só na prévia) | falange | grupo | 2,4× | 1,9 | 10 | Físico +35% | Terra +30%, Raio +20% | necropole |
| Carniceiro tumular ({TESTADO}, 0.9-alpha, só na prévia) | tanque | tanque | 3,2× | 1,7 | 13 | Veneno +50% | Fogo +30% | necropole |
| Vela errante ({TESTADO}, 0.9-alpha, só na prévia) | explosivo | explosivo | 0,7× | 3,4 | 6 | Fogo +50% | Água +50% | necropole |
| Coveiro profano ({TESTADO}, 0.9-alpha, só na prévia) | invocador | invocador | 2,2× | 1,8 | 5 | Sombra +40% | Luz +40% | necropole |
