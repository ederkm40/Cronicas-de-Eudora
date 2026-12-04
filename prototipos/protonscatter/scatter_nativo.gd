class_name ScatterNativo
extends Node3D
## Alternativa própria ao ProtonScatter, só com recursos do Godot: amostragem de Poisson
## (Bridson) ou pontos aleatórios na área, descarte das áreas proibidas e um MultiMesh por peça.
## Determinística pela semente (o mesmo lugar sempre gera as mesmas peças) e sem threads.

var instancias := 0
var por_peca := {}


func gerar(semente: int, densidade: float) -> void:
	limpar()
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var por_malha := {}  ## peça -> Array[Transform3D]
	for grupo: Dictionary in ReceitaNecropole.GRUPOS:
		var pontos: PackedVector2Array
		if grupo.metodo == "poisson":
			pontos = poisson(
				ReceitaNecropole.area(), float(grupo.raio) / sqrt(maxf(densidade, 0.1)), rng
			)
		else:
			pontos = aleatorio(
				ReceitaNecropole.area(), int(float(grupo.quantidade) * densidade), rng
			)
		var nomes: Array = grupo.pecas.keys()
		var pesos: Array = grupo.pecas.values()
		var total := 0.0
		for w in pesos:
			total += float(w)
		for p in pontos:
			if ReceitaNecropole.proibido(p):
				continue
			var nome: String = _sortear(nomes, pesos, total, rng)
			var escala := 1.0 + rng.randf() * float(grupo.escala)
			var base := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * escala)
			if not por_malha.has(nome):
				por_malha[nome] = []
			por_malha[nome].append(Transform3D(base, Vector3(p.x, 0.0, p.y)))
	for nome: String in por_malha:
		var lista: Array = por_malha[nome]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ModelosNecropole.malha(nome)
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.name = nome
		add_child(mmi)
		por_peca[nome] = lista.size()
		instancias += lista.size()


func limpar() -> void:
	for c in get_children():
		c.queue_free()
	instancias = 0
	por_peca = {}


func _sortear(nomes: Array, pesos: Array, total: float, rng: RandomNumberGenerator) -> String:
	var r := rng.randf() * total
	for i in nomes.size():
		r -= float(pesos[i])
		if r <= 0.0:
			return String(nomes[i])
	return String(nomes[-1])


## Poisson em disco (Bridson): pontos com distância mínima `raio` entre si.
static func poisson(area: Rect2, raio: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var celula := raio / sqrt(2.0)
	var colunas := int(ceil(area.size.x / celula))
	var linhas := int(ceil(area.size.y / celula))
	var grade := PackedInt32Array()
	grade.resize(colunas * linhas)
	grade.fill(-1)
	var pontos := PackedVector2Array()
	var ativos: Array[int] = []
	var primeiro := area.position + Vector2(rng.randf(), rng.randf()) * area.size
	_inserir(primeiro, pontos, ativos, grade, area, celula, colunas)
	while not ativos.is_empty():
		var k := rng.randi_range(0, ativos.size() - 1)
		var origem := pontos[ativos[k]]
		var achou := false
		for tentativa in 20:
			var ang := rng.randf() * TAU
			var dist := raio * (1.0 + rng.randf())
			var candidato := origem + Vector2(cos(ang), sin(ang)) * dist
			if not area.has_point(candidato):
				continue
			if _longe(candidato, pontos, grade, area, celula, colunas, linhas, raio):
				_inserir(candidato, pontos, ativos, grade, area, celula, colunas)
				achou = true
				break
		if not achou:
			ativos.remove_at(k)
	return pontos


static func aleatorio(
	area: Rect2, quantidade: int, rng: RandomNumberGenerator
) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in quantidade:
		pontos.append(area.position + Vector2(rng.randf(), rng.randf()) * area.size)
	return pontos


static func _inserir(
	p: Vector2,
	pontos: PackedVector2Array,
	ativos: Array[int],
	grade: PackedInt32Array,
	area: Rect2,
	celula: float,
	colunas: int
) -> void:
	pontos.append(p)
	ativos.append(pontos.size() - 1)
	var c := Vector2i((p - area.position) / celula)
	grade[c.y * colunas + c.x] = pontos.size() - 1


static func _longe(
	p: Vector2,
	pontos: PackedVector2Array,
	grade: PackedInt32Array,
	area: Rect2,
	celula: float,
	colunas: int,
	linhas: int,
	raio: float
) -> bool:
	var c := Vector2i((p - area.position) / celula)
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var x := c.x + dx
			var y := c.y + dy
			if x < 0 or y < 0 or x >= colunas or y >= linhas:
				continue
			var i := grade[y * colunas + x]
			if i >= 0 and pontos[i].distance_squared_to(p) < raio * raio:
				return false
	return true
