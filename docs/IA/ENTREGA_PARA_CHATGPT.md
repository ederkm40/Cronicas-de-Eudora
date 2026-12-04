# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md` **depois da integração**. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git. O da 0.8-alpha é o deste arquivo no commit `02a4a70`.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.9-alpha: A Arte dos Mortos |
| **Versão oficial** | **0.9-alpha**, publicada: PR #30 integrado no commit `2118564`, deploy confirmado pelo workflow #47367514712. O `wiki-src/site.json` já tem `versao_oficial` 0.9-alpha |
| **Branch** | `claude/bold-clarke-aixtws`, a partir do `main` `02a4a70` |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/30 (integrado; a prévia foi apagada no fechamento) |
| **Relatório** | `docs/versoes/0.9-alpha/RELATORIO.md` |
| **Pesquisa** | `docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md` e `docs/design/REFERENCIAS_DE_INSPIRACAO.md` |
| **Decisão** | 0021 |
| **Design** | Tudo de jogabilidade novo é `PROPOSTO_NAO_APROVADO` |

## Páginas da Wiki já atualizadas pelo Claude Code nesta etapa

- **Geradas a partir dos dados** (não edite à mão; mude os dados e rode `tools/catalogo/gerar_catalogos.py`):
  - `combate/lacaios.md` (nova);
  - `armas/comportamento-{lacaio,restos,reanimar,sacrificio}.md` (novas);
  - arsenal, relíquias, sinergias, passivas, equipamento, inimigos, chefes, biomas, missões, conquistas e as páginas das classes.
- **Escritas à mão**, porque o pedido da etapa as incluiu explicitamente:
  - `desenvolvimento/referencias.md` (nova);
  - `desenvolvimento/prompts.md` (prompts literais da 0.7, da 0.8 e da 0.9);
  - `desenvolvimento/versoes.md` (linha da 0.9, agora `PUBLICADO`, e o separador da tabela corrigido);
  - `desenvolvimento/index.md` (linha "Em desenvolvimento" e acesso às referências).

O ChatGPT pode revisar o texto editorial dessas páginas e escrever os artigos narrativos que faltam. A sincronização da publicação já marcou a 0.9 como `PUBLICADO` nas páginas de desenvolvimento, nos catálogos gerados e no `site.json`; também acrescentou as entradas em `desenvolvimento/changelog.md` e `desenvolvimento/testes.md`.

## O que mudou no jogo

### Necromancia e lacaios

- **13 tipos de lacaio.** Cada um tem vida, dano, armadura, alvo preferido, comportamento e silhueta própria:

  | Lacaio | Papel |
  |---|---|
  | Guerreiro esqueleto | linha de frente |
  | Arqueiro esqueleto | atirador |
  | Mago espectral | área, com aviso |
  | Espectro | intocável, resfria |
  | Guardião tumular | tanque e isca; no máximo 2 |
  | Estandarte ósseo | fortalece e cura os lacaios; no máximo 1 |
  | Carniçal | come restos |
  | Carcaça volátil | corre e explode |
  | Ceifador | campeão; no máximo 1 |
  | Lanterna de almas | gera fragmentos e cura o jogador; no máximo 2 |
  | Revenante | temporário, nasce dos restos |
  | Lobo espiritual | Mestre das feras |
  | Autômato de cobre | Engenheiro |

- **Teto total de 36 lacaios.** Com o teto cheio, uma invocação nova não acontece.
- **Permanentes e temporários.**
  - As armas de lacaio mantêm lacaios **permanentes**. Quando um cai, ele volta sozinho depois de alguns segundos, ou na hora, gastando 2 fragmentos.
  - Habilidades e regras criam lacaios **temporários**.
- **Fragmentos de alma.** É um recurso da partida, separado das Almas da classe Necromante.
  - **Ganho:** 0,06 por abate, 0,35 por abate feito por lacaio, 4 por elite e 10 por chefe. Só conta quando a build tem lacaios ou restos. A Lanterna de almas e o Ceifador geram mais.
  - **Maré de almas:** com 30 fragmentos, os lacaios ganham +50% de dano, mais cadência e velocidade por 6 s, e recuperam 50% da vida.
- **Restos.** Com lacaios ou armas de restos na build, cada inimigo derrotado deixa restos com a cor e o tamanho dele.
  - Os restos servem para detonar, reanimar e alimentar o Carniçal.
  - **Lacaios nunca deixam restos.** Por isso não existe laço infinito.
- **Medidor no HUD:**
  - o texto do exército aparece junto do recurso da classe;
  - se a classe não tiver mecânica própria, aparece o medidor do exército;
  - nos resultados: lacaios invocados, caídos, reerguidos, restos detonados, revenantes e marés.

### Armas novas (16)

| Arma | Comportamento | Elemento | Evolução |
|---|---|---|---|
| Cripta de ossos | lacaio (guerreiros) | físico | Legião da cripta |
| Aljava óssea | lacaio (arqueiros) | físico | Chuva de virotes |
| Grimório espectral | lacaio (magos) | gelo | Conclave gélido |
| Lamento espectral | lacaio (espectros) | gelo | Coro do inverno |
| Pedra tumular | lacaio (guardião) | terra | Mausoléu vivo |
| Estandarte dos mortos | lacaio (estandarte) | sombra | Estandarte da legião |
| Jaula do carniçal | lacaio (carniçal) | veneno | Banquete profano |
| Carcaças voláteis | lacaio (explosivo) | fogo | Procissão ardente |
| Foice do ceifador | lacaio (ceifador) | sombra | Ceifador eterno |
| Lanterna de almas | lacaio (lanterna) | luz | Farol dos mortos |
| Autômato de cobre | lacaio (autômato) | raio | Oficina viva |
| Ruptura de restos | detonar restos | sombra | Funeral em cadeia |
| Sino dos mortos | reanimar | sombra | Dobre final |
| Adaga ritual | sacrifício | sangue | Altar profano |
| Foice sombria | corte | sombra | Colheita negra |
| Correntes tumulares | cadeia | sombra | Grilhões do além |

**Totais do jogo na versão oficial 0.9:**
- 76 armas, 18 comportamentos e 79 evoluções;
- 37 passivas e 29 relíquias;
- 36 tipos de inimigo, 6 chefes e 6 biomas;
- 15 missões, 33 conquistas e 5 conjuntos.

### Passivas, relíquias, sinergias e equipamento

- **Passivas:**
  - Domínio dos mortos;
  - Ossos reforçados;
  - Marcha fúnebre;
  - Ceifa de almas.
- **Relíquias com regra de lacaio:**

  | Relíquia | Regra |
  |---|---|
  | Coroa do lich | metade dos lacaios, mais fortes |
  | Cinza de pira | fogo e explosão ao cair |
  | Relicário das almas | dano vira fragmentos |
  | Bobina de cobre | raio que salta |
  | Frasco de peste | rastro venenoso |
  | Elo tumular | guarda compartilhada |
  | Sigilo da maldição | mais dano em amaldiçoados |
  | Sino rachado | abates erguem revenantes |
  | Lanterna do coveiro | regional da Necrópole |

- **Sinergias:**
  - Exército;
  - Ceifador de almas;
  - Sacrifício profano;
  - Mestre das maldições;
  - Necromante elemental;
  - Cortejo fúnebre.
- **Equipamento:**
  - conjunto do Ossário: Cajado do Ossário, Mortalha do Ossário, Coroa sem Rei e Anel do Sacrifício;
  - afixos "de comando" (dano de lacaio) e "ósseo" (vida de lacaio);
  - únicos com efeitos agora funcionam na partida.

### Classes

- Afinidades com armas de lacaio em 8 classes:
  - Necromante;
  - Engenheiro;
  - Clérigo;
  - Cavaleiro;
  - Paladino;
  - Druida;
  - Arqueiro;
  - Assassino (Foice sombria, que **não** é de lacaio).

  Fora o Necromante, cada classe tem no máximo 1 arma de lacaio afim; um teste confere isso.
- **Ajustes de subclasse:**
  - a habilidade do Necromante e a do Senhor dos ossos criam guerreiros esqueleto de verdade;
  - Ceifador: +30% de fragmentos e a regra de fragmentos por dano;
  - Lich: lacaios de gelo;
  - Mestre das feras: lobos espirituais.

### Mundo

- **Necrópole Silente** (6º bioma). É liberada ao vencer no Brejo Sombrio.
  - lápides como obstáculos;
  - covas abertas que deixam lento;
  - som ambiente;
  - evento **Sinos fúnebres**: as mãos da cripta prendem quem pisa no lugar errado, e o evento dá um baú e a relíquia regional.
- **Inimigos:**

  | Inimigo | Comportamento |
  |---|---|
  | Caçador de ossos | persegue lacaios a até 12 m e os fere 4× mais |
  | Drenador de almas | para a cerca de 2,5 m e drena 4 de vida por segundo, curando-se com o dobro |
  | Falange de lápides | com 3 juntas, anda e bate 50% mais forte |
  | Carniceiro tumular | tanque |
  | Vela errante | explosivo |
  | Coveiro profano | invocador |

- **Rei sem túmulo** (chefe da Necrópole), com 3 fases. Ataque novo, o **Ritual**:
  - canaliza 3,5 s, vulnerável;
  - drena os lacaios a até 7 m e chama 3 servos;
  - se receber 8% da vida máxima, quebra e fica atordoado;
  - se não quebrar, cura-se em 5% e explode em volta (30 de dano a até 4,5 m).
- **Missões:**
  - General dos mortos: 40 lacaios numa partida;
  - Maré de almas: 2 marés;
  - Silêncio na Necrópole: vencer lá.
- **Conquistas:**
  - Legião eterna: 500 lacaios no total;
  - Sineiro;
  - Descanso eterno.

## Save

Sem mudança de formato (versão 3). O contador `lacaios` e os desbloqueios novos usam as estruturas existentes.

## Números de testes (rodados nesta sessão)

Ver o relatório. Resumo:
- suíte completa: 295 testes, 7.521 verificações, 0 falhas;
- smoke ok (sem classe; Necromante e Guerreiro na Necrópole; Mago no Brejo);
- simulação longa de 300 s ok (sem classe e Necromante);
- equilíbrio sem classe idêntico ao da 0.8.

## Referências de inspiração (novo, permanente)

As referências são cinco: Vampire Survivors, Diablo IV, Path of Exile, Path of Exile 2 e Sobreviventes de Eldora (interna, sem Wiki pública). A página `desenvolvimento/referencias.md` resume os links e os princípios. O ChatGPT deve consultá-las antes de propor etapas de gameplay.
