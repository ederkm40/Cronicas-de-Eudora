# Registro de ferramentas avaliadas

*Registro permanente. Toda ferramenta externa (addon, biblioteca ou serviço) avaliada para Crônicas de Eudora entra aqui, com a decisão, a evidência e a condição para reabrir. **Antes de pesquisar uma ferramenta, procure-a aqui.** Não reabra uma ferramenta descartada sem um argumento novo que atenda à coluna "Reabrir se".*

- **Última revisão:** 06/12/2026, na auditoria técnica pós-0.11 ([`AUDITORIA_TECNICA_INFRAESTRUTURA.md`](AUDITORIA_TECNICA_INFRAESTRUTURA.md)): commits relidos, FrameGauge acrescentado. A auditoria de 05/12/2026 ([`AUDITORIA_E_PLANO_INFRAESTRUTURA.md`](AUDITORIA_E_PLANO_INFRAESTRUTURA.md)) fica como histórico.
- **Este registro é a fonte principal** das decisões sobre ferramentas. A Wiki, o `ESTADO_ATUAL.md` e o `CONTINUIDADE.md` só apontam para cá.
- **Estado das classificações:** o proprietário **aprovou** na 0.11-alpha as decisões de Dialogue Manager, LimboAI, Dialogic 2, Gaea, Beehave, State Charts, QuestSystem, Questify, Resonate, Dialogue & Quest System, Gloot, Terrain3D, Phantom Camera (descartado definitivamente), inkgd, Spatial Gardener, Inventory System, gdUnit4, GUT, godot-debug-menu e a pesquisa permanente na Asset Library. As demais linhas (Dialogue Nodes, DialogueQuest, Panku Console, QuestManager, Debug Draw 3D e **FrameGauge**, acrescentado em 06/12/2026) continuam `PROPOSTO_NAO_APROVADO`. As propostas da auditoria de 06/12/2026 estão na [seção própria](#propostas-pendentes-da-auditoria-técnica-de-06122026) e ainda não mudam nada aqui.
- **Antes de qualquer dependência entrar no projeto**, siga o [procedimento obrigatório de entrada](#procedimento-obrigatório-de-entrada-de-dependências-12-itens) abaixo. A verificação automática (`tools/licencas/verificar_dependencias.py`) reprova no CI o que não estiver registrado.

## Classificações

| Classificação | Significado |
|---|---|
| **APROVAR PARA INTEGRAÇÃO** | Benefício provado por teste nosso (protótipo + Web nos 3 perfis); pode entrar em `addons/` numa etapa aprovada |
| **REALIZAR PROVA ISOLADA** | Vale testar num protótipo em `prototipos/<nome>/` antes de decidir |
| **MANTER EM AVALIAÇÃO FUTURA** | Candidata forte para um problema que o jogo ainda não tem; reavaliar quando o problema existir |
| **PESQUISAR FUTURAMENTE** | Interessante, mas sem necessidade nem evidência suficiente; só pesquisar de novo diante do gatilho |
| **DESCARTAR** | Não serve, ou duplica o que já temos. Só reabrir com o argumento novo indicado |

**Integrado ao jogo:** nenhuma ferramenta de terceiros. O jogo usa só o Godot 4.7.2 (MIT) e, no CI, o GDScript Toolkit e o Playwright (decisão 0009).

## Registro

"Commit" é o commit do repositório original que foi lido ou testado. "Testado" diz se houve teste **nosso**; o resto é declaração do autor.

| Ferramenta | Área | Licença | Commit / versão | Testado? | Classificação | Motivo (curto) | Reabrir se |
|---|---|---|---|---|---|---|---|
| [ProtonScatter](https://github.com/HungryProton/scatter) | Cenário | MIT | `7198cc0` / 4.2.0 | **Sim** (0.10: computador + Chromium em 3 perfis) | **DESCARTAR** | Web só sem thread; até 170 draw calls; 3–9× mais lento que o `BiomeDecor` | Cenário passar a ser montado no editor (fases feitas à mão), não gerado na partida |
| [Godot Sound Manager](https://github.com/nathanhoad/godot_sound_manager) | Áudio | MIT | `1c04158` / 2.6.2 | **Sim** (0.10) | **DESCARTAR** | A música gerada em código não troca (`resource_path` vazio); players sem teto | O jogo passar a usar música em arquivos **e** o `SoundBank` próprio não atender |
| [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager) | Diálogo | MIT | `4ff126b` / 4.2.0 (relido em 06/12/2026) | Não | **MANTER EM AVALIAÇÃO FUTURA** | Candidata preferida: estável, GDScript, tradução nativa, interface e save nossos. O jogo não tem diálogos | Etapa de cidade e NPCs aprovada: fazer prova isolada (sem os arquivos C#) |
| [Dialogic 2](https://github.com/dialogic-godot/dialogic) | Diálogo | MIT | `a16087f` / 2.0-Alpha-21 | Não | **PESQUISAR FUTURAMENTE** | Ainda alfa; ~35 mil linhas; save e interface próprios duplicariam os nossos | Cenas longas com retratos (estilo romance visual) aprovadas |
| [Dialogue & Quest System](https://github.com/CodingQuests/godot-dialogue-quest-system) (CodingQuests) | Diálogo + missões | MIT (código); sprites CC0 | `440dac3` / 1.0.0 | Não (instalação proibida na auditoria) | **REALIZAR PROVA ISOLADA**, quando houver missões de NPC | Um commit só; testado só no Windows; autoload `DialogueManager` com o mesmo nome do Dialogue Manager | Missões de NPC aprovadas |
| [LimboAI](https://github.com/limbonaut/limboai) | IA | MIT (arte da demo: CC BY 4.0) | `267f061` / 1.8 | Não | **MANTER EM AVALIAÇÃO FUTURA** | C++/GDExtension: exige `extensions_support` na Web. O autor publica build Web **sem threads** (DA, 06/12/2026), mas ligar GDExtension custa +6,1 MB de `.wasm` do motor (templates 4.7.2 medidos) e nunca foi testado por nós. A horda é por vetores; o chefe já tem máquina de estados testada | Chefes ou NPCs com comportamento que o `BossController` não comporte **e** um protótipo provar GDExtension na Web |
| [Gloot](https://github.com/peter-kish/gloot) | Inventário | MIT | `6b09b87` / 3.0.2 | Não | **DESCARTAR** | Duplica `Equipment`, `ContentDB` e o painel; não gera saque nem afixos | Inventário em grade ou com peso aprovado |
| [Gaea](https://github.com/gaea-godot/gaea) | Geração procedural | MIT | `79461f6` / v2.0.0-beta6 | Não | **PESQUISAR FUTURAMENTE** | 2.0 "em desenvolvimento inicial"; saída 3D em GridMap; o mundo atual é plano e gerado por código | Mapas com salas e corredores (masmorras) aprovados |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Terreno | MIT | `69699ff` / 1.2-dev | Não | **DESCARTAR** (alvo atual) | GDExtension; Web "muito experimental" segundo o autor; relevo invisível com câmera ortográfica de cima | Versão nativa (computador/Android) com relevo aprovado |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | Câmera | MIT | `eca3b05` / 0.12.1.1 (só registro, 06/12/2026) | Não | **DESCARTAR definitivamente** (decisão do proprietário, 0.11) | `camera_rig.gd` atende; sem argumento novo | Justificativa técnica nova e concreta, apresentada ao proprietário |
| [godot-debug-menu](https://github.com/godot-extended-libraries/godot-debug-menu) | Desempenho | MIT | `ff12461` / 1.2.0 | **Sim** (0.11: computador + Chrome em 2 perfis) | **DESCARTAR** (prova isolada da 0.11) | Na Web sem threads, a `Thread` do addon nunca roda: CPU/GPU ficam em 0 e o hardware em "Loading..."; sem toque (só F3); ilegível no celular; detalhado custa 7–14% de FPS e +70 draw calls. A cena de medição própria já cobre o tempo de quadro. Ver `prototipos/debug_menu/README.md` | Web com threads, ou diagnóstico numa build nativa |
| [FrameGauge](https://github.com/FN1p/FrameGauge) (PFT Studio; não confundir com `aiwentongxue/FrameGauge`, app de macOS sem licença) | Desempenho | MIT | `16c1de1` / 0.9.11 beta | Não | **MANTER EM OBSERVAÇÃO** (`PROPOSTO_NAO_APROVADO`, 06/12/2026) | Só GDScript; HUD ao vivo e análise de picos. Duplica a medição própria (cenário fixo, CI, 3 perfis); Web e celular "not fully validated" (DA); sem toque; desligado em release salvo `allow_release`; repositório de 10 dias | Versão 1.0 com Web validada, ou necessidade de análise de picos no computador que a cena de estresse não dê |
| [Beehave](https://github.com/bitbrain/beehave) | IA | MIT | `fe58915` / 2.9.4-dev | Não | **PESQUISAR FUTURAMENTE** | Árvores de comportamento em GDScript puro (sem GDExtension); não serve para a horda | Mesmo gatilho do LimboAI, quando GDExtension não for aceitável |
| [Godot State Charts](https://github.com/derkork/godot-statecharts) | IA | MIT | `76d226a` / 0.22.5 | Não | **PESQUISAR FUTURAMENTE** | Máquinas de estado hierárquicas em GDScript; o `enum` + dados atual basta | `BossController` ficar grande demais para manter |
| [QuestSystem](https://github.com/shomykohai/quest-system) | Missões | MIT | `4a065d0` / 2.0.3 | Não | **PESQUISAR FUTURAMENTE** | Ativo, tradução CSV/POT; as missões atuais são dados da partida | Missões de NPC aprovadas (comparar com o CodingQuests e o Questify) |
| [Questify](https://github.com/TheWalruzz/godot-questify) | Missões | MIT | `a102ab1` / 1.0 | Não | **PESQUISAR FUTURAMENTE** | Editor de missões em grafo | Idem |
| [Dialogue Nodes](https://github.com/nagidev/DialogueNodes) | Diálogo | MIT | `742486b` / 1.3.2 | Não | **PESQUISAR FUTURAMENTE** | Editor de diálogo em grafo | Etapa de diálogos aprovada |
| [DialogueQuest](https://github.com/hohfchns/DialogueQuest) (hohfchns) | Diálogo | MIT | `2e5b0fd` / 0.8.0-beta1 | Não | **PESQUISAR FUTURAMENTE** | Beta; não confundir com o CodingQuests | Etapa de diálogos aprovada |
| [Resonate](https://github.com/hugemenace/resonate) | Áudio | MIT | `1675fa3` / 2.4.0 | Não | **PESQUISAR FUTURAMENTE** | Música em camadas e players em reserva; não sabemos se repete o defeito do Sound Manager | Música em arquivos com camadas aprovada |
| [Panku Console](https://github.com/Ark2000/PankuConsole) | Depuração | MIT | `863324d` / 1.7.9 | Não | **PESQUISAR FUTURAMENTE** | Console no jogo; último commit em jan/2025 | Testes manuais precisarem de comandos que os ganchos não deem |
| [inkgd](https://github.com/ephread/inkgd) | Diálogo | MIT | `1adb5f3` / 7.2.0 | Não | **DESCARTAR** | Parado desde 12/2023 | Projeto voltar a ser mantido para Godot 4 |
| [QuestManager](https://github.com/Chevifier/QuestManager) (Chevifier) | Missões | MIT | `7277c53` / 0.9.0 | Não | **DESCARTAR** | Parado desde 08/2024 | Projeto voltar a ser mantido |
| [Spatial Gardener](https://github.com/dreadpon/godot_spatial_gardener) | Cenário | MIT | `77b822f` / 1.4.1 | Não | **DESCARTAR** | Pintura de vegetação no editor; o mundo é gerado na partida | Mesmo gatilho do ProtonScatter |
| [Inventory System](https://github.com/expressobits/inventory-system) (expressobits) | Inventário | MIT | `f716e2c` | Não | **DESCARTAR** | Hoje só C++/GDExtension; duplica o nosso | — |
| [Debug Draw 3D](https://github.com/DmitriySalnikov/godot_debug_draw_3d) | Depuração | MIT | `c6d9112` | Não | **DESCARTAR** | C++/GDExtension; desenhar áreas já é feito com malhas próprias | GDExtension aceito na Web |
| [gdUnit4](https://github.com/MikeSchulze/gdUnit4) | Testes | MIT | `287388a` / 7.0.0 | Não | **DESCARTAR** | Duplica o executor próprio (303 testes); migrar seria reescrever | Executor próprio deixar de atender (ex.: testes de cena com cliques reais) |
| [GUT](https://github.com/bitwes/Gut) | Testes | MIT | `cf45f66` / 9.6.1 | Não | **DESCARTAR** | Idem | Idem |

## Propostas pendentes da auditoria técnica de 06/12/2026

Todas `PROPOSTO_NAO_APROVADO`. Análise completa e fontes em [`AUDITORIA_TECNICA_INFRAESTRUTURA.md`](AUDITORIA_TECNICA_INFRAESTRUTURA.md). Enquanto não forem aprovadas, a tabela acima continua valendo como está.

1. **FrameGauge:** MANTER EM OBSERVAÇÃO (linha acima).
2. **Nenhuma mudança** nas classificações aprovadas na 0.11. A releitura dos repositórios não trouxe argumento novo para reabrir nenhuma.
3. **Escala de classificação:** trocar pelos nomes ADOTAR, TESTAR EM PROVA ISOLADA, MANTER EM OBSERVAÇÃO, PESQUISAR FUTURAMENTE, DESCARTAR e UTILIZAR SOLUÇÃO NATIVA. Este último vale quando a recusa é porque o jogo já resolve (Gloot, por exemplo).
4. **Colunas novas:** "Aprovação", "Avaliado em" e "Decidido por".
5. **Critérios objetivos para uma prova recomendar ADOTAR:**
   - funcionar na nossa Web, nos 3 perfis, sem erros;
   - custar no máximo 5% de FPS e +10% de draw calls no cenário afetado;
   - aumentar o download em no máximo 500 KB;
   - funcionar por toque, se tiver interface;
   - superar a solução própria num ponto que se possa demonstrar.
6. **Prova "GDExtension na Web"** (sem ferramenta) antes de qualquer ferramenta nativa.
7. **Filtro da Asset Library** em 3 etapas (eliminatórios, compatibilidade, valor): seção 3.10 da auditoria.

## 0.12-alpha (06/12/2026): nenhuma dependência nova

A etapa de robustez técnica foi feita só com GDScript e com o que o Godot 4.7.2 já traz. Nada foi instalado e nenhuma classificação acima mudou. Avaliados dentro do próprio motor, sem adotar:

- **QOA e IMA-ADPCM** (`AudioStreamWAV`) para a música: a codificação é uma chamada única de ~66 ms por camada, e a decodificação ficaria na thread principal no Web sem threads;
- **cache da música em disco** (`user://`): no Web, o IDBFS espelha os arquivos na memória.

Para medir desempenho, a cena de estresse própria ganhou 7 cenários, tempo por sistema e calibração da CPU (decisão 0024). O FrameGauge continua como estava: `PROPOSTO_NAO_APROVADO`, em observação.

## Achado sobre a nossa exportação Web

`export_presets.cfg` usa `variant/extensions_support=false` e `variant/thread_support=false`. Por isso:

- **qualquer addon com código nativo (GDExtension)** exige mudar a exportação do jogo inteiro. É o caso de LimboAI, Terrain3D, Debug Draw 3D e Inventory System;
- **qualquer addon que dependa de thread** precisa de modo alternativo. O ProtonScatter só funcionou com `dbg_disable_thread`.

Ligar GDExtension na Web é uma decisão de arquitetura e exige um protótipo próprio antes: tamanho do download, tempo de carga, 3 perfis, celular.

## Procedimento de pesquisa (permanente, inclui a Godot Asset Library)

Fazer no começo de cada etapa de infraestrutura, ou quando uma etapa aprovada tiver um problema que uma ferramenta possa resolver.

1. **Procure aqui primeiro.** Se a ferramenta já está no registro, só reabra se o gatilho da coluna "Reabrir se" tiver acontecido.
2. **Comece pelo problema, não pela ferramenta.** Qual sistema do jogo precisa disso, e o que já existe (`scripts/`, `data/`, decisões)?
3. **Fontes:** a Godot Asset Library (https://godotengine.org/asset-library/), a Godot Asset Store (https://store.godotengine.org/, que **não abre da sessão na nuvem**: peça ao proprietário ou use o repositório) e, sempre, o **repositório original**. A página da loja não basta.
4. **Leia no repositório, sem executar** (cópia rasa numa pasta temporária, fora do projeto):
   - licença;
   - data do último commit;
   - versão no `plugin.cfg`;
   - versão do Godot declarada;
   - código nativo (`.gdextension`, `.cpp`) ou C# (`.cs`);
   - tamanho;
   - autoloads (conflito de nomes);
   - uso de threads;
   - o que a documentação diz de Web, celular e Compatibility.
5. **Aplique os 11 critérios:**
   1. Godot 4.7.2;
   2. navegador;
   3. Android e iOS;
   4. desempenho e memória;
   5. tamanho;
   6. integração;
   7. manutenção;
   8. licença comercial;
   9. curva de aprendizado;
   10. sobreposição;
   11. benefício real.
6. **Prova isolada** em `prototipos/<nome>/`, no padrão da decisão 0022:
   - `preparar.sh` com commit fixo, addon fora do git;
   - bateria `--auto`/`?auto=1` com JSON;
   - Playwright nos 3 perfis.
7. **Integração** só com classificação APROVAR PARA INTEGRAÇÃO, aprovada pelo proprietário e com:
   - o procedimento obrigatório de entrada abaixo preenchido;
   - addon em `addons/` no commit registrado;
   - registro em `data/licencas.json` (a tela Licenças do jogo lê dali);
   - testes do efeito no jogo.
8. **Atualize esta tabela** com a data, o commit, a evidência e o gatilho para reabrir.

Nunca aprove uma ferramenta só porque funciona numa demonstração isolada, nem só porque é popular. Sem serviços pagos, cadastro ou chave de API.

## Procedimento obrigatório de entrada de dependências (12 itens)

*Vale desde a 0.11-alpha para **toda** dependência nova: addon, biblioteca, fonte, imagem, modelo, som, música, pacote do CI ou ferramenta de teste. Nada entra sem os 12 itens respondidos, com fonte, numa linha deste registro ou numa seção própria.*

| # | Item | O que registrar |
|---|---|---|
| 1 | Nome e versão | Nome oficial e versão exata (tag ou versão do `plugin.cfg`/pacote) |
| 2 | Autor e repositório | Autor e endereço do repositório original, com o commit lido |
| 3 | Licença | Identificador (MIT, Apache-2.0, CC0, CC BY 4.0...) conferido no arquivo de licença do repositório, não na página da loja |
| 4 | Uso comercial | Permitido ou não. Licenças "não comercial" (ex.: CC BY-NC) são recusadas |
| 5 | Atribuição | Exigida ou não, e o texto exato do aviso que vai na tela Licenças |
| 6 | Dependências adicionais | O que a dependência traz junto (outras bibliotecas, arte de demonstração com outra licença) |
| 7 | Código nativo | GDExtension, `.cpp`, C# ou binários. Hoje a exportação Web não aceita GDExtension (`extensions_support=false`) |
| 8 | Versão do Godot | Versão declarada pelo autor e se funciona no 4.7.2 |
| 9 | Web, Android e iOS | O que o autor declara e o que **nós** testamos (3 perfis do Playwright) |
| 10 | Atividade | Data do último commit e se há manutenção |
| 11 | Tamanho na exportação | Aumento medido no `.pck`/`.wasm` exportado |
| 12 | Benefício contra implementação própria | O que faz que o código próprio não faz, e o custo de manter cada opção |

Depois dos 12 itens e da aprovação do proprietário:

1. registre a dependência em `data/licencas.json`:
   - addon ou recurso que vai no jogo: em `componentes`, com `nome`, `pasta`, `versao`, `licenca`, `origem` (o repositório, que também precisa estar neste registro), `uso_comercial`, `atribuicao` (`obrigatoria` ou `nao_exigida`) e `aviso`;
   - pacote do CI: em `ferramentas_desenvolvimento`, com a mesma versão do `requirements-ci.txt` ou do `package.json`;
   - protótipo: em `prototipos`, com o mesmo repositório e commit do `preparar.sh`;
2. deixe o arquivo de licença original dentro da pasta do addon;
3. rode a verificação:

```bash
python3 tools/licencas/verificar_dependencias.py
```

### O que a verificação automática faz

`tools/licencas/verificar_dependencias.py` roda localmente e no CI (passo "Licenças e dependências"). Ela reprova (código de saída 1) quando:

- há uma pasta em `addons/` sem registro, ou um addon registrado sem campos obrigatórios, sem uso comercial, sem aviso de atribuição exigida ou sem arquivo de licença;
- a origem de um componente não aparece neste registro;
- existe código nativo (`.gdextension`, `.so`, `.dll`, `.wasm` etc.) ou C# na parte do projeto que vai para o jogo;
- `project.godot` usa um addon não registrado;
- um pacote do CI é novo, mudou de versão ou sumiu sem o manifesto acompanhar;
- o `preparar.sh` de um protótipo aponta para outro repositório ou commit;
- a versão do Godot no manifesto difere do CI (`GODOT_VERSION`) ou do `project.godot`;
- a exportação Web liga `extensions_support` ou `thread_support` sem decisão registrada.

Arquivos de mídia (imagens, fontes, sons, modelos) que não estão em `recursos_proprios` nem dentro de um componente **não são aprovados nem reprovados automaticamente**: vão para **REVISÃO MANUAL**, que também reprova a verificação até alguém conferir a origem e registrá-los. A verificação não adivinha licença de arquivo e não dá garantia que não pode dar.

Opções: `--json` (saída estruturada) e `--raiz <pasta>`. Os testes dela estão em `tools/licencas/test_verificar_dependencias.py`.
