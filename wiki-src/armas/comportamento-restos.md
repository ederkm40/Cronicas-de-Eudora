---
titulo: Comportamento: Detonar restos (0.9-alpha)
resumo: 1 armas que usam o comportamento Detonar restos (0.9-alpha).
estado: TESTADO
versao: 0.9-alpha
ordem: 75
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{TESTADO}**: novidade da **0.9-alpha**, implementada e coberta por testes automáticos, mas **só na prévia** (não publicada). Design `PROPOSTO_NAO_APROVADO`; valores provisórios.

Valores base do comportamento: dano 18, quantidade 3, raio (m) 2, alcance (m) 9, intervalo (s) 2,5.

## Ruptura de restos ({TESTADO}, 0.9-alpha, só na prévia)

Detona os restos dos inimigos mortos perto de você. Sem restos, não dispara.

- Elemento: Sombra
- Nível 1: dano 20, quantidade 3, raio (m) 2, alcance (m) 9, intervalo (s) 2,5
- Crescimento por nível: dano +26%
- Marco do nível 3: quantidade +1
- Marco do nível 5: quantidade +2
- **Evolução: Funeral em cadeia** (nível 5 + Amplitude nível 1): Restos maiores, mais por vez. (dano ×1,5, raio (m) ×1,3; quantidade +3)

Etiquetas: restos, sombra, area.

