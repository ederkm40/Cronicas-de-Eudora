---
titulo: Chefes por bioma
resumo: As 5 variantes do chefe, uma por bioma.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 20
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Cada bioma troca o chefe do fim da partida por uma variante: o mesmo controlador modular (`BossController`), com outro nome, cor, vida, ordem de ataques, resistências e vulnerabilidades. Abaixo de 50% de vida, todos entram na fase 2 (mais rápidos). Teste: `test_todos_os_biomas_montam_a_partida`.

| Chefe | Bioma | Vida | Ataques (ordem) | Resistências | Vulnerabilidades |
|---|---|---|---|---|---|
| Sentinela do Eco | planicie | 1× | Investida → Erupção → Rajada → Prisão | — | — |
| Matriarca do lodo | brejo | 1,05× | Erupção → Rajada → Prisão → Erupção → Investida | Veneno +60% | Fogo +30% |
| Rei da geada | picos | 1,1× | Prisão → Rajada → Investida → Prisão | Gelo +70% | Fogo +40% |
| Colosso de magma | caldeira | 1,2× | Erupção → Investida → Erupção → Rajada | Fogo +70% | Água +40%, Gelo +20% |
| Guardião partido | santuario | 1,3× | Rajada → Prisão → Investida → Erupção → Rajada | Sombra +50% | Luz +40% |
