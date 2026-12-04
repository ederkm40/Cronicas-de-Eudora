# Referências de inspiração

*Documento permanente de design, criado na 0.9-alpha a pedido do proprietário. Vale para **todas** as etapas de gameplay, não só para a necromancia.*

Crônicas de Eudora não é só um "Survivors-like". O jogo combina:
- combate contra hordas;
- RPG de ação (ARPG);
- roguelite;
- construção profunda de personagem, com itens, equipamentos, habilidades e sinergias;
- progressão entre partidas.

As cinco referências abaixo fazem parte da **filosofia de desenvolvimento** do projeto. Servem para entender **princípios, escala e padrões de design**. O conteúdo delas não é copiado.

A pesquisa quantitativa mais recente está em [`docs/versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md`](../versoes/0.9-alpha/ESTUDO_COMPARATIVO_REFERENCIAS.md). Ela foi feita em 04/12/2026 e cobre inventários, critérios de contagem, divergências, matriz de oportunidades e ideias selecionadas.

## Regra permanente de consulta

**Antes de planejar uma etapa nova de gameplay, toda IA (Claude Code, ChatGPT ou outra) e toda pessoa que assumir o projeto deve:**

1. Ler este documento e o estudo comparativo mais recente.
2. Consultar as fontes das referências ligadas aos sistemas da etapa (as páginas indicadas abaixo).
3. Registrar no estudo da etapa:
   - a data e o patch consultados;
   - os números com URL e critério de contagem;
   - as divergências entre fontes;
   - as limitações de acesso.
4. Responder às **8 perguntas** para cada mecânica candidata:
   1. O que torna essa mecânica interessante?
   2. Qual problema de gameplay ela resolve?
   3. Que decisão ela oferece ao jogador?
   4. Como cria variedade de builds?
   5. Como pode interagir com sistemas já existentes?
   6. Como poderia ser adaptada ao ritmo de Crônicas de Eudora?
   7. Qual seria uma versão original dessa mecânica?
   8. Qual seria seu custo de implementação e risco de balanceamento?
5. Classificar as ideias numa **matriz de oportunidades** pelos critérios:
   - impacto;
   - originalidade;
   - reuso de sistemas;
   - viabilidade técnica;
   - risco de balanceamento;
   - prioridade.

   Escolher só o que melhora o jogo de verdade.
6. Marcar tudo o que virar jogo como `PROPOSTO_NAO_APROVADO` no [Documento Mestre](DOCUMENTO_MESTRE_SISTEMAS.md) até o proprietário aprovar.

Se uma fonte bloquear o acesso (login, proteção contra robôs, página montada só por JavaScript), **registre a limitação e use outra fonte pública**. Não tente contornar o bloqueio.

## Cuidados com direitos autorais

- **Nunca copie** nomes, descrições, textos, arte, ícones, sons, personagens, mapas, histórias ou interface das referências.
- Descreva os efeitos **com palavras próprias**. Nomes próprios das referências só aparecem em documentos de pesquisa, para identificar a origem de um dado, e nunca no jogo, nos dados (`data/*.json`) ou na Wiki de conteúdo.
- **Não reproduza números de balanceamento** das referências. Os valores de Eudora saem dos próprios testes e simulações (`tests/balance_simulation.gd`).
- Assets do jogo continuam só **CC0** ou criados no próprio projeto (formas e sons gerados em código). Nada de assets das referências, nem dos materiais internos de Eldora.
- Nenhum serviço ou API paga.

## As cinco referências

### 1. Vampire Survivors

- **Wiki:** https://vampire.survivors.wiki/
- **Páginas principais:**
  - Personagens: https://vampire.survivors.wiki/w/Character
  - Armas: https://vampire.survivors.wiki/w/Weapon
  - Evoluções: https://vampire.survivors.wiki/w/Evolution
  - Passivos: https://vampire.survivors.wiki/w/Passive_items
  - Relíquias: https://vampire.survivors.wiki/w/Relics
  - Arcanas: https://vampire.survivors.wiki/w/Arcana
  - Inimigos: https://vampire.survivors.wiki/w/Enemy
  - Estágios: https://vampire.survivors.wiki/w/Stages
  - Coleção: https://vampire.survivors.wiki/w/Collection
- **Acesso:** a API MediaWiki pública (`/api.php`) funcionou em 12/2026 e permite contar tabelas e categorias com `revid`.
- **Categorias importantes:**
  - ritmo da partida e sobrevivência contra hordas;
  - armas e comportamentos;
  - evoluções e uniões;
  - passivas;
  - relíquias que liberam sistemas;
  - arcanas que mudam regras;
  - inimigos, chefes e estágios;
  - coleção e desbloqueios.
- **Objetivo para Eudora:** como armas, passivas e relíquias **criam interações**, e como uma escolha transforma o funcionamento de outra. Aplicar às combinações durante a partida, às evoluções, às coleções e às descobertas.

### 2. Diablo IV

- **Fontes:**
  - Wiki comunitária: https://www.purediablo.com/diablo4/Diablo_4_Wiki
  - Base de dados: https://d4guides.gg/en/database
  - Necromante: https://d4guides.gg/en/database/classes/necromancer
  - Habilidades do Necromante: https://www.purediablo.com/diablo4/Necromancer_Skills
  - Habilidades de cadáver: https://www.purediablo.com/diablo4/Necromancer_Corpse_Skills (desatualizada em 12/2026)
  - Site oficial: https://diablo4.blizzard.com/pt-br (montado por JavaScript, sem texto legível por ferramenta)
- **Categorias importantes:**
  - identidade de classe;
  - árvores e especializações;
  - passivas e modificadores;
  - itens únicos e poderes lendários (aspectos);
  - afixos e temperagem;
  - especialização de invocações (Livro dos Mortos);
  - recursos de classe;
  - cadáveres, essência, sangue, osso e sombra;
  - elites e chefes.
- **Objetivo para Eudora:** preservar a **identidade de classe** com builds variadas. No Necromante, estudar:
  - a personalização de guerreiros, magos e golens;
  - o uso de essência e cadáveres;
  - o sacrifício de unidades;
  - os itens que mudam a regra de uma habilidade.

### 3. Path of Exile

- **Fontes:**
  - Wiki: https://www.poewiki.net/
  - Gemas: https://www.poewiki.net/wiki/List_of_skill_gems
  - Únicos: https://www.poewiki.net/wiki/Unique_item
  - Lacaios: https://www.poewiki.net/wiki/Minion
  - Mecânicas: https://www.poewiki.net/wiki/Category:Game_mechanics
- **Acesso:** em 12/2026, a wiki respondeu 403 (proteção contra robôs) para ferramentas automáticas. A base pública **https://poedb.tw/us/** foi usada como fonte complementar.
- **Categorias importantes:**
  - gemas ativas e de suporte;
  - modificadores que mudam habilidades;
  - lacaios e espectros;
  - auras e maldições;
  - totens e armadilhas;
  - únicos que habilitam builds;
  - afixos;
  - joias e passivas;
  - conversões de dano.
- **Objetivo para Eudora:** **modularidade**. Uma habilidade deve poder ganhar características inesperadas quando combinada com outros sistemas.

### 4. Path of Exile 2

- **Fontes:**
  - Wiki: https://www.poe2wiki.net/
  - Visão geral: https://www.poe2wiki.net/wiki/Path_of_Exile_2_Wiki
  - Lacaios: https://www.poe2wiki.net/wiki/Minion
  - Habilidades: https://www.poe2wiki.net/wiki/Skill
  - Suportes: https://www.poe2wiki.net/wiki/Support_skill_gem
  - Únicos: https://www.poe2wiki.net/wiki/Unique_item
  - Base complementar: https://poe2db.tw/us/Minions
- **Acesso:** em 12/2026, a wiki respondeu 403 para ferramentas automáticas. O **poe2db** funcionou.
- **Categorias importantes:**
  - suportes e meta-gemas;
  - invocações persistentes e temporárias;
  - companheiros;
  - arquétipos de lacaio;
  - reserva de recurso;
  - interação entre lacaios;
  - ressurreição;
  - efeitos de morte;
  - especializações.
- **Objetivo para Eudora:** diferenciar lacaios, companheiros, invocações persistentes e temporárias. Tratar a **morte, a duração e os efeitos** de uma unidade como parte da estratégia.

### 5. Sobreviventes de Eldora

- **Referência interna** do proprietário. **Não existe endereço público de Wiki, e nenhum deve ser inventado.**
- **Fonte:** só os materiais internos que o proprietário fornecer (na 0.9, uma cópia do código e da documentação da versão 0.8, lida sem executar nada).
- **Não misture** o nome, o universo, os arquivos, os assets ou a identidade de Eldora com Eudora.
- **Não substitua** essa referência por outro jogo.
- Se os materiais não estiverem acessíveis, registre a limitação e siga com o resto.
- **Objetivo para Eudora:** resgatar princípios já testados pelo proprietário:
  - tetos por fonte e teto global;
  - travas contra recursão ("o eco nunca ecoa");
  - chefes guiados por dados, com proteção contra travamento;
  - economia com crédito único por partida;
  - eventos que não punem quem falha;
  - números num lugar só.

## Princípios de design adotados

Estes princípios saíram das referências e já orientam o código:

1. **Regra antes de número.** Uma escolha boa muda **como** o jogo funciona, não só "+10%". Na 0.9, as invocações ganharam **regras** (efeito `lacaios`) em relíquias, únicos, sinergias e subclasses.
2. **Identidade de classe com várias builds.** As 12 classes e 36 subclasses têm afinidades diferentes. Nem toda classe vira necromante, e um teste confere isso (`tests/suites/matriz_de_classes.gd`).
3. **A morte é recurso, com teto.** Inimigos derrotados deixam restos, mas **lacaios nunca deixam restos**: nenhum laço infinito.
4. **Papéis legíveis.** Cada lacaio tem papel, alvo preferido e silhueta. O que dá para ler na tela pequena vale mais que a quantidade.
5. **Automático, sem botões extras.** Comandos, gatilhos e reanimações acontecem sozinhos ou pela esquiva. O jogo é feito para o celular.
6. **Tetos e travas testados.** Toda fonte de entidades ou de gatilhos tem limite e um teste de limite.
7. **Dados como fonte única.** Números em `data/*.json`; descrições da Wiki geradas a partir deles (`tools/catalogo/gerar_catalogos.py`).
8. **Escala com qualidade.** As referências têm centenas de itens. Eudora cresce com conteúdo **conectado e testado**, nunca com entradas fictícias para aumentar contagens.

## Relação com os sistemas de Eudora

| Sistema de Eudora | Referências que mais o informam |
|---|---|
| Armas, evoluções e comportamentos | Vampire Survivors (evoluções e uniões), Path of Exile (modularidade) |
| Classes, subclasses e mecânicas de classe | Diablo IV (identidade), Path of Exile e Path of Exile 2 (ascendências) |
| Lacaios, fragmentos de alma e restos | Diablo IV (Necromante), Path of Exile 2 (lacaios e revive), Eldora (tetos) |
| Relíquias, sinergias e essências | Vampire Survivors (relíquias e arcanas), Eldora (relíquias com travas) |
| Equipamento persistente, afixos, conjuntos e únicos | Diablo IV (afixos e aspectos), Path of Exile (únicos que quebram regra) |
| Inimigos, elites e chefes | Eldora (traços combináveis, chefe em dados), Diablo IV (elites) |
| Biomas, eventos regionais e missões | Vampire Survivors (estágios), Eldora (eventos sem punição) |
| Progressão, conquistas e economia | Vampire Survivors (coleção), Eldora (economia com crédito único) |

## Histórico

- **0.9-alpha (12/2026):** documento criado; primeira pesquisa quantitativa das cinco referências.
