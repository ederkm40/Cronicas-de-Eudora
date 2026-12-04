# 0020: Seleção com fonte única, telas do menu por largura, fases e regiões em dados

| | |
|---|---|
| **Situação** | Aceita (técnica). O design do Baú do desafio, da 3ª fase dos chefes, dos eventos dos Picos e da Caldeira, das relíquias e dos números é `PROPOSTO_NAO_APROVADO` |
| **Data** | 04/12/2026 |

## Contexto

Na 0.7-alpha, as telas de Personagens e Missões tinham um cartão de resumo no alto. Ele era montado uma vez, ao abrir o menu, com o personagem e a missão padrão, e nunca mais mudava. O jogador escolhia o Mago e a lista marcava o Mago, mas o resumo continuava em "Personagem padrão". No jogo exportado (Web), o mesmo cartão mostrava "Vida: 0" e "Velocidade: 0,0 m/s". Os números vinham de `Script.get_property_default_value()`, e o jogo exportado não guarda o valor padrão de um `@export` fora da instância. No editor e nos testes o valor aparecia, por isso os testes não pegaram o erro.

A auditoria também achou:

- **`fases` em `data/chefes.json` não era lido.** A fase 2 era fixa no código (50% da vida, avisos 25% mais curtos). O campo `velocidade` dos dados não tinha efeito.
- **Só o Brejo tinha evento regional.** O `RegionEvent` tinha textos, cores e sons do Brejo escritos no código.
- **No celular estreito o menu ficava pequeno.** A coluna de 600 obrigava a largura lógica de 640, e em 320 px CSS o texto de 20 unidades virava 10 px.

## Decisão

1. **Uma fonte para o resumo: `SelectionInfo`.**
   - Funções estáticas leem `RunSetup` (a mesma escolha que vai para a partida), `MetaProgress` e `ContentDB`. Devolvem um dicionário com título, subtítulo, estado (escolhido, disponível, concluído, bloqueado), linhas e ação.
   - O `SummaryCard` só mostra esse dicionário.
   - O menu refaz os dois resumos quando `ClassPanel` ou `RunOptionsPanel` mudam (`changed` e `shown`) e quando a tela abre (`sync_with_setup`).
   - Os números saem das mesmas contas da partida: `Player.BASE_MAX_HP` e `BASE_SPEED` (constantes, também usadas como padrão dos `@export`), a ficha (personagem + classe + passiva), a Loja, o equipamento e as maldições. Um teste compara a vida do resumo com a vida real ao abrir a partida.
2. **Ver é diferente de escolher.**
   - Tocar numa classe bloqueada só a mostra no resumo, com o preço e o botão "Desbloquear". Antes, o toque comprava na hora.
   - Missões que dependem de algo ainda não liberado (Lenda, Santuário) ficam bloqueadas e dizem o que falta.
3. **Menu por largura.**
   - Celular em pé: coluna de 500, largura lógica mínima de 540.
   - Tela larga (largura lógica de 1.280 ou mais): o resumo vai para uma coluna à esquerda, com rolagem própria, e continua à vista enquanto a lista rola.
   - A suíte `telas_menu` confere as 7 resoluções.
4. **Fases dos chefes em dados.**
   - `fases` é lido: `limite` (fração da vida), `tempo` (multiplica avisos e pausas) e, a partir da 3ª fase, `ataque` (entra no rodízio) e `reforcos`.
   - A Sentinela tem 2 fases com os números de antes, então a partida sem classe não muda. Os chefes regionais têm 3.
   - Ataque novo: **Onda de choque**. Um anel avisado que se espalha e que a esquiva atravessa.
5. **Evento regional genérico.**
   - O `RegionEvent` lê chaves opcionais. Os padrões são os do Brejo, que não mudou:
     - `coleta`: nome, plural, cor, brilho, forma e som;
     - em `bolhas`: nome, cor, som, `lento` e `queimadura`;
     - `som_pontual`, `sucesso` e `falha`.
   - O jogador ganhou lentidão e queimadura temporárias (`apply_slow` e `apply_burn`, com a queimadura em pulsos de 0,5 s).
6. **Baú do desafio (`ChallengeChest`).**
   - Um nó próprio, só com classe.
   - Ir até o baú é opcional. Abrir chama elites (pelo `EventDirector`) e conta os abates de elite durante 25 s.
   - O resultado vira um baú normal (`WorldChests`, fonte `desafio`): épico se venceu, comum se perdeu.
7. **Save continua na versão 3.**
   - As conclusões por missão (`missao_<id>`) entram em `perfil.contadores`, que já é um dicionário livre.
   - Um save da 0.7 abre igual, e um save da 0.8 aberto pela 0.7 só tem contadores a mais, que ela ignora.

## Consequências

- **Toda informação nova de personagem ou missão entra em `SelectionInfo`.** Não entra nos painéis nem no `MainMenu`. Os textos dos testes (`selecao`, `selecao.spec.js`) dependem desses rótulos ("Vida inicial", "Objetivo", "Recompensa", "Progresso").
- **Ler o valor padrão de `@export` de um script fora da instância não funciona no jogo exportado.** Use uma constante.
- **Uma região nova com coleta e perigo é só dados.** Outro tipo de evento precisa de código e testes.
- **Um chefe com mais fases é só dados,** enquanto usar os ataques existentes.
- **O `ContentValidator` aponta fases fora de ordem, ataque desconhecido e relíquia de região trocada.**
- **As conclusões por missão contam a partir da 0.8.** O total antigo (`missoes`) continua.
