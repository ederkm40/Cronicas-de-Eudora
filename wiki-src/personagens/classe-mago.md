---
titulo: Classe: Mago
resumo: Dano à distância em área. Fica longe e derrete grupos com magia elemental.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 30
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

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
- Sinergia: Vento espalha a queimadura (Incêndio).

### Criomante

Congela hordas e estilhaça os alvos presos.

- Estilo: Controle e congelamento
- Elementos: Gelo, Água
- Atributos: +25% de dano de Gelo; +6% de redução de dano
- Arma de assinatura: Tempestade de gelo
- Desbloqueio: maestria 2 em Mago
- Efeito: Resfriado 1,5× mais forte.
- Sinergia: Golpes físicos em congelados: Estilhaço.

### Tempestário

Raios em cadeia que saltam pela horda.

- Estilo: Correntes elétricas
- Elementos: Raio, Vento
- Atributos: +25% de dano de Raio; +8% de cadência
- Arma de assinatura: Anel de raios
- Desbloqueio: maestria 4 em Mago
- Efeito: Ao acertar: 10% de chance de aplicar Eletrizado.
- Sinergia: Água + Raio: Eletrocução.

## Nota de equilíbrio

Compensa a vida baixa com área; testar contra Espreitadores. (vida relativa planejada: 0,9×).
