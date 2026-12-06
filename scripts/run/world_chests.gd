class_name WorldChests
extends Node3D
## Baús no chão: aparecem de tempos em tempos perto do jogador, no fim das fendas (evento),
## na morte do chefe e, raramente, longe (secretos). Abrem quando o jogador encosta.
## Cada baú é uma caixa colorida pela raridade, com um anel no chão para ser visto de longe.

signal chest_opened(rarity: String, source: String)

const OPEN_RADIUS := 1.2
const COLORS := {
	"comum": Color(0.75, 0.6, 0.4),
	"raro": Color(0.3, 0.6, 1.0),
	"epico": Color(0.7, 0.4, 1.0),
	"lendario": Color(1.0, 0.75, 0.2),
}

@export var interval := 75.0  ## Segundos entre baús comuns.
@export var secret_chance := 0.12  ## Chance de um baú extra ser secreto (longe e lendário).

var player: Player
var effects: GroundEffects
var offers: ChestOffers
var enabled := true
var interval_multiplier := 1.0  ## Maldição Escassez aumenta o intervalo.
var chests: Array[Dictionary] = []
var _timer := 40.0
var _material := StandardMaterial3D.new()


func _ready() -> void:
	_material.vertex_color_use_as_albedo = true


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"mundo", clock)


func _tick(delta: float) -> void:
	if player == null or not player.alive:
		return
	if enabled:
		_timer -= delta
		if _timer <= 0.0:
			_timer = interval * interval_multiplier
			var secret := offers and offers.rng.randf() < secret_chance
			var rarity := "lendario" if secret else (offers.roll_rarity() if offers else "comum")
			var distance := 18.0 if secret else 7.0
			var angle := randf() * TAU
			var spot := player.global_position + Vector3(cos(angle), 0, sin(angle)) * distance
			spawn(spot, rarity, "secreto" if secret else "comum")
	for k in range(chests.size() - 1, -1, -1):
		var c := chests[k]
		var pos: Vector3 = c.node.global_position
		if (
			Vector2(pos.x - player.global_position.x, pos.z - player.global_position.z).length()
			< OPEN_RADIUS
		):
			c.node.queue_free()
			chests.remove_at(k)
			chest_opened.emit(String(c.rarity), String(c.source))


## Cria um baú. `source`: "comum", "evento", "chefe" ou "secreto".
func spawn(at: Vector3, rarity: String, source: String) -> void:
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.8, 0.6, 0.6)
	var material := StandardMaterial3D.new()
	material.albedo_color = COLORS.get(rarity, Color.WHITE)
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.5
	mesh.material = material
	box.mesh = mesh
	add_child(box)
	box.global_position = Vector3(at.x, 0.3, at.z)
	chests.append({"node": box, "rarity": rarity, "source": source})
	if effects:
		var ring: Color = COLORS.get(rarity, Color.WHITE)
		ring.a = 0.8
		effects.burst(box.global_position, 0.2, 2.0, 0.8, ring)


func count() -> int:
	return chests.size()
