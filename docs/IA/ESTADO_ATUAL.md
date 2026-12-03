# Estado atual do projeto

*Atualizado em 03/12/2026, após a publicação da 0.5-alpha, o merge do README e a auditoria das páginas públicas da Wiki.*

| | |
|---|---|
| **Versão oficial do jogo** | 0.5-alpha — Expansão integrada |
| **Commit oficial do jogo** | `efe8893` (PRs #15 e #16) |
| **Commit atual da main** | `52ecb6e` (PR #18, README atualizado) |
| **Commit atual da Wiki pública** | `183699f` em `gh-pages` |
| **Jogo oficial** | https://ederkm40.github.io/Cronicas-de-Eudora/ |
| **Wiki oficial** | https://ederkm40.github.io/Cronicas-de-Eudora/wiki/ |
| **Situação da Wiki pública** | A capa mostra 0.5-alpha, mas várias categorias e rodapés ainda exibem 0.3/0.4 e dizem que a expansão está em prévia. A sincronização integral das fontes está no [PR #20](https://github.com/ederkm40/Cronicas-de-Eudora/pull/20), aberto para revisão. |
| **README** | Atualizado para 0.5-alpha pelo PR #18, merge commit `52ecb6e`; CI do PR aprovado. |
| **Fase** | 1, protótipo |

## Entregas oficiais da 0.5-alpha

- 12 classes, 36 subclasses e 13 personagens.
- 60 armas orientadas a dados, 14 comportamentos reutilizáveis e 33 passivas.
- 12 elementos, 13 estados, 12 reações e sistemas defensivos.
- 16 relíquias, baús e equipamento persistente com 5 raridades, 5 espaços, 26 afixos, 4 conjuntos e 11 itens únicos.
- 30 inimigos, 5 variantes de chefe, 5 biomas, 12 missões, 3 dificuldades e 8 maldições.
- Maestria, 30 conquistas, bestiário, coleção e 12 cosméticos.
- Menu Personagens, Missões, Loja, Equipamento, Coleção e Configurações; save v2 com migração.

A partida sem classe preserva a experiência original. Baús e conteúdo de classe são ativados nas partidas com classe.

## PRs relevantes

- [PR #15](https://github.com/ederkm40/Cronicas-de-Eudora/pull/15): expansão integrada.
- [PR #16](https://github.com/ederkm40/Cronicas-de-Eudora/pull/16): correções pós-merge; CI aprovado e publicação oficial do jogo.
- [PR #17](https://github.com/ederkm40/Cronicas-de-Eudora/pull/17): atualização editorial inicial da Wiki e changelog.
- [PR #18](https://github.com/ederkm40/Cronicas-de-Eudora/pull/18): README atualizado para 0.5-alpha; merge commit `52ecb6e`.

## Validação registrada

- 171 testes do Godot, 5.435 verificações, zero falhas.
- Smoke sem classe: 10/10; smoke com 12 classes × 5 biomas: 60/60, com mortes após 40 s em três cenários relatadas pelo roteiro.
- Simulações de 300 s sem erros.
- Playwright: QA 33 aprovados e 3 pulados; produção 11 aprovados e 1 pulado, em computador e perfis mobile emulados.
- Os perfis mobile são emulação Chromium, não celulares físicos. Não houve teste com pessoas.

## Limitações conhecidas

- Equilíbrio provisório: Monge no Santuário tem baixo número de abates; Druida, Necromante e Engenheiro podem morrer cedo em algumas combinações.
- `balance_simulation.gd` ainda não tem modo de balanceamento dedicado às classes.
- Arte de inimigos, projéteis e invocações ainda é provisória.
- Elites não deixam baú.
- `EnemyManager`: 848 linhas e 19 métodos públicos.
- Não há validação em celulares físicos nem medição de FPS em aparelhos.

## Estado de design

As mecânicas novas da expansão continuam `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Implementação, testes automáticos e publicação não equivalem a aprovação de design.

## Próxima ação documental

Concluir a sincronização das fontes que ainda estão inconsistentes: rodapé global, 45 artigos gerados, categorias, Funcionalidades e painel de desenvolvimento. Só considerar a Wiki integralmente atualizada depois que o workflow publicar a branch de correção em `gh-pages` e as páginas servidas exibirem 0.5-alpha sem notas “em prévia”.
