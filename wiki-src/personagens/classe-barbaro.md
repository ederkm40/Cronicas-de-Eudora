---
titulo: Classe: Bárbaro
resumo: Fúria e área bruta. Golpes enormes e transformação.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 39
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Filho das tempestades do norte. Força bruta sem freio.

| Campo | Valor |
|---|---|
| Papel | Fúria e área bruta |
| Estilo | Golpes enormes e transformação. |
| Elementos | Físico, Sangue, Terra |
| Atributos | +20% de vida máxima; +8% de dano; -4% de velocidade |
| Arma inicial | Machado de guerra |
| Armas afins | Machado de guerra, Martelo sísmico, Fúria berserker, Forma bestial, Garras ferais, Nova de sangue |
| Passiva | **Sangue quente**: +8% de dano e +20% de vida, mas 4% mais lento. |
| Desbloqueio | 70 Ecos no menu |

## Mecânica da classe: Sede de sangue

Novidade da 0.6-alpha, {TESTADO} e só na prévia do Pull Request.

Abates e golpes recebidos enchem a Sede. Cheia, o Bárbaro entra em Fúria: mais dano e menos dano recebido, ferindo em volta.

- Recurso: **Sede** (máximo 20)
- Ganho: abate +0,21; dano recebido (por ponto) +0,3
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Fúria** — Transformação de Físico — duração (s) 6, bônus de dano 0,4, bônus de velocidade 0,1, redução de dano 0,2, dano 22, raio (m) 2,6.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Com vida abaixo de 40%: +20% de dano.

**Sinergias:**

- Roubo de vida sustenta a fúria.

## Subclasses

### Furioso

Golpes mais rápidos e roubo de vida.

- Estilo: Frenesi
- Elementos: Sangue
- Atributos: +15% de cadência; +3% de roubo de vida
- Arma de assinatura: Nova de sangue
- Desbloqueio: livre
- Efeito: Com vida abaixo de 50%: +20% de dano.
- Especialização ({TESTADO}, 0.6-alpha): **Fúria sem fim**. A Fúria dura mais, e golpes recebidos enchem a Sede mais rápido.
  - Habilidade: **Fúria sem fim** — Transformação de Físico — duração (s) 9, bônus de dano 0,45, bônus de velocidade 0,15, redução de dano 0,2, dano 24, raio (m) 2,8.
  - Ganho do recurso: dano recebido (por ponto) +0,5
- Sinergia: Sede de sangue.

### Feral

Garras e transformação bestial.

- Estilo: Fera
- Elementos: Físico, Sangue
- Atributos: +6% de chance de crítico; +8% de velocidade
- Arma de assinatura: Forma bestial
- Desbloqueio: maestria 2 em Bárbaro
- Efeito: Ao acertar: 8% de chance de aplicar Sangramento.
- Especialização ({TESTADO}, 0.6-alpha): **Garras**. A Sede vira uma sequência de três cortes em volta.
  - Habilidade: **Garras** — Corte em arco de Físico — dano 40, alcance (m) 3, ângulo (graus) 360, golpes 3.
- Sinergia: Hemorragia.

### Colosso

Golpes pesados que abalam e atordoam.

- Estilo: Terremoto
- Elementos: Terra
- Atributos: +20% de área; +25% de dano de Terra; +10% de vida máxima
- Arma de assinatura: Pilar de terra
- Desbloqueio: maestria 4 em Bárbaro
- Efeito: Ao acertar: 5% de chance de aplicar Atordoado.
- Especialização ({TESTADO}, 0.6-alpha): **Terremoto**. A Sede vira um impacto enorme de terra no meio da horda.
  - Habilidade: **Terremoto** — Impacto avisado de Terra — dano 130, raio (m) 4,6, quantidade 1, atraso (s) 0,6, alcance (m) 7.
- Sinergia: Lama com água.

## Nota de equilíbrio

Lento; precisa de área para limpar. (vida relativa planejada: 1,2×).
