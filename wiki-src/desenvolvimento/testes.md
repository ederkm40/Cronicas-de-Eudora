---
titulo: Testes
resumo: Testes automatizados registrados da 0.3-alpha à 0.7-alpha; validação humana e em aparelho físico ainda pendente.
ordem: 40
---
O projeto utiliza testes automáticos no GitHub Actions antes de exportar o jogo e atualizar o site. Os resultados abaixo são os registrados em cada entrega, não uma nova execução desta atualização editorial.

## 0.12-alpha — robustez técnica (publicada)

Resultados registrados no PR #42 e no workflow pós-merge #47719043483, concluído com sucesso.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 335 testes, 8.356 verificações, 0 falhas |
| Suíte de robustez | 13 testes, 349 verificações, 0 falhas |
| Comparador de desempenho | 15 testes aprovados; comparação de tempos com a linha de base 0.11 permanece inconclusiva por falta de dados equivalentes de CPU |
| Equivalência | 3 cenários, 1.500 quadros, estado idêntico bit a bit; simulação longa de 300 s sem alteração nos números de jogo |
| Smoke | Padrão, Mago + Brejo e Necromante + Necrópole: OK |
| Navegador | Playwright QA 44 aprovados; produção 14 aprovados; medição nos 3 perfis aprovada |
| Publicação | Testar/exportar e publicar concluídos com sucesso no workflow pós-merge #47719043483 |

**Limites:** cenários e medições executados em máquinas virtuais com renderização por software. Não representam FPS de celular. O teste em aparelho físico continua pendente. A música também aguarda aprovação auditiva do proprietário.


## 0.9-alpha — A Arte dos Mortos (publicada)

Resultados registrados no PR #30 e no workflow pós-merge #47367514712. A publicação do jogo e da Wiki foi confirmada. Os números abaixo são os registrados na validação da entrega.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 295 testes, 7.521 verificações, 0 falhas |
| Lacaios | Suíte `lacaios`: comportamentos, teto de 36, fila de retorno, fragmentos, restos, regras e travas contra laço infinito |
| Necrópole | Suíte `necropole`: bioma, Sinos fúnebres, Rei sem túmulo e o Ritual |
| Classes | Suíte `matriz_de_classes`: afinidades sem transformar todas as classes em necromantes |
| Smoke | Sem classe, Necromante na Necrópole, Guerreiro na Necrópole e Mago no Brejo |
| Simulação | 300 s sem classe (igual à 0.8) e com o Necromante; equilíbrio comparado com a 0.8 nas mesmas sementes |
| Playwright QA | 44 aprovados, 7 pulados |
| Playwright produção | 14 aprovados, 1 pulado |
| Publicação | Exportação Web, jogo e Wiki publicados e verificados pelo workflow #47367514712 |

**Limites:** os perfis mobile são emulações no Chromium, não aparelhos físicos. Não houve validação humana. As mecânicas novas continuam `PROPOSTO_NAO_APROVADO` no eixo de design.

## 0.8-alpha — seleção, menus e regiões (publicada)

Resultados registrados no PR #28 e no workflow pós-merge #47321123103. A publicação do jogo e da Wiki foi confirmada. Os números abaixo são os registrados na validação da entrega, não uma nova execução desta atualização editorial.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 261 testes, 7.340 verificações, 0 falhas |
| Seleção | Resumos de classe e missão, bloqueios, persistência e início da partida cobertos pela suíte `selecao` |
| Menus | 7 telas × 7 resoluções, com largura, rolagem, tamanho de texto e botões verificados |
| Regiões e desafios | Eventos nos Picos e na Caldeira, relíquias, fases de chefes e Baú do desafio cobertos |
| Simulação | 300 s, combinações com classe e comparação sem classe |
| Playwright QA | 44 aprovados, 7 pulados |
| Playwright produção | 14 aprovados, 1 pulado |
| Publicação | Exportação Web, jogo e Wiki publicados e verificados pelo workflow #47321123103 |

**Limites:** os perfis mobile são emulações no Chromium, não aparelhos físicos. Não houve validação humana. As mecânicas novas continuam `PROPOSTO_NAO_APROVADO` no eixo de design.

## 0.7-alpha — HUD responsivo e vertical slice (publicada)

Resultados registrados pelo Claude Code no PR #23 e em `docs/versoes/0.7-alpha/RELATORIO.md`. A validação da branch e o workflow pós-merge #47254078083 passaram; o deploy oficial do jogo foi confirmado.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 230 testes, 6.606 verificações, 0 falhas |
| HUD responsivo | 13 testes em 320×568, 360×640, 390×844, 412×915, 720×1280, 915×412 e 1366×768, durante partidas e telas de resultado |
| Vertical slice | 17 testes específicos |
| Smoke tests | sem classe, Mago no Brejo e Guerreiro: OK |
| Simulação longa (300 s) | OK sem classe, com Mago no Brejo e no pior caso |
| Wiki e site | 14 testes da Wiki, 7 da montagem do site; 140 páginas e 0 catálogos desatualizados |
| Playwright QA | 40 aprovados, 5 pulados |
| Playwright produção | 14 aprovados, 1 pulado |
| Perfis | computador, celular em pé e deitado, emulados no Chromium |

**Desempenho comparado com a 0.6:** CPU média por quadro sem classe 1,88 → 1,93 ms; pior caso 3,46 → 3,45 ms. Não há medição de FPS em celular físico.

**Limites:** sem aparelho físico nem participantes humanos; equilíbrio do Mago/evento avaliado apenas pelo piloto automático; só o Brejo tem evento regional; a coleção não mostra relíquias regionais liberadas; som procedural ainda não avaliado por pessoa. O design novo continua `PROPOSTO_NAO_APROVADO`.

## 0.6-alpha — identidade das classes (publicada)

Estado: **PUBLICADO**. Resultados registrados pelo Claude Code em `docs/versoes/0.6-alpha/RELATORIO.md`.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 199 testes, 5.700 verificações, 0 falhas (suítes novas `identidade_das_classes` e `builds_e_recompensas`, com as 12 classes e as 36 subclasses uma a uma) |
| Smoke test | sem classe e com Mago no Brejo: OK |
| Simulação longa (300 s) | sem classe e com Druida: OK |
| Partida sem classe | três simulações de equilíbrio idênticas às do `main` |
| Simulação com classe (piloto automático) | cerca de 260 partidas de até 10 min, em todas as classes e subclasses e nos 5 biomas |
| Navegador (Playwright, CI do PR #21) | QA 33 aprovados e 3 pulados; produção 11 aprovados e 1 pulado; computador, celular em pé e deitado (emulados) |

O piloto automático não prova diversão nem equilíbrio humano.

## 0.5-alpha — expansão (PR #15) e correção pós-merge (PR #16)

Estado: **PUBLICADO** (a correção do PR #16 passou no CI do `main` e a 0.5-alpha foi publicada, conforme o PR #17).

- **Expansão (PR #15):** 168 testes, 5.391 verificações e 0 falhas. Smoke test sem classe e com Mago no Brejo. Simulação longa sem e com classe. Playwright no CI: QA 33 aprovados e 3 pulados; produção 11 aprovados e 1 pulado, nos três perfis.
- **Falha depois do merge:** o CI do `main` reprovou no smoke test ("cada nível ganho deveria ter uma opção escolhida"; "a partida não deveria terminar presa na pausa").
  - Causa: um baú abriu na partida sem classe, e o roteiro não o fechava.
  - Consequência: a partida ficou pausada, com um level-up represado.
  - Por isso, nada foi publicado.
- **Correção (PR #16):** resultados locais registrados.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 171 testes, 5.435 verificações, 0 falhas |
| Smoke test sem classe | 10 de 10 aprovados |
| Smoke test com as 12 classes × 5 biomas | 60 de 60 aprovados. Em 3 casos o jogador morreu depois dos 40 s, e o roteiro avisa isso. |
| Simulação longa (300 s) | Aprovada sem classe, com Mago na Caldeira e com Necromante invulnerável no Santuário, sem erros |
| Equilíbrio sem classe | Idêntico ao da versão publicada (`7954a67`) nos modos dps, partida e chefe |

O smoke test agora termina **resolvendo todas as escolhas**:

1. Respeita o intervalo de 0,35 s dos cartões e escolhe até não sobrar level-up nem baú.
2. Confere que nenhum painel ficou aberto.
3. Confere que a partida voltou a correr.

No CI do PR #16, os mesmos testes passaram. O Playwright teve 33 aprovados e 3 pulados na build de QA e 11 aprovados e 1 pulado na de produção, nos três perfis.

## Manutenção pós-0.4-alpha — PR #12

A manutenção registrou **73 testes em seis suítes, 4.624 verificações e zero falhas**. Foram acrescentados dois testes: desenho dos inimigos por tipo/geometria da tela e texto/efeito do ímã da Atração do eco.

| Verificação | Resultado registrado |
|---|---|
| gdlint scripts tests | Sem problemas |
| gdformat --check | Sem alterações pendentes nos arquivos alterados |
| Testes do Godot | 73 testes, 4.624 verificações, 0 falhas |
| Smoke test | Aprovado |
| Simulação longa | 300 s, aprovada |
| Wiki / montagem do site | Aprovados |
| Playwright no CI | QA: 24 aprovados, 3 pulados; produção: 11 aprovados, 1 pulado, nos três perfis |

A comparação de uma simulação de 300 s entre main e a branch produziu partidas idênticas. As medições de CPU por quadro ficaram dentro da variação normal do servidor, sem ganho ou perda identificável. Os perfis móveis do Playwright são emulações no Chromium, não aparelhos físicos.

Relatório: [manutenção pós-0.4-alpha](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/manutencao-pos-0.4/RELATORIO.md) · [PR #12](https://github.com/ederkm40/Cronicas-de-Eudora/pull/12).

## 0.4-alpha — PR #10

### Godot e simulações

A 0.4-alpha registrou **71 testes em seis suítes, 4.613 verificações e zero falhas**. A nova suíte despertar.gd acrescentou 20 testes, cobrindo evoluções, Pacto do Eco, elites, Tecelão, Semeador, chefe, Fenda, Maré, configurações mobile, canhoto, joystick fixo, pausa, sons e números de dano.

| Verificação | Resultado registrado |
|---|---|
| gdlint | Sem problemas no CI |
| gdformat --check | 34 arquivos sem alterações de formatação |
| Testes do Godot | 71 testes, 4.613 verificações, 0 falhas |
| Smoke test | Aprovado; elite, Fenda, pausa, sons e estouros forçados |
| Simulação prolongada no CI | 300 s, aprovada |
| Simulações locais prolongadas | 600 s e 720 s no cenário invulnerável com armas máximas; nós constantes e memória estável |
| Wiki / montagem do site | Testes aprovados |
| Build de produção | Sem ponte de QA; QA permanece restrita aos testes |

### Navegador

| Build | Resultado registrado |
|---|---|
| QA, computador, celular em pé e deitado | 24 aprovados, 3 pulados por desenho |
| Produção, computador, celular em pé e deitado | 11 aprovados, 1 pulado por desenho |

Os perfis de celular são emulações de tela e toque no Chromium de computador. Não equivalem a aparelhos físicos.

### Balanceamento e desempenho

As simulações de balanceamento são instrumentos automáticos, não jogadores humanos:

- O piloto automático venceu a Sentinela nas 3 sementes do encontro final, levando de 165,7 a 263,5 segundos. Isso sugere que o chefe pode ter ficado fácil demais.
- O piloto não entra na Fenda do Eco; portanto, o valor real da recompensa não foi medido.
- O custo médio de CPU por quadro subiu aproximadamente 10% a 20% e o p99 cerca de 33% em relação à 0.3, no mesmo servidor de testes.
- O primeiro quadro pode chegar a aproximadamente 55 ms pela geração dos sons. Os sons ficam em cache e não são sintetizados novamente a cada partida.
- **O FPS em celular físico não foi medido.**

Relatório técnico: [0.4-alpha — O Despertar de Eudora](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/0.4-alpha/RELATORIO.md). Workflow de integração: [GitHub Actions #45902410165](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/45902410165).

## Manutenção pós-0.3-alpha (PR #7)

A etapa de manutenção registrou **51 testes em cinco suítes, 4.482 verificações e zero falhas**.

| Verificação | Resultado registrado |
|---|---|
| Testes do Godot | 51 testes, 4.482 verificações, 0 falhas |
| Conferência ao contrário (save e joystick) | 5 testes falham quando as correções são removidas |
| Smoke test | Aprovado |
| Simulação prolongada de 300 s | Aprovada |
| Wiki / montagem do site | 14 / 7 testes aprovados |
| Verificação das builds | Produção: 0 referências à ponte de QA; QA: 3 |
| Playwright na build Web QA, 3 perfis | 21 aprovados, 3 pulados por desenho |
| Playwright na build de produção, 3 perfis | 11 aprovados, 1 pulado por desenho |

## 0.3-alpha

A 0.3-alpha registrou **41 testes em quatro suítes e 4.370 verificações**.

| Suíte | Cobertura |
|---|---|
| progressao.gd | XP, coleta, level-up, melhorias, limites, pausa, derrota e reinício |
| armas_e_ofertas.gd | Arsenal, Aura, Lâmina, níveis, ofertas, troca e bloqueio |
| inimigos_e_chefe.gd | Mistura por tempo, comportamentos, avisos, chefe, fases e vitória |
| esquiva_e_encerramento.gd | Esquiva, invulnerabilidade, resultados, reinício e progressão permanente |

## Limite da validação

**Ainda não houve teste com pessoas nem em celular físico.** A validação com 5 a 10 jogadores foi adiada pelo proprietário para depois de mais evolução do jogo. Os testes automatizados continuam necessários, mas não provam conforto de uso, diversão ou equilíbrio para pessoas.
