# Continuidade: como outra IA assume o projeto

## Último estado validado

- **Jogo oficial:** 0.5-alpha — Expansão integrada, publicada no commit `efe8893` após os PRs [#15](https://github.com/ederkm40/Cronicas-de-Eudora/pull/15) e [#16](https://github.com/ederkm40/Cronicas-de-Eudora/pull/16). O workflow de publicação do jogo passou: [Actions #47162265724](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47162265724).
- **`main`:** `5b3a5c1` (03/12/2026), atualização editorial parcial pelo PR [#17](https://github.com/ederkm40/Cronicas-de-Eudora/pull/17). Esse PR marcou a página inicial e o changelog como 0.5-alpha, mas deixou metadados globais, artigos de categoria e páginas geradas em estado antigo.
- **Wiki pública:** na última conferência, `gh-pages` ainda servia a página antiga que dizia 0.4-alpha. O workflow pós-merge #47168132974 ainda estava em Playwright QA; não declarar a Wiki atualizada até verificar o deploy e o conteúdo servido.
- **README:** o repositório ainda tinha o README da 0.3; a correção está proposta no PR [#18](https://github.com/ederkm40/Cronicas-de-Eudora/pull/18), aberto na última conferência e alterando somente README.md.
- **Sincronização da Wiki:** atualizar `wiki-src/site.json`, `tools/catalogo/gerar_catalogos.py`, os 45 artigos gerados, páginas de categoria e painel de desenvolvimento. Confirmar a publicação em `gh-pages`.
- **O plano antigo das Partes 2 a 4 do menu** foi absorvido pela expansão: classes e personagens, missões, biomas, dificuldades, maldições, equipamento, cosméticos e coleção já estão no menu.
- **Conteúdo novo vai em `data/*.json`.** Depois de mudar dados, rode `python3 tools/catalogo/gerar_catalogos.py` (o CI confere com `--verificar`) e os testes. Um comportamento novo de arma ou de inimigo precisa de código e teste.
- **Partida sem classe = jogo original.** Não quebre isso: sem classe não há baús e a Planície usa a arena original (`RunExpansion.is_original_arena()`). Para comparar equilíbrio, use `balance_simulation.gd` nos três modos com o `main` antigo e a branch, lado a lado.
- **Laços sobre inimigos:** uma morte pode matar outros no mesmo quadro (explosões, reações), e `_remove` troca índices. Confira `i < enemies.count` antes de cada acesso num laço que guardou índices.
- **Smoke test:** o roteiro termina resolvendo todas as escolhas (level-up e baú) e confere que a partida voltou a correr. Um sistema novo que abra painel ou pause a partida precisa entrar em `_choices_pending()`.
- **Mecânicas da 0.4 e todo o conteúdo novo da expansão:** design `PROPOSTO_NAO_APROVADO` até o proprietário dizer o que fica.
- **Proteção da `main`:** checks `Testar e exportar` e `Publicar`. Mantenha esses nomes de job.
- **Nunca fazer merge:** o proprietário revisa e integra os Pull Requests.

## Onde procurar antes de criar algo

1. **Código** (`scripts/`): a fonte de verdade sobre o que existe.
2. **`docs/TECNICO.md`**: como o que existe funciona, com os números.
3. **`docs/ROADMAP.md`**: o que está aprovado para entregar.
4. **`docs/design/DOCUMENTO_MESTRE_SISTEMAS.md`** e **`docs/design/catalogos/`**: design de todos os sistemas, com estados independentes de design (`PROPOSTO_NAO_APROVADO`, `APROVADO`, `REJEITADO`, `SUBSTITUÍDO`), implementação e validação. **Não autoriza implementar.** Consulte antes de propor um sistema, para não duplicar. Ao implementar algo, atualize os estados e os números a partir do código.
5. **`docs/decisoes/`**: decisões técnicas (0001–0017).
6. **`data/*.json`** e **`docs/design/catalogos/40-expansao-dados.md`** (gerado): todo o conteúdo da expansão.

## Decisões importantes (detalhes em `docs/decisoes/`)

1–9: Godot 4.7.2/Compatibility/Web sem threads; projeto em texto; arrays + MultiMesh; pausa nativa; melhorias recalculadas; `gh-pages` com prévias; Wiki própria; Claude desenvolve e ChatGPT documenta; QA só no CI.
10. Arquitetura do combate 0.3 (item 9, a ponte por `?teste=1`, substituído pela 0011).
11. Build de produção (preset `Web`) sem a ponte de testes; build `Web QA` só no CI para o Playwright.
12. Gameplay da 0.4: estados em arrays do `EnemyManager`, um ponto de entrada para o dano (`_hurt`), evoluções como dados, `EventDirector` separado, configurações em arquivo próprio, som gerado no código.
13. O `EnemyManager` ganha classes auxiliares: o desenho fica no `EnemyRenderer` (arrays passados só para leitura, uma chamada por quadro); auxiliares nunca leem membros com `_` de outra classe.
14. Menu inicial em cena própria (`menu.tscn`, cena inicial); a escolha vai para a partida por `RunSetup.current` (`static`); `SettingsPanel`, `ShopPanel` e `UiStyle` compartilhados; `BackNavigation` junta Esc, voltar do Android e voltar do navegador.
15. Conteúdo em dados (`ContentDB`, `ContentValidator`), Wiki e catálogo gerados dos dados.
16. Estados em arrays (`EnemyStatus`), dano elemental por `ElementalCombat.strike`, ficha por fontes (`StatSheet`), armas por comportamento (`SkillRuntime`), expansão num nó (`RunExpansion`); baú nunca abre junto do level-up.
17. Save v2 com `perfil` (`PlayerProfile`), migração da v1, versão futura somente leitura.

## Pendências

- Decisão do proprietário sobre cada mecânica experimental da 0.4.
- Teste com pessoas em celulares físicos (equilíbrio, chefe — o piloto venceu 3/3 na 0.4 —, fenda, botão de pausa, joystick fixo, som) e FPS com a horda cheia.
- Expansão: ajustar o equilíbrio das classes depois de jogar; acrescentar modo com classe ao `balance_simulation.gd`; arte dos inimigos novos; elites deixarem baú (se o proprietário quiser).
- `EnemyManager`: 19 de 20 métodos públicos, 848 de 1.000 linhas. Um sistema de inimigos grande deve vir numa classe auxiliar (decisão 0013).
- Orbes distantes ficam no chão: falta o proprietário decidir (sumir, fundir ou puxar de longe).
- Nomes e quantidades da expansão dependem da aprovação do proprietário.
- Pesquisa nas fontes de referência do Documento Mestre (seção 38): ainda não consultadas.
- Wiki e changelog (ChatGPT): dados em `ENTREGA_PARA_CHATGPT.md`.

## Restrições

- Custo zero; dependências de desenvolvimento só no CI e fixadas; nada externo no jogo publicado.
- Nunca trabalhar no `main` nem fazer merge.
- Não alterar equilíbrio, conteúdo ou progressão sem uma etapa de gameplay aprovada. (A etapa 3 foi uma etapa de gameplay pedida pelo proprietário.)
- Testes usam arquivos próprios: `MetaProgress.path` e `GameSettings.path`. Testes que abrem `main.tscn` direto recebem a escolha padrão (`RunSetup.take()`); os do Playwright abrem a partida tocando em JOGAR.
- Na sessão do Claude Code na nuvem: API do Pages, GraphQL, PyPI e npm podem estar bloqueados; `*.github.io` não abre; `push --force` e `git reset --hard` podem ser bloqueados. Use REST, Actions e logs.

## Comandos de teste

Ver `AGENTS.md`. No CI, o Playwright roda duas vezes: na build Web QA e na build de produção. Para rodar localmente, exporte as duas (`construir_parte.sh` e `construir_qa.sh`) e use `E2E_MODO=qa` ou `E2E_MODO=producao`.
