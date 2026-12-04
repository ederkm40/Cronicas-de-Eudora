---
titulo: Comportamento: Lacaios (0.9-alpha)
resumo: 11 armas que usam o comportamento Lacaios (0.9-alpha).
estado: TESTADO
versao: 0.9-alpha
ordem: 74
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.9-alpha**, implementada e coberta por testes automáticos, mas **só na prévia** (não publicada). Design `PROPOSTO_NAO_APROVADO`; valores provisórios.

Valores base do comportamento: dano 9, quantidade 2, vida 40, intervalo (s) 0,8, velocidade 6.

## Cripta de ossos ({TESTADO}, 0.9-alpha, só na prévia)

Ergue guerreiros esqueletos permanentes que cercam a horda. Caídos voltam sozinhos.

- Lacaio: **Guerreiro esqueleto** (linha de frente); ver [[combate/lacaios|Lacaios]]
- Elemento: Físico
- Nível 1: dano 9, quantidade 3, vida 38, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +22%, vida +20%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +2
- **Evolução: Legião da cripta** (nível 5 + Domínio dos mortos nível 1): Uma falange de ossos que não acaba. (dano ×1,4, vida ×1,5; quantidade +3)

Etiquetas: invocacao, lacaio, sombra.

## Aljava óssea ({TESTADO}, 0.9-alpha, só na prévia)

Arqueiros esqueletos ficam atrás de você e acertam os inimigos mais distantes.

- Lacaio: **Arqueiro esqueleto** (atirador); ver [[combate/lacaios|Lacaios]]
- Elemento: Físico
- Nível 1: dano 11, quantidade 2, vida 28, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +24%
- Marco do nível 4: quantidade +1
- **Evolução: Chuva de virotes** (nível 5 + Penetração nível 1): Virotes que atravessam a fila. (dano ×1,5; quantidade +2)

Etiquetas: invocacao, lacaio, projetil.

## Grimório espectral ({TESTADO}, 0.9-alpha, só na prévia)

Um mago espectral conjura explosões geladas onde a horda está mais densa.

- Lacaio: **Mago espectral** (dano em área); ver [[combate/lacaios|Lacaios]]
- Elemento: Gelo
- Nível 1: dano 16, quantidade 1, vida 26, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +26%
- Marco do nível 3: quantidade +1
- **Evolução: Conclave gélido** (nível 5 + Amplitude nível 1): Três magos, explosões maiores. (dano ×1,5; quantidade +1)

Etiquetas: invocacao, lacaio, magia, gelo.

## Lamento espectral ({TESTADO}, 0.9-alpha, só na prévia)

Espectros intocáveis atravessam a horda e resfriam quem chega perto de você.

- Lacaio: **Espectro** (caçador gélido); ver [[combate/lacaios|Lacaios]]
- Elemento: Gelo
- Nível 1: dano 7, quantidade 2, vida 30, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +22%
- Marco do nível 4: quantidade +1
- **Evolução: Coro do inverno** (nível 5 + Afinidade: Gelo nível 1): Espectros que congelam. (dano ×1,5; quantidade +2)

Etiquetas: invocacao, lacaio, gelo, controle.

## Pedra tumular ({TESTADO}, 0.9-alpha, só na prévia)

Um guardião de pedra e osso fica ao seu lado, atrai a horda e golpeia em área.

- Lacaio: **Guardião tumular** (tanque e proteção); ver [[combate/lacaios|Lacaios]]
- Elemento: Terra
- Nível 1: dano 12, quantidade 1, vida 60, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +20%, vida +25%
- Marco do nível 5: quantidade +1
- **Evolução: Mausoléu vivo** (nível 5 + Couraça nível 1): Guardiões que não caem. (dano ×1,3, vida ×2; quantidade +1)

Etiquetas: invocacao, lacaio, defesa.

## Estandarte dos mortos ({TESTADO}, 0.9-alpha, só na prévia)

Um totem que segue você e dá dano, cadência e cura aos lacaios por perto. Não ataca.

- Lacaio: **Estandarte ósseo** (suporte); ver [[combate/lacaios|Lacaios]]
- Elemento: Sombra
- Nível 1: quantidade 1, vida 45, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: vida +20%
- **Evolução: Estandarte da legião** (nível 5 + Comando nível 1): Aura maior, lacaios mais rápidos. (vida ×1,5)

Etiquetas: invocacao, lacaio, aura, totem.

## Jaula do carniçal ({TESTADO}, 0.9-alpha, só na prévia)

Um carniçal come os restos dos inimigos e cresce até o fim da partida.

- Lacaio: **Carniçal** (devorador); ver [[combate/lacaios|Lacaios]]
- Elemento: Veneno
- Nível 1: dano 12, quantidade 1, vida 44, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +24%
- Marco do nível 4: quantidade +1
- **Evolução: Banquete profano** (nível 5 + Afinidade: Veneno nível 1): Carniçais vorazes e venenosos. (dano ×1,5, vida ×1,4; quantidade +1)

Etiquetas: invocacao, lacaio, veneno.

## Carcaças voláteis ({TESTADO}, 0.9-alpha, só na prévia)

Carcaças correm até o maior grupo e explodem; voltam alguns segundos depois.

- Lacaio: **Carcaça volátil** (explosivo); ver [[combate/lacaios|Lacaios]]
- Elemento: Fogo
- Nível 1: dano 14, quantidade 2, vida 24, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +26%
- Marco do nível 3: quantidade +1
- **Evolução: Procissão ardente** (nível 5 + Afinidade: Fogo nível 1): Mais carcaças, explosões maiores. (dano ×1,5; quantidade +2)

Etiquetas: invocacao, lacaio, fogo, area.

## Foice do ceifador ({TESTADO}, 0.9-alpha, só na prévia)

Um ceifador caça os inimigos mais fortes com uma foice em arco; cada abate dele colhe almas.

- Lacaio: **Ceifador** (campeão); ver [[combate/lacaios|Lacaios]]
- Elemento: Sombra
- Nível 1: dano 18, quantidade 1, vida 50, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +28%
- **Evolução: Ceifador eterno** (nível 5 + Ceifa de almas nível 1): A foice colhe o dobro. (dano ×1,6, vida ×1,4)

Etiquetas: invocacao, lacaio, sombra, corte.

## Lanterna de almas ({TESTADO}, 0.9-alpha, só na prévia)

Uma lanterna flutua sobre você, gera fragmentos de alma e cura um pouco. Não luta.

- Lacaio: **Lanterna de almas** (gerador de recurso); ver [[combate/lacaios|Lacaios]]
- Elemento: Luz
- Nível 1: quantidade 1, vida 30, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: vida +20%
- Marco do nível 5: quantidade +1
- **Evolução: Farol dos mortos** (nível 5 + Vigor nível 1): Duas lanternas. (vida ×1,5; quantidade +1)

Etiquetas: invocacao, lacaio, cura, luz.

## Autômato de cobre ({TESTADO}, 0.9-alpha, só na prévia)

Uma construção lenta e blindada que dispara um raio em cadeia curta.

- Lacaio: **Autômato de cobre** (construção protetora); ver [[combate/lacaios|Lacaios]]
- Elemento: Raio
- Nível 1: dano 12, quantidade 1, vida 55, intervalo (s) 0,8, velocidade 6
- Crescimento por nível: dano +24%
- Marco do nível 4: quantidade +1
- **Evolução: Oficina viva** (nível 5 + Persistência nível 1): Autômatos mais fortes. (dano ×1,5, vida ×1,4; quantidade +1)

Etiquetas: invocacao, lacaio, torre, raio.

