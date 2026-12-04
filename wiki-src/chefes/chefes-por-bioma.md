---
titulo: Chefes por bioma
resumo: As 5 variantes do chefe, uma por bioma.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 20
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Cada bioma troca o chefe do fim da partida por uma variante: o mesmo controlador modular (`BossController`), com outro nome, cor, vida, ordem de ataques, resistências e vulnerabilidades. Abaixo de 50% de vida, todos entram na fase 2 (mais rápidos). Teste: `test_todos_os_biomas_montam_a_partida`.

**3ª fase ({TESTADO}, 0.8-alpha, só na prévia):** os chefes regionais (todos menos a Sentinela do Eco) entram numa 3ª fase com 25% de vida: avisos ainda mais curtos, reforços e a **Onda de choque** no rodízio (o chefe brilha e um anel se espalha pelo chão; quem está na borda quando ela passa leva dano, e a esquiva atravessa a onda). Teste: `tests/suites/regioes_e_desafios.gd`.

| Chefe | Bioma | Vida | Ataques (ordem) | Fases | Resistências | Vulnerabilidades |
|---|---|---|---|---|---|---|
| Sentinela do Eco | planicie | 1× | Investida → Erupção → Rajada → Prisão | 1: +100% da vida, tempo ×1; 2: +50% da vida, tempo ×0,75 | — | — |
| Matriarca do lodo | brejo | 1,05× | Erupção → Rajada → Prisão → Erupção → Investida | 1: +100% da vida, tempo ×1; 2: +50% da vida, tempo ×0,75; 3: +25% da vida, tempo ×0,65, + Onda de choque, 4 reforços | Veneno +60% | Fogo +30% |
| Rei da geada | picos | 1,1× | Prisão → Rajada → Investida → Prisão | 1: +100% da vida, tempo ×1; 2: +50% da vida, tempo ×0,75; 3: +25% da vida, tempo ×0,65, + Onda de choque, 4 reforços | Gelo +70% | Fogo +40% |
| Colosso de magma | caldeira | 1,2× | Erupção → Investida → Erupção → Rajada | 1: +100% da vida, tempo ×1; 2: +50% da vida, tempo ×0,75; 3: +25% da vida, tempo ×0,65, + Onda de choque, 4 reforços | Fogo +70% | Água +40%, Gelo +20% |
| Guardião partido | santuario | 1,3× | Rajada → Prisão → Investida → Erupção → Rajada | 1: +100% da vida, tempo ×1; 2: +50% da vida, tempo ×0,75; 3: +25% da vida, tempo ×0,65, + Onda de choque, 4 reforços | Sombra +50% | Luz +40% |
