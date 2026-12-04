---
titulo: Relíquias
resumo: 29 relíquias de partida.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 20
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Encontradas em baús. Cabem **3** por partida. Teste: `test_reliquia_soma_atributos_e_tem_limite`.

| Relíquia | Raridade | Atributos | Efeitos | Descrição |
|---|---|---|---|---|
| Coração de brasa | comum | +10% de dano de Fogo | Ao abater: 20% de chance, explosão de Fogo de 10 em 1,8 m. | +10% de dano de Fogo; abates queimam vizinhos. |
| Lágrima glacial | comum | +8% de redução de dano | — | +8% de redução de dano. |
| Pena do vento | comum | +10% de velocidade | — | +10% de velocidade. |
| Amuleto do viajante | comum | +20% de sorte | — | +20% de sorte. |
| Cálice rubro | raro | +3% de roubo de vida | — | +3% de roubo de vida. |
| Prisma partido | raro | +25% de dano das reações | — | +25% de potência das reações. |
| Olho da tempestade | raro | — | Ao esquivar: efeito por 0 s; escudo +0. | Esquivar solta um raio ao redor. |
| Selo do guardião | raro | +25 de escudo; +3 de armadura | — | +25 de escudo e +3 de armadura. |
| Dente do lobo | raro | +8% de chance de crítico | — | +8% de crítico. |
| Ampulheta rachada | epico | +15% de cadência; +15% de duração | — | +15% de cadência e +15% de duração. |
| Coroa do Eco | epico | +15% de dano | Com vida abaixo de 35%: +30% de dano. | +15% de dano; vida baixa dá +30%. |
| Espelho sombrio | epico | — | Ao receber dano: , onda de Sombra de 40 em 3 m. | Receber dano solta uma onda de sombra. |
| Talismã vital | epico | +20% de vida máxima; +1 de regeneração (vida/s) | — | +20% de vida e regeneração. |
| Estandarte eterno | lendario | +1 de projéteis; +1 de invocações | — | +1 projétil e +1 invocação. |
| Fragmento primordial | lendario | +20% de dano; +20% de potência dos estados | — | +20% de dano de todos os elementos e +20% de estado. |
| Relógio da Vigília | lendario | +10% de cadência | {"tipo": "a_cada_abates", "n": 25, "cura": 8} | A cada 25 abates, cura 8 de vida. |
| Grimório ressonante ({PUBLICADO}, 0.7-alpha) | raro | +5% de área | {"tipo": "ressonancia", "potencia": 0.5, "devolve": 0.15} | Os ecos da ressonância do Mago causam 50% mais dano; o Refluxo devolve 15% a mais. |
| Lírio do brejo ({PUBLICADO}, 0.7-alpha) | raro | +0,6 de regeneração (vida/s) | Ao receber dano, no máximo a cada 4 s: **Esporos do lírio** — Nova (explosão ao redor) de Veneno — dano 16, raio (m) 3 — aplica Envenenado (100%). | Regenera 0,6 de vida por segundo; ao receber dano, solta esporos venenosos ao redor (recarga de 4 s). Vem do baú dos Lírios do eco; depois de derrotar a Matriarca do lodo, aparece em todos os baús. |
| Coração de geada ({PUBLICADO}, 0.8-alpha) | raro | +5% de redução de dano | Ao esquivar, no máximo a cada 3 s: **Onda de geada** — Nova (explosão ao redor) de Gelo — dano 20, raio (m) 3,5 — aplica Resfriado (100%). | Reduz o dano recebido em 5%; esquivar solta uma onda de gelo que resfria os inimigos em volta (recarga de 3 s). Vem do baú dos Cristais de geada; depois de derrotar o Rei da geada, aparece em todos os baús. |
| Brasa eterna ({PUBLICADO}, 0.8-alpha) | raro | +8% de dano de Fogo | Ao abater: 15% de chance, explosão de Fogo de 14 em 2,2 m. | +8% de dano de Fogo; abates têm 15% de chance de explodir em chamas que queimam os vizinhos. Vem do baú dos Núcleos de cinza; depois de derrotar o Colosso de magma, aparece em todos os baús. |
| Coroa do lich ({TESTADO}, 0.9-alpha, só na prévia) | lendario | — | Regra dos lacaios: só 50% dos lacaios permanentes, cada um com +120% de vida e dano. | Regra: metade dos lacaios permanentes, cada um com o dobro de vida e dano (+120%). |
| Cinza de pira ({TESTADO}, 0.9-alpha, só na prévia) | raro | +5% de dano de Fogo | Regra dos lacaios: os lacaios causam dano de Fogo. Regra dos lacaios: cada lacaio que cai explode (Fogo, 24 de dano em 2,2 m). | Regra: lacaios causam dano de Fogo e explodem em chamas ao cair. |
| Relicário das almas ({TESTADO}, 0.9-alpha, só na prévia) | raro | +10% de fragmentos de alma ganhos | Regra dos lacaios: a cada 300 de dano dos lacaios, 1 fragmento de alma. | Regra: a cada 300 de dano dos lacaios, 1 fragmento de alma. |
| Bobina de cobre ({TESTADO}, 0.9-alpha, só na prévia) | raro | +5% de dano de Raio | Regra dos lacaios: golpes dos lacaios têm 25% de chance de soltar um raio que salta 2 vezes. | Regra: golpes dos lacaios têm 25% de chance de soltar um raio que salta 2 vezes. |
| Frasco de peste ({TESTADO}, 0.9-alpha, só na prévia) | comum | — | Regra dos lacaios: os lacaios deixam um rastro que envenena a cada 2,5 s. | Regra: lacaios deixam um rastro que envenena a cada 2,5 s. |
| Elo tumular ({TESTADO}, 0.9-alpha, só na prévia) | raro | +10% de vida dos lacaios | Regra dos lacaios: com um Guardião tumular de pé, você recebe 15% menos dano. | Regra: enquanto um Guardião tumular estiver de pé, você recebe 15% menos dano. |
| Sigilo da maldição ({TESTADO}, 0.9-alpha, só na prévia) | raro | — | Regra dos lacaios: os lacaios causam +40% de dano em amaldiçoados. Ao acertar: 6% de chance de aplicar Amaldiçoado. | Regra: lacaios causam +40% de dano em amaldiçoados; seus golpes às vezes amaldiçoam. |
| Sino rachado ({TESTADO}, 0.9-alpha, só na prévia) | comum | — | Regra dos lacaios: cada abate tem 8% de chance de erguer um revenante por 6 s. | Regra: cada abate tem 8% de chance de erguer um revenante por 6 s (com o teto de lacaios). |
| Lanterna do coveiro ({TESTADO}, 0.9-alpha, só na prévia) | raro | +15% de vida dos lacaios | Regra dos lacaios: cada abate tem 6% de chance de erguer um revenante por 6 s. | +15% de vida dos lacaios; abates às vezes erguem um revenante (6%). Vem do baú dos Sinos fúnebres; depois de derrotar o Rei sem túmulo, aparece em todos os baús. |
