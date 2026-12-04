---
titulo: Comportamento: Cadeia
resumo: 3 armas que usam o comportamento Cadeia.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 67
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 14, saltos 3, alcance (m) 8, intervalo (s) 1,4.

## Cetro do trovão

Raio que salta entre inimigos.

- Elemento: Raio
- Nível 1: dano 14, saltos 3, alcance (m) 8, intervalo (s) 1,4
- Crescimento por nível: dano +22%, intervalo (s) -5%
- Marco do nível 3: saltos +2
- Marco do nível 5: saltos +2
- **Evolução: Fúria dos céus** (nível 5 + Afinidade: Raio nível 1): Cadeias longas e mais frequentes. (dano ×1,4, intervalo (s) ×0,7; saltos +4)

Etiquetas: cadeia, magia, raio.

## Corrente de almas

Corrente sombria que salta e drena.

- Elemento: Sombra
- Nível 1: dano 11, saltos 4, alcance (m) 8, intervalo (s) 1,6
- Crescimento por nível: dano +22%
- Marco do nível 3: saltos +2
- **Evolução: Colheita de almas** (nível 5 + Sede de sangue nível 1): Corrente que nunca acaba. (dano ×1,5; saltos +5)

Etiquetas: cadeia, sombra, drenagem.

## Correntes tumulares ({TESTADO}, 0.9-alpha, só na prévia)

Correntes que saltam pela horda e deixam lento.

- Elemento: Sombra · 30% de chance de aplicar Resfriado
- Nível 1: dano 10, saltos 4, alcance (m) 8, intervalo (s) 1,5
- Crescimento por nível: dano +22%
- Marco do nível 3: saltos +2
- **Evolução: Grilhões do além** (nível 5 + Potência elemental nível 1): Correntes que prendem. (dano ×1,4; saltos +4)

Etiquetas: cadeia, sombra, controle.

