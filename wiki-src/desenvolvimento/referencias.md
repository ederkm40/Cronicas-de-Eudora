---
titulo: Referências de inspiração
resumo: Os cinco jogos que orientam o design de Crônicas de Eudora, com links, objetivos e princípios.
ordem: 15
---
Crônicas de Eudora combina:
- combate de hordas;
- RPG de ação;
- roguelite;
- construção profunda de personagem.

Por isso o projeto **não** olha só para jogos de sobrevivência contra hordas. Cinco referências fazem parte da filosofia permanente de desenvolvimento. Toda IA ou pessoa que planejar uma nova etapa de gameplay deve consultá-las antes.

**Nada é copiado.** Das referências saem **princípios, escala e padrões de design**. Nomes, textos, arte, ícones, personagens, mapas e números de balanceamento ficam fora do jogo.

## As cinco referências

| Referência | O que estudamos | Fontes |
|---|---|---|
| **Vampire Survivors** | Como armas, passivas e relíquias criam interações; evoluções e uniões; ritmo contra hordas; relíquias que liberam sistemas; coleções | [Wiki](https://vampire.survivors.wiki/) |
| **Diablo IV** | Identidade de classe com várias builds; o Necromante (guerreiros, magos e golens personalizáveis, essência, cadáveres, sacrifício); itens que mudam habilidades | [d4guides](https://d4guides.gg/en/database), [PureDiablo](https://www.purediablo.com/diablo4/Diablo_4_Wiki), [Necromante](https://d4guides.gg/en/database/classes/necromancer) |
| **Path of Exile** | Modularidade: gemas de suporte, modificadores e itens únicos que quebram regras; lacaios, auras, maldições, totens e armadilhas | [poewiki](https://www.poewiki.net/), [poedb](https://poedb.tw/us/) |
| **Path of Exile 2** | Lacaios persistentes e temporários, companheiros, papéis de lacaio, morte e revive como parte da estratégia | [poe2wiki](https://www.poe2wiki.net/), [poe2db: lacaios](https://poe2db.tw/us/Minions) |
| **Sobreviventes de Eldora** | Referência interna do proprietário: tetos por fonte e globais, travas contra recursão, chefes guiados por dados, economia com crédito único | Materiais internos. Não há Wiki pública, e nenhum endereço deve ser inventado |

## Princípios adotados

1. **Regra antes de número.** Uma boa escolha muda como o jogo funciona, não só "+10%".
2. **Identidade de classe com várias builds.** Nem toda classe vira necromante.
3. **A morte é recurso, com teto.** Inimigos deixam restos; lacaios não deixam restos, para não criar laço infinito.
4. **Papéis legíveis.** Cada lacaio tem papel, alvo e silhueta próprios.
5. **Automático, sem botões extras.** O jogo é feito para jogar com um dedo.
6. **Tetos e travas testados.**
7. **Dados como fonte única.** As páginas de conteúdo desta Wiki são geradas a partir dos dados do jogo.
8. **Escala com qualidade.** Nada de conteúdo fictício só para aumentar contagens.

## Regra de consulta

Antes de planejar uma etapa de gameplay:

1. Leia as referências e o estudo comparativo mais recente.
2. Registre a data, o patch, as fontes, os critérios de contagem, as divergências e as limitações de acesso.
3. Responda às 8 perguntas (o que torna a mecânica interessante, que problema resolve, que decisão oferece, como cria builds, como interage, como se adapta ao ritmo de Eudora, qual seria a versão original, qual o custo e o risco).
4. Classifique as ideias numa matriz de oportunidades.
5. Marque o que for implementado como `PROPOSTO_NAO_APROVADO` até o proprietário aprovar.

Quando uma fonte bloqueia o acesso (por exemplo, proteção contra robôs), a limitação é registrada e outra fonte pública é usada. **O bloqueio não é contornado.**

## Documentos no repositório

- [Referências de inspiração (documento permanente)](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/design/REFERENCIAS_DE_INSPIRACAO.md)
- [Estudo comparativo da 0.9-alpha](https://github.com/ederkm40/Cronicas-de-Eudora/blob/main/docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md): inventários quantitativos, critérios, divergências, matriz de oportunidades e ideias selecionadas. Pesquisa de 04/12/2026; os arquivos chegam à `main` quando o PR da 0.9 for integrado.

## O que a pesquisa de 12/2026 trouxe para o jogo

Na 0.9-alpha {EM_DESENVOLVIMENTO}, só na prévia:
- [[combate/lacaios|lacaios]] com papel, vida e silhueta;
- fragmentos de alma e a Maré de almas;
- restos de inimigos para detonar e reanimar;
- sacrifício;
- regras de lacaio em relíquias e itens;
- inimigos que reagem ao exército;
- o chefe Rei sem túmulo, com um ritual que pode ser quebrado;
- o bioma Necrópole Silente.
