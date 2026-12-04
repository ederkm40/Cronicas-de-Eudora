# 0.8-alpha: seleção corrigida, menu no celular, regiões e chefes em fases

*Relatório técnico do Claude Code. Estado: **em revisão** (PR aberto). Nada desta versão está publicado até o merge e o deploy oficial. Mecânicas novas e números: design `PROPOSTO_NAO_APROVADO`.*

| | |
|---|---|
| **Branch** | `claude/bold-clarke-aixtws`. É a branch da sessão: a sessão na nuvem só pode enviar para ela. |
| **Base** | `main` `a7b4913` (0.7-alpha publicada e documentada) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/28 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-28/ (Wiki candidata: `/previews/pr-28/wiki/`) |
| **Decisão técnica** | 0020 |

## Objetivo

1. **Correções obrigatórias da seleção de personagem e de missão.**
   - O resumo segue a escolha.
   - Acabam o "Vida 0" e o "Velocidade 0,0".
   - Bloqueio, custo e requisito ficam à vista.
   - Os estados escolhido, disponível, concluído e bloqueado ficam distintos.
   - A escolha se mantém ao navegar e chega à partida.
   - Tudo corrigido na arquitetura, com testes que reproduzem os erros.
2. **Auditoria mobile de todas as telas** em 320×568, 360×640, 390×844, 412×915, 720×1280, 915×412 e 1366×768.
3. **Expansão de jogabilidade** sem refazer o que já funciona:
   - eventos regionais em mais biomas;
   - fases dos chefes;
   - risco e recompensa nos baús;
   - relíquias.
4. **Auditoria de arquitetura, testes e documentação.**

## Auditoria: o que já existia e não foi refeito

O `main` da 0.7 já tinha:
- 12 classes com 36 subclasses e 13 personagens;
- 60 armas, 12 elementos e 12 reações;
- 22 sinergias e baús de elite e do tempo;
- 5 chefes por bioma e 5 biomas;
- HUD responsivo e acessibilidade;
- save v3.

Esses sistemas foram mantidos. A etapa mexeu onde a auditoria achou defeito ou lacuna:

| Achado | Causa | O que foi feito |
|---|---|---|
| **Resumo do personagem e da missão parado no padrão** | O cartão era montado uma vez em `_build_characters` e `_build_missions`, e nada o refazia | Fonte única `SelectionInfo` e cartão `SummaryCard`, refeitos a cada mudança e ao abrir a tela |
| **"Vida: 0" e "Velocidade: 0,0 m/s" no jogo exportado** | `Script.get_property_default_value()` não devolve o padrão de um `@export` no jogo exportado (no editor e nos testes, devolve) | Constantes `Player.BASE_MAX_HP` e `BASE_SPEED`, também usadas como padrão dos `@export` |
| **Tocar numa classe bloqueada comprava na hora** | `ClassPanel` não tinha "ver" separado de "escolher" | Tocar mostra o resumo com preço e o botão "Desbloquear" |
| **Missão impossível aparecia como disponível** | "Vencer a Lenda" e "Vencer no Santuário" não checavam requisitos | Ficam bloqueadas e dizem o que falta |
| **Sem marca de concluído** | Só havia o total `missoes` | Contador por missão `missao_<id>` (no save v3, sem migração) e estado "concluída ★" |
| **Texto pequeno em 320 px** | Coluna de 600 obrigava a largura lógica de 640 | Coluna de 500 no celular em pé (largura lógica 560): texto cerca de 14% maior |
| **Deitado, o resumo sumia ao rolar a lista** | Coluna única | Em tela larga, o resumo fica numa coluna à esquerda, com rolagem própria |
| **`fases` de `data/chefes.json` não era lido** | Fase 2 fixa no código | Fases lidas dos dados, 3ª fase nos chefes regionais |
| **Só o Brejo tinha evento regional** | `RegionEvent` com textos, cores e sons do Brejo no código | Chaves opcionais nos dados; eventos nos Picos e na Caldeira |

## Mudanças

### Seleção de personagem e missão

- **`SelectionInfo`** (`scripts/ui/selection_info.gd`): funções estáticas.
  - Leem `RunSetup` (a mesma escolha usada na partida), `MetaProgress` e `ContentDB`.
  - Devolvem título, subtítulo, estado, linhas e ação.
- **Resumo do personagem:**
  - nome;
  - classe e posto;
  - estado;
  - vida inicial e velocidade com a mesma conta da partida (Loja, maldições, ficha e equipamento);
  - atributos;
  - recurso e habilidade da classe;
  - passiva;
  - subclasses;
  - preço e Ecos (se bloqueada).
- **Resumo da missão:**
  - objetivo;
  - progresso ("Concluída 2 vezes", "Ainda não concluída");
  - condições: bioma, dificuldade, chefe do bioma às 10:00, aviso se a escolha não serve à missão, maldições e save só leitura;
  - recompensa;
  - requisito (se bloqueada).
- **`SummaryCard`** mostra o resumo com borda, faixa e símbolo por estado: escolhido ✔, disponível, concluído ★, bloqueado ×. O estado não depende só da cor.
- **Listas (`MenuList`):** mesmos símbolos nos cartões. A bloqueada que está sendo vista ganha uma borda de destaque.
- **Escolha que se mantém:**
  - ao abrir Personagens ou Missões, `sync_with_setup()` volta o resumo para o que está escolhido;
  - ao voltar à tela inicial, os textos de "Personagem" e "Missão" acompanham;
  - a partida usa o mesmo `RunSetup` (testado no Godot e no Playwright).
- **Depois de um toque na lista,** a tela rola até o resumo.
- **Ponte de QA (só na build de QA):** comandos `ver:grupo:id` e `topo`. O estado do menu ganha `classe`, `missao`, `selecao`, os dois resumos, a ação e os retângulos dos cartões; a partida ganha `classe` e `missao`.

### Telas do menu no celular

- **Celular em pé:** coluna de 500 (largura lógica mínima 540; em 320 px CSS, 560).
- **Tela larga** (largura lógica de 1.280 ou mais): Personagens e Missões em duas colunas, resumo à esquerda e lista à direita.
- **Botão "Voltar"** de 190 para 168 de largura, para caber na escala máxima em 320 px.

### Regiões: Picos Gélidos e Caldeira de Cinzas

| Região | Evento | Coleta | Perigo | Relíquia regional |
|---|---|---|---|---|
| Picos Gélidos | Cristais de geada | 5 cristais em 22 s | Estalactite: aviso de 1,3 s, raio 1,8 m, 10 de dano, 45% mais lento por 1,5 s | **Coração de geada:** −5% de dano recebido; a esquiva solta uma nova de gelo (recarga 3 s) |
| Caldeira de Cinzas | Núcleos de cinza | 4 núcleos em 24 s | Gêiser de magma: aviso de 1,2 s, raio 2,4 m, 9 de dano, queimadura 4/s por 3 s | **Brasa eterna:** +8% de dano de fogo; ao abater, 15% de chance de explosão de fogo (14 de dano, raio 2,2 m) |

- **Funcionamento:** o mesmo do Brejo.
  - Concluir dá o baú regional com a relíquia da região e Ecos na primeira vez.
  - A relíquia sai em todos os baús depois de vencer o chefe da região.
- **Ambiente:** luz e neblina próprias, som ambiente gerado por código (vento e cristais; borbulhas e estalos) e sons de coleta e perigo.
- **Jogador:** `apply_slow` (vale a lentidão mais forte) e `apply_burn` (pulsos de 0,5 s pela defesa normal; invulnerável não queima).
- **Coleção:** cada relíquia regional diz a região e se já está liberada em todos os baús.

### Chefes em fases

- **`fases` lido de `data/chefes.json`:** `limite`, `tempo`, `ataque` e `reforcos`.
- **Sentinela do Eco:** 2 fases, como antes (partida sem classe idêntica).
- **Chefes regionais:** 3ª fase ("desespero") com 25% da vida.
  - Avisos 35% mais curtos.
  - Ataque novo **Onda de choque**: aviso de 1,2 s com disco no chão e chefe brilhando. Depois, um anel a 7 m/s até 12 m que causa 24 de dano uma vez. A esquiva atravessa.
  - 4 reforços.
  - Banner "entra em desespero! Cuidado com a onda de choque." e barra "· desespero". Som próprio na troca de fase.

### Baú do desafio (só com classe)

- **Quando:** aos 4:00 e depois a cada 3:00, um baú selado aparece a 9 m.
- **Opcional:** ignorado, some em 45 s.
- **Desafio:** encostar chama 3 elites. Derrotar os 3 em 25 s dá um baú **épico**; senão, um **comum**.
- **HUD:** "Baú do desafio: elites 1/3 · 18 s", com barra.
- **Encontro final:** o desafio para.

### Validador de conteúdo

Passa a apontar:
- fases fora de ordem e `tempo` inválido;
- ataque de fase desconhecido;
- relíquia regional com a região trocada;
- quantidade de coleta fora de 1–8;
- perigo sem aviso;
- personagem com classe ou atributo desconhecido;
- relíquia com classe ou região desconhecida.

## Save

- **Continua na versão 3.** As conclusões por missão ficam em `perfil.contadores.missao_<id>`.
- **Um save da 0.7 abre igual** (testado com um save v3 gravado no formato da 0.7). Um save v2 continua migrando para v3.
- **A 0.7 lendo um save da 0.8** só vê contadores a mais.
- **Nenhum campo foi removido nem renomeado.**

## Arquivos

**Novos:**
- `scripts/ui/selection_info.gd` e `scripts/ui/summary_card.gd`;
- `scripts/run/challenge_chest.gd`;
- suítes `tests/suites/selecao.gd`, `telas_menu.gd` e `regioes_e_desafios.gd`;
- `tools/e2e/testes/selecao.spec.js`;
- `docs/decisoes/0020-selecao-com-fonte-unica-e-regioes-em-dados.md`.

**Alterados:**
- **Menu:** `main_menu.gd`, `ui/class_panel.gd`, `ui/run_options_panel.gd`, `ui/menu_list.gd`, `ui/collection_panel.gd`.
- **Partida:** `player.gd`, `main.gd`, `boss_controller.gd`, `sound_bank.gd`, `web_bridge.gd`.
- **Sistemas da partida:** `run/region_event.gd`, `run/run_expansion.gd`, `run/chest_offers.gd`, `profile/run_rewards.gd`, `content/content_validator.gd`.
- **Dados:** `data/biomas.json`, `data/chefes.json`, `data/reliquias.json`.
- **Testes existentes atualizados:**
  - `menu.gd`: textos novos;
  - `interface_expansao.gd`: compra pelo resumo, Coleção;
  - `catalogo.gd`: 20 relíquias;
  - `smoke_test.gd`: Baú do desafio;
  - `run_tests.gd`;
  - `captura_telas.gd`: estados do menu;
  - `playwright.config.js`.
- **Catálogos:** `tools/catalogo/gerar_catalogos.py` e as páginas geradas `wiki-src/mapas/biomas.md`, `itens/reliquias.md`, `chefes/chefes-por-bioma.md` e `docs/design/catalogos/40-expansao-dados.md`.

## Testes e resultados reais

Comandos com `G=Godot_v4.7.2-stable_linux.x86_64`, rodados nesta sessão:

| Verificação | Comando | Resultado |
|---|---|---|
| Lint e formatação | `gdlint` e `gdformat --check` nos `.gd` alterados | sem problemas |
| Suítes | `$G --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd` | **261 testes, 7.340 verificações, 0 falhas, 0 pulados** |
| Seleção | suíte `selecao` (nova) | 11 testes, 303 verificações |
| Telas do menu | suíte `telas_menu` (nova) | 6 testes, 355 verificações: 7 telas × 7 resoluções |
| Regiões e desafios | suíte `regioes_e_desafios` (nova) | 14 testes, 67 verificações |
| Smoke sem classe | `smoke_test.gd` | SMOKE TEST: OK |
| Smoke com classe | `-- --classe=mago --bioma=brejo`, `--classe=guerreiro --bioma=picos`, `--classe=arqueiro --bioma=caldeira` | OK nos três: evento regional concluído e Baú do desafio vencido (1) |
| Simulação longa | `long_simulation.gd -- --segundos=300` | ver "Desempenho" |
| Equilíbrio sem classe | `balance_simulation.gd -- --modo=dps\|partida\|chefe` | ver abaixo |
| Wiki e site | `tools/wiki/test_wiki.py`, `tools/site/test_montar_site.py` | 14 e 7 testes OK |
| Catálogos | `gerar_catalogos.py --verificar` | 0 desatualizados |

**Como os testes reproduzem os erros.**
- **`selecao`** escolhe pela lista, como o jogador, e confere o texto do resumo depois de cada toque. É o caso que falhava na 0.7: o resumo parado.
- **"Vida 0"** só acontecia no jogo exportado, então o teste que o reproduz é o `selecao.spec.js` no Playwright.
- **As suítes novas não rodam no código da 0.7:** dependem das classes novas. Não há execução "antes" para mostrar.

Foi conferido que os testes reprovam quando a regra é quebrada:
- com o limite de largura apertado, `telas_menu` reprova;
- sem a esquiva, o teste da Onda de choque reprova.

### O que as suítes novas conferem

- **`selecao`:**
  - o resumo segue cada escolha de classe e de missão;
  - vida e velocidade iguais às da partida aberta;
  - classe bloqueada: só mostra, com preço; o botão compra e escolhe;
  - missão bloqueada não é escolhida e diz o requisito;
  - concluída mostra ★ e o número de vezes;
  - a escolha se mantém ao navegar;
  - a partida usa a classe e a missão escolhidas;
  - save v3 da 0.7 sem migração.
- **`telas_menu`:** nas 7 resoluções, em cada tela do menu:
  - nada passa da largura;
  - "Voltar", título e área de rolagem à vista;
  - texto com pelo menos 20 unidades lógicas;
  - botões com pelo menos 64;
  - último cartão de cada lista alcançável;
  - escala máxima cabendo;
  - resumo ao lado em tela larga.
- **`regioes_e_desafios`:**
  - eventos dos Picos e da Caldeira (coleta, perigo avisado, lentidão, queimadura);
  - relíquias regionais e seus efeitos;
  - Brejo inalterado;
  - fases lidas dos dados;
  - 3ª fase com Onda de choque e reforços;
  - esquiva que atravessa a onda;
  - Sentinela sem 3ª fase;
  - Baú do desafio: vitória, derrota, ignorado, só com classe, para no encontro final;
  - validador.

### Playwright (`selecao.spec.js`, novo)

No jogo exportado (build de QA), por toque real:
- escolher o Mago e a missão Caçador;
- conferir o resumo (Vida e Velocidade diferentes de zero);
- abrir a partida e ver `classe` e `missao` no estado do jogo.

No perfil de celular em pé, o resumo cabe na largura em 320×568, 360×640, 390×844, 412×915, 720×1280, 915×412 e 1366×768.

Não roda nesta sessão (sem os modelos de exportação Web). Resultado no CI, abaixo.

### Equilíbrio sem classe (referência: deve ser idêntico à 0.7)

| Modo | 0.7 (referência) | 0.8 (esta branch) |
|---|---|---|
| dps | Coroa de cinzas 311/s | Coroa de cinzas 311/s |
| partida | derrota aos 10:38, nível 20, 2.008 abates | derrota aos 10:38, nível 20, 2.008 abates |
| chefe | derrotado em 263,5 s | derrotado em 263,5 s |

Idêntico nos três modos: a partida sem classe não mudou. A Sentinela continua com 2 fases, e o Baú do desafio e os eventos regionais só existem com classe.

**Simulação longa de 300 s com classe:** OK nas três combinações, `SIMULAÇÃO LONGA: OK` em todas:
- Guerreiro nos Picos;
- Arqueiro na Caldeira;
- Mago no Brejo.

Também OK sem classe e no pior caso (`--invulneravel --armas-maximas`).

### Desempenho comparado com a 0.7

Simulação longa de 300 s, rodada em sequência (uma de cada vez) no `main` `a7b4913` e nesta branch, na mesma máquina. Os números são tempo de CPU por quadro, sem renderização: **não** representam um celular.

| Cenário | Versão | Média | p95 | p99 | Nós na árvore | Memória (desde o início) |
|---|---|---|---|---|---|---|
| Sem classe | 0.7 | 2,48 ms | 7,89 ms | 8,90 ms | 335 | +18,3 MB |
| Sem classe | 0.8 | 2,22 ms | 7,17 ms | 8,12 ms | 337 | +18,4 MB |
| Invulnerável, armas máximas (pior caso) | 0.7 | 4,68 ms | 9,55 ms | 10,15 ms | 335 | +16,1 MB |
| Invulnerável, armas máximas (pior caso) | 0.8 | 4,64 ms | 8,03 ms | 9,29 ms | 337 | +16,3 MB |
| Mago no Brejo | 0.7 | 1,34 ms | 3,34 ms | 4,77 ms | 389 | +19,8 MB |
| Mago no Brejo | 0.8 | 1,38 ms | 3,14 ms | 4,26 ms | 391 | +19,9 MB |

**Leitura:**
- **As diferenças estão dentro da variação entre rodadas** (para cima e para baixo). Não há perda de desempenho mensurável.
- **+2 nós fixos:** o `ChallengeChest` e a caixa dele.
- **Picos e Caldeira** (fora da tabela, sem par na 0.7 porque lá não tinham evento):
  - Guerreiro nos Picos: média 2,24 ms, p99 8,25 ms;
  - Arqueiro na Caldeira: média 1,92 ms, p99 7,73 ms.

  As duas rodadas foram feitas com a máquina dividida com outras simulações.

### CI do PR

Workflow do PR no commit `f839c40` ([run 47312326863](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47312326863)): jobs `Testar e exportar` e `Publicar` verdes.

| Etapa no CI | Resultado |
|---|---|
| `gdlint` / `gdformat --check` | sem problemas (27 arquivos alterados conferidos) |
| `run_tests.gd` | 261 testes, 7.340 verificações, 0 falhas |
| Smoke sem classe e com classe | SMOKE TEST: OK nos dois |
| `long_simulation.gd -- --segundos=300` | SIMULAÇÃO LONGA: OK |
| Wiki, site, catálogos | 14 e 7 testes OK; 49 arquivos, 0 desatualizados; Wiki com 142 páginas |
| Playwright QA (3 perfis) | **44 aprovados, 7 pulados, 0 falhas** |
| Playwright produção (3 perfis) | **14 aprovados, 1 pulado, 0 falhas** |
| Renderizador | WebGL 2: ANGLE (Mesa, llvmpipe) nos 3 perfis |
| Prévia | publicada e **verificada no ar** (jogo e Wiki com o commit `f839c40`) |

**`selecao.spec.js`:**
- "o resumo segue a classe e a missão, e a partida usa a escolha" aprovado nos 3 perfis;
- "o resumo cabe na largura de todas as telas" aprovado no celular em pé.

**Testes pulados de propósito** (só fazem sentido num perfil):
- o teste das 7 larguras (só celular em pé);
- "HUD em telas estreitas" (só celular em pé);
- "toque habilitado" (só celulares);
- "Espaço esquiva" (só computador).

## Problemas encontrados e corrigidos

- **"Vida 0" só no jogo exportado:** os testes do Godot não pegavam porque, no editor, o valor padrão do `@export` existe. Agora a constante é a fonte, e o Playwright confere no jogo exportado.
- **Captura de tela travava** quando o botão de missão ainda não existia: o script abre a tela antes de tocar.
- **Escala máxima em 320 px** passava 4 unidades da largura: "Voltar" mais estreito.
- **Catálogos desatualizados no CI** (run 47310320069): regenerados no commit seguinte.

## Limitações conhecidas

- **Sem teste em celular físico.** As 7 resoluções foram testadas no Godot (sem tela) e por emulação no Chromium.
- **Sons e ambientes** dos Picos e da Caldeira são gerados por código e não foram ouvidos por uma pessoa.
- **Sem arte própria:** cristais e núcleos são formas simples que brilham; estalactites e gêiseres usam os discos de aviso.
- **Planície e Santuário** continuam sem evento regional.
- **Equilíbrio** dos eventos, da 3ª fase e do Baú do desafio medido só por testes e pelo smoke, não pelo piloto automático em muitas sementes.
- **As conclusões por missão** contam a partir da 0.8. As da 0.7 aparecem só no total.
- **Personagens** continuam sem retrato: o resumo é texto.

## Pendências do proprietário

- Aprovar ou mudar o design (`PROPOSTO_NAO_APROVADO`):
  - eventos e relíquias dos Picos e da Caldeira;
  - 3ª fase e Onda de choque;
  - Baú do desafio;
  - números.
- Testar a prévia no celular (em pé e deitado):
  - Personagens e Missões;
  - compra de classe pelo resumo;
  - uma partida nos Picos ou na Caldeira com classe.
- Merge do PR e publicação: só com a sua autorização. Até lá, a versão oficial continua 0.7-alpha.
