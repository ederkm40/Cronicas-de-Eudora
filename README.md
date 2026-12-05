# Crônicas de Eudora

RPG de ação isométrico para navegador e celular, com partidas de hordas, combate em tempo real, ataques automáticos, construção de builds durante a run e progressão permanente. Desenvolvido em **Godot 4.7.2**, com foco mobile e suporte a computador.

| | |
|---|---|
| **Jogar (versão oficial; 0.10-alpha)** | https://ederkm40.github.io/Cronicas-de-Eudora/ |
| **Wiki oficial** | https://ederkm40.github.io/Cronicas-de-Eudora/wiki/ |
| **Prévias em teste** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/ |

A versão oficial acompanha o branch `main` e é publicada pelo GitHub Actions após os merges. Cada Pull Request recebe uma prévia jogável em `/previews/pr-<número>/`, com sua própria Wiki, para validação antes da integração.

## Estado atual

A versão oficial publicada é **0.10-alpha — Auditoria visual**: o jogo no ar vem do commit `e491cf8` da `main`, com a decoração do chão por bioma e o halo dos chefes (PR [#35](https://github.com/ederkm40/Cronicas-de-Eudora/pull/35)). Em desenvolvimento: **0.11-alpha — Fundação técnica** (licenças, medição de desempenho e sistema de áudio).

A 0.9-alpha — A Arte dos Mortos, a última versão com gameplay novo, foi integrada pelo PR [#30](https://github.com/ederkm40/Cronicas-de-Eudora/pull/30), no commit `2118564`; a sincronização documental foi integrada pelo PR [#31](https://github.com/ederkm40/Cronicas-de-Eudora/pull/31), no commit `5f6655f`, e a publicação do jogo e da Wiki foi confirmada pelo workflow [#47373699180](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47373699180).

### 0.11-alpha em desenvolvimento: como testar

- **Licenças:** menu inicial → LICENÇAS. Mostra o jogo, a licença do Godot e os componentes do motor (lidos do próprio executável). A lista vem de `data/licencas.json`, conferida por `python3 tools/licencas/verificar_dependencias.py` (também no CI).
- **Volumes:** menu inicial → CONFIGURAÇÕES → Música, Efeitos e Interface (0 a 100%, botões − e +). Valem na hora e ficam salvos.
- **Sala de música (demonstração do áudio):** menu inicial → SALA DE MÚSICA. Toque num estado (exploração, combate, combate intenso, chefe, chefe em fúria, evento, vitória, derrota) e depois em outro para ouvir a transição. Também há um efeito sonoro de exemplo por categoria. No navegador, o som só começa depois do primeiro toque na página.
- **Medição de desempenho:** `GODOT=<godot> bash tools/desempenho/medir_local.sh <pasta>` e `python3 tools/desempenho/comparar_desempenho.py`. A cena de estresse não vai para a build publicada.

A música é composta para o jogo e gerada por código; aguarda a aprovação de ouvido do proprietário. Relatório: `docs/versoes/0.11-alpha/RELATORIO.md`.

### 0.7-alpha publicada

- HUD adaptável para celular em retrato e paisagem, tablet e desktop, com arsenal compacto e painel de detalhes da build.
- Opções de acessibilidade: escala da interface, alto contraste, redução de efeitos, avisos prolongados e depuração opcional.
- Vertical slice do Mago, com ressonância elemental, ecos e especializações Piromante, Criomante e Tempestário.
- Brejo Sombrio, evento Lírios do eco, perigos anunciados, baú regional e relíquia própria.
- Sinergia Convergência, Grimório ressonante e progressão regional com save versão 3.

A publicação da 0.7 foi confirmada pelo workflow #47254078083. A validação humana em celulares físicos continua pendente e não foi tratada como requisito para publicação.

### 0.8-alpha publicada

A 0.8-alpha foi integrada pelo PR [#28](https://github.com/ederkm40/Cronicas-de-Eudora/pull/28) no commit `a427fdd` e publicada após o workflow pós-merge [#47321123103](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47321123103).

- Seleção de personagem e de missão corrigida: o resumo segue a escolha, mostra vida e velocidade reais, bloqueio, preço, requisito e conclusões.
- Menu revisado em 7 resoluções de celular, tablet e computador.
- Eventos regionais nos Picos Gélidos e na Caldeira de Cinzas, com relíquias próprias.
- 3ª fase dos chefes regionais com a Onda de choque.
- Baú do desafio.

As mecânicas novas continuam `PROPOSTO_NAO_APROVADO` no eixo de design até aprovação explícita. Relatório: `docs/versoes/0.8-alpha/RELATORIO.md`.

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

## 0.9-alpha: A Arte dos Mortos

A 0.9-alpha foi a versão oficial de 04/12/2026 até a publicação da 0.10-alpha (PR #30, commit `2118564`). Destaques:

- **Necromancia de verdade:**
  - 13 tipos de lacaio com vida, papel, alvo preferido e silhueta próprios;
  - fragmentos de alma e a Maré de almas;
  - restos de inimigos para detonar, reanimar ou alimentar o Carniçal;
  - sacrifício;
  - reerguer limitado, sem laço infinito.
- **16 armas novas** em 4 comportamentos novos, 4 passivas, 9 relíquias com regras de lacaio e 6 sinergias de necromancia.
- **Equipamento:** um conjunto do Ossário e 2 afixos novos.
- **Classes:** afinidades de lacaio em 8 classes (sem transformar todas em necromantes).
- **Mundo:**
  - bioma **Necrópole Silente**, com lápides, covas e o evento Sinos fúnebres;
  - 6 inimigos novos e 3 comportamentos novos de inimigo: um que caça lacaios, um que drena a vida do jogador e uma falange que fica mais forte em grupo;
  - o chefe **Rei sem túmulo**, com o Ritual que pode ser quebrado.

Relatório: [docs/versoes/0.9-alpha/RELATORIO.md](docs/versoes/0.9-alpha/RELATORIO.md). O design novo continua `PROPOSTO_NAO_APROVADO` até a avaliação do proprietário, e os valores de equilíbrio são provisórios.

## 0.10-alpha: auditoria visual e provas de conceito (versão oficial)

Etapa **sem gameplay novo**, integrada à `main` pelo PR [#35](https://github.com/ederkm40/Cronicas-de-Eudora/pull/35) e **no ar** (o jogo publicado vem do commit `e491cf8` da `main`):

- auditoria visual do jogo de verdade (computador, celular em pé e deitado), com capturas, respostas às 7 perguntas, matriz de prioridades e proposta de identidade;
- provas de conceito do **ProtonScatter** e do **Godot Sound Manager** em projetos separados (`prototipos/`), medidas no navegador. Veredito proposto: nenhum dos dois entra no jogo agora;
- no jogo: **decoração do chão por bioma** (capim, flores, juncos, cristais, ossos, velas), sem colisão e leve, e um **halo no chão sob o chefe**.

Relatório: [docs/versoes/0.10-alpha/RELATORIO.md](docs/versoes/0.10-alpha/RELATORIO.md). A falha do smoke test com classe foi corrigida no PR [#36](https://github.com/ederkm40/Cronicas-de-Eudora/pull/36). O CI completo do merge passou no workflow [#47440764048](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47440764048), incluindo os dois smoke tests, simulação de 5 minutos, Wiki/site e Playwright em QA e produção. A Wiki foi republicada e verificada. Correção da 0.11-alpha: o rótulo dizia "0.10 não publicada", mas o workflow publica a `main` a cada merge, então a 0.10 já estava no ar; o rótulo passou a 0.10-alpha. O ProtonScatter nunca foi usado na Necrópole do jogo: ficou só no protótipo. O design continua `PROPOSTO_NAO_APROVADO` até a avaliação do proprietário.

## Referências de inspiração

Crônicas de Eudora **não** se inspira só em jogos de hordas. Cinco referências fazem parte da filosofia de desenvolvimento e devem ser consultadas antes de cada etapa de gameplay:

| Referência | O que estudamos | Fonte |
|---|---|---|
| **Vampire Survivors** | Interações entre armas, passivas e relíquias; evoluções; ritmo de hordas; coleções | [vampire.survivors.wiki](https://vampire.survivors.wiki/) |
| **Diablo IV** | Identidade de classe com várias builds; o Necromante (lacaios, cadáveres, sacrifício); itens que mudam habilidades | [d4guides.gg](https://d4guides.gg/en/database), [PureDiablo](https://www.purediablo.com/diablo4/Diablo_4_Wiki) |
| **Path of Exile** | Modularidade: suportes, modificadores e únicos que quebram regras | [poewiki.net](https://www.poewiki.net/), [poedb.tw](https://poedb.tw/us/) |
| **Path of Exile 2** | Lacaios persistentes e temporários, companheiros, morte e revive como estratégia | [poe2wiki.net](https://www.poe2wiki.net/), [poe2db.tw](https://poe2db.tw/us/Minions) |
| **Sobreviventes de Eldora** | Referência interna do proprietário: tetos, travas contra recursão, chefes em dados, economia | Materiais internos (sem Wiki pública) |

Nada é copiado: nomes, textos, arte, personagens e números ficam fora do jogo. Princípios, links e a regra de consulta estão em [docs/design/REFERENCIAS_DE_INSPIRACAO.md](docs/design/REFERENCIAS_DE_INSPIRACAO.md). A pesquisa quantitativa de 12/2026 está em [ESTUDO_COMPARATIVO_REFERENCIAS.md](docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md).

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
| Jogos de referência | [docs/design/REFERENCIAS_DE_INSPIRACAO.md](docs/design/REFERENCIAS_DE_INSPIRACAO.md) |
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
