---
titulo: Classe: Monge
resumo: Corpo a corpo veloz. Golpes rápidos e ondas de chi.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 38
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Andarilho dos mosteiros suspensos. Disciplina e velocidade.

| Campo | Valor |
|---|---|
| Papel | Corpo a corpo veloz |
| Estilo | Golpes rápidos e ondas de chi. |
| Elementos | Vento, Água, Luz |
| Atributos | +12% de velocidade; +5% de chance de esquiva; +5% de cadência |
| Arma inicial | Punhos elementais |
| Armas afins | Punhos elementais, Pulso do chi, Maré crescente, Redemoinho, Leque de lâminas, Jato de água |
| Passiva | **Fluxo**: +5% de chance de evitar golpes. |
| Desbloqueio | 70 Ecos no menu |

**Efeitos da classe:**

- Ao esquivar: efeito por 0 s; escudo +0.

**Sinergias:**

- Esquiva + relíquias de esquiva.

## Subclasses

### Punho Elemental

Socos que aplicam estados de todos os elementos do Monge.

- Estilo: Golpes elementais
- Elementos: Vento, Água
- Atributos: +20% de potência dos estados; +20% de dano de Vento
- Arma de assinatura: Jato de água
- Desbloqueio: livre
- Efeito: Ao acertar: 10% de chance de aplicar Encharcado.
- Sinergia: Eletrocução com aliados de raio.

### Mestre do Chi

Ondas de chi maiores e regeneração.

- Estilo: Ondas
- Elementos: Vento
- Atributos: +15% de área; +0,6 de regeneração (vida/s)
- Arma de assinatura: Pulso do chi
- Desbloqueio: maestria 2 em Monge
- Sinergia: Amplitude.

### Andarilho Espiritual

Esquivas recarregam mais rápido e deixam luz.

- Estilo: Esquiva
- Elementos: Luz, Vento
- Atributos: +8% de chance de esquiva; +15% de dano de Luz
- Arma de assinatura: Espírito de luz
- Desbloqueio: maestria 4 em Monge
- Efeito: Ao esquivar: efeito por 0 s; escudo +0.
- Sinergia: Reflexos.

## Nota de equilíbrio

Mobilidade compensa o alcance curto. (vida relativa planejada: 0,95×).
