class_name ChestOffers
extends LevelUpOffers
## Conteúdo de um baú aberto, mostrado no mesmo painel de cartões do level-up (um toque).
## Raridades: comum, raro, épico e lendário; tipos: comum (no chão), evento (fenda), chefe e
## secreto. Cada baú mostra até 3 opções entre relíquia, arma (nova ou +1 nível), passiva,
## cura, Ecos e equipamento persistente (guardado no perfil no fim da partida).
##
## Baú de elite (0.6-alpha, fonte "elite_<tipo>"): três escolhas de natureza diferente, não
## só números maiores: uma essência do tipo do elite (ou, sem espaço, o Eco da elite, que
## enche o recurso da classe), uma arma que já tem +1 nível e um equipamento persistente.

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
var mechanics: ClassMechanics
var reward_multiplier := 1.0  ## Dificuldade e maldições: mais risco, baú de elite melhor.
var elite_opened := 0
## Relíquias de região (0.7-alpha, "regiao" na relíquia): só saem no baú da região
## (fonte "regiao") ou, depois de liberadas no perfil, em qualquer baú.
var region_relic := ""  ## Relíquia da região desta partida ("" = nenhuma).
var unlocked_relics: Array = []  ## Relíquias de região já liberadas no perfil.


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


## Raridade do baú de elite: raro; épico com recompensa de 1,3 ou mais (Lenda, maldições).
func elite_rarity() -> String:
	return "epico" if reward_multiplier >= 1.3 else "raro"


## Prepara as opções do baú. Devolve os ids das opções.
func prepare(p_rarity: String, p_source: String) -> Array[StringName]:
	rarity = p_rarity
	source = p_source
	options.clear()
	opened += 1
	if rarity == "lendario":
		legendary_opened += 1
	var tier := RARITIES.find(rarity)
	if source.begins_with("elite_"):
		elite_opened += 1
		return _prepare_elite(tier, source.substr(6))
	var ids: Array[StringName] = []
	var relic := _pick_relic(tier)
	if source == "regiao" and loadout and loadout.can_add_relic(region_relic):
		relic = region_relic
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


func _prepare_elite(tier: int, elite: String) -> Array[StringName]:
	var ids: Array[StringName] = []
	var pool: Array[String] = loadout.build.essence_pool(elite) if loadout else []
	if not pool.is_empty():
		ids.append(_add("essencia", pool[rng.randi() % pool.size()]))
	elif mechanics and mechanics.is_active():
		ids.append(_add("carga", 1.0))
	var owned := valid_ids().filter(
		func(id: StringName) -> bool: return kind_of(id) == KIND_WEAPON_UP
	)
	if owned.is_empty():
		owned = valid_ids().filter(func(id: StringName) -> bool: return WeaponCatalog.is_weapon(id))
	if not owned.is_empty():
		ids.append(_add("arma", String(owned[rng.randi() % owned.size()])))
	ids.append(_add("equipamento", Equipment.roll_item(rng, luck, tier)))
	if ids.size() < 3:
		ids.append(_add("cura", 40.0 + 20.0 * tier))
	return ids.slice(0, 3)


## Título do painel: "Baú raro", "Baú de elite · Épico", "Baú do chefe · Lendário".
func title() -> String:
	var name := String(RARITY_NAMES.get(rarity, ""))
	if source.begins_with("elite_"):
		return "Baú de elite · %s" % name
	match source:
		"chefe":
			return "Baú do chefe · %s" % name
		"evento":
			return "Baú da Fenda · %s" % name
		"regiao":
			return "Baú regional · %s" % name
		"desafio":
			return "Baú do desafio · %s" % name
	return "Baú %s" % name.to_lower()


## De onde veio e o que a raridade garante, em texto.
func subtitle() -> String:
	var origin := "Escolha 1 de %d" % options.size()
	if source.begins_with("elite_"):
		origin = "Do elite %s · escolha 1" % source.substr(6)
	var tier := RARITIES.find(rarity)
	var extra: Array[String] = ["relíquia até %s" % String(RARITY_NAMES[rarity]).to_lower()]
	if tier >= 2:
		extra.append("equipamento garantido")
	return "%s · %s" % [origin, ", ".join(extra)]


func _pick_relic(tier: int) -> String:
	if loadout == null or loadout.relics.size() >= loadout.relic_slots:
		return ""
	var pool: Array[String] = []
	for r: Dictionary in ContentDB.list("reliquias"):
		var r_tier := ["comum", "raro", "epico", "lendario"].find(String(r.raridade))
		var regional := String(r.get("regiao", "")) != ""
		if regional and not unlocked_relics.has(String(r.id)):
			continue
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
	var value: Variant = o.valor
	var ok := true
	match String(o.tipo):
		"reliquia":
			ok = loadout.add_relic(String(value))
		"arma":
			ok = arsenal.advance(StringName(value))
		"passiva":
			ok = upgrades.apply(StringName(value), p_player, bolt)
		"cura":
			p_player.heal(float(value))
		"ecos":
			ecos_found += int(value)
		"equipamento":
			items_found.append(value)
		"essencia":
			ok = loadout.build.add_essence(String(value))
		"carga":
			if mechanics:
				mechanics.add_fraction(float(value))
		_:
			ok = false
	return ok


func tag_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	var head := "BAÚ %s" % String(RARITY_NAMES.get(rarity, "")).to_upper()
	if source.begins_with("elite_"):
		head = "BAÚ DE ELITE"
	var suffix := ""
	match String(o.tipo):
		"essencia":
			var used := loadout.build.essences.size() + 1
			suffix = " · ESSÊNCIA %d/%d" % [used, RunBuild.ESSENCE_SLOTS]
		"carga":
			suffix = " · ECO DA ELITE"
		"reliquia":
			suffix = " · RELÍQUIA"
		"arma":
			suffix = " · ARMA Nv. %d" % (arsenal.level(StringName(o.valor)) + 1)
		"equipamento":
			suffix = " · EQUIPAMENTO " + String(Equipment.rarity(o.valor.raridade).nome).to_upper()
		"passiva":
			suffix = " · PASSIVA"
	return head + suffix


func name_of(id: StringName) -> String:
	var o := option(id)
	return super(id) if o.is_empty() else String(_texts(o)[0])


func description_of(id: StringName) -> String:
	var o := option(id)
	return super(id) if o.is_empty() else String(_texts(o)[1])


## [nome, descrição] de uma opção do baú.
func _texts(o: Dictionary) -> Array:
	var value: Variant = o.valor
	var texts := ["", ""]
	match String(o.tipo):
		"reliquia":
			var relic := ContentDB.entry("reliquias", String(value))
			texts = [relic.nome, relic.descricao]
		"arma":
			var weapon := WeaponCatalog.definition(StringName(value))
			texts = [weapon.name, weapon.description]
		"passiva":
			var passive := Upgrades.definition(StringName(value))
			texts = [passive.name, passive.description]
		"equipamento":
			texts = [value.nome, "Fica no seu inventário depois da partida."]
		"cura":
			texts = ["Poção do Eco", "Recupera %d de vida." % int(value)]
		"essencia":
			var essence := ContentDB.entry("essencias", String(value))
			texts = [essence.nome, essence.descricao]
		"carga":
			var ability := mechanics.ability_name() if mechanics else ""
			texts = ["Eco da elite", "Enche o recurso da classe agora: %s." % ability]
		"ecos":
			texts = ["Bolsa de Ecos", "+%d Ecos no fim da partida." % int(value)]
	return texts


func detail_of(id: StringName) -> String:
	var o := option(id)
	if o.is_empty():
		return super(id)
	match String(o.tipo):
		"arma":
			return (
				WeaponCatalog.describe_change(
					StringName(o.valor), arsenal.level(StringName(o.valor))
				)
				+ synergy_hint(StringName(o.valor))
			)
		"passiva":
			return upgrades.describe_next(StringName(o.valor))
		"equipamento":
			return Equipment.describe(o.valor)
		"essencia":
			return Equipment.describe_attributes(
				ContentDB.entry("essencias", String(o.valor)).get("atributos", {})
			)
	return ""
