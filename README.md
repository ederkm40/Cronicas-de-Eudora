# Crônicas de Eudora

RPG de ação isométrico para navegador e celular, com partidas de hordas, combate em tempo real, ataques automáticos, construção de builds durante a run e progressão permanente. Desenvolvido em **Godot 4.7.2**, com foco mobile e suporte a computador.

| | |
|---|---|
| **Jogar (versão oficial; 0.7-alpha)** | https://ederkm40.github.io/Cronicas-de-Eudora/ |
| **Wiki oficial** | https://ederkm40.github.io/Cronicas-de-Eudora/wiki/ |
| **Prévias em teste** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/ |

A versão oficial acompanha o branch `main` e é publicada pelo GitHub Actions após os merges. Cada Pull Request recebe uma prévia jogável em `/previews/pr-<número>/`, com sua própria Wiki, para validação antes da integração.

## Estado atual

A versão oficial publicada é **0.7-alpha — Vertical slice e HUD mobile responsivo**. Ela foi integrada à `main` pelo PR #23 e publicada após a validação pós-merge bem-sucedida (workflow [#47254078083](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47254078083)). Os PRs #25 e #26 concluíram a sincronização editorial e dos metadados da Wiki. O PR #26 foi integrado e a publicação documental foi concluída com sucesso pelo workflow [#47259587322](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47259587322).

### 0.7-alpha publicada

- HUD adaptável para celular em retrato e paisagem, tablet e desktop, com arsenal compacto e painel de detalhes da build.
- Opções de acessibilidade: escala da interface, alto contraste, redução de efeitos, avisos prolongados e depuração opcional.
- Vertical slice do Mago, com ressonância elemental, ecos e especializações Piromante, Criomante e Tempestário.
- Brejo Sombrio, evento Lírios do eco, perigos anunciados, baú regional e relíquia própria.
- Sinergia Convergência, Grimório ressonante e progressão regional com save versão 3.

A publicação da 0.7 foi confirmada pelo workflow #47254078083. A validação humana em celulares físicos continua pendente e não foi tratada como requisito para publicação.

### 0.8-alpha em revisão (não publicada)

A 0.8-alpha está no PR [#28](https://github.com/ederkm40/Cronicas-de-Eudora/pull/28), com prévia em https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-28/. **Não está publicada:** a versão oficial continua 0.7-alpha até o merge autorizado e o deploy.

- Seleção de personagem e de missão corrigida: o resumo segue a escolha, mostra vida e velocidade reais, bloqueio, preço, requisito e conclusões.
- Menu revisado em 7 resoluções de celular, tablet e computador.
- Eventos regionais nos Picos Gélidos e na Caldeira de Cinzas, com relíquias próprias.
- 3ª fase dos chefes regionais com a Onda de choque.
- Baú do desafio.

Mecânicas novas `PROPOSTO_NAO_APROVADO`. Relatório: `docs/versoes/0.8-alpha/RELATORIO.md`.

### Conteúdo da versão 0.6-alpha

A versão 0.6-alpha, publicada em 04/12/2026, ampliou a identidade das classes e as possibilidades de builds. Ela inclui recursos e habilidades próprios para 12 classes, especializações mecânicas para 36 subclasses, 22 sinergias e seis essências de elite, além de baús de elite com escolhas e recompensas por risco.

A base de conteúdo introduzida na 0.5-alpha continua disponível:

### Personagens e combate

- **12 classes e 36 subclasses**, com **13 personagens** disponíveis no catálogo. A escolha de classe é opcional.
- **60 armas** orientadas a dados, organizadas em **14 comportamentos reutilizáveis**, com evoluções.
- **33 passivas** para compor diferentes builds.
- **12 elementos**, **13 estados** e **12 reações elementais**, além de resistências, vulnerabilidades e imunidades.
- Sistemas defensivos com esquiva, redução de dano, armadura, resistência elemental, escudos, regeneração, roubo de vida, espinhos e barreiras.
- **30 inimigos** e seis biomas, com chefes, obstáculos, perigos e altares.

### Saque, mundo e progressão

- Baús com **quatro raridades**, **16 relíquias** e equipamento persistente com raridades, afixos, conjuntos e itens únicos.
- **12 missões**, três dificuldades e oito maldições.
- Progressão permanente com maestria, **30 conquistas**, bestiário, coleção, **12 cosméticos** e recompensas em Ecos.
- Menu com Personagens, Missões, Loja, Equipamento, Coleção e Configurações.
- Quando nenhuma classe é escolhida, a partida preserva a arena original; os baús aparecem nas partidas com classe.

O equilíbrio das classes ainda é provisório. A implementação e os testes automatizados não significam aprovação final de design: as novas mecânicas continuam identificadas como `PROPOSTO_NAO_APROVADO` até avaliação do proprietário.

## Testes e limitações conhecidas

Na validação da expansão 0.5-alpha foram registrados:

- **171 testes**, **5.435 verificações** e **0 falhas**.
- Smoke test sem classe: **10/10**.
- Testes com **12 classes × 5 biomas: 60/60**.
- Simulação de partida por cinco minutos.
- Testes da Wiki e da montagem do site.
- Playwright no computador e em perfis mobile emulados (retrato e paisagem).

Os testes mobile usam emulação de navegador. **Ainda não houve validação em celulares físicos nem testes com pessoas.** O relatório da versão registra limitações de equilíbrio observadas em algumas combinações de classe e bioma.

Detalhes, evidências e números: [relatório técnico da 0.5-alpha](docs/versoes/0.5-alpha-expansao/RELATORIO.md).

## Documento Mestre de Sistemas

A referência central de design (sistemas, conteúdos, dependências, estados de design, implementação e validação) fica em [Documento Mestre de Sistemas](docs/design/DOCUMENTO_MESTRE_SISTEMAS.md), com os catálogos em [docs/design/catalogos](docs/design/catalogos/README.md). O Documento Mestre não autoriza implementação por si só; as entregas aprovadas e prioridades ficam em [docs/ROADMAP.md](docs/ROADMAP.md).

## Documentação

| Para | Leia |
|---|---|
| Jogadores | [Wiki oficial](https://ederkm40.github.io/Cronicas-de-Eudora/wiki/) |
| Qualquer IA que for trabalhar no projeto | [AGENTS.md](AGENTS.md), depois [docs/IA/](docs/IA/) |
| Claude Code | [CLAUDE.md](CLAUDE.md) |
| Como o jogo funciona | [docs/TECNICO.md](docs/TECNICO.md) |
| O que vem a seguir | [docs/ROADMAP.md](docs/ROADMAP.md) |
| Histórico de versões | [docs/CHANGELOG.md](docs/CHANGELOG.md), [docs/versoes/](docs/versoes/) e [docs/decisoes/](docs/decisoes/) |

## Como o projeto é feito

- **Claude Code** desenvolve o jogo, os testes e a infraestrutura.
- **ChatGPT** acompanha as entregas e mantém a Wiki e o changelog editorial.
- O **proprietário** acompanha as prévias e aprova os Pull Requests.
- A infraestrutura utiliza GitHub Free, GitHub Pages, GitHub Actions e Godot, sem dependências pagas obrigatórias.

## Testes no desenvolvimento

Os testes rodam no GitHub Actions antes da publicação. Entre as verificações estão:

- **GDScript:** `gdlint` e `gdformat --check`.
- **Jogo:** testes específicos, smoke tests e simulações prolongadas em Godot headless.
- **Wiki e site:** geração, links, busca e montagem das prévias.
- **Navegador:** Playwright/Chromium no computador e em perfis mobile emulados. A emulação não substitui testes em aparelhos físicos.

As ferramentas de teste existem no CI; o jogo publicado não depende delas.

## Histórico

Consulte o [changelog completo na Wiki](https://ederkm40.github.io/Cronicas-de-Eudora/wiki/desenvolvimento/changelog) e os [relatórios por versão](docs/versoes/).

Para relatar um erro ou sugerir melhorias, use **Issues → New issue** neste repositório.
