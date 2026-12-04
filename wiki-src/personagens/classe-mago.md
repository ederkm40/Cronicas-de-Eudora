---
titulo: Classe: Mago
resumo: Dano à distância em área. Fica longe e derrete grupos com magia elemental.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 30
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Estudioso dos ecos elementais. Frágil, mas com o maior dano em área do grupo.

| Campo | Valor |
|---|---|
| Papel | Dano à distância em área |
| Estilo | Fica longe e derrete grupos com magia elemental. |
| Elementos | Fogo, Gelo, Raio, Arcano |
| Atributos | -10% de vida máxima; +10% de área; +10% de dano de Fogo; +10% de dano de Gelo; +10% de dano de Raio |
| Arma inicial | Cajado de brasas |
| Armas afins | Cajado de brasas, Orbe glacial, Cetro do trovão, Foco arcano, Chuva de fogo, Tempestade de gelo, Feixe arcano, Esferas de fogo |
| Passiva | **Conduíte elemental**: +15% de potência dos estados elementais. |
| Desbloqueio | livre desde o início |

## Mecânica da classe: Sobrecarga elemental

Novidade da 0.6-alpha, {TESTADO} e só na prévia do Pull Request.

Reações elementais e abates enchem a Sobrecarga. Cheia, ela explode sozinha numa Ruptura arcana ao redor. Ressonância: cada golpe das armas de Fogo, Gelo, Raio e Arcano soma ressonância ao elemento da arma; a Ruptura sai junto com o eco do elemento dominante.

- Recurso: **Sobrecarga** (máximo 24)
- Ganho: reação elemental +1,2; abate +0,17
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Ruptura arcana** — Nova (explosão ao redor) de Arcano — dano 42, raio (m) 4,5 — aplica Marca arcana (100%).
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

## Ressonância elemental ({TESTADO}, 0.7-alpha, só na prévia)

Cada golpe das armas conta para o elemento da arma. Quando a habilidade dispara, solta também o **eco** do elemento que mais acertou desde a última vez (a contagem zera). Sem golpes, o eco é Arcano. O rodapé e o painel da build dizem, em texto, qual é o próximo eco. Testes: `tests/suites/vertical_slice.gd`.

| Elemento | Eco | Efeito |
|---|---|---|
| Fogo | Brasas: o chão em volta queima por 3 s. | **Eco de brasas** — Aura de Fogo — dano 9, raio (m) 3,2, intervalo (s) 0,6 — aplica Queimadura (100%); repete 5 vezes a cada 0,6 s |
| Gelo | Geada: uma segunda onda resfria tudo ao redor. | **Eco de geada** — Nova (explosão ao redor) de Gelo — dano 14, raio (m) 5 — aplica Resfriado (100%) |
| Raio | Descarga: um raio salta por 5 inimigos. | **Eco de descarga** — Cadeia de Raio — dano 20, saltos 5, alcance (m) 7 — aplica Eletrizado (100%) |
| Arcano | Refluxo: devolve 30% da Sobrecarga. | devolve 30% do recurso |

**Efeitos da classe:**

- Ao abater: 5% de chance, explosão de Arcano de 14 em 2 m.

**Sinergias:**

- Reações: Eletrocução e Choque térmico combinam gelo, fogo e raio.
- Relíquias de área e de estado.

## Subclasses

### Piromante

Domina o fogo: queimaduras mais fortes, e abates em chamas explodem.

- Estilo: Queimaduras que se espalham
- Elementos: Fogo
- Atributos: +25% de dano de Fogo; +20% de potência dos estados
- Arma de assinatura: Chuva de fogo
- Desbloqueio: livre
- Efeito: Ao abater: 15% de chance, explosão de Fogo de 18 em 2,2 m.
- Especialização ({TESTADO}, 0.6-alpha): **Chuva de cinzas**. A Ruptura vira uma chuva de meteoros que incendeia os alvos; a ressonância fica presa no Fogo e as brasas duram o dobro.
  - Habilidade: **Chuva de cinzas** — Impacto avisado de Fogo — dano 36, raio (m) 2,4, quantidade 5, atraso (s) 0,45, alcance (m) 9 — aplica Queimadura (100%).
  - Ganho do recurso: abate +0,35
- Sinergia: Vento espalha a queimadura (Incêndio).

### Criomante

Congela hordas e estilhaça os alvos presos.

- Estilo: Controle e congelamento
- Elementos: Gelo, Água
- Atributos: +25% de dano de Gelo; +6% de redução de dano
- Arma de assinatura: Tempestade de gelo
- Desbloqueio: maestria 2 em Mago
- Efeito: Resfriado 1,5× mais forte.
- Efeito: Junto com a habilidade da classe: **Barreira glacial** — Barreira de Gelo — escudo 30, raio (m) 3, empurrão 4.
- Especialização ({TESTADO}, 0.6-alpha): **Inverno eterno**. A Ruptura congela tudo ao redor e ergue uma barreira de gelo, mas só sai na próxima esquiva, no ponto de chegada: esquive para dentro da horda.
  - Habilidade: **Nova glacial** — Nova (explosão ao redor) de Gelo — dano 30, raio (m) 5,5 — aplica Resfriado (100%).
- Sinergia: Golpes físicos em congelados: Estilhaço.

### Tempestário

Raios em cadeia que saltam pela horda.

- Estilo: Correntes elétricas
- Elementos: Raio, Vento
- Atributos: +25% de dano de Raio; +8% de cadência
- Arma de assinatura: Anel de raios
- Desbloqueio: maestria 4 em Mago
- Efeito: Ao acertar: 10% de chance de aplicar Eletrizado.
- Efeito: Ao causar uma reação (30% de chance), no máximo a cada 0,6 s: **Faísca** — Cadeia de Raio — dano 16, saltos 3, alcance (m) 6.
- Especialização ({TESTADO}, 0.6-alpha): **Tempestade viva**. A Ruptura vira um raio que salta por até 8 inimigos e recarrega em 6 s em vez de 10: golpes enchem a Sobrecarga, então muitas armas rápidas giram o ciclo.
  - Habilidade: **Tempestade viva** — Cadeia de Raio — dano 40, saltos 8, alcance (m) 9 — aplica Eletrizado (100%).
  - Ganho do recurso: acerto +0,03
- Sinergia: Água + Raio: Eletrocução.

## Nota de equilíbrio

Compensa a vida baixa com área; testar contra Espreitadores. (vida relativa planejada: 0,9×).
