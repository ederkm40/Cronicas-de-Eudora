---
titulo: Comportamento: Zona persistente
resumo: 4 armas que usam o comportamento Zona persistente.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 65
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 7, raio (m) 1,8, duração (s) 3, intervalo (s) 3, quantidade 1, alcance (m) 8.

## Grimório das sombras

Círculos de sombra onde há mais inimigos.

- Elemento: Sombra
- Nível 1: dano 7, raio (m) 1,8, duração (s) 3, intervalo (s) 3, quantidade 1, alcance (m) 8, alvo 1
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: raio (m) +0,4
- **Evolução: Abismo aberto** (nível 5 + Persistência nível 1): Zonas maiores e mais duradouras. (dano ×1,5, raio (m) ×1,3, duração (s) ×1,5; quantidade +1)

Etiquetas: zona, sombra, magia.

## Poça venenosa

Frascos que deixam poças de veneno.

- Elemento: Veneno
- Nível 1: dano 5, raio (m) 1,6, duração (s) 4, intervalo (s) 2,4, quantidade 1, alcance (m) 8
- Crescimento por nível: dano +24%
- Marco do nível 2: quantidade +1
- Marco do nível 4: quantidade +1
- **Evolução: Pântano vivo** (nível 5 + Potência elemental nível 1): Muitas poças grandes. (dano ×1,5, raio (m) ×1,3; quantidade +2)

Etiquetas: zona, veneno.

## Campo de brasas

Chão em chamas sob seus pés.

- Elemento: Fogo
- Nível 1: dano 8, raio (m) 2, duração (s) 3,5, intervalo (s) 2, quantidade 1, alcance (m) 8, alvo 2
- Crescimento por nível: dano +24%
- Marco do nível 4: raio (m) +0,5
- **Evolução: Terra calcinada** (nível 5 + Persistência nível 1): Rastro de fogo duradouro. (dano ×1,5, duração (s) ×1,6, intervalo (s) ×0,6)

Etiquetas: zona, fogo.

## Redemoinho

Redemoinho que fere e empurra.

- Elemento: Vento
- Nível 1: dano 6, raio (m) 2, duração (s) 3, intervalo (s) 3,2, quantidade 1, alcance (m) 8
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- **Evolução: Olho da tempestade** (nível 5 + Afinidade: Vento nível 1): Redemoinhos enormes. (dano ×1,5, raio (m) ×1,4; quantidade +1)

Etiquetas: zona, vento, controle.

