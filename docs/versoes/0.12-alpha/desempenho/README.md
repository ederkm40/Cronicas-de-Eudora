# 0.12-alpha: medições de desempenho

Todas as medições daqui foram feitas na sessão do Claude Code:

- máquina virtual de 4 núcleos (Intel Xeon @ 2,10 GHz), **sem placa de vídeo**;
- renderização por software (Mesa llvmpipe, `opengl3`, xvfb);
- executável de desenvolvimento (build "debug") do Godot 4.7.2.

**Estes números não são FPS de celular nem de computador de jogador.** Servem para comparar uma versão com outra na mesma máquina. **Celular físico não foi validado.**

## Arquivos

| Arquivo ou pasta | O que é |
|---|---|
| `cenarios_antes/` | os 7 cenários medidos com o código **sem** as otimizações dos inimigos (estados, caches, grade). Já tem a música otimizada e a instrumentação, para que a mesma cena pudesse ser medida |
| `cenarios_depois/` | os mesmos 7 cenários com o código da 0.12 |
| `musica_ab.txt` | geração da música, 0.11 contra 0.12, 5 rodadas intercaladas |
| `ab_intercalado.md` | A/B intercalado sem tela (antes, depois, antes, depois…), 5 repetições por cenário: a comparação que vale (ver abaixo) |

Para refazer as medições:

```bash
GODOT=<godot> bash tools/desempenho/medir_cenarios.sh <pasta> 1366x768
```

```bash
python3 tools/desempenho/resumir_cenarios.py <pasta> --antes <outra_pasta>
```

## A máquina varia sozinha: por que comparar em sequência não basta

A cena de estresse agora mede uma **calibração da CPU**: uma carga fixa de GDScript, sempre igual (`BenchmarkStats.calibrate`), onde vale o melhor tempo de 5 tentativas.

Nas 14 rodadas desta sessão, na mesma máquina e com o mesmo código, a calibração foi de **5,91 a 9,92 ms**. A mesma conta ficou até **1,68 vez** mais lenta de uma rodada para outra. É a mesma razão vista no CI na auditoria pós-0.11 (14,8 a 24,8 FPS = 1,68×).

Conclusões:

- **A variação do CI vem da máquina, não do jogo.** Os runners compartilhados mudam de velocidade, e às vezes mudam de modelo de CPU.
- Comparar uma medição de "antes" com outra de "depois" feita mais tarde mede, em boa parte, a máquina. Na rodada em sequência desta sessão, sistemas que **não mudaram** (desenho dos inimigos, mundo) saíram 10% a 16% "mais lentos" no "depois", porque a máquina estava mais lenta (calibração 6,5–9,7 ms contra 5,9–9,9 ms).
- Por isso:
  - o comparador marca **INCONCLUSIVO** quando a CPU ou a calibração mudam mais de 15%;
  - a comparação que vale aqui é a **intercalada** (`ab_intercalado.md`).

## Cenários (rodada em sequência, 1366×768, `cenarios_depois/`)

Tempos em ms. Todas as medições foram estáveis (CV ≤ 15%).

| Cenário | FPS médio | FPS mín. | FPS 1% | P50 | P95 | P99 | Inimigos | Lacaios | Entidades | Projéteis | Efeitos | Draw calls | Nós criados/removidos | CV |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1. Normal | 37,6 | 20,7 | 25,8 | 26,6 | 32,3 | 35,7 | 80 | 0 | 85 | 0 | 2 | 56 | 64/64 | 2,5% |
| 2. Carga elevada | 25,4 | 14,4 | 17,4 | 39,4 | 47,2 | 52,3 | 180 | 0 | 308 | 18 | 22 | 85 | 150/121 | 1,8% |
| 3. Extremo | 16,1 | 9,3 | 10,3 | 61,3 | 79,5 | 89,4 | 294 | 36 | 852 | 42 | 76 | 110 | 227/178 | 4,2% |
| 4. Combate prolongado (90 s) | 25,3 | 12,0 | 16,8 | 39,5 | 48,8 | 54,6 | 180 | 4 | 404 | 17 | 25 | 92 | 464/423 | 3,7% |
| 5. Recuperação (fase de carga) | 16,5 | 9,5 | 10,8 | 59,3 | 79,0 | 87,2 | 296 | 36 | 773 | 42 | 64 | 86 | 40/40 | 0,8% |
| 6. Lacaios e inimigos | 20,3 | 11,3 | 13,2 | 48,1 | 65,5 | 73,3 | 298 | 36 | 592 | 0 | 15 | 87 | 56/40 | 3,7% |
| 7. Efeitos, projéteis e reações | 20,9 | 13,0 | 14,1 | 48,0 | 60,5 | 66,8 | 196 | 0 | 744 | 75 | 79 | 86 | 56/40 | 1,4% |

- **Memória:** pico de 96,4 MB (estática do motor) em todos os cenários, antes e depois.
- **Combate prolongado:** sem piora ao longo das 6 janelas e sem acúmulo de nós. Nesse cenário os criados e os removidos diferem só pelo que estava vivo no fim (baús, poças, efeitos).

### Onde vai o tempo (ms por quadro, média, `SystemTimings`)

| Cenário | Inimigos | Lacaios | Habilidades | Mundo | Resto |
|---|---|---|---|---|---|
| Normal | 1,26 | — | 0,06 | 0,24 | < 0,1 cada |
| Carga elevada | 3,41 | — | 0,52 | 0,31 | < 0,2 cada |
| Extremo | 8,06 | 4,37 | 0,27 | 0,31 | < 0,2 cada |
| Lacaios e inimigos | 6,08 | 5,51 | 0,25 | 0,27 | < 0,2 cada |
| Efeitos e reações | 3,66 | — | 1,14 | 0,28 | < 0,25 cada |

Os scripts do jogo somam de 2 a 14 ms de um quadro de 26 a 61 ms. **A maior parte do quadro, nesta máquina, é a renderização por software (llvmpipe)**, que nenhuma otimização de GDScript alcança. Num aparelho com GPU, a parte dos scripts pesa proporcionalmente mais.

### Recuperação

| | Antes | Depois |
|---|---|---|
| Inimigos mortos de uma vez | 263 | 257 |
| CPU da matança (um quadro) | 12,3 ms | 21,4 ms |
| Pior quadro depois | 52,9 ms | 78,9 ms |
| Quadro P50 calmo → depois | 21,2 → 25,6 ms (1,21×) | 24,6 → 30,7 ms (1,25×) |
| Volta ao normal (mediana ≤ 1,25 × calmo) | 1,72 s | 8,61 s |
| Sobras | +18 nós, +59 objetos | +19 nós, +62 objetos |

**Cuidado ao ler "volta ao normal":** depois da matança, a cena não fica igual à calma, porque sobram lacaios temporários (+18, duram 20 s) e orbes. O quadro estabiliza em 1,21–1,25 × o calmo, bem em cima do limite de 1,25. Por isso o tempo de volta oscila muito (1,7 s contra 8,6 s) com diferenças pequenas de máquina. As duas rodadas também tiveram calibração diferente (5,95 contra 9,24 ms). O número que se repete é o seguinte:

- não sobra nada além do esperado (os lacaios temporários e seus nós);
- nada vaza: +18/+19 nós são os lacaios;
- o quadro volta a cerca de 1,2 × o calmo.

## A/B intercalado (a comparação que vale)

Ver `ab_intercalado.md`.

## Música (0.11 contra 0.12, 5 rodadas intercaladas, `musica_ab.txt`)

| | 0.11 | 0.12 |
|---|---|---|
| CPU total para gerar as 5 peças (mediana) | 4.401 ms | 3.105 ms (−29%) |
| Memória que sobra depois de gerar | 38,5 MB | 11,5 MB |
| Pico de memória | 39,2 MB | 24,7 MB |
| Maior passo com orçamento de 2,5 ms (mediana) | 76,5 ms (70–116) | 7,1 ms (5,3–19,2) |

O áudio gerado é igual ao da 0.11 dentro de 1 LSB (16 bits), e o RMS de cada camada é o mesmo (teste `test_musica_igual_a_011`). **A música continua `PENDENTE_DE_APROVACAO`:** nenhuma escuta foi feita nem substituída por medição.
