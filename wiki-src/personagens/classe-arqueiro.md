---
titulo: Classe: Arqueiro
resumo: Distância e perfuração. Mantém distância e atravessa fileiras.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 33
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Batedor das fronteiras de Eudora. Preciso e veloz.

| Campo | Valor |
|---|---|
| Papel | Distância e perfuração |
| Estilo | Mantém distância e atravessa fileiras. |
| Elementos | Físico, Vento, Veneno |
| Atributos | +5% de chance de crítico; +1 de perfuração; +5% de velocidade; +10% de vida máxima |
| Arma inicial | Arco longo |
| Armas afins | Arco longo, Besta pesada, Arco venenoso, Leque de lâminas, Lobos espirituais, Torre balística, Aljava óssea |
| Passiva | **Olho de falcão**: +1 de perfuração em todas as armas de projétil. |
| Desbloqueio | livre desde o início |

## Mecânica da classe: Foco

Novidade da 0.6-alpha, publicada no jogo oficial.

Parado, o Arqueiro mira, e cada esquiva também conta: o Foco enche. Cheio, ele solta uma Saraivada de flechas perfurantes no inimigo mais próximo.

- Recurso: **Foco** (máximo 10)
- Ganho: por segundo parado +2; abate +0,1; esquiva +1
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Saraivada** — Projétil de Físico — dano 34, quantidade 7, espalhamento (graus) 60, perfuração 3, alcance (m) 13, velocidade 18.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao acertar: 8% de chance de aplicar Vulnerável.

**Sinergias:**

- Projéteis + Multiplicidade.
- Feras com Comando.

## Subclasses

### Patrulheiro

Atira em movimento e é mais rápido.

- Estilo: Mobilidade
- Elementos: Vento
- Atributos: +10% de velocidade; +12% de cadência
- Arma de assinatura: Leque de lâminas
- Desbloqueio: livre
- Efeito: Postura em movimento: +10% de cadência.
- Especialização ({PUBLICADO}, 0.6-alpha): **Tiro em movimento**. O Patrulheiro mira correndo: o Foco enche em movimento e a cadência sobe enquanto anda.
  - Ganho do recurso: por segundo parado +0; por segundo andando +1,6
- Sinergia: Vento + Queimadura: Incêndio.

### Atirador de Elite

Tiros pesados, críticos e com alcance maior.

- Estilo: Precisão
- Elementos: Físico
- Atributos: +10% de chance de crítico; +40% de dano crítico; +15% de dano de Físico
- Arma de assinatura: Besta pesada
- Desbloqueio: maestria 2 em Arqueiro
- Efeito: Postura parado: +15% de chance de crítico; +30% de dano crítico.
- Especialização ({PUBLICADO}, 0.6-alpha): **Tiro certeiro**. Parado, crítico muito maior. A Saraivada vira três tiros pesados que atravessam tudo.
  - Habilidade: **Tiro certeiro** — Projétil de Físico — dano 95, quantidade 3, espalhamento (graus) 14, perfuração 10, alcance (m) 16, velocidade 24.
- Sinergia: Estilhaço em alvos congelados.

### Mestre das Feras

Lobos espirituais lutam ao seu lado.

- Estilo: Matilha
- Elementos: Físico, Sangue
- Atributos: +1 de invocações; +10% de dano de Físico
- Arma de assinatura: Lobos espirituais
- Desbloqueio: maestria 4 em Arqueiro
- Efeito: Ao abater (4% de chance), no máximo a cada 2 s: **Lobo errante** — Invocação de Físico — dano 14, quantidade 1, duração (s) 8, intervalo (s) 0,7, velocidade 7.
- Especialização ({PUBLICADO}, 0.6-alpha): **Matilha**. O Foco chama uma matilha de lobos espirituais; abates às vezes chamam mais um.
  - Habilidade: **Matilha** — Invocação de Físico — dano 16, quantidade 3, duração (s) 12, intervalo (s) 0,7, velocidade 7.
  - Ganho do recurso: abate +0,21
- Sinergia: Comando aumenta a matilha.

## Nota de equilíbrio

Perfuração grátis; limite de projéteis por arma evita excesso. (vida relativa planejada: 1,05×).
