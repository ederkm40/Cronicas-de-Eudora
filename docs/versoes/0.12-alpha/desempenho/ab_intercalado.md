# A/B intercalado (0.12-alpha)

Sessão do Claude Code, sem tela (`--headless`), build de desenvolvimento, VM de 4 núcleos. Cada linha é a **mediana** de N rodadas, alternando antes e depois na mesma máquina. Cada rodada: 3 s de aquecimento e 2 janelas de 8 s. Tempos em ms por quadro (`sistemas_ms`, média da janela).

O quadro inteiro sem tela tem piso de ~6,9 ms (o ritmo do motor), então `quadro_ms_medio` subestima o ganho. Compare os sistemas. Os que não mudaram (mundo, orbes, efeitos no chão, grade) servem de controle: ficaram em ±10%, que é o ruído.

## Rodada 1: estados, caches por tipo e grade densa

- Antes: o código sem essas otimizações (com a música já otimizada e a instrumentação).
- Depois: o commit `beeaecab`.
- As duas versões têm a mesma instrumentação por parte dos lacaios.

### carga_elevada (n = 5 + 5)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 6.900 | 6.904 | +0.1% | 6.90–6.91 | 6.90–6.91 |
| calibracao_ms | 6.000 | 5.960 | -0.7% | 5.95–8.77 | 5.89–6.65 |
| sistema habilidades | 0.306 | 0.142 | -53.6% | 0.29–0.31 | 0.13–0.15 |
| sistema inimigos | 2.482 | 1.997 | -19.6% | 2.38–2.59 | 1.90–2.23 |
| sistema inimigos.desenho | 0.392 | 0.254 | -35.2% | 0.38–0.42 | 0.24–0.28 |
| sistema mundo | 0.152 | 0.153 | +1.0% | 0.15–0.15 | 0.14–0.16 |

### efeitos_e_reacoes (n = 5 + 5)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 6.922 | 6.902 | -0.3% | 6.90–7.05 | 6.90–6.91 |
| calibracao_ms | 6.040 | 6.000 | -0.7% | 5.96–6.73 | 5.95–8.54 |
| sistema efeitos_no_chao | 0.122 | 0.134 | +9.4% | 0.11–0.15 | 0.13–0.15 |
| sistema habilidades | 0.768 | 0.359 | -53.2% | 0.71–0.90 | 0.34–0.40 |
| sistema inimigos | 3.019 | 2.885 | -4.5% | 2.80–3.65 | 2.73–3.19 |
| sistema inimigos.desenho | 0.436 | 0.307 | -29.6% | 0.39–0.52 | 0.29–0.34 |
| sistema mundo | 0.158 | 0.169 | +7.6% | 0.14–0.18 | 0.16–0.18 |
| sistema orbes | 0.114 | 0.116 | +1.3% | 0.11–0.13 | 0.11–0.14 |

### extremo (n = 5 + 5)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 8.261 | 7.611 | -7.9% | 7.76–8.68 | 7.46–7.87 |
| calibracao_ms | 6.380 | 7.190 | +12.7% | 6.14–9.31 | 5.96–9.09 |
| sistema efeitos_no_chao | 0.114 | 0.113 | -0.9% | 0.10–0.12 | 0.11–0.13 |
| sistema habilidades | 0.172 | 0.177 | +3.2% | 0.15–0.18 | 0.16–0.20 |
| sistema inimigos | 5.159 | 4.396 | -14.8% | 4.86–5.51 | 4.21–4.77 |
| sistema inimigos.desenho | 0.689 | 0.466 | -32.3% | 0.63–0.73 | 0.43–0.52 |
| sistema inimigos.grade | 0.120 | 0.122 | +1.7% | 0.11–0.13 | 0.12–0.13 |
| sistema lacaios | 1.568 | 1.232 | -21.4% | 1.35–1.62 | 1.19–1.39 |
| sistema lacaios.comportamento | 0.790 | 0.669 | -15.3% | 0.69–0.87 | 0.65–0.76 |
| sistema lacaios.dano_sofrido | 0.268 | 0.093 | -65.0% | 0.23–0.32 | 0.08–0.11 |
| sistema lacaios.desenho | 0.321 | 0.327 | +1.9% | 0.29–0.33 | 0.31–0.36 |
| sistema mundo | 0.159 | 0.152 | -4.1% | 0.13–0.17 | 0.14–0.16 |
| sistema orbes | 0.133 | 0.134 | +0.8% | 0.12–0.14 | 0.12–0.16 |

### lacaios_e_inimigos (n = 5 + 5)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 7.318 | 6.908 | -5.6% | 7.08–7.77 | 6.90–6.96 |
| calibracao_ms | 6.530 | 6.310 | -3.4% | 5.91–6.76 | 5.93–6.67 |
| sistema habilidades | 0.151 | 0.158 | +4.0% | 0.15–0.17 | 0.14–0.17 |
| sistema inimigos | 4.081 | 2.936 | -28.1% | 3.79–4.52 | 2.65–3.26 |
| sistema inimigos.desenho | 0.643 | 0.420 | -34.6% | 0.59–0.71 | 0.39–0.47 |
| sistema inimigos.grade | 0.106 | 0.116 | +9.4% | 0.10–0.12 | 0.11–0.13 |
| sistema lacaios | 1.327 | 1.162 | -12.5% | 1.19–1.61 | 1.05–1.29 |
| sistema lacaios.comportamento | 0.675 | 0.641 | -5.1% | 0.60–0.85 | 0.58–0.73 |
| sistema lacaios.dano_sofrido | 0.219 | 0.075 | -65.8% | 0.19–0.27 | 0.07–0.08 |
| sistema lacaios.desenho | 0.293 | 0.304 | +3.9% | 0.28–0.33 | 0.28–0.33 |
| sistema mundo | 0.130 | 0.133 | +2.3% | 0.13–0.16 | 0.13–0.14 |

## Rodada 2: lacaios (MinionTargeting, arquétipo e cor em cache, raio sem chamada)

- Antes: o commit `584d5744` (já com a rodada 1).
- Depois: o commit `2ec5dad5`.
- 4 + 4 rodadas.


### extremo (n = 4 + 4)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 7.217 | 7.151 | -0.9% | 7.04–7.34 | 6.99–7.47 |
| calibracao_ms | 6.340 | 6.060 | -4.4% | 6.03–6.89 | 5.96–6.55 |
| sistema efeitos_no_chao | 0.104 | 0.110 | +6.2% | 0.10–0.11 | 0.10–0.13 |
| sistema habilidades | 0.151 | 0.149 | -1.2% | 0.15–0.15 | 0.14–0.17 |
| sistema inimigos | 4.029 | 3.979 | -1.2% | 3.82–4.08 | 3.70–4.47 |
| sistema inimigos.desenho | 0.404 | 0.403 | -0.2% | 0.39–0.42 | 0.38–0.48 |
| sistema inimigos.grade | 0.112 | 0.111 | -0.2% | 0.11–0.11 | 0.11–0.13 |
| sistema lacaios | 1.151 | 0.942 | -18.2% | 1.05–1.17 | 0.89–1.09 |
| sistema lacaios.comportamento | 0.635 | 0.553 | -12.9% | 0.58–0.65 | 0.53–0.65 |
| sistema lacaios.desenho | 0.300 | 0.237 | -21.0% | 0.28–0.31 | 0.22–0.26 |
| sistema mundo | 0.137 | 0.137 | +0.4% | 0.13–0.14 | 0.13–0.15 |
| sistema orbes | 0.118 | 0.120 | +1.3% | 0.11–0.12 | 0.11–0.15 |

### lacaios_e_inimigos (n = 4 + 4)
| Medida | Antes (mediana) | Depois (mediana) | Variação | Faixa antes | Faixa depois |
|---|---|---|---|---|---|
| quadro_ms_medio | 6.950 | 6.913 | -0.5% | 6.93–6.99 | 6.90–6.94 |
| calibracao_ms | 6.280 | 6.710 | +6.8% | 6.04–9.11 | 6.24–6.90 |
| sistema habilidades | 0.177 | 0.174 | -1.7% | 0.17–0.19 | 0.17–0.19 |
| sistema inimigos | 3.292 | 3.267 | -0.8% | 3.16–3.59 | 3.07–3.50 |
| sistema inimigos.desenho | 0.481 | 0.484 | +0.8% | 0.46–0.54 | 0.47–0.53 |
| sistema inimigos.grade | 0.129 | 0.133 | +3.3% | 0.12–0.14 | 0.12–0.14 |
| sistema lacaios | 1.332 | 1.060 | -20.4% | 1.26–1.38 | 1.05–1.15 |
| sistema lacaios.comportamento | 0.742 | 0.633 | -14.7% | 0.71–0.77 | 0.63–0.68 |
| sistema lacaios.desenho | 0.347 | 0.263 | -24.3% | 0.32–0.36 | 0.26–0.29 |
| sistema mundo | 0.152 | 0.148 | -2.3% | 0.14–0.16 | 0.15–0.15 |
