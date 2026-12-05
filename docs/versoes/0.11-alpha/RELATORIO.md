# 0.11-alpha: Fundação técnica (licenças, desempenho e sistema de áudio)

| | |
|---|---|
| **Data** | 05/12/2026 |
| **Branch** | `claude/fundacao-tecnica-0.11` (a partir do `main` `e491cf8`) |
| **Pull Request** | [#38](https://github.com/ederkm40/Cronicas-de-Eudora/pull/38) |
| **Decisão** | 0023 |
| **Save** | `GameSettings` passa à versão 3 (volumes), com migração automática das versões 1 e 2. O perfil do jogador não muda |
| **Situação** | Técnica pronta. Música `PENDENTE_DE_APROVACAO` (aprovação de ouvido do proprietário, obrigatória) |

Outros documentos desta etapa:

- `AUDIO.md`: arquitetura do áudio;
- `desempenho/README.md`: números da medição;
- `prototipos/debug_menu/README.md`: a prova isolada;
- `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`: procedimento de 12 itens e situação de cada ferramenta.

## Objetivo

Três fundações antes de mais conteúdo, na ordem pedida:

1. **Licenças:** uma tela Licenças no jogo, um procedimento de 12 itens para qualquer dependência nova e uma verificação automática (local e no CI).
2. **Orçamento de desempenho:**
   - uma cena de estresse reproduzível, medida nos 3 formatos de tela;
   - uma linha de base versionada;
   - regras de estabilidade, de aviso e de falha.

   Inclui a prova isolada do godot-debug-menu.
3. **Sistema de áudio próprio:**
   - categorias de som e players fixos;
   - música adaptativa com 7 estados (mais a fúria do chefe), transições, prioridade e retomada;
   - música original gerada por código;
   - volumes separados em Configurações;
   - uma demonstração jogável.

Também: corrigir os rótulos de versão. A 0.10 está no ar desde o `main` `e491cf8`.

## Resultado em resumo

| Bloco | Entregue | Situação |
|---|---|---|
| A. Licenças | tela Licenças (menu inicial), `data/licencas.json`, `tools/licencas/verificar_dependencias.py` (+ testes), etapa no CI, procedimento de 12 itens | testado |
| B. Desempenho | `scenes/benchmark.tscn`, métricas, regra de estabilidade, comparador com avisos e falhas, medição no CI (3 formatos) | testado; a linha de base sai da primeira rodada do CI |
| B. godot-debug-menu | prova isolada em `prototipos/debug_menu/` | **descartado** (motivos abaixo) |
| C. Áudio | barramentos, volumes, SoundBank v2, música gerada, diretor de música, gatilhos da partida, Sala de música | testado; **música aguarda escuta do proprietário** |
| Rótulos | 0.10 como versão oficial na Wiki, no README e no site; nova página "Ferramentas avaliadas" | testado (`test_wiki`, `test_montar_site`) |

**Gameplay sem mudança.** As únicas mudanças na partida são sons:

- o baú agora toca "bau" (antes tocava o som de evolução);
- a derrota toca "derrota";
- a música da partida.

Nenhum número de equilíbrio foi alterado.

## Bloco A: licenças

- **`data/licencas.json`** é a fonte única. Seções:
  - `jogo`;
  - `motor` (Godot 4.7.2, MIT);
  - `componentes` (0: o jogo não carrega nada de terceiros);
  - `recursos_proprios` (3: sons, música e modelos feitos por código);
  - `ferramentas_desenvolvimento` (10: não vão para o jogo);
  - `prototipos` (3: ProtonScatter, Sound Manager e godot-debug-menu, todos fora do jogo).
- **Tela Licenças** (`scripts/ui/licenses_panel.gd`, botão LICENÇAS no menu inicial):
  - mostra o jogo, a licença MIT do Godot e os componentes do motor com as licenças completas;
  - essas informações são lidas do próprio executável (`Engine.get_license_text`, `get_copyright_info`, `get_license_info`).
- **Verificação automática** (`tools/licencas/verificar_dependencias.py`):
  - confere que todo addon, plugin, `.gdextension`, mídia (imagem, som, fonte, modelo) e pacote npm/pip do repositório está no manifesto, com licença aceita;
  - mídia sem origem vira "revisão manual";
  - no CI, a etapa "Licenças e dependências" reprova se algo faltar.
  - Resultado atual: `0 componente(s) de terceiros no jogo, 0 addon(s), 10 pacote(s) de desenvolvimento, 3 protótipo(s), 27 arquivo(s) de mídia, 557 arquivos. OK: tudo registrado (0 aviso(s)).`
- **Procedimento de 12 itens:** está em `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`. Vai da necessidade e das alternativas até a licença, a Web sem threads, a medição, o protótipo isolado, o manifesto e a aprovação.

## Bloco B: orçamento de desempenho

### Cena de estresse (`scenes/benchmark.tscn`, `scripts/benchmark/`)

**Fora da build publicada.** O preset de produção a exclui, e `verificar_producao.sh` confere a exclusão.

**Cenário fixo:**

- abre a partida real com o Necromante na Necrópole e semente fixa;
- jogador invulnerável, andando em círculo;
- 5 armas de necromancia;
- horda mantida em 240 inimigos;
- chefe presente e imortal;
- lacaios em ação;
- painéis de escolha fechados sozinhos.

**Fases:**

1. preparar (espera o chefe, 90% da horda e a música gerada);
2. aquecer (5 s);
3. 3 janelas de 10 s.

**Métricas por quadro:** tempo de quadro de parede, draw calls, objetos, primitivas, inimigos, lacaios, entidades e efeitos. Por janela, calcula média, mínimo, máximo, P50, P95, P99 e a média do 1% mais lento. Entre as janelas, usa a mediana.

**Estabilidade:** pelo menos 2 janelas e coeficiente de variação do tempo de quadro ≤ 15%.

**Como rodar:**

- localmente: `GODOT=<godot> bash tools/desempenho/medir_local.sh <saida>`;
- no navegador: comando `medir_desempenho` da ponte de QA;
- no CI: `tools/e2e/testes/desempenho.spec.js`, modo `desempenho`, 3 perfis.

### Comparação (`tools/desempenho/comparar_desempenho.py`)

| Métrica | Aviso | Falha |
|---|---|---|
| draw calls (mediana) | +10% | +25% |
| objetos (mediana) | +25% | +60% |
| quadro médio, quadro P95, FPS médio | 25% pior | 50% pior, **só** se as duas medições forem estáveis e o ambiente for o mesmo (placa, renderizador, build, Web, janela) |
| horda abaixo de 90% do alvo | — | falha (o cenário não foi reproduzido) |

Fora dessas condições, a diferença de tempo vira o aviso "não comparável".

A linha de base vai em `docs/versoes/0.11-alpha/desempenho/linha_de_base.json`. Enquanto ela não existe, o CI propõe uma (`linha_de_base_proposta.json`, impressa no log e salva no artefato "desempenho") e compara com ela mesma. O resultado vai para o resumo da execução.

### Resultados

Ver `desempenho/README.md`. Em resumo, todas as medições foram estáveis, com horda de 240:

**Executável de desenvolvimento, Mesa llvmpipe, nesta sessão, com áudio:**

| Perfil | FPS | P95 | Draw calls |
|---|---|---|---|
| computador | 28,8 | 45 ms | 99 |
| celular-retrato | 45,5 | 28 ms | 105 |
| celular-paisagem | 41,8 | 32 ms | 101 |

Comparado com uma medição anterior ao áudio, o comparador deu 1 aviso (P95 do celular-paisagem). O commit sem áudio, medido de novo na mesma hora, deu o mesmo resultado; logo o áudio não é a causa. Detalhes em `desempenho/README.md`.

**Navegador** (Chrome com SwiftShader, QA exportado): FPS 24,1 no computador, 14,8 no retrato e 14,7 na paisagem; 0 erros no console.

São números de uma máquina sem placa de vídeo. Não valem como desempenho de celular físico.

### godot-debug-menu: descartado

Prova isolada em `prototipos/debug_menu/`: `preparar.sh` monta uma cópia do jogo com o addon no commit fixo `ff12461`, fora do repositório. Medido nativo e na Web.

**Por que foi descartado:**

- **Na Web sem threads,** a coleta de informações do addon nunca roda: CPU e GPU ficam em 0 e "Loading hardware information..." não sai.
- **Sem toque:** abre só com F3; no celular, não abre e o painel fica ilegível.
- **Custo** (painel detalhado):
  - nativo: −7% de FPS e draw calls de 99 para 173;
  - Web computador: 24,1 → 21,3 FPS (−11%);
  - Web retrato: 14,8 → 12,7 (−14%).
- **O que já temos cobre o uso:** a cena de estresse e o relatório JSON dão as mesmas métricas, de forma reproduzível.

**Nada do addon entrou no jogo.** O protótipo está no manifesto de licenças.

## Bloco C: sistema de áudio

Detalhes em `AUDIO.md`.

**Barramentos e volumes:**

- **`AudioBuses`:** barramentos Musica (com reverb e ducking), Efeitos (com Ambiente dentro) e Interface.
- **Volumes 0–100%**, em passos de 10%, para música (60), efeitos (100) e interface (80).
  - Ficam em Configurações, com botões − e + de 72 px (bons para toque), e são salvos.
  - Curva perceptiva: amplitude = fração².
  - "Som" desligado cala tudo; volume 0 cala só o barramento.

**`SoundBank` v2:**

- 13 categorias;
- players fixos (10 de efeitos, 3 de interface, 1 de ambiente), nenhum criado depois;
- sons novos: magia, baú, derrota, clique, voltar e confirmar;
- `register()`, `stop()` e `stop_all()`;
- a API antiga continua igual.

**Música** (`data/musica.json` + `MusicSynth`): composta para o jogo e tocada por síntese própria.

| Peça | Tom e andamento | Camadas e uso |
|---|---|---|
| Trilha | ré menor, 96 bpm, 16 compassos | base, melodia de flauta, combate, intenso. Exploração, combate e combate intenso usam a mesma peça e só ligam camadas |
| Chefe | lá frígio, 128 bpm | base, ritmo, fúria. A fúria entra na fase 2 |
| Evento | 72 bpm | sinos e coro. Fenda, eventos regionais e desafios |
| Vitória | ré maior | toca uma vez |
| Derrota | — | toca uma vez |

Instrumentos: pad, flauta, coro (formantes), cordas, baixo, harpa (Karplus-Strong), sinos e percussão.

**`MusicDirector`** (nó persistente):

- 2 decks com transição cruzada de 2 s;
- camadas com entrada e saída de 1,5 s;
- posição guardada por peça (volta de onde parou);
- prioridade, com vitória e derrota travando a música;
- pedir o estado que já toca não faz nada;
- ducking de −10 dB na pausa.
- **Geração aos poucos:** 8 ms por quadro no menu e 2,5 ms na partida; cerca de 3 s de CPU no total.

**`MusicCues`:** escolhe o estado pela partida.

- **Combate:** a partir de 25 inimigos; **combate intenso:** a partir de 110, com histerese de 70%.
- **Chefe:** e chefe fúria na fase 2 ou mais.
- **Evento:** Fenda, evento regional ou desafio.
- **Vitória / derrota:** no fim da partida.

**Sala de música** (menu inicial → SALA DE MÚSICA): a demonstração.

- 8 estados para tocar e trocar, ouvindo as transições;
- botão Parar;
- um efeito de exemplo por categoria;
- linha de situação com o estado, as camadas e a trava.

## Rótulos de versão

- **0.10-alpha "Auditoria visual" é a versão oficial** em `wiki-src/site.json`, `wiki-src/index.md`, `desenvolvimento/index.md`, `versoes.md` e `README.md`.
- A 0.9 vira histórico e a 0.11 aparece como em desenvolvimento.
- O README registra: **"ProtonScatter nunca foi utilizado na Necrópole do jogo."** Ele só existiu no protótipo isolado.

## Arquivos

| Área | Arquivos |
|---|---|
| Licenças | `data/licencas.json`, `scripts/ui/licenses_panel.gd`, `scripts/main_menu.gd`, `tools/licencas/verificar_dependencias.py`, `tools/licencas/test_verificar_dependencias.py`, `tools/ci/verificar_gdscript.sh` |
| Desempenho | `scenes/benchmark.tscn`, `scripts/benchmark/stress_benchmark.gd`, `scripts/benchmark/benchmark_stats.gd`, `scripts/web_bridge.gd`, `tools/desempenho/*`, `tools/e2e/testes/desempenho.spec.js`, `tools/e2e/playwright.config.js`, `tools/ci/verificar_producao.sh`, `export_presets.cfg` |
| Prova isolada | `prototipos/debug_menu/README.md`, `prototipos/debug_menu/preparar.sh` |
| Áudio | `scripts/audio/audio_buses.gd`, `music_synth.gd`, `music_director.gd`, `music_cues.gd`, `data/musica.json`, `scripts/sound_bank.gd`, `scripts/game_settings.gd`, `scripts/settings_panel.gd`, `scripts/ui/music_room_panel.gd`, `scripts/main.gd`, `scripts/run/run_expansion.gd` |
| Testes | `tests/suites/fundacao_tecnica.gd` (6), `tests/suites/audio.gd` (13), `tests/suites/telas_menu.gd`, `tests/run_tests.gd`, `tests/smoke_test.gd` |
| CI | `.github/workflows/publicar.yml` (licenças, medição, comparação, artefato "desempenho") |
| Docs | este relatório, `AUDIO.md`, `desempenho/README.md`, decisão 0023, registro de ferramentas, Wiki "Ferramentas avaliadas", README, `docs/IA/*`, `docs/TECNICO.md`, changelog |

## Testes e resultados reais (nesta sessão)

| Teste | Resultado |
|---|---|
| `run_tests.gd` (todas as suítes) | **322 testes, 8.007 verificações, 0 falhas** |
| `smoke_test.gd` | passou; a música chegou a "combate_intenso" e usou ≤ 2 decks |
| `long_simulation.gd` | passou (quadro médio 2,53 ms, P95 6,37 ms) |
| `test_verificar_dependencias.py`, `verificar_dependencias.py` | OK; OK sem avisos |
| `test_comparar_desempenho.py` | OK, 11 testes (com a linha de base versionada) |
| `test_wiki.py`, `test_montar_site.py` | OK |
| `gdlint`, `gdformat --check` | sem problemas |
| Navegador local (Chrome, QA exportado, 3 perfis) | cena de estresse sem erros no console; números acima |

O resultado do CI do PR (Playwright QA e produção, medição nos 3 formatos) vai na seção seguinte.

### CI do PR

PR [#38](https://github.com/ederkm40/Cronicas-de-Eudora/pull/38).

| Rodada | Commit | Resultado |
|---|---|---|
| 1 | `9d723d3` | falhou: o teste de navegador da medição exigia a largura exata do canvas e, nos celulares (DPR 2,625), saiu 1 px menor. Corrigido com a folga de 2 px que `jogo.spec.js` já usa |
| 2 | `daba211` | medição OK nos 3 formatos; falhou na comparação: a linha de base proposta, gravada na pasta das medições, era lida como medição. Corrigido no comparador, com teste novo |
| 3 | `50f4883` | **passou**: "Testar e exportar" e "Publicar" |

Na rodada 3:

- **Licenças:** OK, 0 avisos.
- **Testes do jogo:** 322 testes, 8.007 verificações, 0 falhas.
- **Playwright QA:** 44 aprovados, 7 pulados.
- **Playwright produção:** 14 aprovados, 1 pulado.
- **Medição de desempenho:** 3 aprovados, com WebGL 2 em Mesa llvmpipe nos 3 perfis; comparação APROVADO, 0 avisos.
- **Prévia:** **verificada no ar** pelo workflow (jogo e Wiki respondem com o commit `50f4883`): https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-38/

A linha de base (`desempenho/linha_de_base.json`) foi tirada do log dessa rodada. A variação entre máquinas do CI está explicada em `desempenho/README.md`.

## Problemas encontrados e corrigidos

- **Métrica "lógica":** o tempo de processo saía maior que o próprio quadro (36 ms contra 29 ms). Não era confiável e foi retirado.
- **A horda caía com `--fixed-fps`:** a reposição usava tempo real. Agora usa o tempo do jogo, a cada 0,25 s.
- **O rótulo da medição cobria o botão de pausa do HUD:** foi para baixo, no centro.
- **Sala de música:** `clear()` do `MenuList` apagava o `SoundBank` filho. Ele é retirado e devolvido.
- **O teste curto da cena de estresse estourava o tempo** depois que ela passou a esperar a música. A cena agora gera a música antes de começar.

## Limitações conhecidas

- **Música:** é sintetizada e não imita instrumentos gravados. **Falta a aprovação de ouvido do proprietário** (obrigatória). Ajustes de composição só mexem em `data/musica.json`.
- **Navegador:**
  - o áudio só começa depois do primeiro toque (regra dos navegadores);
  - a geração da música custa CPU nos primeiros segundos do menu. Num celular lento, a música da partida pode começar alguns segundos depois.
- **Desempenho:** os números são de máquinas sem placa de vídeo (llvmpipe/SwiftShader). **Celular físico não foi validado.** A linha de base vale para o ambiente do CI, cujas máquinas variam cerca de 20% entre rodadas.
- **Memória:** as peças geradas ocupam cerca de 10 MB.

## Pendências do proprietário

1. Ouvir a música (Sala de música na prévia, ou os WAVs enviados na sessão) e aprovar ou pedir ajustes.
2. Testar volumes e Sala de música num celular físico.
3. Decidir a licença pública do jogo, se quiser uma (o manifesto registra que ela não existe).
4. Aprovar o PR e fazer o merge.
