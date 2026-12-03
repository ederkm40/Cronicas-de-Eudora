# 0016: Motor elemental em arrays, ficha de atributos por fontes e a expansão presa num só nó

| | |
|---|---|
| **Situação** | Aceita (técnica) |
| **Data** | 03/12/2026 |

## Contexto

A expansão traz estados elementais em centenas de inimigos ao mesmo tempo, reações entre estados, atributos vindos de muitas fontes (classe, subclasse, personagem, passivas, relíquias, equipamento, maldições) e dezenas de armas. O `EnemyManager` já tinha 18 dos 20 métodos públicos permitidos (decisão 0013), e o `main.gd` não podia crescer sem controle.

## Decisão

1. **`EnemyStatus`**: estados em arrays compactos (`acúmulos` e `tempo` por inimigo × estado), como os estados da 0.4 (decisão 0012). Sem objetos por inimigo. O `EnemyManager` só chama `apply`, `tick`, `speed_factor`, `damage_taken` e afins.
2. **`ElementalCombat`**: um ponto de entrada (`strike`) para o dano elemental. Ele aplica a resistência e a vulnerabilidade, confere as reações (multiplicar, aplicar, explodir, espalhar, detonar), aplica o estado e o salto do Eletrizado. O dano final passa pelo mesmo `_hurt` de sempre.
3. **`StatSheet`**: atributos somados por **fontes nomeadas** (`classe`, `subclasse`, `personagem`, `passivas`, `reliquias`, `equipamento`, `modificadores`...). Trocar uma fonte recalcula a ficha; uma fonte igual à anterior não dispara nada, o que evita laços de recálculo.
4. **`SkillRuntime` + `SkillEntities`**: 14 comportamentos de arma. Os golpes instantâneos (aura, nova, corte, feixe, cadeia) não criam nós; projéteis, órbitas, zonas, invocações, torres e armadilhas usam um único MultiMesh de esferas (até 600).
5. **`RunExpansion`**: um nó filho da partida liga tudo (classe e subclasse em `RunLoadout`, armas de dados, baús, bioma, obstáculos, dificuldade, maldições, cosmético e fim de partida). O `main.gd` ganhou só ganchos de uma linha (montar, pintar o chão, sincronizar armas, abate, fenda, chefe e fim).
6. **Painéis de escolha nunca se sobrepõem.** O level-up vem antes do baú; o baú espera, e a partida só continua quando os dois foram resolvidos. O teste `test_bau_e_level_up_juntos_um_de_cada_vez` cobre isso.

## Consequências

- `EnemyManager` continua dentro dos limites do `gdlint`; os sistemas novos são classes próprias com testes próprios.
- Na simulação de 300 s com classe, o custo por quadro ficou igual ou menor que o da partida original no mesmo computador (relatório da versão).
- O chefe de bioma muda o dicionário estático de `EnemyTypes.info(CHEFE)` a cada partida. Toda partida nova reaplica o bioma, inclusive a planície.
