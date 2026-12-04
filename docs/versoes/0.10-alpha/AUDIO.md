# Godot Sound Manager: prova de conceito (0.10-alpha)

*Relatório técnico do Claude Code. Estado: **EXPERIMENTO CONCLUÍDO** — recomendação **não migrar agora**; adotar ideias, não o addon. Decisão do proprietário: `PENDENTE_DE_APROVACAO`.*

## Em uma frase

O Sound Manager funciona na Web e oferece coisas que o jogo não tem: música com transição, volumes separados e parar um som específico. Mas **falhou na troca de música com os nossos sons gerados por código**, porque reconhece cada faixa pelo caminho do arquivo, e um som gerado por código não tem arquivo. Além disso, ele cria players sem limite numa rajada. O jogo continua com o `SoundBank`. A recomendação é acrescentar ao nosso sistema, quando chegar a hora, as três ideias boas: barramentos, volumes e música com transição.

## Fonte e licença

| | |
|---|---|
| Projeto | Godot Sound Manager, de Nathan Hoad |
| Repositório | https://github.com/nathanhoad/godot_sound_manager |
| Versão testada | 2.6.2, commit `1c041582db806a0d0edad77111d1fb7a009346ef` (29/03/2026); declara Godot 4.6+ |
| Licença | MIT (`addons/sound_manager/LICENSE`): permite uso comercial, pede manter o aviso |
| Tamanho | 68 KB, 525 linhas de GDScript, mais um `SoundManager.cs` (versão C#, removida no protótipo porque o Godot .NET não exporta para a Web) |

O addon não está no repositório. `prototipos/sound_manager/preparar.sh`:

- baixa o commit fixo;
- apaga o arquivo C#;
- copia o `scripts/sound_bank.gd` atual do jogo, para a comparação usar exatamente os mesmos sons.

## Como o áudio do jogo funciona hoje (o "motor atual")

`scripts/sound_bank.gd` (`SoundBank`):

- **Sons:** 22 efeitos **sintetizados em código** ao abrir o jogo (ondas curtas guardadas como `AudioStreamWAV`). Não há nenhum arquivo de áudio.
- **Vozes:** 10 em anel. O 11º som rouba a voz mais antiga, então o número de players nunca cresce.
- **Repetição:** intervalo mínimo por som, para uma horda morrendo não virar ruído.
- **Ambiente:** um som de região em laço (4 s), com um player próprio.
- **Configuração:** só "Som" liga/desliga. Não há música, barramentos nem volume por categoria.
- **Na Web:** o áudio só começa depois do primeiro toque ou clique.

## O que foi montado

`prototipos/sound_manager/` é um projeto Godot separado, fora do `.pck` do jogo. Ele toca **o mesmo roteiro** com dois "motores":

- **`sm`:** o Sound Manager, com os barramentos Music, SFX e UI, além de um barramento Ambiente criado pelo protótipo;
- **`atual`:** o `SoundBank` do jogo, mais uma `MusicaNativa` de 60 linhas (dois players e um Tween fazendo a transição). É a alternativa sem addon.

Duas faixas de música de 8 s em laço são **sintetizadas no próprio protótipo** (`musica.gd`): uma calma (Lá menor, Fá, Dó, Sol em arpejo lento) e uma de combate (pulso grave a 150 bpm). As notas e o ritmo são próprios, sem relação com músicas de outros jogos.

O roteiro cobre os 8 itens pedidos:

| # | Item | Como o roteiro testa |
|---|---|---|
| 1 | Música ambiente | Som ambiente da Necrópole + faixa calma |
| 2 | Sons de interface | "nivel" pelo canal de interface |
| 3 | Sons de combate | 120 pedidos em 1 s (golpe, abate, orbe, dano) com tom variado |
| 4 | Sons de habilidade | explosão, fenda, mão da cripta e sino juntos |
| 5 | Efeitos simultâneos | Contagem de players tocando ao mesmo tempo (itens 3 e 4) |
| 6 | Transição entre faixas | Troca calma → combate em 2 s; mede o volume das duas no meio e no fim |
| 7 | Volumes independentes | Música 0,3, efeitos 0,6, interface 1,0; lê os barramentos |
| 8 | Tocar e parar | Toca "fase" (0,9 s) e tenta pará-lo depois de 0,1 s |
| + | Acúmulo | 5 rajadas de 60 sons; conta quantos players sobram depois de cada uma |

A tela também tem botões para cada item e três controles deslizantes de volume (Música, Efeitos, Interface), para ouvir à mão.

## Resultados

Números brutos: `medicoes/som_computador.json` e `medicoes/som_web.json`.

**Computador:** Godot 4.7.2 na nuvem. A máquina **não tem placa de som**, então o Godot usou o driver "Dummy", que mistura o áudio sem tocar. Contagens e tempos valem; **latência e qualidade do som não foram medidas**.

**Web:** Chromium, nos 3 perfis (computador 1366×768, retrato 412×915, paisagem 915×412), **sem nenhum erro no console**. Os valores abaixo são do perfil computador; os outros dois ficaram no mesmo padrão.

| Medição | Sound Manager | Sound Manager + caminho falso nas faixas | Atual (SoundBank + MusicaNativa) |
|---|---|---|---|
| Players ao abrir | 19 (pools 8+8+1+2) | 19 | 10 (+1 do ambiente) |
| Pico de players na rajada de 120 sons | 32 (computador) / 22 (Web) | 31 / 23 | **11** |
| Pico tocando ao mesmo tempo | 22 / 12 | — / 13 | 6 |
| Habilidades (4 longos + o que ainda soava) | 7–10 tocando | 7–10 | 6–7 (o anel corta os mais antigos) |
| Players depois de cada uma das 5 rajadas | 19, 19, 19, 19, 19 | 19 × 5 | 11 × 5 |
| **Transição de música no meio (dB)** | **[0,0]: uma faixa só** | [−20,6; −2,5] | [−40,2; −39,8] |
| **Faixa tocando no fim** | **"calma" (não trocou)** | "combate" e "calma" (−19 dB, ainda saindo) | "combate" |
| Volumes (dB): Música / Efeitos / Interface | −10,5 / −4,4 / 0,0 | igual | igual (via `AudioServer`, o jogo não tem os barramentos) |
| Parar um som específico | **sim** (antes 1, depois 0) | sim | **não existe função** |
| Custo por pedido de som (Web) | 55–71 µs | 56–67 µs | 169–238 µs |
| Custo por pedido de som (computador) | 40 µs | 41 µs | 17 µs |
| Memória extra no roteiro (computador) | +0,11 MB | — | +0,19 MB |

Como ler o custo por pedido: o Sound Manager adia o `play()` para o fim do quadro (`call_deferred`), então o custo dele aparece depois e **não entra na medição**. O `SoundBank` chama o `play()` na hora. Na prática, o custo dos dois é parecido; os números não provam que um é mais rápido.

### Os problemas encontrados no Sound Manager

1. **A troca de música não funciona com sons gerados em código** (defeito confirmado nos 3 perfis Web e no computador). A função `play_music()` procura se a faixa já está tocando comparando `resource_path`. Toda faixa gerada em código tem esse caminho vazio, então a faixa nova parece "a mesma" que já toca: ele só reajusta o volume da antiga e nunca começa a nova.

   A prova: dando um caminho falso a cada faixa (`take_over_path`), a transição funcionou (coluna do meio). É um contorno possível, mas é uma dependência num detalhe interno do addon.
2. **Players sem teto numa rajada.** Quando todos estão ocupados, `increase_pool()` cria mais um. Com 120 pedidos em 1 s, chegou a 32 players. Depois eles voltam a 19, então **não há vazamento** (o acúmulo ficou estável nas 5 rajadas). Mas, numa horda grande, o celular misturaria dezenas de sons ao mesmo tempo. O `SoundBank` limita a 10 de propósito.
3. **Sem intervalo mínimo por som.** O addon não tem o "não repetir o mesmo som em menos de X s" que o `SoundBank` usa para hordas. Teríamos de manter isso por fora.
4. **A saída de uma faixa dura o dobro da transição** (`stop(crossfade_duration * 2)`): no fim da transição de 2 s, a faixa antiga ainda estava a −19 dB. É uma escolha de projeto do autor, não um erro; só é diferente do esperado.

### O que ele faz bem

- Barramentos e volumes por categoria (música, efeitos, interface), com funções prontas (`set_music_volume` e outras).
- Música com transição suave e histórico de faixas (para arquivos de áudio comuns, que têm caminho).
- Parar um som específico (`stop_sound`), pausar e retomar música.
- Código curto e legível, em GDScript puro: não tem thread, C++ nem GDExtension.

## Regra de autoplay do navegador

Os navegadores só deixam a página tocar som depois de um gesto do usuário (toque, clique ou tecla). Resultados:

- **O jogo e o protótipo já respeitam isso:**
  - no jogo, o `SoundBank` só começa depois do primeiro toque;
  - no protótipo, a bateria automática **esperou o toque**. O teste confirmou "bateria: esperando" antes do clique, e ela rodou depois.
- **Não foi possível reproduzir o bloqueio no Chromium automatizado.** Mesmo com `--autoplay-policy=user-gesture-required`, e tirando o argumento padrão do Playwright que libera o som (`--autoplay-policy=no-user-gesture-required`), o `AudioContext` já começou em `running` antes de qualquer toque, com janela e sem janela. Um navegador comum, num celular, começa em `suspended`. Esse teste fica **pendente para um aparelho real** (ver abaixo).

## Android

**Não testado.** A sessão não tem aparelho Android nem emulador Android. O protótipo exporta para a Web sem threads, como o jogo, e abriria no navegador do celular. A versão C# do addon não serviria para a Web de qualquer forma. O comportamento de latência, mistura e autoplay num celular real fica `PENDENTE_DE_TESTE_EM_APARELHO`.

## Comparação objetiva

| Critério | Sound Manager | SoundBank atual |
|---|---|---|
| Funciona na Web sem threads | sim | sim |
| Sons gerados em código | efeitos sim; **música não** (sem contorno) | sim |
| Teto de vozes | não (cresce sob carga) | sim (10) |
| Intervalo mínimo por som | não | sim |
| Música com transição | sim (com arquivo) | não existe (a `MusicaNativa` do protótipo faz em 60 linhas) |
| Volumes por categoria | sim | não (só liga/desliga) |
| Parar um som específico | sim | não |
| Vazamento ou acúmulo de players | não (volta a 19) | não (fixo em 10–11) |
| Facilidade de integração | autoload + trocar cada `sounds.play()`; manter o intervalo mínimo por fora | já integrado |

## Recomendação

1. **Não migrar o áudio do jogo para o Sound Manager agora.** O defeito com música gerada em código e a falta de teto de vozes pesam mais que as vantagens. O jogo não tem arquivos de música; se tiver um dia, reavaliar.
2. **Quando o jogo ganhar música e volumes** (pedido futuro, a aprovar), fazer dentro do próprio `SoundBank`:
   - barramentos Música, Efeitos, Interface e Ambiente, como o protótipo criou;
   - três controles de volume nas Configurações (o save já guarda configurações);
   - música com a `MusicaNativa` do protótipo (dois players e transição);
   - uma função `stop(sound)`.

   Estimativa: 1 etapa pequena, sem dependência nova.
3. Nada disso foi aplicado ao jogo nesta etapa, como o pedido mandava: "não migre todo o áudio".

## Arquivos

- `prototipos/sound_manager/project.godot` e `export_presets.cfg`: projeto separado (Web sem threads, sem o `.cs`).
- `prototipos/sound_manager/preparar.sh`: baixa o addon no commit fixo e copia o `SoundBank` do jogo.
- `prototipos/sound_manager/demo.gd`: os dois motores, o roteiro de 8 itens, as medições, os botões e os volumes.
- `prototipos/sound_manager/musica.gd`: as duas faixas sintetizadas.
- `prototipos/sound_manager/musica_nativa.gd`: a alternativa de música sem addon.
- Capturas: `capturas/som_web_computador.jpg` e `capturas/som_web_retrato.jpg`.
