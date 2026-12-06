# Auditoria técnica: resultados da 0.10 e 0.11, ferramentas e infraestrutura

*Relatório do Claude Code, 06/12/2026, branch `claude/auditoria-ferramentas-infraestrutura`.*

**Nada foi instalado e nenhum código, cena, recurso, configuração ou save do jogo mudou.** Todas as classificações e propostas deste documento são `PROPOSTO_NAO_APROVADO` até o proprietário decidir. As decisões já aprovadas continuam valendo como estão em [`REGISTRO_DE_FERRAMENTAS.md`](REGISTRO_DE_FERRAMENTAS.md).

- **Fonte principal das decisões sobre ferramentas:** o registro, não este relatório. Ver [seção 7](#7-fonte-principal-e-continuidade-por-ia).
- **Documento anterior:** [`AUDITORIA_E_PLANO_INFRAESTRUTURA.md`](AUDITORIA_E_PLANO_INFRAESTRUTURA.md) (05/12/2026). Ele originou a 0.11 e fica como histórico. Este relatório **não repete** o que ele já comprovou; atualiza os fatos e acrescenta o que é novo.

## Sumário

1. [Como a auditoria foi feita](#1-como-a-auditoria-foi-feita)
2. [Auditoria dos resultados da 0.10 e da 0.11](#2-auditoria-dos-resultados-da-010-e-da-011)
3. [Avaliação das ferramentas](#3-avaliação-das-ferramentas)
4. [Matriz de decisão](#4-matriz-de-decisão)
5. [Infraestrutura de dependências proposta](#5-infraestrutura-de-dependências-proposta)
6. [Plano de provas de conceito](#6-plano-de-provas-de-conceito)
7. [Fonte principal e continuidade por IA](#7-fonte-principal-e-continuidade-por-ia)
8. [Decisões que dependem do proprietário](#8-decisões-que-dependem-do-proprietário)
9. [Recomendação para a próxima etapa](#9-recomendação-para-a-próxima-etapa)
10. [Fontes consultadas](#10-fontes-consultadas)

---

## 1. Como a auditoria foi feita

### Estado do projeto conferido

- **`main` real:** `375e108` ("Documentação: sincronizar publicação da 0.11-alpha", PR #40), sobre o merge da 0.11 (`cd37882`, PR #38).
- **Versão oficial:** **0.11-alpha — Fundação técnica**. Confirmada no `wiki-src/site.json` e no `docs/IA/ESTADO_ATUAL.md`. O workflow pós-merge [#47477563449](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47477563449) registrou: "Verificado: jogo (index.html, .js, .pck, .wasm) e Wiki respondem com o commit cd37882".
- **Pull Requests:** nenhum aberto. O #39 (auditoria anterior) foi fechado sem merge porque seu conteúdo já tinha entrado pelo #38.

### Documentos lidos

- README, Wiki (`wiki-src/`), `docs/CHANGELOG.md`;
- `docs/IA/` (estado, continuidade, entrega);
- relatórios `docs/versoes/0.10-alpha/` e `docs/versoes/0.11-alpha/`;
- decisões 0022 e 0023;
- registro e auditoria de ferramentas;
- `prototipos/*/README.md`.

### Ferramentas

Uma **cópia rasa do repositório original** de cada ferramenta (11 repositórios), baixada só para leitura numa pasta temporária, fora do projeto. Dela saíram:

- licença (arquivo do repositório, não página de loja);
- último commit e data;
- versão do `plugin.cfg`;
- código nativo (`.gdextension`, `.cpp`) ou C# (`.cs`);
- uso de threads;
- versão do Godot e renderizador do projeto de exemplo;
- o que a documentação do autor diz sobre Web, Android e Compatibility.

### Medições novas desta sessão (sem mudar o jogo)

Feitas com scripts temporários fora do repositório, no executável Godot 4.7.2 da sessão:

- custo de montar o `SoundBank`;
- custo e memória de gerar cada peça de música;
- tamanho dos templates Web com e sem suporte a GDExtension (nos templates oficiais 4.7.2 instalados);
- a variação das medições de desempenho do CI nas **5 rodadas que já existiam** (nenhum workflow novo foi disparado).

### O que **não** foi feito, de propósito

- Nenhum addon foi instalado nem executado.
- Nenhum experimento já concluído foi repetido: ProtonScatter, Sound Manager e godot-debug-menu já têm resultados suficientes.
- Não houve teste em aparelho físico.

### Limitações de acesso (registradas, não contornadas)

- A API da Godot Asset Library (`godotengine.org/asset-library/api`) e a documentação oficial (`docs.godotengine.org`) respondem **403** pelo proxy desta sessão.
- A loja nova (`store.godotengine.org`) também não abre daqui (já registrado na auditoria anterior).
- Por isso, o que se afirma sobre o Godot vem dos **templates e do executável oficiais instalados** e do comportamento já medido no CI, não das páginas de documentação.

### Como ler a evidência

| Tipo | Significado |
|---|---|
| **Teste automático** | suítes GDScript (`tests/`), smoke, simulação longa, testes Python |
| **Teste de navegador** | Playwright no Chromium com WebGL 2 por software (Mesa llvmpipe), 3 perfis emulados |
| **Medição** | números da cena de estresse ou de scripts de medição |
| **Validação humana** | uma pessoa jogou, ouviu ou olhou num aparelho real |
| **Declaração do autor** | o que o README ou a documentação da ferramenta afirma; **não** é teste nosso |

**Celular emulado não é celular físico.** Nenhuma validação humana em aparelho físico foi registrada até hoje.

---

## 2. Auditoria dos resultados da 0.10 e da 0.11

### 2.1 Tabela consolidada

| Área | O que foi feito | Evidência encontrada | Resultado | Pendências |
|---|---|---|---|---|
| **0.10 · Auditoria visual** | 107 capturas reais em 3 perfis; 7 perguntas; matriz de melhorias; identidade "Ecos sobre a penumbra" | `docs/versoes/0.10-alpha/ESTUDO_VISUAL.md`, `capturas/`, `tests/captura_telas.gd` | **APROVADO COM RESSALVAS**: o diagnóstico é sólido; a identidade visual é proposta | Identidade `PROPOSTO_NAO_APROVADO`. Itens da matriz não feitos: avisos atrás dos painéis, orbes em massa, números de dano empilhados, silhueta igual dos chefes |
| **0.10 · Decoração dos biomas** (`BiomeDecor`) | MultiMesh por peça, sem colisão, semente própria, dados em `biomas.json` | 8 testes em `ambiente_visual`; smoke com classe (285 peças em 3 MultiMesh no Brejo, 247 em 4 na Necrópole); equilíbrio sem classe idêntico à 0.9; publicado | **APROVADO COM RESSALVAS** | Fica por cima das áreas de perigo; sem sombra; troca de peças na borda do bloco. Design `PROPOSTO_NAO_APROVADO`. Sem validação humana |
| **0.10 · Halo do chefe** | Halo que respeita "Efeitos reduzidos" | testes `ambiente_visual`; publicado | **APROVADO COM RESSALVAS** | Cor única (magenta) para os 6 chefes |
| **0.10 · Prova ProtonScatter** | Protótipo isolado, medido no computador e no Chromium (3 perfis) | `prototipos/protonscatter/`, `PROTONSCATTER.md` | **REPROVADO** para o jogo (custa mais e não entrega mais) | Nenhuma. Decisão aprovada: descartar |
| **0.10 · Prova Sound Manager** | Protótipo isolado, medido no computador e no Chromium (3 perfis) | `prototipos/sound_manager/`, `0.10-alpha/AUDIO.md` | **REPROVADO** (não troca música gerada em código; players sem teto) | Nenhuma. Substituído pelo áudio próprio da 0.11 |
| **0.10 · Arquitetura** | Nada funcional removido; partida sem classe idêntica | `balance_simulation.gd` nos 3 modos | **APROVADO** | — |
| **0.11 · Manifesto e tela Licenças** | `data/licencas.json`; tela lendo o manifesto e o motor | suíte `fundacao_tecnica`, `telas_menu`; publicado | **APROVADO** | Licença pública do jogo: decisão do proprietário |
| **0.11 · Verificação de dependências** | `verificar_dependencias.py`, local e no CI | 17 testes Python; passo do CI verde em todas as rodadas; barrou 3 capturas sem origem durante a 0.11 | **APROVADO** | — |
| **0.11 · Cena de estresse** | Cenário fixo (Necromante, Necrópole, horda 240, chefe, ~20 lacaios), fora da build publicada | `fundacao_tecnica`; execução nativa e no Chrome (3 perfis); `verificar_producao.sh` confere a exclusão | **APROVADO COM RESSALVAS** | Cobre **um** cenário. Não exercita outras classes, muitos projéteis, efeitos elementais em massa nem outros biomas |
| **0.11 · Métricas e comparador** | Tempo de quadro (média, P50/P95/P99, 1% pior), draw calls, objetos, entidades; avisos e falhas | 11 testes Python; comparação no CI | **APROVADO COM RESSALVAS**: as regras de contagem são boas; as de tempo são frágeis no CI | Ver 2.3: o tempo varia 1,68× entre rodadas idênticas do CI |
| **0.11 · Linha de base no navegador** | `docs/versoes/0.11-alpha/desempenho/linha_de_base.json`, tirada do CI | 5 rodadas do CI com o mesmo código | **INCONCLUSIVO** como orçamento de tempo; **APROVADO** para draw calls e objetos | Recalibrar a regra de tempo (proposta em 5.4) |
| **0.11 · Áudio: barramentos e volumes** | Música, Efeitos (com Ambiente), Interface; 0–100%; salvos; "Som" cala tudo | 13 testes `audio` (com RMS medido no barramento); migração v1/v2 → v3 testada | **APROVADO COM RESSALVAS** | Ninguém ouviu num aparelho real |
| **0.11 · SoundBank v2** | 13 categorias, players fixos (10 + 3 + 1), `register()` e `stop_all()` | testes `audio`; medido nesta sessão: 144 ms para montar 20 sons (334 KB) na primeira vez, depois cache | **APROVADO** | Custo de abertura cresce ~7 ms por som novo (no computador da sessão) |
| **0.11 · Música adaptativa** | 5 peças geradas por código, 8 estados, camadas, transição cruzada, retomada, prioridade, ducking | testes `audio`; smoke (estado "combate_intenso", ≤ 2 decks); medido nesta sessão: 3,6 s de CPU e 10,9 MB | **APROVADO COM RESSALVAS** (técnica) | **Música `PENDENTE_DE_APROVACAO`** (escuta do proprietário). Custo cresce em linha com cada peça nova (2.2) |
| **0.11 · Sala de música** | Demonstração no menu | testes `audio`, `telas_menu`; publicada | **APROVADO COM RESSALVAS** | Validação humana pendente |
| **0.11 · Prova godot-debug-menu** | Protótipo isolado, nativo e Chrome | `prototipos/debug_menu/README.md` | **REPROVADO** para o jogo | Nenhuma |
| **Celular físico** (as duas versões) | — | nenhuma | **NÃO TESTADO** | Teste humano em pelo menos um Android e, se possível, um iPhone |
| **Android exportado (APK)** | — | nenhuma; o jogo só é exportado para Web | **NÃO TESTADO** | Fora do escopo atual |
| **Memória na Web** | — | o release não informa; o CI anota `performance.memory` do Chromium (aproximado) | **INCONCLUSIVO** | Medir carga e memória de forma comparável (5.4) |

### 2.2 A estrutura aguenta o crescimento?

**Ter a funcionalidade não é o mesmo que ela escalar.** A tabela separa o mecanismo existente do que foi de fato comprovado.

| Crescimento | Mecanismo atual | O que foi comprovado | Avaliação |
|---|---|---|---|
| **Mais personagens, armas e habilidades** | Conteúdo em `data/*.json`, validador de conteúdo, comportamentos reaproveitáveis | 12 classes, 36 subclasses, 6 biomas e 6 chefes passam pelos testes de conteúdo e pelos smoke tests | **Escala bem** no formato. Cada comportamento novo ainda exige código e teste |
| **Mais inimigos na tela** | Horda em vetores (não um nó por inimigo), teto `max_enemies = 300`, até 5 causando dano de contato | 240 inimigos estáveis no CI e na sessão; draw calls estáveis (~99) | **Escala até o teto**, que é proposital. Desempenho em celular **não comprovado** |
| **Mais efeitos simultâneos** | Tetos em todo sistema: 600 entidades de habilidade, 160 efeitos de chão, 400 orbes, 240 projéteis inimigos, 256 do jogador, 24 reações por quadro, 6 anéis por quadro | Os tetos existem e há testes de alguns; a cena de estresse usa as 5 armas do Necromante | **INCONCLUSIVO**: nenhum cenário mediu os tetos de efeitos cheios ao mesmo tempo |
| **Chefes com padrões complexos** | `BossController` (558 linhas) com estados e fases em `data/chefes.json`; até 2 chefes | 6 chefes, 3ª fase, Ritual; testes `necropole` | **Escala** enquanto o chefe usar ataques existentes. Um padrão novo é código no controlador, que ainda tem folga |
| **Invocações e lacaios** | `MinionArmy` com teto de 36, renderizador de 48, comportamentos em `MinionBehaviors` | ~20 lacaios na cena de estresse | **Ressalva de manutenção:** `minion_army.gd` tem **947 linhas**, e o limite do `gdlint` é **1.000**. Regras novas exigem dividir o arquivo |
| **Mais tipos de inimigo** | `EnemyManager` + `EnemyTypes`, comportamentos em dados | 12 comportamentos em uso (`data/inimigos.json`) | **Ressalva de manutenção:** `enemy_manager.gd` tem **927 linhas** e já está no limite de **20 métodos públicos** |
| **Mais biomas** | Decoração, eventos, ambiente e som em dados (`biomas.json`) | 6 biomas | **Escala** no formato de dados. A música é o gargalo, se cada bioma ganhar trilha própria (próxima linha) |
| **Mais músicas e transições** | `MusicSynth` gera tudo ao abrir o jogo (8 ms por quadro no menu, 2,5 ms na partida), guarda tudo em memória | Medido nesta sessão: trilha 1,2 s e 6,7 MB; chefe 0,9 s e 1,9 MB; evento 0,8 s e 1,1 MB; vitória 0,3 s e 0,5 MB; derrota 0,4 s e 0,7 MB. **Total: 3,6 s de CPU e 10,9 MB** | **Não escala sem ajuste.** O custo cresce em linha reta: uma trilha por bioma (6 biomas) somaria cerca de +6 s de CPU e +40 MB. Num celular, a geração é mais lenta (não medida) |
| **Mais efeitos sonoros** | Sons gerados ao abrir o jogo, 10 vozes fixas com intervalo mínimo por som | 144 ms para 20 sons; vozes fixas testadas | **Escala** bem até dezenas de sons. Centenas pediriam geração sob demanda |
| **Smartphones de diferentes capacidades** | Escala de interface, "Efeitos reduzidos", tetos fixos, exportação sem threads | Só emulação (Chromium + renderização por software): 9 a 14 FPS nos perfis de celular do CI, que desenham 6,6× mais pixels que o perfil computador | **NÃO TESTADO** em aparelho. Não há ajuste automático de qualidade por capacidade do aparelho |

### 2.3 Achado: o tempo de quadro do CI varia demais para servir de orçamento rígido

Rodadas do perfil computador (QA exportado, Chrome, Mesa llvmpipe, horda de 240), **todas estáveis** (CV entre 1,1% e 2,6%):

| Workflow | Commit | Mudou o jogo? | FPS | Quadro médio | Comparação |
|---|---|---|---|---|---|
| [47470467743](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47470467743) | `9d723d3` | — | 24,8 | 40,4 ms | (sem linha de base) |
| [47472929509](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47472929509) | `50f4883` | não | 19,3 | 51,9 ms | **linha de base** |
| PR #38, última rodada | `8693043` | não | 22,0 | 45,5 ms | aprovado, 0 avisos |
| [47477563449](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47477563449) | `cd37882` (merge) | não | 15,3 | 65,2 ms | aprovado, **2 avisos** |
| [47512459955](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47512459955) | `375e108` (só docs) | não | 14,8 | 67,7 ms | aprovado, **6 avisos** |

- **Fato:** o mesmo jogo variou de 14,8 a 24,8 FPS (1,68×) entre máquinas do GitHub. As draw calls ficaram iguais (99) e a horda chegou a 240 em todas as rodadas.
- **Consequência:** se a linha de base tivesse saído da rodada mais rápida, a rodada mais lenta (+68% no tempo de quadro) **reprovaria** o CI sem nenhuma mudança no jogo. Hoje isso só não acontece porque a linha de base caiu numa rodada intermediária.
- **O que continua confiável:** draw calls, objetos, entidades e o cenário (horda ≥ 90%). Esses números não dependem da máquina.
- **Proposta (5.4):** tempo de quadro no CI só como **aviso**, ou normalizado por uma calibração medida na mesma rodada. Nada foi mudado nesta etapa.

### 2.4 O que pode ser aproveitado diretamente

- **Protótipo isolado** (decisão 0022): já é o padrão de teste de ferramentas e funcionou três vezes. Ver 5.3.
- **Cena de estresse e comparador:** base para qualquer prova de desempenho de ferramenta. Basta medir o protótipo com o mesmo cenário.
- **Manifesto + verificação automática:** já separa jogo, ferramentas de desenvolvimento e protótipos, e reprova o que não está registrado.
- **Linha de depuração do HUD** ("FPS e inimigos" em Configurações): diagnóstico ao vivo que **já funciona por toque, no navegador e no celular**. Nenhuma ferramenta avaliada oferece isso.
- **`tests/captura_telas.gd`:** capturas reais nos 3 perfis para qualquer mudança visual.

### 2.5 Melhorias que não exigem refazer nada

Todas são propostas; **nada foi implementado**.

1. **Regra de tempo do CI:** trocar a falha por aviso, ou normalizar por calibração (5.4).
2. **Mais cenários na cena de estresse:** por exemplo, "efeitos cheios" (classe elemental com reações) e "projéteis". Hoje há um só.
3. **Música sob demanda:** gerar só as peças do bioma da partida e liberar as outras, **antes** de acrescentar trilhas por bioma.
4. **Tempo de geração da música no navegador:** a cena de estresse pode anotar quanto a geração demorou. Hoje isso só foi medido no executável nativo.
5. **Linha de depuração do HUD:** acrescentar draw calls e o P95 dos últimos segundos. Seria uma alternativa nativa a HUDs de terceiros, já com toque.
6. **Dividir `minion_army.gd` e `enemy_manager.gd`** antes da próxima etapa que mexer neles, pelo limite do `gdlint`.
7. **Corrigir a "Versão anterior"** no `ESTADO_ATUAL.md` (dizia 0.9; é 0.10). **Feito nesta branch**, porque é só documentação.

---

## 3. Avaliação das ferramentas

Abreviações:
- **DA** = declaração do autor (não testado por nós);
- **T** = testado por nós.

Os commits foram lidos em 06/12/2026.

**Fato comum a todas:** a nossa exportação Web é **sem threads e sem GDExtension** (`export_presets.cfg`: `variant/thread_support=false`, `variant/extensions_support=false`). Nos templates oficiais 4.7.2, ligar GDExtension sem threads troca o template:

| Template | Arquivos `.wasm` |
|---|---|
| `web_nothreads_release` (atual) | `godot.wasm` de 39,5 MB |
| `web_dlink_nothreads_release` | `godot.side.wasm` de 44,1 MB + `godot.wasm` de 1,5 MB |

São **+6,1 MB** antes da compressão (cerca de +15%), mais o `.wasm` de cada extensão.

### 3.1 Dialogic 2

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Diálogos estilo romance visual: personagens, retratos, linhas do tempo, escolhas, variáveis, eventos, save próprio | README do repositório |
| Versão / atividade | `2.0-Alpha-21 WIP (Godot 4.5+)`, commit `a16087f` de 19/11/2026. Ativo | `addons/dialogic/plugin.cfg`, git |
| Licença / custo | MIT / gratuito | `LICENSE` |
| Godot 4.7.2 / GDScript | Declara 4.5+; 273 arquivos `.gd`, sem C++ nem C# | `plugin.cfg`; contagem |
| Web / Android | Nada declarado no README. Usa `Thread` em 2 arquivos (precisa conferir se há modo sem thread) | leitura do código |
| Maturidade | "During the Alpha and Beta version stages, code may change at any Dialogic Release" | README, linha 85 |
| Integração | Pesada: interface, save, variáveis e estilos próprios, que duplicariam os nossos (`GameSettings`, perfil, `UiStyle`) | leitura do código |

**Potencial no jogo:**
- **Diálogos, personagens e retratos:** bom.
- **Escolhas e ramificações:** bom.
- **Missões e NPCs:** indireto, por variáveis.
- **Eventos durante a partida:** ruim. Ele assume uma cena de diálogo que toma a tela, o que não combina com uma partida de horda.
- **Narrativa persistente:** tem save próprio, que seria um segundo save ao lado do nosso.

**Risco de dependência: alto.** É um framework de narrativa inteiro, e os diálogos ficam presos ao formato dele (linhas do tempo `.dtl`).

### 3.2 Dialogue Manager e a comparação com o Dialogic 2

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Diálogos em texto (`.dialogue`), com condições, mutações (chamadas a GDScript), traduções e balões de exemplo | README, `docs/` |
| Versão / atividade | `4.2.0`, commit `4ff126b` de **05/12/2026** (mudou desde a auditoria anterior, `25ec764`). Muito ativo | `plugin.cfg`, git |
| Licença / custo | MIT / gratuito | `LICENSE` |
| Godot 4.7.2 / GDScript | Projeto de exemplo em 4.7; 80 `.gd`; 15 `.cs` só no *wrapper* opcional de C# | `project.godot`; contagem |
| Web / Android | Nada declarado no README. Sem `Thread` | leitura do código |

**Comparação direta:**

| Critério | Dialogic 2 | Dialogue Manager | Nativo (próprio) |
|---|---|---|---|
| Recursos | Mais completo (retratos, linhas do tempo, editor visual) | Diálogo, condições, mutações, tradução | Só o que construirmos |
| Manutenção | Alfa; pode quebrar entre versões | Estável (v4), autor ativo | Nossa |
| Flexibilidade | Alta, mas dentro do modelo dele | Alta: o texto é nosso e a interface também | Total |
| Integração com GDScript | Por variáveis e sinais do Dialogic | Direta: as condições e mutações chamam o nosso código | Direta |
| Estrutura | Linhas do tempo em recurso próprio | Arquivo de texto legível, fácil de revisar em PR e de gerar por IA | JSON em `data/` (como missões e conteúdo) |
| Escolhas e condições | Sim | Sim | A construir |
| Web / celular | Não declarado; usa `Thread` | Não declarado; sem `Thread` | Igual ao jogo (testado) |
| Licença | MIT | MIT | — |
| Desempenho | Não medido | Não medido (leve pelo desenho) | Sob nosso controle |
| Dependência arquitetural | Alta (save, interface, estilos) | Baixa: interface e save continuam nossos | Nenhuma |

**Conclusão:** para Crônicas de Eudora, o **Dialogue Manager** tem o melhor custo-benefício entre as duas ferramentas: menos acoplamento, texto versionável e estável.

- **Hoje o jogo não tem diálogos nem NPCs.** Nenhuma das duas resolve um problema atual.
- Para diálogos curtos (falas de chefe, avisos de evento), a solução **nativa** com JSON em `data/` basta e segue o padrão do projeto.

**Recomendação:**
- **Dialogue Manager:** MANTER EM OBSERVAÇÃO (prova isolada quando houver cidade/NPCs).
- **Dialogic 2:** PESQUISAR FUTURAMENTE.
- **Até lá:** UTILIZAR SOLUÇÃO NATIVA.

### 3.3 Dialogue & Quest System (CodingQuests)

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Diálogos em grafo de recursos e missões com objetivos, pré-requisitos, objetivos opcionais, recompensas e conclusão automática; barramento global `GameEvents`; `serialize()` / `deserialize()` em JSON; editor visual | README |
| Versão / atividade | `1.0.0`, commit `440dac3` de 08/10/2026. **O repositório tem um único commit**; parado há 2 meses | `plugin.cfg`, git |
| Licença / custo | MIT (código); sprites da demonstração CC0 / gratuito | `LICENSE`, README |
| Godot 4.7.2 / GDScript | "Tested on Godot 4.7.2 stable on Windows" (DA); 32 `.gd`, sem C++/C#, sem `Thread` | README, contagem |
| Web / Android | Não declarado. Projeto em Compatibility (DA) | README, linha 51 |
| Riscos | 3 autoloads, um deles `DialogueManager`, **o mesmo nome do Dialogue Manager**; um só commit, sem histórico de manutenção | README |

**Potencial:**
- **Missões, objetivos e cadeias:** bom; é o mais completo dos lidos para missões de NPC.
- **Requisitos e recompensas:** sim.
- **NPCs e diálogos condicionais:** sim.
- **Persistência:** JSON próprio, que precisaria de ponte para o nosso perfil.
- **Missões atuais do jogo:** **não** servem. Elas são objetivos da partida (`data/missoes.json`), não missões de NPC.

**Vale uma prova isolada?** Sim, **mas só quando uma etapa com missões de NPC for aprovada**. Hoje o jogo não tem o problema que ela resolve. Escopo mínimo em 6.2.

**Recomendação:** TESTAR EM PROVA ISOLADA, **condicionada** a uma etapa de NPC aprovada (mantém a decisão aprovada).

### 3.4 LimboAI

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Árvores de comportamento (BT) e máquinas de estado hierárquicas (HSM), com editor e depurador visual | README |
| Versão / atividade | Série 1.8 (GDExtension para Godot 4.6+), commit `267f061` de 29/11/2026. Muito ativo | README "Supported Godot versions", git |
| Licença / custo | MIT; arte da demonstração CC BY 4.0 / gratuito | `LICENSE.md` |
| Godot 4.7.2 / GDScript | C++ (82 `.cpp`). Usável como módulo (motor recompilado) ou **GDExtension**. As tarefas podem ser escritas em GDScript | README; `getting-limboai.rst` |
| Web | **Fato novo:** o `limboai.gdextension` aponta builds Web **sem threads** (`liblimboai.web.template_release.wasm32.nothreads.wasm`), e o CI do autor compila Web (DA). Exige ligar `extensions_support` na nossa exportação: template `dlink`, +6,1 MB de `.wasm` do motor (medido nos templates) + o `.wasm` da extensão. **Nunca testado por nós** | `gdextension/limboai.gdextension`, `.github/workflows/gdextension.yml` |
| Android | Builds Android no CI do autor (DA) | `.github/workflows/android.yml` |
| Limitação | "GDExtension version is ... somewhat limited in features" (DA) | `getting-limboai.rst` |

**Arquitetura atual:**
- **Horda:** a horda (até 300) é processada **em vetores** no `EnemyManager`, não como um nó por inimigo. Uma BT por inimigo ("um `BTPlayer` por agente") **não serve** para ela, e trocaria o desenho que mantém a horda leve.
- **Chefes:** os chefes (`BossController`) já têm máquina de estados testada, com fases em dados.
- **Elites e invocadores:** usam comportamentos em dados.
- **Lacaios:** têm `MinionBehaviors`.
- **Grupo:** o comportamento de grupo (falange, caçadores) já existe como comportamento de inimigo.

**Resolveria um problema real?** **Não hoje.** Ajudaria se um chefe ou NPC precisar de decisões que o `enum` + dados não comporte. Ainda assim custaria +6 MB por jogador e uma mudança de arquitetura na exportação.

**Recomendação:** MANTER EM OBSERVAÇÃO. **Agora:** UTILIZAR SOLUÇÃO NATIVA.

**Para reabrir:**
- um chefe ou NPC aprovado que o `BossController` não comporte;
- **e** uma prova "GDExtension na Web" aprovada: tamanho, carga, 3 perfis e celular.

Se GDExtension não for aceito, Beehave ou State Charts (GDScript puro) já estão no registro como alternativas.

### 3.5 Gloot

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Inventário (lista, grade, peso), slots de equipamento, protótipos de item em JSON, interface pronta | README |
| Versão / atividade | `3.0.2`, commit `6b09b87` de **14/07/2026** (quase 5 meses sem commit) | `plugin.cfg`, git |
| Licença / custo | MIT / gratuito | `LICENSE` |
| Godot / GDScript | Projeto em 4.7; 62 `.gd`; sem C++/C#/`Thread` | contagem |
| Web / Android | Não declarado | — |

**Comparação com o que existe:** o jogo já tem `Equipment`, raridades, afixos, conjuntos (Ossário), únicos, recompensas e persistência no perfil, tudo em dados e testado. O Gloot **não gera saque, afixos nem raridades**; ele organiza itens em contêineres.

Trocar seria reescrever sistemas que funcionam, sem vantagem concreta demonstrada.

**Recomendação:** UTILIZAR SOLUÇÃO NATIVA (equivale ao "DESCARTAR" aprovado). **Reabrir se** um inventário em grade ou com peso for aprovado.

### 3.6 Gaea

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Geração procedural por grafo de nós (ruído, regras, distribuição), saída em TileMap/GridMap | README |
| Versão / atividade | **`v2.0.0-beta6`**, commit `79461f6` de 18/10/2026. "Gaea 2.0 is currently in early development, and may not yet be optimized for larger, more complex projects" | `plugin.cfg`; README, linha 14 |
| Licença / custo | MIT / gratuito | `LICENSE` |
| Godot / GDScript | Projeto em 4.7 **Forward Plus**; 166 `.gd`; usa `Thread` em 3 arquivos | `project.godot`; contagem |
| Web / Android | Não declarado; o uso de `Thread` precisa de modo alternativo na nossa Web | leitura do código |

**Comparação com o que existe:**
- O mundo atual é plano e infinito, montado em blocos durante a partida (`BiomeDecor`, `WorldObstacles`) com semente própria e tetos por bloco.
- O Gaea gera mapas finitos de grade.
- Para biomas abertos, ele não acrescenta o que já fazemos. Para **masmorras** (salas e corredores), poderia ajudar.

**Recomendação:** PESQUISAR FUTURAMENTE. **Reabrir se** mapas com salas e corredores forem aprovados.

### 3.7 Terrain3D

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | Terreno 3D grande por clipmap: relevo, pintura de texturas, colisão, instâncias | README, `doc/docs` |
| Versão / atividade | `1.2.0-dev`, commit `69699ff` de 21/11/2026. Ativo | `plugin.cfg`, git |
| Licença / custo | MIT / gratuito | `LICENSE.txt` |
| Godot / GDScript | C++ / GDExtension (15 `.cpp`); exemplo em 4.6 | contagem |
| Compatibility | "fully supported since Terrain3D 1.0 and Godot 4.4" (DA) | `doc/docs/platforms.md` |
| Web | "web exports are very experimental. We have had success on some platforms" (DA) | `doc/docs/platforms.md`, seção WebGL |
| Android | "reported to work. It is still a bit experimental"; alguns aparelhos não suportam bem texture arrays (DA) | idem, seção Android |

**Comparação com a abordagem atual:**
- O chão é plano, visto de cima por câmera ortográfica, com decoração e obstáculos gerados em código.
- Relevo quase não aparece nesse ângulo.
- O Terrain3D traria GDExtension, texturas grandes (VRAM no celular) e um terreno feito no editor, enquanto o nosso é gerado na partida.

**Recomendação:** DESCARTAR para o alvo atual (mantém a decisão aprovada). **Reabrir se** houver uma versão nativa (computador/Android) com relevo aprovado.

### 3.8 FrameGauge (nova nesta auditoria)

**Existem dois projetos com esse nome.** O que interessa é `FN1p/FrameGauge` ("FrameGauge Free", da PFT Studio), um addon de Godot.

O outro, `aiwentongxue/FrameGauge`, é outra coisa:
- é um gravador de telemetria para macOS em Swift;
- não tem arquivo de licença;
- **não é um addon de Godot**;
- não se aplica.

| Item | Fato | Fonte |
|---|---|---|
| Finalidade | HUD de desempenho ao vivo (25 métricas, gráficos), gravação de sessões, análise de picos com contexto, histórico e comparação, exportação CSV/JSON/HTML, contadores do sistema no Windows/Linux | README |
| Versão / atividade | **`0.9.11` beta**, commit `16c1de1` de 30/11/2026. Repositório **criado em 26/11/2026**; 1 estrela; um estúdio; "Developed with AI-assisted coding" (DA) | `plugin.cfg`, API de busca do GitHub, README |
| Licença / custo | MIT, "no account, paid tier or network service required" / gratuito | `LICENSE`, README |
| Godot 4.7.2 / GDScript | "tested with Godot 4.7.2" (DA); 29 `.gd`, ~3.050 linhas, 264 KB; sem C++/C# | README, contagem |
| Web / celular | "Earlier Godot versions, mobile/web ... release-export behavior ... are not fully validated" (DA). Atalhos só de teclado (F9, Alt+F9); **sem toque** | README, "Compatibility & validation"; leitura do código |
| Produção | Desliga sozinho em build de release, salvo a opção `allow_release` (`runtime.gd`, linha 146). A nossa build de QA na Web é exportada como **release**: lá ele também ficaria desligado sem essa opção | código |
| Threads e processos | `Thread` e `OS.create_process` (PowerShell) só nos contadores de Windows, desligados por padrão e só em debug | `host_worker.gd`, `windows_metrics.gd` |
| Autoload | `PFTBenchmark` | README |

**Comparação com a medição própria da 0.11:**

| Recurso | Medição própria (0.11) | FrameGauge |
|---|---|---|
| FPS, tempo de quadro, P50/P95/P99, 1% mais lentos | Sim | Sim |
| Draw calls, objetos, primitivas | Sim | Sim |
| Entidades do jogo (inimigos, lacaios, efeitos) | **Sim** | Não (não conhece o jogo) |
| Cenário fixo e reproduzível | **Sim** (cena de estresse) | Não: grava o que você jogar |
| Rodar no CI, no navegador, nos 3 perfis | **Sim** | Não declarado |
| Linha de base versionada e comparação com regras | **Sim** | Compara duas sessões à mão |
| HUD ao vivo com gráfico | Só a linha "FPS e inimigos" | **Sim**, completo |
| Contexto de picos (o que aconteceu no pico) | Não | **Sim** |
| Relatório HTML / CSV | JSON e Markdown | Sim |
| Toque / celular | Linha de depuração por toque | Não |

**Conclusão:** **duplica** o que importa para nós (medição reproduzível no CI e no navegador). **Complementa** em um ponto: diagnóstico ao vivo no computador, com gráfico e contexto de picos.

Pesa contra:
- é muito novo (10 dias de repositório, beta);
- não foi validado na Web nem no celular;
- não tem toque.

**Recomendação:** MANTER EM OBSERVAÇÃO. **Alternativa nativa:** ampliar a linha de depuração do HUD (melhoria 5 em 2.5).

**Reabrir se:**
- sair a versão 1.0 com Web validada pelo autor;
- **ou** o desenvolvimento precisar de análise de picos no computador que a cena de estresse não dê.

Uma prova isolada seria barata (só GDScript), mas hoje não há problema que ela resolva.

### 3.9 godot-debug-menu

**Já testado em prova isolada na 0.11. Não refeito.** Commit `ff12461` (1.2.0) continua o mais recente (19/11/2025): nada mudou desde a prova.

| Recurso pedido | Resultado da prova (T) ou leitura |
|---|---|
| Menu de depuração / atalhos | Só F3 (teclado). Sem toque (T) |
| Informações de desempenho | FPS, tempo de quadro e gráficos funcionam; **CPU/GPU ficam em 0 na Web sem threads** e o hardware em "Loading..." para sempre (T) |
| Visualização de variáveis / inspeção de sistemas | **Não tem** (não é um inspetor) |
| Desativar em produção | Possível (autoload removível), mas exigiria cuidado no preset |
| Web / celular | Funciona parcialmente na Web; ilegível no celular (T) |
| Custo | Painel detalhado: −7% (nativo) a −14% (Web retrato) de FPS; +70 draw calls (T) |

**Melhoraria o processo?** Não de forma significativa. A cena de estresse dá números reproduzíveis, e a linha de depuração dá o diagnóstico ao vivo com toque.

**Recomendação:** DESCARTAR (mantém a decisão aprovada). **Reabrir se** a Web passar a ter threads, ou se houver diagnóstico numa build nativa.

### 3.10 Godot Asset Library (pesquisa permanente)

Não é uma ferramenta: é uma **fonte**. O procedimento permanente já está no registro ("Procedimento de pesquisa"). Esta auditoria propõe o filtro abaixo para cada categoria pedida.

**Filtro em 3 etapas (aplicar em ordem; parar no primeiro "não"):**

1. **Eliminatórios** (qualquer "não" descarta):
   - licença permissiva conferida **no repositório** (MIT, Apache-2.0, BSD, Zlib, CC0, CC BY); nunca "NC" nem "ND";
   - sem custo, conta ou serviço externo;
   - versão para Godot 4.x, com commit nos últimos 12 meses;
   - código-fonte disponível.
2. **Compatibilidade** (cada "não" = prova isolada obrigatória antes de qualquer uso):
   - GDScript puro, sem `.gdextension`, `.cpp` ou C#;
   - sem `Thread` obrigatória (ou com modo sem thread);
   - roda no Compatibility;
   - autoloads sem conflito de nome.
3. **Valor:**
   - resolve um problema **atual** do jogo;
   - não duplica sistema próprio;
   - tamanho na exportação proporcional ao benefício;
   - o jogo sobreviveria se o projeto fosse abandonado (dá para copiar ou trocar).

**Categorias e onde costuma haver valor para nós:**

| Categoria | Expectativa | Observação |
|---|---|---|
| Ferramentas de desenvolvimento (editor) | **Alta** | Não vão para o jogo publicado; risco baixo. Ex.: importadores, validadores |
| Recursos gratuitos (arte, som, fontes CC0) | Média | Exigem decisão do proprietário (pendente desde a 0.10: aceitar arte/música externa CC0?) e registro em `data/licencas.json` |
| Interface, animação, utilitários | Baixa a média | O jogo tem `UiStyle`, `UiLayout` e tetos próprios |
| Áudio | Baixa | Áudio próprio novo; duas provas já mostraram incompatibilidade com som gerado em código |
| Desempenho | Baixa | Medição própria cobre; ver FrameGauge |
| Geração procedural | Baixa hoje | Ver Gaea, ProtonScatter |

**Limitação desta sessão:** a API da Asset Library respondeu 403 pelo proxy. A busca no GitHub (`search/repositories`) funcionou e foi usada para achar o FrameGauge.

### 3.11 Phantom Camera

**DESCARTADO definitivamente** pelo proprietário na 0.11. Motivo registrado: `camera_rig.gd` atende (câmera ortográfica, retrato e paisagem, testada) e não havia argumento novo.

Só para o registro, sem reabrir: a versão atual é `0.12.1.1`, commit `eca3b05` de 03/12/2026, MIT, com 13 arquivos C# opcionais.

---

## 4. Matriz de decisão

Legenda:
- ✅ = atende (com fonte);
- ⚠️ = atende com ressalva;
- ❌ = não atende;
- **?** = sem evidência (não testado e não declarado).

"Web" e "Android" sem teste nosso valem só como declaração do autor.

| Ferramenta | Godot 4.7.2 (crítica) | Web (crítica) | Android/mobile (crítica) | Licença (crítica) | Desempenho (crítica) | Sem custo (crítica) | Manutenção (alta) | Integração (alta) | Benefício hoje (alta) | Baixo acoplamento (alta) | **Recomendação** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Dialogic 2 | ✅ declara 4.5+ | ? usa `Thread` | ? | ✅ MIT | ? | ✅ | ⚠️ alfa | ❌ pesada | ❌ sem diálogos | ❌ | **PESQUISAR FUTURAMENTE** |
| Dialogue Manager | ✅ exemplo em 4.7 | ? sem `Thread` | ? | ✅ MIT | ? | ✅ | ✅ | ✅ | ❌ sem diálogos | ✅ | **MANTER EM OBSERVAÇÃO** (nativo até haver NPCs) |
| Dialogue & Quest System | ✅ DA 4.7.2 | ? | ? | ✅ MIT | ? | ✅ | ❌ 1 commit | ⚠️ conflito de autoload | ❌ sem missões de NPC | ⚠️ | **TESTAR EM PROVA ISOLADA** quando houver missões de NPC |
| LimboAI | ✅ série 1.8 | ⚠️ build sem threads existe; exige GDExtension (+6 MB) | ⚠️ DA | ✅ MIT | ? | ✅ | ✅ | ❌ muda a exportação | ❌ | ⚠️ | **MANTER EM OBSERVAÇÃO** · hoje **UTILIZAR SOLUÇÃO NATIVA** |
| Gloot | ✅ exemplo em 4.7 | ? | ? | ✅ MIT | ? | ✅ | ⚠️ 5 meses parado | ⚠️ | ❌ duplica | ❌ | **UTILIZAR SOLUÇÃO NATIVA** |
| Gaea | ✅ exemplo em 4.7 | ? usa `Thread` | ? | ✅ MIT | ? DA "não otimizado" | ✅ | ⚠️ beta | ⚠️ | ❌ | ⚠️ | **PESQUISAR FUTURAMENTE** |
| Terrain3D | ⚠️ exemplo em 4.6 | ❌ DA "very experimental" | ⚠️ DA experimental | ✅ MIT | ? | ✅ | ✅ | ❌ GDExtension | ❌ chão plano | ❌ | **DESCARTAR** (alvo atual) |
| FrameGauge | ✅ DA 4.7.2 | ? DA "not validated" | ❌ sem toque | ✅ MIT | ? sem medida nossa | ✅ | ⚠️ 10 dias, beta | ✅ só GDScript | ⚠️ duplica quase tudo | ✅ | **MANTER EM OBSERVAÇÃO** |
| godot-debug-menu | ✅ (T) | ❌ (T) CPU/GPU em 0 | ❌ (T) sem toque | ✅ MIT | ❌ (T) −7 a −14% | ✅ | ⚠️ 1 ano sem commit | ✅ | ❌ | ✅ | **DESCARTAR** |
| Phantom Camera | — | — | — | ✅ MIT | — | ✅ | ✅ | — | ❌ | — | **DESCARTAR** (definitivo) |
| Asset Library | fonte | fonte | fonte | por item | por item | ✅ | — | — | — | — | **Pesquisa permanente** (filtro 3.10) |

**Resultado: nenhuma ferramenta para ADOTAR agora.** Não é por falta de qualidade: nenhuma resolve um problema que o jogo tenha hoje melhor que a solução própria, com compatibilidade comprovada na nossa Web.

**Comparação com as decisões aprovadas na 0.11:**

| Ferramenta | Muda? |
|---|---|
| Dialogue Manager | Não ("avaliação futura" ≈ "manter em observação") |
| Dialogic 2 | Não |
| Dialogue & Quest System | Não |
| LimboAI | Não. Fato novo registrado: build Web sem threads (DA) |
| Gloot | Não ("descartar" ≈ "solução nativa") |
| Gaea | Não |
| Terrain3D | Não |
| godot-debug-menu | Não |
| Phantom Camera | Não |
| **FrameGauge** | **Nova:** MANTER EM OBSERVAÇÃO (precisa de aprovação) |

A escala de classificação pedida nesta etapa (ADOTAR … UTILIZAR SOLUÇÃO NATIVA) é diferente da usada no registro. A proposta de unificação está em 5.1.

---

## 5. Infraestrutura de dependências proposta

**Princípio:** aproveitar o que a 0.11 já criou, sem criar documentos paralelos. Hoje já existem:
- o manifesto (`data/licencas.json`);
- a verificação automática (`tools/licencas/verificar_dependencias.py`);
- o registro (`REGISTRO_DE_FERRAMENTAS.md`);
- o padrão de protótipo isolado (decisão 0022);
- a cena de estresse com o comparador.

O que falta é pouco e está marcado como **[NOVO]**.

### 5.1 Registro de dependências

**Onde:** continua no `REGISTRO_DE_FERRAMENTAS.md`, que vira a **fonte única** das decisões. O manifesto continua a fonte única do que **vai** no jogo ou no CI.

**Campos pedidos × onde já estão:**

| Campo | Onde está hoje | Proposta |
|---|---|---|
| Nome, versão, origem, repositório, licença | Tabela do registro (colunas existentes) | Manter |
| Finalidade | Coluna "Área" + "Motivo" | Manter |
| Estado de aprovação | Coluna "Classificação" + cabeçalho "aprovado na 0.11" | **[NOVO]** coluna "Aprovação" (`APROVADO`/`PROPOSTO_NAO_APROVADO`) por linha |
| Compatibilidade | Coluna "Testado?" + seção "Achado sobre a nossa exportação Web" | **[NOVO]** separar "Web (DA/T)" e "Mobile (DA/T)" |
| Dependências | Item 6 do procedimento de 12 itens | Manter (ficha) |
| Data da avaliação | Só no cabeçalho ("última revisão") | **[NOVO]** coluna "Avaliado em" |
| Responsável pela decisão | Implícito | **[NOVO]** campo "Decidido por" (proprietário ou "proposta da IA") |
| Evidências de testes | Coluna "Testado?" + relatório do protótipo | Manter, sempre com link |
| Riscos conhecidos | No "Motivo" | Manter |

**Ficha completa:** para ferramentas testadas ou candidatas fortes, os 12 itens do procedimento numa seção própria do registro ou no `prototipos/<nome>/README.md`.

**Escala de classificação** (proposta para unificar com a pedida nesta etapa):

| Nova (proposta) | Atual no registro |
|---|---|
| ADOTAR | APROVAR PARA INTEGRAÇÃO |
| TESTAR EM PROVA ISOLADA | REALIZAR PROVA ISOLADA |
| MANTER EM OBSERVAÇÃO | MANTER EM AVALIAÇÃO FUTURA |
| PESQUISAR FUTURAMENTE | PESQUISAR FUTURAMENTE |
| DESCARTAR | DESCARTAR |
| UTILIZAR SOLUÇÃO NATIVA | (nova) para quando a recusa é porque o próprio jogo já resolve |

A troca de nomes **não foi aplicada** ao registro: precisa de aprovação (seção 8).

### 5.2 Separação de ambientes

| Ambiente | Onde fica | Registro | Vai no jogo publicado? | Garantia automática |
|---|---|---|---|---|
| **Dependência oficial do jogo** | `addons/<nome>/` no commit registrado | `licencas.json` → `componentes` + registro (ADOTAR, aprovado) | Sim | A verificação reprova addon sem registro, sem licença ou com código nativo |
| **Ferramenta de desenvolvimento** | CI (`requirements-ci.txt`, `tools/e2e/package.json`) ou só na máquina | `licencas.json` → `ferramentas_desenvolvimento` | Não | A verificação reprova pacote novo ou com versão mudada sem registro |
| **Código só de QA/medição** | `scripts/benchmark/`, `scripts/web_bridge.gd`, `scenes/benchmark.tscn` | — (código próprio) | Não | `exclude_filter` do preset de produção + `verificar_producao.sh` |
| **Plugin experimental / prova de conceito** | `prototipos/<nome>/` com `preparar.sh` (addon **fora do git**, baixado no commit fixo) | `licencas.json` → `prototipos` + registro (TESTAR) | **Nunca** | A verificação confere repositório e commit do `preparar.sh`; o addon nunca está em `addons/` |
| **Ferramenta descartada** | Em lugar nenhum do código; o protótipo pode ficar como evidência | Registro (DESCARTAR, com "Reabrir se") | Nunca | — |

Uma ferramenta experimental **não tem caminho automático** para o jogo. Passar de `prototipos/` para `addons/` exige:
1. classificação ADOTAR aprovada pelo proprietário;
2. a ficha de 12 itens;
3. o registro no manifesto.

**[NOVO, opcional]** Uma regra a mais na verificação: reprovar se uma pasta de `prototipos/` aparecer referenciada em `project.godot` ou em `addons/`. Proposta, não implementada.

### 5.3 Padrão de teste isolado

Já usado três vezes (ProtonScatter, Sound Manager, godot-debug-menu). Formalização proposta, que acrescenta só os **critérios objetivos** que faltavam:

1. **Projeto independente:**
   - `prototipos/<nome>/preparar.sh` baixa o addon num commit fixo e monta uma **cópia** do jogo, ou um projeto mínimo, numa pasta fora do repositório;
   - o addon nunca entra no git.
2. **Mesma versão do Godot:** 4.7.2, conferida pela verificação contra o CI.
3. **Exportação Web igual à do jogo:** sem threads e sem GDExtension. Se a ferramenta exigir outra configuração, **essa configuração é o objeto da prova** e é medida à parte.
4. **Bateria automática:** `--auto` (nativo) e `?auto=1` (Web), gravando JSON. Playwright nos 3 perfis, com 0 erros no console.
5. **Medição:** a mesma cena de estresse (ou o cenário que a ferramenta afeta), **com e sem** a ferramenta, **na mesma máquina e na mesma rodada**. Nunca comparar com números de outra máquina (ver 2.3).
6. **Tamanho:** aumento do `.pck` e do `.wasm`.
7. **Android:** só quando houver exportação Android no projeto. Até lá, registrar "não aplicável", nunca "compatível".
8. **Licença:** ficha de 12 itens e entrada em `prototipos` no manifesto.
9. **Limitações:** seção obrigatória no README do protótipo.
10. **Critérios de aprovação** [NOVO]. A prova só pode recomendar ADOTAR se:
    - funcionar na nossa Web, nos 3 perfis, sem erros;
    - custar no máximo **5% de FPS** e **+10% de draw calls** no cenário afetado;
    - aumentar o download em no máximo **500 KB** (ou o valor que o proprietário fixar);
    - funcionar por toque, se tiver interface;
    - superar a solução própria num ponto que se possa demonstrar.

    Qualquer falha leva a DESCARTAR ou MANTER EM OBSERVAÇÃO, com o motivo.

### 5.4 Compatibilidade e desempenho: detectar cedo

| Risco | O que já detecta | Lacuna | Proposta |
|---|---|---|---|
| Web | Playwright QA e produção nos 3 perfis; verificação da prévia no ar | — | Manter |
| Android | — | Sem exportação Android; sem aparelho | Teste humano no navegador do celular (roteiro curto); exportação Android só se o proprietário quiser |
| Compatibility | Todo o CI roda Compatibility (WebGL 2 / opengl3) | — | Manter |
| Memória | `memoria` no JSON da cena de estresse; `performance.memory` aproximado no CI | Release na Web não informa memória do motor | Registrar a memória da música (já calculável) e o pico do Chromium como **aviso** |
| Processamento | Tempo de quadro na cena de estresse | **Variação de 1,68× entre rodadas do CI** (2.3) | Tempo **só como aviso** no CI; ou **calibração**: um trecho fixo de CPU medido na mesma rodada, com o tempo do jogo dividido por ele |
| Quantidade de objetos | Draw calls, objetos e entidades com limites (+10% e +25%) | — | Manter: são estáveis entre máquinas |
| Efeitos simultâneos | Tetos no código | Nenhum cenário com efeitos cheios | Cenário "efeitos cheios" na cena de estresse |
| Áudio | Testes `audio` (RMS, vozes fixas, ≤ 2 decks) | Geração da música não medida no navegador; nada ouvido em aparelho | Anotar o tempo de geração na cena de estresse; validação humana |
| Carregamento | — | Tempo até o menu não é medido | Medir no Playwright o tempo até o menu, como aviso |

### 5.5 Documentação para continuidade

Ver seção 7.

---

## 6. Plano de provas de conceito

**Nenhuma prova é recomendada para executar agora.** Todas dependem de uma etapa de gameplay que crie o problema que a ferramenta resolve.

| Prioridade | Prova | Gatilho | Duração estimada |
|---|---|---|---|
| 1 | **GDExtension na Web** (sem ferramenta: só o custo de ligar `extensions_support`) | Antes de qualquer ferramenta nativa (LimboAI, Terrain3D) | Curta |
| 2 | **Dialogue & Quest System** | Etapa com missões de NPC aprovada | Curta |
| 3 | **Dialogue Manager** | Etapa com cidade e NPCs aprovada | Curta |
| — | FrameGauge | Só se reabrir (3.8) | Muito curta |

### 6.1 Prova "GDExtension na Web" (a mais útil antes de qualquer ferramenta nativa)

- **Pergunta:** quanto custa ligar `extensions_support` no nosso jogo, mesmo sem extensão nenhuma?
- **Escopo:**
  - cópia do jogo em `prototipos/gdextension_web/` (a criar, se aprovada), com o preset Web trocado para `extensions_support=true`;
  - comparar com o jogo atual: download (`.wasm`, `.pck`, total comprimido), tempo até o menu, cena de estresse nos 3 perfis e erros no console.
- **Já sabido** (medido nos templates nesta sessão): +6,1 MB de `.wasm` antes da compressão.
- **Aprovação:** se o custo for aceito pelo proprietário, LimboAI e outras ferramentas nativas passam a poder ter prova própria.

### 6.2 Prova mínima do Dialogue & Quest System

- **Projeto:** projeto mínimo separado (não a cópia do jogo), Godot 4.7.2, Compatibility, exportação Web sem threads.
- **Cenário:**
  - um NPC com 3 falas e uma escolha;
  - uma missão "derrotar 30 inimigos" alimentada por um sinal `enemy_killed` (como o nosso `RunStats` emitiria);
  - recompensa;
  - salvar e carregar o estado.
- **Verificar:**
  - conflito do autoload `DialogueManager`;
  - se `serialize()` cabe no nosso perfil (JSON);
  - funcionamento na Web nos 3 perfis, por toque;
  - tamanho do `.pck`.
- **Comparar** com uma versão nativa mínima (JSON em `data/` + `RunRewards`) no mesmo cenário: linhas de código e o que cada uma exigiu.
- **Sem tocar** no jogo principal.

---

## 7. Fonte principal e continuidade por IA

**Uma fonte por assunto; os outros documentos só apontam para ela.**

| Assunto | Fonte principal | Quem só aponta |
|---|---|---|
| Que ferramentas foram avaliadas, decisão, aprovação, gatilho para reabrir | `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md` | Wiki "Ferramentas avaliadas", `CONTINUIDADE.md`, `ESTADO_ATUAL.md` |
| O que vai no jogo e no CI (versões, licenças) | `data/licencas.json` (conferido pelo CI) | Tela Licenças, registro |
| Por que se decidiu | `docs/decisoes/00NN-*.md` (0022, 0023) | Registro |
| Evidência de cada prova | `prototipos/<nome>/README.md` e relatórios de versão | Registro (link) |
| Análise desta auditoria | Este documento (data fixa; não é atualizado depois) | Registro, `CONTINUIDADE.md` |

**Para outra sessão de Claude ou ChatGPT, nesta ordem:**

1. **`docs/IA/ESTADO_ATUAL.md` e `docs/IA/CONTINUIDADE.md`:** versão oficial e regras.
2. **`REGISTRO_DE_FERRAMENTAS.md`:**
   - antes de pesquisar qualquer ferramenta, procure-a ali;
   - respeite a coluna "Reabrir se";
   - as linhas `PROPOSTO_NAO_APROVADO` ainda não são decisões.
3. **`data/licencas.json` + `python3 tools/licencas/verificar_dependencias.py`:** o que de fato está no projeto.
4. **Este documento:** fatos de 06/12/2026 e propostas pendentes (seção 8).

**Regras:**
- nunca marque como aprovado o que só foi pesquisado;
- não reabra descartes sem o gatilho;
- não confunda "o autor declara" com "testamos".

---

## 8. Decisões que dependem do proprietário

| # | Decisão | Recomendação |
|---|---|---|
| 1 | Classificar o **FrameGauge** | MANTER EM OBSERVAÇÃO |
| 2 | Confirmar as demais classificações da matriz (todas iguais às aprovadas na 0.11) | Confirmar |
| 3 | Unificar a escala de classificação no registro (5.1) | Adotar a escala desta etapa, com "UTILIZAR SOLUÇÃO NATIVA" |
| 4 | Acrescentar colunas "Aprovação", "Avaliado em" e "Decidido por" ao registro | Sim |
| 5 | Critérios objetivos das provas isoladas (5.3: 5% FPS, +10% draw calls, 500 KB) | Aprovar ou ajustar os números |
| 6 | Regra de tempo do CI (2.3, 5.4): só aviso, ou calibração | Só aviso agora; calibração depois |
| 7 | Prova "GDExtension na Web" (6.1): fazer antes de qualquer ferramenta nativa? | Sim, mas só quando uma ferramenta nativa for candidata real |
| 8 | Aceitar arte e música externas CC0 (pendente desde a 0.10) | Decisão do proprietário |
| 9 | Aprovar a música (pendente desde a 0.11) | Escuta do proprietário |
| 10 | Teste em celular físico | Roteiro curto: menu, uma partida com classe, Sala de música, volumes |

---

## 9. Recomendação para a próxima etapa

Os resultados reais apontam três coisas:

1. **Nenhuma ferramenta externa resolve um problema atual** melhor que o código próprio.
2. **A medição tem um ponto fraco comprovado:** o tempo no CI.
3. **Há pendências visíveis ao jogador desde a 0.10:** a matriz de legibilidade.

**Recomendação: 0.12-alpha "Legibilidade em combate", com dois preparativos técnicos curtos no começo.**

1. **Preparativos (sem ferramentas novas):**
   - regra de tempo do CI só como aviso, ou calibrada;
   - um cenário "efeitos cheios" na cena de estresse;
   - linha de depuração do HUD com draw calls e P95.
2. **Legibilidade** (da matriz da 0.10, todos problemas visíveis nas capturas):
   - avisos atrás dos painéis;
   - orbes de XP em massa;
   - números de dano empilhados;
   - silhueta distinta para cada chefe (e cor do halo por chefe).
3. **Validação humana**, em paralelo: celular físico e escuta da música.

**Ficam para depois, de propósito:**
- trilhas por bioma, só depois da geração de música sob demanda (2.5);
- diálogos e NPCs, com Dialogue Manager e Dialogue & Quest System em prova isolada quando a etapa existir;
- IA nativa (LimboAI), só depois da prova "GDExtension na Web".

---

## 10. Fontes consultadas

Repositórios originais, lidos por cópia rasa em 06/12/2026 (commit lido entre parênteses):

| Ferramenta | Repositório | Arquivos que sustentam as conclusões |
|---|---|---|
| Dialogic 2 | https://github.com/dialogic-godot/dialogic (`a16087f`) | `LICENSE`; `addons/dialogic/plugin.cfg`; `README.md` (aviso de alfa, linha 85) |
| Dialogue Manager | https://github.com/nathanhoad/godot_dialogue_manager (`4ff126b`) | `LICENSE`; `addons/dialogue_manager/plugin.cfg`; `README.md`; `docs/` |
| Dialogue & Quest System | https://github.com/CodingQuests/godot-dialogue-quest-system (`440dac3`) | `LICENSE`; `README.md` ("Features", "Requirements") |
| LimboAI | https://github.com/limbonaut/limboai (`267f061`) | `LICENSE.md`; `README.md` ("Supported Godot versions"); `gdextension/limboai.gdextension`; `doc/source/getting-started/getting-limboai.rst`; `.github/workflows/gdextension.yml`, `android.yml`, `web.yml` |
| Gloot | https://github.com/peter-kish/gloot (`6b09b87`) | `LICENSE`; `addons/gloot/plugin.cfg` |
| Gaea | https://github.com/gaea-godot/gaea (`79461f6`) | `LICENSE`; `addons/gaea/plugin.cfg`; `README.md` (linha 14) |
| Terrain3D | https://github.com/TokisanGames/Terrain3D (`69699ff`) | `LICENSE.txt`; `doc/docs/platforms.md` (WebGL, Android, Compatibility) |
| FrameGauge | https://github.com/FN1p/FrameGauge (`16c1de1`) | `LICENSE`; `addons/pft_benchmark/plugin.cfg`; `README.md` ("Compatibility & validation"); `addons/pft_benchmark/runtime.gd`, `host_worker.gd`, `windows_metrics.gd` |
| (homônimo, não aplicável) | https://github.com/aiwentongxue/FrameGauge (`154b32d`) | descrição do repositório (macOS, Swift); sem licença |
| godot-debug-menu | https://github.com/godot-extended-libraries/godot-debug-menu (`ff12461`) | prova da 0.11: `prototipos/debug_menu/README.md` |
| Phantom Camera | https://github.com/ramokz/phantom-camera (`eca3b05`) | `LICENSE`; `plugin.cfg` (só registro) |

**Fontes do Godot:**
- templates oficiais de exportação 4.7.2 instalados na sessão (`web_nothreads_release.zip`, `web_dlink_nothreads_release.zip`): tamanhos medidos com `unzip -l`;
- `gdtoolkit` (limites padrão do `gdlint`: 1.000 linhas por arquivo, 20 métodos públicos).

**Fontes do projeto:**
- workflows do GitHub Actions citados na seção 2.3;
- relatórios em `docs/versoes/0.10-alpha/` e `docs/versoes/0.11-alpha/`;
- decisões 0022 e 0023;
- código em `scripts/` (tetos e tamanhos de arquivo citados na seção 2.2).

**Não acessíveis nesta sessão** (403 no proxy; não contornado):
- https://godotengine.org/asset-library/api;
- https://docs.godotengine.org;
- https://store.godotengine.org.
