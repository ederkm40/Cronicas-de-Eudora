# 0022: Decoração do cenário com recursos próprios; addons avaliados em protótipos isolados

| | |
|---|---|
| **Situação** | Aceita (técnica). A identidade visual proposta e a adoção futura de música, arte externa ou addons são `PROPOSTO_NAO_APROVADO` |
| **Data** | 04/12/2026 |

## Contexto

A 0.10-alpha pediu provas de conceito de duas ferramentas MIT: o **ProtonScatter** (espalhar cenário) e o **Godot Sound Manager** (áudio). O pedido dizia para não torná-las dependências do jogo sem provar que servem e para não reescrever o jogo em volta delas.

Dois problemas práticos:
- o CI passa `gdlint` e `gdformat --check` em **todo** `.gd` alterado, e um addon de terceiros não segue o nosso estilo;
- o jogo exporta para a Web **sem threads e sem GDExtension**.

## Decisão

1. **Protótipos ficam em `prototipos/<nome>/`, como projetos Godot separados.**
   - `prototipos/` tem `.gdignore`: nada entra no `.pck` do jogo, nos testes ou nos catálogos.
   - O addon **não é versionado**: um `preparar.sh` baixa um commit fixo (registrado no script) e o `.gitignore` exclui `addons/`.
   - O código próprio do protótipo segue o nosso estilo (passa no `gdlint` e no `gdformat`).
   - Cada protótipo tem uma bateria automática (`--auto` no computador, `?auto=1` na Web) que publica medições em JSON. O Playwright lê essas medições no navegador.
2. **ProtonScatter: não adotado no jogo.**
   - Na Web, só funciona com a opção de depuração `dbg_disable_thread`; com a thread, a geração nunca termina.
   - Com a configuração padrão, multiplica as draw calls (151–170 contra 25).
   - Gera de 3 a 9 vezes mais devagar.
   - Foi feito para o editor, e o nosso cenário é gerado na partida.

   Ver `docs/versoes/0.10-alpha/PROTONSCATTER.md`.
3. **Adotada a alternativa própria: `BiomeDecor`** (`scripts/run/biome_decor.gd`).
   - Peças pequenas sem colisão, feitas em código.
   - **Um MultiMesh por tipo de peça**, refeito só quando o jogador muda de bloco de 16 m.
   - Semente própria por bloco (`hash([semente, x, z, camada])`): o mesmo lugar sempre tem as mesmas peças e o gerador aleatório global não é tocado. Assim, hordas e ofertas não mudam.
   - Dados em `data/biomas.json` ("decoracao": peça, por_bloco, cor, brilho), com teto de 40 por peça e por bloco. O `ContentValidator` recusa peça desconhecida ou excesso.
   - Sem classe, na Planície (a arena original), não há decoração, como já não havia obstáculos.
4. **Sound Manager: não adotado agora.**
   - A troca de música falha com sons gerados em código: o addon compara `resource_path`, que é vazio nesses sons.
   - Os players crescem sem teto numa rajada.
   - Não há intervalo mínimo por som.

   As ideias boas (barramentos, volumes por categoria, música com transição e `stop`) ficam como proposta para o próprio `SoundBank`. A `MusicaNativa` do protótipo mostra a transição em 60 linhas. Ver `docs/versoes/0.10-alpha/AUDIO.md`.
5. **Halo do chefe** em `BossController`: anel no chão sob o chefe, uma draw call. Não pulsa com "Efeitos reduzidos".

## Consequências

- **Custo da decoração:** 2 a 4 draw calls a mais (uma por tipo de peça do bioma) e cerca de 250 a 290 peças em volta do jogador.
- **Equilíbrio:** a partida sem classe continua idêntica, porque a decoração não usa o sorteio global e não existe na arena original. As simulações de equilíbrio estão no relatório.
- **Peça nova:** entra em `BiomeDecor.PIECES` e `piece_mesh()`, com um teste na suíte `ambiente_visual`.
- **Avaliar outro addon:** repetir o padrão `prototipos/<nome>/` com `preparar.sh` num commit fixo, bateria automática e relatório com o veredito.
- **Dialogic 2 e LimboAI:** não instalados. Há observações de compatibilidade em `PROTONSCATTER.md`: a exportação Web não aceita GDExtension.
