class_name ChestOffers
extends LevelUpOffers
## Conteúdo de um baú aberto, mostrado no mesmo painel de cartões do level-up (um toque).
## Raridades: comum, raro, épico e lendário; tipos: comum (no chão), evento (fenda), chefe e
## secreto. Cada baú mostra até 3 opções entre relíquia, arma (nova ou +1 nível), passiva,
## cura, Ecos e equipamento persistente (guardado no perfil no fim da partida).

const PREFIX := "bau:"
const RARITIES := ["comum", "raro", "epico", "lendario"]
const RARITY_NAMES := {"comum": "Comum", "raro": "Raro", "epico": "Épico", "lendario": "Lendário"}

var rarity := "comum"
var source := "comum"
var options := {}  ## id da opção -> {tipo, valor, nome, descricao}
var items_found: Array[Dictionary] = []  ## Equipamento a guardar no fim da partida.
var ecos_found := 0
var opened := 0
var legendary_opened := 0
var rng := RandomNumberGenerator.new()
var luck := 0.0


func _init(p_upgrades: Upgrades, p_arsenal: Arsenal, p_player: Player = null) -> void:
	super(p_upgrades, p_arsenal, p_player)
	rng.randomize()


## Raridade sorteada pela sorte: os pesos de cada nível aumentam com `luck`.
func roll_rarity(min_index: int = 0) -> String:
	var weights := [62.0, 26.0, 9.5, 2.5]
	var total := 0.0
	for i in weights.size():
		if i < min_index:
			weights[i] = 0.0
		weights[i] *= pow(1.0 + luck, i)
		total += weights[i]
	var target := rng.randf() * total
	for i in weights.size():
		target -= weights[i]
		if target < 0.0:
			return RARITIES[i]
	return "lendario"


## Prepara as opções do baú. Devolve os ids das opções.
func prepare(p_rarity: String, p_source: String) -> Array[StringName]:
	rarity = p_rarity
	source = p_source
	options.clear()
	opened += 1
	if rarity == "lendario":
		legendary_opened += 1
	var tier := RARITIES.find(rarity)
	var ids: Array[StringName] = []
	var relic := _pick_relic(tier)
	if relic != "":
		ids.append(_add("reliquia", relic))
	var weapon_ids := valid_ids().filter(
		func(id: StringName) -> bool: return WeaponCatalog.is_weapon(id)
	)
	if not weapon_ids.is_empty():
		ids.append(_add("arma", String(weapon_ids[rng.randi() % weapon_ids.size()])))
	if tier >= 2 or source == "chefe" or source == "secreto":
		var item := Equipment.roll_item(rng, luck, maxi(tier - 1, 0))
		ids.append(_add("equipamento", item))
	var passives := valid_ids().filter(
		func(id: StringName) -> bool: return kind_of(id) == KIND_PASSIVE
	)
	if ids.size() < 3 and not passives.is_empty():
		ids.append(_add("passiva", String(passives[rng.randi() % passives.size()])))
	if ids.size() < 3:
		ids.append(_add("cura", 30.0 + 20.0 * tier))
	if ids.size() < 3:
		ids.append(_add("ecos", 5 + 10 * tier))
	return ids.slice(0, 3)


func _pick_relic(tier: int) -> String:
	if loadout == null or loadout.relics.size() >= loadout.relic_slots:
		return ""
	var pool: Array[String] = []
	for r: Dictionary in ContentDB.list("reliquias"):
		var r_tier := ["comum", "raro", "epico", "lendario"].find(String(r.raridade))
		if r_tier <= tier and loadout.can_add_relic(String(r.id)):
			pool.append(String(r.id))
	return pool[rng.randi() % pool.size()] if not pool.is_empty() else ""


func _add(kind: String, value: Variant) -> StringName:
	var id := StringName("%s%d" % [PREFIX, options.size()])
	options[id] = {"tipo": kind, "valor": value}
	return id


func option(id: StringName) -> Dictionary:
	return options.get(id, {})


func kind_of(id: StringName) -> String:
	if options.has(id):
		return "bau_" + String(options[id].tipo)
	return super(id)


func is_valid(id: StringName) -> bool:
	if options.has(id):
		return true
	return super(id)


func can_reroll() -> bool:
	return false


func can_banish(_id: StringName) -> bool:
	return false


## Aplica a opção escolhida.
func apply(id: StringName, p_player: Player, bolt: AutoWeapon) -> bool:
	var o := option(id)
	if o.is_empty():
		return super(id, p_player, bolt)
	match String(o.tipo):
		"reliquia":
			return loadout.add_relic(String(o.valor))
		"arma":
			return arsenal.advance(StringName(o.valor))
		"passiva":
			return upgrades.apply(StringName(o.valor), p_player, bolt)
		"cura":
			p_player.heal(float(o.valor))
			return true
		"ecos":
			ecos_found += int(o.valor)
			return true
		"equipamento":
			items_found.append(o.valor)
			return true
	return false


func tag_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	var head := "BAÚ %s" % String(RARITY_NAMES.get(rarity, "")).to_upper()
	match String(o.tipo):
		"reliquia":
			return head + " · RELÍQUIA"
		"arma":
			var weapon_id := StringName(o.valor)
			return head + (" · ARMA Nv. %d" % (arsenal.level(weapon_id) + 1))
		"equipamento":
			return head + " · EQUIPAMENTO " + String(Equipment.rarity(o.valor.raridade).nome).to_upper()
		"passiva":
			return head + " · PASSIVA"
	return head


func name_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	match String(o.tipo):
		"reliquia":
			return String(ContentDB.entry("reliquias", String(o.valor)).nome)
		"arma":
			return WeaponCatalog.definition(StringName(o.valor)).name
		"passiva":
			return Upgrades.definition(StringName(o.valor)).name
		"equipamento":
			return String(o.valor.nome)
		"cura":
			return "Poção do Eco"
		"ecos":
			return "Bolsa de Ecos"
	return ""


func description_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	match String(o.tipo):
		"reliquia":
			return String(ContentDB.entry("reliquias", String(o.valor)).descricao)
		"arma":
			return WeaponCatalog.definition(StringName(o.valor)).description
		"passiva":
			return Upgrades.definition(StringName(o.valor)).description
		"equipamento":
			return "Fica no seu inventário depois da partida."
		"cura":
			return "Recupera %d de vida." % int(o.valor)
		"ecos":
			return "+%d Ecos no fim da partida." % int(o.valor)
	return ""


func detail_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	match String(o.tipo):
		"arma":
			return WeaponCatalog.describe_change(StringName(o.valor), arsenal.level(StringName(o.valor)))
		"passiva":
			return upgrades.describe_next(StringName(o.valor))
		"equipamento":
			return Equipment.describe(o.valor)
	return ""
