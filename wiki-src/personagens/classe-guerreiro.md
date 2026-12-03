---
titulo: Classe: Guerreiro
resumo: Corpo a corpo resistente. Fica no meio da horda e corta em arco.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 34
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Veterano das muralhas do Eco. Resistente e constante.

| Campo | Valor |
|---|---|
| Papel | Corpo a corpo resistente |
| Estilo | Fica no meio da horda e corta em arco. |
| Elementos | Físico, Terra |
| Atributos | +15% de vida máxima; +2 de armadura; +10% de dano de Físico |
| Arma inicial | Espada rúnica |
| Armas afins | Espada rúnica, Machado de guerra, Martelo sísmico, Escudos orbitais, Muralha de pedra, Pilar de terra |
| Passiva | **Couraça de batalha**: +2 de armadura e +15% de vida. |
| Desbloqueio | livre desde o início |

## Mecânica da classe: Fúria de batalha

Novidade da 0.6-alpha, {TESTADO} e só na prévia do Pull Request.

Golpes dados, golpes recebidos e abates enchem a Fúria. Cheia, o Guerreiro gira a arma num Golpe giratório.

- Recurso: **Fúria** (máximo 20)
- Ganho: acerto +0,03; dano recebido (por ponto) +0,3; abate +0,17
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Golpe giratório** — Corte em arco de Físico — dano 58, alcance (m) 3,2, ângulo (graus) 360, golpes 2.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- Com vida abaixo de 30%: +15% de dano.

**Sinergias:**

- Terra reduz a armadura dos inimigos (Abalado).

## Subclasses

### Berserker

Quanto menos vida, mais dano.

- Estilo: Fúria com pouca vida
- Elementos: Físico, Sangue
- Atributos: +15% de dano; +2% de roubo de vida
- Arma de assinatura: Fúria berserker
- Desbloqueio: livre
- Efeito: Com vida abaixo de 40%: +35% de dano.
- Especialização ({TESTADO}, 0.6-alpha): **Frenesi**. A Fúria vira um frenesi de 6 s: muito mais dano e velocidade, ferindo tudo em volta.
  - Habilidade: **Frenesi** — Transformação de Físico — duração (s) 6, bônus de dano 0,5, bônus de velocidade 0,2, redução de dano 0,1, dano 20, raio (m) 2,6.
- Sinergia: Roubo de vida sustenta a fúria.

### Guardião

Armadura e espinhos: quem toca, sangra.

- Estilo: Muralha viva
- Elementos: Terra
- Atributos: +3 de armadura; +0,4 de espinhos (dano); +8% de redução de dano
- Arma de assinatura: Muralha de pedra
- Desbloqueio: maestria 2 em Guerreiro
- Especialização ({TESTADO}, 0.6-alpha): **Muralha**. A Fúria vira uma barreira de pedra que absorve dano e empurra a horda para longe.
  - Habilidade: **Muralha** — Barreira de Terra — escudo 60, raio (m) 3,2, dano 30, empurrão 10.
  - Ganho do recurso: dano recebido (por ponto) +0,5
- Sinergia: Égide e escudos orbitais.

### Cavaleiro Rúnico

Golpes físicos ganham marcas arcanas.

- Estilo: Lâmina encantada
- Elementos: Arcano, Físico
- Atributos: +25% de dano de Arcano
- Arma de assinatura: Lança rúnica
- Desbloqueio: maestria 4 em Guerreiro
- Efeito: Ao acertar: 12% de chance de aplicar Marca arcana.
- Especialização ({TESTADO}, 0.6-alpha): **Runa explosiva**. O giro marca os alvos com runas arcanas que detonam com os golpes seguintes.
  - Habilidade: **Runa explosiva** — Nova (explosão ao redor) de Arcano — dano 48, raio (m) 3,8 — aplica Marca arcana (100%).
- Sinergia: Sobrecarga com armas de Raio.

## Nota de equilíbrio

Precisa chegar perto; armadura compensa o contato. (vida relativa planejada: 1,15×).
