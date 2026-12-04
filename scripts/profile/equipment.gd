class_name Equipment
extends RefCounted
## Equipamento persistente: gerado por espaço + raridade + afixos (res://data/equipamentos.json),
## ou peças únicas fixas (que podem pertencer a conjuntos). Os atributos somam na fonte
## "equipamento" da ficha, com bônus de conjunto por número de peças equipadas.


static func rarities() -> Array:
	return ContentDB.list("raridades")


static func rarity(id: String) -> Dictionary:
	return ContentDB.entry("raridades", id)


static func rarity_index(id: String) -> int:
	var list := rarities()
	for i in list.size():
		if list[i].id == id:
			return i
	return 0


## Sorteia a raridade. `luck` (sorte) desloca o peso para as raridades altas;
## `min_index` garante uma raridade mínima (baús de chefe, por exemplo).
static func roll_rarity(
	rng: RandomNumberGenerator, luck: float = 0.0, min_index: int = 0
) -> String:
	var list := rarities()
	var weights := PackedFloat32Array()
	var total := 0.0
	for i in list.size():
		var w := 0.0 if i < min_index else float(list[i].peso) * pow(1.0 + maxf(luck, 0.0), i)
		weights.append(w)
		total += w
	var target := rng.randf() * total
	for i in list.size():
		target -= weights[i]
		if target < 0.0:
			return String(list[i].id)
	return String(list[list.size() - 1].id)


## Um item novo (sem uid: o perfil atribui ao guardar).
static func roll_item(
	rng: RandomNumberGenerator, luck: float = 0.0, min_index: int = 0, slot: String = ""
) -> Dictionary:
	var rarity_id := roll_rarity(rng, luck, min_index)
	if rarity_id == "lendario" and rng.randf() < 0.5:
		var uniques := ContentDB.list("unicos")
		if not uniques.is_empty():
			var u: Dictionary = uniques[rng.randi() % uniques.size()]
			return {
				"espaco": String(u.espaco),
				"raridade": "lendario",
				"nome": String(u.nome),
				"unico": String(u.id),
				"conjunto": String(u.get("conjunto", "")),
				"afixos": []
			}
	var slots := ContentDB.list("espacos")
	var slot_data: Dictionary = ContentDB.entry("espacos", slot)
	if slot_data.is_empty():
		slot_data = slots[rng.randi() % slots.size()]
	var affixes := ContentDB.list("afixos")
	var chosen: Array = []
	var count := int(rarity(rarity_id).afixos)
	var pool := affixes.duplicate()
	while chosen.size() < count and not pool.is_empty():
		var k := rng.randi() % pool.size()
		chosen.append(String(pool[k].id))
		pool.remove_at(k)
	var item_name := String(slot_data.nome)
	if not chosen.is_empty():
		item_name += " " + String(chosen[0]).replace("_", " ")
	return {
		"espaco": String(slot_data.id),
		"raridade": rarity_id,
		"nome": item_name,
		"unico": "",
		"conjunto": "",
		"afixos": chosen
	}


## Atributos de um item.
static func stats_of(item: Dictionary) -> Dictionary:
	var out := {}
	var power := float(rarity(String(item.get("raridade", "comum"))).get("poder", 1.0))
	if String(item.get("unico", "")) != "":
		var unique := ContentDB.entry("unicos", String(item.unico))
		for key: String in unique.get("atributos", {}):
			out[key] = float(unique.atributos[key])
		return out
	var slot := ContentDB.entry("espacos", String(item.get("espaco", "")))
	for key: String in slot.get("base", {}):
		out[key] = float(slot.base[key]) * power
	for affix_id: Variant in item.get("afixos", []):
		var affix := ContentDB.entry("afixos", String(affix_id))
		if affix.is_empty():
			continue
		var key := String(affix.atributo)
		out[key] = float(out.get(key, 0.0)) + float(affix.valor) * power
	return out


## Soma dos itens equipados mais os bônus de conjunto.
static func equipped_stats(items: Array) -> Dictionary:
	var out := {}
	var sets := {}
	for item: Dictionary in items:
		var stats := stats_of(item)
		for key: String in stats:
			out[key] = float(out.get(key, 0.0)) + float(stats[key])
		var set_id := String(item.get("conjunto", ""))
		if set_id != "":
			sets[set_id] = int(sets.get(set_id, 0)) + 1
	for set_id: String in sets:
		var bonus: Dictionary = ContentDB.entry("conjuntos", set_id).get("bonus", {})
		for pieces: String in bonus:
			if int(sets[set_id]) >= int(pieces):
				for key: String in bonus[pieces]:
					out[key] = float(out.get(key, 0.0)) + float(bonus[pieces][key])
	return out


static func salvage_value(item: Dictionary) -> int:
	return 2 + 3 * rarity_index(String(item.get("raridade", "comum")))


static func describe(item: Dictionary) -> String:
	var text := describe_attributes(stats_of(item))
	var unique := ContentDB.entry("unicos", String(item.get("unico", "")))
	if not unique.get("efeitos", []).is_empty():
		text += " · " + String(unique.descricao)
	return text


## "dano +10%, armadura +3" para qualquer dicionário de atributos.
static func describe_attributes(stats: Dictionary) -> String:
	var parts: Array[String] = []
	for key: String in stats:
		var v := float(stats[key])
		var flat := (
			key in ["armadura", "escudo", "espinhos", "regeneracao", "projeteis", "invocacoes"]
		)
		parts.append(
			(
				"%s +%s"
				% [
					key.replace("_", " "),
					str(snappedf(v, 0.1)) if flat else "%d%%" % roundi(v * 100)
				]
			)
		)
	return ", ".join(parts)


## Efeitos que mudam regras (0.9-alpha): só os únicos equipados têm "efeitos".
static func equipped_effects(items: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Dictionary in items:
		var unique_id := String(item.get("unico", ""))
		if unique_id != "":
			for e: Dictionary in ContentDB.entry("unicos", unique_id).get("efeitos", []):
				out.append(e)
	return out
