# 0021: Lacaios como um exército próprio, fora do EnemyManager, com regras em dados

| | |
|---|---|
| **Situação** | Aceita (técnica). O design da necromancia, dos 13 tipos de lacaio, dos fragmentos, dos restos, das regras, da Necrópole, dos inimigos novos e do Rei sem túmulo é `PROPOSTO_NAO_APROVADO` |
| **Data** | 04/12/2026 |

## Contexto

Até a 0.8, "invocação" era só uma forma de dano. A habilidade do Necromante e algumas armas criavam entidades temporárias em `SkillEntities`. Essas entidades não tinham vida, não eram atacadas, não morriam e não tinham papel. A 0.9-alpha pediu necromancia de verdade:
- lacaios variados, com vida e função;
- um recurso de almas;
- restos de inimigos;
- reanimação, sacrifício e explosão;
- ressurreição limitada, sem laço infinito;
- inimigos e um chefe que respondem ao exército.

Tudo isso com desempenho no navegador do celular, sem threads e **sem inchar o `EnemyManager`**, que já estava perto do limite de 20 métodos públicos do `gdlint`.

## Decisão

1. **Um exército próprio: `MinionArmy`.** É um nó filho do `SkillRuntime`, chamado "Lacaios", e guarda os lacaios num array de dicionários. Cada lacaio tem tipo, posição, vida, alvo, arma de origem e marcas de temporário ou permanente.
   - **Comportamentos em `MinionBehaviors`** (um `RefCounted`): corpo a corpo, atirador, conjurador, espectro, guardião, explosivo, lanterna, devorador e rastro. Ficam fora do exército para que cada arquivo caiba no limite de 1.000 linhas.
   - **Desenho em `MinionRenderer`:** um `MultiMesh` por forma (15 formas), como os inimigos. Nenhum nó por lacaio.
   - **Teto global de 36 lacaios** (`limite_total` nos dados). Com o teto cheio, uma invocação nova não acontece; nenhum lacaio existente é removido para abrir espaço.
2. **Tipos e economia em dados.** `data/invocacoes.json` guarda os 13 tipos (vida, dano, armadura, alvo, comportamento, limite, tempo para reerguer), os fragmentos de alma e os restos. O `ContentValidator` confere as referências: uma arma de lacaio sem tipo, um tipo inexistente ou uma regra desconhecida reprovam os dados.
3. **Quatro comportamentos de arma novos** em `data/armas.json`, ligados por `SkillRuntime` e `SkillEntities`:
   - `lacaio`: mantém N lacaios permanentes, sincronizados com o nível da arma;
   - `restos`: detona restos;
   - `reanimar`: ergue revenantes temporários a partir dos restos;
   - `sacrificio`: o lacaio mais ferido vira uma explosão.

   Uma habilidade de classe de comportamento `invocacao` com a chave `lacaio` passa a criar lacaios temporários de verdade.
4. **Regras em vez de números.** Um efeito novo, `{"tipo": "lacaios", "regra": ...}`, vale em relíquias, únicos, sinergias e subclasses. São 9 regras, aplicadas por `MinionArmy.set_rules()`, que o `RunExpansion` chama sempre que os efeitos mudam. Os únicos do equipamento persistente passaram a contribuir efeitos pela mesma via (`Equipment.equipped_effects`, `RunLoadout.equipment_effects`).
5. **Atributos novos na ficha:** `dano_lacaio`, `vida_lacaio`, `velocidade_lacaio` e `fragmentos`. Passivas, afixos e conjuntos os alteram como qualquer outro atributo.
6. **Segurança contra laço infinito:**
   - lacaios **nunca** deixam restos;
   - um revenante não gera revenante;
   - a explosão ao morrer não cria lacaio;
   - testes em `tests/suites/lacaios.gd` cobrem isso.
7. **O `EnemyManager` só ganhou o mínimo.** Três comportamentos de inimigo: `cacador`, `drenador` e `falange`. Também ganhou dados que o exército escreve e ele só lê: `decoys` (iscas) e `hunt_points` (onde estão os lacaios). O exército lê os inimigos pela interface pública que já existia (`indices_in_radius`, `damage`, `kind_of`). O único método público novo é `heal()`.
8. **Chefe:** um estado novo, `RITUAL`, no `BossController`. Ele entra no rodízio só dos chefes cujos dados pedem (`ATTACK_IDS["ritual"]`). A Sentinela do Eco continua com o rodízio original, e há um teste para isso.
9. **Save inalterado (versão 3).** O contador `lacaios`, as missões e conquistas novas e o desbloqueio da Necrópole usam as estruturas existentes do perfil. Não houve migração, porque o formato não mudou.

## Consequências

- **Desempenho medido** (simulação longa de 300 s, Godot headless):
  - Necromante na Necrópole: média de 2,55 ms por quadro, p95 de 6,85 ms, 445 nós;
  - sem classe: média de 2,09 a 2,47 ms e 345 nós (8 a mais que a 0.8: 6 MultiMesh de inimigos novos e 2 nós do exército; o desenho dos lacaios cria as formas só quando aparecem).
  - O exército não roda quando não há lacaios, restos nem fila.
- **A partida sem classe não mudou:** as simulações de equilíbrio deram os mesmos números da 0.8.
- **Custos que ficam:**
  - `MinionArmy` está com cerca de 930 linhas. Um comportamento novo deve ir para `MinionBehaviors` ou para uma classe auxiliar nova.
  - A colisão das lápides continua circular, embora o desenho seja uma placa.
  - O ganho de fragmentos pode estar generoso: 2 marés em 60 s no smoke do Necromante. Fica para balanceamento.
