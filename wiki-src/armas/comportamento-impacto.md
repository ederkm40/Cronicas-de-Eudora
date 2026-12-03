---
titulo: Comportamento: Impacto avisado
resumo: 4 armas que usam o comportamento Impacto avisado.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 68
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 26, raio (m) 1,8, intervalo (s) 2,2, quantidade 2, atraso (s) 0,6, alcance (m) 9.

## Chuva de fogo

Meteoros avisados caem sobre os inimigos.

- Elemento: Fogo
- Nível 1: dano 24, raio (m) 1,8, intervalo (s) 2,2, quantidade 2, atraso (s) 0,6, alcance (m) 9
- Crescimento por nível: dano +24%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Apocalipse ígneo** (nível 5 + Catálise nível 1): Chuva constante de meteoros. (dano ×1,4, raio (m) ×1,3; quantidade +3)

Etiquetas: impacto, fogo, area, magia.

## Tempestade de gelo

Granizo gigante que resfria.

- Elemento: Gelo
- Nível 1: dano 18, raio (m) 1,5, intervalo (s) 2, quantidade 3, atraso (s) 0,6, alcance (m) 9
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Era glacial** (nível 5 + Potência elemental nível 1): Granizo que cobre a tela. (dano ×1,4; quantidade +4)

Etiquetas: impacto, gelo, controle.

## Pilar de terra

Pilares que irrompem sob os inimigos.

- Elemento: Terra · 15% de chance de aplicar Atordoado
- Nível 1: dano 30, raio (m) 2, intervalo (s) 2, quantidade 1, atraso (s) 0,6, alcance (m) 9
- Crescimento por nível: dano +25%
- Marco do nível 2: quantidade +1
- Marco do nível 4: quantidade +1
- **Evolução: Cordilheira** (nível 5 + Amplitude nível 1): Pilares em série. (dano ×1,4, raio (m) ×1,3; quantidade +2)

Etiquetas: impacto, terra, pesado.

## Julgamento

Colunas de luz sobre os inimigos.

- Elemento: Luz
- Nível 1: dano 28, raio (m) 2,2, intervalo (s) 2,4, quantidade 1, atraso (s) 0,5, alcance (m) 9
- Crescimento por nível: dano +25%
- Marco do nível 3: quantidade +1
- **Evolução: Veredito final** (nível 5 + Afinidade: Luz nível 1): Colunas largas e frequentes. (dano ×1,5, raio (m) ×1,3, intervalo (s) ×0,8; quantidade +1)

Etiquetas: impacto, luz.

