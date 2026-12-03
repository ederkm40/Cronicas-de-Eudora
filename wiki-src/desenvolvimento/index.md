---
titulo: Painel de desenvolvimento
resumo: Etapas integradas, histórico de prompts, versões, roadmap, testes e relatórios do projeto.
---

Esta área acompanha o desenvolvimento. A enciclopédia descreve o que existe no jogo; este painel registra as etapas, decisões, solicitações de desenvolvimento e próximas validações.

## Agora

| | |
|---|---|
| **Versão oficial** | 0.5-alpha — Expansão integrada {PUBLICADO} |
| **Branch principal** | main |
| **Última integração de gameplay** | PR #16, correções pós-merge da expansão, 03/12/2026 |
| **Última integração editorial** | PR #17, atualização da Wiki e changelog da 0.5-alpha, 03/12/2026 |
| **Fase** | 1, protótipo |
| **Próxima prioridade** | Ajustar equilíbrio das classes e evoluir apresentação audiovisual, mantendo a validação externa adiada conforme decisão do proprietário |

## Etapas integradas

Manutenção e documentação não são contadas como novas versões de gameplay.

| Etapa | Entrega | Integração | Estado |
|---|---|---|---|
| 0.1-alpha | Projeto base: controles, câmera, arma automática e hordas | Commit inicial | {PUBLICADO} |
| 0.2-alpha — Ecos da Evolução | Experiência, orbes, level-up e seis melhorias | PR #1 | {PUBLICADO} |
| Infraestrutura da Wiki | Wiki pública, prévias por PR e ferramentas de QA | PR #6 | {PUBLICADO} |
| 0.3-alpha — Grande expansão do combate | Novas armas, ofertas, inimigos, Sentinela do Eco, esquiva, resultados e Ecos | PR #5 | {PUBLICADO} |
| Manutenção pós-0.3 + Documento Mestre | Builds de produção e QA, robustez do save, retomada do joystick e documentação | PR #7 | {PUBLICADO} |
| 0.4-alpha — O Despertar de Eudora | Personalização mobile, feedback audiovisual, evoluções, inimigos, elites, eventos e chefe | PR #10 | {PUBLICADO} |
| Manutenção pós-0.4-alpha | Texto da Atração do eco, EnemyRenderer e decisão técnica 0013 | PR #12 | {PUBLICADO} |
| **0.5-alpha — Expansão integrada** | 12 classes, 36 subclasses, 60 armas, elementos, baús, equipamentos, cinco biomas, missões e progressão | **PR #15 + correções #16 · 03/12/2026** | {PUBLICADO} |
| Documentação pós-0.5-alpha | Página inicial da Wiki, changelog e histórico de versões | PR #17 · 03/12/2026 | {PUBLICADO} |

## O que chegou com a 0.5-alpha

- 12 classes, 36 subclasses e 13 personagens; a escolha de classe é opcional.
- 60 armas de dados em 14 comportamentos, 33 passivas, 12 elementos, 13 estados e 12 reações.
- Sistemas de defesa, baús, 16 relíquias e equipamento persistente.
- 30 inimigos, cinco variantes de chefe, cinco biomas, 12 missões, três dificuldades e oito maldições.
- Maestria, 30 conquistas, bestiário, coleção e 12 cosméticos.
- Menu com Personagens, Missões, Loja, Equipamento, Coleção e Configurações; save v2 com migração.

O primeiro CI pós-merge do PR #15 encontrou uma falha no smoke test. A causa foi corrigida no PR #16: partidas sem classe não recebem baús e o teste verifica que todas as escolhas são resolvidas e que a partida retoma. O CI do PR #16 passou e publicou a versão oficial. O registro da falha permanece no relatório como histórico de correção.

**Estado de design:** a publicação e os testes automatizados não equivalem à aprovação de design. As mecânicas novas da expansão continuam `PROPOSTO_NAO_APROVADO` até decisão do proprietário.

## Validação futura

A validação com 5 a 10 pessoas em celulares físicos continua prevista, mas foi adiada pelo proprietário para depois de mais evolução do jogo. Os testes automatizados não equivalem a essa validação.

## Histórico de prompts utilizados

O arquivo [[desenvolvimento/prompts|Arquivo histórico de prompts]] reúne os pedidos de desenvolvimento por etapa, incluindo objetivo, escopo, restrições, critérios e situação do texto original.

**Regra daqui em diante:** cada nova etapa deve registrar os prompts completos, na ordem em que foram enviados, sem resumir nem reescrever o texto original. Quando um prompt antigo não puder ser recuperado literalmente, o arquivo deve identificá-lo como resumo recuperado ou reconstrução, nunca como transcrição exata.

## O que significa cada estado

| Estado | Significado |
|---|---|
| {PLANEJADO} | Está no plano, mas ainda não existe no jogo. |
| {EM_DESENVOLVIMENTO} | Está sendo construído numa branch e ainda não foi integrado. |
| {IMPLEMENTADO} | O código existe, mas não passou por toda a validação. |
| {TESTADO} | Passou pelos testes registrados, mas pode depender de teste com pessoas. |
| {PUBLICADO} | Está na versão oficial disponível para jogar. |

## Seções

- [[desenvolvimento/versoes]]: histórico de versões.
- [[desenvolvimento/roadmap]]: próximas etapas e pendências.
- [[desenvolvimento/prompts]]: arquivo histórico de prompts.
- [[desenvolvimento/funcionalidades]]: o que existe e o que está planejado.
- [[desenvolvimento/testes]]: como o jogo é testado e resultados registrados.
- [[desenvolvimento/problemas-conhecidos]]: limitações atuais.
- [[desenvolvimento/arquitetura]] e [[desenvolvimento/desempenho]]: visão técnica.
- [[desenvolvimento/previas]]: como testar versões candidatas.
- [[desenvolvimento/relatorios]] · [[desenvolvimento/changelog]] · [[desenvolvimento/eventos-da-partida]] · [[desenvolvimento/decisoes]].
