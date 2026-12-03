---
titulo: Comportamento: Armadilha
resumo: 3 armas que usam o comportamento Armadilha.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 71
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 30, raio (m) 2, intervalo (s) 2,5, duração (s) 10, quantidade 4.

## Mina de fogo

Deixa minas que explodem quando pisadas.

- Elemento: Fogo
- Nível 1: dano 30, raio (m) 2, intervalo (s) 2,5, duração (s) 10, quantidade 4
- Crescimento por nível: dano +25%
- Marco do nível 3: quantidade +2
- **Evolução: Campo minado** (nível 5 + Catálise nível 1): Muitas minas grandes. (dano ×1,4, raio (m) ×1,3, intervalo (s) ×0,7; quantidade +3)

Etiquetas: armadilha, fogo.

## Armadilha de espinhos

Espinhos que fazem sangrar.

- Elemento: Sangue
- Nível 1: dano 18, raio (m) 1,8, intervalo (s) 1,8, duração (s) 10, quantidade 4
- Crescimento por nível: dano +24%
- Marco do nível 3: quantidade +2
- **Evolução: Vale dos espinhos** (nível 5 + Espinhos nível 1): Armadilhas por todo lado. (dano ×1,4, intervalo (s) ×0,7; quantidade +3)

Etiquetas: armadilha, sangue.

## Runa explosiva

Runas que marcam e explodem.

- Elemento: Arcano
- Nível 1: dano 26, raio (m) 2,4, intervalo (s) 2,5, duração (s) 10, quantidade 4
- Crescimento por nível: dano +24%
- Marco do nível 4: quantidade +2
- **Evolução: Selo do cataclismo** (nível 5 + Amplitude nível 1): Runas enormes. (dano ×1,5, raio (m) ×1,4; quantidade +2)

Etiquetas: armadilha, arcano.

