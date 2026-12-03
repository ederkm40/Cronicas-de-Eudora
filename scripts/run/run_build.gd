class_name RunBuild
extends RefCounted
## A build da partida além da ficha: armas de dados (para as sinergias), essências de elite
## e sinergias ativas. O RunLoadout transforma isto em fontes da ficha ("essencias" e
## "sinergias") e em efeitos.

signal synergy_activated(id: String)
signal changed

const ESSENCE_SLOTS := 3

var loadout: RunLoadout
var weapons: Array = []  ## [{id, level, evolved}] das armas de dados.
var essences: Array[String] = []
var synergies: Array[String] = []
var activated_log: Array[String] = []  ## Sinergias na ordem em que ativaram.


func state() -> Dictionary:
	return {
		"class_id": loadout.class_id if loadout else "",
		"subclass_id": loadout.subclass_id if loadout else "",
		"weapons": weapons,
		"relics": loadout.relics if loadout else [],
		"essences": essences,
	}


func set_weapons(list: Array) -> void:
	weapons = list.duplicate()
	refresh()


## Recalcula as sinergias. Avisa as novas e emite `changed` se algo mudou.
func refresh() -> void:
	if loadout == null or not loadout.has_class():
		return
	var now := BuildSynergies.active(state())
	if now == synergies:
		return
	for id in now:
		if not synergies.has(id):
			activated_log.append(id)
			synergy_activated.emit(id)
	synergies = now
	changed.emit()


func can_add_essence(id: String) -> bool:
	return (
		essences.size() < ESSENCE_SLOTS
		and not essences.has(id)
		and ContentDB.has_entry("essencias", id)
	)


func add_essence(id: String) -> bool:
	if not can_add_essence(id):
		return false
	essences.append(id)
	changed.emit()
	refresh()
	return true


## Essências que um elite do tipo `elite` ("veloz", "blindado", "gerador") pode oferecer.
func essence_pool(elite: String) -> Array[String]:
	var out: Array[String] = []
	for e: Dictionary in ContentDB.list("essencias"):
		if String(e.elite) == elite and can_add_essence(String(e.id)):
			out.append(String(e.id))
	return out


func essence_attributes() -> Dictionary:
	var totals := {}
	for id in essences:
		var attrs: Dictionary = ContentDB.entry("essencias", id).get("atributos", {})
		for key: String in attrs:
			totals[key] = float(totals.get(key, 0.0)) + float(attrs[key])
	return totals


## Efeitos das essências e das sinergias ativas (os mesmos tipos das classes).
func effects() -> Array:
	var out: Array = []
	for id in essences:
		out.append_array(ContentDB.entry("essencias", id).get("efeitos", []))
	for id in synergies:
		out.append_array(BuildSynergies.data(id).get("efeitos", []))
	return out
