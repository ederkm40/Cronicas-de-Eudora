---
titulo: Ferramentas avaliadas
resumo: Addons e bibliotecas avaliados para o jogo, com a decisão, a evidência e quando reabrir.
ordem: 65
---
O jogo é feito só com o **Godot Engine 4.7.2** (licença MIT). Nenhum addon ou biblioteca de terceiros vai no jogo publicado. As licenças aparecem na tela **Licenças** do menu, lidas do próprio motor e do manifesto `data/licencas.json`.

O registro técnico completo, com os commits lidos e os critérios, fica em `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`, que é a fonte principal. Esta página resume as decisões do proprietário, aprovadas na 0.11-alpha. A auditoria técnica de 06/12/2026 (`docs/ferramentas/AUDITORIA_TECNICA_INFRAESTRUTURA.md`) releu os repositórios e não encontrou motivo para mudar nenhuma delas.

## Decisões

| Ferramenta | Área | Decisão | Por quê |
|---|---|---|---|
| ProtonScatter | Cenário | Descartado (prova na 0.10) | Na Web só funciona sem thread, faz até 170 draw calls e é 3 a 9 vezes mais lento que a decoração própria. **Nunca foi usado na Necrópole do jogo**: ficou só no protótipo |
| Godot Sound Manager | Áudio | Descartado (prova na 0.10) | Não troca música gerada em código e cria players sem limite. Substituído pelo sistema de áudio próprio da 0.11 |
| godot-debug-menu | Desempenho | Descartado (prova na 0.11) | Na exportação Web, que é sem threads, a medição de CPU e GPU nunca liga; o painel não abre por toque e é ilegível no celular. A cena de medição própria já cobre o tempo de quadro |
| Dialogue Manager | Diálogo | Avaliação futura | Candidata preferida quando houver cidade e NPCs |
| LimboAI | IA | Avaliação futura | Precisa de código nativo, que a exportação Web atual não aceita |
| Dialogue & Quest System | Diálogo e missões | Prova isolada quando houver missões de NPC | Um único commit, testado só no Windows |
| Dialogic 2, Gaea, Beehave, State Charts, QuestSystem, Questify, Resonate | Vários | Pesquisa futura | Sem necessidade no jogo hoje |
| Gloot, Terrain3D, Phantom Camera, inkgd, Spatial Gardener, Inventory System, gdUnit4, GUT | Vários | Descartados | Duplicam sistemas próprios, não servem ao navegador e celular ou estão parados. A Phantom Camera foi descartada definitivamente |
| Godot Asset Library | Pesquisa | Pesquisa permanente | Consultada no começo de cada etapa de infraestrutura |
| FrameGauge | Desempenho | **Proposta:** manter em observação (aguarda aprovação) | Repete a medição de desempenho própria; Web e celular não validados pelo autor; não abre por toque |

## Regra para dependências novas

Nenhuma dependência entra sem responder 12 itens:

1. nome e versão;
2. autor e repositório;
3. licença;
4. uso comercial;
5. atribuição;
6. dependências adicionais;
7. código nativo;
8. versão do Godot;
9. Web, Android e iOS;
10. atividade do projeto;
11. tamanho na exportação;
12. benefício contra uma implementação própria.

Uma verificação automática roda no CI: reprova addons sem registro, licenças sem atribuição, código nativo, mudanças de versão não registradas e manda para revisão manual qualquer imagem, fonte ou som sem origem conhecida.
