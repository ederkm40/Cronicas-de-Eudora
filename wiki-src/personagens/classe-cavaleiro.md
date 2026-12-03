---
titulo: Classe: Cavaleiro
resumo: Investidas e lança. Avança pela horda com lança e escudos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 40
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Cavaleiro errante das estradas do Eco.

| Campo | Valor |
|---|---|
| Papel | Investidas e lança |
| Estilo | Avança pela horda com lança e escudos. |
| Elementos | Físico, Sombra, Fogo |
| Atributos | +1 de armadura; +6% de velocidade; +10% de vida máxima |
| Arma inicial | Lança rúnica |
| Armas afins | Lança rúnica, Escudos orbitais, Espada rúnica, Dragonete, Forma dragontina, Corrente de almas |
| Passiva | **Galope**: +6% de velocidade e +1 de armadura. |
| Desbloqueio | 90 Ecos no menu |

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
- Sinergia: Couraça.

### Cavaleiro Espectral

Lâminas fantasmas que amaldiçoam.

- Estilo: Assombração
- Elementos: Sombra
- Atributos: +25% de dano de Sombra; +5% de chance de esquiva
- Arma de assinatura: Forma espectral
- Desbloqueio: maestria 2 em Cavaleiro
- Efeito: Ao acertar: 10% de chance de aplicar Amaldiçoado.
- Sinergia: Eclipse.

### Cavaleiro Dragontino

Um dragonete o acompanha e cospe fogo.

- Estilo: Dragão
- Elementos: Fogo
- Atributos: +25% de dano de Fogo; +1 de invocações
- Arma de assinatura: Dragonete
- Desbloqueio: maestria 4 em Cavaleiro
- Sinergia: Incêndio.

## Nota de equilíbrio

Equilibrado. (vida relativa planejada: 1,1×).
