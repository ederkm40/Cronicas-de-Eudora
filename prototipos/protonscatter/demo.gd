extends Node3D
## Protótipo 0.10-alpha: o mesmo trecho da Necrópole Silente montado de três jeitos
## (ProtonScatter, alternativa própria e sem decoração), com medições na tela.
##
## Parâmetros (Web: na URL, ?auto=1; computador: depois de "--", --auto):
##   auto=1      roda a bateria de medições sozinho e publica o resultado em window.__poc
##   thread=1    também testa o ProtonScatter com Thread (no fim da bateria)
##   saida=...   (só computador) grava o resultado em JSON
##   capturas=.. (só computador) pasta para salvar capturas de cada etapa

const FUNDO := Color("#0a0a10")
const CHAO := [Color("#1a1a1e"), Color("#34343c")]

var modo := "nativo"
var densidade := 1.0
var semente := 7
var visao_geral := false
var resultados: Array = []
var args := {}

var _camera: Camera3D
var _rig: Node3D
var _modelos: Node3D
var _nativo: ScatterNativo
var _proton: MontagemProton
var _rotulo: Label
var _botoes := {}
var _ultima := {}
var _atores: MultiMesh
var _tempo := 0.0
var _js_cmd: JavaScriptObject
var _memoria_vazia := 0.0
var _proton_pronto := false


func _ready() -> void:
	args = _ler_args()
	_ambiente()
	_chao()
	_camera_iso()
	_modelos = Node3D.new()
	_modelos.name = "Modelos"
	_modelos.visible = false
	add_child(_modelos)
	for nome: String in ModelosNecropole.PECAS:
		var mi := MeshInstance3D.new()
		mi.name = nome
		mi.mesh = ModelosNecropole.malha(nome)
		_modelos.add_child(mi)
	_nativo = ScatterNativo.new()
	_nativo.name = "Nativo"
	add_child(_nativo)
	_proton = MontagemProton.new()
	_proton.name = "Proton"
	add_child(_proton)
	_criar_atores()
	_interface()
	_ligar_js()
	await _quadros(5)
	_memoria_vazia = Performance.get_monitor(Performance.MEMORY_STATIC)
	if args.get("auto", "") == "1":
		await bateria()
	else:
		await aplicar("nativo" if not MontagemProton.disponivel() else "proton", 1.0)


func _process(delta: float) -> void:
	_tempo += delta
	_mover_atores()
	if not visao_geral:
		_rig.position = Vector3(sin(_tempo * 0.15) * 9.0, 0.0, cos(_tempo * 0.11) * 9.0)


## Monta o cenário num modo e mede. Retorna o registro da medição.
func aplicar(novo_modo: String, nova_densidade: float, thread := false) -> Dictionary:
	modo = novo_modo
	densidade = nova_densidade
	_nativo.limpar()
	_proton.limpar()
	await _quadros(3)
	var registro := {
		"modo": modo,
		"densidade": densidade,
		"thread": thread,
		"web": OS.has_feature("web"),
		"threads_disponiveis": OS.has_feature("threads"),
	}
	var inicio := Time.get_ticks_usec()
	if modo == "nativo":
		_nativo.gerar(semente, densidade)
		registro.instancias = _nativo.instancias
		registro.multimeshes = _nativo.get_child_count()
		registro.geracao_ms = (Time.get_ticks_usec() - inicio) / 1000.0
		registro.concluiu = true
	elif modo.begins_with("proton"):
		if not MontagemProton.disponivel():
			registro.erro = "addon ausente (rode preparar.sh)"
			registro.concluiu = false
		else:
			_proton.usar_thread = thread
			_proton.usar_chunks = modo != "proton_sem_blocos"
			_proton.montar(_modelos, semente, densidade)
			# Lambdas do GDScript copiam variáveis locais: o aviso vem por um membro.
			var limite := Time.get_ticks_msec() + 8000
			_proton_pronto = false
			_proton.pronto.connect(_ao_proton_pronto, CONNECT_ONE_SHOT)
			while not _proton_pronto and Time.get_ticks_msec() < limite:
				await get_tree().process_frame
			if _proton.pronto.is_connected(_ao_proton_pronto):
				_proton.pronto.disconnect(_ao_proton_pronto)
			registro.concluiu = _proton_pronto
			registro.geracao_ms = (Time.get_ticks_usec() - inicio) / 1000.0
			registro.instancias = _proton.instancias
			registro.multimeshes = _proton.multimeshes
	else:
		registro.instancias = 0
		registro.multimeshes = 0
		registro.geracao_ms = 0.0
		registro.concluiu = true
	await _quadros(20)
	registro.merge(await _medir(90))
	_ultima = registro
	_atualizar_rotulo()
	_publicar()
	return registro


func _ao_proton_pronto() -> void:
	_proton_pronto = true


## Bateria: vazio, nativo e ProtonScatter em duas densidades, nas duas visões.
func bateria() -> void:
	var etapas := [
		["vazio", 1.0],
		["nativo", 1.0],
		["proton", 1.0],
		["proton_sem_blocos", 1.0],
		["nativo", 2.0],
		["proton", 2.0],
		["proton_sem_blocos", 2.0],
	]
	for e: Array in etapas:
		for geral in [false, true]:
			visao_geral = geral
			_ajustar_camera()
			var r := await aplicar(String(e[0]), float(e[1]))
			r.visao = "geral" if geral else "jogo"
			resultados.append(r)
			_salvar_captura("%s_%s_%s" % [e[0], str(e[1]).replace(".", "_"), r.visao])
	visao_geral = false
	_ajustar_camera()
	if args.get("thread", "") == "1":
		var r := await aplicar("proton", 1.0, true)
		r.visao = "jogo"
		resultados.append(r)
	_publicar(true)
	var json := JSON.stringify(resultados, "  ")
	print("RESULTADOS ", JSON.stringify(resultados))
	if args.has("saida"):
		var f := FileAccess.open(String(args.saida), FileAccess.WRITE)
		f.store_string(json)
		f.close()
	if not OS.has_feature("web") and args.get("auto", "") == "1":
		get_tree().quit()


func _medir(quadros: int) -> Dictionary:
	var tempos := PackedFloat32Array()
	var antes := Time.get_ticks_usec()
	var chamadas := 0.0
	var primitivas := 0.0
	var objetos := 0.0
	for i in quadros:
		await get_tree().process_frame
		var agora := Time.get_ticks_usec()
		tempos.append((agora - antes) / 1000.0)
		antes = agora
		chamadas = maxf(
			chamadas, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		)
		primitivas = maxf(
			primitivas, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		)
		objetos = maxf(objetos, Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var soma := 0.0
	for t in tempos:
		soma += t
	var ordenados := tempos.duplicate()
	ordenados.sort()
	return {
		"quadro_ms_media": snappedf(soma / tempos.size(), 0.01),
		"quadro_ms_p95": snappedf(ordenados[int(ordenados.size() * 0.95)], 0.01),
		"draw_calls": int(chamadas),
		"primitivas": int(primitivas),
		"objetos_desenhados": int(objetos),
		"nos": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"memoria_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"memoria_extra_mb":
		snappedf(
			(Performance.get_monitor(Performance.MEMORY_STATIC) - _memoria_vazia) / 1048576.0, 0.1
		),
	}


# ------------------------------------------------------------------ cena


func _ambiente() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = FUNDO
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a0b8b0")
	env.ambient_light_energy = 0.5
	env.fog_enabled = true
	env.fog_light_color = Color("#22262c")
	env.fog_density = 0.035
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55.0, 30.0, 0.0)
	sol.light_color = Color("#c8d8d0")
	sol.light_energy = 1.0
	add_child(sol)


func _chao() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 base_color : source_color;
uniform vec4 line_color : source_color;
varying vec3 world_pos;
void vertex() { world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 coord = world_pos.xz / 2.0;
	vec2 grid = abs(fract(coord - 0.5) - 0.5) / fwidth(coord);
	float line = 1.0 - min(min(grid.x, grid.y), 1.0);
	ALBEDO = mix(base_color.rgb, line_color.rgb, line);
	ROUGHNESS = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("base_color", CHAO[0])
	m.set_shader_parameter("line_color", CHAO[1])
	var plano := PlaneMesh.new()
	plano.size = Vector2(80, 80)
	var mi := MeshInstance3D.new()
	mi.mesh = plano
	mi.material_override = m
	add_child(mi)


func _camera_iso() -> void:
	_rig = Node3D.new()
	_rig.rotation_degrees = Vector3(-40.0, 45.0, 0.0)
	add_child(_rig)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.near = 0.1
	_camera.far = 200.0
	_camera.position = Vector3(0, 0, 40)
	_rig.add_child(_camera)
	_ajustar_camera()
	get_viewport().size_changed.connect(_ajustar_camera)


## Mesmo enquadramento do jogo (14 m de largura em pé, 11 m de altura deitado) ou visão geral.
func _ajustar_camera() -> void:
	if _camera == null:
		return
	var tela := get_viewport().get_visible_rect().size
	var deitado := tela.x > tela.y
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT if deitado else Camera3D.KEEP_WIDTH
	if visao_geral:
		_camera.size = 46.0 if not deitado else 34.0
		_rig.position = Vector3.ZERO
	else:
		_camera.size = 11.0 if deitado else 14.0


## O "jogo" em cena: o jogador e 40 inimigos andando, para julgar a leitura com o cenário.
func _criar_atores() -> void:
	var corpo := CapsuleMesh.new()
	corpo.radius = 0.32
	corpo.height = 1.1
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	corpo.material = mat
	_atores = MultiMesh.new()
	_atores.transform_format = MultiMesh.TRANSFORM_3D
	_atores.use_colors = true
	_atores.mesh = corpo
	_atores.instance_count = 41
	for i in 41:
		_atores.set_instance_color(i, Color(0.3, 0.7, 1.0) if i == 0 else Color(0.8, 0.22, 0.2))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _atores
	add_child(mmi)  # no próprio mundo (filho da câmera, herdaria a rotação dela)


func _mover_atores() -> void:
	var centro := _rig.position
	_atores.set_instance_transform(0, Transform3D(Basis(), centro + Vector3(0, 0.55, 0)))
	for i in range(1, 41):
		var a := TAU * i / 40.0 + _tempo * 0.4
		var r := 3.0 + (i % 5) * 0.8
		_atores.set_instance_transform(
			i, Transform3D(Basis(), centro + Vector3(cos(a) * r, 0.55, sin(a) * r))
		)


# ------------------------------------------------------------------ interface


func _interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	var raiz := VBoxContainer.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.offset_left = 12
	raiz.offset_right = -12
	raiz.offset_top = 12
	raiz.offset_bottom = -12
	camada.add_child(raiz)
	var linha := HFlowContainer.new()
	raiz.add_child(linha)
	for par: Array in [
		["proton", "ProtonScatter"],
		["nativo", "Alternativa própria"],
		["vazio", "Sem decoração"],
		["densidade", "Densidade 1x"],
		["visao", "Visão: jogo"],
		["semente", "Nova semente"],
	]:
		var b := Button.new()
		b.text = String(par[1])
		b.custom_minimum_size = Vector2(0, 48)
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(_clicar.bind(String(par[0])))
		linha.add_child(b)
		_botoes[par[0]] = b
	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	espaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(espaco)
	var fundo := PanelContainer.new()
	raiz.add_child(fundo)
	_rotulo = Label.new()
	_rotulo.add_theme_font_size_override("font_size", 16)
	_rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fundo.add_child(_rotulo)
	if not MontagemProton.disponivel():
		_botoes.proton.disabled = true


func _clicar(qual: String) -> void:
	match qual:
		"densidade":
			densidade = 2.0 if densidade < 1.5 else (3.0 if densidade < 2.5 else 1.0)
			_botoes.densidade.text = "Densidade %dx" % int(densidade)
			await aplicar(modo, densidade)
		"visao":
			visao_geral = not visao_geral
			_botoes.visao.text = "Visão: geral" if visao_geral else "Visão: jogo"
			_ajustar_camera()
		"semente":
			semente += 1
			await aplicar(modo, densidade)
		_:
			await aplicar(qual, densidade)


func _atualizar_rotulo() -> void:
	var r := _ultima
	var nome := {
		"proton": "ProtonScatter",
		"proton_sem_blocos": "ProtonScatter sem blocos",
		"nativo": "Alternativa própria",
		"vazio": "Sem decoração",
	}
	var texto := (
		"%s · densidade %sx · %d peças · %d MultiMesh\n"
		% [
			nome.get(r.modo, r.modo),
			str(r.densidade),
			int(r.get("instancias", 0)),
			int(r.get("multimeshes", 0))
		]
	)
	texto += (
		"Geração: %.1f ms · quadro: %.2f ms (p95 %.2f) · draw calls: %d\n"
		% [
			float(r.get("geracao_ms", 0.0)),
			float(r.get("quadro_ms_media", 0.0)),
			float(r.get("quadro_ms_p95", 0.0)),
			int(r.get("draw_calls", 0))
		]
	)
	texto += (
		"Memória: %.1f MB (+%.1f) · nós: %d · Web: %s · threads: %s"
		% [
			float(r.get("memoria_mb", 0.0)),
			float(r.get("memoria_extra_mb", 0.0)),
			int(r.get("nos", 0)),
			"sim" if r.web else "não",
			"sim" if r.threads_disponiveis else "não"
		]
	)
	if not r.get("concluiu", true):
		texto += "\nNÃO CONCLUIU: " + String(r.get("erro", "a geração não terminou em 8 s"))
	_rotulo.text = texto


# ------------------------------------------------------------------ Web e argumentos


func _ler_args() -> Dictionary:
	var saida := {}
	if OS.has_feature("web"):
		var busca := str(JavaScriptBridge.eval("window.location.search", true))
		for parte in busca.trim_prefix("?").split("&", false):
			var kv := parte.split("=", true, 1)
			saida[kv[0]] = kv[1] if kv.size() > 1 else "1"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			saida[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return saida


## Na Web, o resultado fica em window.__poc (o teste do navegador lê por lá).
func _publicar(fim := false) -> void:
	if not OS.has_feature("web"):
		return
	var janela := JavaScriptBridge.get_interface("window")
	janela.__poc_ultima = JSON.stringify(_ultima)
	if fim:
		janela.__poc_resultados = JSON.stringify(resultados)
		janela.__poc_fim = "sim"


func _ligar_js() -> void:
	if not OS.has_feature("web"):
		return
	_js_cmd = JavaScriptBridge.create_callback(_cmd_js)
	JavaScriptBridge.get_interface("window").__poc_cmd = _js_cmd


## Comando vindo do navegador: "modo,densidade,visao" (ex.: "proton,2,geral").
func _cmd_js(argumentos: Array) -> void:
	var partes := str(argumentos[0]).split(",")
	visao_geral = partes.size() > 2 and partes[2] == "geral"
	_ajustar_camera()
	aplicar(partes[0], float(partes[1]) if partes.size() > 1 else 1.0)


func _salvar_captura(nome: String) -> void:
	if OS.has_feature("web") or not args.has("capturas"):
		return
	var img := get_viewport().get_texture().get_image()
	img.save_png(String(args.capturas).path_join(nome + ".png"))


func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame
