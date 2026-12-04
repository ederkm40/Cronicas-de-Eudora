---
titulo: Classe: Necromante
resumo: Invocações e drenagem. Comanda mortos e drena vida.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 35
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Escuta os ecos dos que caíram e os traz de volta para lutar.

| Campo | Valor |
|---|---|
| Papel | Invocações e drenagem |
| Estilo | Comanda mortos e drena vida. |
| Elementos | Sombra, Sangue, Gelo |
| Atributos | +1 de invocações; +12% de dano de Sombra; +1% de roubo de vida |
| Arma inicial | Legião de ossos |
| Armas afins | Legião de ossos, Corrente de almas, Grimório das sombras, Ossos giratórios, Dardos de sombra, Nova de sangue, Cripta de ossos, Foice do ceifador, Ruptura de restos, Sino dos mortos, Adaga ritual, Foice sombria, Pedra tumular, Estandarte dos mortos, Lamento espectral |
| Passiva | **Colheita**: Abates têm 6% de chance de explodir em sombra. |
| Desbloqueio | 80 Ecos no menu |

## Mecânica da classe: Colheita de almas

Novidade da 0.6-alpha, publicada no jogo oficial.

Cada abate colhe uma alma. Com 12, o Necromante ergue um exército de mortos que luta por alguns segundos.

- Recurso: **Almas** (máximo 12)
- Ganho: abate +0,24
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Exército dos mortos** — Invocação de Sombra — dano 13, quantidade 3, duração (s) 10, intervalo (s) 0,8, velocidade 6,5.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Ao abater: 6% de chance, explosão de Sombra de 14 em 2 m.

**Sinergias:**

- Comando + invocações.
- Sangue + Sombra: Hemorragia.

## Subclasses

### Senhor dos Ossos

Mais esqueletos, mais fortes: um exército permanente.

- Estilo: Exército
- Elementos: Físico, Sombra
- Atributos: +2 de invocações
- Arma de assinatura: Cripta de ossos
- Desbloqueio: livre
- Efeito: Ao abater (5% de chance), no máximo a cada 1,5 s: **Esqueleto** — Invocação de Sombra — dano 11, quantidade 1, duração (s) 8, intervalo (s) 0,8, velocidade 6,5.
- Especialização ({PUBLICADO}, 0.6-alpha): **Legião**. O exército é maior e dura mais; abates às vezes erguem um esqueleto extra.
  - Habilidade: **Legião** — Invocação de Sombra — dano 13, quantidade 5, duração (s) 13, intervalo (s) 0,8, velocidade 6,5.
- Sinergia: Comando.

### Ceifador de Almas

Cada abate alimenta você.

- Estilo: Drenagem
- Elementos: Sombra, Sangue
- Atributos: +3% de roubo de vida; +20% de dano de Sombra; +30% de fragmentos de alma ganhos
- Arma de assinatura: Corrente de almas
- Desbloqueio: maestria 2 em Necromante
- Efeito: {"tipo": "a_cada_abates", "n": 15, "cura": 4}
- Efeito: Regra dos lacaios: a cada 350 de dano dos lacaios, 1 fragmento de alma.
- Especialização ({PUBLICADO}, 0.6-alpha): **Ceifa**. As almas viram uma corrente que salta pela horda e devolve vida ao Ceifador.
  - Habilidade: **Ceifa** — Cadeia de Sombra — dano 45, saltos 6, alcance (m) 8, cura (fração da vida) 12.
- Sinergia: Hemorragia.

### Lich

Sombra e gelo: o que congela, apodrece.

- Estilo: Frio da morte
- Elementos: Gelo, Sombra
- Atributos: +20% de dano de Gelo; +15% de dano de Sombra; +20 de escudo
- Arma de assinatura: Aura de gelo
- Desbloqueio: maestria 4 em Necromante
- Efeito: Ao acertar: 10% de chance de aplicar Amaldiçoado.
- Efeito: Junto com a habilidade da classe: **Filactério** — Barreira de Sombra — escudo 30, raio (m) 2, empurrão 2.
- Efeito: Regra dos lacaios: os lacaios causam dano de Gelo.
- Especialização ({PUBLICADO}, 0.6-alpha): **Filactério**. As almas explodem numa nova de gelo e sombra que congela; o Lich ganha escudo a cada uma.
  - Habilidade: **Nova da tumba** — Nova (explosão ao redor) de Gelo — dano 40, raio (m) 5 — aplica Resfriado (100%).
- Sinergia: Estilhaço.

## Nota de equilíbrio

Invocações com teto por arma (desempenho). (vida relativa planejada: 0,95×).
