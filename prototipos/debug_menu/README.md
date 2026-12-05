# Prova isolada: godot-debug-menu (0.11-alpha)

**Veredito: DESCARTADO para o jogo.** Não passou em todos os critérios exigidos (ver abaixo). Nada foi integrado: o jogo não tem `addons/` nem autoload do addon.

- Addon: [godot-debug-menu](https://github.com/godot-extended-libraries/godot-debug-menu), Hugo Locurcio (Calinou) e colaboradores, licença MIT.
- Commit testado: `ff124615a7da981722b3927343b9965a6a156718` (19/11/2025), `plugin.cfg` 1.2.0.
- Data da prova: 05/12/2026. Godot 4.7.2, renderizador Compatibility.

## Como reproduzir

```bash
bash prototipos/debug_menu/preparar.sh /tmp/eudora-debug-menu
```

O script monta **fora do repositório** uma cópia do jogo (commit atual, `git archive`) com o addon no commit fixo e o autoload `DebugMenu`. Na cópia, a cena de medição aceita `--debug-menu=0|1|2` (escondido, compacto, detalhado):

```bash
xvfb-run -a godot --path /tmp/eudora-debug-menu --rendering-driver opengl3 --resolution 1366x768 res://scenes/benchmark.tscn -- --sair-ao-fim --segundos=8 --debug-menu=2
```

No navegador, a cópia foi exportada com o preset "Web QA"; o painel foi aberto com F3 (duas vezes = detalhado) e a medição chamada pelo comando `medir_desempenho`.

## Resultados (medidos nesta sessão)

Máquina da sessão na nuvem, Mesa llvmpipe (renderização por software). Os números absolutos valem só para comparar entre si.

### Computador (executável, 1366×768, 3 janelas de 8 s, 2 repetições)

| Situação | FPS médio (rep. 1 / 2) | P95 do quadro (ms) | Draw calls |
|---|---|---|---|
| Jogo sem o addon | 31,4 / 31,4 | 37,9 / 39,4 | 99 |
| Addon escondido | 31,0 / 33,0 | 41,2 / 36,6 | 98–99 |
| Addon compacto | 30,5 / 31,7 | 40,5 / 39,0 | 103 |
| Addon detalhado | 29,0 / 29,2 | 42,4 / 42,8 | 173 |

Escondido: diferença dentro do ruído. Detalhado: cerca de −7% de FPS e +74 draw calls (os gráficos são redesenhados a cada quadro).

### Navegador (Chrome, build exportada, painel detalhado)

| Formato | FPS sem o addon | FPS com o painel detalhado | Draw calls (sem → com) |
|---|---|---|---|
| computador 1366×768 | 24,1 | 21,3 (−11%) | 98 → 167 |
| celular em pé 412×915 | 14,8 | 12,7 (−14%) | 103 → 172 |

Sem erros no console. Tamanho: o `.pck` da build de QA cresceu cerca de 23 KB (1.026.416 → 1.050.016 bytes); o `.wasm` não muda.

## Critérios

| Critério | Resultado |
|---|---|
| Godot 4.7.2 | Passou: carrega e roda sem erros |
| Renderizador Compatibility | Parcial: FPS e tempo total funcionam; **tempos de CPU e GPU ficam em 0,00** |
| Exportação Web | **Falhou em parte:** o addon faz a configuração numa `Thread`. A nossa exportação Web é sem threads (`thread_support=false`, "single-threaded" no console), e a thread nunca roda: as informações de hardware ficam em "Loading hardware information..." para sempre e a medição de CPU/GPU nunca é ligada |
| Desempenho | Escondido: sem custo mensurável. Detalhado: −7% (computador) a −14% (celular na Web) de FPS e +70 draw calls |
| Tamanho | +23 KB no `.pck` |
| Uso só no desenvolvimento | Possível (preset sem o addon), mas exigiria mudar o `project.godot` do jogo (autoload) e excluir o addon na build publicada |
| Celular | **Falhou:** o painel só abre por teclado (F3), sem toque; no celular em pé o texto fica minúsculo e cobre o HUD (barra do chefe, temporizador, botões das armas) |
| Não interferir no jogo publicado | Exigiria regra nova de exclusão e verificação; não foi integrado |

## Por que descartar

O que o addon mede de útil na nossa exportação Web é o tempo total do quadro e o FPS. A cena de medição da 0.11 (`scenes/benchmark.tscn`) já mede isso com média, P50, P95, P99 e o 1% mais lento, em janelas repetidas, com critério de estabilidade, contagem de entidades e draw calls, e grava tudo em JSON comparável com a linha de base. A linha de depuração do HUD ("FPS e inimigos" nas Configurações) cobre a olhada rápida durante o jogo. O addon acrescentaria ~23 KB, um autoload, uma exceção na build publicada e um painel que não funciona por toque, para entregar menos que as ferramentas próprias na plataforma principal (navegador).

**Reabrir se:** a exportação Web passar a usar threads (então a medição de CPU/GPU funcionaria), ou se for preciso diagnosticar desempenho numa build nativa (computador/Android), onde o addon funciona por completo.
