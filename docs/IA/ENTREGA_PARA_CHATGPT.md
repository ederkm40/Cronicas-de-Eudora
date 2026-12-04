# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code. Serve para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md` **depois da integração**. Não é um artigo: são dados. Os pacotes anteriores estão no histórico do git e nos relatórios em `docs/versoes/`. O pacote da 0.7-alpha é o deste arquivo no commit `a7b4913`.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.8-alpha: seleção corrigida, menu no celular, regiões e chefes em fases |
| **Versão oficial** | 0.7-alpha (`main` `a7b4913`). **Nada da 0.8 é PUBLICADO até o merge e o deploy.** O `wiki-src/site.json` continua com `versao_oficial` 0.7-alpha por isso |
| **Branch** | `claude/bold-clarke-aixtws`, a partir do `main` `a7b4913` |
| **Pull Request / prévia** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/28 · https://ederkm40.github.io/Cronicas-de-Eudora/previews/pr-28/ (Wiki candidata: `/previews/pr-28/wiki/`) |
| **Relatório** | `docs/versoes/0.8-alpha/RELATORIO.md` |
| **Decisão** | 0020 |
| **Design** | Tudo de jogabilidade novo é `PROPOSTO_NAO_APROVADO` |

## O que mudou no jogo

### Correções no menu (vale para todos)

1. **Personagens:** o cartão de resumo no alto (ou à esquerda, em tela larga) mostra o que está escolhido ou sendo visto:
   - nome, classe e estado;
   - vida inicial e velocidade (os números reais da partida, com Loja, equipamento e maldições);
   - atributos, recurso e habilidade da classe, passiva e subclasses.

   Antes, ficava parado em "Personagem padrão" e, no jogo publicado, mostrava "Vida: 0" e "Velocidade: 0,0 m/s".
2. **Classe bloqueada:** tocar mostra o preço em Ecos e o botão "Desbloquear (N Ecos)". Antes, o toque comprava na hora.
3. **Missões:** o resumo mostra:
   - objetivo;
   - progresso ("Concluída N vezes" ou "Ainda não concluída");
   - condições: bioma, dificuldade, chefe do bioma às 10:00, aviso se a escolha atual não serve à missão, maldições;
   - recompensa.

   "Vencer a Lenda" fica bloqueada até liberar a dificuldade Lenda. "Vencer no Santuário" fica bloqueada até liberar o bioma.
4. **Estados com símbolo, não só cor:**

   | Estado | Símbolo |
   |---|---|
   | escolhido | ✔ |
   | disponível | (nenhum) |
   | concluída | ★ |
   | bloqueado | × |

5. **A escolha se mantém** ao trocar de tela e chega à partida.
6. **Celular em pé:** texto do menu cerca de 14% maior. **Deitado e no computador:** Personagens e Missões em duas colunas.
7. **Coleção:** cada relíquia regional diz a região e se já sai em todos os baús ou só no baú da região.

### Regiões (só nas partidas com classe, como o Brejo)

| Região | Evento | Objetivo | Perigo | Recompensa |
|---|---|---|---|---|
| Picos Gélidos | Cristais de geada | 5 cristais em 22 s | Estalactite (aviso de 1,3 s): 10 de dano e 45% mais lento por 1,5 s | baú regional com **Coração de geada** |
| Caldeira de Cinzas | Núcleos de cinza | 4 núcleos em 24 s | Gêiser de magma (aviso de 1,2 s): 9 de dano e queimadura de 4/s por 3 s | baú regional com **Brasa eterna** |

- **Coração de geada:** −5% de dano recebido; a esquiva solta uma nova de gelo (recarga 3 s).
- **Brasa eterna:** +8% de dano de fogo; ao abater, 15% de chance de uma explosão de fogo (14 de dano, raio 2,2 m).
- **Regras iguais às do Brejo:**
  - Ecos na primeira conclusão do evento;
  - a relíquia sai só no baú da região até vencer o chefe de lá, e depois em todos os baús.
- **Ambiente:** luz, neblina e som ambiente próprios (gerados por código).
- **Total de relíquias:** 20.

### Chefes

- **Sentinela do Eco** (Planície): igual à 0.7, com 2 fases.
- **Chefes regionais** (Brejo, Picos, Caldeira, Santuário): 3ª fase com 25% da vida, chamada "desespero".
  - Avisos mais curtos.
  - 4 reforços.
  - Ataque novo **Onda de choque**: aviso de 1,2 s (disco no chão, chefe brilhando). Depois, um anel que se espalha até 12 m e causa 24 de dano uma vez. A esquiva atravessa.
  - Mensagem "entra em desespero! Cuidado com a onda de choque." e barra "· desespero".

### Baú do desafio (só com classe)

- Aos 4:00, e depois a cada 3:00, aparece um baú selado e vermelho a 9 m. É opcional: some em 45 s.
- Encostar chama 3 elites. Derrotar os 3 em 25 s dá um **baú épico**; senão, um **comum**.
- HUD: "Baú do desafio: elites 1/3 · 18 s".
- Não aparece durante o chefe final.

### Save

Continua na **versão 3**. Conclusões por missão contam a partir da 0.8. Saves antigos abrem sem mudança.

## Wiki (o Claude Code atualizou só o que é gerado dos dados)

**Páginas regeneradas** por `tools/catalogo/gerar_catalogos.py`:
- `wiki-src/mapas/biomas.md`;
- `itens/reliquias.md`;
- `chefes/chefes-por-bioma.md`;
- `docs/design/catalogos/40-expansao-dados.md`.

Os itens novos estão marcados "(implementado e testado, 0.8-alpha, só na prévia)". **Depois do merge e do deploy,** trocar essa marca e atualizar `site.json`.

**Para o ChatGPT revisar depois da integração:**
- páginas de menu, personagens e missões (resumo, estados, bloqueio e compra pelo botão);
- eventos da partida (Baú do desafio);
- chefes (3ª fase, Onda de choque);
- biomas (Picos e Caldeira);
- relíquias;
- testes e problemas conhecidos.

## Testes (locais, nesta sessão)

- **Suítes:** 261 testes, 7.340 verificações, 0 falhas, 0 pulados.
- **Suítes novas:**
  - `selecao`: 11 testes;
  - `telas_menu`: 6 testes, 7 telas × 7 resoluções;
  - `regioes_e_desafios`: 14 testes.
- **Smoke:** OK sem classe e com Mago/Brejo, Guerreiro/Picos e Arqueiro/Caldeira (eventos concluídos e Baú do desafio vencido).
- **Equilíbrio sem classe:** igual ao da 0.7.
- **Wiki e site:** 14 e 7 testes OK. **Catálogos:** 0 desatualizados.
- **Playwright** (`selecao.spec.js` novo): só no CI. Resultado no relatório.

## Limitações (para a Wiki não prometer demais)

- Sem teste em celular físico nem com pessoas.
- Sons e ambientes novos não foram ouvidos por pessoa.
- Sem arte própria (formas simples que brilham).
- Planície e Santuário sem evento regional.
- Equilíbrio dos eventos novos, da 3ª fase e do Baú do desafio não medido com muitas partidas.
- Todo o design novo é `PROPOSTO_NAO_APROVADO`.
