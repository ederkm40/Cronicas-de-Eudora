---
titulo: Desempenho
resumo: Medições de desempenho (0.4-alpha e 0.12-alpha) e limites do que elas demonstram.
ordem: 70
---
O jogo foi projetado para suportar hordas de até **300 inimigos** de todos os tipos, além de orbes, projéteis e efeitos. O chefe é contado separadamente em algumas medições.

## 0.12-alpha: robustez técnica (publicada)

Situação: **PUBLICADO** pelo PR #42, commit `f4ac721`; workflow pós-merge #47719043483 concluído com sucesso. Os números são da máquina de desenvolvimento, sem placa de vídeo e com renderização por software. **Não são FPS de celular.**

- **Sete cenários de estresse** reproduzíveis, com sorteio fixo:
  - normal;
  - carga elevada;
  - extremo (300 inimigos, chefe e 36 lacaios);
  - combate prolongado;
  - recuperação;
  - lacaios contra inimigos;
  - efeitos, projéteis e reações.

  Cada um mede o FPS médio e mínimo, o P95, o P99, a memória, as entidades, os projéteis, os efeitos, os nós criados e removidos e o tempo de cada sistema.
- **Otimizações que não mudam nenhum resultado** (provado por testes de equivalência e por partidas de sorteio fixo idênticas bit a bit), medidas antes e depois de forma intercalada:

  | Sistema | Variação |
  |---|---|
  | Inimigos | −15% a −28% de tempo |
  | Desenho dos inimigos | −30% a −35% |
  | Habilidades | −53% |
  | Dano sofrido pelos lacaios | −65% |
  | Lacaios no total (2ª rodada) | −18% a −20% |
- **Música:** a geração custa 29% menos CPU, e o maior passo caiu de ~76 ms para ~7 ms, o que acaba com o engasgo. Sobram 27 MB a menos na memória. O som é o mesmo.
- **Medição mais honesta:** a mesma máquina chegou a ficar 1,68 vez mais lenta de uma rodada para outra. A comparação agora registra a CPU e uma calibração, e marca **inconclusivo** quando o ambiente muda.

**Linha de base do CI:** a referência 0.12 foi gerada em `linha_de_base_proposta.json`, mas não foi adotada. O CI continua usando a linha de base 0.11 até decisão explícita do proprietário.

Detalhes: `docs/versoes/0.12-alpha/desempenho/README.md`.

## Medições registradas na 0.4-alpha

Os números abaixo são tempo de CPU por quadro em simulações sem renderização. Não representam FPS de celular.

| Cenário | Média | p95 | p99 | Pior quadro |
|---|---:|---:|---:|---:|
| 0.3, 600 s, piloto padrão | 1,48 ms | 3,33 ms | 3,81 ms | 13,1 ms |
| 0.4, 600 s, piloto padrão | 1,64–1,83 ms | 3,71–4,12 ms | 5,05–5,17 ms | 54 ms* |
| 0.4, 720 s, invulnerável, armas máximas e chefe | 3,29 ms | 5,42 ms | 6,03 ms | 59 ms* |

\* O pior quadro é o primeiro, durante a geração dos 12 sons (aproximadamente 55 ms). Os sons ficam em cache e não são sintetizados novamente a cada partida.

Em relação à 0.3, o custo médio por quadro subiu aproximadamente **10% a 20%**, e o p99 cerca de **33%**. O aumento foi associado aos estados por inimigo, ao recálculo do escudo e às cores por instância.

Na simulação de 720 s, o cenário chegou a 301 inimigos contando o chefe, 400 orbes e 21 projéteis inimigos. A árvore manteve 187 nós, sem crescimento entre reinícios; a memória aumentou cerca de 13,8 MB no teste.

## Como o projeto reduz custo

- Inimigos, projéteis, orbes, lâminas e efeitos repetidos usam arrays e MultiMesh.
- A colisão utiliza uma grade espacial.
- A Aura causa dano por pulso, não a cada quadro.
- O reinício recria a cena e os sistemas da partida.
- Os sons gerados são armazenados em cache entre partidas.

## No celular

Os testes Pixel 7 são emulação em Chromium de computador. **Ainda não há medição em aparelho físico.** O rodapé do jogo exibe o contador de FPS e o número de inimigos; esses dados precisam ser observados com a horda cheia em dispositivos reais.

Relatórios e contexto: [[desenvolvimento/relatorios]].
