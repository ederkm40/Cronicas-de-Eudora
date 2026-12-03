---
titulo: Classe: Engenheiro
resumo: Torres e construções. Espalha torres e armadilhas e controla o terreno.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 37
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Artesão das máquinas de Eco. Constrói onde passa.

| Campo | Valor |
|---|---|
| Papel | Torres e construções |
| Estilo | Espalha torres e armadilhas e controla o terreno. |
| Elementos | Fogo, Raio, Veneno |
| Atributos | +15% de duração; +5% de área; +10% de dano de Raio |
| Arma inicial | Torre balística |
| Armas afins | Torre balística, Totem de raio, Caldeirão alquímico, Torre de gelo, Mina de fogo, Runa explosiva |
| Passiva | **Engenhosidade**: +15% de duração de torres, zonas e armadilhas. |
| Desbloqueio | 80 Ecos no menu |

**Efeitos da classe:**

- Ao receber dano: , onda de Raio de 25 em 2,5 m.

**Sinergias:**

- Persistência + torres.
- Catálise com armadilhas.

## Subclasses

### Artífice

Torres atiram mais rápido e duram mais.

- Estilo: Mais torres
- Elementos: Físico
- Atributos: +20% de duração; +10% de cadência
- Arma de assinatura: Torre de gelo
- Desbloqueio: livre
- Sinergia: Persistência.

### Alquimista

Venenos e explosões tóxicas.

- Estilo: Química
- Elementos: Veneno, Fogo
- Atributos: +25% de dano de Veneno; +30% de dano das reações
- Arma de assinatura: Caldeirão alquímico
- Desbloqueio: maestria 2 em Engenheiro
- Efeito: Ao abater: 10% de chance, explosão de Veneno de 14 em 2,2 m.
- Sinergia: Explosão tóxica.

### Mecânico Arcano

Máquinas de raio e arcano.

- Estilo: Energia
- Elementos: Raio, Arcano
- Atributos: +20% de dano de Raio; +15% de dano de Arcano
- Arma de assinatura: Totem de raio
- Desbloqueio: maestria 4 em Engenheiro
- Sinergia: Sobrecarga.

## Nota de equilíbrio

Torres com teto de 3 por arma. (vida relativa planejada: 1×).
