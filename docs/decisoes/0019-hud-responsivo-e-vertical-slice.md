# 0019: HUD responsivo por modo de tela, configurações v2 e vertical slice em dados

| | |
|---|---|
| **Situação** | Aceita (técnica). O design da ressonância do Mago, do evento do Brejo, das relíquias e dos números é `PROPOSTO_NAO_APROVADO` |
| **Data** | 04/12/2026 |

## Contexto

Até a 0.6-alpha, o HUD era uma coluna de 720 px de largura lógica, esticada pelo modo `canvas_items` + `expand`. Num celular estreito (320×568) o texto ficava pequeno demais. A linha de armas, escrita por extenso, passava da borda. Com o celular deitado, a barra do chefe e os avisos cobriam o personagem. O FPS e a contagem de inimigos apareciam sempre.

A etapa também pedia uma vertical slice: uma classe de referência com subclasses que jogam diferente, uma região de referência com evento, perigo, recompensa, ambiente e som, e a ligação com a progressão permanente sem quebrar saves antigos.

## Decisão

1. **Modo de tela + fator de conteúdo (`UiLayout`).**
   - O modo vem do tamanho da janela em pixels CSS e do toque:
     - `celular_retrato`;
     - `celular_paisagem` (lado curto < 600);
     - `tablet`;
     - `computador`.
   - `UiLayout.apply` muda `Window.content_scale_factor`:
     - em pé, a largura lógica fica em `clamp(largura_css × 1,55, 560, 720)`. O texto fica maior no celular estreito, em vez de encolher;
     - deitado, a altura lógica fica em 720 (celular) ou 860 (tablet e computador).
   - A escala escolhida pelo jogador multiplica o fator.
   - O mesmo cálculo serve ao menu e à partida.
   - A área segura do sistema só é lida no Android e no iOS. A página Web não pede `viewport-fit=cover`, então lá as margens são as mínimas (16).
2. **O HUD se reorganiza, não só escala.**
   - Em pé: o topo traz pausa, vida/nível/XP e tempo. Abaixo ficam o chefe, o evento, o arsenal e os avisos. O rodapé tem o medidor da classe e a esquiva.
   - Deitado (`wide`): o chefe e os avisos sobem para o meio da barra do topo, para não cobrir o personagem.
   - O arsenal virou ícones (`ArsenalStrip`): sigla, nível "n/m", marca "EVO" e borda na cor do elemento. Os ícones encolhem de 64 para 48 para caber, sem rolagem lateral.
   - O último ícone, "Build", e qualquer ícone abrem `BuildDetailsPanel`. O painel pausa o jogo e explica armas, evolução, classe, passivas, sinergias e relíquias em texto.
   - Os retângulos do HUD bloqueiam o joystick (`touch_blocked_rects`): tocar num ícone não move nem esquiva.
3. **Configurações versão 2 (`GameSettings`).**
   - Chaves novas: escala da interface, alto contraste, efeitos reduzidos, duração dos avisos e depuração (FPS e inimigos).
   - A v1 migra preenchendo os padrões. Nada da v1 é apagado.
   - Efeitos reduzidos limitam os anéis no chão e os estouros por quadro, e cortam o tremor pela metade. Os avisos de perigo nunca são reduzidos.
4. **Vertical slice em dados, sobre os sistemas da 0.6.**
   - A **ressonância** é uma chave nova de `mecanica` (`ressonancia.ecos`) tratada por `ClassMechanics`:
     - conta os golpes pelo elemento da arma (`on_struck`);
     - registra um eco por elemento como habilidade virtual `res:<elemento>` (decisão 0018);
     - o efeito `tipo: ressonancia` (sinergia e relíquia) soma ecos extras, potência e devolução.
   - As especializações usam `ressonancia_fixa`, `ressonancia_repeticoes`, `disparo` e `recarga`.
   - O **evento regional** é um nó (`RegionEvent`) configurado por `evento_regional` em `data/biomas.json`:
     - os lírios num único MultiMesh (no máximo 8);
     - as bolhas em array, avisadas com `GroundEffects.warn_disc`;
     - pausável como o resto da partida.
   - O ambiente (`ambiente`) e o som contínuo (`som_ambiente`, gerado por código, em laço) também vêm do bioma.
   - Biomas sem essas chaves e a partida sem classe não mudam.
   - **Relíquia regional:** `regiao` e `classes` em `data/reliquias.json`. A regional só sai do baú da própria região até ser liberada no perfil.
5. **Save versão 3.**
   - `perfil.reliquias_liberadas` (lista) e os contadores `regiao_<bioma>`.
   - A migração 2 → 3 só cria a lista vazia e mantém o resto, incluindo campos desconhecidos.

## Consequências

- Todo controle novo do HUD precisa entrar em `Hud.key_controls()`. A suíte `hud_responsivo` e o `hud.spec.js` conferem, em 7 resoluções, que os blocos ficam na tela, não se cobrem e têm texto legível.
- Telas novas (painéis) devem medir a área visível e se ajustar em `_fit()`, como pausa, level-up, baú e resultados. Não devem assumir 720×1280.
- Uma nova região de referência é só dados: `evento_regional`, `ambiente`, `som_ambiente` e `reliquia_regional`. Isso vale enquanto ela usar lírios e bolhas. Outro tipo de evento precisa de código e testes no `RegionEvent` ou numa classe irmã.
- Outra classe com ressonância também é dados (`mecanica.ressonancia`).
- Um save v3 aberto pela 0.6 é "versão futura": a 0.6 o lê somente leitura e nunca salva por cima (decisão 0017). Voltar de versão não perde dados, mas o progresso feito na 0.6 não fica salvo.
