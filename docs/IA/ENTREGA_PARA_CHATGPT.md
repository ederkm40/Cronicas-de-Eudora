# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md` **depois da integração**. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git. O da 0.9-alpha é o deste arquivo no commit `16fd806`.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.10-alpha: auditoria visual e provas de conceito de ambiente e áudio |
| **Versão oficial** | continua **0.9-alpha** (o `wiki-src/site.json` **não** muda nesta etapa) |
| **Estado da 0.10** | Integrada na `main` pelo PR #35, commit `c2151ad`; ainda não publicada. A versão oficial continua 0.9-alpha |
| **Branch** | `main`, após integração do PR #35 |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/35 (integrado) |
| **Relatório** | `docs/versoes/0.10-alpha/RELATORIO.md` (e `ESTUDO_VISUAL.md`, `PROTONSCATTER.md`, `AUDIO.md`) |
| **Decisão** | 0022 |
| **Design** | Decoração, halo e identidade visual: `PROPOSTO_NAO_APROVADO`. Vereditos dos addons: `PENDENTE_DE_APROVACAO` |

## Páginas da Wiki já atualizadas pelo Claude Code nesta etapa

- `desenvolvimento/versoes.md`: linha da 0.10-alpha como `EM_DESENVOLVIMENTO`.
- `desenvolvimento/index.md`: linha "Em desenvolvimento".
- **Catálogos gerados: sem mudança.** O gerador não publica a chave nova `decoracao` dos biomas (`gerar_catalogos.py --verificar`: 54 arquivos, 0 desatualizados).

Depois da integração, o ChatGPT pode:
- acrescentar a decoração na página de cada bioma (lista abaixo);
- registrar o halo na página dos chefes;
- criar uma página de desenvolvimento sobre os protótipos e os vereditos;
- escrever a entrada do changelog.

## O que mudou no jogo

### Decoração do chão por bioma

- **O que é:** peças pequenas que só enfeitam o chão. **Não bloqueiam, não ferem, não dão nada.**
- **Onde aparece:** em todo bioma, numa partida com classe. Sem classe, na Planície (a arena original), não há decoração.
- **Como se comporta:** o mesmo lugar do mapa sempre tem as mesmas peças na mesma partida, e outra partida tem outro arranjo. A decoração não muda hordas, ofertas nem baús.
- **Leveza:** de 2 a 4 "draw calls" a mais por bioma (uma por tipo de peça) e cerca de 250 a 290 peças em volta do jogador.

| Bioma | Peças |
|---|---|
| Planície do Eco | capim, flores amarelas, pedrinhas |
| Brejo Sombrio | juncos, cogumelos, capim escuro |
| Picos | cristais pequenos, pedrinhas claras |
| Caldeira | pedrinhas escuras, brasas com brilho fraco |
| Santuário | runas no chão com brilho fraco, pedrinhas, cristais pequenos |
| Necrópole Silente | capim seco, ossos, cruzes pequenas, velas acesas |

### Halo do chefe

- **O que é:** um anel magenta no chão, embaixo do chefe, enquanto ele está ativo. É o mesmo para os 6 chefes.
- **Movimento:** pulsa devagar; com "Efeitos reduzidos" ligado, fica parado.
- **Motivo:** na Necrópole, o Rei sem túmulo sumia no meio dos inimigos verdes do bioma.

### Sem mudança

- Números de combate, inimigos, armas, classes, save (versão 3) e configurações.
- A partida sem classe ficou idêntica à 0.9 nas simulações de equilíbrio (detalhes no relatório).

## Protótipos (fora do jogo)

Ficam em `prototipos/`, uma pasta que não entra no jogo publicado.

- **ProtonScatter** (addon MIT para espalhar cenário):
  - funciona na Web **só sem thread**;
  - com a configuração padrão, gera de 151 a 170 draw calls contra 25 da alternativa própria, e monta o cenário de 3 a 9 vezes mais devagar;
  - **veredito proposto: não usar no jogo**. A decoração do jogo é a alternativa própria.
- **Godot Sound Manager** (addon MIT de áudio):
  - tem volumes separados, música com transição e parar um som;
  - **a troca de música falha com os sons gerados em código do jogo**;
  - os players crescem sem limite numa rajada;
  - **veredito proposto: não migrar agora**. Quando o jogo ganhar música e volumes, fazer no próprio sistema (`SoundBank`).
- **Dialogic 2 e LimboAI:** não instalados. Há só observações de compatibilidade.

## Auditoria visual: fatos para uma página de desenvolvimento

- **Capturas:** 107 capturas reais em 3 perfis; seleção em `docs/versoes/0.10-alpha/capturas/`.
- **Principais achados:**
  - chefes com a mesma silhueta (cone);
  - orbes de XP viram confete em massa;
  - números de dano empilham sobre o chefe;
  - avisos da partida aparecem por trás dos painéis de nível, pausa e resultado;
  - ícones de arma são siglas;
  - Planície e Brejo eram parecidos (resolvido pela decoração).
- **Identidade proposta:** "Ecos sobre a penumbra":
  - paleta reservada: inimigo em vermelho, coleta em ciano, aliado em verde-osso, aviso em magenta;
  - fogo separado de sangue;
  - silhueta por classe e por chefe.

  Ainda é `PROPOSTO_NAO_APROVADO`.

## Testes executados

- **Suítes:** 303 testes, 7.605 verificações, 0 falhas (8 novos na suíte `ambiente_visual`).
- **Smoke:** sem classe, Mago no Brejo e Necromante na Necrópole: OK.
- **Simulação longa** de 300 s: OK.
- **Ferramentas:** Wiki, site e catálogos OK.
- **Protótipos:** exportados para a Web e rodados no Chromium (3 perfis, emulação) sem erros no console.
- **Não testado:** aparelho físico e Android.


## Manutenção posterior à integração do PR #35

- **Falha inicial:** o workflow pós-merge #47435430254 falhou no smoke test de expansão com Mago no Brejo, na verificação de abertura da pausa por Esc.
- **Causa identificada:** o smoke test pressionava e soltava Esc no mesmo ciclo de processamento.
- **Correção integrada:** PR [#36](https://github.com/ederkm40/Cronicas-de-Eudora/pull/36), merge commit `92aa8735ba6b6bca091898975c2e5d30a8654381`. O teste agora mantém a tecla pressionada entre quadros distintos.
- **CI pós-merge:** workflow [#47440764048](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47440764048) concluído com sucesso. Testes automatizados, smoke sem classe, smoke com Mago no Brejo, simulação de 5 minutos, testes da Wiki/site e Playwright em QA e produção passaram.
- **Wiki publicada:** o mesmo workflow publicou o site e verificou a abertura. A homepage de `gh-pages` agora apresenta a versão oficial 0.9-alpha e o commit `92aa873`; a página do changelog também permanece atualizada.
- **Estado oficial:** 0.9-alpha continua sendo a versão publicada. A 0.10-alpha está integrada na `main`, mas ainda não foi publicada. A próxima ação é revisar e aprovar seu conteúdo/design; não há mais pendência do smoke test que bloqueava o CI.
- **Limites mantidos:** testes automatizados e emuladores não substituem validação humana em celulares físicos, que continua adiada.
## Auditoria de ferramentas pós-0.10 (05/12/2026, só documentação)

*Sem mudança no jogo. Nada instalado. Classificações e plano: `PROPOSTO_NAO_APROVADO`.*

- **Documentos:** `docs/ferramentas/AUDITORIA_E_PLANO_INFRAESTRUTURA.md` (relatório) e `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md` (registro permanente: decisão, evidência, gatilho para reabrir).
- **Fato sobre a publicação:**
  - o workflow publica o jogo oficial a partir do `main`, e o run #47449311657 registrou "Jogo e Wiki oficiais publicados (commit e491cf8)";
  - portanto **o jogo no ar já contém a decoração e o halo da 0.10**, embora o rótulo diga 0.9-alpha;
  - a frase "a 0.10-alpha ainda não foi publicada" (README, CHANGELOG, esta entrega) descreve o rótulo, não o jogo;
  - decidir o rótulo é do proprietário.
- **Classificações finais propostas:**

  | Classificação | Ferramentas |
  |---|---|
  | **Aprovar para integração** | nenhuma |
  | **Realizar prova isolada** | godot-debug-menu (já na 0.11 proposta); Dialogue & Quest System, só quando houver missões de NPC |
  | **Manter em avaliação futura** | Dialogue Manager (candidato preferido para diálogos); LimboAI |
  | **Pesquisar futuramente** | Dialogic 2 (rebaixado), Gaea, Beehave, Godot State Charts, QuestSystem, Questify, Dialogue Nodes, DialogueQuest, Resonate, Panku Console |
  | **Descartar** | ProtonScatter, Godot Sound Manager, Gloot, Terrain3D, Phantom Camera (decisão do proprietário), inkgd, QuestManager, Spatial Gardener, Inventory System, Debug Draw 3D, gdUnit4, GUT |
- **Pendência de licença encontrada:**
  - o jogo publicado não mostra o aviso de licença do Godot (MIT);
  - a proposta da 0.11 inclui uma tela "Licenças".
- **0.11-alpha proposta, "Fundação técnica: licenças, desempenho e som"** (`PLANEJADO`):
  - A) tela de licenças e política de addons;
  - B) orçamento de desempenho medido nos 3 perfis e prova do godot-debug-menu;
  - C) música gerada em código com transição, barramentos e três volumes no próprio `SoundBank`.
- **Sugestões para a Wiki, depois da aprovação:**
  - página de desenvolvimento "Ferramentas avaliadas" (uma linha por ferramenta);
  - entrada de changelog "Documentação";
  - `ROADMAP` sem a 0.10 em "Em desenvolvimento".
