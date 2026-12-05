# Decisões técnicas

Cada arquivo registra uma decisão: contexto, decisão e consequências. **Nunca apague uma decisão.** Para mudar, crie uma nova com o próximo número e marque a antiga como *Substituída por NNNN*, explicando o porquê.

| Nº | Decisão | Situação | Data |
|---|---|---|---|
| 0001 | [Godot 4.7.2, GDScript, renderizador Compatibility e exportação Web sem threads](0001-godot-web-compatibility.md) | Aceita | 25/11/2026 |
| 0002 | [Projeto 100% em texto, com a partida montada em código](0002-projeto-em-texto.md) | Aceita | 25/11/2026 |
| 0003 | [Objetos repetidos em arrays + MultiMesh, nunca um nó por objeto](0003-arrays-multimesh.md) | Aceita | 25/11/2026 |
| 0004 | [Level-up usa a pausa nativa do Godot (`SceneTree.paused`)](0004-pausa-nativa-level-up.md) | Aceita | 26/11/2026 |
| 0005 | [Melhorias recalculadas a partir dos valores base](0005-melhorias-recalculadas.md) | Aceita | 26/11/2026 |
| 0006 | [Publicação pelo branch `gh-pages`, com prévias por Pull Request](0006-publicacao-gh-pages-previas.md) | Aceita | 26/11/2026 |
| 0007 | [Wiki com gerador estático próprio em Python (só biblioteca padrão)](0007-wiki-gerador-proprio.md) | Aceita | 26/11/2026 |
| 0008 | [Duas IAs com papéis separados e o GitHub como fonte de verdade](0008-divisao-ias-github-fonte-de-verdade.md) | Aceita | 26/11/2026 |
| 0009 | [Ferramentas de QA no CI (GDScript Toolkit e Playwright), sem custo e fora do jogo](0009-ferramentas-qa-web.md) | Aceita | 26/11/2026 |
| 0010 | [Arquitetura do combate 0.3: armas em camadas, inimigos e chefe no mesmo gerenciador, esquiva por gesto, resultados e progresso versionado](0010-combate-03-arquitetura.md) | Aceita | 26/11/2026 |
| 0011 | [Build de produção sem a ponte de testes; build de QA só no CI](0011-builds-producao-e-qa.md) | Aceita | 26/11/2026 |
| 0012 | [Gameplay da 0.4: estados em arrays, diretor de eventos, configurações próprias e som gerado no código](0012-nucleo-de-gameplay-04.md) | Aceita (técnica) | 26/11/2026 |
| 0013 | [O EnemyManager ganha classes auxiliares, começando pelo desenho](0013-enemy-manager-classes-auxiliares.md) | Aceita | 27/11/2026 |
| 0014 | [Menu inicial como cena própria, escolha passada por RunSetup e um só "voltar"](0014-menu-inicial.md) | Aceita | 27/11/2026 |
| 0015 | [Conteúdo orientado a dados (ContentDB), validado e documentado a partir dos próprios dados](0015-conteudo-orientado-a-dados.md) | Aceita (técnica) | 03/12/2026 |
| 0016 | [Motor elemental em arrays, ficha de atributos por fontes e a expansão presa num só nó](0016-motor-elemental-ficha-e-expansao.md) | Aceita (técnica) | 03/12/2026 |
| 0017 | [Perfil do jogador no save versão 2, com migração e proteção contra versões futuras](0017-perfil-e-save-v2.md) | Aceita | 03/12/2026 |
| 0018 | [Habilidade de classe como "arma virtual", sinergias em dados e baú de elite](0018-mecanicas-de-classe-sinergias-e-bau-de-elite.md) | Aceita (técnica) | 03/12/2026 |
| 0019 | [HUD responsivo por modo de tela, configurações v2 e vertical slice em dados](0019-hud-responsivo-e-vertical-slice.md) | Aceita (técnica) | 04/12/2026 |
| 0020 | [Seleção com fonte única, telas do menu por largura, fases e regiões em dados](0020-selecao-com-fonte-unica-e-regioes-em-dados.md) | Aceita (técnica) | 04/12/2026 |
| 0021 | [Lacaios como um exército próprio, fora do EnemyManager, com regras em dados](0021-lacaios-como-exercito-proprio.md) | Aceita (técnica) | 04/12/2026 |
| 0022 | [Decoração do cenário com recursos próprios; addons avaliados em protótipos isolados](0022-decoracao-propria-e-addons-em-prototipos.md) | Aceita (técnica) | 04/12/2026 |
| 0023 | [Manifesto de licenças, medição de desempenho própria e sistema de áudio próprio com música gerada](0023-licencas-medicao-e-audio-proprio.md) | Aceita (técnica) | 05/12/2026 |

Modelo para uma nova decisão: copie qualquer arquivo e mantenha as seções *Contexto*, *Decisão* e *Consequências*.
