class_name BuildSynergies
extends RefCounted
## Sinergias de build (res://data/builds.json): combinações de classe, subclasse, elementos e
## comportamentos das armas de dados, relíquias, essências e evoluções que, juntas, dão
## atributos e efeitos. Avaliação pura (sem estado): recebe a "build" e devolve os ids ativos.
##
## Build: {class_id, subclass_id, weapons: [{id, evolved}], relics: [...], essences: [...]}


static func all() -> Array:
	return ContentDB.list("sinergias")


static func data(id: String) -> Dictionary:
	return ContentDB.entry("sinergias", id)


## Contagens da build: armas por elemento e por comportamento, elementos distintos e evoluções.
static func counts(build: Dictionary) -> Dictionary:
	var elements := {}
	var behaviors := {}
	var evolved := 0
	for w: Dictionary in build.get("weapons", []):
		var weapon := ContentDB.entry("armas", String(w.id))
		if weapon.is_empty():
			continue
		var element := String(weapon.elemento)
		var behavior := String(weapon.comportamento)
		elements[element] = int(elements.get(element, 0)) + 1
		behaviors[behavior] = int(behaviors.get(behavior, 0)) + 1
		if bool(w.get("evolved", false)):
			evolved += 1
	return {"elementos": elements, "comportamentos": behaviors, "evolucoes": evolved}


static func is_met(synergy: Dictionary, build: Dictionary, c: Dictionary = {}) -> bool:
	if c.is_empty():
		c = counts(build)
	var req: Dictionary = synergy.get("requisitos", {})
	if req.has("classe") and not Array(req.classe).has(String(build.get("class_id", ""))):
		return false
	if req.has("subclasse") and not Array(req.subclasse).has(String(build.get("subclass_id", ""))):
		return false
	for table: String in ["elementos", "comportamentos"]:
		for key: String in req.get(table, {}):
			if int(c[table].get(key, 0)) < int(req[table][key]):
				return false
	if int(req.get("elementos_distintos", 0)) > c.elementos.size():
		return false
	if int(req.get("evolucoes", 0)) > int(c.evolucoes):
		return false
	if int(req.get("reliquias", 0)) > Array(build.get("relics", [])).size():
		return false
	if int(req.get("essencias", 0)) > Array(build.get("essences", [])).size():
		return false
	return true


static func active(build: Dictionary) -> Array[String]:
	var c := counts(build)
	var out: Array[String] = []
	for s: Dictionary in all():
		if is_met(s, build, c):
			out.append(String(s.id))
	return out


## O que falta para uma sinergia, em texto curto ("falta: 1 arma de fogo"). Vazio se ativa
## ou se depende de classe/subclasse que a build não tem.
static func missing_text(synergy: Dictionary, build: Dictionary) -> String:
	var req: Dictionary = synergy.get("requisitos", {})
	if req.has("classe") and not Array(req.classe).has(String(build.get("class_id", ""))):
		return ""
	if req.has("subclasse") and not Array(req.subclasse).has(String(build.get("subclass_id", ""))):
		return ""
	var c := counts(build)
	var parts: Array[String] = []
	for key: String in req.get("elementos", {}):
		var lack := int(req.elementos[key]) - int(c.elementos.get(key, 0))
		if lack > 0:
			var name := String(ContentDB.entry("elementos", key).get("nome", key)).to_lower()
			parts.append("%d arma de %s" % [lack, name])
	for key: String in req.get("comportamentos", {}):
		var lack := int(req.comportamentos[key]) - int(c.comportamentos.get(key, 0))
		if lack > 0:
			parts.append("%d de %s" % [lack, key])
	return ("falta: " + ", ".join(parts)) if not parts.is_empty() else ""


## Sinergias que a arma `weapon_id` ativaria se entrasse na build agora.
static func would_activate(weapon_id: String, build: Dictionary) -> Array[String]:
	var before := active(build)
	var after_build := build.duplicate()
	var list: Array = Array(build.get("weapons", [])).duplicate()
	list.append({"id": weapon_id, "evolved": false})
	after_build["weapons"] = list
	var out: Array[String] = []
	for id in active(after_build):
		if not before.has(id):
			out.append(id)
	return out


## Atributos somados das sinergias ativas.
static func attributes(ids: Array[String]) -> Dictionary:
	var totals := {}
	for id in ids:
		var attrs: Dictionary = data(id).get("atributos", {})
		for key: String in attrs:
			totals[key] = float(totals.get(key, 0.0)) + float(attrs[key])
	return totals
