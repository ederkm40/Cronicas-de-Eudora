---
titulo: Controles
resumo: Como jogar no celular e no computador, incluindo HUD responsivo, pausa e personalização.
---
O jogo foi pensado para o **celular na vertical**, com movimento por joystick e ataques automáticos. Na 0.4-alpha, o jogador pode personalizar o controle para destros ou canhotos e escolher joystick fixo ou flutuante. No computador, o movimento também funciona pelo teclado. Consulte [[controles/pausa-e-configuracoes|Pausa e configurações]] para conhecer as opções. A partir da 0.7-alpha, o HUD também se reorganiza por orientação e tamanho de tela.

| Ação | Celular | Computador |
|---|---|---|
| Mover | [[controles/joystick-flutuante|Toque e arraste]] | [[controles/teclado|WASD ou setas]] |
| Atacar | Automático | Automático |
| Esquivar | [[controles/esquiva|Duplo toque no joystick]] | Espaço |
| Pausar e abrir configurações | Botão **II** | Esc ou P |
| Escolher melhoria | Tocar no cartão | 1, 2 ou 3 |
| Trocar ofertas | Tocar em Trocar opções | R |
| Bloquear uma oferta | Tocar em Bloquear | Clicar em Bloquear |
| Jogar de novo | Tocar no botão | Clicar no botão |

## Personalização mobile (0.4-alpha)

- **Mão:** destro ou canhoto. O modo canhoto espelha a posição dos controles e indicadores relevantes.
- **Joystick:** flutuante ou fixo. No fixo, o centro permanece no lado do polegar, mas o toque pode começar em qualquer ponto.
- **Tamanho:** pequeno (0,8×), médio (1×) ou grande (1,25×).
- **Altura:** alta, média ou baixa para o joystick fixo.
- **Opções de feedback:** som, tremor da tela e números de dano podem ser ligados ou desligados.
- As escolhas ficam salvas em user://configuracoes.json, separadas do progresso.

A esquiva continua por duplo toque direcional no joystick. Não existem botões exclusivos de ataque ou esquiva. O controle com um dedo continua sendo a diretriz mobile.

**Limite:** a configuração foi testada automaticamente em navegador emulado; ainda não foi conferida em aparelhos físicos com diferentes entalhes e áreas seguras.


## HUD responsivo (0.7-alpha)

O HUD foi reorganizado para preservar a leitura durante o combate em celular na vertical e na horizontal, tablet e computador. A interface não depende apenas de reduzir a fonte: os grupos mudam de posição e apresentação conforme o espaço disponível.

- **Topo:** pausa, vida atual/máxima, nível, experiência, tempo e abates.
- **Chefe:** nome, barra e porcentagem; em celular deitado, fica integrado ao topo para não cobrir o personagem.
- **Evento:** nome e barra de progresso quando houver evento ativo.
- **Arsenal:** ícones compactos com sigla, nível ou indicação de evolução. O toque abre o painel de detalhes da build e não movimenta o personagem.
- **Detalhes da build:** armas, evolução e requisitos, classe, mecânica, ressonância, passivas, sinergias, essências e relíquias. O painel pausa a partida.
- **Avisos:** até três mensagens simultâneas, com duração mínima configurável.
- **Depuração:** FPS e quantidade de inimigos ficam ocultos por padrão e aparecem quando a opção é ativada.

### Acessibilidade

Em Configurações, a 0.7-alpha acrescenta:

- escala da interface: pequena, normal, grande ou máxima;
- alto contraste;
- efeitos reduzidos, incluindo tremor de câmera pela metade;
- avisos normais ou longos;
- FPS e inimigos, para depuração.

Os avisos de perigo não são reduzidos. Informações importantes não dependem apenas de cor: vida, chefe, nível e evolução também têm indicadores textuais ou numéricos.

**Limite:** os testes cobrem sete resoluções em navegador emulado. Ainda não houve teste em aparelhos físicos, entalhes reais ou com pessoas.
