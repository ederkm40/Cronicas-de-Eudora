# Catálogo 40 — Conteúdo da expansão (dados)

<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. Não edite à mão: mude os dados e rode o script. -->

Fonte: `data/*.json`, lidos por `ContentDB` e validados por `ContentValidator` (teste `test_catalogos_carregam_sem_problemas`). Estado: `IMPLEMENTADO` e `TESTADO` (testes automáticos); `PROPOSTO_NAO_APROVADO` no eixo de design até o proprietário aprovar. Páginas detalhadas na Wiki (categorias Personagens, Armas, Combate, Itens, Inimigos, Chefes, Mapas e Progressão).

## Quantidades

| Tabela | Quantidade |
|---|---|
| Elementos (com o Físico) | 12 |
| Estados | 13 |
| Reações | 12 |
| Classes | 12 |
| Subclasses | 36 |
| Personagens | 13 |
| Comportamentos de arma | 18 |
| Armas de dados (cada uma com evolução) | 76 |
| Passivas de dados | 37 |
| Relíquias | 29 |
| Raridades de equipamento | 5 |
| Espaços de equipamento | 5 |
| Afixos | 28 |
| Conjuntos | 5 |
| Únicos | 15 |
| Inimigos de dados | 36 |
| Chefes (variantes) | 6 |
| Biomas | 6 |
| Dificuldades | 3 |
| Maldições | 8 |
| Missões | 15 |
| Conquistas | 33 |
| Cosméticos | 12 |
| Mecânicas de classe (0.6-alpha) | 12 |
| Especializações de subclasse (0.6-alpha) | 36 |
| Sinergias de build (0.6-alpha) | 29 |
| Essências de elite (0.6-alpha) | 6 |

## Mecânicas das classes (0.6-alpha)

| Classe | Recurso | Máximo | Ganho | Habilidade | Disparo |
|---|---|---|---|---|---|
| `mago` | Sobrecarga | 24 | reacao 1,2, abate 0,17 | Ruptura arcana (`nova`) | auto |
| `clerigo` | Fé | 24 | abate 0,21, dano_recebido 0,25 | Bênção (`barreira`) | auto |
| `assassino` | Combo | 8 | esquiva 2, abate 0,14 | Golpe das sombras (`nova`) | esquiva |
| `arqueiro` | Foco | 10 | parado 2, abate 0,1, esquiva 1 | Saraivada (`projetil`) | auto |
| `guerreiro` | Fúria | 20 | acerto 0,03, dano_recebido 0,3, abate 0,17 | Golpe giratório (`corte`) | auto |
| `necromante` | Almas | 12 | abate 0,24 | Exército dos mortos (`invocacao`) | auto |
| `paladino` | Juramento | 24 | dano_recebido 0,4, abate 0,14 | Consagração (`zona`) | auto |
| `engenheiro` | Sucata | 12 | abate 0,21, dano_recebido 0,5 | Torre de emergência (`torre`) | auto |
| `monge` | Chi | 8 | esquiva 2, movendo 0,5 | Rajada de golpes (`nova`) | esquiva |
| `barbaro` | Sede | 20 | abate 0,21, dano_recebido 0,3 | Fúria (`transformacao`) | auto |
| `cavaleiro` | Ímpeto | 10 | movendo 1, abate 0,07 | Investida (`nova`) | esquiva |
| `druida` | Ciclo | 18 | abate 0,17, tempo 0,35 | Fúria da terra (`zona`) | auto |

## Armas (id → comportamento, elemento, evolução)

| id | Nome | Comportamento | Elemento | Evolução | Requisito |
|---|---|---|---|---|---|
| `espada_runica` | Espada rúnica | corte | fisico | Espada do Eco Eterno | golpe_letal 1 |
| `laminas_gemeas` | Lâminas gêmeas | corte | fisico | Tempestade de aço | afiacao 1 |
| `machado_de_guerra` | Machado de guerra | corte | fisico | Partidor de montanhas | couraca 1 |
| `garras_ferais` | Garras ferais | corte | sangue | Presas do lobo rubro | sede_de_sangue 1 |
| `punhos_elementais` | Punhos elementais | corte | vento | Punhos do furacão | reflexos 1 |
| `arco_longo` | Arco longo | projetil | fisico | Arco dos ventos cortantes | penetracao 1 |
| `besta_pesada` | Besta pesada | projetil | fisico | Balista do cerco | golpe_letal 1 |
| `arco_venenoso` | Arco venenoso | projetil | veneno | Arco da praga | afinidade_veneno 1 |
| `cajado_de_brasas` | Cajado de brasas | projetil | fogo | Cajado do sol negro | afinidade_fogo 1 |
| `orbe_glacial` | Orbe glacial | projetil | gelo | Cometa de gelo | afinidade_gelo 1 |
| `foco_arcano` | Foco arcano | projetil | arcano | Enxame de estrelas | multiplicidade 1 |
| `adagas_de_arremesso` | Adagas de arremesso | projetil | sangue | Chuva carmesim | afiacao 1 |
| `leque_de_laminas` | Leque de lâminas | projetil | vento | Ciclone de lâminas | multiplicidade 1 |
| `lanca_runica` | Lança rúnica | projetil | arcano | Lança do horizonte | penetracao 1 |
| `dardos_de_sombra` | Dardos de sombra | projetil | sombra | Agulhas do vazio | afinidade_sombra 1 |
| `cetro_do_trovao` | Cetro do trovão | cadeia | raio | Fúria dos céus | afinidade_raio 1 |
| `corrente_de_almas` | Corrente de almas | cadeia | sombra | Colheita de almas | sede_de_sangue 1 |
| `aura_sagrada` | Aura sagrada | aura | luz | Halo da Vigília | egide 1 |
| `aura_de_gelo` | Aura de gelo | aura | gelo | Inverno absoluto | amplitude 1 |
| `circulo_runico` | Círculo rúnico | aura | arcano | Mandala arcana | afinidade_arcano 1 |
| `aura_de_espinhos` | Aura de espinhos | aura | sangue | Jardim de lanças | espinhos 1 |
| `martelo_sismico` | Martelo sísmico | nova | terra | Terremoto | afinidade_terra 1 |
| `mare_crescente` | Maré crescente | nova | agua | Maremoto | afinidade_agua 1 |
| `nova_de_sangue` | Nova de sangue | nova | sangue | Rio rubro | sede_de_sangue 1 |
| `pulso_do_chi` | Pulso do chi | nova | vento | Onda do vazio sereno | ritmo 1 |
| `grimorio_das_sombras` | Grimório das sombras | zona | sombra | Abismo aberto | persistencia 1 |
| `poca_venenosa` | Poça venenosa | zona | veneno | Pântano vivo | potencia_elemental 1 |
| `campo_de_brasas` | Campo de brasas | zona | fogo | Terra calcinada | persistencia 1 |
| `redemoinho` | Redemoinho | zona | vento | Olho da tempestade | afinidade_vento 1 |
| `chuva_de_fogo` | Chuva de fogo | impacto | fogo | Apocalipse ígneo | catalise 1 |
| `tempestade_de_gelo` | Tempestade de gelo | impacto | gelo | Era glacial | potencia_elemental 1 |
| `pilar_de_terra` | Pilar de terra | impacto | terra | Cordilheira | amplitude 1 |
| `julgamento` | Julgamento | impacto | luz | Veredito final | afinidade_luz 1 |
| `raio_de_luz` | Raio de luz | feixe | luz | Lança do amanhecer | ritmo 1 |
| `feixe_arcano` | Feixe arcano | feixe | arcano | Prisma do Eco | afinidade_arcano 1 |
| `jato_de_agua` | Jato de água | feixe | agua | Torrente | catalise 1 |
| `escudos_orbitais` | Escudos orbitais | orbita | fisico | Muralha giratória | couraca 1 |
| `esferas_de_fogo` | Esferas de fogo | orbita | fogo | Coroa solar | ritmo 1 |
| `anel_de_raios` | Anel de raios | orbita | raio | Tempestade circular | catalise 1 |
| `ossos_giratorios` | Ossos giratórios | orbita | sombra | Ciranda dos mortos | comando 1 |
| `legiao_de_ossos` | Legião de ossos | invocacao | fisico | Exército do Eco | comando 1 |
| `lobos_espirituais` | Lobos espirituais | invocacao | fisico | Matilha lunar | comando 1 |
| `espirito_de_luz` | Espírito de luz | invocacao | luz | Coro celeste | egide 1 |
| `enxame_de_vespas` | Enxame de vespas | invocacao | veneno | Colmeia rainha | afinidade_veneno 1 |
| `dragonete` | Dragonete | invocacao | fogo | Dragão ancestral | afinidade_fogo 1 |
| `torre_balistica` | Torre balística | torre | fisico | Fortaleza mecânica | persistencia 1 |
| `totem_de_raio` | Totem de raio | torre | raio | Para-raios ancestral | afinidade_raio 1 |
| `caldeirao_alquimico` | Caldeirão alquímico | torre | veneno | Laboratório ambulante | catalise 1 |
| `torre_de_gelo` | Torre de gelo | torre | gelo | Bastião congelado | persistencia 1 |
| `mina_de_fogo` | Mina de fogo | armadilha | fogo | Campo minado | catalise 1 |
| `armadilha_de_espinhos` | Armadilha de espinhos | armadilha | sangue | Vale dos espinhos | espinhos 1 |
| `runa_explosiva` | Runa explosiva | armadilha | arcano | Selo do cataclismo | amplitude 1 |
| `barreira_arcana` | Barreira arcana | barreira | arcano | Cúpula do Eco | egide 1 |
| `egide_sagrada` | Égide sagrada | barreira | luz | Santuário vivo | resiliencia 1 |
| `muralha_de_pedra` | Muralha de pedra | barreira | terra | Montanha viva | couraca 1 |
| `forma_bestial` | Forma bestial | transformacao | fisico | Avatar da floresta | vigor 1 |
| `avatar_flamejante` | Avatar flamejante | transformacao | fogo | Fênix renascida | afinidade_fogo 1 |
| `forma_dragontina` | Forma dragontina | transformacao | fogo | Senhor dos dragões | resiliencia 1 |
| `furia_berserker` | Fúria berserker | transformacao | sangue | Sangue dos ancestrais | sede_de_sangue 1 |
| `forma_espectral` | Forma espectral | transformacao | sombra | Espectro do vazio | reflexos 1 |
| `cripta_de_ossos` | Cripta de ossos | lacaio | fisico | Legião da cripta | dominio_dos_mortos 1 |
| `aljava_ossea` | Aljava óssea | lacaio | fisico | Chuva de virotes | penetracao 1 |
| `grimorio_espectral` | Grimório espectral | lacaio | gelo | Conclave gélido | amplitude 1 |
| `lamento_espectral` | Lamento espectral | lacaio | gelo | Coro do inverno | afinidade_gelo 1 |
| `pedra_tumular` | Pedra tumular | lacaio | terra | Mausoléu vivo | couraca 1 |
| `estandarte_dos_mortos` | Estandarte dos mortos | lacaio | sombra | Estandarte da legião | comando 1 |
| `jaula_do_carnical` | Jaula do carniçal | lacaio | veneno | Banquete profano | afinidade_veneno 1 |
| `carcacas_volateis` | Carcaças voláteis | lacaio | fogo | Procissão ardente | afinidade_fogo 1 |
| `foice_do_ceifador` | Foice do ceifador | lacaio | sombra | Ceifador eterno | ceifa_de_almas 1 |
| `lanterna_de_almas` | Lanterna de almas | lacaio | luz | Farol dos mortos | vigor 1 |
| `automato_de_cobre` | Autômato de cobre | lacaio | raio | Oficina viva | persistencia 1 |
| `ruptura_de_restos` | Ruptura de restos | restos | sombra | Funeral em cadeia | amplitude 1 |
| `sino_dos_mortos` | Sino dos mortos | reanimar | sombra | Dobre final | persistencia 1 |
| `adaga_ritual` | Adaga ritual | sacrificio | sangue | Altar profano | sede_de_sangue 1 |
| `foice_sombria` | Foice sombria | corte | sombra | Colheita negra | afinidade_sombra 1 |
| `correntes_tumulares` | Correntes tumulares | cadeia | sombra | Grilhões do além | potencia_elemental 1 |

## Classes e subclasses (id)

| Classe | Arma inicial | Subclasses (arma de assinatura, maestria) |
|---|---|---|
| `mago` | `cajado_de_brasas` | `piromante` (`chuva_de_fogo`, 0); `criomante` (`tempestade_de_gelo`, 2); `tempestario` (`anel_de_raios`, 4) |
| `clerigo` | `aura_sagrada` | `sacerdote_da_luz` (`espirito_de_luz`, 0); `exorcista` (`julgamento`, 2); `oraculo` (`feixe_arcano`, 4) |
| `assassino` | `adagas_de_arremesso` | `dancarino_das_sombras` (`forma_espectral`, 0); `venomista` (`poca_venenosa`, 2); `executor` (`laminas_gemeas`, 4) |
| `arqueiro` | `arco_longo` | `patrulheiro` (`leque_de_laminas`, 0); `atirador_de_elite` (`besta_pesada`, 2); `mestre_das_feras` (`lobos_espirituais`, 4) |
| `guerreiro` | `espada_runica` | `berserker` (`furia_berserker`, 0); `guardiao` (`muralha_de_pedra`, 2); `cavaleiro_runico` (`lanca_runica`, 4) |
| `necromante` | `legiao_de_ossos` | `senhor_dos_ossos` (`cripta_de_ossos`, 0); `ceifador_de_almas` (`corrente_de_almas`, 2); `lich` (`aura_de_gelo`, 4) |
| `paladino` | `raio_de_luz` | `inquisidor` (`julgamento`, 0); `bastiao_sagrado` (`muralha_de_pedra`, 2); `cruzado` (`espada_runica`, 4) |
| `engenheiro` | `torre_balistica` | `artifice` (`torre_de_gelo`, 0); `alquimista` (`caldeirao_alquimico`, 2); `mecanico_arcano` (`totem_de_raio`, 4) |
| `monge` | `punhos_elementais` | `punho_elemental` (`jato_de_agua`, 0); `mestre_do_chi` (`pulso_do_chi`, 2); `andarilho_espiritual` (`espirito_de_luz`, 4) |
| `barbaro` | `machado_de_guerra` | `furioso` (`nova_de_sangue`, 0); `feral` (`forma_bestial`, 2); `colosso` (`pilar_de_terra`, 4) |
| `cavaleiro` | `lanca_runica` | `cavaleiro_de_guerra` (`escudos_orbitais`, 0); `cavaleiro_espectral` (`forma_espectral`, 2); `cavaleiro_dragontino` (`dragonete`, 4) |
| `druida` | `enxame_de_vespas` | `guardiao_da_natureza` (`pilar_de_terra`, 0); `metamorfo` (`forma_bestial`, 2); `xama_primal` (`redemoinho`, 4) |

## Inimigos (id → comportamento, biomas)

| id | Comportamento | Biomas | Imunidades |
|---|---|---|---|
| `lodoso` | perseguir | brejo | — |
| `sanguessuga` | rapido | brejo | — |
| `bruxa_do_pantano` | distancia | brejo | — |
| `sapo_inchado` | explosivo | brejo | envenenado |
| `raiz_errante` | tanque | brejo | — |
| `xama_lodoso` | invocador | brejo | — |
| `lobo_de_gelo` | rapido | picos | resfriado |
| `golem_de_neve` | tanque | picos | resfriado |
| `arqueiro_glacial` | distancia | picos | — |
| `aparicao_da_nevasca` | perseguir | picos | — |
| `carneiro_das_rochas` | investida | picos | — |
| `cristal_vivo` | tecelao | picos | — |
| `diabrete_de_cinza` | rapido | caldeira | queimadura |
| `magmatico` | tanque | caldeira | queimadura |
| `salamandra` | investida | caldeira | queimadura |
| `piromante_caido` | distancia | caldeira | — |
| `brasa_viva` | explosivo | caldeira | queimadura |
| `forjador` | semeador | caldeira | — |
| `eco_corrompido` | perseguir | santuario | — |
| `sentinela_quebrada` | tanque | santuario | — |
| `vigia_sem_rosto` | distancia | santuario | — |
| `sombra_veloz` | rapido | santuario | amaldicoado |
| `arauto_do_vazio` | invocador | santuario | — |
| `cavaleiro_oco` | investida | santuario | atordoado |
| `tecelao_runico` | tecelao | santuario | — |
| `besouro_couracado` | tanque | planicie, brejo | — |
| `javali_do_eco` | investida | planicie | — |
| `invocador_errante` | invocador | planicie | — |
| `vespa_gigante` | rapido | brejo, planicie | envenenado |
| `espirito_tempestuoso` | distancia | picos, caldeira | eletrizado |
| `cacador_de_ossos` | cacador | necropole | — |
| `drenador_de_almas` | drenador | necropole | resfriado |
| `falange_de_lapides` | falange | necropole | — |
| `carniceiro_tumular` | tanque | necropole | envenenado |
| `vela_errante` | explosivo | necropole | queimadura |
| `coveiro_profano` | invocador | necropole | — |
