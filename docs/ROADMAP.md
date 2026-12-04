# Roadmap

O plano segue as fases do documento de criação: conceito → protótipo → vertical slice → produção → testes → lançamento. Estamos na **fase 1, protótipo**. A pergunta desta fase é uma só: sobreviver e ficar mais forte, com joystick no celular, é divertido?

## Feito

### 0.1-alpha: projeto base
- Projeto Godot 4.7 em texto puro, com publicação automática no GitHub Pages.
- Câmera isométrica em retrato, joystick flutuante, WASD e setas.
- Arma automática e hordas crescentes de até 300 inimigos com MultiMesh.
- HUD, derrota e reinício. Smoke test no workflow.

### 0.2-alpha: Ecos da Evolução
- Orbes de experiência com coleta por proximidade (ímã) e barra de XP no HUD.
- Curva de experiência crescente e vários níveis na mesma partida.
- Level-up com pausa total e 3 melhorias distintas, em cartões grandes para o polegar.
- 6 melhorias com acúmulo e limites.
- 16 testes específicos, smoke test de ponta a ponta e simulação prolongada.
- Workflow valida Pull Requests sem publicar.

### Infraestrutura: Wiki, prévias e memória
- Wiki pública em `/wiki/`, gerada a partir de `wiki-src/`, com 12 categorias e painel de desenvolvimento.
- Prévia jogável e Wiki candidata para cada Pull Request, em `/previews/pr-N/`.
- Memória permanente: `AGENTS.md`, `docs/IA/`, relatórios por versão, decisões técnicas e changelog.
- Divisão de papéis: Claude Code desenvolve, ChatGPT documenta.

### Infraestrutura: ferramentas de QA (PR #4)
- GDScript Toolkit no CI e testes de navegador (Playwright) em 3 perfis.

### 0.3-alpha: grande expansão do combate (integrada pelo PR #5)
Entregue o escopo da 0.3 e antecipadas partes da 0.4, 0.5 e 0.6 (detalhes em `docs/versoes/0.3-alpha/RELATORIO.md`):
- **0.3 (completo):** Aura de brasas e Lâmina orbital em espaços próprios, com 5 níveis; level-up oferece armas novas, evoluções e melhorias; troca de opções e bloqueio.
- **0.4 (antecipado):** os 4 tipos de inimigo (Espreitador, Couraçado, Lançador, Volátil) com comportamentos próprios e entrada gradual; chefe aos 10 minutos (Sentinela do Eco) com 3 ataques avisados e 2 fases.
- **0.5 (antecipado em parte):** esquiva com recarga por **duplo toque no joystick** (sem botão) e Espaço no computador. Pendente: opções de destro/canhoto e ajuste do joystick.
- **0.6 (antecipado em parte):** a vitória passou a ser **derrotar o chefe** do encontro dos 10 minutos (não mais sobreviver até os 10 minutos); tela de resultados com estatísticas reais; reinício limpo. Pendente: equilíbrio a partir de testes com pessoas.
- **Fase 2 (antecipado em parte):** primeira camada de progressão entre partidas (Ecos e 4 melhorias permanentes, salvas no navegador).

### 0.4-alpha: O Despertar de Eudora (integrada pelo PR #10)
Detalhes em `docs/versoes/0.4-alpha/RELATORIO.md`. Mecânicas novas são propostas experimentais até o proprietário dizer quais ficam.
- Pausa com configurações mobile: destro/canhoto, joystick fixo ou flutuante, tamanho, altura, som, tremor e números.
- Som gerado no código, números de dano, estouros e tremor.
- 3 evoluções de armas, Pacto do eco, estados de combate (queimadura, lentidão, empurrão, escudo).
- Tecelão, Semeador e elites; eventos (Fenda do Eco, Maré e Calmaria); chefe atordoado e Prisão de ecos.

## Entregas 0.5–0.8 publicadas

| Versão | Entrega | Estado |
|---|---|---|
| 0.5-alpha | Expansão integrada: classes, subclasses, arsenal, combate elemental, biomas, saque e progressão permanente | **PUBLICADO** (PRs #15 e #16) |
| 0.6-alpha | Recursos e habilidades de classe, 36 especializações, 22 sinergias e essências de elite | **PUBLICADO** (PR #21) |
| 0.7-alpha | HUD mobile responsivo, acessibilidade, Mago, Brejo Sombrio, evento regional e save v3 | **PUBLICADO** (PR #23; deploy confirmado no workflow #47254078083) |
| 0.8-alpha | Seleção corrigida, menu no celular, eventos nos Picos e na Caldeira, fases dos chefes, Baú do desafio | **PUBLICADO** (PR #28; deploy confirmado no workflow #47321123103) |
| 0.9-alpha — A Arte dos Mortos | Necromancia (13 lacaios, fragmentos, restos, sacrifício, regras), 16 armas, Necrópole Silente, 6 inimigos, Rei sem túmulo, pesquisa das cinco referências | **PUBLICADO** (PR #30; deploy confirmado no workflow #47367514712) |

## Em desenvolvimento

### 0.10-alpha: auditoria visual e provas de conceito de ambiente e áudio (EM_DESENVOLVIMENTO, PR #35)
Etapa sem gameplay novo. Relatório em `docs/versoes/0.10-alpha/RELATORIO.md`.
- Auditoria visual do jogo renderizado nos 3 perfis, com as 7 perguntas, matriz de prioridades e proposta de identidade (`ESTUDO_VISUAL.md`).
- Protótipos isolados (`prototipos/`) do ProtonScatter e do Godot Sound Manager, medidos no computador e no Chromium. Veredito proposto: **não adotar nenhum dos dois como dependência agora** (`PROTONSCATTER.md`, `AUDIO.md`).
- No jogo: decoração do chão por bioma (alternativa própria ao ProtonScatter) e halo do chefe.
- Próximas candidatas de legibilidade (da matriz): avisos que não vazam por cima dos painéis, orbes de XP discretos em massa, números de dano por faixa e silhueta própria dos 6 chefes.

## Próxima etapa

A próxima etapa de gameplay será definida pelo proprietário com base no Documento Mestre, no estado atual do código, nas prioridades do projeto e nas **referências de inspiração** (`docs/design/REFERENCIAS_DE_INSPIRACAO.md`). Candidatas registradas na matriz de oportunidades da 0.9 (prioridade B):
- esquiva de comando;
- três formas por arma;
- runas de arma;
- catalisador;
- presságios;
- juramentos. A validação externa em celulares físicos permanece adiada até haver mais evolução.

Critério de saída da fase 1: 5 a 10 pessoas jogam no celular e pedem para jogar de novo.

## Depois do protótipo (fase 2, vertical slice)

- Loot que muda regras (itens com efeitos especiais), cidade simples e progressão permanente entre partidas (a primeira camada, só com Ecos e 4 melhorias numéricas, já entrou na 0.3).
- 1 classe completa, 1 fase com arte e som finais, 1 chefe.
- Exportação Android (APK) além da web.

## Pendências registradas

- Testar em celular físico e anotar o FPS com a horda cheia.
- Ajustar o equilíbrio com pessoas (a 0.3 ajustou com simulações: ver o relatório).
- Decidir o que fazer com orbes muito distantes (sumir, fundir ou puxar de longe).
