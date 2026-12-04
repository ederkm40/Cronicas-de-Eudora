---
titulo: Pausa e configurações
resumo: Pausa manual, controles mobile e opções de acessibilidade e escala do HUD.
---
A versão 0.4-alpha acrescenta uma pausa manual acessível pelo botão **II**, no alto da tela. No computador, Esc ou P também pausam e retomam a partida.

## Controles e posição

- **Destro:** mantém a disposição padrão.
- **Canhoto:** espelha os elementos relevantes da interface, incluindo o botão de pausa e o joystick fixo.
- **Joystick flutuante:** o centro acompanha o ponto em que o jogador toca.
- **Joystick fixo:** o centro permanece no lado do polegar, mas o toque pode começar em qualquer ponto da tela.
- **Tamanho:** pequeno (0,8×), médio (1×) ou grande (1,25×).
- **Altura:** alta, média ou baixa para o joystick fixo.

## Feedback

O menu também permite ligar ou desligar:

- Som.
- Tremor da tela.
- Números de dano.

As configurações ficam salvas no navegador em um arquivo separado do progresso da partida.

## Regras preservadas

- Ataques continuam automáticos.
- A esquiva continua sendo executada por duplo toque direcional no joystick.
- Não foram adicionados botões exclusivos de ataque ou esquiva.
- A pausa manual não abre por cima da tela de level-up nem dos resultados.

## Limite conhecido

Os controles foram verificados por testes automatizados em navegador com emulação de celular. Ainda não foram testados em aparelhos físicos, incluindo telas com recortes de câmera e diferentes áreas seguras.


## Acessibilidade e HUD (0.7-alpha)

A versão 0.7-alpha acrescenta opções persistentes para adaptar a interface e reduzir estímulos:

- **Tamanho da interface:** pequena, normal, grande ou máxima.
- **Alto contraste:** fundos mais opacos e bordas mais fortes.
- **Efeitos reduzidos:** reduz anéis e estouros e diminui o tremor da câmera pela metade. Avisos de perigo permanecem intactos.
- **Avisos:** duração normal ou prolongada (1,75×).
- **FPS e inimigos:** opção de depuração, desligada por padrão.

As configurações anteriores continuam válidas. A versão 2 do arquivo de configurações migra as preferências antigas e acrescenta os novos campos sem apagar escolhas já salvas.

## Painel de detalhes da build

Durante a partida, tocar em um ícone do arsenal abre o painel de detalhes e pausa o jogo. O mesmo painel pode ser aberto pela pausa. Ele apresenta nível, elemento, dano e evolução das armas, requisitos restantes, classe, mecânica, ressonância, passivas, sinergias, essências e relíquias. Ao fechar, retorna ao estado anterior da pausa.

O painel usa rolagem vertical em telas estreitas. Tocar nos ícones não move o personagem nem executa esquiva.
