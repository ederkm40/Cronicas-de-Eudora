---
titulo: Comportamento: Corte em arco
resumo: 6 armas que usam o comportamento Corte em arco.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 61
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 16, intervalo (s) 1, alcance (m) 2,4, ângulo (graus) 110, golpes 1.

## Espada rúnica

Corta em arco o inimigo mais próximo.

- Elemento: Físico
- Nível 1: dano 18, intervalo (s) 1, alcance (m) 2,4, ângulo (graus) 110, golpes 1
- Crescimento por nível: dano +22%, intervalo (s) -4%
- Marco do nível 3: alcance (m) +0,4
- Marco do nível 5: golpes +1
- **Evolução: Espada do Eco Eterno** (nível 5 + Golpe letal nível 1): Golpes para frente e para trás, maiores e mais fortes. (dano ×1,6, alcance (m) ×1,3; golpes +1)

Etiquetas: corte, corpo_a_corpo.

## Lâminas gêmeas

Dois cortes rápidos, para frente e para trás.

- Elemento: Físico
- Nível 1: dano 10, intervalo (s) 0,6, alcance (m) 2, ângulo (graus) 80, golpes 2
- Crescimento por nível: dano +20%, intervalo (s) -5%
- Marco do nível 4: alcance (m) +0,3
- **Evolução: Tempestade de aço** (nível 5 + Afiação nível 1): Cortes em quatro direções. (dano ×1,4; golpes +2)

Etiquetas: corte, corpo_a_corpo, critico.

## Machado de guerra

Golpe largo e pesado que atordoa às vezes.

- Elemento: Físico · 12% de chance de aplicar Atordoado
- Nível 1: dano 30, intervalo (s) 1,6, alcance (m) 2,8, ângulo (graus) 170, golpes 1
- Crescimento por nível: dano +24%
- Marco do nível 3: alcance (m) +0,4
- **Evolução: Partidor de montanhas** (nível 5 + Couraça nível 1): Giro completo ao redor. (dano ×1,5; ângulo (graus) +190)

Etiquetas: corte, corpo_a_corpo, pesado.

## Garras ferais

Arranhões rápidos que fazem sangrar.

- Elemento: Sangue
- Nível 1: dano 8, intervalo (s) 0,45, alcance (m) 1,9, ângulo (graus) 90, golpes 1
- Crescimento por nível: dano +20%, intervalo (s) -4%
- Marco do nível 5: golpes +1
- **Evolução: Presas do lobo rubro** (nível 5 + Sede de sangue nível 1): Garras maiores e roubo de vida. (dano ×1,5, alcance (m) ×1,2; golpes +1)

Etiquetas: corte, corpo_a_corpo, sangue.

## Punhos elementais

Socos de vento que empurram.

- Elemento: Vento
- Nível 1: dano 9, intervalo (s) 0,4, alcance (m) 1,8, ângulo (graus) 70, golpes 1
- Crescimento por nível: dano +22%
- Marco do nível 3: golpes +1
- **Evolução: Punhos do furacão** (nível 5 + Reflexos nível 1): Golpes em todas as direções. (dano ×1,4, alcance (m) ×1,3; golpes +2)

Etiquetas: corte, corpo_a_corpo, vento.

## Foice sombria ({TESTADO}, 0.9-alpha, só na prévia)

Golpe largo de foice que amaldiçoa (lacaios batem mais forte em amaldiçoados).

- Elemento: Sombra · 35% de chance de aplicar Amaldiçoado
- Nível 1: dano 18, intervalo (s) 1, alcance (m) 2,8, ângulo (graus) 150, golpes 1
- Crescimento por nível: dano +24%
- Marco do nível 3: golpes +1
- **Evolução: Colheita negra** (nível 5 + Afinidade: Sombra nível 1): Dois arcos que sempre amaldiçoam. (dano ×1,4, alcance (m) ×1,2; golpes +1)

Etiquetas: corte, corpo_a_corpo, sombra, controle.

