# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md`. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git e nos relatórios em `docs/versoes/`; o da publicação da 0.5-alpha é o commit `52ecb6e`.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.6-alpha: identidade das classes, combate avançado e progressão de builds |
| **Versão oficial** | 0.5-alpha (publicada, `main` `52ecb6e`). Nada da 0.6 é PUBLICADO até o merge e o deploy |
| **Branch** | `claude/bold-clarke-aixtws` (a partir do `main` `52ecb6e`) |
| **Pull Request / prévia** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/21 · https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-21/ (verificada no ar, commit `0923179`) |
| **Relatório** | `docs/versoes/0.6-alpha/RELATORIO.md` (com tabelas de equilíbrio na mesma pasta) |
| **Decisão** | 0018 |
| **Prompt** | registrado literalmente em `wiki-src/desenvolvimento/prompts.md` |

## O que mudou no jogo (só nas partidas com classe)

1. **Recurso e habilidade de classe.**
   - Cada uma das 12 classes tem um recurso que enche com o estilo dela.
   - Cheio, a habilidade dispara sozinha, ou na próxima esquiva para Assassino, Monge e Cavaleiro.
   - Recarga mínima de 10 s.
   - A habilidade sobe de posto nos níveis 1, 6, 12, 18 e 24.
   - Um elite abatido enche metade do recurso.
   - O medidor fica ao lado da esquiva.
   - A tabela das 12 classes (recurso, ganho, habilidade, disparo) está no relatório e na página gerada `personagens/mecanicas-das-classes`.
2. **Especialização das 36 subclasses.** Cada uma troca a habilidade, muda o ganho do recurso, ou acrescenta efeitos com gatilho (ao abater, ao reagir, ao esquivar, ao receber dano, junto com a habilidade) e posturas (parado ou em movimento).
3. **Sinergias (22) e essências de elite (6)** (`data/builds.json`).
   - A sinergia aparece pela composição da build.
   - O cartão da arma avisa ("ativa: Inferno").
   - Até 3 essências por partida; três delas ativam o Caçador de elites.
4. **Baú de elite.**
   - Todo elite deixa um baú com 3 escolhas: essência (ou Eco da elite), +1 numa arma possuída e equipamento.
   - Raridade: raro, ou épico nas dificuldades de recompensa ≥ 1,3.
5. **Baús do tempo com classe a cada 120 s** (eram 75 s).
6. **Ajustes de equilíbrio com justificativa:** tabela no relatório. Engenheiro, Arqueiro, Monge, Clérigo, Cavaleiro, Assassino e Druida mudaram. As explosões "ao abater" crescem 5% por nível (eram 8%).
7. **Correções:**
   - uma explosão em cadeia não dispara outras;
   - a habilidade não age mais no meio de outro golpe (erro "Out of bounds").

**Sem classe:** nada mudou. Isso foi conferido com as três simulações de referência idênticas ao `main`:
- dps: Coroa de cinzas 311/s;
- partida: derrota aos 10:38, nível 20, 2.008 abates;
- chefe: derrotado em 263,5 s.

## Wiki (o Claude Code já atualizou o que é gerado dos dados)

- **Gerador `tools/catalogo/gerar_catalogos.py`:**
  - as páginas da 0.5 passaram a `estado: PUBLICADO` (a 0.5 está publicada), e a nota no topo diz que está no jogo oficial;
  - as seções e páginas da 0.6 dizem `{TESTADO}`, "só na prévia".
- **Páginas novas (geradas, `estado: TESTADO`, `versao: 0.6-alpha`):** `personagens/mecanicas-das-classes`, `progressao/sinergias`, `itens/essencias-de-elite`.
- **Páginas de classe (12):** seção "Mecânica da classe" e a especialização de cada subclasse.
- **`itens/baus`:** seção "Mudanças da 0.6-alpha" (120 s, baú de elite).
- **Índices de categoria (escritos à mão):** a 0.5 passou a `{PUBLICADO}`, e há linhas novas para a 0.6 (Personagens, Progressão, Itens).
- **`desenvolvimento/testes`:** estado da 0.5 corrigido para PUBLICADO. **Falta a seção da 0.6** (dados abaixo).
- **`desenvolvimento/prompts`:** prompt literal da 0.6.

**Para o ChatGPT:**
- seção da 0.6 em `desenvolvimento/testes`;
- entrada do changelog (o Claude Code deixou uma entrada curta "em revisão");
- depois do merge e do deploy, trocar os `{TESTADO}` da 0.6 por `{PUBLICADO}`. As páginas geradas mudam pelo gerador: `ESTADO_WIKI`, `NOTA_NOVA` e `VERSAO_NOVA` no topo do script.

## Testes (locais, nesta sessão)

| Verificação | Resultado |
|---|---|
| `run_tests.gd` | 199 testes, 5.700 verificações, 0 falhas |
| Suítes novas | `identidade_das_classes` (14 testes: as 12 classes e as 36 subclasses, uma a uma), `builds_e_recompensas` (14) |
| Smoke | sem classe OK; `--classe=mago --bioma=brejo` OK |
| Simulação longa 300 s | sem classe OK; `--classe=druida` OK |
| Equilíbrio sem classe | idêntico ao `main` (dps, partida, chefe) |
| Modo `classes` | cerca de 260 partidas de até 10 min (antes, depois, confirmação e biomas) |
| `gdlint` / `gdformat` | OK |
| Wiki / site / catálogos | OK (136 páginas; 49 arquivos gerados, 0 desatualizados) |
| Playwright (CI) | QA 33 aprovados e 3 pulados; produção 11 aprovados e 1 pulado; três perfis |

## Limitações (para a Wiki não prometer demais)

- **Equilíbrio** medido só com piloto automático e 2 sementes:
  - variação grande;
  - Mago, Assassino e Engenheiro morrem cedo nos biomas difíceis;
  - Druida, Mago, Assassino e Necromante muito acima em dano, por causa das armas de área da 0.5.
- **Orbe fundido** (limite de 400): pode dar dezenas de níveis de uma vez com classe (até 41 numa simulação). Decisão do proprietário pendente.
- **Sem teste em celular físico** nem com pessoas.
- **Sem arte própria** das habilidades.
- **Design `PROPOSTO_NAO_APROVADO`:** mecânicas, especializações, sinergias, essências, baú de elite e números.
