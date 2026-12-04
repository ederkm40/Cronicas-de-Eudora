extends Node
## Protótipo 0.10-alpha: o mesmo roteiro de áudio tocado por dois "motores":
##   "sm"    = Godot Sound Manager (addon, MIT), com barramentos Música / Efeitos / Interface;
##   "atual" = o SoundBank do jogo (10 vozes em anel) + MusicaNativa (2 players com crossfade).
## Os sons são os mesmos do jogo (gerados por código pelo SoundBank).
##
## Parâmetros (Web: na URL, ?auto=1; computador: depois de "--", --auto):
##   auto=1     roda a bateria nos dois motores e publica o resultado em window.__poc
##   saida=...  (só computador) grava o resultado em JSON
## Na Web, a bateria só começa depois do primeiro toque/clique (regra de autoplay).

const BASE := "res://addons/sound_manager/"
const BARRAMENTOS := ["Music", "SFX", "UI", "Ambiente"]
const COMBATE := [&"golpe", &"abate", &"orbe", &"dano"]
const HABILIDADES := [&"explosao", &"fenda", &"mao_da_cripta", &"sino"]

var motor := "sm"
var resultados: Array = []
var args := {}

var _sm: Node
var _bank: SoundBank
var _musica: MusicaNativa
var _faixas := {}
var _ambiente_sm: AudioStreamWAV
var _rotulo: Label
var _log: PackedStringArray = []
var _liberado := false
var _js_cmd: JavaScriptObject


func _ready() -> void:
	args = _ler_args()
	_criar_barramentos()
	_bank = SoundBank.new()
	_bank.name = "SoundBank"
	add_child(_bank)
	_musica = MusicaNativa.new()
	_musica.bus = "Music"
	add_child(_musica)
	var t0 := Time.get_ticks_usec()
	_faixas = {
		"calma": MusicaProcedural.faixa("calma"), "combate": MusicaProcedural.faixa("combate")
	}
	_anotar("2 faixas de 8 s sintetizadas em %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	_ambiente_sm = _bank._make(SoundBank.AMBIENCE_SECONDS, Callable(_bank, "_ambience_necropole"))
	_ambiente_sm.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_ambiente_sm.loop_end = int(SoundBank.AMBIENCE_SECONDS * SoundBank.RATE)
	if ResourceLoader.exists(BASE + "sound_manager.gd"):
		_sm = load(BASE + "sound_manager.gd").new()
		_sm.name = "SoundManager"
		add_child(_sm)
	else:
		motor = "atual"
		_anotar("Sound Manager não preparado (rode preparar.sh): só o motor atual.")
	_interface()
	_ligar_js()
	_liberado = not OS.has_feature("web")
	if args.get("auto", "") == "1":
		while not _liberado:
			await get_tree().process_frame
		await bateria()


func _unhandled_input(evento: InputEvent) -> void:
	if not _liberado and (evento is InputEventMouseButton or evento is InputEventScreenTouch):
		_liberado = true
		_anotar("Primeiro toque: o navegador liberou o áudio.")


# ------------------------------------------------------------------ as duas implementações


func _criar_barramentos() -> void:
	for nome: String in BARRAMENTOS:
		if AudioServer.get_bus_index(nome) >= 0:
			continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nome)
		AudioServer.set_bus_send(i, "Master")


func efeito(som: StringName, tom: float = 1.0) -> void:
	if motor == "sm":
		_sm.play_sound_with_pitch(_bank.stream_of(som), tom)
	else:
		_bank.play(som, tom)


func interface_som(som: StringName) -> void:
	if motor == "sm":
		_sm.play_ui_sound(_bank.stream_of(som))
	else:
		_bank.play(som)


func ambiente(ligar: bool) -> void:
	if motor == "sm":
		if ligar:
			_sm.play_ambient_sound(_ambiente_sm, 1.0, "Ambiente")
		else:
			_sm.stop_all_ambient_sounds(0.5)
	else:
		_bank.play_ambience(&"necropole" if ligar else &"")


func musica(faixa: String, transicao: float) -> void:
	if motor == "sm":
		_sm.play_music(_faixas[faixa], transicao)
	else:
		_musica.tocar(_faixas[faixa], transicao)


func parar_musica() -> void:
	if motor == "sm":
		_sm.stop_music(0.5)
	else:
		_musica.parar(0.5)


## Para um efeito longo que está tocando. O SoundBank atual não tem essa função.
func parar_efeito(som: StringName) -> bool:
	if motor == "sm":
		_sm.stop_sound(_bank.stream_of(som))
		return true
	return false


## Volume (0 a 1) de um barramento. O jogo atual só tem o "Master" (liga/desliga o som).
func volume(barramento: String, valor: float) -> void:
	if motor == "sm":
		match barramento:
			"Music":
				_sm.set_music_volume(valor)
			"SFX":
				_sm.set_sound_volume(valor)
			"UI":
				_sm.set_ui_sound_volume(valor)
	else:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(barramento), linear_to_db(valor))


# ------------------------------------------------------------------ medições


func _no_motor() -> Node:
	return _sm if motor == "sm" else _bank


## [players existentes, players tocando] no motor (efeitos e interface).
func _players() -> Array:
	var total := 0
	var tocando := 0
	for p in _no_motor().find_children("*", "AudioStreamPlayer", true, false):
		total += 1
		tocando += int((p as AudioStreamPlayer).playing)
	return [total, tocando]


func _tocando_stream(stream: AudioStream) -> int:
	var n := 0
	for p in _no_motor().find_children("*", "AudioStreamPlayer", true, false):
		var ap := p as AudioStreamPlayer
		n += int(ap.playing and ap.stream == stream)
	return n


func _volumes_musica() -> Array:
	if motor == "atual":
		return _musica.volumes()
	var v := []
	for p in _sm.music.find_children("*", "AudioStreamPlayer", true, false):
		var ap := p as AudioStreamPlayer
		if ap.playing:
			v.append(snappedf(ap.volume_db, 0.1))
	return v


func _faixas_tocando() -> Array:
	var no: Node = _musica if motor == "atual" else _sm.music
	var nomes := []
	for p in no.find_children("*", "AudioStreamPlayer", true, false):
		var ap := p as AudioStreamPlayer
		if ap.playing and ap.volume_db > -60.0:
			nomes.append(_faixas.find_key(ap.stream))
	return nomes


func bateria() -> void:
	# "sm_caminho": o mesmo Sound Manager, mas com um caminho falso nas faixas geradas em
	# código (o addon reconhece a faixa pelo resource_path, que é vazio nesse caso).
	for m: String in ["sm", "sm_caminho", "atual"]:
		if m.begins_with("sm") and _sm == null:
			continue
		motor = "atual" if m == "atual" else "sm"
		if m == "sm_caminho":
			for nome: String in _faixas:
				_faixas[nome].take_over_path("res://virtual/musica_%s.tres" % nome)
		var registro := await roteiro()
		registro.motor = m
		resultados.append(registro)
		parar_musica()
		ambiente(false)
		await _esperar(1.0)
	_anotar("Bateria concluída.")
	if args.has("saida"):
		var f := FileAccess.open(String(args.saida), FileAccess.WRITE)
		f.store_string(JSON.stringify(resultados, "  "))
		f.close()
		get_tree().quit()
	_publicar(true)


## O roteiro de 8 etapas do pedido, medido. Retorna o registro do motor.
func roteiro() -> Dictionary:
	var r := {"motor": motor, "web": OS.has_feature("web")}
	var mem0 := Performance.get_monitor(Performance.MEMORY_STATIC)
	r.players_inicio = _players()[0]
	# 1. ambiente + música
	ambiente(true)
	musica("calma", 0.0)
	await _esperar(1.0)
	r["1_musica_e_ambiente"] = _volumes_musica()
	# 2. interface
	interface_som(&"nivel")
	await _esperar(0.2)
	r["2_interface_tocando"] = _players()[1]
	# 3 e 5. combate: 120 pedidos em 1 s (2 por quadro), com tom variado
	var custo := 0
	var pico := [0, 0]
	for i in 60:
		for k in 2:
			var t0 := Time.get_ticks_usec()
			efeito(COMBATE[(i + k) % COMBATE.size()], randf_range(0.9, 1.1))
			custo += Time.get_ticks_usec() - t0
		await get_tree().process_frame
		var agora := _players()
		pico = [maxi(pico[0], agora[0]), maxi(pico[1], agora[1])]
	r["3_combate_custo_us_por_pedido"] = snappedf(custo / 120.0, 0.1)
	r["3_combate_pico_players"] = pico[0]
	r["3_combate_pico_tocando"] = pico[1]
	# 4. habilidades: 4 sons longos ao mesmo tempo
	for som: StringName in HABILIDADES:
		efeito(som)
	await get_tree().process_frame
	await get_tree().process_frame
	r["4_habilidades_tocando"] = _players()[1]
	# 6. transição de faixa (2 s): no meio, as duas faixas tocam juntas
	musica("combate", 2.0)
	await _esperar(1.0)
	r["6_transicao_meio_db"] = _volumes_musica()
	await _esperar(1.6)
	r["6_transicao_fim_db"] = _volumes_musica()
	r["6_faixa_tocando_no_fim"] = _faixas_tocando()
	# 7. volumes independentes
	volume("Music", 0.3)
	volume("SFX", 0.6)
	volume("UI", 1.0)
	r["7_volumes_db"] = {}
	for b: String in ["Master", "Music", "SFX", "UI"]:
		var vol := AudioServer.get_bus_volume_db(AudioServer.get_bus_index(b))
		r["7_volumes_db"][b] = snappedf(vol, 0.1)
	volume("Music", 1.0)
	volume("SFX", 1.0)
	# 8. tocar e parar um efeito longo
	efeito(&"fase")
	await _esperar(0.1)
	var antes := _tocando_stream(_bank.stream_of(&"fase"))
	var parou := parar_efeito(&"fase")
	await get_tree().process_frame
	await get_tree().process_frame
	r["8_parar"] = {
		"tocando_antes": antes,
		"tem_funcao": parou,
		"tocando_depois": _tocando_stream(_bank.stream_of(&"fase")),
	}
	# Acúmulo: 5 rajadas de 60 sons; depois de cada uma, quantos players sobram
	var sobras := []
	for rodada in 5:
		for i in 60:
			efeito(COMBATE[i % COMBATE.size()], randf_range(0.8, 1.2))
			if i % 3 == 0:
				await get_tree().process_frame
		await _esperar(1.2)
		sobras.append(_players()[0])
	r["acumulo_players_apos_rajadas"] = sobras
	r.memoria_extra_mb = snappedf(
		(Performance.get_monitor(Performance.MEMORY_STATIC) - mem0) / 1048576.0, 0.01
	)
	_anotar(JSON.stringify(r))
	return r


# ------------------------------------------------------------------ interface


func _interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	var fundo := ColorRect.new()
	fundo.color = Color("#14141a")
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(fundo)
	var rolagem := ScrollContainer.new()
	rolagem.set_anchors_preset(Control.PRESET_FULL_RECT)
	rolagem.offset_left = 12
	rolagem.offset_right = -12
	rolagem.offset_top = 12
	rolagem.offset_bottom = -12
	camada.add_child(rolagem)
	var raiz := VBoxContainer.new()
	raiz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(raiz)
	var linha := HFlowContainer.new()
	raiz.add_child(linha)
	for par: Array in [
		["motor", "Motor: " + _nome_motor()],
		["ambiente", "1 Ambiente"],
		["calma", "Música calma"],
		["ui", "2 Interface"],
		["combate", "3 Combate"],
		["habilidade", "4 Habilidades"],
		["rajada", "5 Rajada (120 sons)"],
		["transicao", "6 Transição de música"],
		["longo", "8 Tocar som longo"],
		["parar", "8 Parar som longo"],
		["silencio", "Silêncio"],
		["bateria", "Bateria completa"],
	]:
		var b := Button.new()
		b.text = String(par[1])
		b.name = String(par[0])
		b.custom_minimum_size = Vector2(0, 48)
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(_clicar.bind(String(par[0]), b))
		linha.add_child(b)
	for b: String in ["Music", "SFX", "UI"]:
		var caixa := HBoxContainer.new()
		var nome := Label.new()
		nome.text = "7 Volume %s" % {"Music": "música", "SFX": "efeitos", "UI": "interface"}[b]
		nome.custom_minimum_size = Vector2(210, 0)
		nome.add_theme_font_size_override("font_size", 18)
		caixa.add_child(nome)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = 1.0
		s.custom_minimum_size = Vector2(0, 40)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.value_changed.connect(func(v: float) -> void: volume(b, v))
		caixa.add_child(s)
		raiz.add_child(caixa)
	_rotulo = Label.new()
	_rotulo.add_theme_font_size_override("font_size", 15)
	_rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	raiz.add_child(_rotulo)
	if OS.has_feature("web"):
		_anotar("Toque ou clique em qualquer lugar para liberar o áudio (regra dos navegadores).")


func _nome_motor() -> String:
	return "Sound Manager" if motor == "sm" else "atual (SoundBank)"


func _clicar(qual: String, botao: Button = null) -> void:
	_liberado = true
	match qual:
		"motor":
			if _sm:
				parar_musica()
				ambiente(false)
				motor = "atual" if motor == "sm" else "sm"
			if botao:
				botao.text = "Motor: " + _nome_motor()
		"ambiente":
			ambiente(true)
		"calma":
			musica("calma", 0.0)
		"ui":
			interface_som(&"nivel")
		"combate":
			efeito(&"golpe")
			efeito(&"abate", 1.1)
		"habilidade":
			for som: StringName in HABILIDADES:
				efeito(som)
		"rajada":
			for i in 120:
				efeito(COMBATE[i % COMBATE.size()], randf_range(0.9, 1.1))
				if i % 2 == 1:
					await get_tree().process_frame
		"transicao":
			musica("combate", 2.0)
		"longo":
			efeito(&"fase")
		"parar":
			if not parar_efeito(&"fase"):
				_anotar("O SoundBank atual não tem função para parar um som específico.")
		"silencio":
			parar_musica()
			ambiente(false)
		"bateria":
			await bateria()
	_anotar("%s: players %s (existentes, tocando)" % [_nome_motor(), str(_players())])


func _anotar(texto: String) -> void:
	print(texto)
	_log.append(texto)
	if _log.size() > 14:
		_log.remove_at(0)
	if _rotulo:
		_rotulo.text = "\n".join(_log)


# ------------------------------------------------------------------ Web e argumentos


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout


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


func _publicar(fim := false) -> void:
	if not OS.has_feature("web"):
		return
	var janela := JavaScriptBridge.get_interface("window")
	janela.__poc_resultados = JSON.stringify(resultados)
	if fim:
		janela.__poc_fim = "sim"


func _ligar_js() -> void:
	if not OS.has_feature("web"):
		return
	_js_cmd = JavaScriptBridge.create_callback(_cmd_js)
	JavaScriptBridge.get_interface("window").__poc_cmd = _js_cmd


## Comando vindo do navegador: o nome de um botão (ex.: "transicao").
func _cmd_js(argumentos: Array) -> void:
	_clicar(str(argumentos[0]))
