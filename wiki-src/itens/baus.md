---
titulo: Baús
resumo: Baús de quatro raridades que oferecem relíquias, armas, equipamentos e mais.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 10
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.

Baús só existem nas **partidas com classe** (sem classe, a partida é a original). Um baú aparece no chão a cada 75 s, o primeiro aos 40 s (maldição Escassez aumenta o intervalo); 12% deles são **secretos** (longe e lendários). Completar uma Fenda do Eco deixa um baú raro ou melhor; o chefe deixa um baú **lendário** e um equipamento. O baú abre ao encostar e pausa a partida com até 3 opções: relíquia, arma, equipamento persistente, passiva, cura ou Ecos.

Raridade sorteada com pesos 62 / 26 / 9,5 / 2,5 (comum, raro, épico, lendário); a **sorte** multiplica o peso de cada raridade acima da comum por (1 + sorte)^posição. Testes: `tests/suites/saque_e_equipamento.gd`.

## Mudanças da 0.6-alpha ({TESTADO}, só na prévia)

- Os baús do tempo ficam mais espaçados: **a cada 120 s** (eram 75 s), para conter a inflação de poder agora que as classes têm habilidade própria.
- Cada **elite** abatido deixa um [[itens/essencias-de-elite|baú de elite]], com escolhas ligadas ao tipo do elite e raridade pelo risco da dificuldade.
