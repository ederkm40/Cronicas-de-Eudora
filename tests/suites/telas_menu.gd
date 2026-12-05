extends "res://tests/suites/base.gd"
## Auditoria das telas do menu em tamanhos de celular, tablet e computador (0.8-alpha).
## Em cada uma das 7 resoluções e em cada tela do menu (inicial, Personagens, Missões,
## Equipamento, Coleção, Loja e Configurações): nada passa da largura da tela (sem rolagem
## lateral), o "Voltar" e o título ficam à vista, a área com rolagem cabe na altura, os
## botões têm tamanho de polegar e o texto não fica abaixo do mínimo legível.
## As telas sobre a partida (HUD, level-up, baú, pausa, detalhes, resultados) estão em
## `hud_responsivo`.

const MENU_SCENE := "res://scenes/menu.tscn"
const SCREENS := [
	Vector2i(320, 568),
	Vector2i(360, 640),
	Vector2i(390, 844),
	Vector2i(412, 915),
	Vector2i(720, 1280),
	Vector2i(915, 412),
	Vector2i(1366, 768),
]
const MENU_SCREENS := [
	&"inicio",
	&"personagens",
	&"missoes",
	&"equipamento",
	&"colecao",
	&"loja",
	&"configuracoes",
	&"licencas",
	&"musica",
]
const MIN_FONT := 20  ## Tamanho mínimo de fonte, em unidades lógicas (como no HUD).
const MIN_BUTTON := 64.0  ## Altura mínima de um botão tocável, em unidades lógicas.
const TESTS := [
	"test_telas_cabem_na_largura",
	"test_voltar_e_titulo_a_vista",
	"test_botoes_e_textos_legiveis",
	"test_cartoes_da_lista_alcancaveis",
	"test_interface_maxima_cabe",
	"test_resumo_ao_lado_em_tela_larga",
]


func _open_menu() -> MainMenu:
	await _close_game()
	paused = false
	RunSetup.current = null
	_delete_save()
	var meta := MetaProgress.load_from(TEST_SAVE)
	meta.ecos = 30
	meta.save()
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	runner.root.add_child(menu)
	current_scene = menu
	game = menu
	await process_frame
	return menu


func _restore() -> void:
	runner.root.size = Vector2i(64, 64)
	runner.root.content_scale_factor = 1.0
	await _frames(2)


## Percorre telas e resoluções e chama `check(menu, tela, área, nome)`.
func _each(check: Callable) -> void:
	var menu := await _open_menu()
	menu.class_panel().choose("mago")
	for size: Vector2i in SCREENS:
		runner.root.size = size
		await _frames(3)
		for screen: StringName in MENU_SCREENS:
			menu.show_screen(screen)
			await _frames(2)
			var area := Rect2(Vector2.ZERO, runner.root.get_visible_rect().size).grow(1.0)
			check.call(menu, screen, area, "%dx%d %s" % [size.x, size.y, screen])
	await _restore()


static func _visible_controls(root: Control) -> Array[Control]:
	var out: Array[Control] = []
	for node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if control.is_visible_in_tree() and control.size.x > 0.0:
			out.append(control)
	return out


static func _screen_root(menu: MainMenu, screen: StringName) -> Control:
	return menu._screens[screen]


func test_telas_cabem_na_largura() -> void:
	await _each(
		func(menu: MainMenu, screen: StringName, area: Rect2, where: String) -> void:
			var worst := 0.0
			for control in _visible_controls(_screen_root(menu, screen)):
				if control is ScrollContainer or control.get_parent() is ScrollContainer:
					continue
				var r := control.get_global_rect()
				worst = maxf(worst, maxf(r.end.x - area.end.x, area.position.x - r.position.x))
			_check(worst <= 0.0, "%s: nada passa da largura (excesso %.0f)" % [where, worst])
	)


func test_voltar_e_titulo_a_vista() -> void:
	await _each(
		func(menu: MainMenu, screen: StringName, area: Rect2, where: String) -> void:
			if screen == MainMenu.HOME:
				_check(area.encloses(menu.play_button().get_global_rect()), where + ": JOGAR")
				for nav: StringName in MainMenu.TITLES:
					var r := menu.nav_button(nav).get_global_rect()
					_check(area.encloses(r), "%s: botão %s" % [where, nav])
				return
			_check(area.encloses(menu.back_button().get_global_rect()), where + ": Voltar")
			for scroll: Control in _visible_controls(_screen_root(menu, screen)):
				if not scroll is ScrollContainer:
					continue
				var r := scroll.get_global_rect()
				_check(area.encloses(r), "%s: área com rolagem cabe (%s)" % [where, r])
				_check(r.size.y >= area.size.y * 0.4, "%s: área de conteúdo útil" % where)
	)


func test_botoes_e_textos_legiveis() -> void:
	await _each(
		func(menu: MainMenu, screen: StringName, _area: Rect2, where: String) -> void:
			var small_text := []
			var small_buttons := []
			for control in _visible_controls(_screen_root(menu, screen)):
				if control is Label:
					var font := (control as Label).get_theme_font_size("font_size")
					if font < MIN_FONT:
						small_text.append("%s(%d)" % [(control as Label).text.left(20), font])
				elif control is Button and control.size.y < MIN_BUTTON:
					small_buttons.append((control as Button).text.left(20))
			_check(small_text.is_empty(), "%s: texto pequeno %s" % [where, small_text])
			_check(small_buttons.is_empty(), "%s: botão baixo %s" % [where, small_buttons])
	)


## Na tela mais estreita, o último cartão de cada lista dá para alcançar rolando, e o botão
## de ação do resumo fica dentro da largura.
func test_cartoes_da_lista_alcancaveis() -> void:
	var menu := await _open_menu()
	runner.root.size = Vector2i(320, 568)
	await _frames(3)
	var area := Rect2(Vector2.ZERO, runner.root.get_visible_rect().size).grow(1.0)
	menu.show_screen(MainMenu.CHARACTERS)
	menu.class_panel().button_for("classe", "druida").pressed.emit()
	await _frames(3)
	var action := menu.character_summary().action_button()
	_check(action.visible, "resumo da bloqueada com botão")
	menu.scroll_to(action)
	await _frames(2)
	_check(area.encloses(action.get_global_rect()), "o botão de desbloquear fica na tela")
	var last := menu.class_panel().button_for("classe", "druida")
	_check(menu.scroll_to(last), "o último cartão existe")
	await _frames(2)
	_check(area.encloses(last.get_global_rect()), "rolando, o último cartão aparece")
	menu.show_screen(MainMenu.MISSIONS)
	await _frames(2)
	var curse := menu.run_options_panel().button_for("maldicao", "fragil")
	if curse == null:
		var curses := ContentDB.list("maldicoes")
		curse = menu.run_options_panel().button_for("maldicao", String(curses[-1].id))
	menu.scroll_to(curse)
	await _frames(2)
	_check(area.encloses(curse.get_global_rect()), "rolando, a última maldição aparece")
	await _restore()


## Com "Tamanho da interface: máximo", o menu ainda cabe na largura das telas estreitas.
func test_interface_maxima_cabe() -> void:
	var menu := await _open_menu()
	menu.settings.set_value("escala_interface", "maxima")
	for size: Vector2i in [Vector2i(320, 568), Vector2i(915, 412)]:
		runner.root.size = size
		menu._apply_scale()
		await _frames(3)
		var area := Rect2(Vector2.ZERO, runner.root.get_visible_rect().size).grow(1.0)
		for screen: StringName in MENU_SCREENS:
			menu.show_screen(screen)
			await _frames(2)
			var worst := 0.0
			for control in _visible_controls(_screen_root(menu, screen)):
				if control is ScrollContainer or control.get_parent() is ScrollContainer:
					continue
				var r := control.get_global_rect()
				worst = maxf(worst, r.end.x - area.end.x)
			_check(worst <= 0.0, "%s %s: máximo cabe (excesso %.0f)" % [size, screen, worst])
	menu.settings.set_value("escala_interface", "normal")
	await _restore()


## Deitado (tela larga), o resumo fica ao lado da lista e continua à vista ao rolar a lista;
## em pé, volta para o alto da lista. O texto do celular estreito usa a coluna menor.
func test_resumo_ao_lado_em_tela_larga() -> void:
	var menu := await _open_menu()
	menu.show_screen(MainMenu.CHARACTERS)
	runner.root.size = Vector2i(915, 412)
	await _frames(4)
	var card := menu.character_summary()
	var list := menu.class_panel()
	_check(card.get_global_rect().end.x <= list.get_global_rect().position.x, "resumo à esquerda")
	menu.scroll_to(list.button_for("classe", "druida"))
	list.button_for("classe", "arqueiro").pressed.emit()
	await _frames(3)
	var area := Rect2(Vector2.ZERO, runner.root.get_visible_rect().size).grow(1.0)
	_check(area.intersects(card.get_global_rect()), "o resumo continua à vista")
	_check(card.text().contains("Arqueiro"), "e mostra a escolha")
	runner.root.size = Vector2i(320, 568)
	await _frames(4)
	_check(card.get_parent() == list.get_parent(), "em pé, o resumo volta para cima da lista")
	_check(list.get_global_rect().size.x <= MainMenu.NARROW_COLUMN + 1, "coluna estreita")
	var logical := runner.root.get_visible_rect().size.x
	_check(logical <= 561.0, "320 px: largura lógica 560 (texto maior), e não 640")
	await _restore()
