# 0015: Conteúdo orientado a dados (ContentDB), validado e documentado a partir dos próprios dados

| | |
|---|---|
| **Situação** | Aceita (técnica) |
| **Data** | 03/12/2026 |

## Contexto

O proprietário pediu a expansão máxima e integrada do jogo: 12 classes com 3 subclasses, um arsenal grande com evoluções e sinergias, 11 elementos mais o Físico, saque, equipamento persistente, inimigos, chefes, biomas, missões, dificuldades, maldições e progressão permanente. Escrever cada item como um script ou uma cena tornaria o projeto impossível de manter e de testar. A Wiki e o catálogo do Documento Mestre também ficariam desatualizados a cada ajuste de número.

## Decisão

1. **Todo conteúdo novo fica em `data/*.json`** (14 arquivos, cada um com `versao`), e o comportamento fica no código. Exemplos: uma arma é uma linha de dados que usa um dos 14 comportamentos de `SkillRuntime`; um inimigo é uma linha que usa um dos 9 comportamentos de `EnemyManager`; um chefe de bioma é uma variante do `BossController`.
2. **`ContentDB`** (estático, sem autoload) carrega e indexa as tabelas e as entrega por `list`, `entry` e `table`. Os nomes das tabelas são únicos entre os arquivos.
3. **`ContentValidator`** confere referências cruzadas (arma inicial existe, elemento existe, estado existe, bioma aponta para um chefe que existe etc.). O teste `test_catalogos_carregam_sem_problemas` falha com qualquer problema.
4. **Partida sem classe = jogo original.** As 3 armas, as 7 melhorias, os 8 tipos de inimigo e a Sentinela continuam no código. O conteúdo de dados só entra quando o jogador escolhe uma classe no menu. Assim, todas as medições e testes antigos continuam válidos.
5. **A documentação de conteúdo é gerada dos dados** (`tools/catalogo/gerar_catalogos.py`): 45 páginas da Wiki e o catálogo técnico `docs/design/catalogos/40-expansao-dados.md`. O CI roda `--verificar` e falha se alguém mudar um número sem gerar as páginas de novo.
6. O export Web inclui `data/*.json` (`include_filter` nos dois presets).

## Alternativas consideradas

- **Recursos `.tres` do Godot:** editáveis no editor, mas difíceis de revisar em PR e de gerar documentação. JSON é texto simples, lido também pelo Python da Wiki.
- **Autoload para o ContentDB:** desnecessário; a classe estática carrega na primeira consulta e pode ser recarregada nos testes.
- **Wiki escrita à mão para o conteúdo novo:** seriam mais de 1.000 números copiados à mão. Descartado; o texto editorial continua com o ChatGPT, e as páginas geradas dizem no topo que não devem ser editadas à mão.

## Consequências

- Ajustar equilíbrio vira mudar um número no JSON, rodar os testes e o gerador.
- O validador e os testes de dados (todas as armas causam dano, todas as reações disparam, todas as subclasses funcionam, todos os biomas montam a partida) cobrem cada linha, não só exemplos.
- Um comportamento novo ainda exige código e teste; uma arma nova com comportamento existente, não.
