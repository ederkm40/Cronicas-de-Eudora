---
titulo: Classe: Assassino
resumo: Crítico, mobilidade e estados. Entra e sai do perigo e mata com golpes críticos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 32
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Sombra que caminha entre os ecos. Rápido, crítico e venenoso.

| Campo | Valor |
|---|---|
| Papel | Crítico, mobilidade e estados |
| Estilo | Entra e sai do perigo e mata com golpes críticos. |
| Elementos | Sombra, Veneno, Sangue |
| Atributos | +10% de velocidade; +8% de chance de crítico; -5% de vida máxima |
| Arma inicial | Adagas de arremesso |
| Armas afins | Adagas de arremesso, Lâminas gêmeas, Dardos de sombra, Leque de lâminas, Armadilha de espinhos, Poça venenosa |
| Passiva | **Passo fantasma**: Esquivar solta uma nova de sombra. |
| Desbloqueio | 60 Ecos no menu |

**Efeitos da classe:**

- Ao esquivar: efeito por 0 s; escudo +0.

**Sinergias:**

- Críticos + Sangramento.
- Veneno + Fogo: Explosão tóxica.

## Subclasses

### Dançarino das Sombras

Cada esquiva corta tudo ao redor e acelera o próximo golpe.

- Estilo: Esquiva ofensiva
- Elementos: Sombra
- Atributos: +8% de chance de esquiva; +25% de dano de Sombra
- Arma de assinatura: Forma espectral
- Desbloqueio: livre
- Efeito: Ao esquivar: efeito por 0 s; escudo +0.
- Sinergia: Relíquias de esquiva.

### Venomista

Venenos mais fortes que se espalham pela horda.

- Estilo: Veneno acumulado
- Elementos: Veneno
- Atributos: +30% de dano de Veneno; +15% de duração
- Arma de assinatura: Poça venenosa
- Desbloqueio: maestria 2 em Assassino
- Efeito: Ao acertar: 15% de chance de aplicar Envenenado.
- Efeito: Envenenado 1,4× mais forte.
- Sinergia: Explosão tóxica com fogo.

### Executor

Críticos devastadores contra alvos feridos.

- Estilo: Golpe final
- Elementos: Sangue
- Atributos: +8% de chance de crítico; +50% de dano crítico
- Arma de assinatura: Lâminas gêmeas
- Desbloqueio: maestria 4 em Assassino
- Efeito: Executa inimigos comuns abaixo de 15% de vida.
- Sinergia: Elites e chefes sofrem mais com críticos.

## Nota de equilíbrio

Depende da esquiva; o Passo fantasma recompensa usá-la. (vida relativa planejada: 0,95×).
