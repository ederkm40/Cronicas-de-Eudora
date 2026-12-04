---
titulo: Classe: Cavaleiro
resumo: Investidas e lança. Avança pela horda com lança e escudos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 40
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Cavaleiro errante das estradas do Eco.

| Campo | Valor |
|---|---|
| Papel | Investidas e lança |
| Estilo | Avança pela horda com lança e escudos. |
| Elementos | Físico, Sombra, Fogo |
| Atributos | +1 de armadura; +6% de velocidade; +10% de vida máxima |
| Arma inicial | Lança rúnica |
| Armas afins | Lança rúnica, Escudos orbitais, Espada rúnica, Dragonete, Forma dragontina, Corrente de almas, Lamento espectral |
| Passiva | **Galope**: +6% de velocidade e +1 de armadura. |
| Desbloqueio | 90 Ecos no menu |

## Mecânica da classe: Ímpeto

Novidade da 0.6-alpha, publicada no jogo oficial.

Andar acumula Ímpeto. Cheio, a próxima esquiva vira uma Investida que derruba tudo no ponto de chegada.

- Recurso: **Ímpeto** (máximo 10)
- Ganho: por segundo andando +1; abate +0,07
- Cheio, dispara na próxima esquiva; recarga mínima de 10 s entre usos
- Habilidade: **Investida** — Nova (explosão ao redor) de Físico — dano 80, raio (m) 3,2.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao receber dano: , onda de Físico de 20 em 2,2 m.

**Sinergias:**

- Escudos orbitais protegem a investida.

## Subclasses

### Cavaleiro de Guerra

Escudos orbitais e armadura.

- Estilo: Linha de frente
- Elementos: Físico
- Atributos: +2 de armadura; +20% de dano de Físico
- Arma de assinatura: Escudos orbitais
- Desbloqueio: livre
- Especialização ({PUBLICADO}, 0.6-alpha): **Muro de escudos**. A Investida termina com um escudo que empurra a horda.
  - Habilidade: **Muro de escudos** — Barreira de Físico — escudo 45, raio (m) 3,4, dano 50, empurrão 10.
- Sinergia: Couraça.

### Cavaleiro Espectral

Lâminas fantasmas que amaldiçoam.

- Estilo: Assombração
- Elementos: Sombra
- Atributos: +25% de dano de Sombra; +5% de chance de esquiva
- Arma de assinatura: Forma espectral
- Desbloqueio: maestria 2 em Cavaleiro
- Efeito: Ao acertar: 10% de chance de aplicar Amaldiçoado.
- Efeito: Ao receber dano, no máximo a cada 4 s: **Onda espectral** — Nova (explosão ao redor) de Sombra — dano 24, raio (m) 3.
- Especialização ({PUBLICADO}, 0.6-alpha): **Carga espectral**. A Investida é de sombra e maior; golpes recebidos soltam uma onda espectral.
  - Habilidade: **Carga espectral** — Nova (explosão ao redor) de Sombra — dano 60, raio (m) 4,2.
- Sinergia: Eclipse.

### Cavaleiro Dragontino

Um dragonete o acompanha e cospe fogo.

- Estilo: Dragão
- Elementos: Fogo
- Atributos: +25% de dano de Fogo; +1 de invocações
- Arma de assinatura: Dragonete
- Desbloqueio: maestria 4 em Cavaleiro
- Especialização ({PUBLICADO}, 0.6-alpha): **Ninhada**. O Ímpeto chama dragonetes de fogo que lutam ao lado do Cavaleiro.
  - Habilidade: **Ninhada** — Invocação de Fogo — dano 18, quantidade 2, duração (s) 12, intervalo (s) 0,7, velocidade 7 — aplica Queimadura (50%).
- Sinergia: Incêndio.

## Nota de equilíbrio

Equilibrado. (vida relativa planejada: 1,1×).
