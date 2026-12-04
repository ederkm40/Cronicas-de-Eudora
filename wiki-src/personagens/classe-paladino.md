---
titulo: Classe: Paladino
resumo: Tanque sagrado. Protege e pune com luz e escudo.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 36
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Juramentado da Vigília. Combina armadura pesada com fé.

| Campo | Valor |
|---|---|
| Papel | Tanque sagrado |
| Estilo | Protege e pune com luz e escudo. |
| Elementos | Luz, Físico |
| Atributos | +2 de armadura; +20 de escudo; +10% de dano de Luz |
| Arma inicial | Raio de luz |
| Armas afins | Raio de luz, Égide sagrada, Aura sagrada, Julgamento, Espada rúnica, Martelo sísmico, Estandarte dos mortos |
| Passiva | **Juramento**: Ao receber dano, solta luz ao redor (recarga de 3 s). |
| Desbloqueio | 90 Ecos no menu |

## Mecânica da classe: Juramento

Novidade da 0.6-alpha, publicada no jogo oficial.

Golpes recebidos e abates fortalecem o Juramento. Cumprido, o chão sob o Paladino vira Consagração, que fere a horda.

- Recurso: **Juramento** (máximo 24)
- Ganho: dano recebido (por ponto) +0,4; abate +0,14
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Consagração** — Zona persistente de Luz — dano 14, raio (m) 3,4, duração (s) 6.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao receber dano: , onda de Luz de 14 em 2,4 m.

**Sinergias:**

- Escudo + espinhos.
- Eclipse.

## Subclasses

### Inquisidor

Luz que expõe e queima os amaldiçoados.

- Estilo: Punição
- Elementos: Luz, Fogo
- Atributos: +25% de dano de Luz; +10% de dano de Fogo
- Arma de assinatura: Julgamento
- Desbloqueio: livre
- Efeito: Ao acertar: 10% de chance de aplicar Vulnerável.
- Especialização ({PUBLICADO}, 0.6-alpha): **Julgamento**. O Juramento vira colunas de fogo sagrado sobre os inimigos.
  - Habilidade: **Julgamento** — Impacto avisado de Fogo — dano 48, raio (m) 2,2, quantidade 4, atraso (s) 0,5, alcance (m) 9 — aplica Queimadura (60%).
- Sinergia: Eclipse.

### Bastião Sagrado

Escudo enorme e redução de dano.

- Estilo: Fortaleza
- Elementos: Luz, Terra
- Atributos: +40 de escudo; +10% de redução de dano
- Arma de assinatura: Muralha de pedra
- Desbloqueio: maestria 2 em Paladino
- Especialização ({PUBLICADO}, 0.6-alpha): **Bastião**. O Juramento vira um escudo enorme que repele a horda.
  - Habilidade: **Bastião** — Barreira de Luz — escudo 75, raio (m) 3,4, dano 25, empurrão 10.
  - Ganho do recurso: dano recebido (por ponto) +0,6
- Sinergia: Égide.

### Cruzado

Ataca com lâmina e luz, ganhando vida a cada abate.

- Estilo: Avanço
- Elementos: Físico, Luz
- Atributos: +12% de dano; +6% de velocidade
- Arma de assinatura: Espada rúnica
- Desbloqueio: maestria 4 em Paladino
- Efeito: {"tipo": "a_cada_abates", "n": 20, "cura": 5}
- Especialização ({PUBLICADO}, 0.6-alpha): **Carga do cruzado**. Com o Juramento cumprido, a próxima esquiva vira uma carga que fere tudo no ponto de chegada.
  - Habilidade: **Carga do cruzado** — Nova (explosão ao redor) de Luz — dano 80, raio (m) 3,2.
- Sinergia: Espinhos.

## Nota de equilíbrio

Defesa alta; dano apoiado em luz. (vida relativa planejada: 1,15×).
