---
titulo: Biomas
resumo: Os 6 biomas: chão, inimigos, perigos, obstáculos e chefe.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 10
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Escolhidos no menu (**Missões**). Cada bioma muda a cor do chão, soma inimigos próprios ao sorteio, espalha obstáculos, perigos e altares, e troca o chefe. Os biomas são liberados por vitórias. Testes: `test_todos_os_biomas_montam_a_partida`, `test_obstaculos_empurram_e_altar_cura`.

| Bioma | Inimigos próprios | Perigo | Obstáculo | Chefe | Desbloqueio |
|---|---|---|---|---|---|
| Planície do Eco | só os originais | — | pedra | Sentinela do Eco | livre |
| Brejo Sombrio | Lodoso, Sanguessuga, Bruxa do pântano, Sapo inchado, Raiz errante, Xamã lodoso, Besouro couraçado, Vespa gigante | lama | arvore | Matriarca do lodo | 1 vitória(s) em Planície do Eco |
| Picos Gélidos | Lobo de gelo, Golem de neve, Arqueiro glacial, Aparição da nevasca, Carneiro das rochas, Cristal vivo, Espírito tempestuoso | gelo | cristal | Rei da geada | 1 vitória(s) em Brejo Sombrio |
| Caldeira de Cinzas | Diabrete de cinza, Magmático, Salamandra, Piromante caído, Brasa viva, Forjador, Espírito tempestuoso | fogo | rocha | Colosso de magma | 1 vitória(s) em Picos Gélidos |
| Santuário Partido | Eco corrompido, Sentinela quebrada, Vigia sem rosto, Sombra veloz, Arauto do vazio, Cavaleiro oco, Tecelão rúnico | sombra | pilar | Guardião partido | 1 vitória(s) em Caldeira de Cinzas |
| Necrópole Silente ({TESTADO}, 0.9-alpha, só na prévia) | Caçador de ossos, Drenador de almas, Falange de lápides, Carniceiro tumular, Vela errante, Coveiro profano | cova | lapide | Rei sem túmulo | 1 vitória(s) em Brejo Sombrio |

## Obstáculos, perigos e altares

Na **Planície sem classe**, a arena é a original: sem obstáculos, perigos nem altares, e com o chão de sempre. Nos outros casos, o mundo é dividido em blocos de 16 m gerados com semente ao redor do jogador. Nada nasce a menos de 4 m do ponto de partida.

- **Obstáculo**: bloqueia e empurra o jogador.
- **Perigo**: lama, gelo e covas abertas (Necrópole) deixam o jogador 30% mais lento; fogo e sombra causam 5 de dano por segundo.
- **Lápides** (Necrópole): obstáculos em laje, altos e finos.
- **Altar**: ao encostar, cura 30% da vida (uma vez).

## Evento regional: Lírios do eco (Brejo Sombrio) ({PUBLICADO}, 0.7-alpha)

Só nas partidas com classe no bioma Brejo Sombrio. Aos 75 s e depois a cada 150 s, aparecem 4 lírios a 7–13 m do jogador. Coletar todos em 25 s deixa um **baú regional**, que traz a relíquia **Lírio do brejo**. Enquanto o evento dura, o perigo **Bolha de lodo** (raio 2,2 m, 12 de dano) é avisado no chão 1,1 s antes. A primeira vez que o evento é completado dá 20 Ecos; vencer o chefe do bioma libera a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente próprios. Testes: `tests/suites/vertical_slice.gd`.

## Evento regional: Cristais de geada (Picos Gélidos) ({PUBLICADO}, 0.8-alpha)

Só nas partidas com classe no bioma Picos Gélidos. Aos 75 s e depois a cada 150 s, aparecem 5 cristais a 8–14 m do jogador. Coletar todos em 22 s deixa um **baú regional**, que traz a relíquia **Coração de geada**. Enquanto o evento dura, o perigo **Estalactite** (raio 1,8 m, 10 de dano e deixa 45% mais lento por 1,5 s) é avisado no chão 1 s antes. A primeira vez que o evento é completado dá 20 Ecos; vencer o chefe do bioma libera a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente próprios. Testes: `tests/suites/regioes_e_desafios.gd`.

## Evento regional: Núcleos de cinza (Caldeira de Cinzas) ({PUBLICADO}, 0.8-alpha)

Só nas partidas com classe no bioma Caldeira de Cinzas. Aos 75 s e depois a cada 150 s, aparecem 4 núcleos a 7–12 m do jogador. Coletar todos em 24 s deixa um **baú regional**, que traz a relíquia **Brasa eterna**. Enquanto o evento dura, o perigo **Gêiser de magma** (raio 2,4 m, 9 de dano e queima (4 de dano/s por 3 s)) é avisado no chão 1,2 s antes. A primeira vez que o evento é completado dá 20 Ecos; vencer o chefe do bioma libera a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente próprios. Testes: `tests/suites/regioes_e_desafios.gd`.

## Evento regional: Sinos fúnebres (Necrópole Silente) ({TESTADO}, 0.9-alpha, só na prévia)

Só nas partidas com classe no bioma Necrópole Silente. Aos 75 s e depois a cada 150 s, aparecem 4 sinos a 7–13 m do jogador. Coletar todos em 24 s deixa um **baú regional**, que traz a relíquia **Lanterna do coveiro**. Enquanto o evento dura, o perigo **Mãos da cripta** (raio 2 m, 9 de dano e deixa 50% mais lento por 1,4 s) é avisado no chão 1,1 s antes. A primeira vez que o evento é completado dá 20 Ecos; vencer o chefe do bioma libera a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente próprios. Testes: `tests/suites/necropole.gd`.
