# Equilíbrio 0.6-alpha: Planície, antes dos ajustes

Primeiro lote válido (depois da correção da cascata de explosões). Faltam 5 das 72 partidas: o simulador ainda tratava uma longa fila de níveis (orbe fundido) como partida presa e parou o processo do Arqueiro, Engenheiro e Druida.

Instrumento técnico: o piloto automático não prova diversão nem equilíbrio humano. Gerado por `tools/balanco/resumo_classes.py`.

Partidas: 67

### Por classe

| | n | Tempo médio | Vivos | Nível | Abates | DPS | Habilidade | Invocações | Usos da habilidade | Reações | Baús (elite) | Sinergias | Dano recebido |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| arqueiro | 6 | 05:38 | 17% | 9.5 | 3424 | 457 | 14% | 13% | 24.8 | 22 | 1.5 (1.0) | 2.3 | 173 |
| assassino | 6 | 10:00 | 100% | 10.2 | 8954 | 1003 | 38% | 0% | 41.0 | 923 | 2.3 (1.8) | 3.5 | 516 |
| barbaro | 6 | 10:00 | 100% | 11.3 | 4554 | 530 | 23% | 0% | 28.3 | 0 | 2.5 (1.5) | 2.5 | 438 |
| cavaleiro | 6 | 08:08 | 50% | 11.7 | 1906 | 222 | 11% | 10% | 11.8 | 1 | 1.8 (1.7) | 3.2 | 175 |
| clerigo | 6 | 10:00 | 100% | 9.0 | 1445 | 144 | 11% | 3% | 10.8 | 0 | 1.0 (0.7) | 1.5 | 50 |
| druida | 1 | 10:00 | 100% | 12.0 | 10252 | 1102 | 3% | 3% | 56.0 | 17035 | 1.0 (1.0) | 3.0 | 567 |
| engenheiro | 6 | 03:18 | 0% | 8.2 | 1535 | 254 | 11% | 16% | 12.5 | 44 | 0.2 (0.2) | 3.0 | 159 |
| guerreiro | 6 | 09:27 | 67% | 11.5 | 2550 | 285 | 20% | 5% | 34.5 | 87 | 1.2 (1.0) | 2.3 | 204 |
| mago | 6 | 08:30 | 33% | 15.5 | 20953 | 2748 | 11% | 0% | 45.5 | 1890 | 3.8 (3.0) | 4.2 | 262 |
| monge | 6 | 09:51 | 83% | 11.3 | 1356 | 131 | 13% | 5% | 19.0 | 13 | 2.2 (1.3) | 0.8 | 56 |
| necromante | 6 | 10:00 | 100% | 12.5 | 5959 | 552 | 37% | 36% | 53.7 | 946 | 2.3 (1.2) | 1.8 | 328 |
| paladino | 6 | 09:13 | 83% | 11.7 | 4528 | 496 | 45% | 3% | 26.2 | 0 | 1.2 (0.2) | 1.8 | 272 |

### Por subclasse

| | n | Tempo médio | Vivos | Nível | Abates | DPS | Habilidade | Invocações | Usos da habilidade | Reações | Baús (elite) | Sinergias | Dano recebido |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| (sem subclasse) | 7 | 06:13 | 43% | 6.7 | 2597 | 320 | 48% | 5% | 15.6 | 9 | 0.4 (0.0) | 2.3 | 216 |
| alquimista | 1 | 03:17 | 0% | 9.0 | 3299 | 589 | 7% | 6% | 15.0 | 93 | 0.0 (0.0) | 3.0 | 129 |
| andarilho_espiritual | 2 | 10:00 | 100% | 13.0 | 900 | 84 | 11% | 16% | 12.5 | 0 | 2.5 (1.0) | 1.0 | 10 |
| artifice | 1 | 03:54 | 0% | 10.0 | 1993 | 298 | 14% | 11% | 18.0 | 98 | 0.0 (0.0) | 3.0 | 161 |
| atirador_de_elite | 2 | 07:14 | 50% | 9.0 | 3568 | 412 | 8% | 4% | 30.0 | 0 | 1.0 (0.5) | 2.5 | 211 |
| bastiao_sagrado | 1 | 10:00 | 100% | 8.0 | 3766 | 358 | 50% | 3% | 21.0 | 0 | 1.0 (0.0) | 3.0 | 170 |
| berserker | 2 | 10:00 | 100% | 12.5 | 3307 | 383 | 21% | 9% | 43.0 | 0 | 1.0 (1.0) | 2.5 | 265 |
| cavaleiro_de_guerra | 2 | 09:22 | 50% | 13.5 | 1532 | 137 | 12% | 0% | 11.0 | 4 | 2.5 (2.5) | 3.0 | 184 |
| cavaleiro_dragontino | 2 | 06:40 | 50% | 9.0 | 2479 | 350 | 6% | 14% | 7.5 | 0 | 1.0 (1.0) | 3.5 | 213 |
| cavaleiro_espectral | 2 | 08:22 | 50% | 12.5 | 1706 | 179 | 17% | 15% | 17.0 | 0 | 2.0 (1.5) | 3.0 | 129 |
| cavaleiro_runico | 2 | 08:23 | 0% | 12.0 | 1644 | 207 | 23% | 0% | 23.0 | 49 | 0.5 (0.5) | 1.5 | 308 |
| ceifador_de_almas | 2 | 10:00 | 100% | 9.0 | 4086 | 370 | 6% | 6% | 53.5 | 786 | 2.0 (1.0) | 1.0 | 690 |
| colosso | 2 | 10:00 | 100% | 9.0 | 10528 | 1273 | 24% | 0% | 47.5 | 0 | 1.0 (0.0) | 2.5 | 734 |
| criomante | 2 | 08:45 | 50% | 11.0 | 14009 | 1596 | 21% | 0% | 47.0 | 1118 | 2.5 (2.0) | 3.5 | 156 |
| cruzado | 1 | 10:00 | 100% | 9.0 | 3537 | 311 | 24% | 5% | 28.0 | 0 | 2.0 (1.0) | 1.0 | 245 |
| dancarino_das_sombras | 2 | 10:00 | 100% | 9.5 | 10407 | 1054 | 42% | 1% | 50.5 | 1118 | 2.0 (1.0) | 3.0 | 318 |
| executor | 2 | 10:00 | 100% | 8.5 | 3944 | 395 | 10% | 0% | 35.0 | 551 | 1.5 (1.5) | 2.5 | 502 |
| exorcista | 2 | 10:00 | 100% | 10.0 | 1811 | 207 | 5% | 3% | 14.0 | 0 | 1.5 (1.5) | 1.5 | 23 |
| feral | 2 | 10:00 | 100% | 12.5 | 931 | 82 | 9% | 0% | 11.0 | 0 | 3.0 (1.5) | 2.0 | 77 |
| furioso | 2 | 10:00 | 100% | 12.5 | 2204 | 236 | 22% | 0% | 26.5 | 0 | 3.5 (3.0) | 3.0 | 503 |
| guardiao | 2 | 10:00 | 100% | 10.0 | 2700 | 266 | 18% | 2% | 37.5 | 212 | 2.0 (1.5) | 3.0 | 38 |
| guardiao_da_natureza | 1 | 10:00 | 100% | 12.0 | 10252 | 1102 | 3% | 3% | 56.0 | 17035 | 1.0 (1.0) | 3.0 | 567 |
| inquisidor | 1 | 10:00 | 100% | 32.0 | 5591 | 617 | 27% | 3% | 35.0 | 0 | 1.0 (0.0) | 1.0 | 354 |
| lich | 2 | 10:00 | 100% | 17.0 | 3958 | 350 | 12% | 7% | 51.5 | 475 | 1.5 (0.5) | 2.5 | 28 |
| mecanico_arcano | 1 | 04:23 | 0% | 9.0 | 1928 | 252 | 17% | 12% | 21.0 | 13 | 1.0 (1.0) | 3.0 | 159 |
| mestre_das_feras | 2 | 03:49 | 0% | 9.0 | 3578 | 569 | 28% | 33% | 16.0 | 66 | 1.5 (1.0) | 2.0 | 152 |
| mestre_do_chi | 2 | 10:00 | 100% | 10.0 | 792 | 69 | 7% | 0% | 20.0 | 2 | 3.0 (2.0) | 0.5 | 30 |
| oraculo | 1 | 10:00 | 100% | 10.0 | 1144 | 98 | 22% | 0% | 8.0 | 3 | 0.0 (0.0) | 2.0 | 0 |
| patrulheiro | 2 | 05:52 | 0% | 10.5 | 3126 | 389 | 8% | 5% | 28.5 | 0 | 2.0 (1.5) | 2.5 | 157 |
| piromante | 2 | 07:36 | 50% | 19.5 | 26910 | 3833 | 8% | 0% | 40.0 | 1356 | 4.5 (3.5) | 4.0 | 428 |
| punho_elemental | 2 | 09:33 | 50% | 11.0 | 2376 | 240 | 15% | 3% | 24.5 | 38 | 1.0 (1.0) | 1.0 | 127 |
| sacerdote_da_luz | 2 | 10:00 | 100% | 9.5 | 995 | 93 | 28% | 3% | 7.0 | 0 | 1.5 (0.5) | 1.5 | 53 |
| senhor_dos_ossos | 2 | 10:00 | 100% | 11.5 | 9834 | 936 | 59% | 59% | 56.0 | 1576 | 3.5 (2.0) | 2.0 | 268 |
| tempestario | 2 | 09:09 | 0% | 16.0 | 21940 | 2815 | 10% | 0% | 49.5 | 3196 | 4.5 (3.5) | 5.0 | 202 |
| venomista | 2 | 10:00 | 100% | 12.5 | 12511 | 1559 | 43% | 0% | 37.5 | 1101 | 3.5 (3.0) | 5.0 | 729 |

### Por bioma

| | n | Tempo médio | Vivos | Nível | Abates | DPS | Habilidade | Invocações | Usos da habilidade | Reações | Baús (elite) | Sinergias | Dano recebido |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| planicie | 67 | 08:34 | 67% | 11.1 | 5272 | 627 | 22% | 5% | 28.4 | 606 | 1.8 (1.2) | 2.5 | 244 |

### Alertas

- **arqueiro: sobrevive pouco** (17% chegam ao limite)
- **assassino: forte demais** (DPS 1003, mediana 476)
- **cavaleiro: fraca** (DPS 222, mediana 476)
- **clerigo: fraca** (DPS 144, mediana 476)
- **druida: forte demais** (DPS 1102, mediana 476)
- **engenheiro: fraca** (DPS 254, mediana 476)
- **engenheiro: sobrevive pouco** (0% chegam ao limite)
- **guerreiro: fraca** (DPS 285, mediana 476)
- **mago: forte demais** (DPS 2748, mediana 476)
- **mago: sobrevive pouco** (33% chegam ao limite)
- **monge: fraca** (DPS 131, mediana 476)
- tempestario (mago): pouca diferença das irmãs (DPS e habilidade)
- guardiao (guerreiro): pouca diferença das irmãs (DPS e habilidade)
