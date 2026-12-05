# 0.11-alpha: Sistema de áudio

*Documento técnico do Claude Code. Arquitetura do áudio próprio: barramentos, volumes, SoundBank v2 e música adaptativa. A música composta está `PENDENTE_DE_APROVACAO` (escuta do proprietário).*

## Visão geral

```
GameSettings v3 ──► AudioBuses.apply()        (volumes 0–100%, "Som" cala o Master)

Master ─┬─ Musica ◄── MusicDirector (2 decks)  ◄── MusicCues (lê a partida)
        │     reverberação + "duck" da pausa        ▲
        │                                           └── Sala de música (menu)
        ├─ Efeitos ◄── SoundBank (10 players fixos)
        │    └─ Ambiente ◄── SoundBank (1 player, som da região)
        └─ Interface ◄── SoundBank (3 players fixos)

data/musica.json ──► MusicSynth (gera em fatias) ──► AudioStreamSynchronized (1 faixa por camada)
```

Nada disso usa arquivos de áudio nem ferramentas externas: os efeitos e a música são sintetizados pelo próprio jogo.

## Arquivos

| Arquivo | Classe | Papel |
|---|---|---|
| `scripts/audio/audio_buses.gd` | `AudioBuses` | Cria os barramentos (Musica, Efeitos, Ambiente, Interface), aplica os volumes e o "Som" |
| `scripts/sound_bank.gd` | `SoundBank` | Efeitos sonoros por categoria, filas fixas de players, `register()`, `stop()`, `stop_all()` |
| `scripts/audio/music_synth.gd` | `MusicSynth` | Gera uma peça da partitura em fatias de tempo |
| `scripts/audio/music_director.gd` | `MusicDirector` | Estados, camadas, transições, prioridade, retomada, pausa |
| `scripts/audio/music_cues.gd` | `MusicCues` | Escolhe o estado a partir da partida |
| `scripts/ui/music_room_panel.gd` | `MusicRoomPanel` | Sala de música (demonstração no menu) |
| `data/musica.json` | — | Partituras e estados |
| `scripts/game_settings.gd` | `GameSettings` | Versão 3: `volume_musica`, `volume_efeitos`, `volume_interface` |
| `scripts/settings_panel.gd` | `SettingsPanel` | Botões "−", valor em % e "+" |

## Volumes

- Cada volume vai de **0 a 100%**, em passos de 10. Os padrões são: música 60%, efeitos 100% (o mesmo volume de antes) e interface 80%.
- A curva é **perceptiva**: o ganho em amplitude é o quadrado da fração. Assim, 50% fica em cerca de −12 dB, que soa como "metade", e 0% cala o barramento.
- **"Som"** continua sendo o liga/desliga geral. Desligado, cala o Master, música incluída.
- Os volumes são gravados em `user://configuracoes.json` na hora e valem no menu, na pausa e na partida. Um arquivo da versão 1 ou 2 recebe os volumes padrão e mantém o resto.

## SoundBank v2

- **Categorias** (`SoundBank.CATEGORIES`):
  - ataque, magia, impacto, inimigo, chefe;
  - coleta, baú, evolução, evento, interface;
  - vitória, derrota e região.

  `CATEGORY_OF` diz a categoria de cada som.
- **Filas fixas:** 10 players para os efeitos, 3 para a interface e 1 para o ambiente, todos criados no `_ready`. Tocar muito nunca cria player novo: a fila é circular.
- **Sons novos nesta versão:**
  - `magia`;
  - `bau`, ligado à abertura de baú (antes tocava `evolucao`);
  - `derrota`, ligado ao fim da partida sem vitória;
  - `ui_clique`, `ui_voltar` e `ui_confirmar`.
- **API:**
  - `play(som, tom)`, que se mantém como antes;
  - `register(som, stream, categoria, volume_db, intervalo)`;
  - `stop(som)` e `stop_all()`;
  - `category_of(som)`;
  - `player_count()` e `playing_count()`.
- **Mantido:** `LENGTHS`, `VOLUME_DB`, `MIN_GAP`, o intervalo mínimo entre repetições, o cache estático e o som ambiente por região.

## Música

### Partitura (`data/musica.json`)

| Peça | Estados | Tonalidade e andamento | Camadas |
|---|---|---|---|
| Trilha da jornada | exploração, combate, combate intenso | Ré menor dórico, 96 bpm, 16 compassos (40 s) em laço | base (pad + harpa em arpejo), melodia (flauta), combate (tambores + baixo), intenso (ostinato de cordas + coro + tons) |
| Rei sem túmulo | chefe, chefe em fúria | Lá frígio, 128 bpm, 8 compassos (15 s) em laço | base (ostinato grave + pad), ritmo (tambores + baixo), fúria (coro + sinos) |
| Véu entre mundos | evento especial | Ré menor, 72 bpm, 8 compassos (26,7 s) em laço | base (pad, sinos, coro, tom distante) |
| Fanfarra da vitória | vitória | Ré maior, 100 bpm, toca uma vez | base |
| Lamento | derrota | Ré menor, 70 bpm, toca uma vez | base |

As melodias estão escritas nota a nota (`"D5:1.5 E5:0.5 ..."`). Os acompanhamentos saem dos acordes, um por compasso, com os padrões:

- sustentado;
- arpejo;
- baixo;
- ostinato;
- sinos.

Os ritmos usam 16 passos por compasso, com uma variação no 4º compasso de cada frase.

### Síntese (`MusicSynth`)

- **Instrumentos:**
  - tabela de onda com 2 osciladores desafinados, envelope e vibrato: pad, flauta (com sopro), coro, cordas e baixo. O coro realça os harmônicos perto dos formantes da vogal "a";
  - corda dedilhada Karplus-Strong (harpa), com atraso fracionário para afinar;
  - sinos com parciais desafinados;
  - bumbo, caixa, tom e chocalho.
- **Cache:** cada nota diferente é gerada uma vez (`instrumento:nota:duração`) e reaproveitada, também entre peças.
- **Fatias:** `step(µs)` gera e mistura em blocos de 4.096 amostras e devolve o controle quando o orçamento acaba.
- **Laço sem corte:** o final das notas que passa do fim da peça é somado ao começo.
- **Volume:** o ganho final é escolhido para o pico com todas as camadas juntas ficar em 0,8.
- **Saída:** amostras em float → WAV em float → `AudioStreamWAV.load_from_buffer` (16 bits, conversão em C++) → `AudioStreamSynchronized`.
- **Custo medido** (executável de desenvolvimento, computador da sessão): ~3,0 s de CPU para as 5 peças, e cerca de 10 MB de memória com tudo pronto. Por peça:

  | Peça | CPU | Notas |
  |---|---|---|
  | Trilha | 1,17 s | 637 |
  | Chefe | 0,80 s | 228 |
  | Evento | 0,45 s | 80 |
  | Vitória | 0,20 s | 71 |
  | Derrota | 0,35 s | 35 |

### Diretor (`MusicDirector`)

- **Persistente:** fica na raiz da árvore, com o nome `DiretorDeMusica`, criado sob demanda por `MusicDirector.ensure()`. Sobrevive à troca de cena, e as peças prontas ficam num cache estático.
- **Geração:** começa no menu, com 8 ms por quadro; na partida, se ainda faltar algo, usa 2,5 ms por quadro. A trilha é gerada primeiro, e uma peça pedida antes de ficar pronta passa à frente na fila e começa assim que fica pronta.
- **Estados** (com prioridade):

  | Estado | Prioridade |
  |---|---|
  | exploração | 20 |
  | combate | 30 |
  | combate intenso | 40 |
  | evento | 60 |
  | chefe e chefe em fúria | 80 |
  | vitória e derrota | 100 |
- **Mesma peça, outro estado:** só as camadas mudam, cada uma entrando ou saindo em 1,5 s (em amplitude), sem reiniciar.
- **Outra peça:** transição cruzada de 2 s entre os 2 decks. A peça que sai guarda a posição e, ao voltar, continua dali.
- **Vitória e derrota:** a música anterior sai em 0,4 s, a peça toca uma vez e trava. Pedidos com prioridade menor que 100 são ignorados até `release()` (nova partida) ou `stop_music()`.
- **Sem duplicação:** pedir o estado atual não faz nada, e há sempre no máximo 2 decks (fixos).
- **Pausa:** `set_ducked(true)` abaixa a música 10 dB com um `AudioEffectAmplify` no barramento.

### Gatilhos (`MusicCues`)

Lê a partida 4 vezes por segundo, sem alterar nada:

| Situação | Estado |
|---|---|
| Fim da partida | vitória ou derrota |
| Chefe vivo | chefe; da 2ª fase em diante, chefe em fúria |
| Fenda aberta, evento de região ou desafio ativo | evento |
| 110 inimigos ou mais | combate intenso (sai abaixo de 77) |
| 25 inimigos ou mais | combate (sai abaixo de 17) |
| Nenhum dos casos acima | exploração |

Na pausa, a música abaixa.

## Sala de música (demonstração)

**Menu → Sala de música.**

- **Estados:** 8 botões, um por estado. Toque num para ouvir; tocar outro mostra a transição real.
- **Efeitos:** um botão por categoria de efeito sonoro.
- **Situação:** uma linha mostra a geração em andamento, o estado tocando, as camadas ativas e a trava.
- **Volumes e saída:** os volumes ficam em Configurações e valem na hora. Sair da sala para a música.

## Testes

- **`tests/suites/audio.gd`** (13 testes, cerca de 250 verificações):
  - barramentos e curva;
  - migração v2 → v3 e valores inválidos;
  - controles −/+ (gravação, limites, "Som");
  - volumes na partida;
  - categorias e filas fixas, `register()` e `stop_all()`;
  - partituras válidas;
  - síntese (camadas, laço sem salto, sem estouro, peça única);
  - estados e camadas;
  - transição e retomada;
  - prioridade e trava;
  - música medida no barramento (RMS com `AudioEffectCapture`);
  - gatilhos da partida;
  - sala de música.
- **`tests/smoke_test.gd`:** confere que a partida real pede um estado e usa no máximo 2 decks.

## Limitações

- O timbre é sintetizado e não imita instrumentos gravados. A **aprovação é auditiva e do proprietário**.
- No navegador, o áudio só começa depois do primeiro toque (regra dos navegadores).
- A geração custa CPU nos primeiros segundos do menu. No celular ela fica mais lenta, e a música da partida pode começar alguns segundos depois se o jogador tocar em JOGAR na hora.
