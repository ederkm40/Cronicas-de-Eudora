---
titulo: Classe: Clérigo
resumo: Sustentação e dano sagrado. Sobrevive por desgaste e cura com a luz.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 31
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Guardião da chama clara do Eco. Cura, protege e pune quem se aproxima.

| Campo | Valor |
|---|---|
| Papel | Sustentação e dano sagrado |
| Estilo | Sobrevive por desgaste e cura com a luz. |
| Elementos | Luz, Água |
| Atributos | +0,8 de regeneração (vida/s); +12% de dano de Luz; +10 de escudo |
| Arma inicial | Aura sagrada |
| Armas afins | Aura sagrada, Raio de luz, Julgamento, Égide sagrada, Espírito de luz, Maré crescente, Lanterna de almas |
| Passiva | **Graça**: Recupera 3 de vida a cada 25 abates. |
| Desbloqueio | livre desde o início |

## Mecânica da classe: Fé

Novidade da 0.6-alpha, publicada no jogo oficial.

Abates e golpes recebidos enchem a Fé. Cheia, ela vira uma Bênção: escudo, cura e um pulso de luz que afasta a horda.

- Recurso: **Fé** (máximo 24)
- Ganho: abate +0,21; dano recebido (por ponto) +0,25
- Cheio, dispara sozinha; recarga mínima de 10 s entre usos
- Habilidade: **Bênção** — Barreira de Luz — escudo 30, raio (m) 3,5, dano 35, empurrão 7, cura (fração da vida) 15.
- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida
- Abater um elite enche metade do recurso

**Efeitos da classe:**

- {"tipo": "a_cada_abates", "n": 25, "cura": 3}

**Sinergias:**

- Luz + Sombra: Eclipse.
- Escudo e regeneração com relíquias defensivas.

## Subclasses

### Sacerdote da Luz

A luz cura mais e o escudo se recompõe mais forte.

- Estilo: Cura e escudo
- Elementos: Luz
- Atributos: +1 de regeneração (vida/s); +25 de escudo
- Arma de assinatura: Espírito de luz
- Desbloqueio: livre
- Efeito: Ao receber dano: , onda de Luz de 20 em 2,6 m.
- Efeito: Junto com a habilidade da classe: **Círculo sagrado** — Zona persistente de Luz — dano 12, raio (m) 3, duração (s) 6.
- Especialização ({PUBLICADO}, 0.6-alpha): **Santuário**. A Bênção cura o dobro e deixa um círculo sagrado que fere quem entra.
  - Habilidade: **Bênção maior** — Barreira de Luz — escudo 45, raio (m) 3,5, dano 18, empurrão 7, cura (fração da vida) 32.
- Sinergia: Égide sagrada.

### Exorcista

Golpes de luz amaldiçoam menos e punem mais.

- Estilo: Purificação ofensiva
- Elementos: Luz, Sombra
- Atributos: +30% de dano de Luz; +25% de dano das reações
- Arma de assinatura: Julgamento
- Desbloqueio: maestria 2 em Clérigo
- Efeito: Ao acertar: 12% de chance de aplicar Vulnerável.
- Especialização ({PUBLICADO}, 0.6-alpha): **Exorcismo**. A Fé enche também com reações e vira três feixes de luz que atravessam a horda.
  - Habilidade: **Exorcismo** — Feixe de Luz — dano 60, quantidade 3, alcance (m) 11, largura (m) 1,2.
  - Ganho do recurso: reação elemental +0,9
- Sinergia: Eclipse com armas de Sombra.

### Oráculo

Vê o caminho das recompensas: mais sorte e mais experiência.

- Estilo: Sorte e visão
- Elementos: Luz, Arcano
- Atributos: +30% de sorte; +15% de experiência; +5% de chance de crítico
- Arma de assinatura: Feixe arcano
- Desbloqueio: maestria 4 em Clérigo
- Efeito: Postura parado: +10% de chance de crítico; +10% de experiência.
- Especialização ({PUBLICADO}, 0.6-alpha): **Presságio**. Parado, o Oráculo enxerga mais longe: crítico e experiência maiores. A Bênção vira raios de destino.
  - Habilidade: **Presságio** — Impacto avisado de Arcano — dano 45, raio (m) 2,2, quantidade 4, atraso (s) 0,5, alcance (m) 10.
  - Ganho do recurso: por segundo parado +1
- Sinergia: Baús melhores com sorte.

## Nota de equilíbrio

Dano menor; o ganho está em sobreviver ao chefe. (vida relativa planejada: 1×).
