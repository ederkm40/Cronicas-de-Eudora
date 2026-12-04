---
titulo: Equipamento persistente
resumo: Itens que ficam no perfil: raridades, afixos, conjuntos e únicos.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 30
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

O equipamento fica no **perfil**, separado do inventário da partida. Itens achados em baús e no chefe entram no inventário ao fim da partida (até 60 itens). Na tela **Equipamento** do menu, toque para equipar; itens não equipados podem ser **reciclados** em Ecos. O que está equipado soma na ficha da próxima partida com classe. Testes: `test_equipamento_gerado_tem_afixos`, `test_conjunto_da_bonus_por_pecas`, `test_inventario_equipar_e_reciclar`, `test_equipamento_entra_na_ficha_da_partida`.

## Raridades

| Raridade | Afixos | Peso | Poder |
|---|---|---|---|
| Comum | 0 | 60 | 1× |
| Incomum | 1 | 25 | 1,15× |
| Raro | 2 | 10 | 1,3× |
| Épico | 3 | 4 | 1,5× |
| Lendário | 4 | 1 | 1,75× |

## Espaços

| Espaço | Atributo base |
|---|---|
| Arma | +6% de dano |
| Armadura | +2 de armadura |
| Elmo | +5% de vida máxima |
| Amuleto | +5% de potência dos estados |
| Anel | +3% de chance de crítico |

## Afixos

| Afixo | Atributo | Valor por item comum |
|---|---|---|
| feroz | dano | 0,04 |
| veloz | cadência | 0,03 |
| robusto | vida máxima | 0,05 |
| blindado | armadura | 2 |
| afortunado | sorte | 0,06 |
| vampirico | roubo de vida | 0,01 |
| vasto | área | 0,04 |
| agil | velocidade | 0,03 |
| preciso | chance de crítico | 0,03 |
| letal | dano crítico | 0,08 |
| sabio | experiência | 0,04 |
| regenerador | regeneração (vida/s) | 0,25 |
| estavel | redução de dano | 0,02 |
| evasivo | chance de esquiva | 0,01 |
| de_fisico | dano de Físico | 0,06 |
| de_fogo | dano de Fogo | 0,06 |
| de_agua | dano de Água | 0,06 |
| de_gelo | dano de Gelo | 0,06 |
| de_terra | dano de Terra | 0,06 |
| de_vento | dano de Vento | 0,06 |
| de_raio | dano de Raio | 0,06 |
| de_luz | dano de Luz | 0,06 |
| de_sombra | dano de Sombra | 0,06 |
| de_veneno | dano de Veneno | 0,06 |
| de_sangue | dano de Sangue | 0,06 |
| de_arcano | dano de Arcano | 0,06 |
| de_comando | dano dos lacaios | 0,06 |
| osseo | vida dos lacaios | 0,1 |

## Conjuntos

| Conjunto | Bônus |
|---|---|
| Conjunto da Vigília | 2 peças: +4 de armadura; 3 peças: +30 de escudo; +5% de redução de dano |
| Conjunto das Cinzas | 2 peças: +15% de dano de Fogo; 3 peças: +25% de potência dos estados |
| Conjunto do Vendaval | 2 peças: +8% de velocidade; 3 peças: +15% de cadência; +5% de chance de esquiva |
| Conjunto da Lua Rubra | 2 peças: +2% de roubo de vida; 3 peças: +20% de dano de Sangue; +6% de chance de crítico |
| Conjunto do Ossário ({TESTADO}, 0.9-alpha, só na prévia) | 2 peças: +15% de dano dos lacaios; 3 peças: +25% de vida dos lacaios; +10% de velocidade dos lacaios |

## Únicos

| Item | Espaço | Atributos | Conjunto | Descrição |
|---|---|---|---|---|
| Lâmina do Primeiro Eco | arma | +15% de dano; +8% de cadência | — | Uma arma que ressoa com cada abate. |
| Cetro das Cinzas | arma | +20% de dano de Fogo | cinzas | Fogo que não se apaga. |
| Couraça da Vigília | armadura | +6 de armadura; +10% de vida máxima | vigilia | Feita para quem nunca recua. |
| Manto do Vendaval | armadura | +10% de velocidade; +4% de chance de esquiva | vendaval | Leve como o vento. |
| Elmo da Vigília | elmo | +12% de vida máxima; +2 de armadura | vigilia | Vigia o horizonte. |
| Coroa de Brasas | elmo | +12% de dano de Fogo; +6% de área | cinzas | Pensamentos em chamas. |
| Amuleto da Lua Rubra | amuleto | +2% de roubo de vida; +12% de dano de Sangue | lua_rubra | Pulsa com sangue. |
| Anel do Vendaval | anel | +8% de cadência | vendaval | Gira sem parar. |
| Anel da Lua Rubra | anel | +6% de chance de crítico; +20% de dano crítico | lua_rubra | Corta fundo. |
| Brasão da Vigília | amuleto | +20 de escudo | vigilia | Proteção antiga. |
| Amuleto das Cinzas | amuleto | +12% de potência dos estados | cinzas | Calor guardado. |
| Cajado do Ossário ({TESTADO}, 0.9-alpha, só na prévia) | arma | +20% de dano dos lacaios; +1 de invocações | ossario | Os ossos obedecem a quem o segura. |
| Mortalha do Ossário ({TESTADO}, 0.9-alpha, só na prévia) | armadura | +30% de vida dos lacaios; +4% de redução de dano | ossario | Regra: um Guardião tumular de pé reduz 10% do dano que você recebe. |
| Coroa sem Rei ({TESTADO}, 0.9-alpha, só na prévia) | elmo | +25% de fragmentos de alma ganhos | ossario | Regra: abates às vezes erguem um revenante (5%). |
| Anel do Sacrifício ({TESTADO}, 0.9-alpha, só na prévia) | anel | +12% de dano de Sangue | — | Regra: lacaios explodem em sangue ao cair. |
