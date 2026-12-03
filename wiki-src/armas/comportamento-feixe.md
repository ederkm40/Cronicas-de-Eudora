---
titulo: Comportamento: Feixe
resumo: 3 armas que usam o comportamento Feixe.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 66
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 14, alcance (m) 9, largura (m) 0,9, intervalo (s) 1,6, quantidade 1.

## Raio de luz

Feixe de luz que atravessa a fila.

- Elemento: Luz
- Nível 1: dano 15, alcance (m) 9, largura (m) 0,9, intervalo (s) 1,6, quantidade 1
- Crescimento por nível: dano +22%, intervalo (s) -5%
- Marco do nível 4: quantidade +1
- **Evolução: Lança do amanhecer** (nível 5 + Ritmo nível 1): Feixes largos e frequentes. (dano ×1,5, largura (m) ×1,6; quantidade +1)

Etiquetas: feixe, luz.

## Feixe arcano

Feixe que marca quem atravessa.

- Elemento: Arcano
- Nível 1: dano 12, alcance (m) 9, largura (m) 0,9, intervalo (s) 1,3, quantidade 1
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- **Evolução: Prisma do Eco** (nível 5 + Afinidade: Arcano nível 1): Três feixes em leque. (dano ×1,4; quantidade +2)

Etiquetas: feixe, arcano, magia.

## Jato de água

Jato que encharca a fila.

- Elemento: Água
- Nível 1: dano 9, alcance (m) 9, largura (m) 1,1, intervalo (s) 1, quantidade 1
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- **Evolução: Torrente** (nível 5 + Catálise nível 1): Jatos largos e constantes. (dano ×1,4, largura (m) ×1,5, intervalo (s) ×0,8; quantidade +1)

Etiquetas: feixe, agua, controle.

