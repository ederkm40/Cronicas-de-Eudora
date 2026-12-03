class_name WeaponStats
extends RefCounted
## Atributos de uma arma de dados (res://data/armas.json) num nível.
## Regra: valores do comportamento, sobrescritos pela "base" da arma; cada chave em
## "crescimento" multiplica por (1 + g x (nível - 1)); os "marcos" até o nível somam;
## a evolução multiplica ("mult") e soma ("soma").

const LABELS := {
	"dano": "Dano",
	"intervalo": "Intervalo",
	"quantidade": "Quantidade",
	"alcance": "Alcance",
	"raio": "Área",
	"perfuracao": "Perfuração",
	"raio_explosao": "Explosão",
	"golpes": "Golpes",
	"saltos": "Saltos",
	"duracao": "Duração",
	"escudo": "Escudo",
	"largura": "Largura",
	"angulo": "Ângulo",
	"cadencia": "Disparo",
	"giro": "Giro",
	"bonus_dano": "Bônus de dano",
	"reducao": "Redução",
	"velocidade": "Velocidade",
}


static func behavior(id: String) -> Dictionary:
	var weapon := ContentDB.entry("armas", id)
	return behavior_data(String(weapon.get("comportamento", "")))


static func behavior_data(behavior_id: String) -> Dictionary:
	for b: Dictionary in ContentDB.list("comportamentos"):
		if b.id == behavior_id:
			return b
	return {}


static func compute(id: String, level: int, evolved: bool = false) -> Dictionary:
	var weapon := ContentDB.entry("armas", id)
	if weapon.is_empty():
		return {}
	return compute_from(weapon, level, evolved)


## Mesma regra de `compute` para qualquer definição com "comportamento", "base",
## "crescimento", "marcos" e "evolucao" (as habilidades de classe usam o mesmo formato).
static func compute_from(weapon: Dictionary, level: int, evolved: bool = false) -> Dictionary:
	var values: Dictionary = (
		behavior_data(String(weapon.get("comportamento", ""))).get("base", {}).duplicate()
	)
	for key: String in weapon.get("base", {}):
		values[key] = float(weapon.base[key])
	var growth: Dictionary = weapon.get("crescimento", {})
	for key: String in growth:
		values[key] = float(values.get(key, 0.0)) * (1.0 + float(growth[key]) * (level - 1))
	var milestones: Dictionary = weapon.get("marcos", {})
	for at: String in milestones:
		if int(at) <= level:
			for key: String in milestones[at]:
				values[key] = float(values.get(key, 0.0)) + float(milestones[at][key])
	if evolved:
		var evo: Dictionary = weapon.get("evolucao", {})
		for key: String in evo.get("mult", {}):
			values[key] = float(values.get(key, 0.0)) * float(evo.mult[key])
		for key: String in evo.get("soma", {}):
			values[key] = float(values.get(key, 0.0)) + float(evo.soma[key])
	for key: String in values:
		values[key] = float(values[key])
	return values


static func describe_change(id: String, from_level: int) -> String:
	var next := compute(id, from_level + 1)
	if from_level == 0:
		var parts: Array[String] = []
		for key in ["dano", "intervalo", "quantidade", "raio", "alcance", "escudo"]:
			if next.has(key) and float(next[key]) != 0.0:
				parts.append("%s %s" % [LABELS[key], _fmt(key, next[key])])
		var weapon := ContentDB.entry("armas", id)
		var element := ContentDB.entry("elementos", String(weapon.get("elemento", "fisico")))
		parts.append(String(element.get("nome", "")))
		return " · ".join(parts)
	var current := compute(id, from_level)
	var changes: Array[String] = []
	for key: String in next:
		if LABELS.has(key) and absf(float(next[key]) - float(current.get(key, 0.0))) > 0.001:
			changes.append(
				"%s %s » %s" % [LABELS[key], _fmt(key, current.get(key, 0.0)), _fmt(key, next[key])]
			)
	return " · ".join(changes)


static func _fmt(key: String, value: Variant) -> String:
	var v := float(value)
	if key in ["intervalo", "duracao", "cadencia"]:
		return ("%.2f s" % v).replace(".", ",")
	if key in ["raio", "alcance", "raio_explosao", "largura"]:
		return ("%.1f m" % v).replace(".", ",")
	if key in ["bonus_dano", "reducao"]:
		return "%d%%" % roundi(v * 100.0)
	return str(roundi(v))
