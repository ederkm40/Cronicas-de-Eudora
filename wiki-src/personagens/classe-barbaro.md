---
titulo: Classe: Bárbaro
resumo: Fúria e área bruta. Golpes enormes e transformação.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 39
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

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
- Sinergia: Sede de sangue.

### Feral

Garras e transformação bestial.

- Estilo: Fera
- Elementos: Físico, Sangue
- Atributos: +6% de chance de crítico; +8% de velocidade
- Arma de assinatura: Forma bestial
- Desbloqueio: maestria 2 em Bárbaro
- Efeito: Ao acertar: 8% de chance de aplicar Sangramento.
- Sinergia: Hemorragia.

### Colosso

Golpes pesados que abalam e atordoam.

- Estilo: Terremoto
- Elementos: Terra
- Atributos: +20% de área; +25% de dano de Terra; +10% de vida máxima
- Arma de assinatura: Pilar de terra
- Desbloqueio: maestria 4 em Bárbaro
- Efeito: Ao acertar: 5% de chance de aplicar Atordoado.
- Sinergia: Lama com água.

## Nota de equilíbrio

Lento; precisa de área para limpar. (vida relativa planejada: 1,2×).
