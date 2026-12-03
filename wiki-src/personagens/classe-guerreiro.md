---
titulo: Classe: Guerreiro
resumo: Corpo a corpo resistente. Fica no meio da horda e corta em arco.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 34
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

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
- Sinergia: Roubo de vida sustenta a fúria.

### Guardião

Armadura e espinhos: quem toca, sangra.

- Estilo: Muralha viva
- Elementos: Terra
- Atributos: +3 de armadura; +0,4 de espinhos (dano); +8% de redução de dano
- Arma de assinatura: Muralha de pedra
- Desbloqueio: maestria 2 em Guerreiro
- Sinergia: Égide e escudos orbitais.

### Cavaleiro Rúnico

Golpes físicos ganham marcas arcanas.

- Estilo: Lâmina encantada
- Elementos: Arcano, Físico
- Atributos: +25% de dano de Arcano
- Arma de assinatura: Lança rúnica
- Desbloqueio: maestria 4 em Guerreiro
- Efeito: Ao acertar: 12% de chance de aplicar Marca arcana.
- Sinergia: Sobrecarga com armas de Raio.

## Nota de equilíbrio

Precisa chegar perto; armadura compensa o contato. (vida relativa planejada: 1,15×).
