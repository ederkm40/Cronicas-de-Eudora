# 0024: Otimizações exatas, EnemyManager dividido e medição que separa máquina de regressão

| | |
|---|---|
| **Situação** | Aceita (técnica). Não muda mecânica, equilíbrio nem save |
| **Data** | 06/12/2026 |
| **Etapa** | 0.12-alpha (robustez técnica e desempenho) |

## Contexto

A auditoria pós-0.11 (`docs/ferramentas/AUDITORIA_TECNICA_INFRAESTRUTURA.md`) encontrou três problemas:

- a geração da música custava cerca de 3,6 s de CPU, e um passo podia levar 70–116 ms (engasgo visível com orçamento de 2,5 ms);
- `enemy_manager.gd` (937 linhas) e `minion_army.gd` (953 linhas) estavam no limite do que dá para manter;
- o FPS do CI variou de 14,8 a 24,8 entre rodadas idênticas, sem como saber se a diferença era do jogo ou da máquina.

Regras da etapa:

- nada de plugin, dependência ou serviço pago;
- não reduzir inimigos nem efeitos;
- não mudar mecânica nem equilíbrio sem necessidade comprovada.

## Decisão

1. **Só otimizações exatas.** Toda otimização desta etapa precisa dar o mesmo resultado de antes. A prova é feita por dois testes:
   - teste de equivalência (`tests/suites/robustez.gd`);
   - estado final idêntico numa partida de sorteio fixo, medido com o código antigo e o novo.

   O que entrou:
   - **Música (MusicSynth):** a mistura é feita sem desvio por amostra, e o sino usa recorrência. As tabelas de onda, o volume e a conversão para 16 bits são feitos em pedaços. As notas são soltas quando a peça fica pronta. O áudio ficou igual ao da 0.11 dentro de 1 LSB, e o RMS de cada camada é o mesmo.
   - **Estados elementais (EnemyStatus):** cada inimigo tem uma máscara de bits dos estados ativos, e os números das regras ficam em arrays de 64 bits. Assim, quem não tem estado não percorre a lista.
   - **Inimigos:** os atributos de cada tipo ficam em cache (raio, dano de contato, cor, comportamento). A grade de vizinhança passou de um dicionário para um array denso, com volta ao dicionário quando os inimigos estão espalhados demais. Os vizinhos visitados e a ordem da soma são os mesmos.
2. **EnemyManager dividido em três**, sem fragmentar demais:
   - `EnemyManager`: dados, laço do quadro, nascimento, consultas e dano;
   - `EnemyBehaviors`: o comportamento de cada tipo, com o mesmo código, só em outro arquivo;
   - `EnemyGrid`: a grade espacial.

   Os arrays continuam no EnemyManager, porque os testes e os outros sistemas os usam.
3. **`SystemTimings`:** tempo por sistema, desligado no jogo. Desligado, custa a leitura de uma variável por sistema e por quadro. A cena de estresse liga a medição.
4. **Cenários de estresse:** 7 cenários (`scripts/benchmark/stress_scenarios.gd`), com cargas reais e sorteio fixo (`stress_loads.gd`).
   - O cenário "padrao" continua idêntico ao da 0.11, porque ele é a linha de base do CI.
5. **Comparação de desempenho com ambiente:**
   - a medição grava o modelo da CPU, o número de núcleos e uma calibração da CPU (uma carga fixa em GDScript);
   - no Web, o modelo da CPU vem do Node, que roda na mesma máquina do navegador;
   - quando a CPU ou a calibração mudam (±15%), os tempos saem **INCONCLUSIVO**, e nunca FALHA nem MELHORA;
   - o ruído aceito é o maior valor entre 5% e 2·√(CVa² + CVb²).
6. **Não adotados:**
   - QOA ou ADPCM para a música: o QOA reduz a camada de 1,76 para 0,36 MB, mas a codificação é uma chamada única de cerca de 66 ms por camada, e a decodificação ficaria na thread principal no Web sem threads;
   - cache da música em disco (`user://`): no Web, o IDBFS espelha os arquivos na memória;
   - grade nas consultas `nearest` e `indices_in_radius`: a grade fica velha dentro do quadro (mortes trocam índices), e manter o resultado exato custaria mais que o ganho.

## Consequências

- O jogo continua o mesmo, com os mesmos números e o mesmo save.
- Qualquer otimização futura precisa manter os testes de equivalência.
- Comparar tempos entre máquinas diferentes deixa de produzir falsas regressões, mas também não prova melhora: para isso, a medição antes e depois precisa ser feita na mesma máquina.
- Os cenários com lacaios não se repetem bit a bit, porque a formação dos lacaios usa o relógio real (`Time.get_ticks_msec` em `MinionArmy._slot`). Isso já era assim na 0.11 e foi registrado, sem mudar a mecânica.
