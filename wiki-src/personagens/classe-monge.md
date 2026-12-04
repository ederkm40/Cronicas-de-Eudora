---
titulo: Classe: Monge
resumo: Corpo a corpo veloz. Golpes rápidos e ondas de chi.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 38
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Andarilho dos mosteiros suspensos. Disciplina e velocidade.

| Campo | Valor |
|---|---|
| Papel | Corpo a corpo veloz |
| Estilo | Golpes rápidos e ondas de chi. |
| Elementos | Vento, Água, Luz |
| Atributos | +12% de velocidade; +5% de chance de esquiva; +5% de cadência |
| Arma inicial | Punhos elementais |
| Armas afins | Punhos elementais, Pulso do chi, Maré crescente, Redemoinho, Leque de lâminas, Jato de água |
| Passiva | **Fluxo**: +5% de chance de evitar golpes. |
| Desbloqueio | 70 Ecos no menu |

## Mecânica da classe: Chi

Novidade da 0.6-alpha, publicada no jogo oficial.

Esquivas e o movimento acumulam Chi. Cheio, a próxima esquiva termina numa Rajada de golpes em volta.

- Recurso: **Chi** (máximo 8)
- Ganho: esquiva +2; por segundo andando +0,5
- Cheio, dispara na próxima esquiva; recarga mínima de 10 s entre usos
- Habilidade: **Rajada de golpes** — Nova (explosão ao redor) de Vento — dano 80, raio (m) 3,6.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao esquivar: efeito por 0 s; escudo +0.

**Sinergias:**

- Esquiva + relíquias de esquiva.

## Subclasses

### Punho Elemental

Socos que aplicam estados de todos os elementos do Monge.

- Estilo: Golpes elementais
- Elementos: Vento, Água
- Atributos: +20% de potência dos estados; +20% de dano de Vento
- Arma de assinatura: Jato de água
- Desbloqueio: livre
- Efeito: Ao acertar: 10% de chance de aplicar Encharcado.
- Especialização ({PUBLICADO}, 0.6-alpha): **Punho da maré**. A Rajada encharca os alvos, preparando eletrocuções e congelamentos.
  - Habilidade: **Punho da maré** — Nova (explosão ao redor) de Água — dano 46, raio (m) 4 — aplica Encharcado (100%).
- Sinergia: Eletrocução com aliados de raio.

### Mestre do Chi

Ondas de chi maiores e regeneração.

- Estilo: Ondas
- Elementos: Vento
- Atributos: +15% de área; +0,6 de regeneração (vida/s)
- Arma de assinatura: Pulso do chi
- Desbloqueio: maestria 2 em Monge
- Especialização ({PUBLICADO}, 0.6-alpha): **Equilíbrio interior**. O Chi se solta sozinho: escudo, cura e um empurrão de vento.
  - Habilidade: **Equilíbrio interior** — Barreira de Vento — escudo 40, raio (m) 3,6, dano 30, empurrão 9, cura (fração da vida) 18.
  - Ganho do recurso: por segundo +0,4
- Sinergia: Amplitude.

### Andarilho Espiritual

Esquivas recarregam mais rápido e deixam luz.

- Estilo: Esquiva
- Elementos: Luz, Vento
- Atributos: +8% de chance de esquiva; +15% de dano de Luz
- Arma de assinatura: Espírito de luz
- Desbloqueio: maestria 4 em Monge
- Efeito: Ao esquivar: efeito por 0 s; escudo +0.
- Efeito: Ao esquivar, no máximo a cada 0,4 s: **Pulso espiritual** — Nova (explosão ao redor) de Luz — dano 22, raio (m) 2,6.
- Efeito: Postura em movimento: +4% de chance de esquiva.
- Especialização ({PUBLICADO}, 0.6-alpha): **Passo espiritual**. Cada esquiva solta um pulso de luz; em movimento, o Andarilho esquiva melhor.
- Sinergia: Reflexos.

## Nota de equilíbrio

Mobilidade compensa o alcance curto. (vida relativa planejada: 0,95×).
