---
titulo: Funcionalidades
resumo: Funcionalidades presentes na versão oficial 0.5-alpha e conteúdo planejado ou ainda pendente.
ordem: 30
---
## No jogo oficial

| Funcionalidade | Desde | Estado | Artigo |
|---|---|---|---|
| Joystick flutuante e teclado (WASD/setas) | 0.1-alpha | {PUBLICADO} | [[controles]] |
| Câmera 3D ortográfica com aparência isométrica | 0.1-alpha | {PUBLICADO} | [[mapas/chao-de-grade]] |
| Ataques automáticos, hordas de até 300 inimigos, dano por contato e reinício | 0.1-alpha | {PUBLICADO} | [[combate/hordas]] |
| Orbes de experiência, ímã, curva de XP, level-up e seis melhorias | 0.2-alpha | {PUBLICADO} | [[progressao]] |
| Aura de brasas, Lâmina orbital, ofertas, evoluções, trocas e bloqueios | 0.3-alpha | {PUBLICADO} | [[armas]] |
| Novos inimigos, Sentinela do Eco, esquiva, resultados e reinício limpo | 0.3-alpha | {PUBLICADO} | [[inimigos]] · [[chefes/sentinela-do-eco]] · [[controles/esquiva]] |
| Ecos e quatro melhorias permanentes | 0.3-alpha | {PUBLICADO} | [[progressao/melhorias-permanentes]] |
| Pausa manual e configurações mobile persistentes; destro/canhoto; joystick fixo/flutuante | 0.4-alpha | {PUBLICADO} | [[controles/pausa-e-configuracoes]] |
| Raio em cadeia, Coroa de cinzas, Vendaval de lâminas e Pacto do Eco | 0.4-alpha | {PUBLICADO} | [[armas]] · [[progressao]] |
| Tecelão, Semeador, elites, Fenda do Eco, Maré, Calmaria e ataques novos da Sentinela | 0.4-alpha | {PUBLICADO} | [[inimigos]] · [[chefes]] · [[desenvolvimento/eventos-da-partida]] |
| Som procedural, estouros, números de dano e tremor de câmera | 0.4-alpha | {PUBLICADO} | [[desenvolvimento/eventos-da-partida]] |
| 12 classes, 36 subclasses e 13 personagens | 0.5-alpha | {PUBLICADO} | [[personagens/classes]] · [[personagens/personagens-da-expansao]] |
| 60 armas orientadas a dados e 14 comportamentos reutilizáveis | 0.5-alpha | {PUBLICADO} | [[armas/arsenal-da-expansao]] |
| 33 passivas e afinidades elementais | 0.5-alpha | {PUBLICADO} | [[progressao/passivas-da-expansao]] |
| 12 elementos, 13 estados e 12 reações | 0.5-alpha | {PUBLICADO} | [[combate/elementos]] · [[combate/reacoes]] |
| Defesa: esquiva, armadura, resistências, escudos, regeneração, roubo de vida, espinhos e barreiras | 0.5-alpha | {PUBLICADO} | [[combate/defesa]] |
| Baús com quatro raridades, 16 relíquias e equipamento persistente | 0.5-alpha | {PUBLICADO} | [[itens/baus]] · [[itens/reliquias]] · [[itens/equipamento-persistente]] |
| 30 inimigos, cinco variantes de chefe e cinco biomas | 0.5-alpha | {PUBLICADO} | [[inimigos/inimigos-da-expansao]] · [[chefes/chefes-por-bioma]] · [[mapas/biomas]] |
| 12 missões, três dificuldades e oito maldições | 0.5-alpha | {PUBLICADO} | [[progressao/missoes]] · [[progressao/dificuldades-e-maldicoes]] |
| Maestria, 30 conquistas, bestiário, coleção e 12 cosméticos | 0.5-alpha | {PUBLICADO} | [[progressao/maestria]] · [[progressao/conquistas]] · [[progressao/bestiario-e-colecao]] |
| Menu Personagens, Missões, Loja, Equipamento, Coleção e Configurações | 0.5-alpha | {PUBLICADO} | [[desenvolvimento]] |
| Save v2 com migração do perfil anterior | 0.5-alpha | {PUBLICADO} | [[desenvolvimento/arquitetura]] |

A escolha de classe é opcional. Sem classe, a partida preserva a configuração original; baús, classes e o conteúdo específico da expansão são usados em partidas com classe.

A disponibilidade na versão oficial e os testes automáticos **não significam aprovação final de design**. As mecânicas novas de gameplay da 0.4 e da 0.5 continuam `PROPOSTO_NAO_APROVADO` até decisão do proprietário. O equilíbrio permanece provisório.

## Infraestrutura

| Funcionalidade | Estado |
|---|---|
| Publicação automática no GitHub Pages | {PUBLICADO} |
| Testes automáticos e verificação estática no CI | {PUBLICADO} |
| Wiki gerada a partir de `wiki-src/` | {PUBLICADO} |
| Prévia de jogo e Wiki por Pull Request | {PUBLICADO} |
| Playwright em computador e dois perfis mobile emulados | {PUBLICADO} |
| Documentação permanente para desenvolvimento assistido por IA | {PUBLICADO} |
| Build de produção sem ponte de QA; build Web QA restrita ao CI | {PUBLICADO} |
| Validação e migração do save | {PUBLICADO} |
| Documento Mestre de Sistemas e catálogos | {PUBLICADO} como documentação; propostas não aprovam implementação |

## Planejado ou pendente

| Funcionalidade ou validação | Situação |
|---|---|
| Ajustar equilíbrio das 12 classes e combinações de biomas | {PLANEJADO}; valores da 0.5 são provisórios |
| Criar modo dedicado de simulação de balanceamento com classes | {PLANEJADO} |
| Evoluir arte de inimigos, projéteis e invocações | {PLANEJADO}; formas geométricas ainda provisórias |
| Avaliar recompensas para inimigos de elite | {PLANEJADO}; elites ainda não deixam baús |
| Teste com 5 a 10 pessoas em celulares físicos | {PLANEJADO}; adiado pelo proprietário até uma fase posterior de evolução |
| Medir FPS em aparelhos reais com a horda cheia | {PLANEJADO} |
| Aprovar ou rejeitar individualmente as mecânicas experimentais da 0.4 e 0.5 | {PLANEJADO}; decisão do proprietário |
| Loot que muda regras, cidade simples e uma classe completa para o vertical slice | {PLANEJADO}, fase 2 |
| Uma fase com arte e som finais | {PLANEJADO}, fase 2 |
| Exportação Android (APK) | {PLANEJADO}, fase 2 |

Os sistemas planejados não devem ser confundidos com funcionalidades presentes na versão oficial. A validação com pessoas e aparelhos físicos permanece adiada e não é pré-requisito para integrar manutenção ou novas etapas enquanto essa decisão continuar vigente.
