---
titulo: Classe: Druida
resumo: Natureza e formas. Controla o terreno e invoca a natureza.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 41
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Guardião dos bosques que ainda ecoam vida.

| Campo | Valor |
|---|---|
| Papel | Natureza e formas |
| Estilo | Controla o terreno e invoca a natureza. |
| Elementos | Terra, Água, Vento, Veneno |
| Atributos | +0,4 de regeneração (vida/s); +8% de área; +10% de dano de Terra |
| Arma inicial | Enxame de vespas |
| Armas afins | Enxame de vespas, Redemoinho, Pilar de terra, Poça venenosa, Forma bestial, Maré crescente |
| Passiva | **Raízes**: Regenera 0,4 de vida por segundo. |
| Desbloqueio | 70 Ecos no menu |

**Efeitos da classe:**

- {"tipo": "a_cada_abates", "n": 40, "cura": 6}

**Sinergias:**

- Lama (Terra + Água).
- Tempestade de areia.

## Subclasses

### Guardião da Natureza

A natureza protege: regeneração e espinhos.

- Estilo: Raízes e defesa
- Elementos: Terra
- Atributos: +0,8 de regeneração (vida/s); +0,3 de espinhos (dano)
- Arma de assinatura: Pilar de terra
- Desbloqueio: livre
- Sinergia: Égide.

### Metamorfo

Transformações mais longas e fortes.

- Estilo: Formas
- Elementos: Físico, Sangue
- Atributos: +25% de duração; +10% de dano
- Arma de assinatura: Forma bestial
- Desbloqueio: maestria 2 em Druida
- Sinergia: Vigor.

### Xamã Primal

Vento e água em tempestade.

- Estilo: Tempestade
- Elementos: Vento, Água, Raio
- Atributos: +20% de dano de Vento; +20% de dano de Água
- Arma de assinatura: Redemoinho
- Desbloqueio: maestria 4 em Druida
- Efeito: Ao acertar: 10% de chance de aplicar Encharcado.
- Sinergia: Eletrocução.

## Nota de equilíbrio

Controle de grupo forte. (vida relativa planejada: 1×).
