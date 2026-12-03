---
titulo: Comportamento: Torre / totem
resumo: 4 armas que usam o comportamento Torre / totem.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 70
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 8, intervalo (s) 6, duração (s) 8, cadência 0,7, alcance (m) 7, quantidade 2.

## Torre balística

Monta uma torre que atira no inimigo mais próximo.

- Elemento: Físico
- Nível 1: dano 9, intervalo (s) 6, duração (s) 8, cadência 0,7, alcance (m) 7, quantidade 2
- Crescimento por nível: dano +22%, cadência -5%
- Marco do nível 3: quantidade +1
- **Evolução: Fortaleza mecânica** (nível 5 + Persistência nível 1): Torres duradouras e rápidas. (dano ×1,4, duração (s) ×1,5, cadência ×0,7; quantidade +1)

Etiquetas: torre, projetil.

## Totem de raio

Totem que solta raios.

- Elemento: Raio
- Nível 1: dano 11, intervalo (s) 6, duração (s) 8, cadência 1, alcance (m) 7, quantidade 2
- Crescimento por nível: dano +22%
- Marco do nível 4: quantidade +1
- **Evolução: Para-raios ancestral** (nível 5 + Afinidade: Raio nível 1): Totens em rede elétrica. (dano ×1,5, alcance (m) ×1,3; quantidade +1)

Etiquetas: torre, raio.

## Caldeirão alquímico

Caldeirão que lança frascos de veneno.

- Elemento: Veneno
- Nível 1: dano 6, intervalo (s) 6, duração (s) 8, cadência 0,9, alcance (m) 6, quantidade 2
- Crescimento por nível: dano +24%
- Marco do nível 3: quantidade +1
- **Evolução: Laboratório ambulante** (nível 5 + Catálise nível 1): Caldeirões duradouros. (dano ×1,5, duração (s) ×1,4; quantidade +1)

Etiquetas: torre, veneno.

## Torre de gelo

Torre que resfria os inimigos.

- Elemento: Gelo
- Nível 1: dano 7, intervalo (s) 6, duração (s) 8, cadência 0,8, alcance (m) 7, quantidade 2
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- **Evolução: Bastião congelado** (nível 5 + Persistência nível 1): Torres que congelam rápido. (dano ×1,4, cadência ×0,7; quantidade +1)

Etiquetas: torre, gelo, controle.

