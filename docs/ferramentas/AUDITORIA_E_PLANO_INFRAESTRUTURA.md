# Auditoria dos experimentos da 0.10-alpha e plano de infraestrutura

> **Histórico.** Este relatório originou a 0.11-alpha. A auditoria mais recente (06/12/2026, depois da 0.11) é [`AUDITORIA_TECNICA_INFRAESTRUTURA.md`](AUDITORIA_TECNICA_INFRAESTRUTURA.md). As decisões valem como estão no [`REGISTRO_DE_FERRAMENTAS.md`](REGISTRO_DE_FERRAMENTAS.md).

*Relatório técnico do Claude Code, 05/12/2026. **Nada foi instalado, nenhuma dependência entrou e nenhum código do jogo mudou** nesta tarefa. Todas as classificações e a proposta de etapa são `PROPOSTO_NAO_APROVADO`: dependem da revisão do proprietário.*

O registro permanente das ferramentas (o que foi avaliado, a decisão e a condição para reabrir) está em [`REGISTRO_DE_FERRAMENTAS.md`](REGISTRO_DE_FERRAMENTAS.md).

## Como esta auditoria foi feita

- **Estado do projeto:** `main` real (`git log origin/main`), os PRs #35, #36 e #37, os workflows do GitHub Actions e o log da publicação.
- **Experimentos da 0.10:** os relatórios `docs/versoes/0.10-alpha/*.md`, as medições em JSON e o código.
- **Ferramentas:** uma cópia rasa do **repositório original** de cada uma (25 repositórios), baixada só para leitura numa pasta temporária, fora do projeto. Deles saíram a licença, a data e o commit mais recentes, a versão do `plugin.cfg`, a versão do Godot declarada, a presença de código nativo (C++/GDExtension) ou C#, o tamanho e o que o README e a documentação dizem sobre Web, celular e o renderizador Compatibility.
- **O que não foi feito, de propósito:**
  - nenhum addon novo foi executado;
  - não houve teste em navegador nem em aparelho físico de nenhuma ferramenta nova.

  O pedido proibia instalar plugins. Por isso, **toda afirmação de compatibilidade sobre ferramentas novas é o que o autor declara, não um teste nosso**. Os únicos addons testados de verdade são os dois da 0.10.
- **Limitação de acesso:**
  - a nova loja de assets do Godot (`store.godotengine.org`) **não resolve nesta sessão** (bloqueio de rede da nuvem). Não contornei;
  - o que se sabe da loja veio só do resumo de uma busca na web;
  - o código do "Dialogue & Quest System" foi lido direto no GitHub do autor.

---

## 1. Situação real da 0.10-alpha

### O que aconteceu

| Data (UTC) | Evento | Resultado |
|---|---|---|
| 04/12 22:09 | Merge do PR [#35](https://github.com/ederkm40/Cronicas-de-Eudora/pull/35) (commit `c2151ade`) | O workflow pós-merge [#47435430254](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47435430254) **falhou** no smoke test com classe (o Esc não abriu a pausa). **A publicação foi pulada**, como deve. |
| 04/12 22:43 | Merge do PR [#36](https://github.com/ederkm40/Cronicas-de-Eudora/pull/36) (commit `92aa8735`), feito pelo proprietário | O smoke test passou a segurar o Esc entre quadros. O workflow [#47440764048](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47440764048) passou e **publicou**. |
| 04/12 23:45 | Merge do PR [#37](https://github.com/ederkm40/Cronicas-de-Eudora/pull/37) (commit `e491cf8e`), só documentação | O workflow [#47449311657](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47449311657) passou. O log diz: **"Jogo e Wiki oficiais publicados (commit e491cf8)"**, verificado no ar. |

### Classificação pelos estados oficiais

| Item da 0.10 | Estado | Observação |
|---|---|---|
| Decoração do chão por bioma (`BiomeDecor`) | **PUBLICADO** (no ar desde `92aa873`) | Testes automáticos. Design `PROPOSTO_NAO_APROVADO` |
| Halo do chefe | **PUBLICADO** | Testes automáticos. Design `PROPOSTO_NAO_APROVADO` |
| Auditoria visual e identidade proposta | documento entregue | Identidade `PROPOSTO_NAO_APROVADO` |
| Protótipo ProtonScatter | experimento concluído, **fora do jogo** | Veredito `PENDENTE_DE_APROVACAO` |
| Protótipo Sound Manager | experimento concluído, **fora do jogo** | Veredito `PENDENTE_DE_APROVACAO` |

**Divergência encontrada.** O workflow publica o jogo oficial a partir do `main` a cada push. Por isso, **o jogo que está no ar hoje já contém a decoração e o halo da 0.10**. Mas:

- o rótulo oficial (`wiki-src/site.json`) e os textos dizem "versão oficial 0.9-alpha" e "0.10 ainda não publicada";
- `docs/IA/ESTADO_ATUAL.md`, `docs/IA/CONTINUIDADE.md` e `docs/ROADMAP.md` ainda dizem "PR #35 aberto, sem merge".

Não há nada técnico para desfazer. Os testes passaram e a publicação foi verificada. O que falta decidir:

- **se a 0.10 passa a ser a versão oficial no rótulo.** Não faltam testes nem desenvolvimento: falta a decisão do proprietário e o texto editorial do ChatGPT;
- **acertar os três documentos atrasados.** Esta entrega atualiza o `ESTADO_ATUAL` e a `CONTINUIDADE` (seção 9). O `ROADMAP` fica para o ChatGPT.

**Conclusão: a 0.10-alpha está concluída** do ponto de vista técnico: integrada, testada por testes automáticos e no ar. O que ainda está pendente são aprovações do proprietário, não desenvolvimento. Por isso a auditoria seguiu.

---

## 2. Auditoria dos experimentos da 0.10-alpha

> **Correção de premissa:** o ProtonScatter **não foi usado na Necrópole Silente do jogo**. Ele rodou só num protótipo separado (`prototipos/protonscatter/`), que reproduz o chão da Necrópole para comparar. A Necrópole do jogo usa a decoração própria (`BiomeDecor`: capim seco, ossos, cruzes e velas).

### 2.1 ProtonScatter (HungryProton/scatter)

| Pergunta | Resposta |
|---|---|
| Problema que pretendia resolver | Espalhar cenário (capim, pedras, ossos) para tirar o chão "liso" dos biomas e diferenciar Planície e Brejo |
| O que foi implementado | Protótipo separado com a mesma receita feita de 2 jeitos: pelo addon e por uma alternativa própria (MultiMesh por peça). Há uma bateria automática com medições em JSON |
| Integração ao projeto | **Nenhuma.** O addon é baixado por `preparar.sh` num commit fixo (`7198cc0`, versão 4.2.0) e fica fora do git; `prototipos/` tem `.gdignore` |
| Testes automáticos | Bateria `--auto` no computador e `?auto=1` em 3 perfis do Chromium: 0 erros no console |
| Desempenho | Alternativa própria: **24–48 ms**, **25 draw calls**. Addon padrão: **107–229 ms**, **até 170 draw calls** (127 MultiMesh). Sem os blocos, o addon cai para 26 draw calls, mas continua 3 a 5 vezes mais lento |
| Web | Com a thread padrão, **a geração nunca terminou** (0 peças em 8 s). Só funcionou com a opção de depuração `dbg_disable_thread` |
| Celular | Não testado em aparelho. Só a emulação no Chromium |
| Godot 4.7.2 | Funcionou no editor e na exportação Compatibility (Web, sem threads) |
| Tamanho e manutenção | O repositório tem 14 MB e cerca de 9.300 linhas de GDScript. Feito para o editor; o nosso mundo é gerado durante a partida |
| Licença | MIT (uso comercial permitido; manter o aviso) |
| Equivalente no projeto | **Sim:** `BiomeDecor` (239 linhas, 8 testes) |
| Veredito | **DESCARTAR** como dependência. A ideia foi absorvida pelo `BiomeDecor` |

### 2.2 Godot Sound Manager (nathanhoad/godot_sound_manager)

| Pergunta | Resposta |
|---|---|
| Problema que pretendia resolver | Música com transição, volumes separados (música, efeitos, interface) e parar um som específico, coisas que o `SoundBank` não tem |
| O que foi implementado | Protótipo separado tocando o mesmo roteiro de 8 itens com 2 motores: o addon e o atual (`SoundBank` + `MusicaNativa` de 60 linhas) |
| Integração ao projeto | **Nenhuma.** Commit fixo `1c04158` (versão 2.6.2); o arquivo C# foi removido no protótipo |
| Testes automáticos | Bateria em 3 perfis do Chromium e no computador: 0 erros no console |
| Desempenho | Pico de **32 players** (computador) e 22 (Web), contra **11** do atual. Sem vazamento: volta a 19. O custo por pedido de som é parecido nos dois |
| Defeito | **A troca de música falha com música gerada em código.** O addon compara `resource_path`, que é vazio nesses sons. Confirmado nos 3 perfis |
| Web | Funciona. O protótipo espera o primeiro toque, como o jogo. **O bloqueio de som automático do navegador não pôde ser reproduzido no Chromium automatizado** |
| Celular | Não testado |
| Godot 4.7.2 | Funcionou (o addon declara 4.6+) |
| Tamanho | 525 linhas de GDScript, 68 KB |
| Licença | MIT |
| Equivalente no projeto | **Parcial:** o `SoundBank` (efeitos, teto de 10 vozes, intervalo mínimo, ambiente) e a `MusicaNativa` do protótipo (transição) |
| Veredito | **DESCARTAR** como dependência. Levar as 3 ideias boas (barramentos, volumes e transição) para o próprio `SoundBank` (proposta da seção 7) |

### 2.3 Decoração do chão por bioma (`BiomeDecor`), dentro do jogo

| Pergunta | Resposta |
|---|---|
| Problema | Chão liso; Planície e Brejo parecidos |
| Implementado | Um MultiMesh por tipo de peça, refeito só quando o jogador muda de bloco de 16 m. Semente própria por bloco, sem tocar o sorteio global. Dados em `data/biomas.json`, verificados pelo `ContentValidator` |
| Testes | Suíte `ambiente_visual` (8 testes) e smoke com classe. Total: 303 testes e 7.605 verificações, 0 falhas. Sem classe, a partida ficou idêntica à 0.9 nas 3 simulações de equilíbrio |
| Desempenho | 2 a 4 draw calls a mais por bioma e cerca de 250–290 peças em volta do jogador |
| Web e celular | Testado no Chromium (3 perfis, emulação). **Não testado em aparelho físico** |
| Manutenção | 239 linhas, sem dependência |
| Veredito | **Manter.** Expandir só por dados (peças novas com teste) |

### 2.4 Halo do chefe, dentro do jogo

- **O que é:** um anel no chão sob o chefe, numa só draw call, que respeita "Efeitos reduzidos". Tem teste na `ambiente_visual`.
- **Veredito: manter.** Pode ser substituído quando cada chefe tiver silhueta própria (item da matriz visual).

### 2.5 Auditoria visual

- **O que foi feito:** 107 capturas reais em 3 perfis, as 7 perguntas, a matriz de prioridades e uma identidade proposta ("Ecos sobre a penumbra").
- **Ferramenta nova:** só os parâmetros novos da `tests/captura_telas.gd`.
- **Veredito:** a matriz continua sendo a fonte das próximas melhorias de legibilidade. A identidade espera o proprietário.

### 2.6 Outras soluções experimentadas na 0.10

- **O padrão de protótipo isolado:**
  - `prototipos/<nome>/` com `.gdignore`;
  - `preparar.sh` num commit fixo;
  - bateria automática que publica JSON e é lida pelo Playwright.

  Funcionou bem e custa pouco: **53 KB versionados** (27 arquivos). O addon nunca entra no git.
- **Veredito: manter** como regra para avaliar qualquer addon (seção 7, bloco A).

### O que é fato e o que não está comprovado

| Comprovado por teste nosso | Não comprovado |
|---|---|
| Números de geração, draw calls e players acima (computador e Chromium) | Desempenho em celular físico |
| Defeito da música do Sound Manager | Bloqueio real de som automático num navegador de celular |
| Partida sem classe idêntica à 0.9 | Qualidade do som (a máquina da nuvem não tem placa de som) |
| Decoração e halo sem erros na Web (emulação) | Opinião de jogadores sobre a decoração e o halo |

---

## 3. Comparação das ferramentas da lista

Os dados abaixo vêm do repositório original, no commit verificado (o commit exato está no registro). "Declara" significa que é o que o autor afirma; **não testamos**.

> **Correção do relatório da 0.10:** lá escrevi que "a exportação Web não aceita GDExtension". O preciso é: **a nossa** exportação Web está configurada com `variant/extensions_support=false` (`export_presets.cfg`). O Godot 4.7 permite GDExtension na Web ligando essa opção, que usa outro modelo de exportação e nunca foi testado por nós. Qualquer ferramenta com código nativo exigiria mudar a exportação do jogo inteiro.

### 3.1 Diálogos: Dialogic 2 × Dialogue Manager

| Critério | Dialogic 2 | Dialogue Manager |
|---|---|---|
| Repositório | dialogic-godot/dialogic | nathanhoad/godot_dialogue_manager |
| Versão | **2.0-Alpha-21 WIP** (ainda alfa) | **4.2.0** (estável) |
| Godot exigido (declarado) | 4.5+ | 4.6+ (o projeto de exemplo já está em 4.7) |
| Última atividade | 19/11/2026 | 25/11/2026 |
| Arquitetura | Sistema completo de "cenas" no estilo romance visual: personagens, retratos, estilos, fundo, áudio, glossário, histórico e save próprios. **27 módulos** | Linguagem de roteiro em arquivos `.dialogue`, compilados no editor. Em tempo de jogo, só um gerenciador (autoload) e um "balão" de interface trocável |
| Tamanho | ~35.000 linhas de GDScript, 11 MB | ~12.300 linhas de GDScript, 3,9 MB, mais 15 arquivos C# opcionais (teriam de ser removidos na exportação Web, como fizemos com o Sound Manager) |
| Escolhas, condições, variáveis, eventos | Sim (módulos Choice, Condition, Variable, Signal, Call) | Sim (condições, "mutações" que chamam o código do jogo, sinais) |
| Localização | Sim (módulo próprio) | Sim, pela geração de modelos de tradução do próprio Godot (POT ou CSV) |
| Web e celular | GDScript puro: sem barreira técnica **conhecida**. Não testado | GDScript puro (sem o C#): sem barreira técnica **conhecida**. Não testado |
| Licença | MIT | MIT |
| Sobreposição no jogo | Nenhuma: o jogo não tem diálogos nem NPCs | Nenhuma |
| Curva e manutenção | Alta: muitos conceitos próprios, interface no estilo romance visual, alfa há anos | Média: a sintaxe parece um roteiro de cinema; a interface fica por nossa conta |
| Encaixe | Ruim para falas curtas sobre uma horda em tempo real; bom para cenas longas com retratos | Bom para falas curtas, NPCs de cidade e introduções de chefe, com a nossa própria interface |

**Vantagens e desvantagens.** O Dialogic dá mais coisa pronta (retratos, estilos, histórico), mas traz um sistema paralelo de save e de interface que duplicaria o nosso, e ainda é alfa. O Dialogue Manager é menor, estável, deixa a interface e o save conosco e usa a tradução nativa do Godot. **Os dois resolvem um problema que o jogo ainda não tem.** Diálogo e NPCs são da fase 2 (cidade), no Documento Mestre (§22–23).

### 3.2 Dialogue & Quest System (CodingQuests)

- **Repositório:** CodingQuests/godot-dialogue-quest-system, commit `440dac3`, versão 1.0.0, MIT. Os sprites do exemplo são de Kenney (CC0).
- **Estado:**
  - o histórico público tem **um único commit** (08/10/2026);
  - ~2.600 linhas de GDScript, sem código nativo nem C#;
  - o autor declara: "testado no Godot 4.7.2, **só no Windows**".
- **Recursos:**
  - diálogos como grafos de recursos, com condições (marcadores, quantidade de item, estado de missão) e efeitos;
  - missões cujos objetivos contam eventos do jogo (`enemy_killed:goblin`);
  - `serialize()`/`deserialize()` em JSON;
  - editor visual só para diálogos: as missões são editadas no Inspector.
- **Limites declarados:**
  - os marcadores são só verdadeiro/falso;
  - as condições de início olham só o primeiro nó.
- **Conflito concreto:** registra autoloads chamados `DialogueManager` e `QuestManager`. **O primeiro tem o mesmo nome do autoload do Dialogue Manager**: os dois não convivem sem renomear.
- **Sobreposição:** as missões atuais (`data/missoes.json`) são objetivos da partida (vencer, abates, tempo), checados por `RunRewards`. Isso já funciona e é orientado a dados. O sistema só acrescentaria algo com missões de NPC, da fase 2.
- **Prova isolada:** **não foi executada**, porque o pedido proibia instalar plugins. Fica registrada como o próximo passo, se um dia houver missões de NPC.

### 3.3 LimboAI

- **Repositório:** limbonaut/limboai, commit `267f061` (29/11/2026), série 1.8.
- **Licença:** MIT no código. O logotipo e a arte da demo são CC BY 4.0, mas não entrariam no jogo.
- **Formato:** **C++** (82 arquivos), como módulo do motor ou como GDExtension. Declara a GDExtension para Godot 4.6+; o módulo para 4.7 exige compilar o motor.
- **Web e celular:** o arquivo `.gdextension` lista bibliotecas Web **sem threads** (`wasm32.nothreads`), Android e iOS. Mas usar na Web exige ligar `extensions_support` na nossa exportação, o que **nunca testamos**: tamanho, tempo de carga e estabilidade no Chromium e no celular são desconhecidos.
- **Recursos:** árvores de comportamento, máquinas de estado hierárquicas, editor visual e "blackboard".
- **Comparação com a IA atual:**
  - os **300 inimigos da horda não são nós**: são vetores dentro do `EnemyManager`, desenhados por MultiMesh (decisão 0003). É isso que permite a horda no celular;
  - árvores de comportamento por inimigo exigiriam um nó (e um "tick") por inimigo, o oposto dessa arquitetura;
  - os **lacaios** seguem o mesmo modelo (`MinionArmy`, até 36);
  - o **chefe** é uma máquina de estados própria (`BossController`, `enum State`, 558 linhas) com fases e ataques lidos de `data/chefes.json`. É o único lugar onde o LimboAI caberia, e hoje funciona e tem testes.
- **Conclusão:** não há justificativa técnica para substituir. Reavaliar se os chefes ganharem comportamento muito mais complexo, ou se surgirem NPCs com rotina (fase 2).

### 3.4 Gloot

- **Repositório:** peter-kish/gloot, commit `6b09b87`, versão 3.0.2, MIT. Declara Godot 4.4+; o projeto já está em 4.7.
- **Formato:** ~6.100 linhas de GDScript.
- **Recursos:**
  - itens com protótipos herdáveis em JSON;
  - inventário com restrições de grade, peso e quantidade;
  - espaços de equipamento;
  - controles de interface;
  - serialização.
- **O que não tem:** geração de saque, raridade ou afixos.
- **Sobreposição:** o jogo já tem tudo o que ele faria por nós, e mais:
  - equipamento persistente com espaço, raridade, afixos, únicos e conjuntos (`Equipment`, `data/equipamentos.json`);
  - sorteio com sorte e raridade mínima;
  - painel de equipamento (`ui/equipment_panel.gd`);
  - save versionado (v3).

  O Gloot traria um **segundo modelo de dados de itens** (os protótipos dele) paralelo ao `ContentDB`.
- **Conclusão:** só acrescentaria algo se o jogo adotasse um inventário em grade ou com peso, o que não está planejado nem aprovado.

### 3.5 Gaea

- **Repositório:** gaea-godot/gaea, commit `79461f6` (18/10/2026), versão 2.0, MIT. Declara Godot 4.4+.
- **Formato:** ~14.700 linhas de GDScript.
- **Estado:** o próprio README diz que a 2.0 está "em desenvolvimento inicial" e pode não estar otimizada para projetos grandes.
- **Recursos:** geração procedural por grafo de nós, em 2D e 3D. Em 3D, a saída é **GridMap** (há um renderizador e um carregador por blocos para GridMap).
- **Encaixe:**
  - o nosso mundo é um plano com obstáculos e decoração gerados por código em blocos de 16 m (`WorldObstacles` e `BiomeDecor`), testado e determinístico;
  - o Gaea faria sentido para mapas com **estrutura**: salas, corredores, masmorras;
  - **sem teste nosso** na Web.
- **Conclusão:** o initial "pesquisa futura" se mantém.

### 3.6 Terrain3D

- **Repositório:** TokisanGames/Terrain3D, commit `69699ff` (21/11/2026), série 1.2-dev, MIT.
- **Formato:** **C++/GDExtension**. O repositório tem 49 MB.
- **Plataformas, pela documentação do autor (`doc/docs/platforms.md`):**
  - o renderizador Compatibility é "totalmente suportado desde o Terrain3D 1.0 e o Godot 4.4";
  - **"as exportações Web são muito experimentais"** (issue 502 do projeto);
  - alguns celulares têm problemas com *texture arrays*.
- **Encaixe:**
  - é um terreno com relevo (mapa de altura, pintura de texturas);
  - com câmera ortográfica de cima, relevo quase não aparece;
  - o jogo depende de chão plano para colisão simples, decoração e leitura da horda;
  - o custo seria ligar GDExtension na Web, com suporte que o próprio autor chama de experimental.
- **Conclusão:** não serve ao alvo atual (navegador e celular).

### 3.7 Phantom Camera

- **Descartado pelo proprietário.** A avaliação **não foi reaberta**: não há justificativa técnica nova.
- **Para registro:** a câmera atual (`camera_rig.gd`, ortográfica, com tremor que respeita "Efeitos reduzidos") atende o jogo.

### 3.8 Godot Asset Library

- **Pesquisa permanente**, com procedimento em `REGISTRO_DE_FERRAMENTAS.md`:
  - a lista de verificação dos 11 critérios;
  - a leitura do repositório original, e não só da página da loja;
  - o protótipo isolado antes de qualquer integração.
- **Limitação:** a loja nova (`store.godotengine.org`) não abre na sessão na nuvem. Quando for preciso, o proprietário pode conferir a página, ou a pesquisa usa o repositório do autor.

---

## 4. Classificação final

Categorias: **APROVAR PARA INTEGRAÇÃO · MANTER EM AVALIAÇÃO FUTURA · REALIZAR PROVA ISOLADA · PESQUISAR FUTURAMENTE · DESCARTAR**.

### Ferramentas da lista

| Ferramenta | Classificação inicial | **Classificação final** | Evidência principal |
|---|---|---|---|
| Dialogic 2 | Avaliação futura | **PESQUISAR FUTURAMENTE** (rebaixada) | Ainda alfa; 3 vezes maior que o Dialogue Manager; traz save e interface próprios que duplicariam os nossos. O jogo não tem diálogos |
| Dialogue Manager | Comparar com Dialogic | **MANTER EM AVALIAÇÃO FUTURA** (candidata preferida para diálogos) | Estável (4.2.0), GDScript, tradução nativa, interface e save ficam conosco. Entra em prova isolada quando a etapa de cidade e NPCs for aprovada |
| Dialogue & Quest System | Prova isolada | **REALIZAR PROVA ISOLADA**, só quando houver missões de NPC | Prova não executada (proibido instalar). Um commit só, testado só no Windows, conflito de nome com o Dialogue Manager. As missões atuais já funcionam |
| LimboAI | Avaliação futura | **MANTER EM AVALIAÇÃO FUTURA** | C++/GDExtension; exigiria ligar GDExtension na exportação Web, sem teste. A horda é por vetores; o chefe já tem máquina de estados testada |
| Gloot | Avaliação futura | **DESCARTAR** (reabrir só com inventário em grade ou peso aprovado) | Duplica `Equipment`, `ContentDB` e o painel; não faz saque nem afixos |
| Gaea | Pesquisa futura | **PESQUISAR FUTURAMENTE** | 2.0 em desenvolvimento inicial; saída 3D em GridMap; útil só com mapas de salas e corredores |
| Terrain3D | Pesquisa futura | **DESCARTAR** para o alvo atual (reabrir com versão nativa de computador ou Android e relevo aprovado) | GDExtension; Web "muito experimental" segundo o autor; relevo não aparece com câmera ortográfica de cima |
| Phantom Camera | Descartado | **DESCARTAR** (mantido) | Decisão do proprietário; nenhum argumento novo |
| Godot Asset Library | Pesquisa permanente | **PESQUISAR FUTURAMENTE**, como procedimento permanente | Procedimento no registro |

### Experimentos da 0.10

| Ferramenta | **Classificação final** | Evidência |
|---|---|---|
| ProtonScatter | **DESCARTAR** | Medido: Web só sem thread; até 170 draw calls; 3 a 9 vezes mais lento. Substituído pelo `BiomeDecor` |
| Godot Sound Manager | **DESCARTAR** como dependência | Medido: a música gerada em código não troca; os players crescem sem teto. As ideias vão para o `SoundBank` |

### Alternativas encontradas (seção 5)

| Ferramenta | **Classificação final** |
|---|---|
| godot-debug-menu | **REALIZAR PROVA ISOLADA** (bloco B da próxima etapa) |
| Beehave | PESQUISAR FUTURAMENTE |
| Godot State Charts | PESQUISAR FUTURAMENTE |
| QuestSystem (shomykohai) | PESQUISAR FUTURAMENTE |
| Questify | PESQUISAR FUTURAMENTE |
| Dialogue Nodes | PESQUISAR FUTURAMENTE |
| DialogueQuest (hohfchns) | PESQUISAR FUTURAMENTE |
| Resonate | PESQUISAR FUTURAMENTE (só se o jogo usar música em arquivos com camadas) |
| Panku Console | PESQUISAR FUTURAMENTE |
| inkgd | DESCARTAR |
| Spatial Gardener | DESCARTAR |
| Inventory System (expressobits) | DESCARTAR |
| Debug Draw 3D | DESCARTAR |
| gdUnit4 e GUT | DESCARTAR |
| QuestManager (Chevifier) | DESCARTAR |

**Nenhuma ferramenta foi classificada como APROVAR PARA INTEGRAÇÃO.** Nenhuma tem, hoje, um benefício para o jogo que supere o custo e já tenha sido provado por teste nosso. A candidata mais próxima é o godot-debug-menu, que entra na próxima etapa como prova isolada com critérios claros para virar integração.

---

## 5. Alternativas encontradas no ecossistema

Repositórios originais lidos no commit indicado no registro. Licença MIT em todos.

| Área | Ferramenta | Fatos verificados | Benefício concreto para Eudora | Classificação |
|---|---|---|---|---|
| Diálogo | **Dialogue Nodes** (nagidev) | 1.3.2, set/2026, ~4.400 linhas GDScript, editor em grafo | Nenhum hoje (sem diálogos) | PESQUISAR FUTURAMENTE |
| Diálogo | **DialogueQuest** (hohfchns) | **0.8.0-beta1**, nov/2026, ~2.800 linhas; nome parecido, projeto diferente do CodingQuests | Nenhum hoje | PESQUISAR FUTURAMENTE |
| Diálogo | **inkgd** (ephread) | 7.2.0, **último commit em 12/2023**; a integração oficial do ink no Godot 4 é em C#, que não exporta para a Web | Parado há 2 anos | **DESCARTAR** |
| Missões | **QuestSystem** (shomykohai) | 2.0.3, **03/12/2026** (ativo), Godot 4.4+, missões em recursos, tradução CSV/POT | Útil se vierem missões de NPC; as missões atuais já são dados | PESQUISAR FUTURAMENTE |
| Missões | **Questify** (TheWalruzz) | 1.0, mar/2026, Godot 4.4+, editor de missões em grafo, extrator de textos para tradução | Idem | PESQUISAR FUTURAMENTE |
| Missões | QuestManager (Chevifier) | 0.9.0, **último commit 08/2024** | Parado | **DESCARTAR** |
| IA | **Beehave** (bitbrain) | 2.9.4-dev, set/2026, árvores de comportamento em GDScript puro (sem GDExtension, ao contrário do LimboAI) | Alternativa ao LimboAI sem mudar a exportação; serve para chefe ou NPC, **não para a horda** | PESQUISAR FUTURAMENTE |
| IA | **Godot State Charts** (derkork) | 0.22.5, jun/2026, máquinas de estado hierárquicas em GDScript (o C# é opcional) | Poderia organizar o `BossController` se ele crescer muito; hoje o `enum` com dados basta | PESQUISAR FUTURAMENTE |
| Inventário | Inventory System (expressobits) | Hoje é **só C++** (GDExtension), 43 MB | Duplica o nosso; nativo | **DESCARTAR** |
| Áudio | **Resonate** | 2.4.0, MIT; desde jan/2026, mantido pela Widgit Gaming. Players em reserva, música em camadas (*stems*) e transição | Mesma família do Sound Manager. Não testado: não sabemos se o defeito de `resource_path` se repete. Só faz sentido com música em arquivos | PESQUISAR FUTURAMENTE |
| Cenário | Spatial Gardener (dreadpon) | 1.4.1, último commit 03/2025, pintura de vegetação **no editor** | O nosso mundo é gerado na partida, não pintado | **DESCARTAR** |
| Desempenho | **godot-debug-menu** (godot-extended-libraries; autor: Calinou, da equipe do Godot) | 1.2.0, nov/2025, **503 linhas** GDScript. Declara: funciona nos renderizadores Forward+, Mobile e **Compatibility**, em projetos exportados (*debug* e *release*); gráficos de FPS e tempo de quadro de CPU e GPU, melhor/pior/média dos últimos 150 quadros | O jogo só mostra "FPS e inimigos" (`hud.gd`, opção de depuração). O teste em celular físico, pendente desde a 0.1, precisa de tempo de quadro e travadas, não só FPS | **REALIZAR PROVA ISOLADA** |
| Depuração | Panku Console | 1.7.9, **jan/2025**, 9,4 MB, console dentro do jogo | Os testes já usam ganchos (`spawn_at`, `start_encounter`, `apply_offer`); um console ajudaria em testes manuais | PESQUISAR FUTURAMENTE |
| Depuração | Debug Draw 3D | C++/GDExtension | Nativo; desenhar áreas já é feito com malhas próprias | **DESCARTAR** |
| Testes | gdUnit4 (7.0.0) e GUT (9.6.1) | Ativos, MIT, GDScript | **Duplicariam** o executor próprio (303 testes, suítes com limite do `gdlint`, ganchos). Migrar seria reescrever os testes | **DESCARTAR** |

### Recursos nativos do Godot que já atendem (sem plugin)

- **Animação e efeitos:** `Tween`, `AnimationPlayer`, `CPUParticles3D` e materiais próprios. Os problemas de efeitos da auditoria visual são de **desenho** (orbes em massa, números empilhados, silhuetas), não de ferramenta. Nenhum plugin resolveria isso melhor que a matriz da 0.10.
- **Save:** o perfil é JSON com versão e migração (v3). É mais seguro que salvar recursos `.tres`, que podem carregar código quando o arquivo vem de fora. **Não há motivo para plugin de save.**
- **Tradução:** `TranslationServer` e a geração de modelos (POT/CSV) do próprio Godot. O jogo hoje tem todos os textos fixos em português, sem `tr()`. Preparar a tradução é uma etapa grande e própria, a decidir pelo proprietário.
- **Desempenho:** a classe `Performance` dá draw calls, objetos e memória. É a base do orçamento de desempenho proposto (bloco B).
- **Áudio:** `AudioServer` (barramentos e volumes) e `AudioStreamPlayer`. É a base do bloco C.

---

## 6. Recomendações fundamentadas

1. **Não integrar nenhuma ferramenta de terceiros agora.** Diálogos, missões, IA, inventário e terreno resolvem problemas que o jogo ainda não tem, ou que já resolve com sistemas próprios testados. Os gatilhos para reabrir cada uma estão no registro.
2. **Ligar GDExtension na Web é uma decisão de arquitetura**, não de ferramenta. LimboAI, Terrain3D, Debug Draw 3D e o Inventory System dependem disso. Se um dia for preciso, fazer **um protótipo só dessa mudança** (tamanho do download, tempo de carga, 3 perfis, celular) antes de qualquer addon nativo.
3. **A próxima etapa de infraestrutura deve reforçar o que existe:**
   - conformidade de licenças;
   - medição de desempenho;
   - áudio com música e volumes.

   São coisas que o jogador sente (música, volume) ou que protegem o projeto (licença, desempenho), sem dependência obrigatória.
4. **Corrigir uma pendência de licença que já existe hoje** (seção 8, risco 1): o jogo publicado não mostra o aviso de licença do Godot.

---

## 7. Proposta consolidada: 0.11-alpha "Fundação técnica: licenças, desempenho e som"

*Estado: `PLANEJADO` · `PROPOSTO_NAO_APROVADO`. Nada daqui foi iniciado.*

Uma etapa só, em 3 blocos que se apoiam, nesta ordem: **A** cria as regras e a conformidade; **B** cria a medição; **C** acrescenta som, já medido por B. Nenhum bloco muda combate, equilíbrio ou save de progresso.

### Bloco A: licenças e política de addons

| | |
|---|---|
| **Finalidade** | Cumprir a licença do Godot (MIT: exige o aviso nas cópias distribuídas) e deixar pronto o caminho seguro para qualquer addon futuro |
| **Sistemas beneficiados** | Menu inicial, publicação, CI |
| **Integrações** | 1) Tela "Licenças" no menu, com o aviso do Godot e dos componentes que ele inclui, lidos do próprio motor (`Engine.get_license_text()`, `Engine.get_copyright_info()`, `Engine.get_license_info()`), mais um arquivo `data/licencas_terceiros.json` para addons futuros. 2) `tools/ci/verificar_gdscript.sh`: o `gdformat` ignora `addons/` (o `gdlint` já só olha `scripts/` e `tests/`). 3) Uma verificação (`tools/`) que falha se uma pasta em `addons/` não tiver licença ou não constar no registro |
| **Dependências e conflitos** | Nenhuma dependência. Conflito possível: espaço no menu em telas estreitas (validar nos 7 tamanhos de `telas_menu`) |
| **Testes** | Suíte nova `licencas`: a tela abre e fecha, mostra o texto do Godot, cabe nas 7 resoluções, Voltar funciona. Teste Python da verificação de addons. Playwright: abrir "Licenças" no perfil celular retrato |
| **Critérios de aceitação** | O aviso do Godot aparece no jogo exportado (Web) nos 3 perfis; o CI recusa addon sem licença; nada muda na partida |

### Bloco B: orçamento de desempenho

| | |
|---|---|
| **Finalidade** | Medir sempre, e do mesmo jeito, o pior caso do jogo, para que nenhuma etapa piore o desempenho sem aviso. Preparar o teste em celular físico |
| **Sistemas beneficiados** | Todos os de desenho (horda, lacaios, decoração, chefe, efeitos); HUD de depuração |
| **Integrações** | 1) **Cena de medição** reproduzível com os ganchos existentes: Necrópole, horda cheia (300), 36 lacaios, chefe ativo e decoração, por 20 s, com posição e sorteio fixos. 2) Coleta pelo `Performance`: draw calls, objetos e memória (números exatos), e tempo de quadro (média e p95, só como referência: o llvmpipe do CI não representa um celular). 3) Playwright nos 3 perfis, gravando um JSON como artefato do workflow. 4) **Prova isolada do godot-debug-menu** em `prototipos/debug_menu/` (o mesmo padrão da 0.10). Só se passar nos critérios ele entra em `addons/`, aberto pela opção de depuração que já existe; se falhar, a alternativa é ampliar o rótulo atual do HUD com tempo de quadro e draw calls (cerca de 80 linhas próprias) |
| **Dependências e conflitos** | O godot-debug-menu registra um autoload e uma ação de teclado (F3): conferir que não colide com os atalhos do jogo. Ele mostra informação técnica: nunca ligado por padrão na produção |
| **Testes** | Suíte `desempenho` (a cena monta o pior caso; a coleta devolve todos os campos; mesma semente dá a mesma contagem de draw calls). Playwright: a medição roda nos 3 perfis sem erro no console. Protótipo: bateria `?auto=1` com JSON, como na 0.10 |
| **Critérios de aceitação** | Orçamento registrado em `docs/TECNICO.md` com valores **medidos** no início do bloco (não inventados), e o CI acusando quando uma mudança passar dele. Para o addon entrar: funciona exportado na Web Compatibility nos 3 perfis, 0 erros no console, custo ≤ 1 ms por quadro e ≤ 1 MB de memória com o painel fechado, licença no bloco A |

### Bloco C: áudio próprio, segunda versão (sem addon)

| | |
|---|---|
| **Finalidade** | Dar ao jogador **música e controle de volume**, as 3 ideias boas do Sound Manager, dentro do `SoundBank`, mantendo o teto de vozes e o intervalo mínimo |
| **Sistemas beneficiados** | `SoundBank`, Configurações, menu, partida (exploração, combate e chefe), biomas |
| **Integrações** | 1) Barramentos Música, Efeitos, Interface e Ambiente criados no código (`AudioServer`). 2) Três controles de volume nas Configurações, com migração (a versão de `GameSettings` sobe; o "Som" liga/desliga continua). 3) `SoundBank.stop(id)`. 4) Música com transição: a `MusicaNativa` do protótipo (dois players e um `Tween`), levada para `scripts/`. 5) Faixas **geradas em código**, como os efeitos, com notas e ritmo próprios: calma na exploração, tensa na horda e no chefe; uma variação por bioma só se couber no orçamento do bloco B |
| **Dependências e conflitos** | Depende de B, para medir o custo de gerar as faixas na abertura (no protótipo: +0,19 MB). Na Web, o som só começa depois do primeiro toque: a música respeita isso |
| **Testes** | Na suíte de som: barramentos existem; volumes aplicados em dB; migração das configurações (v2 → nova); transição (no meio, as duas faixas tocam; no fim, só a nova), com os números que o protótipo já mede; teto de 10 vozes mantido depois de rajadas; `stop()` para um som. Playwright: a música só começa depois do primeiro toque |
| **Critérios de aceitação** | Música trocando sem corte nos 3 perfis; volumes salvos e aplicados; partida sem classe **idêntica** nas 3 simulações de equilíbrio; orçamento do bloco B respeitado. **A música precisa ser ouvida e aprovada pelo proprietário**: teste automático não avalia se o som é bom |

### Ordem e agrupamento

1. **A**, que é pequeno e destrava addons com segurança.
2. **B**: primeiro a medição, depois a prova do godot-debug-menu.
3. **C**, medido por B.

É uma única etapa e um único PR. Os três blocos tratam do mesmo tema (a base técnica que o jogador e o celular sentem), e fragmentar só multiplicaria execuções do CI.

### Fora da etapa, de propósito

Ficam fora diálogos, missões de NPC, IA por árvores, inventário, terreno e tradução, porque não há sistema do jogo esperando por eles. Cada um tem gatilho no registro. As melhorias de legibilidade da matriz visual (avisos atrás de painéis, orbes, números de dano, silhueta dos chefes) são **visuais**, não de infraestrutura. Podem formar a etapa seguinte ou ser antecipadas se o proprietário preferir.

### Testes que valem para a etapa inteira

- `run_tests`, `smoke_test` (3 variantes), `long_simulation` e as 3 simulações de equilíbrio sem mudança;
- testes da Wiki e do site;
- Playwright de QA e de produção nos 3 perfis, com WebGL Mesa/llvmpipe.

### Riscos e alternativas

| Risco | Alternativa |
|---|---|
| O godot-debug-menu falha no Compatibility ou na Web | Ampliar o rótulo de depuração próprio (bloco B, item 4) |
| Música gerada em código soa mal ou cansa | Música desligada por padrão até o proprietário ouvir; volume 0 sem custo |
| Gerar as faixas atrasa a abertura no celular | Gerar sob demanda (só a faixa do bioma) ou encurtar o laço; o bloco B mede |
| Migração das configurações perde preferências | Testes de migração com arquivos das versões antigas (como na v1 → v2) |
| O tempo de quadro no CI varia (llvmpipe) | O orçamento falha só por draw calls e objetos (exatos); o tempo de quadro é só informativo até haver celular físico |
| Uma atualização do addon quebra o jogo | Commit fixo no registro; atualizar é uma tarefa explícita, com protótipo |

---

## 8. Riscos e pendências

1. **Licença do Godot não exibida no jogo publicado.** Isso já acontece hoje, antes de qualquer addon. A licença MIT do Godot pede que o aviso acompanhe as cópias distribuídas, e a documentação oficial do Godot orienta incluí-lo nos créditos. Corrigido pelo bloco A.
2. **Rótulo da versão divergente.** A 0.10 está no ar, mas os textos dizem 0.9. Falta a decisão do proprietário e o texto editorial.
3. **Documentos atrasados no `main`:** `ESTADO_ATUAL`, `CONTINUIDADE` e `ROADMAP` diziam "PR #35 aberto". Os dois primeiros foram corrigidos nesta entrega; o `ROADMAP` fica com o ChatGPT.
4. **Teste em celular físico:** continua adiado, como pede o proprietário, e não bloqueia esta auditoria. O bloco B prepara a medição para quando acontecer.
5. **Bloqueio de som automático em aparelho real:** não reproduzido no Chromium automatizado. Pendente para um aparelho.
6. **Aprovações pendentes da 0.10:** identidade visual, decoração, halo e os vereditos dos dois addons.
7. **Prova isolada do Dialogue & Quest System:** não executada (instalação proibida nesta tarefa).
8. **Loja nova de assets inacessível da nuvem:** registrado; não contornar.
9. **Compatibilidade declarada não é teste:** todas as afirmações de Web e celular sobre ferramentas novas vêm dos autores.

---

## 9. Documentação

### Feito nesta entrega (Claude Code, branch `claude/auditoria-ferramentas-0.10`)

- `docs/ferramentas/AUDITORIA_E_PLANO_INFRAESTRUTURA.md`: este relatório.
- `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`: registro permanente, com o procedimento de pesquisa.
- `docs/IA/ESTADO_ATUAL.md` e `docs/IA/CONTINUIDADE.md`: 0.10 integrada e no ar, a auditoria e onde fica o registro.
- `docs/IA/ENTREGA_PARA_CHATGPT.md`: seção com os fatos desta auditoria.

### Para o ChatGPT, depois da revisão do proprietário

- **Wiki:** uma página de desenvolvimento "Ferramentas avaliadas", resumindo o registro (classificação e motivo em uma linha cada). Atualizar `desenvolvimento/versoes.md` quando o rótulo da 0.10 for decidido.
- **README:** a seção da 0.10 deixa de dizer "não publicada" (o código está no ar), conforme a decisão do rótulo.
- **CHANGELOG:** uma entrada "Documentação: auditoria de ferramentas e plano de infraestrutura" (sem mudança no jogo).
- **ROADMAP:** a 0.10 sai de "Em desenvolvimento"; a 0.11 proposta entra como `PLANEJADO`, se aprovada.

### Quando a 0.11 for aprovada e feita (Claude Code)

- `docs/decisoes/0023`: política de addons (licença, `addons/`, registro, protótipo antes de integrar) e orçamento de desempenho.
- `docs/TECNICO.md`: barramentos, volumes, música e o orçamento medido.
- O relatório da versão, `ESTADO_ATUAL`, `CONTINUIDADE` e `ENTREGA_PARA_CHATGPT`.
- O registro de ferramentas: godot-debug-menu passa a "integrado" ou "descartado", com a evidência.

---

## Fontes

Repositórios originais (lidos no commit indicado no registro):

- **Diálogos e missões:**
  - https://github.com/dialogic-godot/dialogic
  - https://github.com/nathanhoad/godot_dialogue_manager
  - https://github.com/CodingQuests/godot-dialogue-quest-system
  - https://github.com/shomykohai/quest-system
  - https://github.com/TheWalruzz/godot-questify
  - https://github.com/Chevifier/QuestManager
  - https://github.com/nagidev/DialogueNodes
  - https://github.com/hohfchns/DialogueQuest
  - https://github.com/ephread/inkgd
- **IA:**
  - https://github.com/limbonaut/limboai
  - https://github.com/bitbrain/beehave
  - https://github.com/derkork/godot-statecharts
- **Inventário:**
  - https://github.com/peter-kish/gloot
  - https://github.com/expressobits/inventory-system
- **Cenário e terreno:**
  - https://github.com/gaea-godot/gaea
  - https://github.com/TokisanGames/Terrain3D (`doc/docs/platforms.md`)
  - https://github.com/dreadpon/godot_spatial_gardener
  - https://github.com/HungryProton/scatter
- **Áudio:**
  - https://github.com/nathanhoad/godot_sound_manager
  - https://github.com/hugemenace/resonate
- **Desempenho e depuração:**
  - https://github.com/godot-extended-libraries/godot-debug-menu
  - https://github.com/Ark2000/PankuConsole
  - https://github.com/DmitriySalnikov/godot_debug_draw_3d
- **Testes:**
  - https://github.com/MikeSchulze/gdUnit4
  - https://github.com/bitwes/Gut
- **Lojas:**
  - Godot Asset Store (página do Dialogue & Quest System, conhecida só pelo resumo de busca, inacessível da sessão): https://store.godotengine.org/asset/codingquests/dialogue-quest-system/
  - Godot Asset Library: https://godotengine.org/asset-library/
