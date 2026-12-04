# Estudo visual e auditoria (0.10-alpha)

*Relatório técnico do Claude Code. Estado: **AUDITORIA CONCLUÍDA**. A identidade visual e a ordem de evolução abaixo são `PROPOSTO_NAO_APROVADO`: o proprietário decide.*

## Como a auditoria foi feita

- **No jogo de verdade, não só no código.** A ferramenta `tests/captura_telas.gd` abre o jogo com a placa de vídeo emulada da nuvem (Mesa llvmpipe, OpenGL 3), monta a cena pedida e salva a imagem. Ela foi ampliada nesta etapa:
  - escolhe classe, bioma e tamanho da horda;
  - mistura os inimigos de cada bioma com 3 elites;
  - monta o exército de lacaios do Necromante;
  - fecha os baús que caem durante a espera.
- **107 capturas reais** (3 rodadas: estado da 0.9, depois com inimigos de bioma e elites, depois com a decoração) em três perfis: computador 1366×768, celular retrato 412×915 e celular paisagem 915×412. A seleção otimizada está em `capturas/`.
  - Menus: início, personagens (livre e bloqueado), missões, equipamento, coleção, loja e configurações.
  - Partida: combate com 140 inimigos e muitos efeitos, nível, baú, pausa, build, evento regional e resultados.
  - Os 6 biomas, com seus inimigos e chefes.
  - Necrópole com 20 lacaios contra 220 inimigos, e o Rei sem túmulo no meio dos lacaios.
- **Mais 10 capturas da prova de conceito** dos dois protótipos, no Chromium.
- **Limite:** é renderização por software. Cores e formas são fiéis, mas o desempenho não é o de um aparelho. **Nenhum aparelho físico foi usado.**

## Estado real de cada sistema visual

| Sistema | Como é feito | Estado |
|---|---|---|
| Jogador | Cápsula + caixa (`player.gd`), cor do cosmético | Funcional, **prototípico** |
| Inimigos (36 tipos) | 9 formas primitivas (cápsula, prisma, caixa, monte, esfera, cilindro, quadrúpede, espectral, escudo), um MultiMesh por tipo, cor por instância | Funcional e rápido; **identidade fraca** (muitos se diferenciam só pela cor) |
| Elites | Mesmo corpo, 30% maior, cor do modificador | Funcional; pouco destaque |
| Chefes (6) | Cone grande, cor própria, coroa girando e, agora, halo no chão | Funcional; **prototípico** (mesma silhueta nos 6) |
| Lacaios | MultiMesh por tipo (cápsula, esfera, caixa, cilindro), tom esverdeado | Legíveis como exército; prototípicos |
| Armas e projéteis | Primitivas e MultiMesh (`orbit_blades`, `aura_weapon`, `ground_effects`) | Funcionais; os efeitos de chão (anéis, discos, faixas) são **o que mais comunica** |
| Elementos | Cor do efeito + números | Funcional; fogo e sangue se confundem (laranja/vermelho) |
| Orbes de XP | Hexágono ciano | Funcional; **viram ruído** em massa |
| Baús | Caixa colorida por raridade | Funcional; prototípico |
| Chão | Shader de grade que segue o jogador, 2 cores por bioma | Funcional; repetitivo |
| Obstáculos | Uma malha por obstáculo (rocha, lápide, disco de perigo, altar) | Funcional |
| Decoração do chão | **Nova:** `BiomeDecor`, MultiMesh por peça | Funcional (0.10) |
| Luz e neblina | Por bioma (`biomas.json` "ambiente") | Funcional |
| Interface | Controles do Godot com tema próprio; ícones de arma são **siglas de texto** (CB, OG, CT...) | Funcional, legível; sem arte |
| Áudio | 22 efeitos e 4 ambientes sintetizados em código; sem música | Funcional (ver [AUDIO.md](AUDIO.md)) |

**Inventário de arquivos de arte:** o jogo **não tem nenhuma** imagem, modelo ou som em arquivo. Tudo é gerado em código (formas primitivas do Godot, `SurfaceTool`, shaders e síntese de som). Os únicos PNG do repositório são de documentação. Dois shaders existem: a grade do chão (`main.gd`) e a aura (`aura_weapon.gd`).

## As referências, olhando só a apresentação

As cinco referências do projeto são Vampire Survivors, Diablo IV, Path of Exile, Path of Exile 2 e Sobreviventes de Eldora (ver `docs/design/REFERENCIAS_DE_INSPIRACAO.md` e o estudo comparativo da 0.9). Desta vez, o olhar foi só para a apresentação.

Nenhuma arte, nome, personagem, mapa ou som foi copiado. Esta etapa não buscou capturas novas dessas obras; os princípios vêm do estudo da 0.9 e do conhecimento geral dos gêneros.

- **Leitura do perigo em primeiro lugar.** Nos jogos de horda, o que fere o jogador tem forma e cor reservadas. O fundo é escuro e pouco saturado, e o resto (cenário, coleta, aliados) é mais apagado. *Para nós:* o chão já é escuro; o que falta é **reservar cores** (vermelho = inimigo, ciano = coleta) e apagar o cenário.
- **Chefe com silhueta e marca próprias.** Os chefes se distinguem da horda pela forma e por uma marca no chão ou barra fixa. *Para nós:* a barra existe; faltava a marca no chão (feito) e falta silhueta própria por chefe.
- **Identidade do bioma no chão, não só na luz.** As regiões mudam o desenho do chão e espalham pequenos objetos (vegetação, ossos, cristais), sem atrapalhar o combate. *Para nós:* feito em parte com a decoração do chão.
- **Efeitos com hierarquia.** Os efeitos do jogador são transparentes e somem rápido; os ataques inimigos têm aviso antes (anel, linha) e cor própria. *Para nós:* os avisos de chefe já existem e funcionam; os efeitos do jogador em massa ainda competem com os avisos.
- **Interface econômica no celular.** Barra de vida, nível e tempo pequenos; avisos curtos que somem. *Para nós:* a caixa de avisos de 3 a 4 linhas ocupa até 1/5 da tela em retrato.

## As 7 perguntas

**1. O que ainda parece protótipo?**
- os chefes: um cone grande igual nos 6;
- o jogador (cápsula);
- os baús (caixas);
- os ícones das armas (siglas);
- a tela inicial (só texto e botões);
- os inimigos que só mudam de cor (há 7 com a forma "cápsula" e 7 com "caixa").

**2. Que efeitos são simples ou difíceis de ler?**
- os orbes de XP ciano em massa parecem confete e escondem inimigos pequenos (`auditoria_necropole_exercito_computador.jpg`);
- os números de dano empilhados sobre o chefe ficam ilegíveis;
- os anéis amarelos e laranja de armas do jogador se confundem com os avisos de ataque do chefe;
- o fogo (laranja) e o sangue (vermelho) usam tons parecidos.

**3. Que biomas são parecidos demais?**
- **Antes:** Planície e Brejo eram dois verdes quase iguais (`biomas_antes.jpg`).
- **Depois desta etapa:** a Planície tem capim, flores amarelas e pedrinhas; o Brejo, juncos e cogumelos (`biomas_depois_decoracao.jpg`).
- Santuário e Necrópole continuam próximos (roxo escuro e cinza escuro); a decoração ajuda (runas × cruzes, ossos e velas), mas o chão deles ainda é parecido.

**4. Que inimigos, chefes, armas e lacaios precisam de identidade mais forte?**
- **Chefes primeiro.** O Rei sem túmulo é verde, como os inimigos-cone da Necrópole, e some no meio deles (`auditoria_necropole_chefe_computador.jpg`).
- **Depois as cápsulas e caixas**, que são metade dos inimigos.
- **Lacaios:** legíveis como grupo; os tipos se distinguem pouco entre si.
- **Armas:** as que deixam marca no chão (aura, chuva de fogo) já têm identidade; projéteis pequenos não.

**5. Onde a tela tem elementos demais?**
- **Combate com exército** (lacaios, orbes, anéis, números e horda).
- **Celular retrato:**
  - a caixa de avisos ocupa de 3 a 4 linhas;
  - a fileira de siglas das armas mais a barra da Fenda somam 3 faixas no topo.
- **Telas de nível, pausa e resultado:** os avisos da partida aparecem **através** do fundo escurecido e se sobrepõem aos títulos. Exemplo: "Nível 3!" sobre "Sinergia: Prisma elemental" (`auditoria_telas_partida_retrato.jpg`).

**6. Onde há problemas de escala, contraste ou profundidade?**
- **Contraste:** o chão da Necrópole é quase preto, e as lápides cinzas e inimigos escuros perdem contraste.
- **Escala:** os números de dano têm o mesmo tamanho para 5 ou 500 de dano.
- **Profundidade:** não há sombra (desligada para desempenho). Uma "mancha" escura sob cada ator já existe para o jogador (`blob_shadow.gd`), mas não para inimigos e lacaios.

**7. Que melhorias dão muito valor sem pesar no desempenho?**
- decoração do chão por bioma (feita: 2 a 4 draw calls);
- halo do chefe (feito: 1 draw call);
- silhueta própria por chefe (malha composta, 1 draw call);
- avisos da partida escondidos atrás dos painéis;
- orbes de XP menores e mais apagados quando há muitos;
- números de dano com tamanho por faixa;
- ícones de arma desenhados em código (formas simples por elemento) no lugar das siglas.

## Matriz de prioridades

Impacto visual e esforço de 1 (baixo) a 3 (alto); risco técnico e impacto no desempenho de 0 (nenhum) a 3.

| Melhoria | Impacto visual | Esforço | Risco técnico | Desempenho | Situação |
|---|---|---|---|---|---|
| Decoração do chão por bioma (`BiomeDecor`) | 3 | 1 | 0 | +2–4 draw calls | **feito nesta etapa** |
| Halo no chão sob o chefe | 2 | 1 | 0 | +1 draw call | **feito nesta etapa** |
| Avisos da partida não vazarem por cima dos painéis | 2 | 1 | 0 | 0 | proposto (próxima etapa) |
| Silhueta própria para cada chefe (malhas compostas) | 3 | 2 | 0 | 0 (troca a malha) | proposto |
| Orbes de XP mais discretos em massa (tamanho e brilho pela quantidade) | 2 | 1 | 0 | 0 | proposto |
| Números de dano: tamanho por faixa e agrupar acertos | 2 | 2 | 1 | ↓ (menos rótulos) | proposto |
| Ícones de arma desenhados em código (no lugar das siglas) | 2 | 2 | 0 | 0 | proposto |
| Paleta reservada (inimigo = vermelho; coleta = ciano; aliado = verde-osso; aviso = magenta) e separar fogo × sangue | 3 | 2 | 1 (mexe em muitos dados) | 0 | proposto, **precisa de aprovação** |
| Silhuetas novas para inimigos que só mudam de cor | 2 | 3 | 1 | 0 | depois |
| Variação do chão no shader (manchas e trilhas por bioma) | 2 | 2 | 1 | ~0 | depois |
| Mancha de sombra sob inimigos (no MultiMesh) | 1 | 2 | 1 | +1 draw call por tipo | depois |
| Modelos 3D externos (CC0) para jogador, baús e chefes | 3 | 3 | 2 (tamanho do download, estilo misto) | ↑ memória e download | **só com aprovação** |
| Música (ver AUDIO.md) | 3 | 2 | 1 | ~0 | proposto, precisa de aprovação |

Regra mantida: nada que funciona foi trocado só por estética. A decoração e o halo **acrescentam**; obstáculos, inimigos e efeitos continuam como estavam.

## Inventário: o que fica em código e o que pode ganhar arquivo de arte

| Elemento | Hoje | Recomendação |
|---|---|---|
| Inimigos em massa, lacaios, projéteis, orbes | Formas primitivas em MultiMesh | **Ficam em código.** É o que garante centenas na tela no celular; melhorar com malhas compostas, não com modelos pesados. |
| Efeitos de chão, avisos e auras | Discos, anéis, faixas e shader | **Ficam em código.** Melhorar com cor e transparência. |
| Decoração do chão | Peças compostas em MultiMesh | Ficam em código. |
| Chefes | Cone | Malha composta em código agora; modelo externo só se aprovado. |
| Jogador e personagens | Cápsula | Malha composta por classe (manto, chapéu, escudo); modelo externo só se aprovado. |
| Baús, relíquias, equipamento (no mundo) | Caixa | Malhas compostas por raridade. |
| Ícones (armas, passivas, relíquias, equipamento) | Siglas de texto | Ícones desenhados em código (`Control._draw` ou `SVG` próprio); arquivo externo CC0 opcional. |
| Tela inicial e menus | Texto | Um fundo desenhado em código (silhueta de Eudora); arte externa só se aprovada. |
| Partículas | Quase não usa | `GPUParticles3D` funciona no Compatibility; usar com parcimônia (custo no celular a medir). |

**Fontes livres de arte, se o proprietário aprovar arquivos externos:**
- **Kenney** (kenney.nl) e **Quaternius** (quaternius.com) publicam pacotes sob **CC0**.
- **OpenGameArt** tem licenças misturadas: só pacotes CC0 ou MIT, item por item.

Regra: antes de usar, **copiar o arquivo de licença de cada pacote para o repositório** e registrar a fonte. Nesta etapa **nenhum arquivo externo foi adicionado**.

## Proposta de identidade visual (para aprovação)

"**Ecos sobre a penumbra**": fundo escuro e pouco saturado; tudo que importa tem cor e forma reservadas.

- **Personagens e classes:** cada classe tem uma silhueta, não só uma cor. Exemplos:
  - mago: chapéu pontudo;
  - guerreiro: escudo;
  - necromante: capuz e um orbe verde-osso.

  As subclasses mudam um detalhe (cor do orbe, uma peça a mais). O cosmético continua mudando a cor do manto.
- **Elementos:** uma cor e uma forma de efeito por elemento.
  - fogo: laranja, partículas que sobem;
  - gelo: azul-claro, cacos;
  - raio: amarelo, linhas;
  - veneno: verde-ácido, bolhas;
  - sombra: violeta, fumaça;
  - sangue: **vinho escuro**, gotas, para separar do fogo;
  - arcano: magenta, anéis;
  - físico: branco, cortes.
- **Inimigos:** sempre em tons quentes e saturados. Elites ganham uma borda de cor do modificador e uma forma no topo (coroa, espinho, olho).
- **Chefes:** silhueta única e grande (o dobro da horda) e halo no chão. A cor do halo pode seguir a do chefe, se aprovado; hoje é magenta para todos. A coroa marca a fase.
- **Biomas:** chão com 2 cores, decoração própria e luz própria (feito); cada um com um "objeto-assinatura" grande e raro:
  - Planície: menir;
  - Brejo: árvore torta;
  - Picos: pilar de gelo;
  - Caldeira: chaminé;
  - Santuário: arco;
  - Necrópole: mausoléu.
- **Baús, relíquias e equipamento:** a forma diz o tipo (baú, relicário, bolsa) e a cor diz a raridade: comum cinza, incomum verde, raro azul, épico roxo, lendário dourado. Essa escala já existe no texto; falta levar para o mundo.
- **Interface:** manter o tema atual (legível e testado nos 3 perfis). Trocar as siglas por ícones e nunca deixar aviso por trás de painel.

## Ordem de evolução proposta

1. **0.10 (esta etapa):** decoração por bioma e halo do chefe. Feito e testado.
2. **Próxima etapa curta de legibilidade:**
   - avisos atrás dos painéis;
   - orbes discretos em massa;
   - números de dano por faixa;
   - silhueta própria dos 6 chefes.

   Nada disso precisa de arquivo externo.
3. **Identidade:**
   - paleta reservada e fogo × sangue;
   - ícones das armas;
   - silhueta por classe.

   Precisa da aprovação da paleta.
4. **Opcional:** arte externa CC0 (modelos e ícones) e música, com aprovação, medindo download e memória no celular.

## Riscos e o que não foi verificado

- O custo de desempenho foi medido em CPU (llvmpipe), não num celular. A decoração soma poucas draw calls; a medição definitiva fica para um aparelho real.
- A captura mostra um quadro. A legibilidade em movimento (por exemplo, se a decoração "pisca" ao trocar de bloco) foi conferida só pelo código: a troca refaz as peças de uma vez quando o jogador cruza a borda de 16 m, e as peças fora da tela não mudam de lugar.
