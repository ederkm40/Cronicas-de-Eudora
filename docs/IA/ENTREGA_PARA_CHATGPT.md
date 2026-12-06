# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md` **depois da integração**. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git; o da 0.11-alpha é o deste arquivo no `main` `375e108`.*

## Identificação

| | |
|---|---|
| **Etapa** | Auditoria técnica pós-0.11: resultados da 0.10 e 0.11, ferramentas e infraestrutura de dependências |
| **Tipo** | **Só documentação.** Nenhum código, cena, recurso, configuração ou save mudou. Nada instalado. Não é uma versão nova do jogo |
| **Versão oficial** | continua **0.11-alpha — Fundação técnica** (`wiki-src/site.json` não muda) |
| **Branch** | `claude/auditoria-ferramentas-infraestrutura` |
| **Relatório** | `docs/ferramentas/AUDITORIA_TECNICA_INFRAESTRUTURA.md` |
| **Fonte principal das decisões** | `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md` |
| **Estado das recomendações** | todas `PROPOSTO_NAO_APROVADO` |

## Páginas da Wiki já atualizadas pelo Claude Code

- `desenvolvimento/ferramentas.md`:
  - diz que o registro é a fonte principal;
  - diz que a auditoria de 06/12/2026 não mudou nenhuma decisão;
  - ganhou a linha do FrameGauge como **proposta**.

Nenhuma outra página da Wiki muda. Não há entrada nova no changelog do jogo, porque o jogo não mudou. Se o ChatGPT quiser registrar a auditoria, é uma linha de "Documentação", sem versão nova.

## Fatos para a Wiki (se o proprietário aprovar)

- **Nenhuma ferramenta externa para adotar agora.** O jogo continua só com o Godot 4.7.2.
- **Decisões aprovadas na 0.11 continuam iguais.** Os repositórios foram relidos em 06/12/2026 e não trouxeram motivo para reabrir:
  - Dialogue Manager, LimboAI;
  - Dialogic 2, Gaea;
  - Dialogue & Quest System;
  - Gloot, Terrain3D, godot-debug-menu, Phantom Camera.
- **FrameGauge** (novo, proposta de "manter em observação"): ferramenta de desempenho só em GDScript, licença MIT, versão 0.9.11 beta, criada em 26/11/2026.
  - Repete a medição de desempenho que o jogo já tem.
  - O próprio autor diz que Web e celular não foram validados.
  - Não abre por toque.
  - Existe outro projeto com o mesmo nome, um aplicativo de macOS, que não tem relação com o Godot.
- **LimboAI:** o autor publica uma versão para navegador sem threads. Usá-la exigiria ligar o suporte a extensões nativas na exportação, o que aumenta o motor em cerca de 6 MB. Nunca foi testado pelo projeto.

## Achados técnicos (página de desenvolvimento, sem prometer nada)

- **Medição de desempenho:** o tempo de quadro medido no GitHub variou de 14,8 a 24,8 FPS com o mesmo jogo. Contagens como draw calls e objetos são confiáveis; o tempo, só como tendência.
- **Música:** cada peça nova custa cerca de 1 segundo de processamento e de 2 a 7 MB de memória. A recomendação é gerar sob demanda antes de criar trilhas por bioma.
- **Nada foi validado em celular físico.**

## Decisões pendentes do proprietário

Ver a seção 8 do relatório. Entre elas:
- classificar o FrameGauge;
- unificar a escala de classificação;
- definir critérios objetivos das provas isoladas;
- definir a regra de tempo do CI;
- aceitar ou não arte e música CC0;
- aprovar a música;
- testar em celular físico.
