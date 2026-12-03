class_name PlayerProfile
extends RefCounted
## Progresso permanente além dos Ecos (seção "perfil" do save, versão 2):
## desbloqueios (classes, biomas, cosméticos), maestria por classe, conquistas, bestiário,
## relíquias vistas, contadores, inventário e equipamento persistentes, cosmético ativo e a
## última escolha do menu. Campos desconhecidos são mantidos ao salvar.
##
## O inventário persistente fica aqui; o inventário temporário da partida (armas, passivas,
## relíquias) fica no Arsenal, no Upgrades e no RunLoadout e some no fim da partida.

const MASTERY_PER_LEVEL := 100
const MAX_MASTERY := 10
const LISTS := ["classes", "biomas", "cosmeticos", "conquistas", "reliquias_vistas"]

var data := {}


static func from_dict(source: Variant) -> PlayerProfile:
	var profile := PlayerProfile.new()
	profile.data = source.duplicate(true) if source is Dictionary else {}
	profile._sanitize()
	return profile


func _sanitize() -> void:
	for key in LISTS:
		var value: Variant = data.get(key, [])
		var clean: Array = []
		if value is Array:
			for item: Variant in value:
				if item is String and not clean.has(item):
					clean.append(item)
		data[key] = clean
	for key in ["maestria", "bestiario", "contadores", "equipado", "escolha"]:
		if not (data.get(key) is Dictionary):
			data[key] = {}
	if not (data.get("inventario") is Array):
		data["inventario"] = []
	var items: Array = []
	for item: Variant in data.inventario:
		if item is Dictionary and item.has("uid") and item.has("espaco"):
			items.append(item)
	data.inventario = items
	if not (data.get("proximo_uid") is float or data.get("proximo_uid") is int):
		data["proximo_uid"] = 1
	if not (data.get("cosmetico") is String):
		data["cosmetico"] = "cor_padrao"
	for c: Dictionary in ContentDB.list("classes"):
		if c.desbloqueio.get("tipo", "") == "livre" and not data.classes.has(c.id):
			data.classes.append(String(c.id))
	for b: Dictionary in ContentDB.list("biomas"):
		if b.desbloqueio.get("tipo", "") == "livre" and not data.biomas.has(b.id):
			data.biomas.append(String(b.id))
	if not data.cosmeticos.has("cor_padrao"):
		data.cosmeticos.append("cor_padrao")


func to_dict() -> Dictionary:
	return data.duplicate(true)


# ---------------------------------------------------------------- desbloqueios


func is_unlocked(list: String, id: String) -> bool:
	return data.get(list, []).has(id)


func unlock(list: String, id: String) -> bool:
	if is_unlocked(list, id):
		return false
	data[list].append(id)
	return true


## Classe: custo em Ecos (0 = livre ou já desbloqueada).
static func class_cost(id: String) -> int:
	var unlock_rule: Dictionary = ContentDB.entry("classes", id).get("desbloqueio", {})
	return int(unlock_rule.get("custo", 0)) if unlock_rule.get("tipo", "") == "ecos" else 0


## Bioma: liberado ao vencer o bioma anterior.
func refresh_biome_unlocks() -> Array[String]:
	var opened: Array[String] = []
	for b: Dictionary in ContentDB.list("biomas"):
		var rule: Dictionary = b.desbloqueio
		if rule.get("tipo", "") == "vitorias" and counter("vitoria_bioma_" + String(rule.bioma)) > 0:
			if unlock("biomas", String(b.id)):
				opened.append(String(b.id))
	return opened


# ---------------------------------------------------------------- maestria e contadores


func mastery_xp(class_id: String) -> int:
	return int(data.maestria.get(class_id, 0))


func mastery_level(class_id: String) -> int:
	return mini(MAX_MASTERY, mastery_xp(class_id) / MASTERY_PER_LEVEL)


## Maestria ganha numa partida: 1 a cada 10 s, 1 a cada 50 abates e 30 por vitória.
static func mastery_reward(seconds: float, kills: int, won: bool) -> int:
	return int(seconds / 10.0) + int(kills / 50.0) + (30 if won else 0)


func add_mastery(class_id: String, amount: int) -> void:
	if class_id != "":
		data.maestria[class_id] = mastery_xp(class_id) + maxi(amount, 0)


func counter(key: String) -> int:
	var value: Variant = data.contadores.get(key, 0)
	return int(value) if value is float or value is int else 0


func add_counter(key: String, amount: int = 1) -> void:
	data.contadores[key] = counter(key) + amount


func set_max_counter(key: String, value: int) -> void:
	data.contadores[key] = maxi(counter(key), value)


func see_relic(id: String) -> void:
	unlock("reliquias_vistas", id)


func record_enemy(enemy_id: String, amount: int = 1) -> void:
	data.bestiario[enemy_id] = int(data.bestiario.get(enemy_id, 0)) + amount


func bestiary_count() -> int:
	return data.bestiario.size()


func bestiary_kills(enemy_id: String) -> int:
	return int(data.bestiario.get(enemy_id, 0))


# ---------------------------------------------------------------- inventário persistente


func items() -> Array:
	return data.inventario


func add_item(item: Dictionary) -> bool:
	var limit := int(ContentDB.table("inventario_max") if ContentDB.table("inventario_max") else 60)
	if data.inventario.size() >= limit:
		return false
	var stored := item.duplicate(true)
	stored["uid"] = int(data.proximo_uid)
	data.proximo_uid = int(data.proximo_uid) + 1
	data.inventario.append(stored)
	return true


func item_by_uid(uid: int) -> Dictionary:
	for item: Dictionary in data.inventario:
		if int(item.uid) == uid:
			return item
	return {}


func equip(uid: int) -> bool:
	var item := item_by_uid(uid)
	if item.is_empty():
		return false
	data.equipado[String(item.espaco)] = uid
	return true


func unequip(slot: String) -> void:
	data.equipado.erase(slot)


func equipped_items() -> Array:
	var out: Array = []
	for slot: String in data.equipado:
		var item := item_by_uid(int(data.equipado[slot]))
		if not item.is_empty():
			out.append(item)
	return out


## Remove um item (e tira do espaço se estiver equipado). Devolve Ecos pela reciclagem.
func salvage(uid: int) -> int:
	var item := item_by_uid(uid)
	if item.is_empty():
		return 0
	for slot: String in data.equipado.keys():
		if int(data.equipado[slot]) == uid:
			data.equipado.erase(slot)
	data.inventario.erase(item)
	return Equipment.salvage_value(item)
