class_name StatSheet
extends RefCounted
## Ficha de atributos do jogador na partida, somada por fontes nomeadas (personagem, classe,
## subclasse, passivas, relíquias, equipamento, permanente, temporário...). Cada fonte é um
## dicionário atributo -> valor. O valor final de um atributo é a soma de todas as fontes.
##
## Atributos em fração (0,1 = +10%): dano, dano_<elemento>, area, cadencia, duracao, critico,
## dano_critico, vida_max, reducao_dano, roubo_vida, esquiva_chance, velocidade, sorte, ima,
## xp, potencia_estado, reacao, resistencia_elemental. Em pontos: armadura, regeneração
## (vida/s), escudo, espinhos, projeteis, perfuracao, invocacoes. Lacaios (0.9-alpha, em fração):
## dano_lacaio, vida_lacaio, velocidade_lacaio (movimento e ataque) e fragmentos (ganho de almas).

signal changed

const BASE_CRIT := 0.05
const BASE_CRIT_DAMAGE := 1.5
const KEYS := [
	"dano",
	"area",
	"cadencia",
	"duracao",
	"projeteis",
	"perfuracao",
	"critico",
	"dano_critico",
	"vida_max",
	"armadura",
	"reducao_dano",
	"regeneracao",
	"roubo_vida",
	"escudo",
	"esquiva_chance",
	"velocidade",
	"sorte",
	"ima",
	"xp",
	"potencia_estado",
	"reacao",
	"invocacoes",
	"dano_lacaio",
	"vida_lacaio",
	"velocidade_lacaio",
	"fragmentos",
	"espinhos",
	"resistencia_elemental",
	"ecos"
]

var _sources := {}
var _cache := {}


static func is_known(key: String) -> bool:
	if KEYS.has(key):
		return true
	return key.begins_with("dano_") and ContentDB.element_index(key.substr(5)) >= 0


## Troca uma fonte inteira.
func set_source(source: String, values: Dictionary) -> void:
	if _sources.has(source) and _sources[source] == values:
		return
	_sources[source] = values.duplicate()
	_cache.clear()
	changed.emit()


## Soma `values` x `times` numa fonte (usado por passivas com níveis).
func add_to_source(source: String, values: Dictionary, times: float = 1.0) -> void:
	var current: Dictionary = _sources.get(source, {})
	for key: String in values:
		current[key] = float(current.get(key, 0.0)) + float(values[key]) * times
	_sources[source] = current
	_cache.clear()
	changed.emit()


func clear_source(source: String) -> void:
	if _sources.erase(source):
		_cache.clear()
		changed.emit()


func has_source(source: String) -> bool:
	return _sources.has(source)


func source(source_name: String) -> Dictionary:
	return _sources.get(source_name, {})


func value(key: String) -> float:
	if _cache.has(key):
		return _cache[key]
	var total := 0.0
	for s: String in _sources:
		total += float(_sources[s].get(key, 0.0))
	_cache[key] = total
	return total


## Multiplicador de dano de um elemento: 1 + dano + dano_<elemento>.
func damage_multiplier(element: String) -> float:
	return maxf(0.1, 1.0 + value("dano") + value("dano_" + element))


func crit_chance() -> float:
	return clampf(BASE_CRIT + value("critico"), 0.0, 1.0)


func crit_multiplier() -> float:
	return BASE_CRIT_DAMAGE + value("dano_critico")


## Todos os atributos diferentes de zero (para a interface e os testes).
func totals() -> Dictionary:
	var out := {}
	for s: String in _sources:
		for key: String in _sources[s]:
			out[key] = value(key)
	return out
