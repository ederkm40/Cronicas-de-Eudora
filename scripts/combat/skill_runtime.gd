class_name SkillRuntime
extends Node3D
## Executa todas as armas de dados (res://data/armas.json) pelo comportamento de cada uma:
## projetil, corte, orbita, aura, nova, zona, feixe, cadeia, impacto, invocacao, torre,
## armadilha, barreira e transformacao. 0.9-alpha: lacaio, restos, reanimar e sacrificio
## (MinionArmy). As armas originais (Raio, Aura de brasas e Lâmina
## orbital) continuam nos nós próprios.
##
## Os golpes instantâneos ficam aqui; o que vive no mundo (projéteis, órbitas, zonas,
## invocações, torres, armadilhas e impactos avisados) fica em SkillEntities.
## Todo golpe passa por `strike()`: crítico, roubo de vida, estados extras e o motor
## elemental do EnemyManager (resistências, estados e reações).

signal struck(weapon_id: StringName, amount: float)

const TRANSFORM_SOURCE := "transformacao"

var player: Player
var enemies: EnemyManager
var effects: GroundEffects
var sheet: StatSheet
## Bônus globais das melhorias originais (Poder arcano, Cadência, Campo, Projétil adicional).
var global_damage := 1.0
var global_rate := 1.0
var global_area := 1.0
var extra_projectiles := 0
var on_hit_states: Array[Dictionary] = []  ## Efeitos "ao_acertar" da classe/subclasse.
var execute_below := 0.0  ## Executa inimigos (não chefes) abaixo desta fração de vida.
var damage_by_weapon := {}

var weapons: Array[Dictionary] = []
## Habilidades de classe (ClassMechanics): o mesmo formato das armas, mas disparadas sob
## demanda por `cast()`, nunca pelo temporizador. O dano entra nas estatísticas pelo id.
var abilities: Array[Dictionary] = []
var entities: SkillEntities
var army: MinionArmy  ## Lacaios com vida e função (0.9-alpha).
var _shield_max := 0.0


func _ready() -> void:
	entities = SkillEntities.new()
	entities.name = "Entidades"
	entities.runtime = self
	add_child(entities)
	army = MinionArmy.new()
	army.name = "Lacaios"
	army.runtime = self
	add_child(army)


## Define as armas de dados ativas: [{id, level, evolved}]. Mantém os temporizadores.
func set_weapons(list: Array) -> void:
	var old := {}
	for w in weapons:
		old[w.id] = w
	weapons.clear()
	for item: Dictionary in list:
		var id := StringName(item.id)
		var data := ContentDB.entry("armas", String(id))
		if data.is_empty():
			continue
		var w: Dictionary = old.get(id, {"timer": 0.4, "state": {}})
		w["id"] = id
		w["level"] = int(item.level)
		w["evolved"] = bool(item.get("evolved", false))
		w["behavior"] = String(data.comportamento)
		w["element_id"] = String(data.elemento)
		w["element"] = maxi(ContentDB.element_index(String(data.elemento)), 0)
		w["extra"] = data.get("estado_extra", {})
		w["minion"] = String(data.get("lacaio", ""))
		w["raw"] = WeaponStats.compute(String(id), w.level, w.evolved)
		weapons.append(w)
	refresh()


## Cria ou atualiza uma habilidade a partir de uma definição no formato de arma
## ("comportamento", "elemento", "base", "crescimento", "marcos").
func set_ability(id: StringName, definition: Dictionary, level: int) -> Dictionary:
	var w := find(id)
	if w.is_empty() or not w.has("ability"):
		w = {"id": id, "timer": 0.0, "state": {}, "ability": true}
		abilities.append(w)
	w["level"] = level
	w["evolved"] = false
	w["behavior"] = String(definition.get("comportamento", "nova"))
	w["element_id"] = String(definition.get("elemento", "fisico"))
	w["element"] = maxi(ContentDB.element_index(w.element_id), 0)
	w["extra"] = definition.get("estado_extra", {})
	w["minion"] = String(definition.get("lacaio", ""))
	w["raw"] = WeaponStats.compute_from(definition, level)
	w["s"] = final_stats(w)
	return w


## Arma ou habilidade pelo id (vazio se não houver).
func find(id: StringName) -> Dictionary:
	for w in weapons:
		if w.id == id:
			return w
	for w in abilities:
		if w.id == id:
			return w
	return {}


## Dispara uma vez, pelo comportamento. Retorna true se agiu (havia alvo, por exemplo).
## Invocação cria companheiros temporários; transformação e barreira valem como habilidade.
func cast(w: Dictionary) -> bool:
	if player == null or enemies == null or not player.alive:
		return false
	var acted := true
	match String(w.behavior):
		"aura", "nova":
			_pulse(w)
		"corte":
			acted = _slash(w)
		"feixe":
			acted = _beam(w)
		"cadeia":
			acted = _chain(w)
		"barreira":
			_barrier_burst(w, float(w.s.get("escudo", 0.0)))
		"transformacao":
			_transform_start(w)
		"invocacao", "lacaio":
			var amount := maxi(1, int(w.s.get("quantidade", 1)))
			if String(w.get("minion", "")) != "":
				army.summon_temporary(w, amount, float(w.s.get("duracao", 8.0)))
			else:
				entities.summon(w, amount, float(w.s.get("duracao", 8.0)))
		"restos":
			acted = army.detonate(w)
		"reanimar":
			acted = army.reanimate(w)
		"sacrificio":
			acted = army.sacrifice(w)
		_:
			acted = entities.fire(w)
	return acted


## Recalcula os atributos finais de todas as armas (chame quando a ficha mudar).
func refresh() -> void:
	for w in weapons:
		w["s"] = final_stats(w)
	for w in abilities:
		w["s"] = final_stats(w)
	_refresh_barrier()
	if entities:
		entities.sync(weapons)
	if army:
		army.sync(weapons)


func weapon_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for w in weapons:
		ids.append(w.id)
	return ids


func stats_of(id: StringName) -> Dictionary:
	for w in weapons:
		if w.id == id:
			return w.s
	return {}


## Atributos da arma com a ficha do jogador e as melhorias globais.
func final_stats(w: Dictionary) -> Dictionary:
	var s: Dictionary = w.raw.duplicate()
	var area := (1.0 + _v("area")) * global_area
	var rate := maxf(0.2, (1.0 + _v("cadencia")) * global_rate)
	s["dano"] = float(s.get("dano", 0.0)) * _damage_mult(w.element_id)
	if s.has("intervalo"):
		s["intervalo"] = maxf(0.08, float(s.intervalo) / rate)
	if s.has("cadencia"):
		s["cadencia"] = maxf(0.08, float(s.cadencia) / rate)
	for key in ["raio", "raio_explosao", "largura"]:
		if s.has(key):
			s[key] = float(s[key]) * area
	if w.behavior == "corte":
		s["alcance"] = float(s.alcance) * sqrt(area)
	if s.has("duracao"):
		s["duracao"] = float(s.duracao) * (1.0 + _v("duracao"))
	if s.has("perfuracao"):
		s["perfuracao"] = float(s.perfuracao) + _v("perfuracao")
	var extra := 0.0
	if w.behavior in ["projetil", "orbita", "impacto", "zona"]:
		extra = _v("projeteis") + extra_projectiles
	elif w.behavior in ["invocacao", "torre", "armadilha", "lacaio", "reanimar"]:
		extra = _v("invocacoes")
	if s.has("quantidade"):
		s["quantidade"] = float(s.quantidade) + extra
	return s


func _damage_mult(element: String) -> float:
	var mult := global_damage
	if sheet:
		mult *= sheet.damage_multiplier(element)
	return mult


func _v(key: String) -> float:
	return sheet.value(key) if sheet else 0.0


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"armas", clock)


func _tick(delta: float) -> void:
	if player == null or not player.alive or enemies == null:
		return
	for w in weapons:
		w.timer = float(w.timer) - delta
		match String(w.behavior):
			"aura", "nova":
				if w.timer <= 0.0:
					w.timer = float(w.s.intervalo)
					_pulse(w)
			"corte":
				if w.timer <= 0.0 and _slash(w):
					w.timer = float(w.s.intervalo)
			"feixe":
				if w.timer <= 0.0 and _beam(w):
					w.timer = float(w.s.intervalo)
			"cadeia":
				if w.timer <= 0.0 and _chain(w):
					w.timer = float(w.s.intervalo)
			"barreira":
				_barrier_tick(w)
			"transformacao":
				_transform_tick(w, delta)
			"lacaio":
				pass  # MinionArmy cuida
			"restos":
				if w.timer <= 0.0:
					w.timer = float(w.s.get("intervalo", 1.5)) if army.detonate(w) else 0.4
			"reanimar":
				if w.timer <= 0.0:
					w.timer = float(w.s.get("intervalo", 6.0)) if army.reanimate(w) else 0.5
			"sacrificio":
				if w.timer <= 0.0:
					w.timer = float(w.s.get("intervalo", 5.0)) if army.sacrifice(w) else 0.5
			_:
				if w.timer <= 0.0 and entities.fire(w):
					w.timer = float(w.s.get("intervalo", 1.0))
	for w in abilities:
		if w.behavior == "transformacao":
			_transform_active(w, delta)


## O golpe de uma arma num inimigo. Retorna true se ele morreu.
func strike(index: int, w: Dictionary, scale: float = 1.0) -> bool:
	if index < 0 or index >= enemies.count:
		return false
	var amount := float(w.s.dano) * scale
	var kind := enemies.kind_of(index)
	if execute_below > 0.0 and kind != EnemyTypes.CHEFE:
		if enemies.hp_of(index) <= enemies.max_hp_of(index) * execute_below:
			amount = maxf(amount, enemies.hp_of(index) * 4.0 + 1.0)
	if sheet and randf() < sheet.crit_chance():
		amount *= sheet.crit_multiplier()
	var extra: Dictionary = w.extra
	if not extra.is_empty() and randf() < float(extra.chance):
		var state := enemies.status.index_of(String(extra.estado))
		enemies.status.apply(index, state, amount, 1.0, enemies.kind_of(index) != EnemyTypes.CHEFE)
	for effect in on_hit_states:
		if randf() < float(effect.chance):
			var s := enemies.status.index_of(String(effect.estado))
			enemies.status.apply(index, s, amount, 1.0, enemies.kind_of(index) != EnemyTypes.CHEFE)
	if sheet and _v("roubo_vida") > 0.0:
		player.heal(amount * _v("roubo_vida"))
	damage_by_weapon[w.id] = float(damage_by_weapon.get(w.id, 0.0)) + amount
	struck.emit(w.id, amount)
	return enemies.hit_element(index, amount, int(w.element), w.id)


func element_color(w: Dictionary, alpha: float = 0.8) -> Color:
	var color := ContentDB.element_color(int(w.element))
	color.a = alpha
	return color


func _pulse(w: Dictionary) -> void:
	var center := player.global_position
	var radius := float(w.s.raio)
	for i in enemies.indices_in_radius(center, radius):
		strike(i, w)
	if effects:
		var start := radius * (0.3 if w.behavior == "nova" else 0.85)
		effects.burst(center, start, radius, 0.3, element_color(w, 0.55))


func _slash(w: Dictionary) -> bool:
	var origin := player.global_position
	var reach := float(w.s.alcance)
	var target := enemies.nearest(origin, reach * 1.25)
	if target < 0:
		return false
	var forward := enemies.position_of(target) - origin
	forward.y = 0.0
	forward = forward.normalized()
	var hits := maxi(1, int(w.s.get("golpes", 1)))
	var half := deg_to_rad(float(w.s.get("angulo", 110.0)) * 0.5)
	var marked := {}
	for g in hits:
		var dir := forward.rotated(Vector3.UP, TAU * g / hits)
		for i in enemies.indices_in_radius(origin, reach):
			var to := enemies.position_of(i) - origin
			to.y = 0.0
			if to.length() < 0.6 or absf(dir.signed_angle_to(to, Vector3.UP)) <= half:
				marked[enemies.id_of(i)] = true
		if effects:
			effects.warn_strip(origin, dir, reach, reach * 0.9, 0.12, element_color(w, 0.45))
	for i in enemies.indices_in_radius(origin, reach):
		if i < enemies.count and marked.has(enemies.id_of(i)):  # lista pode ter encolhido
			strike(i, w)
	return true


func _beam(w: Dictionary) -> bool:
	var origin := player.global_position
	var reach := float(w.s.alcance)
	var target := enemies.nearest(origin, reach)
	if target < 0:
		return false
	var forward := enemies.position_of(target) - origin
	forward.y = 0.0
	forward = forward.normalized()
	var beams := maxi(1, int(w.s.get("quantidade", 1)))
	var width := float(w.s.get("largura", 0.9))
	var marked := {}
	for b in beams:
		var offset := (b - (beams - 1) * 0.5) * deg_to_rad(18.0)
		var dir := forward.rotated(Vector3.UP, offset)
		for i in enemies.indices_in_radius(origin + dir * reach * 0.5, reach * 0.5 + width):
			var to := enemies.position_of(i) - origin
			to.y = 0.0
			var along := to.dot(dir)
			if along > 0.0 and along < reach and (to - dir * along).length() < width * 0.5 + 0.3:
				marked[enemies.id_of(i)] = true
		if effects:
			effects.warn_strip(origin, dir, reach, width, 0.15, element_color(w, 0.7))
	for i in enemies.indices_in_radius(origin, reach + width):
		if i < enemies.count and marked.has(enemies.id_of(i)):  # lista pode ter encolhido
			strike(i, w)
	return true


func _chain(w: Dictionary) -> bool:
	var point := player.global_position
	var target := enemies.nearest(point, float(w.s.get("alcance", 8.0)))
	if target < 0:
		return false
	var visited := {}
	var jumps := int(w.s.get("saltos", 3))
	for n in jumps + 1:
		visited[enemies.id_of(target)] = true
		var where := enemies.position_of(target)
		if effects:
			effects.burst(where, 0.1, 0.7, 0.18, element_color(w, 0.9))
		strike(target, w, pow(0.9, n))
		target = -1
		var best := 1e9
		for i in enemies.indices_in_radius(where, 4.0):
			if visited.has(enemies.id_of(i)):
				continue
			var d := enemies.position_of(i).distance_squared_to(where)
			if d < best:
				best = d
				target = i
		if target < 0:
			break
	return true


# ---------------------------------------------------------------- defesa e transformação


func _refresh_barrier() -> void:
	var total := 0.0
	for w in weapons:
		if w.behavior == "barreira":
			total += float(w.s.get("escudo", 0.0))
	_shield_max = total
	if player:
		player.weapon_shield_max = total
		player.shield = minf(player.shield, player.shield_capacity())


## Barreira: o escudo se recompõe a cada `recarga` s; ao recompor, empurra e fere ao redor.
func _barrier_tick(w: Dictionary) -> void:
	if w.timer > 0.0:
		return
	w.timer = float(w.s.get("recarga", 8.0)) / maxf(0.2, 1.0 + _v("cadencia"))
	_barrier_burst(w, 0.0)


## Recompõe o escudo (e soma `bonus` acima da capacidade, para as habilidades) e empurra.
func _barrier_burst(w: Dictionary, bonus: float) -> void:
	player.shield = maxf(player.shield, player.shield_capacity()) + bonus
	var center := player.global_position
	var radius := float(w.s.get("raio", 2.5))
	for i in enemies.indices_in_radius(center, radius):
		if i >= enemies.count:
			continue  # um golpe pode matar vários: a lista pode ter encolhido
		var away := enemies.position_of(i) - center
		away.y = 0.0
		enemies.apply_effects(i, 0.0, 0.0, 0.0, away.normalized() * float(w.s.get("empurrao", 6)))
		strike(i, w)
	if effects:
		effects.burst(center, 0.5, radius, 0.35, element_color(w, 0.7))


## Transformação: a cada `intervalo` s, fica `duracao` s mais forte, com dano ao redor.
func _transform_tick(w: Dictionary, delta: float) -> void:
	if _transform_active(w, delta):
		return
	if w.timer > 0.0:
		return
	w.timer = float(w.s.get("intervalo", 18.0))
	_transform_start(w)


## Enquanto ativa: pulsos ao redor; no fim, tira o bônus. Retorna true se estava ativa.
func _transform_active(w: Dictionary, delta: float) -> bool:
	var state: Dictionary = w.state
	var left := float(state.get("ativa", 0.0))
	if left > 0.0:
		left -= delta
		state["ativa"] = left
		state["pulso"] = float(state.get("pulso", 0.0)) - delta
		if state.pulso <= 0.0 and float(w.s.get("dano", 0.0)) > 0.0:
			state["pulso"] = 0.5
			var center := player.global_position
			for i in enemies.indices_in_radius(center, float(w.s.get("raio", 2.2))):
				if i < enemies.count:  # um golpe pode matar vários: a lista pode ter encolhido
					strike(i, w, 0.5)
		if left <= 0.0 and sheet:
			sheet.clear_source(TRANSFORM_SOURCE + String(w.id))
		return true
	return false


func _transform_start(w: Dictionary) -> void:
	var state: Dictionary = w.state
	state["ativa"] = float(w.s.get("duracao", 6.0))
	if sheet:
		var bonus := {
			"dano": float(w.s.get("bonus_dano", 0.0)),
			"velocidade": float(w.s.get("bonus_velocidade", 0.0)),
			"reducao_dano": float(w.s.get("reducao", 0.0)),
		}
		sheet.set_source(TRANSFORM_SOURCE + String(w.id), bonus)
	if effects:
		effects.burst(player.global_position, 0.3, 2.6, 0.5, element_color(w, 0.8))


func is_transformed() -> bool:
	for w in weapons + abilities:
		if w.behavior == "transformacao" and float(w.state.get("ativa", 0.0)) > 0.0:
			return true
	return false
