---
titulo: Classe: Druida
resumo: Natureza e formas. Controla o terreno e invoca a natureza.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 41
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Guardião dos bosques que ainda ecoam vida.

| Campo | Valor |
|---|---|
| Papel | Natureza e formas |
| Estilo | Controla o terreno e invoca a natureza. |
| Elementos | Terra, Água, Vento, Veneno |
| Atributos | +0,4 de regeneração (vida/s); +8% de área; +10% de dano de Terra |
| Arma inicial | Enxame de vespas |
| Armas afins | Enxame de vespas, Redemoinho, Pilar de terra, Poça venenosa, Forma bestial, Maré crescente, Jaula do carniçal |
| Passiva | **Raízes**: Regenera 0,4 de vida por segundo. |
| Desbloqueio | 70 Ecos no menu |

## Mecânica da classe: Ciclo natural

Novidade da 0.6-alpha, publicada no jogo oficial.

O tempo e os abates fazem o Ciclo girar. Completo, a terra se abre sob o inimigo mais próximo e fere por alguns segundos.

- Recurso: **Ciclo** (máximo 18)
- Ganho: abate +0,17; por segundo +0,35
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Fúria da terra** — Zona persistente de Terra — dano 11, raio (m) 3,4, duração (s) 6, alcance (m) 9.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- {"tipo": "a_cada_abates", "n": 40, "cura": 6}

**Sinergias:**

- Lama (Terra + Água).
- Tempestade de areia.

## Subclasses

### Guardião da Natureza

A natureza protege: regeneração e espinhos.

- Estilo: Raízes e defesa
- Elementos: Terra
- Atributos: +0,8 de regeneração (vida/s); +0,3 de espinhos (dano)
- Arma de assinatura: Pilar de terra
- Desbloqueio: livre
- Especialização ({PUBLICADO}, 0.6-alpha): **Casca de árvore**. O Ciclo vira uma casca que absorve dano e cura.
  - Habilidade: **Casca de árvore** — Barreira de Terra — escudo 50, raio (m) 3, dano 20, empurrão 6, cura (fração da vida) 20.
- Sinergia: Égide.

### Metamorfo

Transformações mais longas e fortes.

- Estilo: Formas
- Elementos: Físico, Sangue
- Atributos: +25% de duração; +10% de dano
- Arma de assinatura: Forma bestial
- Desbloqueio: maestria 2 em Druida
- Especialização ({PUBLICADO}, 0.6-alpha): **Forma do urso**. O Ciclo transforma o Metamorfo num urso: dano, velocidade e proteção por 8 s.
  - Habilidade: **Forma do urso** — Transformação de Físico — duração (s) 8, bônus de dano 0,4, bônus de velocidade 0,15, redução de dano 0,2, dano 20, raio (m) 2,6.
- Sinergia: Vigor.

### Xamã Primal

Vento e água em tempestade.

- Estilo: Tempestade
- Elementos: Vento, Água, Raio
- Atributos: +20% de dano de Vento; +20% de dano de Água
- Arma de assinatura: Redemoinho
- Desbloqueio: maestria 4 em Druida
- Efeito: Ao acertar: 10% de chance de aplicar Encharcado.
- Efeito: Ao causar uma reação (25% de chance), no máximo a cada 0,8 s: **Rajada** — Nova (explosão ao redor) de Vento — dano 20, raio (m) 2,4.
- Especialização ({PUBLICADO}, 0.6-alpha): **Olho do furacão**. O Ciclo vira um furacão que puxa a horda; reações soltam rajadas de vento.
  - Habilidade: **Olho do furacão** — Zona persistente de Vento — dano 12, raio (m) 4,2, duração (s) 6, alcance (m) 9.
- Sinergia: Eletrocução.

## Nota de equilíbrio

Controle de grupo forte. (vida relativa planejada: 1×).
