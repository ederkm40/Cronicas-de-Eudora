---
titulo: Lacaios
resumo: 13 tipos de lacaio com vida e função, fragmentos de alma e restos.
estado: TESTADO
versao: 0.9-alpha
ordem: 45
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.9-alpha**, implementada e coberta por testes automáticos, mas **só na prévia** (não publicada). Design `PROPOSTO_NAO_APROVADO`; valores provisórios.

Na 0.9-alpha, as invocações ganharam corpo: cada **lacaio** tem vida, armadura, alvo preferido e um comportamento próprio, e é desenhado com uma silhueta própria (`MinionArmy`, `MinionBehaviors` e `MinionRenderer`, dados em `data/invocacoes.json`). As armas de comportamento **Lacaios** mantêm um número fixo de lacaios **permanentes**; habilidades e efeitos criam lacaios **temporários**. Um lacaio permanente que cai entra numa fila e **volta sozinho** depois de alguns segundos, ou na hora, gastando fragmentos de alma. Há um teto total de **36 lacaios** (desempenho e leitura da tela). Testes: `tests/suites/lacaios.gd`, `necropole.gd`, `matriz_de_classes.gd`.

## Tipos de lacaio

| Lacaio | Papel | Comportamento | Alvo | Vida | Dano | Armadura | Volta em | Notas |
|---|---|---|---|---|---|---|---|---|
| Guerreiro esqueleto | linha de frente | corpo a corpo: cerca o alvo e golpeia | o mais próximo | 1× | 1× | 10% | 6 s | — |
| Arqueiro esqueleto | atirador | atirador: fica perto do jogador e dispara virotes | o mais distante ao alcance (atiradores primeiro) | 0,6× | 0,9× | 0% | 7 s | — |
| Mago espectral | dano em área | conjurador: explosão avisada no grupo mais denso | onde há mais inimigos | 0,55× | 1,6× | 0% | 8 s | — |
| Espectro | caçador gélido | espectro: atravessa a horda sem ser tocado | o mais perto do jogador | 0,7× | 0,7× | 0% | 7 s | intocável, aplica Resfriado |
| Guardião tumular | tanque e proteção | guardião: fica entre o jogador e a ameaça, atrai e empurra em área | o mais perto do jogador | 4,5× | 1,3× | 40% | 12 s | no máximo 2 |
| Estandarte ósseo | suporte | estandarte: não ataca; fortalece e cura os lacaios por perto | o mais próximo | 1,4× | 0× | 20% | 10 s | no máximo 1 |
| Carniçal | devorador | devorador: come restos para se curar e crescer | o mais próximo | 1,3× | 1,1× | 10% | 8 s | — |
| Carcaça volátil | explosivo | explosivo: corre até o grupo e explode; volta depois | onde há mais inimigos | 0,8× | 3,2× | 0% | 5 s | — |
| Ceifador | campeão | ceifador: arco largo de foice; abates dão fragmentos extras | o de mais vida (elites) | 3× | 2,6× | 25% | 14 s | no máximo 1 |
| Lanterna de almas | gerador de recurso | lanterna: não luta; gera fragmentos e cura o jogador | o mais próximo | 1× | 0× | 0% | 10 s | no máximo 2, intocável |
| Revenante | inimigo reanimado | corpo a corpo: cerca o alvo e golpeia | o mais próximo | 1,2× | 1,2× | 10% | — | só temporário |
| Lobo espiritual | companheiro veloz | corpo a corpo: cerca o alvo e golpeia | o mais perto do jogador | 1,1× | 1× | 5% | 6 s | aplica Sangramento |
| Autômato de cobre | construção protetora | atirador: fica perto do jogador e dispara virotes | o mais próximo | 2,6× | 1,1× | 35% | 10 s | no máximo 2 |

Vida e dano são multiplicadores sobre a vida e o dano da arma que chama o lacaio. Inimigos que encostam num lacaio o ferem com metade do seu dano de contato (no máximo 4 por lacaio); o **Caçador de ossos** fere 4× mais.

## Fragmentos de alma

Recurso da partida, separado das **Almas** da classe Necromante. Para que serve:

- **Reerguer** um lacaio caído na hora: custa 2 fragmentos.
- **Sacrifício** sem lacaio: a Adaga ritual gasta fragmentos para uma explosão menor.
- **Maré de almas**: ao chegar a 30 fragmentos, os lacaios ganham +50% de dano, mais cadência e velocidade por 6 s, e recuperam 50% da vida.

Ganho: 0,06 por abate, 0,35 por abate de um lacaio, 4 por elite e 10 por chefe (só quando a build tem lacaios ou restos). A Lanterna de almas e o Ceifador geram fragmentos extras.

## Restos

Com lacaios ou armas de restos na build, cada inimigo derrotado deixa **restos** no chão por 9 s (no máximo 24), com a cor e o tamanho de quem era. Eles servem para **detonar** (Ruptura de restos), **reanimar** como revenantes temporários (Sino dos mortos) e alimentar o Carniçal. **Regra de segurança:** lacaios nunca deixam restos, então não há laço infinito de reanimação.

## Regras que mudam o exército

Relíquias, sinergias, únicos e subclasses podem trazer **regras** (efeito `lacaios`):

- `elemento`: os lacaios causam dano de X (X depende da fonte). Fontes: Cinza de pira, Lich.
- `explodir_ao_morrer`: cada lacaio que cai explode (X, X de dano em X m) (X depende da fonte). Fontes: Cinza de pira, Anel do Sacrifício.
- `poucos_e_fortes`: só X dos lacaios permanentes, cada um com +X de vida e dano (X depende da fonte). Fontes: Coroa do lich.
- `almas_por_dano`: a cada X de dano dos lacaios, 1 fragmento de alma (X depende da fonte). Fontes: Relicário das almas, sinergia Ceifador de almas, Ceifador de Almas.
- `raio_salta`: golpes dos lacaios têm X de chance de soltar um raio que salta X vezes (X depende da fonte). Fontes: Bobina de cobre, sinergia Necromante elemental.
- `rastro_venenoso`: os lacaios deixam um rastro que envenena a cada X s (X depende da fonte). Fontes: Frasco de peste.
- `guarda_compartilhada`: com um Guardião tumular de pé, você recebe X menos dano (X depende da fonte). Fontes: Elo tumular, Mortalha do Ossário.
- `maldicao_fortalece`: os lacaios causam +X de dano em amaldiçoados (X depende da fonte). Fontes: Sigilo da maldição, sinergia Mestre das maldições.
- `restos_reerguem`: cada abate tem X de chance de erguer um revenante por X s (X depende da fonte). Fontes: Sino rachado, Lanterna do coveiro, sinergia Cortejo fúnebre, Coroa sem Rei.

## Inimigos da 0.9 e o exército

- **Caçador de ossos**: corre atrás do lacaio mais próximo (até 12 m) e o fere 4× mais.
- **Drenador de almas**: para a 2–3 m do jogador e drena 4 de vida por segundo, curando-se.
- **Falange de lápides**: com 3 ou mais juntas, andam e batem 50% mais forte.
- Os inimigos que passam perto do **Guardião tumular** (o lacaio) são atraídos por ele, como uma isca.
- **Rei sem túmulo**: o Ritual drena os lacaios a até 7 m.
