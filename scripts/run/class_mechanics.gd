class_name ClassMechanics
extends Node
## A identidade de cada classe na partida (0.6-alpha): um recurso próprio (Sobrecarga, Fé,
## Combo, Foco, Fúria, Almas, Juramento, Sucata, Chi, Sede, Ímpeto, Ciclo) que enche com as
## ações do jogador e, cheio, dispara a habilidade da classe. A subclasse especializa a
## mecânica (outro ganho, outro máximo, outra habilidade) em `especializacao.mecanica`.
##
## A habilidade é uma "arma" de dados disparada sob demanda (SkillRuntime.cast): usa os 14
## comportamentos existentes, sem script por classe. Sobe de posto com o nível do jogador.
## Disparo "auto" (cheio = dispara) ou "esquiva" (cheio = a próxima esquiva dispara, no
## ponto de chegada): nada de botão novo na tela. Entre dois usos há uma recarga mínima
## ("recarga", padrão 10 s): cheio antes disso, o recurso espera.
##
## Também executa os efeitos do tipo "habilidade" (classe, subclasse, relíquias, essências,
## sinergias), com gatilho: ao_abater, ao_reagir, ao_esquivar, ao_receber_dano,
## habilidade_de_classe; e soma os "ganho_de_carga".

signal ability_cast(id: StringName)
signal rank_changed(rank: int)
signal charge_full

const ABILITY_PREFIX := "hab:"
const EFFECT_PREFIX := "efeito:"
const RANK_LEVELS := [1, 6, 12, 18, 24]  ## Nível do jogador em que a habilidade sobe de posto.
const ELITE_CHARGE := 0.5  ## Fração do máximo ganha ao derrotar um elite.
const MOVE_EPSILON := 0.4  ## m/s: abaixo disto o jogador conta como parado.

var loadout: RunLoadout
var skills: SkillRuntime
var player: Player
var progression: Progression
var mechanic := {}  ## Mecânica final (classe + especialização da subclasse).
var charge := 0.0
var rank := 0
var casts := 0  ## Vezes que a habilidade da classe disparou.
var effect_casts := {}  ## id do efeito -> vezes que disparou.
var gained_by_source := {}  ## fonte -> recurso ganho (telemetria e testes).
var moving := false
var cooldown := 0.0  ## Segundos até poder disparar de novo.

var _ability: Dictionary = {}
var _effects: Array[Dictionary] = []  ## [{def, ability}]
var _extra_gain := {}
var _cooldowns := {}
var _delayed: Array[Dictionary] = []
## Habilidades a soltar no próximo quadro. Os ganchos (abate, reação, acerto, dano) chegam no
## meio de um golpe; soltar a habilidade ali mataria inimigos e trocaria os índices que o golpe
## ainda vai usar (visto na 0.6: índice fora do limite em EnemyStatus).
var _queued: Array[Dictionary] = []
var _last_position := Vector3.ZERO
var _speed := 0.0


## Mecânica da classe com a especialização da subclasse por cima. Vazio sem classe.
static func combined(class_id: String, subclass_id: String) -> Dictionary:
	var base: Dictionary = RunLoadout.class_data(class_id).get("mecanica", {})
	if base.is_empty():
		return {}
	var out := base.duplicate(true)
	var spec: Dictionary = RunLoadout.subclass_data(subclass_id).get("especializacao", {}).get(
		"mecanica", {}
	)
	for key: String in spec:
		if key == "ganho":
			for source: String in spec.ganho:
				out.ganho[source] = float(spec.ganho[source])
		elif key == "habilidade":
			for k: String in spec.habilidade:
				out.habilidade[k] = spec.habilidade[k]
		else:
			out[key] = spec[key]
	return out


func is_active() -> bool:
	return not mechanic.is_empty()


## Refaz a mecânica e os efeitos (classe, subclasse, relíquias, essências ou sinergias mudaram).
func rebuild() -> void:
	if loadout == null:
		return
	mechanic = combined(loadout.class_id, loadout.subclass_id)
	_extra_gain.clear()
	_effects.clear()
	var n := 0
	for e: Dictionary in loadout.effects_list:
		match String(e.get("tipo", "")):
			"ganho_de_carga":
				var source := String(e.fonte)
				_extra_gain[source] = float(_extra_gain.get(source, 0.0)) + float(e.valor)
			"habilidade":
				var id := StringName("%s%d" % [EFFECT_PREFIX, n])
				n += 1
				_effects.append({"def": e, "id": id})
	_refresh_abilities()


func _refresh_abilities() -> void:
	if skills == null:
		return
	var level := maxi(1, rank)
	if is_active():
		_ability = skills.set_ability(
			StringName(ABILITY_PREFIX + loadout.class_id), mechanic.habilidade, level
		)
	for item in _effects:
		var def: Dictionary = item.def
		item["ability"] = skills.set_ability(item.id, def.habilidade, level)


func maximum() -> float:
	return maxf(1.0, float(mechanic.get("maximo", 10.0)))


func ratio() -> float:
	return clampf(charge / maximum(), 0.0, 1.0) if is_active() else 0.0


func is_full() -> bool:
	return is_active() and charge >= maximum()


func fires_on_dodge() -> bool:
	return String(mechanic.get("disparo", "auto")) == "esquiva"


func resource_name() -> String:
	return String(mechanic.get("recurso", ""))


func ability_name() -> String:
	return String(mechanic.get("habilidade", {}).get("nome", ""))


func ability_element() -> int:
	return int(_ability.get("element", 0))


func ability_id() -> StringName:
	return StringName(ABILITY_PREFIX + loadout.class_id) if loadout else &""


## Soma recurso por uma fonte ("abate", "reacao", "esquiva", "dano_recebido", "acerto",
## "movendo", "parado", "tempo"). Cheio e com disparo automático, dispara.
func gain(source: String, amount: float = 1.0) -> void:
	if not is_active() or player == null or not player.alive:
		return
	var per := float(mechanic.ganho.get(source, 0.0)) + float(_extra_gain.get(source, 0.0))
	if per <= 0.0:
		return
	var was_full := is_full()
	charge = minf(charge + per * amount, maximum())
	gained_by_source[source] = float(gained_by_source.get(source, 0.0)) + per * amount
	if is_full() and not was_full:
		charge_full.emit()
		if not fires_on_dodge():
			fire(player.global_position)


## Enche uma fração do máximo (elite derrotado, opção do baú de elite).
func add_fraction(fraction: float) -> void:
	if not is_active():
		return
	var was_full := is_full()
	charge = minf(charge + maximum() * fraction, maximum())
	if is_full() and not was_full:
		charge_full.emit()
		if not fires_on_dodge():
			fire(player.global_position)


## Dispara a habilidade da classe (gasta o recurso). Retorna false se não estava cheio.
func fire(_where: Vector3) -> bool:
	if not is_full() or _ability.is_empty() or cooldown > 0.0:
		return false
	charge = 0.0
	cooldown = float(mechanic.get("recarga", 10.0))
	casts += 1
	_queued.append(_ability)
	_heal_from(_ability)
	ability_cast.emit(ability_id())
	_run_effects("habilidade_de_classe")
	return true


func _heal_from(w: Dictionary) -> void:
	var amount := float(w.s.get("cura", 0.0))
	if amount > 0.0 and player:
		player.heal(amount)


# ---------------------------------------------------------------- ganchos da partida


func on_enemy_killed(elite: bool = false) -> void:
	gain("abate")
	if elite:
		add_fraction(ELITE_CHARGE)
	_run_effects("ao_abater")


func on_reaction() -> void:
	gain("reacao")
	_run_effects("ao_reagir")


func on_struck() -> void:
	gain("acerto")


func on_damaged(amount: float) -> void:
	gain("dano_recebido", amount)
	_run_effects("ao_receber_dano")


## A esquiva: soma recurso e, se a habilidade dispara na esquiva e está cheia, dispara no
## ponto de chegada (depois da duração da esquiva).
func on_dodged() -> void:
	gain("esquiva")
	_run_effects("ao_esquivar")
	if fires_on_dodge() and is_full() and cooldown <= 0.0:
		_delayed.append({"time": player.dodge_duration, "class": true})


func _run_effects(trigger: String) -> void:
	for item in _effects:
		var def: Dictionary = item.def
		if String(def.get("gatilho", "")) != trigger:
			continue
		if float(_cooldowns.get(item.id, 0.0)) > 0.0:
			continue
		if randf() >= float(def.get("chance", 1.0)):
			continue
		_cooldowns[item.id] = float(def.get("recarga", 0.0))
		var w: Dictionary = item.get("ability", {})
		if w.is_empty():
			continue
		_queued.append(w)
		_heal_from(w)
		effect_casts[item.id] = int(effect_casts.get(item.id, 0)) + 1


func _process(delta: float) -> void:
	if player == null or not player.alive or delta <= 0.0:
		return
	_flush_queue()
	for key in _cooldowns.keys():
		_cooldowns[key] = float(_cooldowns[key]) - delta
	if cooldown > 0.0:
		cooldown -= delta
		if cooldown <= 0.0 and is_full() and not fires_on_dodge():
			fire(player.global_position)
	var flat := player.global_position - _last_position
	flat.y = 0.0
	_speed = lerpf(_speed, flat.length() / delta, 0.3)
	_last_position = player.global_position
	moving = _speed > MOVE_EPSILON
	if not get_tree().paused:
		gain("movendo" if moving else "parado", delta)
		gain("tempo", delta)
	_update_rank()
	var k := _delayed.size() - 1
	while k >= 0:
		_delayed[k].time = float(_delayed[k].time) - delta
		if float(_delayed[k].time) <= 0.0:
			_delayed.remove_at(k)
			fire(player.global_position)
		k -= 1


func _flush_queue() -> void:
	var pending := _queued
	_queued = []
	for w in pending:
		skills.cast(w)


func _update_rank() -> void:
	if progression == null:
		return
	var wanted := 0
	for at: int in RANK_LEVELS:
		if progression.level >= at:
			wanted += 1
	if wanted != rank:
		rank = wanted
		_refresh_abilities()
		rank_changed.emit(rank)


## Texto curto para a interface: "Sobrecarga 12/24 · Ruptura arcana (posto 2)".
func describe() -> String:
	if not is_active():
		return ""
	var trigger := "na próxima esquiva" if fires_on_dodge() else "automática"
	return (
		"%s %d/%d · %s (posto %d, %s)"
		% [resource_name(), int(charge), int(maximum()), ability_name(), maxi(1, rank), trigger]
	)


## Linhas extras do painel de detalhes (recarga e ganho do recurso).
func detail_lines() -> Array[String]:
	var lines: Array[String] = []
	if not is_active():
		return lines
	var gains: Array[String] = []
	for source: String in mechanic.get("ganho", {}):
		gains.append(source.replace("_", " "))
	var cooldown_text := int(mechanic.get("recarga", 10))
	lines.append("Enche com: %s · recarga mínima %d s" % [", ".join(gains), cooldown_text])
	return lines
