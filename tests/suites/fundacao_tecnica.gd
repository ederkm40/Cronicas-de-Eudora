extends "res://tests/suites/base.gd"
## Fundação técnica da 0.11-alpha: tela Licenças (bloco A) e medição de desempenho (bloco B).
## A verificação de dependências em Python tem os próprios testes
## (tools/licencas/test_verificar_dependencias.py), assim como a comparação de desempenho
## (tools/desempenho/test_comparar_desempenho.py).

const MENU_SCENE := "res://scenes/menu.tscn"
const BENCHMARK := "res://scripts/benchmark/stress_benchmark.gd"
const STATS := preload("res://scripts/benchmark/benchmark_stats.gd")
const TESTS := [
	"test_manifesto_de_licencas",
	"test_tela_licencas_pelo_menu",
	"test_licencas_abre_e_fecha_textos",
	"test_estatisticas_da_medicao",
	"test_combinacao_e_estabilidade",
	"test_cena_de_estresse_curta",
]


func _open_menu() -> MainMenu:
	await _close_game()
	paused = false
	RunSetup.current = null
	_delete_save()
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	runner.root.add_child(menu)
	current_scene = menu
	game = menu
	await process_frame
	return menu


static func _texts(root: Node) -> String:
	var out: PackedStringArray = []
	for child in root.get_children():
		if child is Label:
			out.append((child as Label).text)
		elif child is Button:
			out.append((child as Button).text)
		out.append(_texts(child))
	return "\n".join(out)


func test_manifesto_de_licencas() -> void:
	var manifest := LicensesPanel.load_manifest()
	_check(not manifest.is_empty(), "o manifesto data/licencas.json carrega")
	var engine: Dictionary = manifest.get("motor", {})
	var info := Engine.get_version_info()
	var version := "%d.%d.%d" % [info.major, info.minor, info.patch]
	_check(engine.get("versao") == version, "a versão do motor no manifesto é a que roda")
	_check(engine.get("licenca") == "MIT", "o Godot é MIT")
	_check(manifest.has("componentes"), "a lista de componentes do jogo existe")
	var components := Engine.get_copyright_info()
	_check(components.size() > 10, "o motor informa os próprios componentes")
	var text := LicensesPanel.component_list(components)
	_check(text.contains("Godot Engine"), "a lista inclui o próprio Godot")
	_check(text.count("\n") == components.size() - 1, "uma linha por componente")


func test_tela_licencas_pelo_menu() -> void:
	var menu := await _open_menu()
	var nav := menu.nav_button(&"licencas")
	_check(nav != null and nav.is_visible_in_tree(), "o botão Licenças está na tela inicial")
	if nav == null:
		return
	nav.pressed.emit()
	await _frames(2)
	_check(menu.current_screen() == &"licencas", "o botão abre a tela Licenças")
	var text := _texts(menu.licenses_panel())
	_check(text.contains("licença MIT"), "a tela mostra a licença do Godot")
	_check(
		text.contains(Engine.get_license_text().strip_edges().get_slice("\n", 0)),
		"a tela mostra o texto da licença lido do motor"
	)
	_check(text.contains("Nenhum."), "sem componentes de terceiros no jogo, a tela diz isso")
	_check(text.contains("gdtoolkit") or text.contains("GDScript Toolkit"), "ferramentas listadas")
	menu.back_button().pressed.emit()
	await _frames(2)
	_check(menu.current_screen() == &"inicio", "Voltar retorna à tela inicial")


func test_licencas_abre_e_fecha_textos() -> void:
	var menu := await _open_menu()
	menu.show_screen(&"licencas")
	await _frames(2)
	var panel := menu.licenses_panel()
	var closed := _texts(panel).length()
	var button := panel.toggle_button("componentes")
	_check(button != null and button.custom_minimum_size.y >= 64.0, "botão de abrir tocável")
	button.pressed.emit()
	await _frames(2)
	_check(panel.is_expanded("componentes"), "a lista de componentes abre")
	_check(_texts(panel).length() > closed, "o texto da lista aparece")
	var mit := panel.toggle_button("licenca:Expat")
	_check(mit != null, "cada licença do motor tem um botão (Expat = MIT)")
	if mit:
		mit.pressed.emit()
		await _frames(2)
		_check(panel.is_expanded("licenca:Expat"), "o texto da licença abre")
	panel.toggle_button("componentes").pressed.emit()
	await _frames(2)
	_check(not panel.is_expanded("componentes"), "a lista fecha de novo")


func test_estatisticas_da_medicao() -> void:
	var values := PackedFloat32Array()
	for i in 100:
		values.append(float(i + 1))
	var s: Dictionary = STATS.summary(values)
	_check(_near(s.media, 50.5), "média")
	_check(_near(s.p50, 50.5), "mediana (P50)")
	_check(_near(s.p95, 95.05, 0.01), "P95 por interpolação")
	_check(_near(s.max, 100.0) and _near(s.min, 1.0), "mínimo e máximo")
	_check(_near(STATS.mean_of_worst(values, 0.01), 100.0), "1% mais lentos = o pior quadro")
	_check(_near(STATS.mean_of_worst(values, 0.05), 98.0), "5% piores")
	_check(STATS.summary(PackedFloat32Array()).n == 0, "série vazia não quebra")
	_check(_near(STATS.coefficient_of_variation([10, 10, 10]), 0.0), "sem variação, CV 0")
	_check(STATS.coefficient_of_variation([10, 20]) > 0.4, "variação grande, CV alto")


func test_combinacao_e_estabilidade() -> void:
	var stable := [_window(30.0), _window(31.0), _window(29.0)]
	var r: Dictionary = STATS.combine(stable)
	_check(r.estavel, "janelas parecidas: estável")
	_check(_near(r.quadro_ms_medio, 30.0), "mediana entre janelas")
	var unstable: Dictionary = STATS.combine([_window(20.0), _window(40.0), _window(30.0)])
	_check(not unstable.estavel, "janelas muito diferentes: instável")
	_check(not STATS.combine([_window(30.0)]).estavel, "uma janela só não prova estabilidade")


func _window(frame_ms: float) -> Dictionary:
	var s := {"media": frame_ms, "p50": frame_ms, "p95": frame_ms, "p99": frame_ms, "max": frame_ms}
	return {
		"fps_medio": 1000.0 / frame_ms,
		"fps_1pct_baixo": 1000.0 / frame_ms,
		"quadro_ms": s,
		"draw_calls": s,
		"objetos": s,
		"primitivas": s,
		"inimigos": s,
		"lacaios": s,
		"entidades": s,
		"efeitos": s,
	}


## A cena de estresse de verdade, encurtada: monta o cenário, mede e publica, sem tocar no
## progresso nem nas configurações do jogador.
func test_cena_de_estresse_curta() -> void:
	await _close_game()
	_delete_save()
	var script := load(BENCHMARK) as GDScript
	_check(script != null and script.can_instantiate(), "o script da medição carrega")
	if script == null or not script.can_instantiate():
		return
	var bench: Node = script.new()
	bench.horde_target = 120
	bench.warmup_seconds = 0.2
	bench.window_seconds = 0.6
	bench.windows = 2
	runner.root.add_child(bench)
	current_scene = bench
	_check(MetaProgress.path != TEST_SAVE, "durante a medição o progresso usa outro arquivo")
	var report: Dictionary = {}
	for i in 1200:
		await process_frame
		if not bench.report.is_empty():
			report = bench.report
			break
	_check(not report.is_empty(), "a medição termina e publica o relatório")
	if report.is_empty():
		bench.queue_free()
		return
	var result: Dictionary = report.resultado
	_check(report.janelas.size() == 2, "duas janelas de medição")
	_check(result.inimigos_mediana >= 120 * 0.9, "a horda fica perto do alvo")
	_check(result.lacaios_mediana > 0, "lacaios do necromante em cena")
	if DisplayServer.get_name() != "headless":
		_check(result.draw_calls_mediana > 0, "draw calls medidos")
	_check(result.fps_medio > 0.0 and result.quadro_ms_p95 > 0.0, "tempos medidos")
	_check(report.ambiente.renderizador != "", "o ambiente é registrado")
	_check(bench.game.enemies.boss_index() != -1, "o chefe continua vivo")
	_check(not bench.game.is_over(), "a partida não termina (nada é salvo)")
	_check(
		not FileAccess.file_exists(bench.SAVE_PATH), "o arquivo de progresso da medição é apagado"
	)
	bench.queue_free()
	await process_frame
	_check(MetaProgress.path == TEST_SAVE, "o caminho do progresso volta ao anterior")
	_check(GameSettings.path == TEST_SETTINGS, "o caminho das configurações volta ao anterior")
