class_name ModelosNecropole
extends RefCounted
## Peças de cenário da Necrópole feitas em código (formas simples combinadas, sem arquivos de
## arte). Servem igualmente ao ProtonScatter e à alternativa própria, para a comparação ser justa.
## Cada peça é uma malha só (uma "draw call" por tipo de peça com MultiMesh).

const PECAS := [
	"lapide", "cruz", "arvore_morta", "coluna_quebrada", "pedra", "grama_seca", "ossos", "vela"
]


static func malha(nome: String) -> Mesh:
	match nome:
		"lapide":
			return _lapide()
		"cruz":
			return _cruz()
		"arvore_morta":
			return _arvore()
		"coluna_quebrada":
			return _coluna()
		"pedra":
			return _pedra()
		"grama_seca":
			return _grama()
		"ossos":
			return _ossos()
		"vela":
			return _vela()
	return BoxMesh.new()


static func _material(cor: Color, brilho: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 1.0
	if brilho != Color.BLACK:
		m.emission_enabled = true
		m.emission = brilho
		m.emission_energy_multiplier = 2.0
	return m


## Junta várias formas primitivas numa malha só, cada uma com sua transformação.
static func _juntar(partes: Array, material: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for parte: Array in partes:
		var forma: PrimitiveMesh = parte[0]
		st.append_from(forma, 0, parte[1])
	st.set_material(material)
	var saida := st.commit()
	return saida


static func _caixa(tamanho: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = tamanho
	return b


static func _cilindro(topo: float, base: float, altura: float, lados: int = 7) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = topo
	c.bottom_radius = base
	c.height = altura
	c.radial_segments = lados
	c.rings = 1
	return c


static func _t(
	pos: Vector3, rot: Vector3 = Vector3.ZERO, escala: Vector3 = Vector3.ONE
) -> Transform3D:
	var b := Basis.from_euler(rot).scaled(escala)
	return Transform3D(b, pos)


static func _lapide() -> Mesh:
	var topo := _cilindro(0.34, 0.34, 0.18, 10)
	return _juntar(
		[
			[_caixa(Vector3(0.68, 0.8, 0.18)), _t(Vector3(0, 0.4, 0))],
			[topo, _t(Vector3(0, 0.8, 0), Vector3(PI / 2, 0, 0))],
			[_caixa(Vector3(0.9, 0.12, 0.34)), _t(Vector3(0, 0.06, 0))],
		],
		_material(Color(0.46, 0.47, 0.5))
	)


static func _cruz() -> Mesh:
	return _juntar(
		[
			[_caixa(Vector3(0.16, 1.3, 0.14)), _t(Vector3(0, 0.65, 0))],
			[_caixa(Vector3(0.62, 0.14, 0.14)), _t(Vector3(0, 0.95, 0))],
			[_caixa(Vector3(0.4, 0.1, 0.4)), _t(Vector3(0, 0.05, 0))],
		],
		_material(Color(0.36, 0.35, 0.38))
	)


static func _arvore() -> Mesh:
	return _juntar(
		[
			[_cilindro(0.05, 0.2, 2.4, 6), _t(Vector3(0, 1.2, 0))],
			[_cilindro(0.02, 0.07, 1.1, 5), _t(Vector3(0.3, 1.8, 0), Vector3(0, 0, -0.8))],
			[_cilindro(0.02, 0.06, 0.9, 5), _t(Vector3(-0.25, 1.5, 0.1), Vector3(0.2, 0, 0.9))],
			[_cilindro(0.015, 0.05, 0.8, 5), _t(Vector3(0.05, 2.2, -0.25), Vector3(-0.8, 0, 0))],
		],
		_material(Color(0.2, 0.17, 0.16))
	)


static func _coluna() -> Mesh:
	return _juntar(
		[
			[_caixa(Vector3(0.9, 0.24, 0.9)), _t(Vector3(0, 0.12, 0))],
			[_cilindro(0.26, 0.3, 1.1, 8), _t(Vector3(0, 0.79, 0))],
			[_cilindro(0.26, 0.26, 0.7, 8), _t(Vector3(0.75, 0.24, 0.3), Vector3(0, 0.4, PI / 2))],
		],
		_material(Color(0.5, 0.49, 0.46))
	)


static func _pedra() -> Mesh:
	var s := SphereMesh.new()
	s.radius = 0.45
	s.height = 0.9
	s.radial_segments = 7
	s.rings = 3
	return _juntar(
		[[s, _t(Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(1.0, 0.55, 0.8))]],
		_material(Color(0.3, 0.31, 0.33))
	)


static func _grama() -> Mesh:
	var partes: Array = []
	for i in 5:
		var a := TAU * i / 5.0
		var folha := _cilindro(0.0, 0.035, 0.38, 3)
		partes.append(
			[
				folha,
				_t(
					Vector3(cos(a) * 0.07, 0.17, sin(a) * 0.07),
					Vector3(sin(a) * 0.4, 0, cos(a) * 0.4)
				)
			]
		)
	return _juntar(partes, _material(Color(0.34, 0.33, 0.24)))


static func _ossos() -> Mesh:
	var cranio := SphereMesh.new()
	cranio.radius = 0.09
	cranio.height = 0.16
	cranio.radial_segments = 6
	cranio.rings = 3
	return _juntar(
		[
			[cranio, _t(Vector3(0, 0.07, 0))],
			[
				_cilindro(0.025, 0.025, 0.36, 4),
				_t(Vector3(0.2, 0.025, 0.05), Vector3(0, 0.6, PI / 2))
			],
			[
				_cilindro(0.02, 0.02, 0.28, 4),
				_t(Vector3(-0.12, 0.02, 0.16), Vector3(0, -0.9, PI / 2))
			],
		],
		_material(Color(0.74, 0.72, 0.64))
	)


static func _vela() -> Mesh:
	var m := ArrayMesh.new()
	var corpo := _juntar(
		[[_cilindro(0.05, 0.06, 0.28, 6), _t(Vector3(0, 0.14, 0))]],
		_material(Color(0.8, 0.77, 0.66))
	)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, corpo.surface_get_arrays(0))
	m.surface_set_material(0, corpo.surface_get_material(0))
	var chama := _juntar(
		[[_cilindro(0.0, 0.035, 0.11, 5), _t(Vector3(0, 0.34, 0))]],
		_material(Color(1.0, 0.75, 0.35), Color(1.0, 0.6, 0.2))
	)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, chama.surface_get_arrays(0))
	m.surface_set_material(1, chama.surface_get_material(0))
	return m
