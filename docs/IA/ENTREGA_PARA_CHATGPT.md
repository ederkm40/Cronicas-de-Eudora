# Entrega para o ChatGPT

*Pacote de fatos técnicos da entrega 0.12-alpha. A sincronização editorial foi realizada após a integração e publicação do PR #42. Mantido como registro de origem dos fatos; não é um artigo.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.12-alpha — Robustez técnica, otimização de desempenho e escalabilidade |
| **Tipo** | código e testes. **Sem mudança de mecânica, equilíbrio, conteúdo ou save** |
| **Situação** | `PUBLICADO` após PR #42, merge `f4ac721` e workflow pós-merge #47719043483 com sucesso. Versão oficial 0.12-alpha. |
| **Branch** | `claude/robustez-tecnica-performance-0-12` |
| **Relatório** | `docs/versoes/0.12-alpha/RELATORIO.md` (números em `desempenho/README.md`) |
| **Decisão** | 0024 |

## Sincronização editorial

Após a integração, a Wiki e o changelog foram atualizados para registrar a 0.12-alpha como publicada. Foram sincronizados os metadados da Wiki, painel de desenvolvimento, changelog, desempenho, testes, arquitetura, README e relatório da versão.

## Fatos para a Wiki e o changelog (depois do merge)

- **Para o jogador, nada muda:** mesmas regras, números, conteúdo e save. Foi provado assim:
  - partidas de sorteio fixo deram estado final idêntico bit a bit, código antigo contra novo;
  - a simulação longa de 5 minutos deu os mesmos números.
- **Música:**
  - gerar custa 29% menos processamento;
  - o maior travamento da geração caiu de cerca de 76 ms para cerca de 7 ms, o que acaba com um engasgo possível no meio da partida;
  - sobram 27 MB a menos de memória;
  - o som é o mesmo, e a música continua aguardando a aprovação de ouvido do proprietário.
- **Inimigos e lacaios** gastam menos processamento por quadro (A/B intercalado, sem tela):

  | Parte | Variação |
  |---|---|
  | Inimigos | −15% a −28% |
  | Desenho dos inimigos | −30% a −35% |
  | Habilidades | cerca de −53% |
  | Dano sofrido pelos lacaios | cerca de −65% |
  | Lacaios no total (2ª rodada) | −18% a −20% |

  O FPS na máquina de testes não muda de forma mensurável, porque ali a renderização é por software. **Não foi medido em celular.**
- **Sete cenários de estresse** para medir o jogo:
  - normal;
  - carga elevada;
  - extremo;
  - combate prolongado;
  - recuperação;
  - lacaios contra inimigos;
  - efeitos, projéteis e reações.
- **Medição mais honesta:**
  - a mesma máquina de testes chegou a ficar 1,68 vez mais lenta de uma rodada para outra, o que explica a variação de 14,8 a 24,8 FPS vista no GitHub;
  - agora a medição registra a CPU e uma calibração, e o resultado sai "inconclusivo" quando a máquina mudou.
- **Código mais fácil de manter:**
  - o gerenciador de inimigos foi dividido em três partes (dados, comportamentos e grade);
  - o exército de lacaios ganhou uma parte separada para alvos e iscas.

## Páginas que podem citar isso (sugestão)

- `desenvolvimento/arquitetura.md`: `EnemyBehaviors`, `EnemyGrid`, `MinionTargeting`, `SystemTimings`;
- `desenvolvimento/testes.md`: nova suíte `robustez` (13 testes), total de 335 testes;
- `desenvolvimento/decisoes.md`: decisão 0024.

## Decisões pendentes do proprietário

- Adotar a linha de base de desempenho 0.12: renomear `docs/versoes/0.12-alpha/desempenho/linha_de_base_proposta.json` para `linha_de_base.json` (decisão do proprietário; não alterada nesta sincronização).
- Aprovar a música por escuta humana (continua `PENDENTE_DE_APROVACAO`).
- Testar em celular físico (ainda não realizado).
