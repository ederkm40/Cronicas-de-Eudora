---
titulo: Classe: Arqueiro
resumo: Distância e perfuração. Mantém distância e atravessa fileiras.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 33
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Batedor das fronteiras de Eudora. Preciso e veloz.

| Campo | Valor |
|---|---|
| Papel | Distância e perfuração |
| Estilo | Mantém distância e atravessa fileiras. |
| Elementos | Físico, Vento, Veneno |
| Atributos | +5% de chance de crítico; +1 de perfuração; +5% de velocidade |
| Arma inicial | Arco longo |
| Armas afins | Arco longo, Besta pesada, Arco venenoso, Leque de lâminas, Lobos espirituais, Torre balística |
| Passiva | **Olho de falcão**: +1 de perfuração em todas as armas de projétil. |
| Desbloqueio | livre desde o início |

**Efeitos da classe:**

- Ao acertar: 8% de chance de aplicar Vulnerável.

**Sinergias:**

- Projéteis + Multiplicidade.
- Feras com Comando.

## Subclasses

### Patrulheiro

Atira em movimento e é mais rápido.

- Estilo: Mobilidade
- Elementos: Vento
- Atributos: +10% de velocidade; +12% de cadência
- Arma de assinatura: Leque de lâminas
- Desbloqueio: livre
- Sinergia: Vento + Queimadura: Incêndio.

### Atirador de Elite

Tiros pesados, críticos e com alcance maior.

- Estilo: Precisão
- Elementos: Físico
- Atributos: +10% de chance de crítico; +40% de dano crítico; +15% de dano de Físico
- Arma de assinatura: Besta pesada
- Desbloqueio: maestria 2 em Arqueiro
- Sinergia: Estilhaço em alvos congelados.

### Mestre das Feras

Lobos espirituais lutam ao seu lado.

- Estilo: Matilha
- Elementos: Físico, Sangue
- Atributos: +1 de invocações; +10% de dano de Físico
- Arma de assinatura: Lobos espirituais
- Desbloqueio: maestria 4 em Arqueiro
- Sinergia: Comando aumenta a matilha.

## Nota de equilíbrio

Perfuração grátis; limite de projéteis por arma evita excesso. (vida relativa planejada: 0,95×).
