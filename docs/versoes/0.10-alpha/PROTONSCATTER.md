# ProtonScatter: prova de conceito (0.10-alpha)

*Relatório técnico do Claude Code. Estado: **EXPERIMENTO CONCLUÍDO** — recomendação **não adotar como dependência do jogo**; decisão final do proprietário (`PENDENTE_DE_APROVACAO`).*

## Em uma frase

O ProtonScatter funciona no Godot 4.7.2 com o renderizador Compatibility, inclusive na Web, **desde que a thread fique desligada**. Só que, para o nosso jogo, ele custa mais e não entrega mais do que uma alternativa de ~150 linhas com recursos do próprio Godot. Por isso o jogo ganhou a alternativa própria (`BiomeDecor`) e o addon ficou só no protótipo.

## Fonte e licença

| | |
|---|---|
| Projeto | ProtonScatter, de HungryProton |
| Repositório | https://github.com/HungryProton/scatter |
| Página na Asset Library | a indicada no pedido da etapa; o pedido registra que a versão de lá é marcada como instável. O teste usou o repositório (commit fixo), não a Asset Library. |
| Versão testada | `plugin.cfg` 4.2.0, commit `7198cc00078ebde61307578137c3f35223c6e438` (27/09/2026) |
| Licença | MIT (arquivo `LICENSE.md` do repositório): permite uso comercial, pede manter o aviso de copyright |
| Tamanho | 1,8 MB e 9.338 linhas de GDScript em 83 arquivos (sem a pasta de exemplos, que tem mais 12 MB de modelos `.glb` e um `.blend`) |

O addon **não está no repositório do jogo**. O script `prototipos/protonscatter/preparar.sh` baixa o commit fixo, copia só `addons/proton_scatter` (com a licença) e apaga os exemplos.

## O que foi montado

`prototipos/protonscatter/` é um projeto Godot separado. A pasta `prototipos/` tem `.gdignore`, então nada dela entra no `.pck` do jogo nem nos testes.

- **O mesmo trecho da Necrópole Silente** (48 × 48 m), montado de três jeitos que o protótipo alterna na tela:
  - pelo ProtonScatter;
  - pela alternativa própria;
  - sem decoração.
- **Mesma receita para os dois métodos** (`receita.gd`):
  - peças grandes com espaçamento mínimo (Poisson): lápide, cruz, pedra, árvore morta e coluna quebrada;
  - detalhes aleatórios: capim seco, ossos, vela e pedra;
  - variação de tamanho e giro.
- **Mesmas peças para os dois métodos** (`modelos.gd`): 8 modelos feitos em código com formas simples. Não há arquivo de arte externo.
- **Áreas proibidas**, para provar o controle de posicionamento:
  - uma clareira de 6 m no centro, o lugar do combate;
  - um caminho de 3 m que corta a área.

  No ProtonScatter elas são "formas negativas"; na alternativa, uma função `proibido()`.
- **Atores do jogo:** 41 cápsulas (jogador e inimigos) andando em roda, para ver se a decoração atrapalha a leitura.
- **Câmera:** a mesma do jogo (isométrica ortográfica, 14 m de largura em retrato e 11 m de altura em paisagem), mais uma visão geral do trecho inteiro.
- **Botões:**
  - ProtonScatter, Alternativa própria, Sem decoração;
  - Densidade 1×/2×/3×;
  - Visão jogo/geral;
  - Nova semente.
- **Medições na tela:** geração (ms), tempo de quadro (média e p95), draw calls, nós e memória.
- **Bateria automática** (`?auto=1` na Web, `-- --auto` no computador) que mede tudo e publica o resultado em JSON.

Como abrir:

```bash
bash prototipos/protonscatter/preparar.sh
```

```bash
godot --path prototipos/protonscatter
```

## Resultados

Ambiente das medições: a máquina da sessão na nuvem, **sem placa de vídeo**. O desenho é feito pela CPU (Mesa llvmpipe), tanto no Godot do computador quanto no Chromium (ANGLE sobre llvmpipe). Por isso o tempo de quadro é alto e ruidoso: ele serve para comparar os métodos entre si, **não** prevê o desempenho de um celular. Os números brutos estão em `medicoes/scatter_computador.json` e `medicoes/scatter_web.json`.

### Computador (Godot 4.7.2, Compatibility, janela 720×1280)

| Modo | Densidade | Peças | MultiMesh | Geração | Draw calls (jogo / geral) | Nós | Memória extra |
|---|---|---|---|---|---|---|---|
| Sem decoração | — | 0 | 0 | — | 15 / 16 | 31 | — |
| Alternativa própria | 1× | 844 | 8 | 24–25 ms | 25 / 25 | 39 | +0,3 MB |
| ProtonScatter (padrão, blocos de 15 m) | 1× | 646 | 127 | 122–229 ms | 82 / 151 | 188 | +2,3 MB |
| ProtonScatter sem blocos | 1× | 646 | 9 | 107–129 ms | 26 / 26 | 70 | +1,9 MB |
| Alternativa própria | 2× | 1.662 | 8 | 47–48 ms | 25 / 25 | 39 | +1,9 MB |
| ProtonScatter (padrão) | 2× | 1.282 | 141 | 185–190 ms | 71 / 170 | 202 | +2,5 MB |
| ProtonScatter sem blocos | 2× | 1.282 | 9 | 145–165 ms | 26 / 26 | 70 | +2,1 MB |
| ProtonScatter **com thread** | 1× | 646 | 127 | 108 ms | 83 | 188 | +2,3 MB |

### Web (Chromium, exportação sem threads, 3 perfis)

Os três perfis foram computador 1366×768, celular retrato 412×915 e celular paisagem 915×412, emulando o Pixel 7. Todos usaram WebGL 2 em `ANGLE (Mesa, llvmpipe, OpenGL 4.5)` e terminaram a bateria **sem nenhum erro no console**.

| Modo (densidade 1×, visão de jogo) | Geração (computador / retrato / paisagem) | Draw calls | Concluiu |
|---|---|---|---|
| Alternativa própria | 117 / 125 / 103 ms | 25 | sim |
| ProtonScatter (padrão) | 319 / 397 / 350 ms | 57–86 (geral: 151–156) | sim |
| ProtonScatter sem blocos | 162 / 226 / 241 ms | 26 | sim |
| **ProtonScatter com thread** | — | — | **não**: 0 peças em 8 s, nos 3 perfis |

Na Web, a memória aparece como 0 MB: a exportação de release não informa a memória estática. Não foi possível medir memória no navegador.

### O que cada item pedido mostrou

| Item | Resultado |
|---|---|
| Godot 4.7.2 + Compatibility | **Funciona.** Sem erros no computador nem na Web. |
| Recursos incompatíveis com a Web | **Thread:** o addon reconstrói numa `Thread` por padrão. Na exportação Web sem threads (a nossa), a geração **nunca termina**. Só funciona ligando `dbg_disable_thread`, uma opção **de depuração** do addon, frágil para depender. **Compute shader:** o modificador `relax` usa `RenderingDevice`, que não existe no Compatibility; o addon tem um caminho alternativo, mas o protótipo não usa esse modificador. |
| Distribuição, densidade e variedade | Boa. Poisson, aleatório, proporção por peça, giro e escala funcionam. A contagem difere da alternativa com o mesmo raio (646 × 844), porque cada implementação interpreta o raio de Poisson de um jeito. As duas cobrem a área sem buracos visíveis (capturas). |
| Controle de posicionamento e exclusão | **Funciona**: as formas negativas abrem a clareira e o caminho (captura `scatter_comparacao_geral.jpg`). A alternativa faz o mesmo com uma função de 4 linhas. |
| Custo de processamento | A geração é **3 a 9 vezes mais lenta** que a alternativa. Com os blocos padrão (15 m), cada peça vira vários MultiMesh: **127 MultiMesh e até 170 draw calls** na visão geral, contra 8 MultiMesh e 25 draw calls. Desligando os blocos, o número de draw calls empata, mas a geração continua mais lenta e sobram 70 nós contra 39. |
| Memória | +1,9 a +2,5 MB contra +0,3 a +1,9 MB (computador). A diferença vem dos nós e recursos do addon. |
| Exportação Web | **Funciona**: 585 KB de `.pck`. Foi preciso excluir `presets/*` (cenas do addon que apontam para os exemplos apagados). |
| Celular | Testado **só por emulação** (perfil Pixel 7 no Chromium da nuvem, sem GPU). **Não houve teste em aparelho físico.** |
| Integração com o jogo | O nosso mundo é gerado **durante a partida**, em blocos infinitos em volta do jogador (`WorldObstacles`). O ponto forte do ProtonScatter é montar cenário **no editor** (pintar áreas, caminhos, superfícies). Na partida, ele precisaria de uma pilha de nós por bloco, reconstrução assíncrona e a opção de depuração para a Web. |

## Veredito

1. **Não adotar o ProtonScatter como dependência do jogo.** Ele não tem defeito; o que pesa contra ele no nosso caso:
   - exige uma opção de depuração para funcionar na Web;
   - com a configuração padrão, multiplica as draw calls (o recurso que mais pesa no celular);
   - gera mais devagar;
   - traz 9 mil linhas de código de terceiros para fazer o que ~150 linhas próprias fazem;
   - foi feito para o editor, e o nosso cenário é gerado na partida.
2. **Adotado no jogo:** a alternativa própria virou `scripts/run/biome_decor.gd` (`BiomeDecor`).
   - Peças pequenas, sem colisão.
   - Um MultiMesh por tipo de peça, refeito só quando o jogador muda de bloco de 16 m.
   - Semente própria, sem tocar no sorteio da partida.
   - Lista por bioma em `data/biomas.json` ("decoracao").
   - Custo medido no jogo: **2 a 4 draw calls a mais, conforme o bioma** (um por tipo de peça) e cerca de 250–290 peças em volta do jogador (smoke test).
3. **Quando reconsiderar:** se o jogo ganhar fases **montadas à mão** (uma arena de chefe ou um mapa fixo), o ProtonScatter pode ser útil **só no editor**. O caminho seria:
   - montar no editor;
   - "assar" o resultado em MultiMesh com a ferramenta do próprio addon;
   - exportar sem o addon ativo na partida.

   Isso ainda não foi testado e fica como sugestão `PENDENTE_DE_APROVACAO`.

## Arquivos

- `prototipos/protonscatter/project.godot` e `export_presets.cfg`: projeto separado (Compatibility, Web sem threads).
- `prototipos/protonscatter/preparar.sh`: baixa o addon no commit fixo.
- `prototipos/protonscatter/demo.gd`: cena, interface, medições e bateria.
- `prototipos/protonscatter/receita.gd`: área, áreas proibidas e grupos (comum aos dois métodos).
- `prototipos/protonscatter/modelos.gd`: as 8 peças da Necrópole feitas em código.
- `prototipos/protonscatter/scatter_nativo.gd`: a alternativa própria (Poisson de Bridson + MultiMesh).
- `prototipos/protonscatter/montagem_proton.gd`: a mesma receita montada com o ProtonScatter.
- Capturas:
  - `capturas/scatter_comparacao_jogo.jpg`: sem decoração, alternativa, Proton e Proton sem blocos;
  - `capturas/scatter_comparacao_geral.jpg`: o trecho inteiro;
  - `capturas/scatter_web_*.jpg`: na Web, incluindo a tentativa com thread que não terminou.

## Observações sobre Dialogic 2 e LimboAI (só registro, nada instalado)

Conforme o pedido, nenhuma das duas foi instalada nem integrada. Para uma avaliação futura, ficam estes pontos (não verificados com teste):

- **Dialogic 2** (diálogos): é GDScript puro, então não deve ter barreira de exportação Web. Para o nosso jogo sem diálogos longos, o custo de integrar provavelmente supera o ganho.
- **LimboAI** (árvores de comportamento): tem uma versão em módulo C++ e outra em GDExtension. A nossa exportação Web é **sem suporte a GDExtension** (o log do navegador confirma: "no GDExtension support"), então só a versão em módulo serviria, e ela exige compilar o Godot. Os inimigos do jogo são simulados em lote (arrays do `EnemyManager`), não um nó por inimigo; uma árvore de comportamento por inimigo não combina com essa arquitetura. Só faria sentido para chefes.
