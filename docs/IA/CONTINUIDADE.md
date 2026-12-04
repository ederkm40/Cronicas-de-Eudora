# Continuidade: como outra IA assume o projeto

> Estado atualizado em 04/12/2026: a versão oficial é 0.7-alpha. PR #23 integrado no commit `0aeaebf342af2854`; deploy do jogo confirmado pelo workflow #47254078083. PRs #25 e #26 sincronizaram README, `site.json`, Wiki e documentação de continuidade. PR #26 integrado no commit `1ad3414ecc992d47ebfc9dfbd9382fee9244e831`; workflow #47259587322 concluiu testes, exportação e publicação documental com sucesso. Em revisão: 0.8-alpha no PR #28 (branch `claude/bold-clarke-aixtws`), **não publicada**; ver `docs/versoes/0.8-alpha/RELATORIO.md`.


## Último estado validado

- **0.8-alpha em revisão (PR #28, sem merge):**
  - seleção com fonte única (`SelectionInfo` + `SummaryCard`);
  - menu por largura (coluna de 500 em pé, resumo ao lado em tela larga);
  - eventos regionais em dados nos Picos e na Caldeira;
  - fases dos chefes lidas de `data/chefes.json` (3ª fase com Onda de choque);
  - `ChallengeChest`.

  Decisão 0020. A versão oficial continua 0.7-alpha até o merge e o deploy.
- **Resumo de personagem ou missão:** toda informação nova entra em `SelectionInfo`, nunca nos painéis. Nunca leia o padrão de `@export` com `get_property_default_value()`: no jogo exportado vem 0. Use uma constante.
- **Telas do menu:** a suíte `telas_menu` confere 7 telas × 7 resoluções. Um controle novo no menu precisa de fonte ≥ 20 e botão ≥ 64 lógicos.
- **Região nova com coleta e perigo = só dados** (chaves `coleta`, `bolhas.lento`/`queimadura`, `sucesso`/`falha` em `evento_regional`). Um chefe com mais fases também é só dados, enquanto usar ataques existentes.

- **Versão oficial:** 0.7-alpha, publicada no GitHub Pages. O workflow #47254078083 concluiu testes, exportação e deploy.
- **`main` após documentação:** PR #25 integrado no commit `fd6062e9fbf2c56e2569c338aba44470cba507c6`; workflow #47258389454 valida a republicação da Wiki e do site.
- **PR #23:** integrado. A 0.7-alpha inclui:
  - HUD responsivo por modo de tela (`UiLayout`), arsenal em ícones e painel de detalhes da build;
  - configurações v2 com acessibilidade;
  - vertical slice: ressonância do Mago e evento Lírios do eco no Brejo;
  - save v3.

  Decisão 0019; relatório em `docs/versoes/0.7-alpha/`. O design das mecânicas novas continua `PROPOSTO_NAO_APROVADO` até aprovação do proprietário.
- **HUD: todo bloco novo entra em `Hud.key_controls()`.**
  - A suíte `hud_responsivo` e o `hud.spec.js` conferem, em 7 resoluções, que os blocos ficam na tela, não se cobrem e têm texto ≥ 10,5 px reais.
  - Painéis novos medem a área visível em `_fit()`. Nunca assuma 720×1280: o `UiLayout` muda `content_scale_factor` com a janela e a escala do jogador.
  - Texto no HUD: fonte mínima de 20 lógicos.
- **Ver as telas de verdade:** `tests/captura_telas.gd` com `xvfb-run` e `--rendering-driver opengl3`. Sem tela, o Godot não renderiza.
- **Região de referência = dados** (`evento_regional`, `ambiente`, `som_ambiente`, `reliquia_regional` em `data/biomas.json`). Um tipo de evento diferente de lírios e bolhas precisa de código no `RegionEvent` (ou numa classe irmã) e de testes.
- **Ressonância = dados** (`mecanica.ressonancia`). Os ecos são habilidades virtuais `res:<elemento>`; ids com ":" não contam golpes.
- **Mecânica de classe = dados.** Uma habilidade nova é uma entrada no formato de arma em `mecanica.habilidade` ou num efeito `habilidade` com `gatilho`; não crie um script por habilidade. Uma fonte de ganho ou um gatilho novo precisa de código em `ClassMechanics` e de entrada nas listas do `ContentValidator`.
- **Ganchos de combate não podem matar no meio do golpe.** `ClassMechanics` põe a habilidade numa fila e solta no quadro seguinte. Faça o mesmo com qualquer efeito novo disparado por sinal de abate, reação ou acerto.
- **Equilíbrio com classe:** `balance_simulation.gd --modo=classes` + `tools/balanco/resumo_classes.py`. Compare lotes com o mesmo plano (classes, subclasses, sementes) e lembre que 2 sementes variam muito.
- **O plano antigo das Partes 2 a 4 do menu** (personagens, missões, loja ampliada) foi absorvido pela expansão: classes e personagens, missões, biomas, dificuldades, maldições, equipamento, cosméticos e coleção já estão no menu.
- **Conteúdo novo vai em `data/*.json`.** Depois de mudar dados, rode `python3 tools/catalogo/gerar_catalogos.py` (o CI confere com `--verificar`) e os testes. Um comportamento novo de arma ou de inimigo precisa de código e teste.
- **Partida sem classe = jogo original.** Não quebre isso: as simulações de equilíbrio e muitos testes antigos dependem disso. Sem classe não há baús e a Planície usa a arena original (`RunExpansion.is_original_arena()`). Para conferir, rode `balance_simulation.gd` nos três modos no `main` antigo e na branch, lado a lado: comparar com uma rodada da própria branch não prova nada (erro cometido no PR #15).
- **Laços sobre inimigos:** uma morte pode matar outros no mesmo quadro (explosões, reações), e `_remove` troca índices. Confira `i < enemies.count` antes de cada acesso num laço que guardou índices.
- **Smoke test:** o roteiro termina resolvendo todas as escolhas (level-up e baú) e confere que a partida voltou a correr. Um sistema novo que abra painel ou pause a partida precisa entrar em `_choices_pending()`.
- **Mecânicas da 0.4 e todo o conteúdo da expansão:** design `PROPOSTO_NAO_APROVADO` até o proprietário dizer o que fica.
- **Proteção da `main`:** checks `Testar e exportar` e `Publicar`. Mantenha esses nomes de job.
- **Branch da sessão:** a `claude/bold-clarke-aixtws` foi reaproveitada depois dos merges dos PRs #14 e #15 (squash). O `main` foi unido por merge (`b7de00f`, `b1f3682`), sem mudar arquivos, porque o `push --force` é bloqueado.

## Onde procurar antes de criar algo

1. **Código** (`scripts/`): a fonte de verdade sobre o que existe.
2. **`docs/TECNICO.md`**: como o que existe funciona, com os números.
3. **`docs/ROADMAP.md`**: o que está aprovado para entregar.
4. **`docs/design/DOCUMENTO_MESTRE_SISTEMAS.md`** e **`docs/design/catalogos/`**: design de todos os sistemas, com estados independentes de design (`PROPOSTO_NAO_APROVADO`, `APROVADO`, `REJEITADO`, `SUBSTITUÍDO`), implementação e validação. **Não autoriza implementar.** Consulte antes de propor um sistema, para não duplicar. Ao implementar algo, atualize os estados e os números a partir do código.
5. **`docs/decisoes/`**: decisões técnicas (0001–0020).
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
18. Habilidade de classe como arma virtual (`SkillRuntime.set_ability/cast`), `ClassMechanics`, especialização em dados, efeitos com gatilho, sinergias em `data/builds.json`, baú de elite só com classe.
19. HUD responsivo por modo de tela (`UiLayout`), configurações v2 (acessibilidade), ressonância e evento regional em dados, relíquias regionais e de classe, save v3.
20. Seleção com fonte única (`SelectionInfo`), menu por largura, fases dos chefes e eventos regionais em dados, `ChallengeChest`; save continua v3 (contadores `missao_<id>`).

## Pendências

- 0.8 (PR #28): aprovar ou mudar eventos e relíquias dos Picos e da Caldeira, 3ª fase dos chefes, Onda de choque e Baú do desafio; testar a prévia no celular; merge só com autorização. Planície e Santuário seguem sem evento regional.
- 0.7: as mecânicas novas permanecem `PROPOSTO_NAO_APROVADO` no eixo de design até decisão do proprietário. Teste humano em aparelhos físicos segue adiado. (Na 0.8, a Coleção passa a mostrar a região das relíquias regionais e Picos e Caldeira ganham eventos.)
- Decisão do proprietário sobre cada mecânica experimental da 0.4.
- Teste com pessoas em celulares físicos (equilíbrio, chefe — o piloto venceu 3/3 na 0.4 —, fenda, botão de pausa, joystick fixo, som) e FPS com a horda cheia.
- Classes: aprovar ou mudar mecânicas, especializações, sinergias, essências e baú de elite (design `PROPOSTO_NAO_APROVADO`); equilibrar o arsenal da 0.5 (armas de área contra a horda) com mais sementes e teste com pessoas; arte das habilidades e dos inimigos novos.
- `EnemyManager`: 19 de 20 métodos públicos, 848 de 1.000 linhas. Um sistema de inimigos grande deve vir numa classe auxiliar (decisão 0013).
- Orbes distantes ficam no chão e, com classe, o orbe fundido pode dar dezenas de níveis de uma vez (até 41 numa simulação): falta o proprietário decidir (sumir, fundir, puxar de longe ou limitar níveis por coleta).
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
