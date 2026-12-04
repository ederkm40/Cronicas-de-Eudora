class_name MontagemProton
extends Node3D
## Monta a mesma receita com o ProtonScatter: um nó ProtonScatter por grupo, com
## ScatterItem (peças), ScatterShape (área e áreas proibidas, "negative") e a pilha de
## modificadores (criar pontos + girar/escalar). Os scripts do addon são carregados com load()
## para o protótipo abrir mesmo sem o addon (aí só a alternativa própria funciona).

signal pronto

const BASE := "res://addons/proton_scatter/src/"

var usar_thread := false  ## false = dbg_disable_thread (obrigatório na Web sem threads).
var usar_chunks := true  ## Padrão do addon: divide cada peça em blocos de 15 m.
var instancias := 0
var multimeshes := 0
var _faltam := 0


static func disponivel() -> bool:
	return ResourceLoader.exists(BASE + "scatter.gd")


func montar(modelos: Node3D, semente: int, densidade: float) -> void:
	limpar()
	_faltam = ReceitaNecropole.GRUPOS.size()
	var i := 0
	for grupo: Dictionary in ReceitaNecropole.GRUPOS:
		var s: Node3D = load(BASE + "scatter.gd").new()
		s.name = "Scatter_" + String(grupo.nome)
		s.global_seed = semente + i * 101
		s.dbg_disable_thread = not usar_thread
		s.force_rebuild_on_load = false
		s.use_chunks = usar_chunks
		s.modifier_stack = _pilha(grupo, densidade)
		for peca: String in grupo.pecas:
			var item: Node3D = load(BASE + "scatter_item.gd").new()
			item.name = peca
			item.proportion = int(grupo.pecas[peca])
			item.source = 0
			item.lod_generate = false
			item.override_cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			s.add_child(item)
			item.path = String(modelos.get_path()) + "/" + peca
		var lado := ReceitaNecropole.LADO
		s.add_child(_forma("box", Vector3(lado, 1.0, lado), false))
		s.add_child(_forma("sphere", Vector3.ONE * ReceitaNecropole.CLAREIRA_RAIO, true))
		s.add_child(_forma("box", Vector3(ReceitaNecropole.CAMINHO_LARGURA, 1.0, lado + 2.0), true))
		s.build_completed.connect(_ao_terminar)
		add_child(s)
		s.full_rebuild()
		i += 1


func limpar() -> void:
	for c in get_children():
		remove_child(c)
		c.free()
	instancias = 0
	multimeshes = 0


func _pilha(grupo: Dictionary, densidade: float) -> Resource:
	var pilha: Resource = load(BASE + "stack/modifier_stack.gd").new()
	var criar: Resource
	if grupo.metodo == "poisson":
		criar = load(BASE + "modifiers/create_inside_poisson.gd").new()
		criar.radius = float(grupo.raio) / sqrt(maxf(densidade, 0.1))
	else:
		criar = load(BASE + "modifiers/create_inside_random.gd").new()
		criar.amount = int(float(grupo.quantidade) * densidade)
	criar.restrict_height = true
	pilha.stack.append(criar)
	var variar: Resource = load(BASE + "modifiers/randomize_transforms.gd").new()
	variar.rotation = Vector3(0.0, 360.0, 0.0)
	variar.scale = Vector3.ONE * float(grupo.escala)
	pilha.stack.append(variar)
	return pilha


func _forma(tipo: String, tamanho: Vector3, negativa: bool) -> Node3D:
	var no: Node3D = load(BASE + "scatter_shape.gd").new()
	var forma: Resource
	if tipo == "box":
		forma = load(BASE + "shapes/box_shape.gd").new()
		forma.size = tamanho
	else:
		forma = load(BASE + "shapes/sphere_shape.gd").new()
		forma.radius = tamanho.x
	no.shape = forma
	no.negative = negativa
	return no


func _ao_terminar() -> void:
	_faltam -= 1
	if _faltam > 0:
		return
	instancias = 0
	multimeshes = 0
	_contar(self)
	pronto.emit()


func _contar(no: Node) -> void:
	for c in no.get_children():
		if c is MultiMeshInstance3D and c.multimesh:
			instancias += c.multimesh.instance_count
			multimeshes += 1
		_contar(c)
