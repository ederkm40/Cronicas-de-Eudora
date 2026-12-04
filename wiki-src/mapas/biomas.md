---
titulo: Biomas
resumo: Os 5 biomas: chão, inimigos, perigos, obstáculos e chefe.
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
| Brejo Sombrio | Lodoso, Sanguessuga, Bruxa do pântano, Sapo inchado, Raiz errante, Xamã lodoso, Besouro couraçado, Vespa gigante | lama | arvore | Matriarca do lodo | ? vitória(s) no planicie |
| Picos Gélidos | Lobo de gelo, Golem de neve, Arqueiro glacial, Aparição da nevasca, Carneiro das rochas, Cristal vivo, Espírito tempestuoso | gelo | cristal | Rei da geada | ? vitória(s) no brejo |
| Caldeira de Cinzas | Diabrete de cinza, Magmático, Salamandra, Piromante caído, Brasa viva, Forjador, Espírito tempestuoso | fogo | rocha | Colosso de magma | ? vitória(s) no picos |
| Santuário Partido | Eco corrompido, Sentinela quebrada, Vigia sem rosto, Sombra veloz, Arauto do vazio, Cavaleiro oco, Tecelão rúnico | sombra | pilar | Guardião partido | ? vitória(s) no caldeira |

## Obstáculos, perigos e altares

Na **Planície sem classe**, a arena é a original: sem obstáculos, perigos nem altares, e com o chão de sempre. Nos outros casos, o mundo é dividido em blocos de 16 m gerados com semente ao redor do jogador. Nada nasce a menos de 4 m do ponto de partida.

- **Obstáculo**: bloqueia e empurra o jogador.
- **Perigo**: lama e gelo deixam o jogador 30% mais lento; fogo e sombra causam 5 de dano por segundo.
- **Altar**: ao encostar, cura 30% da vida (uma vez).

## Evento regional: Lírios do eco (Brejo Sombrio) ({TESTADO}, 0.7-alpha, só na prévia)

Só nas partidas com classe no Brejo Sombrio. Aos 75 s e depois a cada 150 s, brotam 4 lírios a 7–13 m do jogador. Coletar todos em 25 s deixa um **baú regional**, que traz a relíquia **Lírio do brejo**. Enquanto os lírios estão abertos, bolhas de lodo (raio 2,2 m, 12 de dano) são avisadas no chão 1,1 s antes de estourar. A primeira vez que o evento é completado dá 20 Ecos; vencer o chefe do bioma libera a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente próprios. Testes: `tests/suites/vertical_slice.gd`.
