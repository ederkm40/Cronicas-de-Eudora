# Entrega para o ChatGPT

*Pacote de fatos técnicos da última entrega do Claude Code, para revisar a Wiki (`wiki-src/`) e o `docs/CHANGELOG.md`. Não é um artigo: são dados. Os pacotes anteriores (0.4-alpha, manutenção pós-0.4, menu Parte 1) estão no histórico do git e nos relatórios em `docs/versoes/`.*

## Atualização: publicação oficial da 0.5-alpha (PR #16)

| | |
|---|---|
| **Situação** | PRs #15 e #16 integrados; jogo publicado no commit `efe8893`. O site da Wiki respondeu HTTP 200, mas parte do conteúdo ainda estava desatualizada; a sincronização integral está proposta no [PR #20](https://github.com/ederkm40/Cronicas-de-Eudora/pull/20). |
| **Execução** | https://github.com/ederkm40/Cronicas-de-Eudora/actions/runs/47162265724 |
| **PRs** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/15 · https://github.com/ederkm40/Cronicas-de-Eudora/pull/16 |

**Validação final:** 171 testes, 5.435 verificações, 0 falhas; smoke sem classe 10/10; 12 classes × 5 biomas 60/60; simulação de 5 minutos; testes da Wiki/site e Playwright em computador e perfis mobile emulados. A publicação oficial foi verificada no commit `efe8893`.

**Correções:** partidas sem classe preservam a arena e o equilíbrio originais; baús aparecem apenas em partidas com classe; mortes em cadeia não quebram os laços de combate; smoke resolve escolhas pendentes e confirma que a partida retoma.

**Limitações:** equilíbrio provisório. Monge no Santuário mata pouco; Druida, Necromante e Engenheiro podem morrer cedo nos Picos e na Caldeira. Sem testes com pessoas ou celulares físicos. As novas mecânicas continuam `PROPOSTO_NAO_APROVADO` até aprovação do proprietário.

## Identificação

| | |
|---|---|
| **Etapa** | 0.5-alpha: expansão integrada (classes, arsenal de dados, elementos, saque, equipamento, mundo e progressão permanente) |
| **Versão oficial do jogo** | publicada em `efe8893` após PRs #15 e #16 |
| **PRs** | https://github.com/ederkm40/Cronicas-de-Eudora/pull/15 · https://github.com/ederkm40/Cronicas-de-Eudora/pull/16 |
| **Atualização editorial inicial** | PR #17, commit de merge `5b3a5c1` |
| **Relatório** | `docs/versoes/0.5-alpha-expansao/RELATORIO.md` |
| **Decisões** | 0015, 0016, 0017 |

## Situação da Wiki em 03/12/2026

O PR #17 atualizou a página inicial, o changelog editorial e o histórico de versões. A publicação foi concluída depois: a capa pública passou a mostrar 0.5-alpha, mas a auditoria em `gh-pages` encontrou páginas internas desatualizadas. Personagens ainda dizia que existia um único personagem e que a expansão estava em prévia; Armas ainda descrevia três armas e a expansão em prévia; Versões continuava declarando 0.4-alpha; os rodapés de categorias apontavam para 0.3. O README foi atualizado e integrado pelo PR #18 (merge `52ecb6e`; CI #47170548185 aprovado).

A correção documental desta etapa sincroniza:
- `wiki-src/site.json` e o texto global da versão oficial;
- `tools/catalogo/gerar_catalogos.py` e as 45 páginas geradas, para estado {PUBLICADO};
- páginas de categoria e painel de desenvolvimento;
- documentos de continuidade/estado para que futuras IAs não reintroduzam a situação anterior.

O status PUBLICADO descreve disponibilidade na versão oficial. Não altera o status de design: as mecânicas novas seguem `PROPOSTO_NAO_APROVADO` até decisão do proprietário.

## O que o Claude Code já fez na Wiki

O conteúdo detalhado da expansão é gerado de `data/*.json` por `tools/catalogo/gerar_catalogos.py`. As páginas geradas não devem ser editadas à mão; os dados ou o gerador são a fonte. O CI verifica os catálogos com `--verificar`.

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
