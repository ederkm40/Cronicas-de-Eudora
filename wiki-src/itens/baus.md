---
titulo: Baús
resumo: Baús de quatro raridades que oferecem relíquias, armas, equipamentos e mais.
estado: TESTADO
versao: 0.5-alpha
ordem: 10
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: implementado e coberto por testes automáticos (`tests/suites/`). Ainda **não está na versão oficial**: aparece nas prévias de Pull Request até o proprietário aprovar o merge. Valores de equilíbrio são provisórios.

Nas partidas com classe, um baú aparece no chão a cada 75 s (maldição Escassez aumenta o intervalo); 12% deles são **secretos** (longe e lendários). Completar uma Fenda do Eco deixa um baú raro ou melhor; o chefe deixa um baú **lendário** e um equipamento. O baú abre ao encostar e pausa a partida com até 3 opções: relíquia, arma, equipamento persistente, passiva, cura ou Ecos.

Raridade sorteada com pesos 62 / 26 / 9,5 / 2,5 (comum, raro, épico, lendário); a **sorte** multiplica o peso de cada raridade acima da comum por (1 + sorte)^posição. Testes: `tests/suites/saque_e_equipamento.gd`.
