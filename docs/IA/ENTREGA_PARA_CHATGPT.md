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

- **Workflow pós-merge:** [#47435430254](https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47435430254) falhou no smoke test de expansão com Mago no Brejo.
- **O que passou:** 303 testes, 7.605 verificações, zero falhas; smoke sem classe aprovado.
- **Falha isolada:** a verificação `Esc deveria abrir a pausa com as configurações`. O roteiro emitia pressionar e soltar Esc no mesmo ciclo de `_process`, sem manter a tecla por um quadro completo.
- **Correção proposta nesta manutenção:** separar pressionar e soltar Esc em quadros distintos no smoke test. A aprovação depende do novo workflow.
- **Wiki:** `wiki-src/index.md` estava desatualizado em 0.7-alpha enquanto o changelog e o rodapé já estavam em 0.9-alpha. A página inicial foi sincronizada com a 0.9-alpha e a 0.10-alpha aparece como integrada, mas ainda não publicada.
- **Estado de publicação:** nenhum deploy da 0.10-alpha será considerado concluído até CI completo aprovado e verificação do site oficial.
