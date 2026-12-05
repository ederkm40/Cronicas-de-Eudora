extends Node
## Cena de estresse de desempenho (0.11-alpha). Independente das partidas reais: abre a
## partida de verdade (Main, com todos os sistemas) num cenário pesado e plausível de fim de
## partida, mede e publica um relatório. Não é um modo de jogo e não vai na build publicada
## (fica de fora do preset "Web" em `export_presets.cfg`).
##
## Cenário (sempre o mesmo, com sorteio fixo):
## - Necromante na Necrópole Silente (lacaios, restos, decoração e som ambiente do bioma);
## - 5 armas de necromancia (invocações, projéteis, explosões de restos) e a Cripta no nível 3;
## - horda mantida perto de `horde_target` inimigos, misturando os tipos do bioma;
## - o chefe da região ativo na 3ª fase (onda de choque e reforços), com vida alta para não
##   morrer durante a medição;
## - o jogador anda em círculo (a decoração e o chão acompanham), invulnerável.
## Sem level-up nem baú no meio (abririam telas que pausam): a medição é só do combate.
##
## Progresso e configurações: usa arquivos próprios (`user://benchmark_*.json`), apagados
## no fim. O save do jogador nunca é lido nem gravado.
##
## Fases: preparar (até a horda e o chefe estarem em cena e a música terminar de ser gerada)
## → aquecer → `windows` janelas de medição de `window_seconds` cada → publicar.
## O relatório sai em JSON: no console (linha "BENCHMARK_RESULTADO ") e, no navegador, em
## `window.__eudora_benchmark` (texto JSON), lido pelo Playwright.
##
## Sem `class_name` de propósito (como a ponte de testes): estes arquivos ficam fora da build
## publicada, e nada do jogo depende deles. Os testes carregam pelo caminho.

signal finished(report: Dictionary)

const BenchmarkStats := preload("res://scripts/benchmark/benchmark_stats.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const SAVE_PATH := "user://benchmark_progresso.json"
const SETTINGS_PATH := "user://benchmark_configuracoes.json"
const VERSION := 1
const WEAPONS := [
	&"cripta_de_ossos",
	&"aljava_ossea",
	&"grimorio_espectral",
	&"estandarte_dos_mortos",
	&"ruptura_de_restos",
]

@export var class_id := &"necromante"
@export var biome_id := &"necropole"
@export var horde_target := 240  ## Inimigos vivos mantidos durante a medição.
@export var boss_hp := 2.0e6  ## Vida do chefe na medição (20% de 1e7: já na 3ª fase).
@export var warmup_seconds := 5.0
@export var window_seconds := 10.0
@export var windows := 3
@export var prepare_timeout := 25.0  ## Limite para preparar (inclui gerar a música).
@export var circle_period := 12.0  ## Segundos para o jogador dar uma volta.
@export var quit_when_done := false  ## Encerrar o programa no fim (execução pelo terminal).

var game: Node
var report := {}
var phase := "preparar"

var _rng := RandomNumberGenerator.new()
var _clock := 0.0
var _phase_clock := 0.0
var _spawn_timer := 0.0
var _last_usec := 0
var _window_index := 0
var _samples := {}  ## nome -> PackedFloat32Array (uma amostra por quadro)
var _window_results: Array[Dictionary] = []
var _old_paths := []
var _label: Label
## Só na prova isolada do godot-debug-menu (prototipos/debug_menu/): estilo do painel durante
## a medição (0 escondido, 1 compacto, 2 detalhado). -1 = não mexe (o jogo não tem o addon).
var _debug_menu_style := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_read_command_line()
	_rng.seed = 20261205
	seed(20261205)
	_old_paths = [MetaProgress.path, GameSettings.path]
	MetaProgress.path = SAVE_PATH
	GameSettings.path = SETTINGS_PATH
	_delete_files()
	var run := RunSetup.new()
	run.class_id = class_id
	run.biome_id = biome_id
	RunSetup.current = run
	game = (load(MAIN_SCENE) as PackedScene).instantiate()
	add_child(game)
	_remove_test_bridge()
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	# Embaixo, no meio: fica longe do botão de pausa e das barras do HUD em todos os formatos.
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_label.offset_bottom = -140.0
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	layer.add_child(_label)
	_setup_run.call_deferred()
	if _debug_menu_style >= 0:
		var debug_menu := get_tree().root.get_node_or_null("DebugMenu")
		if debug_menu != null:
			debug_menu.set("style", _debug_menu_style)


## Pelo terminal (tools/desempenho/medir_local.sh): `-- --sair-ao-fim --janelas=3 --segundos=10`.
func _read_command_line() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--sair-ao-fim":
			quit_when_done = true
		elif arg.begins_with("--janelas="):
			windows = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--segundos="):
			window_seconds = maxf(1.0, float(arg.get_slice("=", 1)))
		elif arg.begins_with("--aquecimento="):
			warmup_seconds = maxf(0.0, float(arg.get_slice("=", 1)))
		elif arg.begins_with("--debug-menu="):
			_debug_menu_style = int(arg.get_slice("=", 1))


func _exit_tree() -> void:
	_restore_paths()


func _setup_run() -> void:
	# A música é gerada inteira aqui, no preparo (que não é medido), e não durante a medição.
	var director := MusicDirector.find(get_tree())
	if director != null:
		director.render_all_now()
	game.player.invulnerable = true
	game.orbs.magnet_radius = 8.0  # ímã de fim de partida: a quantidade de orbes não cresce sem parar
	game.enemies.spawning_enabled = false
	if game.orbs.collected.is_connected(game._on_xp_collected):
		game.orbs.collected.disconnect(game._on_xp_collected)  # sem level-up no meio
	for id: StringName in WEAPONS:
		game.arsenal.acquire(id)
	game.arsenal.level_up(&"cripta_de_ossos")
	game.arsenal.level_up(&"cripta_de_ossos")
	game._sync_weapons()
	_top_up_horde()
	game.start_encounter()
	var boss: int = game.enemies.boss_index()
	if boss != -1:
		game.enemies._max_hp[boss] = boss_hp * 5.0
		game.enemies._hp[boss] = boss_hp


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var real_delta := 0.0 if _last_usec == 0 else (now - _last_usec) / 1000000.0
	_last_usec = now
	if game == null or phase == "fim":
		return
	_clock += real_delta
	_phase_clock += real_delta
	_close_panels()
	_move_player()
	# Reposição da horda no tempo do jogo (não no relógio): igual em qualquer velocidade.
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = 0.25
		_top_up_horde()
	match phase:
		"preparar":
			if _ready_to_measure() or _phase_clock >= prepare_timeout:
				_enter("aquecer")
		"aquecer":
			if _phase_clock >= warmup_seconds:
				_start_window()
		"medir":
			_sample(real_delta)
			if _phase_clock >= window_seconds:
				_window_results.append(_summarize_window())
				_window_index += 1
				if _window_index >= windows:
					_publish()
				else:
					_start_window()
	_label.text = (
		"Medição de desempenho · %s %d/%d" % [phase, mini(_window_index + 1, windows), windows]
	)


## A horda e o chefe estão em cena e a música já foi gerada (gerar a música custa CPU nos
## primeiros segundos e sujaria a medição).
func _ready_to_measure() -> bool:
	var director := MusicDirector.find(get_tree())
	var music_ready := director == null or director.is_idle()
	return (
		music_ready
		and game.enemies.boss_index() != -1
		and game.enemies.count >= int(horde_target * 0.9)
	)


func _enter(name: String) -> void:
	phase = name
	_phase_clock = 0.0


func _start_window() -> void:
	_enter("medir")
	_samples = {}
	for key in [
		"quadro_ms",
		"draw_calls",
		"objetos",
		"primitivas",
		"inimigos",
		"lacaios",
		"entidades",
		"efeitos",
	]:
		_samples[key] = PackedFloat32Array()


func _sample(real_delta: float) -> void:
	_samples.quadro_ms.append(real_delta * 1000.0)
	_samples.draw_calls.append(
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	)
	_samples.objetos.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	_samples.primitivas.append(
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	)
	var counts := entity_counts()
	_samples.inimigos.append(counts.inimigos)
	_samples.lacaios.append(counts.lacaios)
	_samples.entidades.append(counts.total)
	_samples.efeitos.append(counts.efeitos)


## Entidades ativas agora, por sistema.
func entity_counts() -> Dictionary:
	var skills: SkillRuntime = game.expansion.skills
	var out := {
		"inimigos": game.enemies.count,
		"lacaios": skills.army.minions.size(),
		"restos": skills.army.corpses.size(),
		"habilidades": skills.entities.count_all(),
		"projeteis_inimigos": game.enemy_projectiles.count,
		"orbes": game.orbs.count,
		"zonas_de_perigo": game.hazards.count,
		"efeitos_no_chao": game.effects.count,
		"numeros_de_dano": game.feedback.active_count(),
	}
	out["efeitos"] = out.efeitos_no_chao + out.numeros_de_dano
	var total := 0
	for key: String in out:
		if key != "efeitos":
			total += int(out[key])
	out["total"] = total
	return out


func _summarize_window() -> Dictionary:
	var frames: PackedFloat32Array = _samples.quadro_ms
	var total_ms := 0.0
	for v in frames:
		total_ms += v
	var out := {
		"quadros": frames.size(),
		"segundos": total_ms / 1000.0,
		"fps_medio": frames.size() / maxf(0.001, total_ms / 1000.0),
		"fps_1pct_baixo": 1000.0 / maxf(0.001, BenchmarkStats.mean_of_worst(frames, 0.01)),
		"quadro_ms": BenchmarkStats.summary(frames),
		"draw_calls": BenchmarkStats.summary(_samples.draw_calls),
		"objetos": BenchmarkStats.summary(_samples.objetos),
		"primitivas": BenchmarkStats.summary(_samples.primitivas),
		"inimigos": BenchmarkStats.summary(_samples.inimigos),
		"lacaios": BenchmarkStats.summary(_samples.lacaios),
		"entidades": BenchmarkStats.summary(_samples.entidades),
		"efeitos": BenchmarkStats.summary(_samples.efeitos),
		"entidades_no_fim": entity_counts(),
	}
	return out


func _publish() -> void:
	_enter("fim")
	var scenario := {
		"classe": String(class_id),
		"bioma": String(biome_id),
		"horda_alvo": horde_target,
		"armas": WEAPONS.map(func(w: StringName) -> String: return String(w)),
		"janelas": windows,
		"segundos_por_janela": window_seconds,
		"aquecimento_s": warmup_seconds,
		"preparo_s": snappedf(_clock - warmup_seconds - windows * window_seconds, 0.01),
	}
	report = {
		"versao": VERSION,
		"cenario": scenario,
		"ambiente": environment(),
		"memoria": memory(),
		"janelas": _window_results,
		"resultado": BenchmarkStats.combine(_window_results),
	}
	var text := JSON.stringify(report)
	print("BENCHMARK_RESULTADO ", text)
	if OS.has_feature("web"):
		var escaped := JSON.stringify(text)
		JavaScriptBridge.eval("window.__eudora_benchmark = %s; void 0" % escaped, true)
	finished.emit(report)
	_delete_files()
	if quit_when_done:
		get_tree().quit()


## Onde rodou: plataforma, renderizador, placa de vídeo e tamanho real da imagem.
func environment() -> Dictionary:
	var window := get_window()
	var area := get_viewport().get_visible_rect().size
	return {
		"godot": Engine.get_version_info().string,
		"plataforma": OS.get_name(),
		"web": OS.has_feature("web"),
		"build": "debug" if OS.is_debug_build() else "release",
		"renderizador": RenderingServer.get_current_rendering_method(),
		"driver": RenderingServer.get_current_rendering_driver_name(),
		"placa": RenderingServer.get_video_adapter_name(),
		"fabricante": RenderingServer.get_video_adapter_vendor(),
		"janela": [window.size.x, window.size.y],
		"area_logica": [int(area.x), int(area.y)],
		"escala_conteudo": window.content_scale_factor,
		"limite_fps": Engine.max_fps,
		"vsync": DisplayServer.window_get_vsync_mode(),
		"debug_menu": _debug_menu_style if get_tree().root.has_node("DebugMenu") else null,
	}


## Memória que o motor informa. No build "release" o Godot não conta a memória estática (0):
## nesse caso o campo fica nulo e o motivo é registrado, sem inventar número.
func memory() -> Dictionary:
	var static_mem := OS.get_static_memory_usage()
	var video := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	return {
		"estatica_mb": snappedf(static_mem / 1048576.0, 0.01) if static_mem > 0 else null,
		"estatica_obs": "" if static_mem > 0 else "indisponível neste build (release não conta)",
		"video_mb": snappedf(video / 1048576.0, 0.01) if video > 0 else null,
		"nos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"objetos": Performance.get_monitor(Performance.OBJECT_COUNT),
	}


func _top_up_horde() -> void:
	if game == null:
		return
	var enemies: EnemyManager = game.enemies
	var missing := horde_target - enemies.count
	var kinds: Array = EnemyTypes.biome_kinds
	for k in maxi(0, missing):
		var angle := _rng.randf() * TAU
		var where: Vector3 = (
			game.player.global_position
			+ Vector3(cos(angle), 0.0, sin(angle)) * _rng.randf_range(7.0, 15.0)
		)
		var kind := EnemyTypes.COMUM
		if not kinds.is_empty() and k % 3 != 0:
			kind = kinds[k % kinds.size()]
		enemies.spawn_at(where, -1.0, kind)


func _move_player() -> void:
	var angle: float = TAU * game.elapsed() / circle_period
	game.player.scripted_input = Vector2(cos(angle), sin(angle))


## Level-up e baú pausariam a partida: escolhem a primeira opção na hora.
func _close_panels() -> void:
	if game.level_up_panel.is_open():
		game.level_up_panel._unlock_timer = 0.0
		game.level_up_panel.choose(0)
	if game.expansion.chest_panel.is_open():
		game.expansion.chest_panel._unlock_timer = 0.0
		game.expansion.chest_panel.choose(0)
	if get_tree().paused and not game.pause_menu.is_open():
		get_tree().paused = false


## A ponte de testes (só na build de QA) escreve o estado da partida 10 vezes por segundo;
## ela sai da cena para a medição ser do jogo, não da ferramenta de teste.
func _remove_test_bridge() -> void:
	for child in game.get_children():
		var script: Script = child.get_script()
		if script != null and script.resource_path.ends_with("web_bridge.gd"):
			child.queue_free()


func _delete_files() -> void:
	for path in [SAVE_PATH, SETTINGS_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _restore_paths() -> void:
	if _old_paths.size() == 2:
		MetaProgress.path = _old_paths[0]
		GameSettings.path = _old_paths[1]
		_old_paths = []
