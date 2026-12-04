---
titulo: Comportamento: Reanimar inimigos (0.9-alpha)
resumo: 1 armas que usam o comportamento Reanimar inimigos (0.9-alpha).
estado: TESTADO
versao: 0.9-alpha
ordem: 76
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.9-alpha**, implementada e coberta por testes automáticos, mas **só na prévia** (não publicada). Design `PROPOSTO_NAO_APROVADO`; valores provisórios.

Valores base do comportamento: dano 8, quantidade 2, vida 30, duração (s) 8, alcance (m) 9, intervalo (s) 6.

## Sino dos mortos ({TESTADO}, 0.9-alpha, só na prévia)

Toca e ergue os restos próximos como revenantes que lutam por alguns segundos.

- Lacaio: **Revenante** (inimigo reanimado); ver [[combate/lacaios|Lacaios]]
- Elemento: Sombra
- Nível 1: dano 10, quantidade 2, vida 30, duração (s) 8, alcance (m) 9, intervalo (s) 6
- Crescimento por nível: dano +24%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Dobre final** (nível 5 + Persistência nível 1): Revenantes que duram mais. (dano ×1,4, duração (s) ×1,5; quantidade +2)

Etiquetas: invocacao, restos, sombra.

