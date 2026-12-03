class_name ElementalCombat
extends RefCounted
## Motor de dano elemental: resistência e vulnerabilidade do tipo, estados, reações entre
## estados e efeitos em área. Tudo vem de res://data/elementos.json.
##
## Ordem de um golpe: resistência -> reações que multiplicam o golpe -> estado do elemento ->
## salto elétrico -> empurrão -> dano no alvo -> efeitos em área (explosões, espalhar).
## Os efeitos em área usam as posições guardadas antes do dano, porque o alvo pode morrer e
## sair da lista do EnemyManager (os índices mudam).

signal reaction(id: String, position: Vector3)

const MAX_REACTIONS_PER_FRAME := 24  ## Evita cascatas infinitas de reações.

var enemies: EnemyManager
var status: EnemyStatus
var reaction_power := 1.0  ## Multiplicador das reações (atributo "reacao").
var state_power := 1.0  ## Multiplicador dos estados (atributo "potencia_estado").
var state_bonus := {}  ## índice do estado -> multiplicador extra (efeitos de classe).
var reactions_total := 0
var reactions_by_id := {}

var _element_state := PackedInt32Array()  ## elemento -> índice do estado que ele aplica.
var _reactions: Array[Dictionary] = []
var _frame := -1
var _this_frame := 0


func _init(manager: EnemyManager, enemy_status: EnemyStatus) -> void:
	enemies = manager
	status = enemy_status
	for element: Dictionary in ContentDB.list("elementos"):
		_element_state.append(status.index_of(String(element.estado)))
	for r: Dictionary in ContentDB.list("reacoes"):
		var entry := r.duplicate()
		entry["_estado"] = status.index_of(String(r.estado))
		entry["_elemento"] = ContentDB.element_index(String(r.elemento))
		entry["_aplica"] = status.index_of(String(r.get("aplica", "")))
		_reactions.append(entry)


## Golpe de `amount` do elemento `element` (índice em ContentDB, 0 = físico) no inimigo
## `index`. Retorna true se o alvo morreu.
func strike(index: int, amount: float, element: int, source: StringName = &"") -> bool:
	if index < 0 or index >= enemies.count or amount <= 0.0:
		return false
	var frame := Engine.get_process_frames()
	if frame != _frame:
		_frame = frame
		_this_frame = 0
	var kind := enemies.kind_of(index)
	var is_boss := kind == EnemyTypes.CHEFE
	var where := enemies.position_of(index)
	var target_id := enemies.id_of(index)
	var element_id := ContentDB.element_id(element)
	amount *= 1.0 - clampf(EnemyTypes.resistance(kind, element_id), -1.0, 0.9)
	var areas: Array[Dictionary] = []
	for r in _reactions:
		if r._elemento != element:
			continue
		var frozen_only: bool = r.get("requer_congelado", false)
		if frozen_only and not status.is_frozen(index):
			continue
		if not frozen_only and not status.has(index, r._estado):
			continue
		if _this_frame >= MAX_REACTIONS_PER_FRAME:
			break
		_this_frame += 1
		reactions_total += 1
		reactions_by_id[r.id] = int(reactions_by_id.get(r.id, 0)) + 1
		reaction.emit(String(r.id), where)
		match String(r.efeito):
			"multiplicar":
				amount *= 1.0 + float(r.fracao) * reaction_power
				if r.has("cura") and enemies.player:
					enemies.player.heal(amount * float(r.cura))
				status.clear(index, r._estado)
				if frozen_only:
					status.thaw(index)
			"aplicar":
				if r._aplica == status.index_of("atordoado"):
					if not is_boss:
						status.stun(index, float(r.get("duracao", 1.0)))
				else:
					for n in int(r.get("acumulos", 1)):
						status.apply(index, r._aplica, amount, state_power, not is_boss)
				status.clear(index, r._estado)
			"explosao", "espalhar":
				areas.append(r)
				if r.efeito == "explosao":
					status.clear(index, r._estado)
			"detonar":
				status.clear(index, r._estado)
				areas.append(_detonation())
	var state := _element_state[element] if element < _element_state.size() else -1
	if state >= 0 and not EnemyTypes.is_immune(kind, status.state_ids[state]):
		var power := state_power * float(state_bonus.get(state, 1.0))
		if status.apply(index, state, amount, power, not is_boss) == EnemyStatus.DETONATE:
			areas.append(_detonation())
	var jump := status.jump_fraction(index) * amount
	var push := float(_rule_of(state).get("empurrao", 0.0))
	if push > 0.0 and enemies.player:
		var away := where - enemies.player.global_position
		away.y = 0.0
		enemies.apply_effects(index, 0.0, 0.0, 0.0, away.normalized() * push)
	var died := enemies.damage(index, amount, source)
	for r in areas:
		_area(r, where, amount, source)
	if jump > 0.5:
		_jump(where, target_id, jump, source)
	return died


func _rule_of(state: int) -> Dictionary:
	return status.rules[state] if state >= 0 else {}


func _detonation() -> Dictionary:
	var rule := _rule_of(status.index_of("marca_arcana"))
	return {
		"efeito": "explosao",
		"fracao": float(rule.get("detonacao", 1.5)),
		"raio": float(rule.get("raio_detonacao", 2.2)),
		"elemento_efeito": "arcano",
	}


func _area(r: Dictionary, where: Vector3, amount: float, source: StringName) -> void:
	var radius := float(r.get("raio", 2.0))
	var targets := enemies.indices_in_radius(where, radius)
	if r.efeito == "espalhar":
		var applied := int(r._aplica)
		for i in targets:
			status.apply(i, applied, amount, state_power, enemies.kind_of(i) != EnemyTypes.CHEFE)
		_flash(where, radius, String(r.get("aplica", "")))
		return
	var hit := amount * float(r.get("fracao", 1.0)) * reaction_power
	var element := ContentDB.element_index(String(r.get("elemento_efeito", "fisico")))
	var resist_kind := 0
	for i in targets:  # em ordem decrescente: remover um não muda os índices seguintes...
		if i >= enemies.count:
			continue  # ...mas uma morte pode disparar outras (ao abater) e encolher a lista
		resist_kind = enemies.kind_of(i)
		var element_id := ContentDB.element_id(element)
		var dealt := hit * (1.0 - clampf(EnemyTypes.resistance(resist_kind, element_id), -1.0, 0.9))
		enemies.damage(i, dealt, source)
	_flash(where, radius, ContentDB.element_id(element))


func _flash(where: Vector3, radius: float, element_or_state: String) -> void:
	if enemies.effects == null:
		return
	var color := Color(1, 1, 1, 0.7)
	var e := ContentDB.element_index(element_or_state)
	if e < 0:
		var state := ContentDB.entry("estados", element_or_state)
		e = ContentDB.element_index(String(state.get("elemento", "")))
	if e >= 0:
		color = ContentDB.element_color(e)
		color.a = 0.75
	enemies.effects.burst(where, radius * 0.4, radius, 0.35, color)


func _jump(where: Vector3, skip_id: int, amount: float, source: StringName) -> void:
	for i in enemies.indices_in_radius(where, 4.0):
		if i < enemies.count and enemies.id_of(i) != skip_id:
			var at := enemies.position_of(i)  # antes do dano: depois ele pode ter sido removido
			enemies.damage(i, amount, source)
			if enemies.effects:
				enemies.effects.burst(at, 0.2, 0.6, 0.2, Color(1, 0.95, 0.4))
			return
