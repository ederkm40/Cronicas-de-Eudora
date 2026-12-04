---
titulo: Classe: Assassino
resumo: Crítico, mobilidade e estados. Entra e sai do perigo e mata com golpes críticos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 32
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Sombra que caminha entre os ecos. Rápido, crítico e venenoso.

| Campo | Valor |
|---|---|
| Papel | Crítico, mobilidade e estados |
| Estilo | Entra e sai do perigo e mata com golpes críticos. |
| Elementos | Sombra, Veneno, Sangue |
| Atributos | +10% de velocidade; +8% de chance de crítico; -5% de vida máxima |
| Arma inicial | Adagas de arremesso |
| Armas afins | Adagas de arremesso, Lâminas gêmeas, Dardos de sombra, Leque de lâminas, Armadilha de espinhos, Poça venenosa, Foice sombria |
| Passiva | **Passo fantasma**: Esquivar solta uma nova de sombra. |
| Desbloqueio | 60 Ecos no menu |

## Mecânica da classe: Combo

Novidade da 0.6-alpha, publicada no jogo oficial.

Esquivas e abates enchem o Combo. Com ele cheio, a próxima esquiva vira um Golpe das sombras em volta do ponto de chegada.

- Recurso: **Combo** (máximo 8)
- Ganho: esquiva +2; abate +0,14
- Cheio, dispara na próxima esquiva; recarga mínima de 10 s entre usos
- Habilidade: **Golpe das sombras** — Nova (explosão ao redor) de Sombra — dano 60, raio (m) 3.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao esquivar: efeito por 0 s; escudo +0.

**Sinergias:**

- Críticos + Sangramento.
- Veneno + Fogo: Explosão tóxica.

## Subclasses

### Dançarino das Sombras

Cada esquiva corta tudo ao redor e acelera o próximo golpe.

- Estilo: Esquiva ofensiva
- Elementos: Sombra
- Atributos: +8% de chance de esquiva; +25% de dano de Sombra
- Arma de assinatura: Forma espectral
- Desbloqueio: livre
- Efeito: Ao esquivar: efeito por 0 s; escudo +0.
- Efeito: Ao esquivar, no máximo a cada 0,5 s: **Rastro de sombras** — Zona persistente de Sombra — dano 10, raio (m) 2, duração (s) 3.
- Efeito: Postura em movimento: +5% de chance de esquiva.
- Especialização ({PUBLICADO}, 0.6-alpha): **Dança das lâminas**. Cada esquiva deixa um rastro de sombras que fere; em movimento, esquiva melhor.
- Sinergia: Relíquias de esquiva.

### Venomista

Venenos mais fortes que se espalham pela horda.

- Estilo: Veneno acumulado
- Elementos: Veneno
- Atributos: +30% de dano de Veneno; +15% de duração
- Arma de assinatura: Poça venenosa
- Desbloqueio: maestria 2 em Assassino
- Efeito: Ao acertar: 15% de chance de aplicar Envenenado.
- Efeito: Envenenado 1,4× mais forte.
- Especialização ({PUBLICADO}, 0.6-alpha): **Nuvem tóxica**. O Golpe das sombras vira uma nuvem de veneno que fica no chão.
  - Habilidade: **Nuvem tóxica** — Zona persistente de Veneno — dano 20, raio (m) 3,2, duração (s) 6 — aplica Envenenado (100%).
- Sinergia: Explosão tóxica com fogo.

### Executor

Críticos devastadores contra alvos feridos.

- Estilo: Golpe final
- Elementos: Sangue
- Atributos: +8% de chance de crítico; +50% de dano crítico
- Arma de assinatura: Lâminas gêmeas
- Desbloqueio: maestria 4 em Assassino
- Efeito: Executa inimigos comuns abaixo de 15% de vida.
- Especialização ({PUBLICADO}, 0.6-alpha): **Sentença**. O golpe vira um corte em volta de dano enorme, que executa os feridos.
  - Habilidade: **Sentença** — Corte em arco de Físico — dano 120, alcance (m) 3,4, ângulo (graus) 360, golpes 1.
- Sinergia: Elites e chefes sofrem mais com críticos.

## Nota de equilíbrio

Depende da esquiva; o Passo fantasma recompensa usá-la. (vida relativa planejada: 0,95×).
