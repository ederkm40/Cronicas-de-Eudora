extends RefCounted
## Catálogo dos cenários de estresse (0.12-alpha). Cada cenário diz QUAL carga a cena de
## estresse (stress_benchmark.gd) monta e mantém, e quanto tempo mede. As cargas são de
## verdade: armas, inimigos, lacaios, chefe e sistemas do jogo. O que acontece raramente
## numa partida é provocado de propósito, sempre com sorteio fixo:
## - projéteis de inimigos, zonas de perigo, explosões no chão;
## - reações elementais e estados negativos;
## - baús, sons, trocas de música e eventos de bioma.
## Assim, dá para repetir a medição.
##
## Campos (todos opcionais, com o valor de "padrao" quando faltam):
## - nome, descricao: texto do relatório;
## - classe, bioma, armas, niveis_extra ({arma: níveis a mais}): a build do herói;
## - horda: inimigos vivos mantidos; chefe: chefe da região ativo (3ª fase, imortal);
## - elites_cada_s: um elite novo a cada N segundos (0 = nenhum);
## - lacaios_alvo: invoca lacaios temporários até chegar nesse número (0 = só os da build);
## - projeteis_por_s: projéteis de inimigos disparados contra o jogador;
## - zonas: poças de perigo mantidas no chão (limite do jogo: 20);
## - explosoes_por_s: anéis de explosão no chão;
## - reacoes_por_s: golpes elementais alternados (geram estados e reações em cadeia);
## - estados_por_s: queimadura e lentidão aplicadas em inimigos;
## - baus_cada_s: um baú no caminho do jogador (abre a tela de baú, escolhida na hora);
## - sons_por_s: efeitos sonoros tocados; musica_cada_s: troca de estado da música;
## - fenda_cada_s: abre a Fenda (evento de bioma) a cada N segundos;
## - janelas, segundos, aquecimento: medição;
## - recuperacao: depois da carga, mata tudo, para as cargas e mede a volta ao normal.
##
## "padrao" é o cenário da 0.11 (o mesmo da linha de base do CI): não mude os números dele.

const DEFAULT := "padrao"
const NECRO := [
	&"cripta_de_ossos",
	&"aljava_ossea",
	&"grimorio_espectral",
	&"estandarte_dos_mortos",
	&"ruptura_de_restos",
]

const ALL := {
	"padrao":
	{
		"nome": "Padrão (0.11)",
		"descricao":
		"Necromante na Necrópole, horda de 240, chefe na 3ª fase e 5 armas de necromancia.",
		"classe": "necromante",
		"bioma": "necropole",
		"armas": NECRO,
		"niveis_extra": {"cripta_de_ossos": 2},
		"horda": 240,
		"chefe": true,
	},
	"normal":
	{
		"nome": "1. Normal",
		"descricao": "Meio de partida comum: Mago na Planície, 3 armas, 80 inimigos, sem chefe.",
		"classe": "mago",
		"bioma": "planicie",
		"armas": [&"cetro_do_trovao", &"aura_de_gelo"],
		"horda": 80,
		"chefe": false,
		"sons_por_s": 4.0,
	},
	"carga_elevada":
	{
		"nome": "2. Carga elevada",
		"descricao":
		"Fim de partida forte: Mago com 6 armas, 180 inimigos, elites, projéteis, poças, baús e Fenda.",
		"classe": "mago",
		"bioma": "caldeira",
		"armas":
		[
			&"cetro_do_trovao",
			&"chuva_de_fogo",
			&"aura_de_gelo",
			&"esferas_de_fogo",
			&"mina_de_fogo"
		],
		"niveis_extra": {"cetro_do_trovao": 3, "chuva_de_fogo": 3},
		"horda": 180,
		"chefe": false,
		"elites_cada_s": 10.0,
		"projeteis_por_s": 4.0,
		"zonas": 8,
		"explosoes_por_s": 6.0,
		"reacoes_por_s": 10.0,
		"estados_por_s": 10.0,
		"baus_cada_s": 15.0,
		"sons_por_s": 8.0,
		"musica_cada_s": 6.0,
		"fenda_cada_s": 20.0,
	},
	"extremo":
	{
		"nome": "3. Extremo",
		"descricao":
		"Tudo no limite ao mesmo tempo: 300 inimigos, chefe, 36 lacaios e todas as cargas no máximo.",
		"classe": "necromante",
		"bioma": "necropole",
		"armas": NECRO,
		"niveis_extra": {"cripta_de_ossos": 4, "aljava_ossea": 3, "grimorio_espectral": 3},
		"horda": 300,
		"chefe": true,
		"elites_cada_s": 6.0,
		"lacaios_alvo": 36,
		"projeteis_por_s": 12.0,
		"zonas": 20,
		"explosoes_por_s": 20.0,
		"reacoes_por_s": 40.0,
		"estados_por_s": 40.0,
		"baus_cada_s": 8.0,
		"sons_por_s": 20.0,
		"musica_cada_s": 4.0,
		"fenda_cada_s": 15.0,
	},
	"prolongado":
	{
		"nome": "4. Combate prolongado",
		"descricao":
		"A carga elevada por mais tempo (6 janelas): procura piora com o tempo e acúmulo de objetos.",
		"classe": "mago",
		"bioma": "caldeira",
		"armas":
		[
			&"cetro_do_trovao",
			&"chuva_de_fogo",
			&"aura_de_gelo",
			&"esferas_de_fogo",
			&"mina_de_fogo"
		],
		"niveis_extra": {"cetro_do_trovao": 3, "chuva_de_fogo": 3},
		"horda": 180,
		"chefe": false,
		"elites_cada_s": 10.0,
		"projeteis_por_s": 4.0,
		"zonas": 8,
		"explosoes_por_s": 6.0,
		"reacoes_por_s": 10.0,
		"estados_por_s": 10.0,
		"baus_cada_s": 15.0,
		"sons_por_s": 8.0,
		"musica_cada_s": 6.0,
		"fenda_cada_s": 20.0,
		"janelas": 6,
		"segundos": 15.0,
	},
	"recuperacao":
	{
		"nome": "5. Recuperação",
		"descricao":
		(
			"Mede o jogo calmo, aplica a carga extrema e depois mata tudo de uma vez: quanto"
			+ " tempo leva para voltar ao normal e se sobra algo."
		),
		"classe": "necromante",
		"bioma": "necropole",
		"armas": NECRO,
		"niveis_extra": {"cripta_de_ossos": 4, "aljava_ossea": 3},
		"horda": 300,
		"chefe": false,  # a morte do chefe encerra a partida: aqui, tudo precisa poder morrer
		"lacaios_alvo": 36,
		"projeteis_por_s": 12.0,
		"zonas": 20,
		"explosoes_por_s": 20.0,
		"reacoes_por_s": 40.0,
		"estados_por_s": 40.0,
		"sons_por_s": 20.0,
		"musica_cada_s": 4.0,
		"janelas": 2,
		"recuperacao": true,
	},
	"lacaios_e_inimigos":
	{
		"nome": "6. Lacaios e inimigos",
		"descricao":
		"Exército cheio (36 lacaios) contra 300 inimigos, sem chefe: escolha de alvos e separação.",
		"classe": "necromante",
		"bioma": "necropole",
		"armas": NECRO,
		"niveis_extra": {"cripta_de_ossos": 4, "aljava_ossea": 3, "grimorio_espectral": 3},
		"horda": 300,
		"chefe": false,
		"lacaios_alvo": 36,
	},
	"efeitos_e_reacoes":
	{
		"nome": "7. Efeitos, projéteis e reações",
		"descricao":
		(
			"Mago elemental contra 200 inimigos com muitos projéteis, poças, explosões, raios"
			+ " em cadeia, estados e reações."
		),
		"classe": "mago",
		"bioma": "brejo",
		"armas":
		[
			&"cetro_do_trovao",
			&"anel_de_raios",
			&"mare_crescente",
			&"chuva_de_fogo",
			&"orbe_glacial"
		],
		"niveis_extra": {"cetro_do_trovao": 4, "anel_de_raios": 3, "chuva_de_fogo": 3},
		"horda": 200,
		"chefe": false,
		"projeteis_por_s": 20.0,
		"zonas": 20,
		"explosoes_por_s": 30.0,
		"reacoes_por_s": 60.0,
		"estados_por_s": 30.0,
		"sons_por_s": 12.0,
	},
}

## Valores de quando o cenário não diz nada.
const BASE := {
	"armas": [],
	"niveis_extra": {},
	"horda": 240,
	"chefe": true,
	"elites_cada_s": 0.0,
	"lacaios_alvo": 0,
	"projeteis_por_s": 0.0,
	"zonas": 0,
	"explosoes_por_s": 0.0,
	"reacoes_por_s": 0.0,
	"estados_por_s": 0.0,
	"baus_cada_s": 0.0,
	"sons_por_s": 0.0,
	"musica_cada_s": 0.0,
	"fenda_cada_s": 0.0,
	"janelas": 3,
	"segundos": 10.0,
	"aquecimento": 5.0,
	"recuperacao": false,
}


## A ordem da suíte completa (tools/desempenho/medir_cenarios.sh e o teste do CI).
static func suite() -> Array[String]:
	return [
		"normal",
		"carga_elevada",
		"extremo",
		"prolongado",
		"recuperacao",
		"lacaios_e_inimigos",
		"efeitos_e_reacoes",
	]


static func has(id: String) -> bool:
	return ALL.has(id)


## O cenário com todos os campos preenchidos.
static func get_config(id: String) -> Dictionary:
	var out: Dictionary = BASE.duplicate(true)
	out.merge((ALL.get(id, ALL[DEFAULT]) as Dictionary).duplicate(true), true)
	out["id"] = id if ALL.has(id) else DEFAULT
	return out
