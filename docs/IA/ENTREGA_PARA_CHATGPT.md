# Entrega para o ChatGPT

> **Atualização pós-merge (04/12/2026):** o conteúdo abaixo registra o pacote original preparado para o PR #23. Desde então, o PR #23 foi integrado e publicado (workflow #47254078083). O PR #25 sincronizou README e metadados de versão; o workflow #47258389454 está validando a republicação documental. A versão oficial atual é 0.7-alpha. Os trechos históricos abaixo descrevem o estado no momento da entrega original e não devem ser usados como estado atual.


*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md`. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git e nos relatórios em `docs/versoes/`. O pacote da 0.6-alpha é o deste arquivo no commit `fec7a3e`.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.7-alpha: vertical slice (Mago e Brejo Sombrio) e HUD mobile responsivo |
| **Versão oficial** | 0.6-alpha (`main` `fec7a3e`, publicada pelo workflow do `main`). Nada da 0.7 é PUBLICADO até o merge e o deploy |
| **Branch** | `claude/bold-clarke-aixtws`, a partir do `main` `fec7a3e` |
| **Pull Request / prévia** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/23 · https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-23/ (Wiki candidata: `/previews/pr-23/wiki/`) |
| **Relatório** | `docs/versoes/0.7-alpha/RELATORIO.md` |
| **Decisão** | 0019 |

## O que mudou no jogo

### Interface (vale para todas as partidas, com ou sem classe)

1. **HUD por modo de tela.**
   - Modos: celular em pé, celular deitado, tablet e computador.
   - O texto fica maior no celular estreito. Num 320×568, a largura lógica é 560 em vez de 720.
   - **Topo:** pausa, vida com números ("90 / 90"), nível, XP, tempo e abates.
   - **Chefe:** nome, barra e porcentagem. Deitado, o chefe e os avisos ficam na barra do topo e não cobrem o personagem.
   - **Evento:** barra de progresso (Fenda do Eco, Lírios do eco).
2. **Arsenal em ícones.**
   - Cada ícone mostra a sigla da arma, o nível "3/5" ou "EVO", e tem a borda na cor do elemento.
   - O último ícone é "Build".
   - Tocar num ícone (ou em "Ver build e armas", na pausa) abre o **painel de detalhes**: armas (nível, elemento, dano, evolução e o que falta), classe, passivas, sinergias e relíquias. O painel pausa o jogo.
3. **Avisos:** até 3 juntos. Cada um fica pelo menos 2 s (3,5 s com "avisos longos").
4. **FPS e número de inimigos:** só com a opção "FPS e inimigos".
5. **Telas estreitas e deitadas:** pausa, level-up, baú e resultados cabem nelas, com rolagem vertical. Deitado, os 3 cartões ficam lado a lado.
6. **Baú:** o título diz origem e raridade ("Baú de elite · Raro", "Baú regional · Épico"); o subtítulo diz o que a raridade garante; a borda tem a cor da raridade.
7. **Configurações novas (Acessibilidade):**

   | Opção | Valores |
   |---|---|
   | Tamanho da interface | pequeno, normal, grande, máximo |
   | Alto contraste | sim / não |
   | Efeitos reduzidos | menos anéis e estouros; tremor pela metade; avisos de perigo nunca reduzidos |
   | Avisos na tela | normais / longos |
   | FPS e inimigos (depuração) | sim / não |

   As configurações antigas continuam valendo.
8. **Controles iguais:**
   - joystick de um dedo;
   - ataque automático;
   - esquiva com duplo toque;
   - mão esquerda ou direita;
   - ajuste do joystick.

   Tocar nos ícones do arsenal não move nem esquiva.
9. **Menu inicial deitado:** JOGAR à esquerda e os 6 botões à direita (em pé, continua uma coluna).
10. **Correção:** o aviso do chefe agora usa o nome do chefe do bioma, e não sempre "Sentinela do Eco".

### Vertical slice (só nas partidas com classe)

1. **Mago, ressonância elemental.**
   - Cada golpe das armas conta para o elemento da arma.
   - Quando a Ruptura arcana dispara, solta também o eco do elemento que mais acertou desde a última vez. Sem golpes, o eco é Arcano.

   | Eco | Efeito |
   |---|---|
   | Fogo (brasas) | aura de 9 de dano, raio 3,2 m, a cada 0,6 s, 5 vezes, queimadura |
   | Gelo (geada) | onda de 14 de dano, raio 5 m, resfriado |
   | Raio (descarga) | cadeia de 20 de dano, 5 saltos, eletrizado |
   | Arcano (refluxo) | devolve 30% da Sobrecarga |

   O rodapé e o painel da build dizem o próximo eco em texto.
2. **Subclasses do Mago:**
   - **Piromante:** a ressonância fica presa no fogo, com brasas 10 vezes;
   - **Criomante:** a habilidade dispara na esquiva;
   - **Tempestário:** recarga de 6 s (era 10).
3. **Sinergia Convergência:** Mago com 3 elementos distintos nas armas. Dá +5% de potência dos estados e solta 2 ecos (os 2 elementos com mais golpes).
4. **Relíquia Grimório ressonante** (rara, só para o Mago): +5% de área, ecos +50% de dano, o Refluxo devolve 45%.
5. **Brejo Sombrio, região de referência.**
   - **Evento Lírios do eco:** aos 75 s e depois a cada 150 s brotam 4 lírios a 7–13 m. Coletar todos em 25 s deixa um **baú regional**.
   - **Risco:** enquanto o evento dura, bolhas de lodo (raio 2,2 m, 12 de dano) são avisadas no chão 1,1 s antes de estourar.
   - **Falha:** se o tempo acaba, os lírios murcham, sem baú.
   - **Relíquia Lírio do brejo** (rara, regional): +0,6 de vida/s. Ao receber dano, solta esporos venenosos (16 de dano, raio 3 m, recarga 4 s).
   - **Ambiente:** neblina, luz e fundo esverdeados; som contínuo do brejo; sapos.
   - **Encontro final:** o evento para.
6. **Progressão permanente** (save versão 3):
   - a primeira vez que o evento é completado dá **+20 Ecos**;
   - **vencer o chefe do Brejo** libera o Lírio do brejo para todos os baús (antes, só sai do baú regional);
   - os resultados mostram o evento e as recompensas;
   - saves antigos migram sem perder nada.

**Sem classe:** nada mudou na jogabilidade. A interface é a nova. As três simulações de referência são idênticas à 0.6:
- dps: Coroa 311/s;
- partida: derrota aos 10:38, nível 20, 2.008 abates;
- chefe: derrotado em 263,5 s.

## Wiki (o Claude Code atualizou só o que é gerado dos dados)

- **Gerador `tools/catalogo/gerar_catalogos.py`:** marca o que é novo da 0.7 com "({TESTADO}, 0.7-alpha, só na prévia)". As constantes são `VERSAO_07`, `NOVOS_07` e `MARCA_07`.
- **Páginas geradas que mudaram:**
  - `personagens/classe-mago`: seção "Ressonância elemental" e as descrições novas das subclasses;
  - `mapas/biomas`: seção "Evento regional: Lírios do eco";
  - `itens/reliquias`: Grimório ressonante e Lírio do brejo;
  - `progressao/sinergias`: Convergência.
- **Nenhum artigo editorial nem o changelog foram escritos à mão.**

**Para o ChatGPT:**
- **Artigo de interface:** HUD por modo de tela, arsenal em ícones, painel de detalhes, opções de acessibilidade. Os dados estão acima.
- **`desenvolvimento/testes`:** seção da 0.7 (dados abaixo).
- **Changelog:** entrada da 0.7-alpha "em revisão".
- **Depois do merge e do deploy:** trocar os `{TESTADO}` da 0.7 por `{PUBLICADO}`. Nas páginas geradas, a troca é feita pelo gerador, em `MARCA_07`.

## Testes (locais, nesta sessão)

| Verificação | Resultado |
|---|---|
| `run_tests.gd` | 230 testes, 6.606 verificações, 0 falhas |
| Suítes novas | `hud_responsivo` (13 testes, 7 resoluções: 320×568, 360×640, 390×844, 412×915, 720×1280, 915×412, 1366×768); `vertical_slice` (17) |
| Smoke | sem classe OK; `--classe=mago --bioma=brejo` OK (evento completo, bolhas, ecos); `--classe=guerreiro` OK |
| Simulação longa 300 s | OK sem classe, com Mago no Brejo e no pior caso (invulnerável, armas máximas) |
| Desempenho comparado com a 0.6 (CPU por quadro, média) | sem classe 1,88 → 1,93 ms; pior caso 3,46 → 3,45 ms; cerca de 90 nós fixos a mais (HUD) |
| Equilíbrio sem classe | idêntico ao `main` (dps, partida, chefe) |
| `gdlint` / `gdformat` | OK |
| Wiki / site / catálogos | OK (140 páginas; 49 arquivos gerados, 0 desatualizados) |
| Playwright (CI, commit `8b72feb`) | QA 40 aprovados e 5 pulados; produção 14 aprovados e 1 pulado; três perfis; WebGL 2 em Mesa/llvmpipe |

## Limitações (para a Wiki não prometer demais)

- **Sem teste em celular físico** nem com pessoas. FPS no celular não medido.
- **Equilíbrio** do Mago, do evento e das relíquias medido só pelo piloto automático.
- **Só o Brejo tem evento regional.**
- **A Coleção do menu não mostra as relíquias regionais liberadas.**
- **Som ambiente gerado por código,** não ouvido por uma pessoa. Sem arte própria para lírios e bolhas.
- **Na Web, a área segura usa as margens mínimas** (a página não usa `viewport-fit=cover`).
- **Design `PROPOSTO_NAO_APROVADO`:** ressonância, subclasses, Convergência, relíquias, evento e números.
