# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md` **depois da integração**. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git (o da auditoria pós-0.11 é o deste arquivo no `main` `56b0377a`).*

## Identificação

| | |
|---|---|
| **Etapa** | 0.12-alpha — Robustez técnica, otimização de desempenho e escalabilidade |
| **Tipo** | código e testes. **Sem mudança de mecânica, equilíbrio, conteúdo ou save** |
| **Situação** | `TESTADO`, PR aberto, **sem merge e sem publicação**. A versão oficial continua 0.11-alpha (`wiki-src/site.json` não muda) |
| **Branch** | `claude/robustez-tecnica-performance-0-12` |
| **Relatório** | `docs/versoes/0.12-alpha/RELATORIO.md` (números em `desempenho/README.md`) |
| **Decisão** | 0024 |

## Páginas da Wiki já atualizadas pelo Claude Code

- `desenvolvimento/desempenho.md`: nova seção "0.12-alpha", marcada como em desenvolvimento.

O changelog (`wiki-src/desenvolvimento/changelog.md` e `docs/CHANGELOG.md`) registra só versões publicadas. A entrada da 0.12 deve ser escrita depois do merge, com estes fatos.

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

- Revisar e fazer o merge do PR (o Claude Code não faz merge nem publica).
- Adotar a linha de base de desempenho 0.12: renomear `docs/versoes/0.12-alpha/desempenho/linha_de_base_proposta.json` para `linha_de_base.json`.
- Aprovar a música (escuta) e testar em celular físico. As duas pendências vêm da 0.11.
