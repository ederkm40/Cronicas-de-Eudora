---
titulo: Comportamento: Órbita
resumo: 4 armas que usam o comportamento Órbita.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 62
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 10, quantidade 2, raio (m) 2, giro (rad/s) 3, recarga por alvo (s) 0,5.

## Escudos orbitais

Escudos giram ao redor e empurram.

- Elemento: Físico
- Nível 1: dano 9, quantidade 2, raio (m) 1,7, giro (rad/s) 3, recarga por alvo (s) 0,5
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Muralha giratória** (nível 5 + Couraça nível 1): Anel de escudos. (dano ×1,4, raio (m) ×1,2; quantidade +3)

Etiquetas: orbita, defesa.

## Esferas de fogo

Esferas de fogo em órbita.

- Elemento: Fogo
- Nível 1: dano 8, quantidade 2, raio (m) 2,3, giro (rad/s) 3,4, recarga por alvo (s) 0,5
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Coroa solar** (nível 5 + Ritmo nível 1): Muitas esferas, mais rápidas. (dano ×1,4, giro (rad/s) ×1,3; quantidade +3)

Etiquetas: orbita, fogo, magia.

## Anel de raios

Faíscas giram e eletrizam.

- Elemento: Raio
- Nível 1: dano 7, quantidade 3, raio (m) 2,6, giro (rad/s) 4, recarga por alvo (s) 0,5
- Crescimento por nível: dano +22%
- Marco do nível 4: quantidade +1
- **Evolução: Tempestade circular** (nível 5 + Catálise nível 1): Anel duplo de raios. (dano ×1,4, raio (m) ×1,2; quantidade +3)

Etiquetas: orbita, raio.

## Ossos giratórios

Ossos que giram e amaldiçoam.

- Elemento: Sombra
- Nível 1: dano 9, quantidade 3, raio (m) 2, giro (rad/s) 2,6, recarga por alvo (s) 0,5
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- **Evolução: Ciranda dos mortos** (nível 5 + Comando nível 1): Muitos ossos em órbita larga. (dano ×1,4, raio (m) ×1,3; quantidade +3)

Etiquetas: orbita, sombra.

