# Changelog

Registro das mudanças funcionais de Crônicas de Eudora, da mais recente para a mais antiga.

**Responsável editorial: ChatGPT.** O Claude Code entrega os dados de cada etapa em docs/IA/ENTREGA_PARA_CHATGPT.md. As entradas são mantidas editorialmente pelo ChatGPT a partir dos relatórios técnicos do Claude Code.

Categorias: **Jogabilidade**, **Interface**, **Desempenho**, **Correção**, **Testes**, **Infraestrutura**, **Documentação**.

---


## 0.12-alpha — Robustez técnica e desempenho (publicada)

**Data:** 06/12/2026 · **PR:** [#42](https://github.com/ederkm40/Cronicas-de-Eudora/pull/42) · **Merge:** `f4ac721` · **Deploy:** workflow pós-merge [#47719043483](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47719043483), concluído com sucesso · **Relatório:** `docs/versoes/0.12-alpha/RELATORIO.md` · **Decisão:** 0024.

- **Jogabilidade:** nenhuma mudança em regras, equilíbrio, conteúdo ou save. A equivalência foi verificada bit a bit em três cenários reproduzíveis e em simulação longa.
- **Desempenho:** geração da música 29% mais barata em CPU; maior passo de ~76 para ~7 ms; memória residual de 38,5 para 11,5 MB; áudio equivalente à 0.11 dentro de 1 LSB. Inimigos: −15% a −28%; desenho dos inimigos: −30% a −35%; habilidades: ~−53%; dano sofrido pelos lacaios: ~−65%; lacaios no total na segunda rodada: −18% a −20% (A/B intercalado).
- **Testes e estresse:** sete cenários combinados; 335 testes, 8.356 verificações, zero falhas; 13 testes de robustez; 15 testes do comparador; smoke, simulação longa, equivalência e Playwright aprovados.
- **Infraestrutura:** medição registra CPU, núcleos e calibração; comparação retorna INCONCLUSIVO quando o ambiente varia; `SystemTimings` mede tempo por sistema.
- **Código:** extração de `EnemyBehaviors`, `EnemyGrid` e `MinionTargeting`, reduzindo `EnemyManager` de 927 para 676 linhas e `MinionArmy` de 947 para 864.
- **Validação pendente:** música `PENDENTE_DE_APROVACAO` (escuta do proprietário) e teste em celular físico ainda não realizado. Nenhuma dessas pendências bloqueou a publicação.
- **Linha de base do CI:** a proposta 0.12 está em `docs/versoes/0.12-alpha/desempenho/linha_de_base_proposta.json`; ainda não foi adotada. O CI continua usando a referência 0.11 até decisão explícita do proprietário.

---
## 0.11-alpha — Fundação técnica (publicada)

**Data:** 05/12/2026 · **PR:** [#38](https://github.com/ederkm40/Cronicas-de-Eudora/pull/38) · **Merge:** `cd37882` · **Relatório:** `docs/versoes/0.11-alpha/RELATORIO.md` · **Decisão:** 0023. O workflow pós-merge confirmou o jogo e a Wiki oficiais no ar.

*Entrada técnica do Claude Code. O ChatGPT pode revisar o texto editorial depois da integração.*

- **Interface:**
  - tela Licenças no menu inicial;
  - Sala de música (demonstração do áudio);
  - volumes de música, efeitos e interface (0–100%) em Configurações, salvos e com botões para toque.
- **Jogabilidade (só som):**
  - música adaptativa composta para o jogo e gerada por código, com 8 estados: exploração, combate, combate intenso, chefe, chefe em fúria, evento, vitória e derrota;
  - sons novos de baú, derrota, magia e interface.

  Nenhum número de equilíbrio mudou. A música está `PENDENTE_DE_APROVACAO` (escuta do proprietário).
- **Infraestrutura:**
  - manifesto `data/licencas.json` e verificação automática de dependências no CI;
  - cena de estresse fora da build publicada, medida no CI em 3 formatos de tela;
  - comparação com linha de base (avisos e falhas).
- **Ferramentas:**
  - godot-debug-menu descartado depois de prova isolada (não funciona na Web sem threads, não abre por toque);
  - procedimento de 12 itens para qualquer dependência nova.
- **Validação pendente:** a música adaptativa aguarda aprovação de ouvido do proprietário (`PENDENTE_DE_APROVACAO`); o teste em celular físico não foi realizado e permanece pendente. Nenhuma dessas pendências bloqueou a publicação.
- **Testes registrados:** 322 testes, 8.007 verificações e zero falhas; Playwright QA 44 aprovados/7 pulados, produção 14 aprovados/1 pulado; medição de desempenho aprovada nos três perfis.
- **Correção documental:** rótulos sincronizados para indicar a 0.11 como versão oficial; o ProtonScatter nunca foi utilizado na Necrópole do jogo.
- **Testes:** 322 testes, 8.007 verificações, 0 falhas; smoke e simulação longa OK.

## 0.10-alpha — Auditoria visual (publicada, versão anterior)

**PR:** [#35](https://github.com/ederkm40/Cronicas-de-Eudora/pull/35), integrado no commit `c2151ad`; correções nos PRs #36 e #37 · **Publicação:** o jogo no ar vem do `main` `e491cf8` (workflow #47449311657). **Relatório:** `docs/versoes/0.10-alpha/RELATORIO.md`.

- **Ambiente:** decoração do chão por bioma (sem colisão, sem efeito no jogo) e halo dos chefes.
- **Estudos:** auditoria visual com capturas reais em 3 perfis; protótipos isolados do ProtonScatter e do Godot Sound Manager, nenhum adotado no jogo.
- **Histórico:** a 0.10 foi a versão oficial imediatamente anterior à 0.11; publicada a partir do commit `e491cf8`.

## Manutenção: Wiki sincronizada e smoke test corrigido (concluída)

**Data:** 04/12/2026 · **PR:** [#36](https://github.com/ederkm40/Cronicas-de-Eudora/pull/36), integrado no commit `92aa8735` · **CI e publicação:** workflow pós-merge [#47440764048](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47440764048), concluído com sucesso. **Versão oficial:** 0.9-alpha.

- **Documentação:** homepage da Wiki sincronizada com a versão 0.9-alpha, incluindo resumo, conteúdo, últimas atualizações e estado real da 0.10-alpha. A publicação em `gh-pages` foi verificada.
- **Testes:** smoke test de expansão corrigido para pressionar e soltar Esc em quadros distintos. No CI pós-merge passaram os testes automatizados, os smoke tests sem classe e com Mago no Brejo, a simulação de 5 minutos, os testes da Wiki/site e Playwright em QA e produção.
- **Estado:** a falha que bloqueava o CI foi resolvida. A 0.10-alpha continua integrada, mas não publicada; aguarda revisão/aprovação de design. A versão oficial permanece 0.9-alpha.

## 0.9-alpha — A Arte dos Mortos (publicada)

**Data:** 04/12/2026 · **PR:** [#30](https://github.com/ederkm40/Cronicas-de-Eudora/pull/30), integrado no commit `2118564` · **Deploy confirmado:** workflow [#47367514712](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47367514712) · **Relatório:** `docs/versoes/0.9-alpha/RELATORIO.md`.

*Entrada técnica do Claude Code. O ChatGPT pode revisar o texto editorial.*

- **Jogabilidade (`PROPOSTO_NAO_APROVADO`):**
  - necromancia com 13 tipos de lacaio com vida, papel e silhueta;
  - fragmentos de alma e Maré de almas;
  - restos de inimigos para detonar, reanimar e alimentar o Carniçal;
  - sacrifício;
  - reerguer limitado, sem laço infinito;
  - 9 regras de lacaio em relíquias, únicos, sinergias e subclasses;
  - 16 armas, 4 passivas, 9 relíquias, 6 sinergias, conjunto do Ossário e 2 afixos;
  - afinidades em 8 classes.
- **Mundo:**
  - Necrópole Silente com o evento Sinos fúnebres;
  - 6 inimigos (Caçador de ossos, Drenador de almas, Falange de lápides e mais 3);
  - o chefe Rei sem túmulo, com o Ritual.
- **Progressão:** 3 missões e 3 conquistas; contador de lacaios no perfil (save continua v3).
- **Documentação:**
  - referências de inspiração permanentes (5 jogos);
  - estudo comparativo quantitativo;
  - página da Wiki sobre as referências;
  - histórico com os prompts literais da 0.7, da 0.8 e da 0.9.
- **Testes:**
  - suítes `lacaios`, `necropole` e `matriz_de_classes`;
  - smoke com necromancia;
  - simulação longa com o Necromante.

---

## 0.8-alpha — Seleção corrigida, menu no celular e regiões (publicada)

**Data:** 04/12/2026 · **PR:** [#28](https://github.com/ederkm40/Cronicas-de-Eudora/pull/28), integrado no commit `a427fdd` · **Deploy confirmado:** workflow [#47321123103](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47321123103) · **Relatório:** `docs/versoes/0.8-alpha/RELATORIO.md`.

*Registro editorial da versão integrada e publicada.*

- **Correção:**
  - o resumo de personagem e de missão segue a escolha;
  - "Vida 0" e "Velocidade 0,0" no jogo exportado corrigidos;
  - tocar numa classe bloqueada mostra o preço em vez de comprar;
  - missões com requisito ficam bloqueadas;
  - a escolha se mantém ao navegar e chega à partida.
- **Interface:**
  - estados escolhido, disponível, concluído e bloqueado com símbolo e cor;
  - coluna mais estreita no celular em pé (texto maior);
  - resumo ao lado da lista em tela larga;
  - Coleção mostra a região das relíquias regionais.
- **Jogabilidade (`PROPOSTO_NAO_APROVADO`):**
  - eventos Cristais de geada (Picos) e Núcleos de cinza (Caldeira), com lentidão e queimadura;
  - relíquias Coração de geada e Brasa eterna;
  - 3ª fase dos chefes regionais com Onda de choque e reforços;
  - Baú do desafio com classe.
- **Progressão:** conclusões por missão no save v3, sem migração.
- **Testes:**
  - 261 testes, 7.340 verificações, 0 falhas;
  - suítes novas `selecao`, `telas_menu` (7 telas × 7 resoluções) e `regioes_e_desafios`;
  - Playwright `selecao.spec.js`.

---

## 0.7-alpha — Vertical slice e HUD mobile responsivo (publicada)

**Data:** 04/12/2026 · **PR:** [#23](https://github.com/ederkm40/Cronicas-de-Eudora/pull/23) · **Merge:** [0aeaebf](https://github.com/ederkm40/Cronicas-de-Eudora/commit/0aeaebf342af2854b6df56187516d9dad36715db) · **Deploy confirmado:** workflow [#47254078083](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47254078083) · **Relatório:** `docs/versoes/0.7-alpha/RELATORIO.md`.

- **Interface:** HUD por orientação e resolução; topo reorganizado, barra de chefe, progresso de evento, arsenal em ícones e painel de detalhes da build.
- **Mobile:** pausa, level-up, baús, configurações, detalhes e resultados adaptados a telas estreitas e paisagem.
- **Acessibilidade:** escala de interface, alto contraste, efeitos reduzidos, avisos prolongados e depuração opcional. Configurações antigas preservadas.
- **Jogabilidade:** Mago com ressonância elemental e quatro ecos; Piromante, Criomante e Tempestário com variações mecânicas.
- **Builds:** Convergência e Grimório ressonante.
- **Região:** Brejo Sombrio com evento Lírios do eco, bolhas de lodo, baú regional, Lírio do brejo e ambiente sonoro/visual.
- **Progressão:** save v3, +20 Ecos na primeira conclusão do evento e desbloqueio permanente da relíquia ao vencer o chefe do Brejo.
- **Testes:** 230 testes, 6.606 verificações e 0 falhas; 13 testes de HUD em sete resoluções; 17 testes da vertical slice; smoke e simulações de 300 s; Playwright QA 40 aprovados/5 pulados e produção 14 aprovados/1 pulado.
- **Limites:** sem teste em celular físico ou com pessoas; FPS real mobile não medido; equilíbrio avaliado por piloto automático; apenas o Brejo possui evento regional. Mecânicas novas `PROPOSTO_NAO_APROVADO` até aprovação de design.

---

## 0.6-alpha — Identidade das classes (publicada)

**Data:** 03/12/2026 · **PR:** [#21](https://github.com/ederkm40/Cronicas-de-Eudora/pull/21), integrado no commit `2565e41` e publicado antes da 0.7 · **Relatório:** `docs/versoes/0.6-alpha/RELATORIO.md`.

- **Jogabilidade:**
  - cada classe ganha recurso e habilidade própria (automática ou na esquiva, recarga de 10 s, posto pelo nível);
  - as 36 subclasses ganham especialização;
  - 22 sinergias de build e 6 essências de elite;
  - baú de elite com três escolhas;
  - baús do tempo com classe a cada 120 s.
- **Equilíbrio:** ajustes em Engenheiro, Arqueiro, Monge, Clérigo, Cavaleiro, Assassino e Druida; explosões "ao abater" crescem 5% por nível (eram 8%).
- **Correção:**
  - explosões em cadeia não disparam outras;
  - a habilidade não age mais no meio de outro golpe.
- **Interface:** medidor do recurso, resumo da build na pausa, dicas de sinergia e especialização nos cartões.
- **Testes:** 199 testes, 5.700 verificações, 0 falhas; modo `classes` na simulação de equilíbrio; partida sem classe idêntica ao `main`.

---

## 0.5-alpha — Expansão integrada (publicada)

**Data:** 03/12/2026 · **PRs:** [#15](https://github.com/ederkm40/Cronicas-de-Eudora/pull/15) e [#16](https://github.com/ederkm40/Cronicas-de-Eudora/pull/16) · **Publicação:** commit `efe8893`; [workflow #47162265724](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47162265724). Jogo e Wiki oficiais verificados.

- **Conteúdo:** 12 classes, 36 subclasses, 13 personagens, 60 armas, 14 comportamentos, 33 passivas, 12 elementos, 13 estados, 12 reações, defesa completa, baús, 16 relíquias e equipamento persistente.
- **Mundo e progressão:** 30 inimigos, cinco biomas, cinco chefes por bioma, três dificuldades, oito maldições, 12 missões, maestria, 30 conquistas, bestiário, coleção e 12 cosméticos.
- **Interface:** menu com Personagens, Missões, Loja, Equipamento, Coleção e Configurações.
- **Correções do PR #16:** partida sem classe preserva arena e equilíbrio originais; baús só aparecem em partidas com classe; mortes em cadeia não quebram os laços de combate; smoke resolve escolhas pendentes e confirma retomada da partida.
- **Testes finais:** 171 testes, 5.435 verificações, 0 falhas; smoke sem classe 10/10; 12 classes × 5 biomas 60/60; simulação de 5 minutos; testes da Wiki/site e Playwright em computador e perfis mobile emulados.
- **Limitações:** equilíbrio das classes provisório; Monge no Santuário tem baixo desempenho e Druida, Necromante e Engenheiro podem morrer cedo em alguns biomas. Sem testes com pessoas ou celulares físicos. Novas mecânicas permanecem `PROPOSTO_NAO_APROVADO` até aprovação de design.

---

## Manutenção pós-0.4-alpha (PR #12)

**Data:** 27/11/2026 · **Merge:** PR #12 · **Versão do jogo:** permanece 0.4-alpha. Esta manutenção não alterou equilíbrio, conteúdo, progressão ou economia.

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos / sistemas | Testes |
|---|---|---|---|---|---|
| Correção | Texto da Atração do eco corrigido para “+20% no raio do ímã dos orbes por nível” | Descrever o efeito real da melhoria | Nenhuma mudança no efeito ou nos preços; a distância final de coleta continua em 0,6 m | scripts/meta_progress.gd | Teste de texto e efeito com dois níveis salvos; ímã resultante de 4,2 m |
| Arquitetura | Desenho dos inimigos extraído para EnemyRenderer | Liberar espaço no EnemyManager, que havia atingido o limite de 20 métodos públicos do gdlint | Nenhuma mudança visual, funcional ou de desempenho identificada | scripts/enemy_renderer.gd, scripts/enemy_manager.gd, scripts/camera_rig.gd; decisão técnica 0013 | Teste de desenho por tipo e geometria da tela |
| Documentação | Relatório da manutenção, decisão 0013, pacote de fatos para IA, Documento Mestre e catálogos atualizados | Alinhar documentação ao estado integrado da 0.4-alpha | Nenhum efeito na build | docs/versoes/manutencao-pos-0.4/, docs/decisoes/, docs/design/, docs/IA/ | Testes da Wiki e montagem do site aprovados |
| Testes | Cobertura ampliada em duas verificações | Proteger a correção do texto/efeito e a extração do desenho | Nenhum efeito na build | tests/suites/ | 73 testes, 4.624 verificações, 0 falhas; lint, smoke e simulação de 300 s aprovados |

**Desempenho:** a simulação de 300 s no main e na branch produziu resultados idênticos. As medições de CPU por quadro ficaram dentro do ruído do servidor, sem ganho ou perda identificável. Isso não representa medição em celular.

**Limites mantidos:** sem teste em celular físico ou com pessoas; os demais problemas conhecidos da 0.4 permanecem. A prévia do PR #12 e os testes de navegador foram verificados pelo workflow do GitHub, com perfis móveis emulados no Chromium.

Relatório técnico: [manutenção pós-0.4-alpha](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/manutencao-pos-0.4/RELATORIO.md) · [PR #12](https://github.com/ederkm40/Cronicas-de-Eudora/pull/12) · [pacote de fatos](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/IA/ENTREGA_PARA_CHATGPT.md).

---

## 0.4-alpha — O Despertar de Eudora (publicada)

**Data:** 26/11/2026 · **Pull Request:** [#10](https://github.com/ederkm40/Cronicas-de-Eudora/pull/10) · **Merge:** [f51db236fd0ae3954178b4354c6641729c58fdf8](https://github.com/ederkm40/Cronicas-de-Eudora/commit/f51db236fd0ae3954178b4354c6641729c58fdf8). A publicação no GitHub Pages foi concluída com sucesso no workflow [#45902410165](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/45902410165).

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos / sistemas | Testes |
|---|---|---|---|---|---|
| Interface | Pausa manual pelo botão II no celular e por Esc/P no computador; painel de configurações | Permitir interromper a partida e ajustar a experiência sem sair do jogo | A pausa abre opções e não substitui as pausas de level-up/resultados | PauseMenu, HUD, controles | Godot e Playwright nos 3 perfis |
| Interface | Configurações persistentes: destro/canhoto, joystick fixo/flutuante, tamanho e altura, som, tremor e números de dano | Adaptar a operação ao jogador | Layout canhoto espelhado; preferências salvas separadas do progresso | GameSettings, FloatingJoystick, PauseMenu | Testes de arquivo, valores inválidos, canhoto, joystick e pausa |
| Jogabilidade | Três evoluções de armas: **Raio em cadeia**, **Coroa de cinzas** e **Vendaval de lâminas** | Criar transformações perceptíveis de build | Cartas douradas de evolução quando os requisitos são cumpridos; uma evolução por arma | WeaponCatalog, Arsenal e sistemas de armas | Suíte despertar e simulações de DPS |
| Jogabilidade | **Pacto do Eco**, melhoria de risco/recompensa | Dar ao jogador uma escolha ofensiva com custo defensivo | Por nível: +25% dano e +15% XP, mas +20% dano recebido; máximo 3 | Upgrades e progressão | Suíte despertar e simulações |
| Jogabilidade | Estados de combate: queimadura, lentidão, empurrão, escudo e vulnerabilidade | Fazer armas e inimigos interagirem | Estados alteram dano, velocidade, proteção e resposta ao impacto | EnemyManager e sistemas de armas | Suíte despertar |
| Jogabilidade | **Tecelão** (suporte) e **Semeador** (controle de área) | Criar ameaças com funções distintas | Tecelão protege inimigos próximos; Semeador cria poças de cinzas anunciadas | EnemyTypes, EnemyManager e GroundEffects | Suíte despertar e simulação prolongada |
| Jogabilidade | Elites **Veloz**, **Blindado** e **Gerador** | Inserir encontros especiais e recompensas | Elites são anunciados, têm modificadores e concedem orbe de 12 XP e cura de 15 | EventDirector, EnemyManager e RunStats | Suíte despertar e smoke test |
| Jogabilidade | Eventos **Fenda do Eco**, **Maré da horda** e **Calmaria** | Variar o ritmo das partidas e criar escolhas de risco | Fenda recompensa permanência por 6 s com escolha extra e cura; Maré acelera hordas e Calmaria reduz sua intensidade | EventDirector e sistemas de eventos | Suíte despertar; recompensa da Fenda ainda sem avaliação humana |
| Jogabilidade | Sentinela do Eco: atordoamento de 2 s e +50% de dano recebido após investida; novo ataque **Prisão de ecos** | Criar uma janela de contra-ataque e ampliar os padrões do chefe | O jogador precisa ler o anel e encontrar sua saída | BossController, EnemyManager e GroundEffects | Suíte despertar e simulações de chefe |
| Interface | Som procedural (12 efeitos), estouros no chão em abates, números de dano seletivos e tremor de câmera | Dar retorno sensorial sem poluir a tela | Opções de som, tremor e números podem ser desligadas | SoundBank e GameFeel | Testes de geração e reprodução; áudio não foi ouvido por uma pessoa |
| Jogabilidade | Raio arcano aplica pequeno empurrão; câmera em paisagem revela 11 m na vertical; resultados exibem elites, Fendas fechadas e armas evoluídas | Melhorar leitura e registro da partida | Feedback e estatísticas ampliados | AutoWeapon, CameraRig, ResultsScreen e RunStats | Testes Godot, smoke e navegador |

**Estado de design:** a personalização mobile já era aprovada. As novas mecânicas de gameplay (evoluções, Pacto do Eco, estados, novos inimigos, elites, eventos e mudanças do chefe) permanecem **PROPOSTO_NAO_APROVADO (experimental)** até decisão individual do proprietário. A integração e publicação não significam aprovação de design nem validação humana.

**Testes registrados na entrega:** 71 testes em 6 suítes, 4.613 verificações e 0 falhas; smoke test; simulação de 300 s no CI; simulações locais de 600 s e 720 s; Playwright QA (24 aprovados, 3 pulados) e produção (11 aprovados, 1 pulado), em desktop e perfis móveis emulados; testes da Wiki e montagem do site aprovados. O workflow pós-merge publicou a build e verificou que o site abriu.

**Limitações:** nenhum teste em celular físico ou com pessoas; FPS real em aparelho não medido; chefe venceu 3/3 simulações automáticas e pode estar fácil; Fenda do Eco não foi avaliada pelo piloto automático; som provisório não foi ouvido por pessoa; pausa não conferida em telas com entalhe. Custo médio por quadro subiu cerca de 10% a 20% e p99 cerca de 33% no servidor de testes, sem equivalência direta com FPS de celular. Detalhes: docs/versoes/0.4-alpha/RELATORIO.md.

---

## Manutenção pós-0.3-alpha + Documento Mestre de Sistemas

**Data:** 26/11/2026 · **Pull Request:** [#7](https://github.com/ederkm40/Cronicas-de-Eudora/pull/7) · **Merge:** `202965a3f1f0f9b18de0d63773da93e2a1ded475`. Esta etapa **não é uma nova versão de gameplay**: a versão oficial na ocasião continuou 0.3-alpha. Não houve mudança de equilíbrio, conteúdo, progressão ou economia.

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos | Testes |
|---|---|---|---|---|---|
| Infraestrutura | Separação definitiva entre build de produção (Web), sem ponte de QA, e build Web QA, usada somente nos testes automatizados | Impedir que ferramentas de teste sejam incluídas no jogo publicado | ?teste=1 não ativa mais a ponte; somente a build de produção é publicada | export_presets.cfg, scripts/main.gd, scripts/web_bridge.gd, tools/ci/, workflow | Verificação: produção 0 referências à ponte, QA 3; Playwright em produção |
| Correção | Validação de estrutura e tipos do arquivo de progresso | Evitar que saves danificados interrompam a leitura ou apaguem dados válidos | Estrutura inválida é preservada em cópia .corrompido e inicia progresso novo; campo inválido é corrigido individualmente; versão futura não é sobrescrita | scripts/meta_progress.gd | Suíte save_e_joystick; conferência ao contrário |
| Correção | Retomada correta do joystick após o level-up | Evitar que o jogador precise soltar e tocar novamente depois da pausa | Dedo mantido retoma o controle; dedo solto deixa o joystick neutro; toques durante a pausa não viram movimento ou esquiva | scripts/floating_joystick.gd | 5 testes Godot e Playwright nos 3 perfis emulados |
| Testes | Executor registra suíte inválida como falha, em vez de travar; cobertura ampliada | Tornar falhas de testes visíveis e confiáveis | Nenhuma mudança de gameplay | tests/run_tests.gd, tests/suites/save_e_joystick.gd | 51 testes, 4.482 verificações, 0 falhas |
| Documentação | Criação do Documento Mestre de Sistemas, com 38 áreas e 30 catálogos | Organizar sistemas, dependências e estados de design, implementação e validação | Não autoriza implementação nem altera a roadmap | docs/design/DOCUMENTO_MESTRE_SISTEMAS.md, docs/design/catalogos/ | 9 catálogos com conteúdo comprovado pelo código; 21 planejados sem entradas fictícias |
| Limpeza | Remoção de scripts/main.gd.orig | Retirar arquivo temporário versionado | Nenhum | scripts/main.gd.orig | Busca por temporários versionados |

**Validação registrada no PR #7:** smoke test e simulação de 300 s aprovados; Wiki (14 testes) e montagem do site (7 testes) aprovadas; Playwright na QA (21 aprovados, 3 pulados por desenho) e na produção (11 aprovados, 1 pulado por desenho), nos três perfis. Não houve teste em celular físico nem teste com pessoas. Detalhes: docs/versoes/manutencao-pos-0.3/RELATORIO.md.

---

## 0.3-alpha: grande expansão do combate (publicada)

**Data:** 26/11/2026 · **Pull Request:** [#5](https://github.com/ederkm40/Cronicas-de-Eudora/pull/5). Detalhes e números em docs/versoes/0.3-alpha/RELATORIO.md.

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos | Testes |
|---|---|---|---|---|---|
| Jogabilidade | Armas novas **Aura de brasas** (pulsos de dano em área) e **Lâmina orbital** (lâminas que giram e cortam), cada uma num espaço próprio, com 5 níveis | Variedade de combate (0.3) | Mais escolhas de build; o Raio arcano continua como arma inicial | scripts/weapon_catalog.gd, arsenal.gd, aura_weapon.gd, orbit_blades.gd | suíte armas_e_ofertas |
| Jogabilidade | Level-up oferece arma nova, evolução de arma ou melhoria; **trocar opções** (2 por partida) e **bloquear** (2 por partida) | Escolhas com mais controle | Cartões com o tipo da oferta e o que muda | scripts/level_up_offers.gd, level_up_panel.gd | suíte armas_e_ofertas |
| Jogabilidade | 4 inimigos novos: Espreitador (rápido), Couraçado (resistente), Lançador (atira com aviso), Volátil (explode com aviso) | Antecipação da 0.4 | Entram aos 45 s, 100 s, 150 s e 210 s | scripts/enemy_types.gd, enemy_manager.gd, enemy_projectiles.gd, ground_effects.gd | suíte inimigos_e_chefe |
| Jogabilidade | **Sentinela do Eco** aos 10 minutos: investida, erupção e rajada com aviso, fase 2 abaixo de 50% | Antecipação da 0.4 e do fim de partida da 0.6 | A partida só é vencida derrotando o chefe | scripts/boss_controller.gd, main.gd | suíte inimigos_e_chefe, navegador |
| Jogabilidade | **Esquiva** por duplo toque no joystick (ou Espaço): 4 m, invulnerável por 0,32 s, recarga de 1,4 s | Antecipação da 0.5 | Mais recursos de movimento sem botão novo | scripts/floating_joystick.gd, player.gd | suíte esquiva_e_encerramento, navegador |
| Interface | Tela de **resultados** (vitória ou derrota) com estatísticas reais e reinício limpo; barra do chefe, linha de armas e indicador de esquiva no HUD | Antecipação da 0.6 | Resumo de cada partida | scripts/results_screen.gd, run_stats.gd, hud.gd | suíte esquiva_e_encerramento |
| Jogabilidade | **Ecos** e 4 melhorias permanentes, salvos no navegador | Primeira progressão entre partidas | Bônus moderados a partir da partida seguinte | scripts/meta_progress.gd | suíte esquiva_e_encerramento |
| Jogabilidade | Equilíbrio: vida dos inimigos +35%/min (era 60%), leva +1 a cada 30 s (era 25 s), cada nível cura 12% da vida, Poder arcano vale para todas as armas | Simulações mostraram derrota antes dos 5 min sem cura | Partidas mais longas; o chefe é alcançável | scripts/enemy_manager.gd, main.gd, upgrades.gd | tests/balance_simulation.gd |
| Desempenho | Colisão dos projéteis do Raio pela grade espacial (antes, cada projétil comparava com todos os inimigos) | Mais projéteis e inimigos | Sem efeito visível | scripts/enemy_manager.gd | testes de efeito, simulação longa |
| Testes | 25 testes novos (41 no total) em 4 suítes; testes de navegador com controles reais; falha automática com erro de script no log | Cobrir os sistemas novos | — | tests/, tools/e2e/, tools/ci/rodar_godot.sh | CI |

---

## Infraestrutura: Wiki, prévias e memória (publicada)

**Data:** 26/11/2026 · **Versão do jogo na ocasião:** 0.2-alpha · **Pull Request:** ver docs/versoes/0.2-alpha-infra/RELATORIO.md.

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos | Testes |
|---|---|---|---|---|---|
| Infraestrutura | Publicação passa a usar o branch gh-pages: jogo oficial na raiz, Wiki em /wiki/, prévias em /previews/pr-N/ | Permitir testar cada Pull Request antes do merge sem substituir a versão oficial | nenhum | .github/workflows/publicar.yml, tools/site/ | tools/site/test_montar_site.py |
| Infraestrutura | Prévia jogável e Wiki candidata para cada Pull Request do próprio repositório, atualizada a cada envio e removida ao fechar | O proprietário precisa testar antes de aprovar | nenhum | .github/workflows/publicar.yml | verificação de URL no workflow |
| Documentação | Wiki pública com 12 categorias e painel de desenvolvimento, gerada por script próprio em Python | Documentação acessível, editável artigo por artigo | nenhum | wiki-src/, tools/wiki/ | tools/wiki/test_wiki.py |
| Documentação | AGENTS.md, docs/IA/, relatórios por versão, decisões técnicas e este changelog | Permitir que qualquer IA continue o projeto | nenhum | AGENTS.md, docs/ | — |

## 0.2-alpha: Ecos da Evolução

**Data:** 26/11/2026 · **Pull Request:** [#1](https://github.com/ederkm40/Cronicas-de-Eudora/pull/1) · **Merge:** e516f21.

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos | Testes |
|---|---|---|---|---|---|
| Jogabilidade | Inimigos derrotados deixam orbes de experiência (1 XP), puxados a 3 m e coletados a 0,6 m | Primeiro sistema de progressão na partida | O jogador precisa circular para coletar | scripts/xp_orbs.gd, scripts/main.gd | test_inimigo_derrotado_gera_orbe, test_coleta_de_orbes_por_proximidade |
| Jogabilidade | Níveis com XP crescente: round(4 × nível^1,35) | Ritmo de evolução | 4, 10, 18, 26, 35… XP por nível | scripts/progression.gd | test_acumulo_de_experiencia, test_subida_de_nivel, test_varios_niveis_de_uma_vez |
| Jogabilidade | Level-up pausa tudo e oferece 3 melhorias diferentes | Escolhas de build | Partida congela durante a escolha | scripts/main.gd, scripts/level_up_panel.gd | test_tres_opcoes_distintas, test_pausa_e_retomada |
| Jogabilidade | 6 melhorias com limites: Poder arcano, Cadência, Núcleo vital, Passos ligeiros, Projétil adicional, Campo de ruptura | Primeiro conjunto de melhorias | Ver tabela em docs/TECNICO.md | scripts/upgrades.gd, scripts/auto_weapon.gd, scripts/player.gd | 6 testes de efeito + test_acumulo_e_limites_das_melhorias |
| Interface | Barra de XP e Nv. no HUD; tela de derrota mostra o nível | Mostrar a progressão | — | scripts/hud.gd | test_acumulo_de_experiencia |
| Correção | Seta dos cartões trocada por » | A fonte da versão web não tinha o símbolo (aparecia um quadradinho) | — | scripts/upgrades.gd | verificação visual no navegador |
| Testes | run_tests.gd (16 testes), smoke test ampliado, long_simulation.gd | Garantir que a progressão funciona de ponta a ponta | — | tests/ | — |
| Infraestrutura | Workflow testa Pull Requests sem publicar | Não publicar versão em revisão | — | .github/workflows/web.yml | — |

## 0.1-alpha: Projeto base

**Data:** 26/11/2026 · **Commit:** 0dd647f (enviado direto ao main, antes da regra de Pull Requests).

| Categoria | Descrição | Motivo | Efeito no jogo | Arquivos | Testes |
|---|---|---|---|---|---|
| Jogabilidade | Personagem com 100 de vida e 5 m/s, joystick flutuante, WASD e setas | Controles para celular com uma mão | — | scripts/player.gd, scripts/floating_joystick.gd | smoke_test.gd |
| Jogabilidade | Câmera isométrica ortográfica fixa, em retrato | Visão escolhida para o projeto | — | scripts/camera_rig.gd | smoke_test.gd |
| Jogabilidade | Arma automática (10 de dano, 0,45 s, 11 m) e hordas de até 300 inimigos | Núcleo do gênero | — | scripts/auto_weapon.gd, scripts/enemy_manager.gd | smoke_test.gd |
| Interface | HUD com tempo, abates, vida, FPS e inimigos; tela de derrota e reinício | — | — | scripts/hud.gd | smoke_test.gd |
| Desempenho | Inimigos e projéteis em arrays + MultiMesh, separação com grade espacial ordenada | 300 inimigos no navegador do celular | — | scripts/enemy_manager.gd | medição local |
| Infraestrutura | Exportação Web sem threads publicada no GitHub Pages a cada envio ao main | Testar no celular pelo navegador | — | .github/workflows/web.yml | — |
