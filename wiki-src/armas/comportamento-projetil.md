---
titulo: Comportamento: Projétil
resumo: 10 armas que usam o comportamento Projétil.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 60
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 10, intervalo (s) 0,9, quantidade 1, velocidade 12, alcance (m) 10, perfuração 0, espalhamento (graus) 12, raio da explosão (m) 0, teleguiado 0.

## Arco longo

Flechas que atravessam inimigos.

- Elemento: Físico
- Nível 1: dano 12, intervalo (s) 0,85, quantidade 1, velocidade 16, alcance (m) 12, perfuração 1, espalhamento (graus) 6
- Crescimento por nível: dano +20%, intervalo (s) -5%
- Marco do nível 2: quantidade +1
- Marco do nível 4: perfuração +1
- **Evolução: Arco dos ventos cortantes** (nível 5 + Penetração nível 1): Rajadas de flechas que atravessam tudo. (dano ×1,4; quantidade +2, perfuração +3)

Etiquetas: projetil, perfuracao.

## Besta pesada

Virotes pesados que explodem no impacto.

- Elemento: Físico
- Nível 1: dano 26, intervalo (s) 1,6, quantidade 1, velocidade 18, alcance (m) 13, raio da explosão (m) 1,2
- Crescimento por nível: dano +25%
- Marco do nível 3: raio da explosão (m) +0,4
- Marco do nível 5: quantidade +1
- **Evolução: Balista do cerco** (nível 5 + Golpe letal nível 1): Virotes enormes com explosões amplas. (dano ×1,6, raio da explosão (m) ×1,5; perfuração +2)

Etiquetas: projetil, pesado.

## Arco venenoso

Leque de flechas envenenadas.

- Elemento: Veneno
- Nível 1: dano 6, intervalo (s) 1,1, quantidade 3, velocidade 12, alcance (m) 10, espalhamento (graus) 28
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Arco da praga** (nível 5 + Afinidade: Veneno nível 1): Leque largo que perfura. (dano ×1,4; quantidade +2, perfuração +2)

Etiquetas: projetil, veneno.

## Cajado de brasas

Bolas de fogo que explodem.

- Elemento: Fogo
- Nível 1: dano 11, intervalo (s) 1, quantidade 1, velocidade 10, alcance (m) 10, espalhamento (graus) 12, raio da explosão (m) 1,3
- Crescimento por nível: dano +22%, intervalo (s) -4%
- Marco do nível 3: quantidade +1
- Marco do nível 5: raio da explosão (m) +0,5
- **Evolução: Cajado do sol negro** (nível 5 + Afinidade: Fogo nível 1): Explosões enormes de fogo. (dano ×1,5, raio da explosão (m) ×1,5; quantidade +1)

Etiquetas: projetil, magia, area, fogo.

## Orbe glacial

Orbes lentos que atravessam e resfriam.

- Elemento: Gelo
- Nível 1: dano 9, intervalo (s) 1,2, quantidade 1, velocidade 7, alcance (m) 9, perfuração 3, espalhamento (graus) 12
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +1
- Marco do nível 5: perfuração +2
- **Evolução: Cometa de gelo** (nível 5 + Afinidade: Gelo nível 1): Orbes que explodem em gelo. (dano ×1,5; raio da explosão (m) +1,6, quantidade +1)

Etiquetas: projetil, magia, gelo, controle.

## Foco arcano

Mísseis teleguiados que marcam os alvos.

- Elemento: Arcano
- Nível 1: dano 7, intervalo (s) 0,7, quantidade 2, velocidade 9, alcance (m) 10, espalhamento (graus) 40, teleguiado 1
- Crescimento por nível: dano +20%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +1
- **Evolução: Enxame de estrelas** (nível 5 + Multiplicidade nível 1): Muitos mísseis arcanos. (dano ×1,3; quantidade +3)

Etiquetas: projetil, magia, arcano.

## Adagas de arremesso

Adagas rápidas que fazem sangrar.

- Elemento: Sangue
- Nível 1: dano 7, intervalo (s) 0,5, quantidade 1, velocidade 18, alcance (m) 8, espalhamento (graus) 10
- Crescimento por nível: dano +20%, intervalo (s) -5%
- Marco do nível 2: quantidade +1
- Marco do nível 4: quantidade +1
- **Evolução: Chuva carmesim** (nível 5 + Afiação nível 1): Adagas em todas as direções. (dano ×1,4; quantidade +4, espalhamento (graus) +60)

Etiquetas: projetil, critico, sangue.

## Leque de lâminas

Lâminas de vento em leque.

- Elemento: Vento
- Nível 1: dano 8, intervalo (s) 1, quantidade 3, velocidade 12, alcance (m) 7, espalhamento (graus) 45
- Crescimento por nível: dano +22%
- Marco do nível 3: quantidade +2
- Marco do nível 5: perfuração +1
- **Evolução: Ciclone de lâminas** (nível 5 + Multiplicidade nível 1): Um círculo inteiro de lâminas. (dano ×1,4; quantidade +5, espalhamento (graus) +280)

Etiquetas: projetil, vento.

## Lança rúnica

Lança que atravessa a fila inteira.

- Elemento: Arcano
- Nível 1: dano 16, intervalo (s) 1,3, quantidade 1, velocidade 15, alcance (m) 13, perfuração 4
- Crescimento por nível: dano +24%
- Marco do nível 4: perfuração +3
- **Evolução: Lança do horizonte** (nível 5 + Penetração nível 1): Três lanças que nunca param. (dano ×1,5; quantidade +2, perfuração +10, espalhamento (graus) +20)

Etiquetas: projetil, perfuracao, arcano.

## Dardos de sombra

Dardos teleguiados que amaldiçoam.

- Elemento: Sombra
- Nível 1: dano 8, intervalo (s) 0,8, quantidade 1, velocidade 10, alcance (m) 10, espalhamento (graus) 12, teleguiado 1
- Crescimento por nível: dano +22%
- Marco do nível 2: quantidade +1
- Marco do nível 4: quantidade +1
- **Evolução: Agulhas do vazio** (nível 5 + Afinidade: Sombra nível 1): Muitos dardos que perfuram. (dano ×1,4; quantidade +2, perfuração +2)

Etiquetas: projetil, sombra.

