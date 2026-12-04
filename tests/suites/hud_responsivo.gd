extends "res://tests/suites/base.gd"
## HUD responsivo e telas em tamanhos de celular, tablet e computador (0.7-alpha).
##
## Cada teste muda o tamanho real da janela (no modo sem tela o Godot aceita) e abre uma
## partida de verdade (Mago no Brejo, com hordas), em vez de olhar só a tela inicial. Confere
## que nada passa da tela, que os blocos do HUD não se sobrepõem, que o texto tem tamanho
## legível em pixels de verdade e que as telas por cima da partida (level-up, baú, pausa,
## detalhes da build, resultados) cabem e têm os botões à vista.

const TESTS := [
	"test_modos_e_escala_por_tela",
	"test_hud_em_combate_intenso_com_evento",
	"test_hud_com_chefe_e_muitas_armas",
	"test_level_up_e_bau_cabem",
	"test_pausa_e_detalhes_cabem",
	"test_resultados_cabem",
	"test_escala_maxima_e_alto_contraste",
	"test_avisos_nao_se_apagam_antes_do_tempo",
	"test_arsenal_abre_os_detalhes_e_pausa",
	"test_toque_no_arsenal_nao_vira_joystick",
	"test_configuracoes_v1_migram_para_v2",
	"test_efeitos_reduzidos",
	"test_depuracao_so_com_a_opcao",
]
## As 7 resoluções pedidas (pixels CSS): 4 celulares em pé, 1 tablet/retrato grande,
## 1 celular deitado e 1 computador.
const SCREENS := [
	Vector2i(320, 568),
	Vector2i(360, 640),
	Vector2i(390, 844),
	Vector2i(412, 915),
	Vector2i(720, 1280),
	Vector2i(915, 412),
	Vector2i(1366, 768),
]
const MIN_TEXT_PX := 10.5  ## Menor texto do HUD, em pixels de verdade.
const MAGE_WEAPONS := [
	&"orbe_glacial", &"cetro_do_trovao", &"foco_arcano", &"chuva_de_fogo", &"tempestade_de_gelo"
]


func _screen(size: Vector2i) -> void:
	runner.root.size = size
	UiLayout.apply(runner.root, 1.0)
	await _frames(4)


func _restore_screen() -> void:
	runner.root.size = Vector2i(64, 64)
	runner.root.content_scale_factor = 1.0
	await _frames(2)


func _area() -> Rect2:
	return Rect2(Vector2.ZERO, runner.root.get_visible_rect().size)


## Pixels de verdade por unidade lógica.
func _px_per_unit() -> float:
	return float(runner.root.size.x) / runner.root.get_visible_rect().size.x


func _inside(control: Control, label: String) -> void:
	var r := control.get_global_rect()
	var ok := _area().grow(1.0).encloses(r) and r.size.x > 0.0 and r.size.y > 0.0
	_check(ok, "%s dentro da tela %s: %s em %s" % [label, runner.root.size, r, _area().size])


func _no_overlap(controls: Dictionary, label: String) -> void:
	var names := controls.keys()
	for i in names.size():
		for j in range(i + 1, names.size()):
			var a: Rect2 = (controls[names[i]] as Control).get_global_rect()
			var b: Rect2 = (controls[names[j]] as Control).get_global_rect()
			var hit := a.intersection(b)
			var ok := hit.size.x <= 1.0 or hit.size.y <= 1.0
			_check(ok, "%s: %s e %s não se cobrem (%s)" % [label, names[i], names[j], hit])


## Blocos de cima do HUD que não podem se cobrir (vida/XP/tempo/pausa ficam dentro do topo).
func _hud_blocks() -> Dictionary:
	var all: Dictionary = game.hud.key_controls()
	var out := {}
	for key: String in ["topo", "evento", "arsenal", "aviso", "rodape", "depuracao"]:
		if all.has(key):
			out[key] = all[key]
	for key: String in ["chefe", "aviso"]:
		if all.has(key) and game.hud.wide:
			out.erase(key)  # deitado, ficam dentro da linha de cima
		elif all.has(key):
			out[key] = all[key]
	return out


func _check_hud(label: String) -> void:
	for key: String in game.hud.key_controls():
		_inside(game.hud.key_controls()[key], "%s/%s" % [label, key])
	_no_overlap(_hud_blocks(), label)
	var smallest := 999
	for l in game.hud.find_children("*", "Label", true, false):
		var lab := l as Label
		if lab.is_visible_in_tree() and lab.text != "":
			smallest = mini(smallest, lab.get_theme_font_size("font_size"))
	var px := smallest * _px_per_unit()
	_check(px >= MIN_TEXT_PX, "%s: menor texto com %.1f px de verdade" % [label, px])
	var arsenal: ArsenalStrip = game.hud.arsenal
	var touch := arsenal.chip_size() * _px_per_unit()
	_check(touch >= 22.0, "%s: ícone do arsenal tocável (%.0f px)" % [label, touch])


func _busy_game() -> void:
	await _new_class_game("mago", "brejo", true)
	game.player.invulnerable = true
	game.enemies.spawn_rate_multiplier = 4.0
	# Horda cheia em volta do jogador, como no meio da partida.
	for k in 160:
		var angle := TAU * k / 160.0
		var dist := 6.0 + float(k % 7)
		game.enemies.spawn_at(
			game.player.global_position + Vector3(cos(angle), 0, sin(angle)) * dist
		)
	game.settings.values.depuracao = true
	game._apply_settings()


func _give_weapons() -> void:
	for id: StringName in MAGE_WEAPONS:
		game.arsenal.acquire(id)
	game._sync_weapons()


func test_modos_e_escala_por_tela() -> void:
	var modes := []
	for size: Vector2i in SCREENS:
		var css := Vector2(size)
		var mode := UiLayout.mode_for(css, true)
		modes.append(UiLayout.MODE_NAMES[mode])
		var factor := UiLayout.content_factor(css, 1.0, mode)
		var logical := UiLayout.logical_size(css, factor)
		var per_unit := css.x / logical.x
		_check(20.0 * per_unit >= MIN_TEXT_PX, "%s: texto 20 vira %.1f px" % [size, 20 * per_unit])
		if css.x > css.y:
			_check(
				logical.y >= 700.0 and logical.y <= 880.0, "%s deitado: altura %s" % [size, logical]
			)
		else:
			_check(
				logical.x >= 559.0 and logical.x <= 721.0, "%s em pé: largura %s" % [size, logical]
			)
	_check(
		modes[0] == "celular_retrato" and modes[3] == "celular_retrato", "celulares: %s" % [modes]
	)
	_check(modes[5] == "celular_paisagem", "915×412 é celular deitado")
	_check(UiLayout.mode_for(Vector2(1366, 768), false) == UiLayout.Mode.DESKTOP, "computador")
	_check(UiLayout.mode_for(Vector2(820, 1180), true) == UiLayout.Mode.TABLET, "tablet em pé")


func test_hud_em_combate_intenso_com_evento() -> void:
	for size: Vector2i in SCREENS:
		await _screen(size)
		await _busy_game()
		game.director.start_rift()
		game.hud.show_banner(
			"Uma Fenda do Eco se abriu! Fique dentro do círculo para fechá-la", 6.0
		)
		game.hud.show_banner("Sinergia: Tempestade elétrica com um nome bem comprido", 6.0)
		await _frames(150)
		_check(game.enemies.count > 20, "%s: horda na tela (%d)" % [size, game.enemies.count])
		_check(game.hud.event_text() != "", "%s: evento no HUD" % size)
		_check(game.hud.class_meter_ratio() >= 0.0, "%s: recurso da classe" % size)
		_check_hud("combate %s" % size)
	await _restore_screen()


func test_hud_com_chefe_e_muitas_armas() -> void:
	for size: Vector2i in SCREENS:
		await _screen(size)
		await _busy_game()
		_give_weapons()
		game.start_encounter()
		await _frames(30)
		_check(game.arsenal.owned_ids().size() == 6, "%s: 6 armas" % size)
		_check(game.hud.arsenal.chips().size() == 7, "%s: 6 ícones + Build" % size)
		_check(game.hud.boss_bar_visible(), "%s: barra do chefe" % size)
		_check(game.hud.key_controls().has("chefe"), "%s: chefe à vista" % size)
		_check_hud("chefe %s" % size)
		var boss: Control = game.hud.key_controls().chefe
		_check(boss.get_global_rect().size.x >= 260.0, "%s: barra do chefe larga" % size)
	await _restore_screen()


func _check_buttons(buttons: Array, label: String) -> void:
	for b: Control in buttons:
		if b and b.is_visible_in_tree():
			_inside(b, label)
			var px := minf(b.size.x, b.size.y) * _px_per_unit()
			_check(px >= 28.0, "%s: botão tocável (%.0f px)" % [label, px])


func test_level_up_e_bau_cabem() -> void:
	for size: Vector2i in SCREENS:
		await _screen(size)
		await _busy_game()
		_give_weapons()
		game.progression.add_xp(game.progression.xp_to_next())
		await _frames(30)
		var panel: LevelUpPanel = game.level_up_panel
		_check(panel.is_open(), "%s: level-up aberto" % size)
		_check_buttons(panel.card_buttons(), "level-up %s" % size)
		_check_buttons([panel.reroll_button()], "trocar %s" % size)
		for card in panel.card_buttons():
			var inner := (card.get_child(0) as Control).get_combined_minimum_size().y
			_check(card.size.y + 1.0 >= inner, "%s: texto do cartão inteiro" % size)
		panel.close()
		game.get_tree().paused = false
		game.progression.pending_level_ups = 0
		var chests: WorldChests = game.expansion.chests
		chests.spawn(game.player.global_position, "epico", "elite_blindado")
		await _frames(40)
		var chest: LevelUpPanel = game.expansion.chest_panel
		_check(chest.is_open(), "%s: baú aberto" % size)
		_check_buttons(chest.card_buttons(), "baú %s" % size)
	await _restore_screen()


func test_pausa_e_detalhes_cabem() -> void:
	for size: Vector2i in SCREENS:
		await _screen(size)
		await _busy_game()
		_give_weapons()
		game.open_pause()
		await _frames(4)
		var pause: PauseMenu = game.pause_menu
		_check(pause.is_open(), "%s: pausa" % size)
		_check_buttons(
			[pause.resume_button(), pause.quit_button(), pause.details_button()], "pausa %s" % size
		)
		pause.details_button().pressed.emit()
		await _frames(4)
		var details: BuildDetailsPanel = game.details
		_check(details.is_open() and not pause.is_open(), "%s: detalhes no lugar da pausa" % size)
		_check_buttons([details.close_button()], "detalhes %s" % size)
		_check(details.text().contains("Cajado de brasas"), "%s: armas nos detalhes" % size)
		details.close()
		await _frames(2)
		_check(game.get_tree().paused, "%s: fechar os detalhes da pausa não despausa" % size)
		_check(pause.is_open(), "%s: e volta para a pausa" % size)
		pause.close()
		await _frames(2)
		_check(not game.get_tree().paused, "%s: continuar despausa" % size)
	await _restore_screen()


func test_resultados_cabem() -> void:
	for size: Vector2i in SCREENS:
		await _screen(size)
		await _busy_game()
		_give_weapons()
		game.player.invulnerable = false
		game.player.take_damage(1.0e9, "teste")
		await _frames(6)
		var results: ResultsScreen = game.results
		_check(results.is_open(), "%s: resultados" % size)
		_check_buttons(
			[results.restart_button(), results.menu_button(), results.shop_button()],
			"resultados %s" % size
		)
		results.show_shop()
		await _frames(3)
		_check_buttons([results.buy_button(MetaProgress.VIGOR)], "loja %s" % size)
		game.get_tree().paused = false
	await _restore_screen()


func test_escala_maxima_e_alto_contraste() -> void:
	for size: Vector2i in [Vector2i(320, 568), Vector2i(915, 412)]:
		await _screen(size)
		await _busy_game()
		_give_weapons()
		game.settings.values.escala_interface = "maxima"
		game.settings.values.alto_contraste = true
		game._apply_settings()
		game.start_encounter()
		await _frames(10)
		_check(game.hud.high_contrast, "%s: contraste ligado" % size)
		_check_hud("escala máxima %s" % size)
		game.open_pause()
		await _frames(4)
		_check_buttons([game.pause_menu.resume_button()], "pausa escala máxima %s" % size)
		game.pause_menu.close()
	await _restore_screen()


func test_avisos_nao_se_apagam_antes_do_tempo() -> void:
	await _new_game()
	game.hud.show_banner("Primeiro aviso", 3.0)
	await _frames(6)
	game.hud.show_banner("Segundo aviso", 3.0)
	_check(game.hud.banner_text().contains("Primeiro"), "o primeiro continua à vista")
	_check(game.hud.banner_text().begins_with("Segundo"), "o mais novo fica em cima")
	game.hud.show_banner("Rápido", 0.5)
	await _frames(60)
	_check(game.hud.banner_text().contains("Rápido"), "fica no mínimo 2 s, mesmo pedindo 0,5")
	game.hud.message_multiplier = 1.75
	game.hud.show_banner("Longo", 2.0)
	await _frames(int(60 * 3.0))
	_check(game.hud.banner_text().contains("Longo"), "mensagens longas: 2 s viram 3,5 s")
	await _frames(int(60 * 1.0))
	_check(not game.hud.banner_text().contains("Longo"), "e depois somem")
	for k in 5:
		game.hud.show_banner("Aviso %d" % k, 3.0)
	_check(game.hud.banner_text().split("\n").size() == Hud.BANNER_MAX, "no máximo 3 juntos")


func test_arsenal_abre_os_detalhes_e_pausa() -> void:
	await _new_class_game("mago")
	await _frames(2)
	var chip: Button = game.hud.arsenal.chips()[0]
	chip.pressed.emit()
	await _frames(2)
	_check(game.details.is_open(), "tocar no ícone abre os detalhes")
	_check(paused, "o jogo pausa")
	var text: String = game.details.text()
	_check(text.contains("Cajado de brasas"), "nome da arma")
	_check(text.contains("nível 1/5"), "nível da arma")
	_check(text.contains("evolui em"), "o que falta para evoluir")
	_check(text.contains("Sobrecarga"), "recurso da classe")
	game.details.close()
	await _frames(2)
	_check(not paused, "fechar volta ao jogo")
	_check(game.joystick.enabled, "o joystick volta")


func test_toque_no_arsenal_nao_vira_joystick() -> void:
	await _new_class_game("mago")
	await _frames(2)
	var rects: Array[Rect2] = game.hud.touch_blocked_rects()
	var arsenal_rect: Rect2 = game.hud.arsenal.get_global_rect()
	_check(rects.has(arsenal_rect), "o arsenal está nas áreas bloqueadas do joystick")
	_check(game.joystick.blocked_rects.size() == 2, "pausa e arsenal bloqueados")


func test_configuracoes_v1_migram_para_v2() -> void:
	var path := TEST_SETTINGS
	var file := FileAccess.open(path, FileAccess.WRITE)
	var old := {"versao": 1, "mao": "canhoto", "joystick_tamanho": "grande", "tremor": false}
	file.store_string(JSON.stringify(old))
	file.close()
	var settings := GameSettings.load_from(path)
	_check(settings.loaded_version == 1, "leu a versão 1")
	_check(settings.left_handed(), "manteve a mão")
	_check(settings.values.joystick_tamanho == "grande", "manteve o joystick")
	_check(settings.values.tremor == false, "manteve o tremor")
	_check(settings.values.escala_interface == "normal", "escala nova com padrão")
	_check(settings.load_issues.is_empty(), "sem problemas: %s" % [settings.load_issues])
	settings.cycle("escala_interface")
	settings.cycle("mensagens")
	settings.set_value("alto_contraste", true)
	_check(settings.save(), "salvou")
	var again := GameSettings.load_from(path)
	_check(
		again.loaded_version == GameSettings.VERSION, "agora na versão %d" % GameSettings.VERSION
	)
	_check(again.values.escala_interface == "grande", "escala salva")
	_check(again.values.mensagens == "longas", "mensagens salvas")
	_check(again.values.alto_contraste, "contraste salvo")
	_check(not again.set_value("escala_interface", "gigante"), "valor inválido recusado")
	DirAccess.remove_absolute(path)


func test_efeitos_reduzidos() -> void:
	await _new_game()
	game.settings.values.efeitos_reduzidos = true
	game._apply_settings()
	_check(game.effects.reduced, "efeitos reduzidos ligados")
	_check(_near(game.camera_rig.shake_scale, 0.5), "tremor pela metade")
	for k in 40:
		game.effects.burst(Vector3(k, 0, 0), 0.2, 1.0, 1.0, Color.WHITE)
	_check(game.effects.ring_count() <= game.effects.reduced_rings, "anéis limitados")
	_check(game.effects.skipped_rings > 0, "os anéis a mais não foram desenhados")
	var warn: int = game.effects.warn_disc(Vector3.ZERO, 2.0, 1.0, Color.RED)
	_check(game.effects.is_active(warn), "avisos de perigo nunca são cortados")


func test_depuracao_so_com_a_opcao() -> void:
	await _new_game()
	await _frames(2)
	_check(not game.hud.key_controls().has("depuracao"), "sem FPS por padrão")
	game.settings.values.depuracao = true
	game._apply_settings()
	await _frames(2)
	_check(game.hud.key_controls().has("depuracao"), "FPS e inimigos com a opção")
