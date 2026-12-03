# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code, para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md`. Não é um artigo: são dados. Os pacotes anteriores (0.4-alpha, manutenção pós-0.4, menu Parte 1) estão no histórico do git e nos relatórios em `docs/versoes/`.*

## Atualização: correção pós-merge (PR #16)

| | |
|---|---|
| **Situação** | o PR #15 foi integrado no `main` (`b660865`), mas o CI do `main` falhou no smoke test e **não publicou**. O site oficial continua no `7954a67`. **Nada da 0.5-alpha é PUBLICADO**; a Wiki continua com TESTADO |
| **PR da correção** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/16 (prévia: `/previews/pr-16/`) |
| **Relatório** | seção "Correção pós-merge" de `docs/versoes/0.5-alpha-expansao/RELATORIO.md` |

Fatos para o changelog e a Wiki:

- **Correção (jogabilidade):** sem classe, a partida voltou a ser a original. Antes, ela tinha baús, obstáculos e o chão do bioma. Agora, **baús só existem nas partidas com classe**, e **a Planície sem classe usa a arena original**. As simulações de equilíbrio sem classe são idênticas às do `7954a67`.
- **Correção da documentação:** a frase "sem classe, mesmos números nas simulações de equilíbrio" estava errada no PR #15 (a comparação foi com a própria branch). Agora é verdadeira e foi conferida com o `main` antigo.
- **Correção (estabilidade):** muitas mortes no mesmo quadro (explosões e reações em cadeia) causavam erros "Out of bounds". Foi corrigido em todos os laços de combate.
- **Testes:**
  - 171 testes, 5.435 verificações, 0 falhas.
  - O smoke test resolve todas as escolhas pendentes no fim e confere que a partida retomou.
  - Smoke com as 12 classes × 5 biomas: 60 de 60 OK.
- **Páginas da Wiki já atualizadas pelo gerador:**
  - `itens/baus` e `mapas/biomas`;
  - a nota de estado de todas as páginas geradas ("ainda não publicado no site oficial").
- **Páginas atualizadas à mão:**
  - `desenvolvimento/testes`;
  - `desenvolvimento/problemas-conhecidos`;
  - `itens/index`.
- **Limitações novas a citar:**
  - Monge no Santuário mata pouco (2 a 4 abates em 60 s).
  - Druida, Necromante e Engenheiro às vezes morrem antes de 1 min nos Picos e na Caldeira.

## Identificação

| | |
|---|---|
| **Etapa** | 0.5-alpha: expansão integrada (classes, arsenal de dados, elementos, saque, equipamento, mundo e progressão permanente) |
| **Versão oficial** | continua a do `main` até o merge. Nada desta etapa é PUBLICADO |
| **Branch** | `claude/bold-clarke-aixtws` (a partir do `main` `7954a67`) |
| **Pull Request** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/15 |
| **Prévia** | https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-15/ |
| **Relatório** | `docs/versoes/0.5-alpha-expansao/RELATORIO.md` |
| **Decisões** | 0015, 0016, 0017 |

## O que o Claude Code já fez na Wiki (excepcionalmente, a pedido do proprietário)

O proprietário pediu a Wiki oficial com estados. Para não copiar mais de 1.000 números à mão, as páginas de conteúdo são **geradas dos dados** por `tools/catalogo/gerar_catalogos.py`. Cada uma diz no topo, num comentário HTML, que não deve ser editada à mão. O CI reprova se ficarem desatualizadas.

- **Páginas geradas (45), todas `estado: TESTADO`, `versao: 0.5-alpha`:**
  - `personagens/classes`, `personagens/classe-<id>` (12) e `personagens/personagens-da-expansao`;
  - `armas/arsenal-da-expansao` e `armas/comportamento-<id>` (14);
  - `combate/elementos`, `combate/reacoes` e `combate/defesa`;
  - `progressao/passivas-da-expansao`, `maestria`, `conquistas`, `missoes`, `dificuldades-e-maldicoes`, `cosmeticos` e `bestiario-e-colecao`;
  - `itens/baus`, `itens/reliquias` e `itens/equipamento-persistente`;
  - `inimigos/inimigos-da-expansao`, `chefes/chefes-por-bioma` e `mapas/biomas`.
- **Páginas de categoria editadas à mão:** um parágrafo "Expansão 0.5-alpha (em prévia, {TESTADO})" no fim de `personagens`, `armas`, `combate`, `inimigos`, `chefes`, `mapas` e `progressao`; em `itens/index.md`, uma linha nova na tabela.
- **Por que TESTADO e não PUBLICADO:** tudo tem teste automático, mas nada está na versão oficial. **Depois do merge**, troque para PUBLICADO mudando `ESTADO_WIKI` em `tools/catalogo/gerar_catalogos.py`, rodando o script e atualizando as notas das categorias.
- **Pendente para o ChatGPT:** texto editorial (guias, estratégias, glossário com os termos novos: classe, subclasse, maestria, elemento, estado, reação, relíquia, afixo, conjunto, único, bioma, maldição), changelog editorial e o registro do prompt no histórico (a entrada já criada é um resumo recuperado).

## Fatos para o changelog

- **Jogabilidade:**
  - 12 classes com 3 subclasses cada (36), 13 personagens;
  - 60 armas de dados em 14 comportamentos, cada uma com evolução; 33 passivas;
  - 12 elementos com 13 estados e 12 reações;
  - defesa completa (esquiva por chance, redução, armadura, resistência elemental, escudo, regeneração, roubo de vida, espinhos, barreiras);
  - baús de 4 raridades; 16 relíquias; equipamento persistente (5 raridades, 5 espaços, 26 afixos, 4 conjuntos, 11 únicos);
  - 30 inimigos novos; 5 chefes por bioma; 5 biomas com obstáculos, perigos e altares;
  - 3 dificuldades, 8 maldições, 12 missões, 30 conquistas, maestria, bestiário e 12 cosméticos.
- **Sem classe, a partida é exatamente a original** (sem baús; arena original na Planície; mesmos números nas simulações de equilíbrio, conferidos na correção pós-merge).
- **Interface:** o menu ganhou Equipamento e Coleção, numa grade 2×3. Personagens agora escolhe a classe; Missões escolhe missão, bioma, dificuldade e maldições. A tela de combate não ganhou elementos fixos; baú e subclasse usam os cartões do level-up.
- **Save:** versão 2 com a seção "perfil". Quem já jogava mantém Ecos e melhorias. Arquivo de versão futura nunca é salvo.
- **Correções:** o Paladino começava sem dano (arma inicial agora é o Raio de luz); baú e level-up não abrem mais juntos; a reação Estilhaço passou a funcionar.
- **Testes:** 168 testes, 5.391 verificações, 0 falhas (eram 86); smoke test com classe no CI; simulação longa com classe.

## Números úteis

| Item | Valor |
|---|---|
| Subclasse | no nível 8; 2ª e 3ª pedem maestria 2 e 4 |
| Espaços de arma | 4 sem classe; 6 com classe; +1 pela arma de assinatura |
| Arma de dados | nível máximo 5; evolução = nível 5 + passiva pedida |
| Baú | a cada 75 s; 12% secretos; pesos 62/26/9,5/2,5; até 3 opções |
| Relíquias | até 3 por partida |
| Maestria | 1 ponto/10 s, 1/50 abates, 30 pela vitória; 100 por nível; máx. 10 |
| Conquista | 10 Ecos, uma vez |
| Inventário | até 60 itens; reciclar dá Ecos |
| Defesa | esquiva ≤ 60%, redução ≤ 75%, armadura 30 = metade do dano, resistência elemental ≤ 60% |
| Perigos | lama e gelo: ×0,7 de velocidade; fogo e sombra: 5 de dano/s; altar: cura 30% |

## Limitações a citar

- Equilíbrio provisório. Classes com invocação sobem de nível muito mais rápido que a partida original.
- Não testado em celular físico nem por pessoas.
- Formas e cores provisórias para os inimigos novos; projéteis e invocações são esferas.
- Todo o design novo é `PROPOSTO_NAO_APROVADO` até o proprietário aprovar.
