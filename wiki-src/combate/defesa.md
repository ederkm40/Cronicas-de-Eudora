---
titulo: Defesa do jogador
resumo: Armadura, escudo, esquiva, regeneração, roubo de vida e resistências.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 42
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Antes de tirar vida, o dano passa por esta ordem (`Player._mitigate`):

1. **Chance de esquiva**: evita o golpe inteiro (limite de 60%).
2. **Redução de dano**: porcentagem (limite de 75%).
3. **Armadura**: o dano é multiplicado por `30 / (30 + armadura)`; 30 de armadura = metade.
4. **Resistência elemental**: vale para tudo que não é contato (limite de 60%).
5. **Escudo**: absorve o que sobrou; recarrega depois de alguns segundos sem levar golpe.

Também existem **regeneração** (vida por segundo), **roubo de vida** (fração do dano causado que volta como vida), **espinhos** (dano em quem encosta) e **barreiras** (armas do comportamento Barreira, que dão escudo e redução de dano). Testes: `test_defesa_armadura_reducao_e_esquiva`, `test_espinhos_ferem_quem_encosta`, `test_barreira_da_escudo_ao_jogador`, `test_critico_e_roubo_de_vida`.
