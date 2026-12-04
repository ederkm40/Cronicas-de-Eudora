class_name BiomeDecor
extends Node3D
## Decoração do chão de cada bioma (0.10-alpha): peças pequenas e baixas (capim, juncos,
## cristais, ossos, velas...) que só enfeitam: não bloqueiam, não ferem e não são clicáveis.
## Cada tipo de peça é UM MultiMesh (uma "draw call" por tipo), refeito só quando o jogador
## muda de bloco de 16 m. A posição de cada peça vem de uma semente própria por bloco: o mesmo
## lugar sempre tem a mesma decoração e o gerador aleatório global não é tocado.
## Lista de peças por bioma: "decoracao" em res://data/biomas.json.
## Alternativa própria ao ProtonScatter (ver docs/versoes/0.10-alpha/PROTONSCATTER.md).

const CHUNK := 16.0
const VIEW := 1  ## Blocos ao redor do jogador (1 = 3x3), igual aos obstáculos.
const SAFE_RADIUS := 3.0  ## Nada nasce colado no ponto de partida.
const MAX_PER_CHUNK := 40  ## Teto por peça e por bloco (protege o celular de dados exagerados).
const PIECES := [
	"tufo",
	"pedrinha",
	"flor",
	"junco",
	"cogumelo",
	"cristal_pequeno",
	"brasa",
	"runa",
	"ossos",
	"vela",
	"cruz_pequena",
]

var seed_value := 1
var _entries: Array = []
var _layers: Array[MultiMesh] = []
var _firsts: Array[Transform3D] = []  ## 1ª peça de cada camada (o modo sem tela não guarda).
var _center := Vector2i(1 << 30, 1 << 30)


## `entries`: [{"peca", "por_bloco", "cor", "brilho"?}] do bioma. Peças desconhecidas são ignoradas.
func setup(entries: Array, p_seed: int) -> void:
	seed_value = p_seed
	for entry: Dictionary in entries:
		var piece := String(entry.get("peca", ""))
		if not PIECES.has(piece):
			continue
		var per_chunk := clampi(int(entry.get("por_bloco", 0)), 0, MAX_PER_CHUNK)
		if per_chunk == 0:
			continue
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = piece_mesh(
			piece,
			Color.html(String(entry.get("cor", "#808080"))),
			Color.html(String(entry.get("brilho", "#000000")))
		)
		multimesh.instance_count = per_chunk * (2 * VIEW + 1) * (2 * VIEW + 1)
		multimesh.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.name = piece
		node.multimesh = multimesh
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-5000, -1, -5000), Vector3(10000, 4, 10000))
		add_child(node)
		_layers.append(multimesh)
		_firsts.append(Transform3D())
		_entries.append({"peca": piece, "por_bloco": per_chunk})


## Refaz as peças em volta de `pos` se o jogador mudou de bloco. Barato quando não mudou.
func update_around(pos: Vector3) -> void:
	var here := Vector2i(floori(pos.x / CHUNK), floori(pos.z / CHUNK))
	if here == _center or _layers.is_empty():
		return
	_center = here
	for layer in _layers.size():
		var multimesh := _layers[layer]
		var per_chunk: int = _entries[layer].por_bloco
		var n := 0
		for dx in range(-VIEW, VIEW + 1):
			for dz in range(-VIEW, VIEW + 1):
				var key := here + Vector2i(dx, dz)
				var rng := RandomNumberGenerator.new()
				rng.seed = hash([seed_value, key.x, key.y, layer])
				for i in per_chunk:
					var p := Vector3(
						(key.x + rng.randf()) * CHUNK, 0.0, (key.y + rng.randf()) * CHUNK
					)
					var angle := rng.randf() * TAU
					var size := rng.randf_range(1.2, 1.9)
					if p.length() < SAFE_RADIUS:
						continue
					var basis := Basis(Vector3.UP, angle).scaled(Vector3.ONE * size)
					multimesh.set_instance_transform(n, Transform3D(basis, p))
					if n == 0:
						_firsts[layer] = Transform3D(basis, p)
					n += 1
		multimesh.visible_instance_count = n


func instance_total() -> int:
	var total := 0
	for multimesh in _layers:
		total += multimesh.visible_instance_count
	return total


func layer_count() -> int:
	return _layers.size()


## Primeira peça visível de uma camada (testes: confere que o lugar sempre gera o mesmo).
func first_transform(layer: int) -> Transform3D:
	return _firsts[layer]


# ------------------------------------------------------------------ peças (formas simples)


static func piece_mesh(piece: String, color: Color, glow: Color = Color.BLACK) -> Mesh:
	var parts: Array = []
	match piece:
		"tufo":
			for i in 5:
				var a := TAU * i / 5.0
				parts.append(
					[
						_cone(0.035, 0.36, 3),
						_at(
							Vector3(cos(a) * 0.07, 0.16, sin(a) * 0.07),
							Vector3(sin(a), 0, cos(a)) * 0.4
						)
					]
				)
		"pedrinha":
			parts.append(
				[_ball(0.22, 5), _at(Vector3(0, 0.06, 0), Vector3.ZERO, Vector3(1, 0.5, 0.8))]
			)
		"flor":
			parts.append([_cylinder(0.012, 0.012, 0.22, 3), _at(Vector3(0, 0.11, 0))])
			parts.append([_ball(0.06, 5), _at(Vector3(0, 0.24, 0))])
			parts.append([_ball(0.05, 5), _at(Vector3(0.12, 0.16, 0.04))])
		"junco":
			for i in 3:
				var off := Vector3(0.08 * (i - 1), 0.0, 0.05 * (i % 2))
				parts.append(
					[_cylinder(0.012, 0.025, 0.75, 4), _at(off + Vector3(0, 0.37, 0), off * 1.5)]
				)
		"cogumelo":
			parts.append([_cylinder(0.035, 0.04, 0.14, 5), _at(Vector3(0, 0.07, 0))])
			parts.append(
				[_ball(0.1, 6), _at(Vector3(0, 0.15, 0), Vector3.ZERO, Vector3(1, 0.55, 1))]
			)
		"cristal_pequeno":
			parts.append([_cylinder(0.0, 0.09, 0.42, 4), _at(Vector3(0, 0.2, 0))])
			parts.append(
				[_cylinder(0.0, 0.06, 0.28, 4), _at(Vector3(0.1, 0.12, 0.04), Vector3(0, 0, -0.5))]
			)
		"brasa":
			parts.append(
				[_ball(0.11, 5), _at(Vector3(0, 0.04, 0), Vector3.ZERO, Vector3(1, 0.45, 1))]
			)
		"runa":
			parts.append([_cylinder(0.26, 0.26, 0.015, 6), _at(Vector3(0, 0.012, 0))])
		"ossos":
			parts.append([_ball(0.08, 5), _at(Vector3(0, 0.06, 0))])
			parts.append(
				[
					_cylinder(0.022, 0.022, 0.32, 4),
					_at(Vector3(0.18, 0.025, 0.05), Vector3(0, 0.6, PI / 2))
				]
			)
			parts.append(
				[
					_cylinder(0.018, 0.018, 0.24, 4),
					_at(Vector3(-0.1, 0.02, 0.14), Vector3(0, -0.9, PI / 2))
				]
			)
		"vela":
			parts.append([_cylinder(0.04, 0.05, 0.24, 5), _at(Vector3(0, 0.12, 0))])
		"cruz_pequena":
			parts.append(
				[_box(Vector3(0.1, 0.62, 0.08)), _at(Vector3(0, 0.31, 0), Vector3(0.12, 0, 0.08))]
			)
			parts.append(
				[_box(Vector3(0.34, 0.08, 0.08)), _at(Vector3(0, 0.46, 0), Vector3(0.12, 0, 0.08))]
			)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		tool.append_from(part[0], 0, part[1])
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if glow != Color.BLACK:
		material.emission_enabled = true
		material.emission = glow
		material.emission_energy_multiplier = 1.2
	tool.set_material(material)
	var mesh := tool.commit()
	if piece == "vela":  # a chama: segunda superfície, que brilha
		var flame := SurfaceTool.new()
		flame.begin(Mesh.PRIMITIVE_TRIANGLES)
		flame.append_from(_cone(0.03, 0.1, 5), 0, _at(Vector3(0, 0.29, 0)))
		var fire := StandardMaterial3D.new()
		fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fire.albedo_color = Color(1.0, 0.72, 0.35)
		flame.set_material(fire)
		mesh = flame.commit(mesh)
	return mesh


static func _at(pos: Vector3, rot := Vector3.ZERO, scale := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(rot).scaled(scale), pos)


static func _cylinder(top: float, bottom: float, height: float, sides: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = sides
	c.rings = 1
	return c


static func _cone(radius: float, height: float, sides: int) -> CylinderMesh:
	return _cylinder(0.0, radius, height, sides)


static func _ball(radius: float, sides: int) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = sides
	s.rings = 3
	return s


static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b
