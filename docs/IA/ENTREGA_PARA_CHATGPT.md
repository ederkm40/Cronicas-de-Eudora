# Entrega para o ChatGPT

*Pacote de fatos técnicos da entrega 0.11-alpha. **Estado atualizado após integração e publicação pelo PR #38, commit `cd37882`.** Este arquivo preserva os dados técnicos fornecidos pelo Claude Code; os rótulos históricos abaixo descrevem o estado anterior à sincronização documental.*

## Identificação

| | |
|---|---|
| **Etapa** | 0.11-alpha — Fundação técnica: licenças, desempenho e sistema de áudio |
| **Versão oficial atual** | **0.11-alpha — Fundação técnica**, PR #38, commit `cd37882`, jogo e Wiki publicados |
| **Estado da 0.11** | **PUBLICADO**; música `PENDENTE_DE_APROVACAO` (escuta do proprietário); celular físico não validado |
| **Relatório** | `docs/versoes/0.11-alpha/RELATORIO.md` (e `AUDIO.md`, `desempenho/README.md`) |
| **Decisão** | 0023 |
| **Validações pendentes** | música: `PENDENTE_DE_APROVACAO` (escuta do proprietário, obrigatória). Celular físico: não validado; não bloqueia a publicação |

## Páginas da Wiki já atualizadas pelo Claude Code nesta etapa

- Antes da sincronização documental, estas páginas ainda indicavam 0.10 como oficial e 0.11 em desenvolvimento.
- Esta atualização corrige `site.json`, homepage, painel de desenvolvimento, histórico de versões e changelog para a 0.11 publicada (PR #38, commit `cd37882`).
- **Nova:** `desenvolvimento/ferramentas.md` ("Ferramentas avaliadas"): situação de cada ferramenta pesquisada.
- Catálogos gerados: sem mudança.

**Correção de fato que deve ficar em toda a Wiki:** o ProtonScatter **nunca foi utilizado na Necrópole do jogo**. Ele só existiu no protótipo isolado da 0.10 e não foi adotado.

Depois da integração, o ChatGPT pode:

- escrever a entrada do changelog da Wiki (`desenvolvimento/changelog.md`);
- criar uma página "Áudio e música" (fatos abaixo);
- citar as telas novas do menu (Licenças, Sala de música) na página do menu ou das configurações.

## O que muda para o jogador

### Menu inicial: 2 telas novas (8 botões no total)

- **LICENÇAS:**
  - mostra o jogo, a licença do Godot (MIT) e os componentes de terceiros do próprio motor, com os textos completos;
  - o jogo não usa nenhum arquivo de terceiros: imagens, sons, música e modelos são feitos por código.
- **SALA DE MÚSICA** (demonstração do áudio):
  - 8 estados para ouvir: Exploração, Combate, Combate intenso, Chefe, Chefe em fúria, Evento especial, Vitória e Derrota;
  - trocar de estado faz a mesma transição da partida;
  - botão Parar;
  - um efeito sonoro de exemplo por categoria;
  - uma linha mostra o que está tocando.

### Configurações: 3 volumes novos

| Volume | Padrão | Faixa |
|---|---|---|
| Música | 60% | 0–100%, passos de 10% |
| Efeitos | 100% | idem |
| Interface | 80% | idem |

- Botões − e + grandes (bons para toque); os volumes valem na hora e ficam salvos.
- "Som" desligado continua calando tudo.
- Saves antigos recebem os padrões sozinhos; nada se perde.

### Música adaptativa na partida

A música é composta para o jogo e gerada por código (não há arquivos de áudio). Estilo: fantasia sombria.

| Estado | Quando toca |
|---|---|
| Exploração | poucos inimigos |
| Combate | 25 inimigos ou mais |
| Combate intenso | 110 inimigos ou mais |
| Chefe | chefe vivo |
| Chefe em fúria | chefe na 2ª fase ou depois |
| Evento especial | Fenda, evento regional ou desafio |
| Vitória / Derrota | fim da partida (toca uma vez) |

- **Mesma peça, camadas a mais:** Exploração, Combate e Combate intenso são a mesma música; instrumentos entram e saem sem cortar.
- **Peças diferentes:** transição cruzada de 2 s. Ao voltar, a peça continua de onde parou.
- **Pausa:** a música abaixa, sem parar.
- **Peças:**
  - Trilha: ré menor, 96 bpm;
  - Chefe: lá frígio, 128 bpm;
  - Evento: 72 bpm, sinos e coro;
  - Vitória: ré maior;
  - Derrota.
- **Instrumentos sintetizados:** pad, flauta, coro, cordas, baixo, harpa, sinos e percussão.

### Sons

- **13 categorias:** ataque, magia, impacto, inimigo, chefe, coleta, baú, evolução, evento, interface, vitória, derrota e região.
- **Novos:** magia, baú (antes o baú usava o som de evolução), derrota, clique, voltar e confirmar.

## O que muda nos bastidores (página de desenvolvimento)

- **Licenças:**
  - manifesto `data/licencas.json`;
  - verificação automática no CI ("Licenças e dependências");
  - procedimento de 12 itens para qualquer ferramenta nova.
- **Desempenho:**
  - cena de estresse própria: Necromante na Necrópole, horda de 240, chefe e lacaios;
  - medida no CI nos 3 formatos de tela;
  - comparação com uma linha de base: avisos e falhas por draw calls, objetos e tempo de quadro;
  - a cena não vai para o jogo publicado.
- **godot-debug-menu: descartado.** Testado isolado:
  - não funciona na Web sem threads (CPU e GPU ficam em 0);
  - não abre por toque;
  - custa de 7% a 14% de FPS.

## Números da medição (para a página de desenvolvimento, sem prometer desempenho em celular)

Máquina sem placa de vídeo, horda de 240, medições estáveis:

| Onde | Computador | Celular (retrato) | Celular (paisagem) |
|---|---|---|---|
| Executável de desenvolvimento | 28,8 FPS, 99 draw calls | 45,5 FPS | 41,8 FPS |
| Navegador (Chrome, software) | 24,1 FPS | 14,8 FPS | 14,7 FPS |

## Testes registrados

- 322 testes, 8.007 verificações, 0 falhas.
- Smoke e simulação longa OK.
- Licenças, comparador, Wiki e site OK.
- O resultado do CI e a prévia ficam no relatório e no PR.

## Ferramentas (decisões do proprietário, para a página "Ferramentas avaliadas")

| Situação | Ferramentas |
|---|---|
| Avaliação futura | Dialogue Manager, LimboAI |
| Pesquisa futura | Dialogic 2, Gaea, Beehave, State Charts, QuestSystem, Questify, Resonate |
| Prova isolada quando houver missões com NPC | Dialogue & Quest System |
| Descartadas | Gloot, Terrain3D, Phantom Camera (definitivamente), inkgd, Spatial Gardener, Inventory System, gdUnit4, GUT, godot-debug-menu (depois da prova) |
| Pesquisa permanente | Asset Library |
