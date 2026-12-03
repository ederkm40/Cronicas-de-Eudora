# Crônicas de Eudora

RPG de ação 3D com câmera isométrica ortográfica, combate contínuo contra hordas e partidas curtas. Combina movimento controlado pelo jogador, ataques automáticos, escolhas de build durante a partida e progressão permanente de ARPG. Feito em **Godot 4.7.2**, com versões para navegador, celular e computador.

| | |
|---|---|
| **Jogar (versão oficial)** | https://ederkm40.github.io/Cronicas-de-Eudora/ |
| **Wiki oficial** | https://ederkm40.github.io/Cronicas-de-Eudora/wiki/ |
| **Prévias em teste** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/ |
| **Changelog** | [docs/CHANGELOG.md](docs/CHANGELOG.md) |

A versão oficial é a do branch `main`. Depois de cada merge, o GitHub Actions testa, exporta e publica o jogo e a Wiki no GitHub Pages. Cada Pull Request do repositório recebe uma prévia jogável em `/previews/pr-<número>/`, com sua própria Wiki candidata. A prévia é removida quando o PR é fechado.

## Estado atual

A versão oficial é a **0.5-alpha "Expansão integrada"**, publicada após os PRs [#15](https://github.com/ederkm40/Cronicas-de-Eudora/pull/15) e [#16](https://github.com/ederkm40/Cronicas-de-Eudora/pull/16). O PR #16 corrigiu problemas encontrados no smoke test pós-merge antes da publicação. O histórico editorial está no [changelog](docs/CHANGELOG.md).

### O que a versão 0.5-alpha contém

- **Classes e personagens:** 12 classes, 36 subclasses e 13 personagens. A escolha de classe é opcional; sem classe, a partida preserva a configuração original.
- **Arsenal:** 60 armas orientadas a dados, 14 comportamentos reutilizáveis, evoluções e 33 passivas.
- **Combate elemental:** 12 elementos (incluindo Físico), 13 estados, 12 reações, resistências, vulnerabilidades, imunidades e sistemas defensivos.
- **Saque e equipamento:** baús com escolhas de recompensa, 16 relíquias, equipamento persistente com 5 raridades, 5 espaços, 26 afixos, 4 conjuntos e 11 itens únicos.
- **Mundo e missões:** 5 biomas, 30 inimigos, 5 variantes de chefe (uma por bioma), obstáculos, perigos, altares, 12 missões, 3 dificuldades e 8 maldições.
- **Progressão permanente:** Ecos, maestria de classe, 30 conquistas, bestiário, coleção e 12 cosméticos.
- **Interface:** menu com Personagens, Missões, Loja, Equipamento, Coleção e Configurações. O save está na versão 2, com migração da versão anterior.

As quantidades e os catálogos detalhados estão na [Wiki oficial](https://ederkm40.github.io/Cronicas-de-Eudora/wiki/) e em [docs/design/catalogos](docs/design/catalogos/README.md). O relatório técnico completo está em [docs/versoes/0.5-alpha-expansao/RELATORIO.md](docs/versoes/0.5-alpha-expansao/RELATORIO.md).

## Como jogar

- **Celular:** joystick flutuante. As configurações permitem escolher destro ou canhoto e ajustar o joystick. A esquiva é feita com duplo toque direcional no joystick.
- **Computador:** WASD ou setas para mover; Espaço para esquivar.
- **Durante a partida:** os ataques são automáticos. O jogador escolhe armas, passivas, evoluções e outras recompensas nos cartões de progressão. Nas partidas com classe, baús também oferecem recompensas.
- **Menu:** escolha personagem e missão, equipe itens, acompanhe a coleção e ajuste as configurações. Para experimentar a expansão, abra **Personagens**, selecione uma classe e depois escolha a missão em **Missões**.

## Estado de design e limitações conhecidas

A 0.5-alpha está implementada, passou pelos testes automatizados e foi publicada. Isso **não significa que todo o conteúdo novo esteja aprovado em design**: as mecânicas da expansão permanecem com o estado `PROPOSTO_NAO_APROVADO` até decisão do proprietário.

- **Equilíbrio provisório:** o desempenho varia bastante entre classes e biomas. O Monge no Santuário tem baixo número de abates; Druida, Necromante e Engenheiro podem morrer cedo em algumas combinações. O balanceamento com classes ainda precisa de ajustes.
- **Validação humana pendente:** os perfis de celular do CI são emulações no Chromium. O jogo ainda não foi validado por pessoas nem em aparelhos físicos.
- **Arte provisória:** algumas formas, projéteis e invocações ainda usam representações geométricas simples.

Esses limites não impedem a execução da versão publicada, mas devem ser considerados ao avaliar equilíbrio, aparência e desempenho em aparelhos reais.

## Documentação do projeto

| Para | Leia |
|---|---|
| Jogadores | [Wiki oficial](https://ederkm40.github.io/Cronicas-de-Eudora/wiki/) (fontes em `wiki-src/`) |
| Qualquer IA que for trabalhar no projeto | [AGENTS.md](AGENTS.md), depois [docs/IA/](docs/IA/) |
| Claude Code | [CLAUDE.md](CLAUDE.md) |
| Como o jogo funciona | [docs/TECNICO.md](docs/TECNICO.md) |
| O que vem a seguir | [docs/ROADMAP.md](docs/ROADMAP.md) |
| Histórico e relatórios | [docs/CHANGELOG.md](docs/CHANGELOG.md), [docs/versoes/](docs/versoes/) e [docs/decisoes/](docs/decisoes/) |
| Sistemas, conteúdo e estados de design | [Documento Mestre](docs/design/DOCUMENTO_MESTRE_SISTEMAS.md) e [catálogos](docs/design/catalogos/README.md) |

## Como o projeto é feito

- **Claude Code** desenvolve o jogo, os testes e a infraestrutura.
- **ChatGPT** acompanha as entregas e mantém editorialmente a Wiki e o changelog.
- O **proprietário** revisa e faz o merge dos Pull Requests.
- O projeto usa Godot, GitHub e ferramentas gratuitas, sem exigir serviços pagos adicionais para executar o jogo.

## Testes e publicação

O workflow **Testes, prévias e publicação** executa as verificações antes de publicar:

- **GDScript:** lint e verificação de formatação.
- **Jogo:** testes específicos, partida de ponta a ponta (smoke test) e simulação prolongada.
- **Wiki e site:** geração, links, busca, catálogos e montagem das páginas.
- **Navegador:** Playwright abre a exportação Web no Chromium em computador, celular emulado em pé e celular emulado deitado.

Na correção da 0.5-alpha (PR #16), foram registrados **171 testes, 5.435 verificações e zero falhas**, além dos smoke tests, simulações de cinco minutos e testes de navegador. A validação em navegador usa perfis móveis emulados e não substitui testes em celulares físicos.

As ferramentas de teste ficam no CI. A build oficial do jogo não depende de serviços externos para funcionar.

Para relatar um erro ou sugerir uma melhoria, use **Issues → New issue** no GitHub.
