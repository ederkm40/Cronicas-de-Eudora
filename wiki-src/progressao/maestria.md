---
titulo: Maestria
resumo: Nível por classe que libera subclasses.
estado: PUBLICADO
versao: 0.5-alpha
ordem: 41
---
<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Estado **{PUBLICADO}**: disponível na versão oficial 0.5-alpha e coberto por testes automáticos (`tests/suites/`). A publicação não representa aprovação de design; as novas mecânicas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário. Valores de equilíbrio são provisórios.

Cada partida com classe dá pontos de maestria àquela classe: 1 a cada 10 s de partida, 1 a cada 50 abates e 30 pela vitória. Cada 100 pontos sobem um nível, até o 10. Maestria 2 libera a 2ª subclasse e maestria 4, a 3ª. A tela **Coleção** mostra a maestria de cada classe. Teste: `test_subclasse_bloqueada_pela_maestria`, `test_fim_de_partida_atualiza_perfil`.
