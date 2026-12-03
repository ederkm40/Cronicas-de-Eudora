---
titulo: Elementos
resumo: Os 11 elementos e o Físico, com o estado que cada um aplica.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 40
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Todo golpe tem um elemento. O dano passa pela **resistência** ou **vulnerabilidade** do inimigo àquele elemento, depois pelo estado e pelas [[combate/reacoes|reações]]. O Físico é reduzido pela armadura do inimigo. Testes: `tests/suites/elementos.gd` (cada elemento aplica o seu estado; cada reação dispara).

| Elemento | Estado aplicado | Descrição |
|---|---|---|
| Físico | — | Dano de lâminas, flechas e impactos. Reduzido pela armadura do inimigo. |
| Fogo | Queimadura | Queima o alvo por alguns segundos. |
| Água | Encharcado | Encharca: o alvo recebe mais dano de Raio e Gelo (reações). |
| Gelo | Resfriado | Desacelera; três acúmulos congelam o alvo. |
| Terra | Abalado | Abala a defesa: o alvo perde armadura. |
| Vento | Desequilibrado | Empurra e deixa o alvo exposto a mais dano. |
| Raio | Eletrizado | Eletriza: parte de cada golpe salta para um inimigo próximo. |
| Luz | Ofuscado | Ofusca: o alvo causa menos dano. Ignora a proteção do Tecelão (purificação). |
| Sombra | Amaldiçoado | Amaldiçoa: o alvo recebe mais dano de todas as fontes. |
| Veneno | Envenenado | Veneno que acumula em camadas. |
| Sangue | Sangramento | Sangramento: dano contínuo, e parte dele cura você. |
| Arcano | Marca arcana | Marca arcana: no quinto acúmulo, a marca detona. |

## Estados

| Estado | Origem | Duração | Acúmulos | Efeito |
|---|---|---|---|---|
| Queimadura | Fogo | 3 s | 1 | Dano por segundo igual a 35% do golpe que aplicou, por 3 s. |
| Encharcado | Água | 4 s | 1 | 15% mais lento. Base das reações Eletrocução, Vapor, Lama e Tempestade gélida. |
| Resfriado | Gelo | 2,5 s | 3 | 15% mais lento por acúmulo; no terceiro, congela por 1,4 s (para totalmente). |
| Abalado | Terra | 4 s | 3 | Perde 12 pontos percentuais de armadura por acúmulo (redução de defesa). |
| Desequilibrado | Vento | 2,5 s | 1 | Empurrado e exposto: recebe 12% mais dano. |
| Eletrizado | Raio | 3 s | 1 | Corrente elétrica: 30% de cada golpe recebido salta para o inimigo mais próximo. |
| Ofuscado | Luz | 3 s | 1 | Causa 35% menos dano de contato. |
| Amaldiçoado | Sombra | 4 s | 3 | Maldição: recebe 8% mais dano por acúmulo (vulnerabilidade). |
| Envenenado | Veneno | 4 s | 6 | Cada acúmulo causa 12% do golpe por segundo, até 6 acúmulos. |
| Sangramento | Sangue | 3 s | 3 | 15% do golpe por segundo por acúmulo; 20% desse dano cura você. |
| Marca arcana | Arcano | 5 s | 5 | No quinto acúmulo detona: 150% do golpe em área de 2,2 m. |
| Atordoado | reações e efeitos | 1 s | 1 | Não se move. Aplicado por reações e por algumas armas pesadas. |
| Vulnerável | reações e efeitos | 3 s | 1 | Recebe 20% mais dano. Aplicado por reações e por relíquias. |

Os chefes não congelam (o terceiro acúmulo de Resfriado só desacelera). A potência dos estados cresce com o atributo *potência dos estados*.
