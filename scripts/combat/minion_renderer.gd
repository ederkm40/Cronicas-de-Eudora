class_name MinionRenderer
extends Node3D
## Desenha os lacaios (MinionArmy): um MultiMesh por forma, com uma silhueta montada em código
## a partir de peças simples (cápsulas, caixas, cones, esferas) para que cada criatura seja
## reconhecível no meio da horda. Também desenha os restos no chão e os virotes dos arqueiros.
## Cor por instância (a do arquétipo, tingida pelo elemento herdado, piscando ao ser ferido).

const CAPACITY := 48
const FORMS := [
	"esqueleto",
	"arqueiro",
	"mago",
	"espectro",
	"guardiao",
	"estandarte",
	"carnical",
	"carcaca",
	"ceifador",
	"lanterna",
	"revenante",
	"lobo",
	"automato",
	"resto",
	"virote",
]
const GLOWING := ["espectro", "lanterna", "mago", "virote"]

var _multimeshes := {}


## As formas são criadas só quando aparecem pela primeira vez: numa partida sem lacaios, o
## desenho não acrescenta nenhum nó à cena.
func _mm(form: String) -> MultiMesh:
	if _multimeshes.has(form):
		return _multimeshes[form]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _build(form)
	mm.instance_count = CAPACITY
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.name = form
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-5000, -10, -5000), Vector3(10000, 20, 10000))
	add_child(node)
	_multimeshes[form] = mm
	return mm


func _material(form: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	if GLOWING.has(form):
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		material.roughness = 0.85
	return material


func _build(form: String) -> Mesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	match form:
		"esqueleto":
			_add(tool, _capsule(0.13, 0.7), Vector3(0, 0.45, 0))
			_add(tool, _sphere(0.14), Vector3(0, 0.92, 0))
			_add(tool, _box(Vector3(0.05, 0.06, 0.55)), Vector3(0.2, 0.55, 0.22))
		"arqueiro":
			_add(tool, _capsule(0.12, 0.66), Vector3(0, 0.42, 0))
			_add(tool, _sphere(0.13), Vector3(0, 0.87, 0))
			_add(tool, _box(Vector3(0.04, 0.7, 0.05)), Vector3(0.22, 0.6, 0.12), 0.35)
			_add(tool, _box(Vector3(0.04, 0.5, 0.04)), Vector3(0.22, 0.6, 0.0), -0.3)
		"mago":
			_add(tool, _cone(0.32, 0.85), Vector3(0, 0.42, 0))
			_add(tool, _sphere(0.14), Vector3(0, 0.95, 0))
			_add(tool, _sphere(0.11), Vector3(0.3, 1.05, 0.15))
		"espectro":
			_add(tool, _cone(0.3, 0.9, true), Vector3(0, 0.65, 0))
			_add(tool, _sphere(0.18), Vector3(0, 1.05, 0))
		"guardiao":
			_add(tool, _box(Vector3(0.62, 0.75, 0.42)), Vector3(0, 0.55, 0))
			_add(tool, _box(Vector3(0.9, 0.2, 0.46)), Vector3(0, 0.98, 0))
			_add(tool, _box(Vector3(0.26, 0.24, 0.26)), Vector3(0, 1.2, 0))
			_add(tool, _box(Vector3(0.12, 0.7, 0.5)), Vector3(-0.4, 0.55, 0.15))
		"estandarte":
			_add(tool, _box(Vector3(0.07, 1.7, 0.07)), Vector3(0, 0.85, 0))
			_add(tool, _box(Vector3(0.5, 0.42, 0.04)), Vector3(0.27, 1.4, 0))
			_add(tool, _sphere(0.1), Vector3(0, 1.75, 0))
		"carnical":
			_add(tool, _capsule(0.2, 0.6), Vector3(0, 0.4, 0.1), 0.0, 0.7)
			_add(tool, _sphere(0.15), Vector3(0, 0.45, 0.42))
			_add(tool, _box(Vector3(0.08, 0.35, 0.08)), Vector3(0.2, 0.2, 0.3))
			_add(tool, _box(Vector3(0.08, 0.35, 0.08)), Vector3(-0.2, 0.2, 0.3))
		"carcaca":
			_add(tool, _sphere(0.36), Vector3(0, 0.42, 0))
			_add(tool, _box(Vector3(0.08, 0.3, 0.08)), Vector3(0.2, 0.75, 0), 0.4)
			_add(tool, _box(Vector3(0.08, 0.3, 0.08)), Vector3(-0.2, 0.75, 0), -0.4)
			_add(tool, _sphere(0.12), Vector3(0, 0.45, 0.32))
		"ceifador":
			_add(tool, _cone(0.36, 1.2), Vector3(0, 0.6, 0))
			_add(tool, _sphere(0.17), Vector3(0, 1.3, 0))
			_add(tool, _box(Vector3(0.05, 1.5, 0.05)), Vector3(0.38, 0.85, 0.1))
			_add(tool, _box(Vector3(0.6, 0.07, 0.05)), Vector3(0.15, 1.55, 0.1), 0.0, 1.0, 0.3)
		"lanterna":
			_add(tool, _sphere(0.2), Vector3(0, 1.4, 0))
			_add(tool, _box(Vector3(0.36, 0.04, 0.36)), Vector3(0, 1.6, 0))
			_add(tool, _box(Vector3(0.36, 0.04, 0.36)), Vector3(0, 1.2, 0))
		"revenante":
			_add(tool, _capsule(0.2, 0.75), Vector3(0, 0.45, 0), 0.0, 1.0, 0.15)
			_add(tool, _sphere(0.16), Vector3(0, 0.95, 0.08))
		"lobo":
			_add(tool, _capsule(0.17, 0.75), Vector3(0, 0.38, 0), 0.0, 1.0, PI * 0.5)
			_add(tool, _box(Vector3(0.18, 0.2, 0.3)), Vector3(0, 0.55, 0.42))
			_add(tool, _box(Vector3(0.06, 0.32, 0.06)), Vector3(0.12, 0.16, 0.22))
			_add(tool, _box(Vector3(0.06, 0.32, 0.06)), Vector3(-0.12, 0.16, -0.22))
		"automato":
			_add(tool, _box(Vector3(0.5, 0.5, 0.5)), Vector3(0, 0.45, 0))
			_add(tool, _sphere(0.16), Vector3(0, 0.85, 0))
			_add(tool, _box(Vector3(0.08, 0.08, 0.45)), Vector3(0, 0.6, 0.35))
		"resto":
			_add(tool, _box(Vector3(0.42, 0.06, 0.1)), Vector3(0, 0.04, 0), 0.6)
			_add(tool, _box(Vector3(0.36, 0.06, 0.1)), Vector3(0, 0.07, 0), -0.7)
			_add(tool, _sphere(0.09), Vector3(0.12, 0.08, 0.1))
		"virote":
			_add(tool, _box(Vector3(0.06, 0.06, 0.55)), Vector3.ZERO)
	tool.generate_normals()
	var mesh := tool.commit()
	mesh.surface_set_material(0, _material(form))
	return mesh


## Junta uma peça na malha, com deslocamento, giro (y), escala vertical e inclinação (x).
func _add(
	tool: SurfaceTool,
	piece: PrimitiveMesh,
	offset: Vector3,
	turn: float = 0.0,
	squash: float = 1.0,
	tilt: float = 0.0
) -> void:
	var basis := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt)
	basis = basis.scaled(Vector3(1.0, squash, 1.0))
	tool.append_from(piece, 0, Transform3D(basis, offset))


func _capsule(radius: float, height: float) -> PrimitiveMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = 8
	m.rings = 2
	return m


func _sphere(radius: float) -> PrimitiveMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 8
	m.rings = 4
	return m


func _box(size: Vector3) -> PrimitiveMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


func _cone(radius: float, height: float, upside_down: bool = false) -> PrimitiveMesh:
	var m := CylinderMesh.new()
	m.top_radius = radius if upside_down else 0.06
	m.bottom_radius = 0.04 if upside_down else radius
	m.height = height
	m.radial_segments = 8
	m.rings = 1
	return m


## Redesenha tudo a partir do exército.
func draw(army: MinionArmy) -> void:
	var counts := {}
	var bob := Time.get_ticks_msec() * 0.006
	for m in army.minions:
		var form := String(MinionArmy.archetype(String(m.arch)).get("forma", "esqueleto"))
		if not form in FORMS:
			form = "esqueleto"
		var n := int(counts.get(form, 0))
		if n >= CAPACITY:
			continue
		var facing: Vector3 = m.facing
		var yaw := atan2(facing.x, facing.z)
		var size := float(m.size)
		var lift := 0.0
		if form in ["espectro", "lanterna"]:
			lift = 0.1 * sin(bob + float(m.slot))
		var xform := Transform3D(
			Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), m.pos + Vector3(0, lift, 0)
		)
		var mm := _mm(form)
		mm.set_instance_transform(n, xform)
		var color := army.color_of(m)
		if form == "espectro":
			color.a = 0.6
		mm.set_instance_color(n, color)
		counts[form] = n + 1
	var rest := 0
	for c in army.corpses:
		if rest >= CAPACITY:
			break
		var fade := clampf(float(c.time) / 2.0, 0.2, 1.0)
		var tint: Color = c.color.darkened(0.45)
		tint.a = fade
		var xform := Transform3D(
			Basis(Vector3.UP, float(c.pos.x) * 3.1).scaled(Vector3.ONE * float(c.size)), c.pos
		)
		_mm("resto").set_instance_transform(rest, xform)
		_mm("resto").set_instance_color(rest, tint)
		rest += 1
	counts["resto"] = rest
	var bolts := 0
	for b: Array in army.bolt_points():
		if bolts >= CAPACITY:
			break
		var dir: Vector3 = b[1]
		var xform := Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), b[0])
		_mm("virote").set_instance_transform(bolts, xform)
		_mm("virote").set_instance_color(bolts, b[2])
		bolts += 1
	counts["virote"] = bolts
	for form: String in _multimeshes:
		_multimeshes[form].visible_instance_count = int(counts.get(form, 0))


func visible_count(form: String) -> int:
	return _multimeshes[form].visible_instance_count if _multimeshes.has(form) else 0
