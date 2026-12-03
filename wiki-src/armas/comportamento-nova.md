---
titulo: Comportamento: Nova (explosão ao redor)
resumo: 4 armas que usam o comportamento Nova (explosão ao redor).
estado: PUBLICADO
versao: 0.5-alpha
ordem: 64
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Valores base do comportamento: dano 18, raio (m) 3,5, intervalo (s) 2,5.

## Martelo sísmico

Pancada no chão que abala tudo ao redor.

- Elemento: Terra
- Nível 1: dano 22, raio (m) 3,2, intervalo (s) 2,6
- Crescimento por nível: dano +24%, raio (m) +6%
- **Evolução: Terremoto** (nível 5 + Afinidade: Terra nível 1): Pancadas enormes e mais frequentes. (dano ×1,5, raio (m) ×1,3, intervalo (s) ×0,8)

Etiquetas: nova, terra, area, pesado.

## Maré crescente

Onda que encharca e empurra.

- Elemento: Água
- Nível 1: dano 12, raio (m) 4, intervalo (s) 2,8
- Crescimento por nível: dano +22%, raio (m) +5%
- **Evolução: Maremoto** (nível 5 + Afinidade: Água nível 1): Ondas largas e frequentes. (dano ×1,5, raio (m) ×1,3, intervalo (s) ×0,8)

Etiquetas: nova, agua, controle.

## Nova de sangue

Explosão de sangue que cura um pouco.

- Elemento: Sangue
- Nível 1: dano 16, raio (m) 3, intervalo (s) 3
- Crescimento por nível: dano +24%
- Marco do nível 3: raio (m) +0,4
- **Evolução: Rio rubro** (nível 5 + Sede de sangue nível 1): Nova enorme de sangue. (dano ×1,6, raio (m) ×1,3)

Etiquetas: nova, sangue, drenagem.

## Pulso do chi

Ondas rápidas de chi.

- Elemento: Vento
- Nível 1: dano 9, raio (m) 2,8, intervalo (s) 1,3
- Crescimento por nível: dano +22%, intervalo (s) -4%
- **Evolução: Onda do vazio sereno** (nível 5 + Ritmo nível 1): Pulsos largos e constantes. (dano ×1,4, raio (m) ×1,35, intervalo (s) ×0,75)

Etiquetas: nova, vento.

