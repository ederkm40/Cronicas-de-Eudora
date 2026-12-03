# 0017: Perfil do jogador no save versão 2, com migração e proteção contra versões futuras

| | |
|---|---|
| **Situação** | Aceita |
| **Data** | 03/12/2026 |

## Contexto

Classes compradas, maestria, conquistas, bestiário, inventário de equipamentos, cosméticos e biomas liberados precisam durar entre partidas. O save (`progresso.json`) estava na versão 1, com Ecos e as 4 melhorias permanentes. Regra do proprietário: nunca apagar nem reiniciar os dados dos jogadores.

## Decisão

1. **Versão 2 do save**: acrescenta a seção `perfil` (`PlayerProfile`): listas de desbloqueios (classes, biomas, cosméticos, conquistas, relíquias vistas), maestria por classe, contadores, bestiário, inventário (até 60 itens) e itens equipados.
2. **Migração 1 → 2** cria o `perfil` vazio e mantém tudo o que já existia (Ecos, melhorias, recordes). Teste: `test_migracao_v1_para_v2_mantem_dados`.
3. **Versão futura**: o arquivo é lido no modo somente leitura e **nunca é salvo**, para não apagar dados que esta versão não entende (regra mantida da 0.3, agora também para o perfil). Teste: `test_versao_futura_nao_salva_perfil`.
4. **Perfil inválido** (não é objeto, campos com tipo errado) vira um perfil seguro, e o problema é anotado. Teste: `test_perfil_invalido_vira_seguro`.

## Consequências

- Quem jogou a 0.4 ou a 0.5 Parte 1 abre a expansão com os Ecos e as melhorias de antes.
- Voltar para uma versão anterior do jogo depois de salvar na versão 2: a versão anterior entra em modo somente leitura (já era assim) e não estraga o arquivo.
