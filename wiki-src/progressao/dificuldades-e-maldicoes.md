---
titulo: Dificuldades e maldições
resumo: 3 dificuldades e 8 maldições que mudam a partida.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 44
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Escolhidas no menu (**Missões**). A dificuldade Lenda pede uma vitória. Maldições somam riscos e aumentam a recompensa em Ecos. Teste: `test_dificuldade_e_maldicoes`.

| Dificuldade | Vida dos inimigos | Dano dos inimigos | Quantidade | Recompensa | Descrição |
|---|---|---|---|---|---|
| Aprendiz | 0,75× | 0,7× | 0,85× | 0,8× | Inimigos mais fracos. |
| Viajante | 1× | 1× | 1× | 1× | A experiência padrão. |
| Lenda | 1,5× | 1,4× | 1,2× | 1,6× | Para quem venceu o chefe. |

| Maldição | Efeito | Recompensa extra |
|---|---|---|
| Horda | +25% de inimigos. | +15% |
| Fúria | Inimigos 20% mais rápidos. | +15% |
| Fragilidade | -25% de vida máxima. | +20% |
| Couraça inimiga | Inimigos com +40% de vida. | +20% |
| Cegueira | -30% no raio do ímã. | +10% |
| Escassez | Menos baús. | +15% |
| Elites | O dobro de elites. | +20% |
| Golpes duros | Inimigos causam +30% de dano. | +20% |
