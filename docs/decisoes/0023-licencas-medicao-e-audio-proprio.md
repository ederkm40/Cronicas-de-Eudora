# 0023: Manifesto de licenças, medição de desempenho própria e sistema de áudio próprio com música gerada

| | |
|---|---|
| **Situação** | Aceita (técnica). A música composta é `PENDENTE_DE_APROVACAO` (escuta do proprietário) |
| **Data** | 05/12/2026 |

## Contexto

A 0.11-alpha pediu três fundações antes de mais conteúdo: licenças em ordem, um orçamento de desempenho reproduzível e um sistema de áudio próprio com música adaptativa. As regras: nada de ferramenta externa sem autorização, nada de arquivo de terceiros sem licença verificada, compatível com navegador e celular. Também havia uma prova isolada autorizada, a do godot-debug-menu.

Fatos que pesaram:

- a exportação Web é **sem threads e sem GDExtension**;
- o motor informa as próprias licenças em tempo de execução (`Engine.get_license_text`, `get_copyright_info`, `get_license_info`);
- `AudioStreamWAV.load_from_buffer` converte um WAV em float para 16 bits em C++ (rápido);
- `AudioStreamSynchronized` toca várias faixas em sincronia e muda o volume de cada uma em tempo real;
- o driver de áudio "Dummy" do modo headless também mistura, então dá para medir a música nos testes com `AudioEffectCapture`.

## Decisão

1. **Licenças: `data/licencas.json` é a fonte única.**
   - A tela Licenças lê dali e do próprio motor; assim, a lista corresponde ao executável que roda.
   - `tools/licencas/verificar_dependencias.py` roda localmente e no CI.
   - Mídia sem origem vai para **revisão manual**, nunca é aprovada por suposição.
   - Toda dependência nova passa pelo procedimento de 12 itens do registro de ferramentas.
2. **Desempenho: cena de estresse própria** (`scenes/benchmark.tscn`), fora da build publicada.
   - Ela abre a partida de verdade num cenário pesado e fixo, com sorteio de semente fixa.
   - Mede o tempo de quadro de parede (média, P50, P95, P99, 1% mais lento), as draw calls e as entidades em 3 janelas.
   - Critério de estabilidade: CV ≤ 15%.
   - Roda no CI (Playwright, modo `desempenho`, 3 formatos de tela).
   - A comparação com a linha de base (`tools/desempenho/comparar_desempenho.py`) separa avisos de falhas e nunca reprova por tempo quando a medição é instável ou o ambiente é outro.
3. **godot-debug-menu: descartado** depois da prova isolada.
   - Na Web sem threads a configuração dele nunca roda (CPU e GPU ficam em zero).
   - Não abre por toque.
   - O painel detalhado custa de 7 a 14% de FPS.

   Ver `prototipos/debug_menu/README.md`.
4. **Áudio próprio:**
   - **`AudioBuses`**: barramentos Musica, Efeitos (com Ambiente dentro) e Interface, criados por código. A curva de volume é perceptiva (amplitude = fração²), e "Som" desligado cala o Master.
   - **`GameSettings` v3**: volumes de música, efeitos e interface (0–100%, passos de 10), com migração das versões 1 e 2.
   - **`SoundBank` v2**:
     - categorias;
     - filas de players separadas e fixas (10 para efeitos, 3 para interface, 1 para ambiente);
     - `register()`, `stop()` e `stop_all()`;
     - mesma API de antes.
   - **`MusicSynth`**: gera a música da partitura `data/musica.json` em fatias de tempo, com cache de notas e laço sem corte. A saída é um `AudioStreamSynchronized` com uma faixa por camada.
   - **`MusicDirector`**:
     - nó persistente na raiz, com 2 decks e transição cruzada;
     - camadas por estado, posição guardada por peça e prioridade com trava para vitória e derrota;
     - ducking na pausa e geração aos poucos.
   - **`MusicCues`**: lê a partida (inimigos com histerese, chefe e fase, Fenda, eventos e desafios, fim) e pede o estado.
5. **Música composta para o jogo, tocada por síntese.** Não há arquivo de áudio de terceiros, e a música não depende de uma ferramenta externa.

## Consequências

- **Download:** o jogo continua sem arquivos de áudio. A música custa cerca de 3 s de CPU para gerar (no computador da sessão), espalhados pelo menu (8 ms por quadro) e, se preciso, pela partida (2,5 ms por quadro).
- **Memória:** as peças prontas ocupam cerca de 10 MB em 16 bits.
- **Timbre:** a qualidade depende da síntese. Instrumentos gravados exigiriam arquivos com licença verificada e uma nova decisão.
- **Aprovação:** a aprovação da música é auditiva e do proprietário. Até ela, a composição fica `PENDENTE_DE_APROVACAO`; ajustes de composição só mexem em `data/musica.json`.
- **Linha de base:** a linha de base de desempenho vale para o ambiente do CI (Mesa llvmpipe). Mudanças de ambiente geram avisos, não falhas.
