class_name EnemyTypes
extends RefCounted
## Arquétipos de inimigos: atributos de cada tipo e a mistura de tipos ao longo da partida.
## Todos os números de balanceamento dos inimigos ficam aqui, num lugar só.
##
## "hp" é um multiplicador da vida base do EnemyManager (que cresce com o tempo de partida).
## "armor" é a fração do dano que o inimigo ignora (0,4 = recebe 60% do dano).

enum { COMUM, RAPIDO, RESISTENTE, ATIRADOR, EXPLOSIVO, CHEFE, TECELAO, SEMEADOR }
## Modificadores de elite (ver ELITE_NAMES).
enum { SEM_ELITE, VELOZ, BLINDADO, GERADOR }

const COUNT := 8  ## Tipos originais (fixos neste arquivo). Os de res://data vêm depois.
## Comportamentos novos dos inimigos de dados (os originais usam o próprio tipo como base).
const INVESTIDA := 100
const INVOCADOR := 101
## 0.9-alpha: caçador de lacaios, drenador de almas e falange (mais forte em grupo).
const CACADOR := 102
const DRENADOR := 103
const FALANGE := 104
const BASE_IDS := [
	"errante",
	"espreitador",
	"couracado",
	"lancador",
	"volatil",
	"sentinela_do_eco",
	"tecelao",
	"semeador"
]
const BEHAVIORS := {
	"perseguir": COMUM,
	"rapido": RAPIDO,
	"tanque": RESISTENTE,
	"distancia": ATIRADOR,
	"explosivo": EXPLOSIVO,
	"tecelao": TECELAO,
	"semeador": SEMEADOR,
	"investida": INVESTIDA,
	"invocador": INVOCADOR,
	"cacador": CACADOR,
	"drenador": DRENADOR,
	"falange": FALANGE,
}
const STATS := [
	{
		"name": "Errante",
		"hp": 1.0,
		"speed": 2.2,
		"contact_dps": 9.0,
		"armor": 0.0,
		"xp": 1,
		"radius": 0.32,
		"height": 0.55,
		"color": Color(0.85, 0.25, 0.3),
	},
	{
		"name": "Espreitador",
		"hp": 0.45,
		"speed": 4.3,
		"contact_dps": 7.0,
		"armor": 0.0,
		"xp": 1,
		"radius": 0.26,
		"height": 0.42,
		"color": Color(0.8, 0.95, 0.3),
	},
	{
		"name": "Couraçado",
		"hp": 5.0,
		"speed": 1.35,
		"contact_dps": 15.0,
		"armor": 0.35,
		"xp": 4,
		"radius": 0.5,
		"height": 0.55,
		"color": Color(0.5, 0.55, 0.68),
	},
	{
		"name": "Lançador",
		"hp": 1.2,
		"speed": 2.4,
		"contact_dps": 6.0,
		"armor": 0.0,
		"xp": 2,
		"radius": 0.32,
		"height": 0.6,
		"color": Color(0.62, 0.32, 0.95),
	},
	{
		"name": "Volátil",
		"hp": 0.9,
		"speed": 3.0,
		"contact_dps": 6.0,
		"armor": 0.0,
		"xp": 2,
		"radius": 0.42,
		"height": 0.45,
		"color": Color(1.0, 0.52, 0.12),
	},
	{
		"name": "Sentinela do Eco",
		"hp": 1.0,
		"speed": 2.4,
		"contact_dps": 24.0,
		"armor": 0.0,
		"xp": 0,
		"radius": 1.0,
		"height": 1.2,
		"color": Color(0.55, 0.12, 0.4),
	},
	{
		"name": "Tecelão",
		"hp": 2.0,
		"speed": 1.9,
		"contact_dps": 5.0,
		"armor": 0.0,
		"xp": 3,
		"radius": 0.34,
		"height": 0.75,
		"color": Color(0.35, 0.9, 0.85),
	},
	{
		"name": "Semeador",
		"hp": 1.6,
		"speed": 2.1,
		"contact_dps": 6.0,
		"armor": 0.0,
		"xp": 3,
		"radius": 0.4,
		"height": 0.4,
		"color": Color(0.55, 0.62, 0.3),
	},
]

## Elites: versões raras e mais fortes de um tipo comum, com um modificador visível.
const ELITE_NAMES := ["", "veloz", "blindado", "gerador"]
const ELITE_HP := 5.0  ## Vida multiplicada.
const ELITE_SCALE := 1.45  ## Tamanho na tela.
const ELITE_CONTACT := 1.5  ## Dano de contato multiplicado.

## Quando cada tipo começa a aparecer (segundos de partida) e o peso máximo no sorteio.
## O comum tem peso 1. Os outros entram aos poucos: o peso cresce de 0 até o máximo
## ao longo de `ramp` segundos depois da estreia.
const SCHEDULE := [
	{"kind": RAPIDO, "start": 45.0, "ramp": 200.0, "max": 0.45},
	{"kind": RESISTENTE, "start": 100.0, "ramp": 300.0, "max": 0.22},
	{"kind": ATIRADOR, "start": 150.0, "ramp": 300.0, "max": 0.15},
	{"kind": EXPLOSIVO, "start": 210.0, "ramp": 300.0, "max": 0.2},
	{"kind": TECELAO, "start": 270.0, "ramp": 300.0, "max": 0.07},
	{"kind": SEMEADOR, "start": 330.0, "ramp": 300.0, "max": 0.09},
]

## Todos os tipos: os 8 originais e os de res://data/inimigos.json (montado uma vez).
static var _all: Array[Dictionary] = []
static var _base := PackedInt32Array()
## Tipos extras do bioma da partida (índices) que entram no sorteio. Vazio = só os originais.
static var biome_kinds := PackedInt32Array()


static func _build() -> void:
	if not _all.is_empty():
		return
	for kind in COUNT:
		var entry: Dictionary = STATS[kind].duplicate()
		entry["id"] = BASE_IDS[kind]
		entry["resist"] = {}
		entry["immune"] = []
		entry["shape"] = ""
		entry["role"] = ""
		_all.append(entry)
		_base.append(kind)
	for data: Dictionary in ContentDB.list("inimigos"):
		var resist := {}
		for element: String in data.get("resistencias", {}):
			resist[element] = float(data.resistencias[element])
		for element: String in data.get("vulnerabilidades", {}):
			resist[element] = (
				float(resist.get(element, 0.0)) - float(data.vulnerabilidades[element])
			)
		(
			_all
			. append(
				{
					"id": String(data.id),
					"name": String(data.nome),
					"hp": float(data.vida),
					"speed": float(data.velocidade),
					"contact_dps": float(data.contato),
					"armor": float(data.armadura),
					"xp": int(data.xp),
					"radius": float(data.raio),
					"height": float(data.altura),
					"color": Color.html(String(data.cor)),
					"resist": resist,
					"immune": data.get("imunidades", []),
					"shape": String(data.get("forma", "")),
					"role": String(data.get("papel", "")),
				}
			)
		)
		_base.append(int(BEHAVIORS.get(String(data.comportamento), COMUM)))


## Atributos de um tipo (originais ou de dados).
static func info(kind: int) -> Dictionary:
	_build()
	return _all[kind]


## Quantos tipos existem ao todo.
static func count() -> int:
	_build()
	return _all.size()


## Comportamento de movimento/ataque do tipo (um tipo original ou INVESTIDA/INVOCADOR).
static func base_of(kind: int) -> int:
	_build()
	return _base[kind]


static func kind_by_id(id: String) -> int:
	_build()
	for kind in _all.size():
		if _all[kind].id == id:
			return kind
	return -1


## Fração do dano de um elemento que o tipo ignora (negativo = vulnerável).
static func resistance(kind: int, element: String) -> float:
	return float(info(kind).resist.get(element, 0.0))


static func is_immune(kind: int, state: String) -> bool:
	return info(kind).immune.has(state)


static func stat(kind: int, key: String) -> Variant:
	return info(kind)[key]


static func display_name(kind: int) -> String:
	return info(kind).name


static func elite_name(kind: int, modifier: int) -> String:
	return "%s %s" % [info(kind).name, ELITE_NAMES[modifier]]


## Peso de cada tipo no sorteio, no instante `t` da partida. O chefe nunca é sorteado.
static func spawn_weights(t: float) -> PackedFloat32Array:
	var weights := PackedFloat32Array()
	weights.resize(COUNT)
	weights[COMUM] = 1.0
	for entry in SCHEDULE:
		var ramp := clampf((t - float(entry.start)) / float(entry.ramp), 0.0, 1.0)
		if t >= float(entry.start):
			ramp = maxf(ramp, 0.08)
		weights[entry.kind] = float(entry.max) * ramp
	return weights


## Escolhe um tipo para o instante `t`. `roll` é um número de 0 a 1 (vem do sorteio).
static func pick(t: float, roll: float) -> int:
	var weights := spawn_weights(t)
	if not biome_kinds.is_empty():
		weights = _with_biome(weights, t)
	var total := 0.0
	for w in weights:
		total += w
	var target := roll * total
	for kind in weights.size():
		target -= weights[kind]
		if target < 0.0:
			return kind
	return COMUM


## Num bioma, os tipos dele entram aos poucos (um a cada 35 s) e passam a dominar a horda.
static func _with_biome(weights: PackedFloat32Array, t: float) -> PackedFloat32Array:
	var all := PackedFloat32Array(weights)
	all.resize(count())
	for kind in COUNT:
		if kind != CHEFE:
			all[kind] *= 0.5
	for n in biome_kinds.size():
		var kind := biome_kinds[n]
		var start := 15.0 + 35.0 * n
		if t < start:
			continue
		var heavy := base_of(kind) in [RESISTENTE, INVOCADOR, TECELAO]
		var top := 0.15 if heavy else 0.55
		all[kind] = top * clampf((t - start) / 180.0, 0.1, 1.0)
	return all
