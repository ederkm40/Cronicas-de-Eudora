class_name ChallengeChest
extends Node3D
## Baú do desafio (0.8-alpha, `PROPOSTO_NAO_APROVADO`): risco escolhido pelo jogador.
##
## De tempos em tempos (só nas partidas com classe) aparece um baú selado, cinza e com um anel
## vermelho, a alguns metros. Ir até ele é opcional. Encostar abre o desafio: surgem elites e
## é preciso derrotar `elites` deles em `duration` segundos.
## - Venceu: deixa um baú de raridade `reward_rarity` (épico).
## - Perdeu o tempo: deixa um baú comum (nada se perde, só se ganha menos).
## - Ignorou: o baú some depois de `linger` segundos.
## Os elites são os de sempre (também deixam os próprios baús de elite).

signal offered(where: Vector3)
signal started(elites: int)
signal finished(success: bool, where: Vector3)
signal expired

const OPEN_RADIUS := 1.3
const SEALED := Color(0.45, 0.45, 0.5)
const RING := Color(1.0, 0.3, 0.25, 0.8)

@export var first_at := 240.0  ## Segundos de partida até o primeiro baú do desafio.
@export var interval := 180.0
@export var distance := 9.0
@export var linger := 45.0  ## Segundos até o baú ignorado sumir.
@export var duration := 25.0
@export var elites := 3
@export var reward_rarity := "epico"

var player: Player
var effects: GroundEffects
var director: EventDirector
var chests: WorldChests
var enabled := false
var state := "esperando"  ## esperando, oferecido, desafio
var kills := 0
var time_left := 0.0
var won := 0
var lost := 0
var ignored := 0
var _timer := 0.0
var _where := Vector3.ZERO
var _box: MeshInstance3D
var _pulse := 0.0


func _ready() -> void:
	_timer = first_at
	_box = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.9, 0.7, 0.7)
	var material := StandardMaterial3D.new()
	material.albedo_color = SEALED
	material.emission_enabled = true
	material.emission = Color(0.6, 0.1, 0.1)
	mesh.material = material
	_box.mesh = mesh
	_box.visible = false
	add_child(_box)


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"mundo", clock)


func _tick(delta: float) -> void:
	if not enabled or player == null or not player.alive:
		return
	match state:
		"esperando":
			_timer -= delta
			if _timer <= 0.0:
				offer()
		"oferecido":
			_timer -= delta
			_pulse -= delta
			if _pulse <= 0.0 and effects:
				_pulse = 1.2
				effects.burst(_where, 0.3, 1.8, 0.9, RING)
			var flat := player.global_position - _where
			if Vector2(flat.x, flat.z).length() <= OPEN_RADIUS:
				begin()
			elif _timer <= 0.0:
				_close()
				ignored += 1
				expired.emit()
		"desafio":
			time_left -= delta
			if kills >= elites:
				_finish(true)
			elif time_left <= 0.0:
				_finish(false)


## Põe o baú selado no chão, perto do jogador (testes e o temporizador).
func offer() -> void:
	var angle := randf() * TAU
	_where = player.global_position + Vector3(cos(angle), 0.0, sin(angle)) * distance
	_where.y = 0.0
	_box.global_position = Vector3(_where.x, 0.35, _where.z)
	_box.visible = true
	state = "oferecido"
	_timer = linger
	_pulse = 0.0
	offered.emit(_where)


## Abre o desafio: chegam os elites.
func begin() -> void:
	state = "desafio"
	kills = 0
	time_left = duration
	_box.visible = false
	if director:
		for k in elites:
			director.spawn_elite()
	started.emit(elites)


## Um elite caiu (main -> expansão). Só conta durante o desafio.
func on_elite_killed() -> void:
	if state == "desafio":
		kills += 1


func _finish(success: bool) -> void:
	_close()
	if success:
		won += 1
	else:
		lost += 1
	var spot := player.global_position + Vector3(1.4, 0.0, 0.0)
	if chests:
		chests.spawn(spot, reward_rarity if success else "comum", "desafio")
	finished.emit(success, spot)


func _close() -> void:
	state = "esperando"
	_timer = interval
	_box.visible = false


func is_active() -> bool:
	return state == "desafio"


func position_of_chest() -> Vector3:
	return _where


## Para de vez (encontro final).
func stop() -> void:
	_close()
	set_process(false)


## Texto do HUD: "Baú do desafio: elites 1/3 · 18 s".
func hud_text() -> String:
	if state != "desafio":
		return ""
	return "Baú do desafio: elites %d/%d · %d s" % [kills, elites, ceili(maxf(time_left, 0.0))]


func progress() -> float:
	return float(kills) / maxf(1.0, float(elites)) if state == "desafio" else -1.0
