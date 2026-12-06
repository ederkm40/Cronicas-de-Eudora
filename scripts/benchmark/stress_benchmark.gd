extends Node
## Cena de estresse de desempenho (0.11-alpha; cenários combinados na 0.12). Independente das
## partidas reais: abre a partida de verdade (Main, com todos os sistemas) num cenário de
## carga, mede e publica um relatório. Não é um modo de jogo e não vai na build publicada
## (fica de fora do preset "Web" em `export_presets.cfg`).
##
## Cenários (scripts/benchmark/stress_scenarios.gd): "padrao" é o da 0.11 (linha de base do
## CI): Necromante na Necrópole, horda de 240, chefe na 3ª fase e 5 armas de necromancia.
## Os outros 7 combinam cargas:
## - inimigos, lacaios, projéteis, explosões, poças, reações, estados;
## - baús, sons, música e eventos.
## Escolha: `-- --cenario=<id>` no terminal ou `scenario_id` antes de entrar na árvore.
## Em todos: sorteio fixo, jogador invulnerável andando em círculo, sem level-up no meio.
##
## Progresso e configurações: usa arquivos próprios (`user://benchmark_*.json`), apagados
## no fim. O save do jogador nunca é lido nem gravado.
##
## Fases: preparar (até a carga estar em cena e a música terminar de ser gerada) → aquecer →
## `windows` janelas de medição de `window_seconds` cada → publicar. No cenário de
## recuperação: antes, "calmo" (sem carga, a referência); depois, "recuperar" (mata tudo de
## uma vez, para as cargas e mede quanto tempo o quadro leva para voltar ao calmo).
## O relatório sai em JSON: no console (linha "BENCHMARK_RESULTADO ") e, no navegador, em
## `window.__eudora_benchmark` (texto JSON), lido pelo Playwright.
##
## Sem `class_name` de propósito (como a ponte de testes): estes arquivos ficam fora da build
## publicada, e nada do jogo depende deles. Os testes carregam pelo caminho.

signal finished(report: Dictionary)

const BenchmarkStats := preload("res://scripts/benchmark/benchmark_stats.gd")
const Scenarios := preload("res://scripts/benchmark/stress_scenarios.gd")
const Loads := preload("res://scripts/benchmark/stress_loads.gd")
const MAIN_SCENE := "res://scenes/main.tscn"
const SAVE_PATH := "user://benchmark_progresso.json"
const SETTINGS_PATH := "user://benchmark_configuracoes.json"
const VERSION := 2
## Quadros da janela móvel usada para decidir se o jogo já voltou ao normal.
const RECOVERY_FRAMES := 30
## Voltou ao normal: mediana móvel até 25% (ou 2 ms) acima da mediana do calmo.
const RECOVERY_RATIO := 1.25
const RECOVERY_SLACK_MS := 2.0
const RECOVERY_TIMEOUT := 20.0
const SAMPLE_KEYS := [
	"quadro_ms",
	"draw_calls",
	"objetos",
	"primitivas",
	"inimigos",
	"lacaios",
	"entidades",
	"efeitos",
	"projeteis",
]

@export var scenario_id := ""  ## Vazio = "padrao" (ou o da linha de comando).
## -1 / vazio = o valor do cenário. Os testes e a linha de comando podem trocar.
@export var horde_target := -1  ## Inimigos vivos mantidos durante a medição.
@export var boss_hp := 2.0e6  ## Vida do chefe na medição (20% de 1e7: já na 3ª fase).
@export var warmup_seconds := -1.0
@export var window_seconds := -1.0
@export var windows := -1
@export var prepare_timeout := 25.0  ## Limite para preparar (inclui gerar a música).
@export var circle_period := 12.0  ## Segundos para o jogador dar uma volta.
@export var quit_when_done := false  ## Encerrar o programa no fim (execução pelo terminal).

var game: Node
var report := {}
var phase := "preparar"
var config := {}  ## O cenário (stress_scenarios.gd), com todos os campos.
var class_id := &"necromante"
var biome_id := &"necropole"
var loads: RefCounted  ## stress_loads.gd

var _rng := RandomNumberGenerator.new()
var _clock := 0.0
var _phase_clock := 0.0
var _spawn_timer := 0.0
var _last_usec := 0
var _window_index := 0
var _samples := {}  ## nome -> PackedFloat32Array (uma amostra por quadro)
var _systems := {}  ## sistema -> PackedFloat32Array (µs por quadro)
var _window_results: Array[Dictionary] = []
var _window_start := {}  ## Contagens do motor no começo da janela.
var _nodes_added := 0
var _nodes_removed := 0
var _calm := {}  ## Resumo da fase calma (cenário de recuperação).
var _recovery := {}
var _calibration := 0.0  ## ms da calibração da CPU (BenchmarkStats.calibrate).
var _old_paths := []
var _label: Label
## Só na prova isolada do godot-debug-menu (prototipos/debug_menu/): estilo do painel durante
## a medição (0 escondido, 1 compacto, 2 detalhado). -1 = não mexe (o jogo não tem o addon).
var _debug_menu_style := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_read_command_line()
	_apply_scenario()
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
	_build_label()
	get_tree().node_added.connect(_on_node_added)
	get_tree().node_removed.connect(_on_node_removed)
	_setup_run.call_deferred()
	if _debug_menu_style >= 0:
		var debug_menu := get_tree().root.get_node_or_null("DebugMenu")
		if debug_menu != null:
			debug_menu.set("style", _debug_menu_style)


## Pelo terminal (tools/desempenho/):
## `-- --sair-ao-fim --cenario=extremo --janelas=3 --segundos=10`.
func _read_command_line() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--sair-ao-fim":
			quit_when_done = true
		elif arg.begins_with("--cenario="):
			scenario_id = arg.get_slice("=", 1)
		elif arg.begins_with("--janelas="):
			windows = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--segundos="):
			window_seconds = maxf(1.0, float(arg.get_slice("=", 1)))
		elif arg.begins_with("--aquecimento="):
			warmup_seconds = maxf(0.0, float(arg.get_slice("=", 1)))
		elif arg.begins_with("--debug-menu="):
			_debug_menu_style = int(arg.get_slice("=", 1))


## Junta o cenário com o que foi trocado antes (testes ou linha de comando).
func _apply_scenario() -> void:
	if scenario_id == "" or not Scenarios.has(scenario_id):
		scenario_id = Scenarios.DEFAULT
	config = Scenarios.get_config(scenario_id)
	class_id = StringName(config.classe)
	biome_id = StringName(config.bioma)
	if horde_target < 0:
		horde_target = int(config.horda)
	if warmup_seconds < 0.0:
		warmup_seconds = float(config.aquecimento)
	if window_seconds < 0.0:
		window_seconds = float(config.segundos)
	if windows < 1:
		windows = int(config.janelas)


func _build_label() -> void:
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


func _exit_tree() -> void:
	SystemTimings.enabled = false
	SystemTimings.reset()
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
	game.arsenal.max_slots = maxi(game.arsenal.max_slots, config.armas.size() + 1)
	for id: StringName in config.armas:
		game.arsenal.acquire(id)
	for id: String in config.niveis_extra:
		for n in int(config.niveis_extra[id]):
			game.arsenal.level_up(StringName(id))
	game._sync_weapons()
	loads = Loads.new()
	loads.setup(game, config, _rng)
	if config.recuperacao:
		_enter("calmo_preparar")  # primeiro a referência: sem horda e sem cargas
		loads.active = false
		return
	_start_load()


func _start_load() -> void:
	loads.active = true
	_top_up_horde()
	if config.chefe:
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
	if loads != null:
		loads.tick(delta)
	# Reposição da horda no tempo do jogo (não no relógio): igual em qualquer velocidade.
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = 0.25
		_top_up_horde()
	_step_phase(real_delta)
	_label.text = (
		"Medição de desempenho · %s · %s %d/%d"
		% [config.get("nome", ""), phase, mini(_window_index + 1, windows), windows]
	)


func _step_phase(real_delta: float) -> void:
	match phase:
		"calmo_preparar":
			if _music_ready() or _phase_clock >= prepare_timeout:
				_enter("calmo_aquecer")
		"calmo_aquecer":
			if _phase_clock >= 2.0:
				_start_window()
				_enter("calmo")
		"calmo":
			_sample(real_delta)
			if _phase_clock >= maxf(3.0, window_seconds * 0.5):
				_calm = _summarize_window()
				_enter("preparar")
				_start_load()
		"preparar":
			if _ready_to_measure() or _phase_clock >= prepare_timeout:
				if _calibration == 0.0:
					_calibration = BenchmarkStats.calibrate()
				_enter("aquecer")
		"aquecer":
			if _phase_clock >= warmup_seconds:
				_start_window()
		"medir":
			_sample(real_delta)
			if _phase_clock >= window_seconds:
				_window_results.append(_summarize_window())
				_window_index += 1
				if _window_index < windows:
					_start_window()
				elif config.recuperacao:
					_start_recovery()
				else:
					_publish()
		"recuperar":
			_sample(real_delta)
			_track_recovery()
			if _phase_clock >= maxf(window_seconds, RECOVERY_TIMEOUT) or _recovery.has("fim"):
				_recovery["janela"] = _summarize_window()
				_publish()


## A carga está em cena e a música já foi gerada (gerar a música custa CPU nos primeiros
## segundos e sujaria a medição).
func _ready_to_measure() -> bool:
	return (
		_music_ready()
		and (not config.chefe or game.enemies.boss_index() != -1)
		and game.enemies.count >= int(horde_target * 0.9)
	)


func _music_ready() -> bool:
	var director := MusicDirector.find(get_tree())
	return director == null or director.is_idle()


func _enter(name: String) -> void:
	phase = name
	_phase_clock = 0.0


func _start_window() -> void:
	_enter("medir")
	_samples = {}
	for key: String in SAMPLE_KEYS:
		_samples[key] = PackedFloat32Array()
	_systems = {}
	_nodes_added = 0
	_nodes_removed = 0
	_window_start = _engine_counts()
	SystemTimings.enabled = true
	SystemTimings.reset()


func _on_node_added(_node: Node) -> void:
	_nodes_added += 1


func _on_node_removed(_node: Node) -> void:
	_nodes_removed += 1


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
	_samples.projeteis.append(counts.projeteis)
	# Tempo de cada sistema no quadro anterior (os sistemas rodam antes ou depois desta cena;
	# somando todos os quadros, cada quadro conta uma vez).
	var times := SystemTimings.take()
	for name: StringName in times:
		if not _systems.has(name):
			var series := PackedFloat32Array()
			series.resize(_samples.quadro_ms.size() - 1)  # quadros em que ele não rodou = 0
			_systems[name] = series
		var values: PackedFloat32Array = _systems[name]
		values.append(times[name] / 1000.0)
		_systems[name] = values  # o array é copiado ao ler do dicionário: grava de volta
	for name: StringName in _systems:
		var series: PackedFloat32Array = _systems[name]
		if series.size() < _samples.quadro_ms.size():
			series.append(0.0)
			_systems[name] = series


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
		"baus": game.expansion.chests.count(),
	}
	out["efeitos"] = out.efeitos_no_chao + out.numeros_de_dano
	out["projeteis"] = out.projeteis_inimigos + skills.entities.projectiles.size()
	var total := 0
	for key: String in out:
		if key != "efeitos" and key != "projeteis":
			total += int(out[key])
	out["total"] = total
	return out


## Contagens do motor (nós e objetos vivos, memória) para ver o que sobra entre janelas.
func _engine_counts() -> Dictionary:
	var static_mem := OS.get_static_memory_usage()
	return {
		"nos": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"objetos": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"recursos": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"nos_orfaos": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"memoria_mb": snappedf(static_mem / 1048576.0, 0.01) if static_mem > 0 else null,
	}


func _summarize_window() -> Dictionary:
	var frames: PackedFloat32Array = _samples.quadro_ms
	var total_ms := 0.0
	var worst := 0.0
	for v in frames:
		total_ms += v
		worst = maxf(worst, v)
	var systems := {}
	for name: StringName in _systems:
		var summary := BenchmarkStats.summary(_systems[name])
		systems[String(name)] = {"media": summary.media, "p95": summary.p95, "max": summary.max}
	var now := _engine_counts()
	var out := {
		"quadros": frames.size(),
		"segundos": total_ms / 1000.0,
		"fps_medio": frames.size() / maxf(0.001, total_ms / 1000.0),
		"fps_min": 1000.0 / maxf(0.001, worst),
		"fps_1pct_baixo": 1000.0 / maxf(0.001, BenchmarkStats.mean_of_worst(frames, 0.01)),
		"quadro_ms": BenchmarkStats.summary(frames),
		"draw_calls": BenchmarkStats.summary(_samples.draw_calls),
		"objetos": BenchmarkStats.summary(_samples.objetos),
		"primitivas": BenchmarkStats.summary(_samples.primitivas),
		"inimigos": BenchmarkStats.summary(_samples.inimigos),
		"lacaios": BenchmarkStats.summary(_samples.lacaios),
		"entidades": BenchmarkStats.summary(_samples.entidades),
		"efeitos": BenchmarkStats.summary(_samples.efeitos),
		"projeteis": BenchmarkStats.summary(_samples.projeteis),
		"sistemas_ms": systems,
		"nos_criados": _nodes_added,
		"nos_removidos": _nodes_removed,
		"motor_inicio": _window_start,
		"motor_fim": now,
		"entidades_no_fim": entity_counts(),
	}
	return out


## Fim da carga: para as cargas, zera a horda e mata todos os inimigos no mesmo quadro (o pior
## caso de "matança em massa"). Daí em diante, mede até o quadro voltar ao calmo.
func _start_recovery() -> void:
	loads.active = false
	horde_target = 0
	var killed := 0
	var start := Time.get_ticks_usec()
	while game.enemies.count > 0:
		var last: int = game.enemies.count - 1
		if last == game.enemies.boss_index():
			break  # (o cenário de recuperação não tem chefe; por segurança, não termina a partida)
		game.enemies.damage(last, 1.0e9, &"estresse")
		killed += 1
	_recovery = {
		"inimigos_mortos": killed,
		"matanca_ms": snappedf((Time.get_ticks_usec() - start) / 1000.0, 0.01),
	}
	_start_window()
	_enter("recuperar")


func _track_recovery() -> void:
	var frames: PackedFloat32Array = _samples.quadro_ms
	# Depois de voltar, mede mais uns segundos (sobras: restos, orbes, lacaios temporários).
	if _recovery.has("voltou_s"):
		if _phase_clock >= float(_recovery.voltou_s) + 5.0:
			_recovery["fim"] = true
		return
	if frames.size() < RECOVERY_FRAMES:
		return
	var recent := frames.slice(frames.size() - RECOVERY_FRAMES)
	var limit := maxf(
		float(_calm.quadro_ms.p50) * RECOVERY_RATIO, float(_calm.quadro_ms.p50) + RECOVERY_SLACK_MS
	)
	var median := BenchmarkStats.percentile(_sorted(recent), 0.5)
	if median <= limit:
		_recovery["voltou_s"] = snappedf(_phase_clock, 0.01)
		_recovery["limite_ms"] = snappedf(limit, 0.01)


static func _sorted(values: PackedFloat32Array) -> PackedFloat32Array:
	var out := values.duplicate()
	out.sort()
	return out


func _publish() -> void:
	_enter("fim")
	SystemTimings.enabled = false
	var scenario := {
		"id": scenario_id,
		"nome": config.nome,
		"classe": String(class_id),
		"bioma": String(biome_id),
		"horda_alvo": int(config.horda) if horde_target == 0 else horde_target,
		"chefe": config.chefe,
		"armas": config.armas.map(func(w: StringName) -> String: return String(w)),
		"cargas": loads.applied if loads != null else {},
		"janelas": windows,
		"segundos_por_janela": window_seconds,
		"aquecimento_s": warmup_seconds,
		"preparo_s": snappedf(_clock - warmup_seconds - windows * window_seconds, 0.01),
		"particulas_obs":
		"o jogo não usa nós de partículas: os efeitos são MultiMesh (efeitos_no_chao e números)",
	}
	report = {
		"versao": VERSION,
		"cenario": scenario,
		"ambiente": environment(),
		"memoria": memory(),
		"janelas": _window_results,
		"resultado": BenchmarkStats.combine(_window_results),
	}
	if config.recuperacao:
		report["calmo"] = _calm
		report["recuperacao"] = _recovery_report()
	var text := JSON.stringify(report)
	print("BENCHMARK_RESULTADO ", text)
	if OS.has_feature("web"):
		var escaped := JSON.stringify(text)
		JavaScriptBridge.eval("window.__eudora_benchmark = %s; void 0" % escaped, true)
	finished.emit(report)
	_delete_files()
	if quit_when_done:
		get_tree().quit()


## Recuperação: tempo até voltar, pico da matança e o que sobrou em relação ao calmo.
func _recovery_report() -> Dictionary:
	var out := _recovery.duplicate()
	out.erase("fim")
	out["voltou"] = out.has("voltou_s")
	var after: Dictionary = _recovery.get("janela", {})
	if after.is_empty() or _calm.is_empty():
		return out
	out["pior_quadro_ms"] = after.quadro_ms.max
	out["calmo_quadro_ms_p50"] = _calm.quadro_ms.p50
	out["depois_quadro_ms_p50"] = after.quadro_ms.p50
	var calm_engine: Dictionary = _calm.motor_fim
	var after_engine: Dictionary = after.motor_fim
	out["sobra_nos"] = int(after_engine.nos) - int(calm_engine.nos)
	out["sobra_objetos"] = int(after_engine.objetos) - int(calm_engine.objetos)
	out["entidades_calmo"] = _calm.entidades_no_fim
	out["entidades_depois"] = after.entidades_no_fim
	return out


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
		"processadores": OS.get_processor_count(),
		"calibracao_ms": _calibration,
		"cpu": OS.get_processor_name(),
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
		"pico_mb":
		snappedf(OS.get_static_memory_peak_usage() / 1048576.0, 0.01) if static_mem > 0 else null,
		"video_mb": snappedf(video / 1048576.0, 0.01) if video > 0 else null,
		"nos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"objetos": Performance.get_monitor(Performance.OBJECT_COUNT),
	}


func _top_up_horde() -> void:
	if game == null or phase.begins_with("calmo"):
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
