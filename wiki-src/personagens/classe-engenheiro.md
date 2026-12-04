---
titulo: Classe: Engenheiro
resumo: Torres e construções. Espalha torres e armadilhas e controla o terreno.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 37
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Artesão das máquinas de Eco. Constrói onde passa.

| Campo | Valor |
|---|---|
| Papel | Torres e construções |
| Estilo | Espalha torres e armadilhas e controla o terreno. |
| Elementos | Fogo, Raio, Veneno |
| Atributos | +15% de duração; +5% de área; +10% de dano de Raio; +10% de vida máxima; +2 de armadura |
| Arma inicial | Torre balística |
| Armas afins | Torre balística, Totem de raio, Caldeirão alquímico, Torre de gelo, Mina de fogo, Runa explosiva, Autômato de cobre |
| Passiva | **Engenhosidade**: +15% de duração de torres, zonas e armadilhas. |
| Desbloqueio | 80 Ecos no menu |

## Mecânica da classe: Sucata

Novidade da 0.6-alpha, publicada no jogo oficial.

Abates e golpes recebidos deixam sucata. Com 12 peças, o Engenheiro monta uma torre de emergência a seu lado e se cobre com placas de sucata (escudo).

- Recurso: **Sucata** (máximo 12)
- Ganho: abate +0,21; dano recebido (por ponto) +0,5
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Torre de emergência** — Torre / totem de Físico — dano 18, quantidade 2, duração (s) 12, cadência 0,5, alcance (m) 8.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao receber dano: , onda de Raio de 25 em 2,5 m.
- Junto com a habilidade da classe: **Placas de sucata** — Barreira de Físico — escudo 30, raio (m) 2,5, empurrão 5.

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
- Especialização ({PUBLICADO}, 0.6-alpha): **Criotorre**. A torre atira gelo e dura mais.
  - Habilidade: **Criotorre** — Torre / totem de Gelo — dano 13, quantidade 2, duração (s) 16, cadência 0,5, alcance (m) 8 — aplica Resfriado (50%).
- Sinergia: Persistência.

### Alquimista

Venenos e explosões tóxicas.

- Estilo: Química
- Elementos: Veneno, Fogo
- Atributos: +25% de dano de Veneno; +30% de dano das reações
- Arma de assinatura: Caldeirão alquímico
- Desbloqueio: maestria 2 em Engenheiro
- Efeito: Ao abater: 10% de chance, explosão de Veneno de 14 em 2,2 m.
- Efeito: Ao causar uma reação (20% de chance), no máximo a cada 1 s: **Nuvem alquímica** — Zona persistente de Veneno — dano 8, raio (m) 2,2, duração (s) 3, alcance (m) 6.
- Especialização ({PUBLICADO}, 0.6-alpha): **Campo minado**. A sucata vira minas de veneno; reações espalham nuvens tóxicas.
  - Habilidade: **Campo minado** — Armadilha de Veneno — dano 40, raio (m) 2,4, quantidade 6, duração (s) 14 — aplica Envenenado (100%).
- Sinergia: Explosão tóxica.

### Mecânico Arcano

Máquinas de raio e arcano.

- Estilo: Energia
- Elementos: Raio, Arcano
- Atributos: +20% de dano de Raio; +15% de dano de Arcano
- Arma de assinatura: Totem de raio
- Desbloqueio: maestria 4 em Engenheiro
- Especialização ({PUBLICADO}, 0.6-alpha): **Bobina de Tesla**. A torre lança raios que saltam entre os inimigos.
  - Habilidade: **Bobina de Tesla** — Torre / totem de Raio — dano 18, quantidade 2, duração (s) 12, cadência 0,6, alcance (m) 9 — aplica Eletrizado (50%).
- Sinergia: Sobrecarga.

## Nota de equilíbrio

Torres com teto de 3 por arma. (vida relativa planejada: 1,1×).
