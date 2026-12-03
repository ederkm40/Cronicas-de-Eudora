---
titulo: Classe: Necromante
resumo: Invocações e drenagem. Comanda mortos e drena vida.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 35
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Escuta os ecos dos que caíram e os traz de volta para lutar.

| Campo | Valor |
|---|---|
| Papel | Invocações e drenagem |
| Estilo | Comanda mortos e drena vida. |
| Elementos | Sombra, Sangue, Gelo |
| Atributos | +1 de invocações; +12% de dano de Sombra; +1% de roubo de vida |
| Arma inicial | Legião de ossos |
| Armas afins | Legião de ossos, Corrente de almas, Grimório das sombras, Ossos giratórios, Dardos de sombra, Nova de sangue |
| Passiva | **Colheita**: Abates têm 6% de chance de explodir em sombra. |
| Desbloqueio | 80 Ecos no menu |

**Efeitos da classe:**

- Ao abater: 6% de chance, explosão de Sombra de 14 em 2 m.

**Sinergias:**

- Comando + invocações.
- Sangue + Sombra: Hemorragia.

## Subclasses

### Senhor dos Ossos

Mais esqueletos, mais fortes.

- Estilo: Exército
- Elementos: Físico, Sombra
- Atributos: +2 de invocações
- Arma de assinatura: Ossos giratórios
- Desbloqueio: livre
- Sinergia: Comando.

### Ceifador de Almas

Cada abate alimenta você.

- Estilo: Drenagem
- Elementos: Sombra, Sangue
- Atributos: +3% de roubo de vida; +20% de dano de Sombra
- Arma de assinatura: Corrente de almas
- Desbloqueio: maestria 2 em Necromante
- Efeito: {"tipo": "a_cada_abates", "n": 15, "cura": 4}
- Sinergia: Hemorragia.

### Lich

Sombra e gelo: o que congela, apodrece.

- Estilo: Frio da morte
- Elementos: Gelo, Sombra
- Atributos: +20% de dano de Gelo; +15% de dano de Sombra; +20 de escudo
- Arma de assinatura: Aura de gelo
- Desbloqueio: maestria 4 em Necromante
- Efeito: Ao acertar: 10% de chance de aplicar Amaldiçoado.
- Sinergia: Estilhaço.

## Nota de equilíbrio

Invocações com teto por arma (desempenho). (vida relativa planejada: 0,95×).
