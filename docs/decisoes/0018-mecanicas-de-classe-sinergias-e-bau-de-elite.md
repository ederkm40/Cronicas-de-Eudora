# 0018: Habilidade de classe como "arma virtual", sinergias em dados e baú de elite

| | |
|---|---|
| **Situação** | Aceita (técnica). O design das mecânicas, sinergias, essências e números é `PROPOSTO_NAO_APROVADO` |
| **Data** | 03/12/2026 |

## Contexto

A 0.6-alpha precisava dar identidade às 12 classes e 36 subclasses. Até então, elas se distinguiam por atributos, uma passiva, a arma inicial e a arma de assinatura. Também era preciso criar sinergias de build e uma recompensa de elite com escolha real.

O caminho óbvio seria um script por habilidade, o que daria 48 scripts e 48 conjuntos de testes. A decisão 0016 já tinha deixado 14 comportamentos de arma (`SkillRuntime` + `SkillEntities`) e uma ficha por fontes (`StatSheet`). A interface mobile pede um dedo só, sem botões fixos a mais.

## Decisão

1. **A habilidade da classe é uma arma virtual.** Ela usa o mesmo formato de uma arma de `data/armas.json`: comportamento, elemento, base, crescimento e estado extra.
   - `WeaponStats.compute_from` calcula os números.
   - `SkillRuntime.set_ability` registra a habilidade fora da lista de armas. Ela não ocupa espaço, não dispara sozinha e não aparece nas ofertas.
   - `SkillRuntime.cast` a dispara sob demanda.
   - Os 14 comportamentos foram reaproveitados. Ganharam só o disparo sob demanda: invocação temporária, barreira instantânea e transformação iniciada.
2. **`ClassMechanics` (um nó por partida).**
   - Guarda o recurso da classe (`mecanica` em `data/classes.json`): máximo, ganho por fonte, disparo e recarga.
   - Fontes de ganho: abate, reação, esquiva, dano recebido, acerto, movendo, parado e tempo.
   - Cheio, o recurso dispara a habilidade sozinho, ou na próxima esquiva (`disparo: esquiva`). Assim a interface não ganha botão novo.
   - Recarga mínima de 10 s entre usos.
   - Posto da habilidade sobe nos níveis 1, 6, 12, 18 e 24.
3. **A especialização da subclasse é uma camada de dados** (`especializacao.mecanica`) sobre a da classe. As chaves de `ganho` e `habilidade` substituem as da classe; as demais chaves substituem as de mesmo nome.
4. **Efeitos com gatilho, sem código por efeito.**
   - Tipo `habilidade` com `gatilho`: `ao_abater`, `ao_reagir`, `ao_esquivar`, `ao_receber_dano` ou `habilidade_de_classe`. Aceita `chance` e `recarga` próprias.
   - Tipo `postura`: atributos parado ou em movimento.
   - Tipo `ganho_de_carga`.
   - Valem em subclasses, relíquias, essências e sinergias, porque todos passam pela lista de efeitos do `RunLoadout`.
5. **Sinergias em dados** (`data/builds.json`, `BuildSynergies`, `RunBuild`).
   - Requisitos possíveis: classe, subclasse, elementos, comportamentos, elementos distintos, evoluções, relíquias e essências.
   - Os atributos entram na ficha como a fonte `sinergias`.
   - A sinergia é reavaliada quando muda a arma, a subclasse, a relíquia ou a essência.
6. **Baú de elite.**
   - Só existe com classe. Todo elite abatido deixa um baú com três escolhas de natureza diferente:
     - uma essência do tipo do elite, ou o "Eco da elite" quando não há essência;
     - +1 nível numa arma que o jogador já tem;
     - um equipamento.
   - Raridade pelo risco: raro, ou épico com multiplicador de recompensa ≥ 1,3.
   - Para conter a inflação de poder, os baús do tempo passaram de 75 s para 120 s com classe.
7. **Partida sem classe intocada.** Sem classe, `ClassMechanics` fica inativo: não há recurso, medidor, sinergia, baú de elite nem resumo de build na pausa. Os ganchos devolvem cedo.
8. **Correção de cascata.** O `RunLoadout` agora tem a trava `_in_burst`: uma explosão "ao abater" não dispara outras explosões pelos abates que ela mesma causa. Antes, uma cadeia podia matar a horda inteira num quadro; isso foi visto na simulação da 0.6, com 48 mil abates em 10 min.

## Consequências

- 12 habilidades de classe e 36 especializações sem nenhum script novo por habilidade. Uma classe nova é só dados mais testes.
- O `ContentValidator` confere fontes de ganho, gatilhos e requisitos de sinergia. Um erro de digitação nos dados aparece no teste de catálogo.
- `EnemyManager` não foi alterado (limites do `gdlint` preservados).
- A habilidade usa o mesmo caminho de dano das armas. Por isso, aparece no `RunStats` com o id `hab:<classe>`, e os efeitos aparecem como `efeito:N`. O modo `classes` da simulação de equilíbrio separa o dano por fonte.
- Custo: a ficha é recalculada quando a postura muda (parado ↔ movendo). Isso só acontece em subclasses com postura, e só quando o estado de fato troca.
