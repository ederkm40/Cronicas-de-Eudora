---
titulo: Histórico de atualizações
resumo: Histórico editorial das atualizações publicadas do jogo.
ordem: 95
---

---

## 0.12-alpha — Robustez técnica e desempenho (publicada)

**Publicada em 06/12/2026 · PR [#42](https://github.com/ederkm40/Cronicas-de-Eudora/pull/42) · Merge `f4ac721`.** O workflow pós-merge [#47719043483](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47719043483) concluiu com sucesso os testes, a exportação e a publicação.

- **Sem mudança para o jogador:** regras, equilíbrio, conteúdo e save permanecem iguais à 0.11-alpha. A equivalência foi verificada por testes bit a bit e simulação longa.
- **Música:** geração 29% mais barata em CPU; maior passo caiu de cerca de 76 ms para 7 ms; memória residual caiu de 38,5 MB para 11,5 MB. O áudio permaneceu equivalente à 0.11 dentro de 1 LSB. **A aprovação auditiva do proprietário continua pendente.**
- **Desempenho:** A/B intercalado registrou reduções de 15% a 28% no processamento de inimigos, 30% a 35% no desenho dos inimigos, cerca de 53% em habilidades e cerca de 65% no dano sofrido pelos lacaios; a segunda rodada de otimização dos lacaios reduziu seu custo total em 18% a 20%.
- **Estresse e medição:** sete cenários combinados reproduzíveis; métricas de FPS, tempos por sistema, memória, entidades, efeitos e recuperação. O comparador identifica mudanças de máquina e pode retornar INCONCLUSIVO em vez de atribuir ruído à versão.
- **Arquitetura:** responsabilidades extraídas para `EnemyBehaviors`, `EnemyGrid` e `MinionTargeting`, além de instrumentação `SystemTimings`.
- **Testes registrados:** 335 testes, 8.356 verificações e zero falhas; 13 testes novos de robustez; smoke tests, simulação longa, equivalência e Playwright passaram. Workflow pós-merge concluído com sucesso.
- **Limitações:** medições usam máquinas virtuais com renderização por software e não representam FPS de celular. **Teste em aparelho físico ainda não realizado.**
- **Linha de base:** a referência 0.12 foi gerada como `linha_de_base_proposta.json`, mas ainda não foi adotada. O CI continua usando a referência 0.11 até decisão explícita do proprietário.

---
## 0.11-alpha — Fundação técnica (publicada)

**Publicada em 05/12/2026 · PR [#38](https://github.com/ederkm40/Cronicas-de-Eudora/pull/38) · Merge `cd37882`.** O workflow pós-merge confirmou que o jogo e a Wiki oficiais estão disponíveis.

- **Licenças:** tela Licenças, manifesto `data/licencas.json` e verificação automática de dependências no CI.
- **Desempenho:** cena de estresse fora da build publicada, medição automatizada nos três formatos de tela e comparação com linha de base. A prova isolada do godot-debug-menu foi descartada.
- **Áudio:** barramentos e volumes separados, SoundBank v2 e música adaptativa original gerada por código, com oito estados e transições; Sala de música no menu.
- **Testes registrados no PR:** 322 testes, 8.007 verificações e zero falhas; smoke e simulação longa OK; Playwright QA 44 aprovados/7 pulados, produção 14 aprovados/1 pulado; medição no navegador nos três perfis aprovada.
- **Limitações:** a música aguarda aprovação de ouvido do proprietário. O teste em celular físico ainda não foi realizado. As medições usam renderização por software e não substituem testes em aparelho real.

---

## 0.10-alpha — Auditoria visual (publicada)

**No ar desde o `main` `e491cf8` · PR [#35](https://github.com/ederkm40/Cronicas-de-Eudora/pull/35) · Merge `c2151ad`; correções nos PRs #36 e #37.**

- **Ambiente:** cada bioma ganhou decoração no chão, que só enfeita (não bloqueia, não fere, não dá nada). Os chefes ganharam um halo, que respeita a opção "Efeitos reduzidos".
- **Estudos:** auditoria visual com capturas reais em 3 formatos de tela. Protótipos isolados do ProtonScatter e do Godot Sound Manager: **nenhum dos dois entrou no jogo**. O ProtonScatter nunca foi utilizado na Necrópole do jogo.
- **Sem gameplay novo:** sem classe, a partida é idêntica à 0.9.

---

## 0.9-alpha — A Arte dos Mortos (publicada)

**Publicada em 04/12/2026 · PR [#30](https://github.com/ederkm40/Cronicas-de-Eudora/pull/30) · Merge `2118564` · Deploy confirmado:** workflow [#47367514712](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47367514712).

- **Necromancia:** 13 tipos de lacaio com vida, papel, alvo preferido e silhueta; fragmentos de alma e a Maré de almas; restos de inimigos para detonar, reanimar ou alimentar o Carniçal; sacrifício; lacaio caído volta por uma fila, sem laço infinito; teto de 36 lacaios.
- **Build:** 16 armas em 4 comportamentos novos, 4 passivas, 9 relíquias e 6 sinergias de necromancia; 9 regras de lacaio em relíquias, únicos, sinergias e subclasses; conjunto do Ossário e 2 afixos; afinidades de lacaio em 8 classes.
- **Mundo:** bioma Necrópole Silente com lápides, covas e o evento Sinos fúnebres; 6 inimigos e 3 comportamentos novos (caça lacaios, drena recursos, falange); o chefe Rei sem túmulo, com o Ritual que pode ser quebrado.
- **Progressão:** 3 missões e 3 conquistas; contador de lacaios no perfil. O save continua na versão 3, sem migração.
- **Pesquisa:** referências de inspiração permanentes e estudo comparativo das cinco referências.
- **Testes registrados no PR:** 295 testes, 7.521 verificações e zero falhas; Playwright QA 44 aprovados/7 pulados e produção 14 aprovados/1 pulado; simulações de 300 s; partida sem classe idêntica à 0.8.
- **Limites:** testes de tela são emulações de navegador, não aparelhos físicos. O Necromante parece forte demais e o ganho de fragmentos pode estar generoso. Mecânicas novas permanecem `PROPOSTO_NAO_APROVADO` até aprovação de design.

---

## 0.8-alpha — Seleção corrigida, menu no celular e regiões (publicada)

**Publicada em 04/12/2026 · PR [#28](https://github.com/ederkm40/Cronicas-de-Eudora/pull/28) · Merge `a427fdd` · Deploy confirmado:** workflow [#47321123103](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47321123103).

- **Correção:** resumos de personagem e missão acompanham a seleção; atributos de vida e velocidade usam valores reais também na exportação; classes bloqueadas exibem preço antes do desbloqueio; missões bloqueadas informam requisitos; seleção é preservada e aplicada à partida.
- **Interface:** auditoria do menu em sete resoluções, com reorganização por largura, resumo em coluna própria em telas largas e melhor legibilidade em celulares.
- **Regiões e combate:** eventos regionais nos Picos Gélidos e na Caldeira de Cinzas, relíquias Coração de geada e Brasa eterna, terceira fase dos chefes regionais com Onda de choque e reforços, e Baú do desafio.
- **Coleção e progressão:** região das relíquias regionais exibida na coleção; contadores de conclusão por missão armazenados no save v3, sem migração de versão.
- **Arquitetura:** seleção centralizada por `SelectionInfo` e `SummaryCard`; fases de chefes e eventos regionais orientados a dados.
- **Testes registrados no PR:** 261 testes, 7.340 verificações e zero falhas; Playwright QA 44 aprovados/7 pulados e produção 14 aprovados/1 pulado; simulações de 300 s e suíte de menus em sete resoluções.
- **Limites:** testes de tela são emulações de navegador, não validação em aparelhos físicos. Mecânicas novas permanecem `PROPOSTO_NAO_APROVADO` até aprovação de design.

---

## 0.7-alpha — Vertical slice e HUD mobile responsivo

**Publicada em 04/12/2026 · PR [#23](https://github.com/ederkm40/Cronicas-de-Eudora/pull/23) · Commit `0aeaebf`.** O workflow pós-merge [#47254078083](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47254078083) concluiu os testes e confirmou o deploy do jogo.

- **Interface mobile:** HUD reorganizado para celular em pé e deitado, tablet e computador; vida com valores, nível, XP, tempo, abates, barra de chefe e progresso de evento em grupos próprios.
- **Arsenal:** armas em ícones compactos com sigla, nível/evolução e cor elemental. O painel de detalhes reúne armas, classe, passivas, sinergias e relíquias.
- **Telas:** pausa, level-up, baús, detalhes e resultados reorganizados para telas estreitas, com rolagem quando necessário.
- **Acessibilidade:** escala da interface, alto contraste, redução de efeitos, avisos prolongados e depuração opcional. Preferências antigas são preservadas.
- **Controles preservados:** joystick de um dedo, ataque automático, esquiva por duplo toque e opção para destros/canhotos.
- **Mago:** ressonância elemental que acompanha os acertos das armas e libera ecos de fogo, gelo, raio ou arcano; Piromante, Criomante e Tempestário alteram o funcionamento.
- **Builds:** sinergia Convergência e relíquia Grimório ressonante, com regras específicas para o Mago.
- **Brejo Sombrio:** evento Lírios do eco, bolhas de lodo anunciadas, baú regional, relíquia Lírio do brejo, atmosfera e áudio próprios.
- **Progressão:** save versão 3; primeira conclusão do evento concede 20 Ecos e a vitória sobre o chefe libera a relíquia regional para outros baús.

**Validação:** 230 testes, 6.606 verificações e zero falhas; smoke tests sem classe, Mago no Brejo e Guerreiro; simulações prolongadas de 300 s; testes de HUD em sete resoluções; Playwright QA 40 aprovados/5 pulados e produção 14 aprovados/1 pulado, em perfis desktop e mobile emulados. O workflow pós-merge da main #47254078083 também concluiu com sucesso e publicou o jogo.

**Limitações:** sem teste em celular físico nem com pessoas; FPS em aparelho real não medido. O equilíbrio foi avaliado por piloto automático, não por jogadores. Só o Brejo possui evento regional. A coleção ainda não exibe as relíquias regionais liberadas. O áudio é procedural e não foi avaliado por uma pessoa. As mecânicas novas permanecem `PROPOSTO_NAO_APROVADO` até aprovação de design.

---

## 0.6-alpha — Identidade das classes, combate avançado e builds (publicada)

**Integrada à main pelo PR [#21](https://github.com/ederkm40/Cronicas-de-Eudora/pull/21) e publicada antes da 0.7.**

- **Classes:** recurso e habilidade próprios para 12 classes e especializações mecânicas para 36 subclasses.
- **Builds:** 22 sinergias e seis essências de elite.
- **Recompensas:** baús de elite com três escolhas e baús temporizados nas partidas com classe.
- **Interface:** medidor do recurso, resumo da build na pausa e dicas de sinergia.
- **Equilíbrio:** simulação específica para classes, subclasses e biomas.

**Limite:** as mecânicas continuam sujeitas à aprovação de design; simulações automáticas não substituem avaliação humana.

---

## 0.5-alpha — Expansão integrada

**Publicada em 03/12/2026 · PRs #15 e #16.**

- **Classes:** 12 classes, 36 subclasses e 13 personagens.
- **Arsenal:** 60 armas de dados, 14 comportamentos reutilizáveis e 33 passivas.
- **Combate elemental:** 12 elementos, 13 estados, 12 reações, resistências, vulnerabilidades e imunidades.
- **Defesa:** esquiva, redução de dano, armadura, resistência elemental, escudos, regeneração, roubo de vida, espinhos e barreiras.
- **Saque:** baús de quatro raridades, 16 relíquias e equipamento persistente com afixos, conjuntos e itens únicos.
- **Mundo:** 30 inimigos, cinco biomas, cinco variantes de chefe, obstáculos, perigos, altares, três dificuldades, oito maldições e 12 missões.
- **Progressão permanente:** maestria, 30 conquistas, bestiário, coleção, 12 cosméticos e recompensas em Ecos.
- **Menu:** Personagens, Missões, Loja, Equipamento, Coleção e Configurações.
- **Correções do PR #16:** partidas sem classe preservam a arena e o equilíbrio originais; baús só aparecem em partidas com classe; mortes em cadeia não quebram os laços de combate; smoke test resolve escolhas pendentes e confirma a retomada da partida.

**Validação:** 171 testes, 5.435 verificações e 0 falhas; smoke sem classe 10/10; smoke com 12 classes × 5 biomas 60/60; simulações de 5 minutos; testes da Wiki e do site; Playwright em computador e perfis mobile emulados. Publicação oficial verificada no commit `efe8893`.

**Limitações:** equilíbrio das classes ainda provisório. Monge no Santuário tem baixo desempenho; Druida, Necromante e Engenheiro podem morrer cedo em alguns biomas. Sem testes com pessoas ou celulares físicos. As mecânicas novas continuam `PROPOSTO_NAO_APROVADO` até aprovação de design.

---
titulo: Changelog
resumo: Registro editorial das mudanças funcionais das versões publicadas.
ordem: 95
---
## 0.4-alpha — O Despertar de Eudora

**Publicada em 26/11/2026 · PR #10.**

- **Mobile:** pausa manual, modo canhoto, joystick fixo ou flutuante, tamanho e altura configuráveis; preferências persistentes.
- **Builds:** Raio em cadeia, Coroa de cinzas e Vendaval de lâminas; Pacto do Eco como escolha de risco/recompensa.
- **Combate:** estados de queimadura, lentidão, empurrão, escudo e vulnerabilidade.
- **Inimigos:** Tecelão, Semeador e elites Veloz, Blindado e Gerador.
- **Eventos:** elites periódicos, Fenda do Eco, Maré e Calmaria.
- **Chefe:** atordoamento após investida, janela de vulnerabilidade e ataque Prisão de ecos.
- **Feedback:** som procedural, estouros nos abates, números de dano seletivos e tremor de câmera.

As mecânicas novas de gameplay continuam experimentais no eixo de design até aprovação individual do proprietário. A personalização mobile já estava aprovada. Não houve teste em celulares físicos nem com pessoas.

## Histórico anterior

- **0.3-alpha:** expansão de armas, inimigos, Sentinela do Eco, esquiva, resultados e progressão permanente.
- **0.2-alpha:** experiência, orbes, level-up e seis melhorias.
- **0.1-alpha:** controles, câmera isométrica, arma automática e hordas.

O registro detalhado, incluindo motivos, arquivos e testes, está no [changelog do repositório](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/CHANGELOG.md).
