class_name RunLoadout
extends Node
## O que o jogador leva para a partida e conquista nela: personagem, classe, subclasse,
## relíquias e equipamento. Monta a ficha de atributos (StatSheet), aplica a defesa no
## jogador e executa os efeitos com gatilho (ao abater, ao esquivar, ao receber dano,
## vida baixa, a cada N abates, ao acertar, executar).
##
## A subclasse é escolhida no nível SUBCLASS_LEVEL, na própria tela de level-up.
##
## 0.6-alpha: essências de elite e sinergias (RunBuild) entram como fontes da ficha e
## efeitos; "postura" dá atributos parado ou em movimento; os efeitos do tipo "habilidade"
## e "ganho_de_carga" são executados pelo ClassMechanics (sinal `effects_changed`).

signal relic_added(id: String)
signal subclass_chosen(id: String)
signal effects_changed

const SUBCLASS_LEVEL := 8
const THORNS_TICK := 0.5
const MOVE_EPSILON := 0.4  ## m/s: abaixo disto o jogador está parado (postura).
## Ganho por nível das explosões "ao abater/ao receber dano" (0.6: era 0,08; na horda densa
## a explosão crescia em bola de neve e chegou a 39% do dano do Mago na simulação).
const BURST_GROWTH_PER_LEVEL := 0.05

var sheet := StatSheet.new()
var player: Player
var enemies: EnemyManager
var skills: SkillRuntime
var arsenal: Arsenal
var progression: Progression
var profile: PlayerProfile
var class_id := ""
var subclass_id := ""
var character_id := ""
var relics: Array[String] = []
var relic_slots := 3
var effects_list: Array[Dictionary] = []
var equipment_effects: Array[Dictionary] = []  ## Efeitos dos únicos equipados (0.9-alpha).
var kills := 0
var triggered := {}  ## Gatilhos disparados por tipo (estatística e testes).
var build := RunBuild.new()
var stance := ""  ## "parado" ou "movendo" (atributos de postura ativos).

var _cooldowns := {}
var _thorns_timer := 0.0
var _low_hp_active := false
var _last_position := Vector3.ZERO
var _in_burst := false  ## Abates causados por uma explosão de gatilho não disparam outra.
var _speed := 0.0


static func class_data(id: String) -> Dictionary:
	return ContentDB.entry("classes", id)


## Dados de uma subclasse (procura em todas as classes).
static func subclass_data(id: String) -> Dictionary:
	for c: Dictionary in ContentDB.list("classes"):
		for s: Dictionary in c.subclasses:
			if s.id == id:
				return s
	return {}


static func class_of_subclass(id: String) -> String:
	for c: Dictionary in ContentDB.list("classes"):
		for s: Dictionary in c.subclasses:
			if s.id == id:
				return String(c.id)
	return ""


## Monta a ficha. `permanent` = bônus permanentes; `equipment` = atributos do equipamento.
func setup(
	p_character: String, p_class: String, permanent: Dictionary = {}, equipment: Dictionary = {}
) -> void:
	character_id = p_character
	class_id = p_class
	var character := ContentDB.entry("personagens", character_id)
	sheet.set_source("personagem", character.get("atributos", {}))
	var data := class_data(class_id)
	var class_attrs: Dictionary = data.get("atributos", {}).duplicate()
	for key: String in data.get("passiva", {}).get("atributos", {}):
		class_attrs[key] = float(class_attrs.get(key, 0.0)) + float(data.passiva.atributos[key])
	sheet.set_source("classe", class_attrs)
	sheet.set_source("permanente", permanent)
	sheet.set_source("equipamento", equipment)
	build.loadout = self
	if not build.changed.is_connected(_on_build_changed):
		build.changed.connect(_on_build_changed)
	_rebuild_effects()


func has_class() -> bool:
	return class_id != ""


func starting_weapon() -> StringName:
	var data := class_data(class_id)
	return StringName(data.arma_inicial) if not data.is_empty() else WeaponCatalog.BOLT


## As opções de subclasse ("subclasse:<id>") quando chega a hora de escolher; senão, vazio.
func subclass_choices() -> Array[StringName]:
	var out: Array[StringName] = []
	if class_id == "" or subclass_id != "" or progression == null:
		return out
	if progression.level < SUBCLASS_LEVEL:
		return out
	for s: Dictionary in class_data(class_id).subclasses:
		if is_subclass_unlocked(String(s.id)):
			out.append(StringName(LevelUpOffers.SUBCLASS_PREFIX + String(s.id)))
	return out


func is_subclass_unlocked(id: String) -> bool:
	var needed := int(subclass_data(id).get("desbloqueio", {}).get("maestria", 0))
	var level := profile.mastery_level(class_id) if profile else 0
	return level >= needed


func choose_subclass(id: String) -> bool:
	var data := subclass_data(id)
	if data.is_empty() or class_of_subclass(id) != class_id or subclass_id != "":
		return false
	subclass_id = id
	sheet.set_source("subclasse", data.get("atributos", {}))
	_rebuild_effects()
	build.refresh()
	if arsenal:
		var signature := StringName(data.arma_assinatura)
		if not arsenal.owns(signature):
			arsenal.max_slots += 1  # a assinatura não ocupa um espaço já prometido
		arsenal.advance(signature)
	subclass_chosen.emit(id)
	return true


## Peso de uma arma nova nas ofertas: afins da classe aparecem mais.
func affinity(weapon_id: StringName) -> float:
	var data := class_data(class_id)
	if data.is_empty():
		return 1.0
	if data.armas_afins.has(String(weapon_id)):
		return 1.6
	var element := String(WeaponCatalog.definition(weapon_id).get("element", ""))
	if data.elementos.has(element):
		return 0.8
	return 0.3


func passive_affinity(id: StringName) -> float:
	var key := String(id)
	if key.begins_with("afinidade_"):
		var element := key.substr(10)
		return 0.9 if class_data(class_id).get("elementos", []).has(element) else 0.2
	return 0.8


# ---------------------------------------------------------------- relíquias


## Relíquia cabe e serve: algumas são de uma classe só ("classes", 0.7-alpha).
func can_add_relic(id: String) -> bool:
	if relics.size() >= relic_slots or relics.has(id) or not ContentDB.has_entry("reliquias", id):
		return false
	var only: Array = ContentDB.entry("reliquias", id).get("classes", [])
	return only.is_empty() or only.has(class_id)


func add_relic(id: String) -> bool:
	if not can_add_relic(id):
		return false
	relics.append(id)
	var totals := {}
	for relic_id in relics:
		var attrs: Dictionary = ContentDB.entry("reliquias", relic_id).get("atributos", {})
		for key: String in attrs:
			totals[key] = float(totals.get(key, 0.0)) + float(attrs[key])
	sheet.set_source("reliquias", totals)
	_rebuild_effects()
	build.refresh()
	if profile:
		profile.unlock("reliquias_vistas", id)
	relic_added.emit(id)
	return true


# ---------------------------------------------------------------- efeitos


func _on_build_changed() -> void:
	sheet.set_source("essencias", build.essence_attributes())
	sheet.set_source("sinergias", BuildSynergies.attributes(build.synergies))
	_rebuild_effects()


func _rebuild_effects() -> void:
	effects_list.clear()
	effects_list.append_array(class_data(class_id).get("efeitos", []))
	effects_list.append_array(subclass_data(subclass_id).get("efeitos", []))
	for relic_id in relics:
		effects_list.append_array(ContentDB.entry("reliquias", relic_id).get("efeitos", []))
	effects_list.append_array(build.effects())
	effects_list.append_array(equipment_effects)
	stance = ""
	sheet.clear_source("postura")
	apply_to_combat()
	effects_changed.emit()


## Passa a ficha para o jogador, o motor elemental e as armas.
func apply_to_combat() -> void:
	if player:
		player.armor = sheet.value("armadura")
		player.damage_reduction = sheet.value("reducao_dano")
		player.evade_chance = sheet.value("esquiva_chance")
		player.regeneration = sheet.value("regeneracao")
		player.elemental_resist = sheet.value("resistencia_elemental")
		player.stat_shield_max = sheet.value("escudo")
		player.shield = minf(maxf(player.shield, player.stat_shield_max), player.shield_capacity())
	if enemies:
		enemies.combat.reaction_power = 1.0 + sheet.value("reacao")
		enemies.combat.state_power = 1.0 + sheet.value("potencia_estado")
		enemies.combat.state_bonus.clear()
	if skills:
		skills.on_hit_states.clear()
		skills.execute_below = 0.0
	for e in effects_list:
		match String(e.tipo):
			"potencia_estado":
				if enemies:
					var s := enemies.status.index_of(String(e.estado))
					enemies.combat.state_bonus[s] = float(e.mult)
			"ao_acertar":
				if skills:
					skills.on_hit_states.append(e)
			"executar":
				if skills:
					skills.execute_below = maxf(skills.execute_below, float(e.limite))


func on_enemy_killed(where: Vector3) -> void:
	kills += 1
	if _in_burst:
		return  # sem cascata: cada explosão "ao abater" só nasce de um abate de verdade
	for e in effects_list:
		match String(e.tipo):
			"ao_abater":
				if randf() < float(e.chance):
					_burst(e, where)
			"a_cada_abates":
				if kills % maxi(1, int(e.n)) == 0 and player:
					player.heal(float(e.cura))
					_count("a_cada_abates")


func on_dodged() -> void:
	for e in effects_list:
		if e.tipo == "ao_esquivar" and player:
			_burst(e, player.global_position)


func on_damaged(_amount: float) -> void:
	for e in effects_list:
		if e.tipo != "ao_receber_dano" or player == null:
			continue
		var key := "dano:%s" % e.get("elemento", "")
		if float(_cooldowns.get(key, 0.0)) > 0.0:
			continue
		_cooldowns[key] = float(e.get("recarga", 2.0))
		_burst(e, player.global_position)


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"classe", clock)


func _tick(delta: float) -> void:
	for key in _cooldowns.keys():
		_cooldowns[key] = float(_cooldowns[key]) - delta
	if player == null or not player.alive:
		return
	_tick_low_hp()
	_tick_stance(delta)
	var thorns := sheet.value("espinhos")
	if thorns > 0.0 and enemies:
		_thorns_timer -= delta
		if _thorns_timer <= 0.0:
			_thorns_timer = THORNS_TICK
			if player.time_since_hit < THORNS_TICK:
				for i in enemies.indices_in_radius(player.global_position, 1.6):
					enemies.damage(i, thorns * 2.0 * THORNS_TICK * 2.0, &"espinhos")


## Postura: atributos que valem parado ou em movimento (joystick solto ou em uso).
func _tick_stance(delta: float) -> void:
	if delta <= 0.0:
		return
	var flat := player.global_position - _last_position
	flat.y = 0.0
	_speed = lerpf(_speed, flat.length() / delta, 0.3)
	_last_position = player.global_position
	var now := "movendo" if _speed > MOVE_EPSILON else "parado"
	if now == stance:
		return
	stance = now
	var totals := {}
	for e in effects_list:
		if e.tipo == "postura" and String(e.modo) == now:
			for key: String in e.atributos:
				totals[key] = float(totals.get(key, 0.0)) + float(e.atributos[key])
	if totals.is_empty():
		sheet.clear_source("postura")
	else:
		sheet.set_source("postura", totals)


func _tick_low_hp() -> void:
	var bonus := 0.0
	for e in effects_list:
		if e.tipo == "vida_baixa" and player.hp <= player.max_hp * float(e.limite):
			bonus += float(e.dano)
	var active := bonus > 0.0
	if active == _low_hp_active:
		return
	_low_hp_active = active
	if active:
		sheet.set_source("vida_baixa", {"dano": bonus})
		_count("vida_baixa")
	else:
		sheet.clear_source("vida_baixa")


func _burst(e: Dictionary, where: Vector3) -> void:
	if enemies == null:
		return
	var element := maxi(ContentDB.element_index(String(e.get("elemento", "fisico"))), 0)
	var amount := (
		float(e.get("dano", 10.0)) * sheet.damage_multiplier(ContentDB.element_id(element))
	)
	if progression:
		amount *= 1.0 + BURST_GROWTH_PER_LEVEL * (progression.level - 1)
	var radius := float(e.get("raio", 2.0)) * (1.0 + sheet.value("area"))
	_in_burst = true
	for i in enemies.indices_in_radius(where, radius):
		if i < enemies.count:  # um golpe pode matar vários: a lista pode ter encolhido
			enemies.hit_element(i, amount, element, &"gatilho")
	_in_burst = false
	if enemies.effects:
		var color := ContentDB.element_color(element)
		color.a = 0.75
		enemies.effects.burst(where, 0.3, radius, 0.3, color)
	_count(String(e.tipo))


func _count(kind: String) -> void:
	triggered[kind] = int(triggered.get(kind, 0)) + 1
