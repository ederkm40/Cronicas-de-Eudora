class_name WorldObstacles
extends Node3D
## Obstáculos e elementos do bioma, gerados por blocos de 16 m com semente fixa (o mesmo
## lugar sempre tem as mesmas coisas). Só os blocos perto do jogador existem na cena.
## - obstáculo: bloqueia o jogador (empurra para fora);
## - perigo: área no chão do bioma (lama/gelo/cova desaceleram; fogo/sombra ferem);
## - altar: interativo, cura 30% da vida uma vez.

signal altar_used(position: Vector3)

const CHUNK := 16.0
const VIEW := 1  ## Blocos ao redor do jogador (1 = 3x3).
const SAFE_RADIUS := 4.0  ## Nada nasce perto do ponto de partida.

var player: Player
var biome := {}
var seed_value := 1
var density := 0.6
var hazard := ""
var hazard_dps := 0.0
var in_hazard := false
var decor: BiomeDecor  ## Decoração do chão (0.10-alpha); nulo se o bioma não tem.
var _chunks := {}  ## Vector2i -> Array de {node, pos, raio, tipo}
var _color := Color(0.4, 0.4, 0.4)
var _base_speed := 1.0


func setup(p_biome: Dictionary, p_seed: int) -> void:
	biome = p_biome
	seed_value = p_seed
	density = float(biome.get("densidade_obstaculos", 0.6))
	hazard = String(biome.get("perigo", ""))
	var floor_colors: Array = biome.get("chao", ["#333333", "#555555"])
	_color = Color.html(String(floor_colors[1])).lightened(0.15)
	hazard_dps = 5.0 if hazard in ["fogo", "sombra"] else 0.0
	var entries: Array = biome.get("decoracao", [])
	if not entries.is_empty():
		decor = BiomeDecor.new()
		decor.name = "Decoracao"
		decor.setup(entries, seed_value + 7919)
		add_child(decor)


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"mundo", clock)


func _tick(delta: float) -> void:
	if player == null or biome.is_empty():
		return
	var here := Vector2i(
		floori(player.global_position.x / CHUNK), floori(player.global_position.z / CHUNK)
	)
	for dx in range(-VIEW, VIEW + 1):
		for dz in range(-VIEW, VIEW + 1):
			var key := here + Vector2i(dx, dz)
			if not _chunks.has(key):
				_chunks[key] = _build_chunk(key)
	for key: Vector2i in _chunks.keys():
		if absi(key.x - here.x) > VIEW + 1 or absi(key.y - here.y) > VIEW + 1:
			for o: Dictionary in _chunks[key]:
				o.node.queue_free()
			_chunks.erase(key)
	if decor:
		decor.update_around(player.global_position)
	_collide(here, delta)


func _build_chunk(key: Vector2i) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, key.x, key.y])
	var out: Array = []
	var amount := int(round(density * 4.0))
	for n in amount:
		var pos := Vector3((key.x + rng.randf()) * CHUNK, 0.0, (key.y + rng.randf()) * CHUNK)
		if pos.length() < SAFE_RADIUS + 2.0:
			continue
		var kind := "obstaculo"
		var roll := rng.randf()
		if hazard != "" and roll < 0.3:
			kind = "perigo"
		elif roll > 0.97:
			kind = "altar"
		var radius := (
			rng.randf_range(0.6, 1.3) if kind == "obstaculo" else rng.randf_range(1.6, 2.6)
		)
		out.append(
			{
				"node": _make(kind, pos, radius),
				"pos": pos,
				"raio": radius,
				"tipo": kind,
				"usado": false
			}
		)
	return out


func _make(kind: String, pos: Vector3, radius: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	if kind == "obstaculo" and String(biome.get("obstaculo", "")) == "lapide":
		# Necrópole (0.9-alpha): lápide, uma laje alta e fina (silhueta diferente das rochas).
		var slab := BoxMesh.new()
		slab.size = Vector3(radius * 1.5, 1.3, 0.32)
		slab.material = material
		material.albedo_color = _color
		node.mesh = slab
		node.position = pos + Vector3(0, 0.65, 0)
		node.rotation.y = fmod(pos.x * 1.7 + pos.z, PI)
	elif kind == "obstaculo":
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius * 0.7
		mesh.bottom_radius = radius
		mesh.height = 1.6
		mesh.radial_segments = 7
		mesh.material = material
		material.albedo_color = _color
		node.mesh = mesh
		node.position = pos + Vector3(0, 0.8, 0)
	elif kind == "perigo":
		var disc := CylinderMesh.new()
		disc.top_radius = radius
		disc.bottom_radius = radius
		disc.height = 0.04
		disc.radial_segments = 16
		disc.material = material
		material.albedo_color = _hazard_color()
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		node.mesh = disc
		node.position = pos + Vector3(0, 0.03, 0)
	else:
		var altar := PrismMesh.new()
		altar.size = Vector3(0.8, 1.2, 0.8)
		altar.material = material
		material.albedo_color = Color(0.5, 1.0, 0.7)
		material.emission_enabled = true
		material.emission = Color(0.2, 0.6, 0.3)
		node.mesh = altar
		node.position = pos + Vector3(0, 0.6, 0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


func _hazard_color() -> Color:
	match hazard:
		"lama":
			return Color(0.3, 0.25, 0.15, 0.6)
		"gelo":
			return Color(0.7, 0.9, 1.0, 0.5)
		"fogo":
			return Color(1.0, 0.4, 0.1, 0.55)
		"sombra":
			return Color(0.35, 0.15, 0.55, 0.55)
		"cova":
			return Color(0.12, 0.1, 0.08, 0.75)
	return Color(0.5, 0.5, 0.5, 0.5)


func _collide(here: Vector2i, delta: float) -> void:
	var p := player.global_position
	var touching := false
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for o: Dictionary in _chunks.get(here + Vector2i(dx, dz), []):
				var offset := Vector2(p.x - o.pos.x, p.z - o.pos.z)
				var dist := offset.length()
				match String(o.tipo):
					"obstaculo":
						var reach := float(o.raio) + 0.35
						if dist < reach and dist > 0.001:
							var push := offset / dist * (reach - dist)
							p += Vector3(push.x, 0.0, push.y)
					"perigo":
						if dist < float(o.raio):
							touching = true
					"altar":
						if dist < 1.2 and not o.usado:
							o.usado = true
							player.heal(player.max_hp * 0.3)
							o.node.visible = false
							altar_used.emit(o.pos)
	player.global_position = p
	if touching and hazard_dps > 0.0:
		player.take_damage(hazard_dps * delta, "Perigo do bioma")
	if touching != in_hazard:
		in_hazard = touching
		var slow := 0.7 if hazard in ["lama", "gelo", "cova"] else 1.0
		player.terrain_multiplier = slow if touching else 1.0


func obstacle_count() -> int:
	var n := 0
	for key: Vector2i in _chunks:
		n += _chunks[key].size()
	return n
