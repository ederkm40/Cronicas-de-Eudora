---
titulo: Crônicas de Eudora
resumo: Wiki oficial do RPG de ação isométrico de hordas, com combate automático e progressão roguelite.
---
**Crônicas de Eudora** é um RPG de ação isométrico com combate contínuo contra hordas. A experiência combina movimento controlado pelo jogador, ataques automáticos, escolhas de build durante a partida e progressão permanente entre partidas.

A versão oficial é a **0.11-alpha — Fundação técnica**, integrada pelo PR #38 no commit `cd37882` e publicada no GitHub Pages. Esta etapa acrescenta licenças verificáveis, medição de desempenho com linha de base e áudio próprio com música adaptativa. A versão anterior, 0.10-alpha, havia acrescentado a decoração do chão por bioma e o halo sob os chefes ao conteúdo da **0.9-alpha — A Arte dos Mortos**, que reúne 12 classes, 36 subclasses, 13 personagens, 60 armas da expansão inicial e sistemas de combate elemental, baús, relíquias, equipamento persistente, missões e progressão permanente. A atualização 0.9 acrescenta necromancia com 13 tipos de lacaio, fragmentos de alma, restos de inimigos, sacrifício, 16 armas, 4 passivas, 9 relíquias e 6 sinergias novas. Também introduz a Necrópole Silente, seis inimigos e o chefe Rei sem túmulo. A partida original continua disponível quando nenhuma classe é selecionada.

{{jogar}}

> **Versão oficial: 0.11-alpha — Fundação técnica** {PUBLICADO}
> Integrada pelo PR #38 no commit `cd37882` e publicada no jogo e na Wiki oficiais. Os testes automatizados passaram. A música adaptativa aguarda aprovação de ouvido do proprietário; o teste em celular físico continua pendente.

## Enciclopédia

{{categorias}}

## O que há na versão 0.11-alpha

- **Fundação técnica (0.11):** tela Licenças e manifesto de dependências com verificação no CI; cena de estresse e comparação de desempenho com linha de base; sistema de áudio próprio com barramentos, volumes separados, SoundBank v2 e música adaptativa original gerada por código. A Sala de música permite ouvir os oito estados e os efeitos de exemplo.
- **Ambiente (0.10):** decoração do chão por bioma e halo no chão sob o chefe.

- **Classes e personagens:** 12 classes, 36 subclasses e 13 personagens; escolha de classe opcional.
- **Arsenal e builds:** 60 armas da expansão inicial, 33 passivas, 14 comportamentos, evoluções, além de 16 armas e 4 passivas novas na expansão de necromancia.
- **Combate elemental:** 12 elementos, 13 estados, 12 reações, resistências, vulnerabilidades e sistemas defensivos.
- **Necromancia:** 13 tipos de lacaio, fragmentos de alma, Maré de almas, restos para detonar ou reanimar, sacrifício e limites contra invocações infinitas.
- **Saque e equipamento:** baús de quatro raridades, 9 relíquias novas de necromancia, conjunto do Ossário, afixos e equipamento persistente.
- **Mundo:** seis biomas, incluindo a Necrópole Silente; seis inimigos novos e o chefe Rei sem túmulo, além de obstáculos, perigos, altares, três dificuldades, oito maldições e missões.
- **Progressão permanente:** maestria, conquistas, bestiário, coleção, cosméticos e recompensas em Ecos.
- **Interface:** menu com Personagens, Missões, Loja, Equipamento, Coleção e Configurações; HUD adaptável, acessibilidade, controles mobile e teclado.


## Últimas atualizações

| Data | Versão | O que mudou |
|---|---|---|
| 05/12/2026 | 0.11-alpha | Fundação técnica: licenças, medição de desempenho com linha de base e sistema de áudio próprio; música aguarda aprovação de ouvido (PR #38; commit `cd37882`) |
| 04/12/2026 | 0.10-alpha | Auditoria visual: decoração do chão por bioma e halo dos chefes; protótipos ProtonScatter e Godot Sound Manager descartados (PR #35) |
| 04/12/2026 | 0.9-alpha | Necromancia, 13 tipos de lacaio, fragmentos de alma, restos, 16 armas, 9 relíquias, Necrópole Silente e Rei sem túmulo (PR #30; deploy confirmado) |
| 04/12/2026 | 0.8-alpha | Seleção de personagem e missão corrigida, menu revisto em 7 resoluções, eventos nos Picos e na Caldeira e Baú do desafio (PR #28) |
| 04/12/2026 | 0.7-alpha | HUD mobile responsivo, acessibilidade, Mago, Brejo Sombrio, evento regional, relíquias e save v3 (PR #23; deploy confirmado) |
| 03/12/2026 | 0.6-alpha | Recursos e habilidades de classe, 36 especializações, 22 sinergias e essências de elite (PR #21) |
| 03/12/2026 | 0.5-alpha | Expansão integrada: classes, subclasses, arsenal, elementos, baús, relíquias, equipamento, biomas, missões e progressão permanente (PR #15; correção e publicação no PR #16) |
| 27/11/2026 | Manutenção | Correção do texto da Atração do eco, extração do EnemyRenderer e atualização técnica, sem nova versão de gameplay (PR #12) |
| 26/11/2026 | 0.4-alpha | O Despertar de Eudora: personalização mobile, evoluções, Pacto do Eco, Tecelão, Semeador, elites, eventos, chefe e feedback audiovisual (PR #10) |
| 26/11/2026 | infraestrutura | Manutenção pós-0.3: build publicada sem ponte de QA, recuperação de save, retomada do joystick e Documento Mestre de Sistemas (PR #7) |
| 26/11/2026 | 0.3-alpha | Duas armas novas, quatro tipos de inimigo adicionais, Sentinela do Eco, esquiva, Ecos e resultados |
| 26/11/2026 | infraestrutura | Wiki pública, prévias jogáveis por Pull Request, testes de navegador e documentação permanente |
| 26/11/2026 | 0.2-alpha | Experiência, orbes, level-up e seis melhorias |
| 26/11/2026 | 0.1-alpha | Projeto base: joystick flutuante, arma automática e hordas |

O histórico completo fica no [[desenvolvimento/changelog|Changelog]].

## Estado do desenvolvimento

- **Fase atual:** fase 1, protótipo.
- **Versão oficial:** 0.11-alpha — Fundação técnica (PR #38, commit `cd37882`, publicada no GitHub Pages).
- **Versão anterior:** 0.10-alpha — Auditoria visual (PR #35).
- **Próxima prioridade:** aprovação da música pelo proprietário (escuta) e teste em aparelho físico quando disponível; a validação física não bloqueia a publicação.
- **Validação com pessoas:** a rodada de 5 a 10 jogadores em celulares físicos continua prevista, mas foi adiada pelo proprietário.
- **Acompanhe:** [[desenvolvimento|Painel de desenvolvimento]] · [[desenvolvimento/roadmap|Roadmap]] · [[desenvolvimento/relatorios|Relatórios]]
