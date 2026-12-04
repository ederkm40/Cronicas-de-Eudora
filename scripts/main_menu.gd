class_name MainMenu
extends Control
## Menu inicial: a primeira tela do jogo. Mostra o título, os Ecos e o botão JOGAR, e leva
## às telas de Personagens, Missões, Loja e Configurações. Toda tela tem "Voltar"; o voltar
## do navegador ou do Android e o Esc fazem o mesmo (BackNavigation).
##
## Ao tocar em JOGAR, o menu grava a escolha em `RunSetup.current` e troca para a partida.
## Parte 1: só existem o personagem e a missão atuais, mostrados com números do código.

signal screen_changed(screen: StringName)

const GAME_SCENE := "res://scenes/main.tscn"
const GAME_SCRIPT := "res://scripts/main.gd"  ## Para ler a hora do chefe sem abrir a partida.
const QA_BRIDGE_PATH := "res://scripts/web_bridge.gd"
const COLUMN_WIDTH := 600
const HOME := &"inicio"
const CHARACTERS := &"personagens"
const MISSIONS := &"missoes"
const SHOP := &"loja"
const SETTINGS := &"configuracoes"
const EQUIPMENT := &"equipamento"
const COLLECTION := &"colecao"
const TITLES := {
	CHARACTERS: "Personagens",
	MISSIONS: "Missões",
	EQUIPMENT: "Equipamento",
	COLLECTION: "Coleção",
	SHOP: "Loja",
	SETTINGS: "Configurações",
}
const CHARACTER_NAME := "Personagem padrão"
const MISSION_NAME := "Partida padrão"
const COMING_SOON := "Toque numa opção abaixo para escolher."

var meta: MetaProgress
var settings: GameSettings
var setup: RunSetup
var _screens := {}  ## nome -> tela (Control)
var _back_buttons := {}  ## nome -> botão Voltar da tela
var _nav_buttons := {}  ## nome -> botão da tela inicial
var _current: StringName = HOME
var _play: Button
var _ecos: Label
var _selection: Label
var _shop: ShopPanel
var _settings_panel: SettingsPanel
var _back: BackNavigation
var _starting := false
var _classes: ClassPanel
var _run_options: RunOptionsPanel
var _equipment: EquipmentPanel
var _collection: CollectionPanel
var _home_box: BoxContainer  ## Tela inicial: coluna (em pé) ou duas colunas (deitado).


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	meta = MetaProgress.load_from()
	settings = GameSettings.load_from()
	setup = RunSetup.take()
	_apply_scale()
	get_viewport().size_changed.connect(_apply_scale)
	var background := ColorRect.new()
	background.color = Color(0.07, 0.06, 0.09)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	_screens[HOME] = _build_home()
	_classes = ClassPanel.new()
	_classes.meta = meta
	_classes.setup = setup
	_classes.changed.connect(_refresh_home)
	_screens[CHARACTERS] = _build_screen(CHARACTERS, _stack(_build_characters(), _classes))
	_run_options = RunOptionsPanel.new()
	_run_options.meta = meta
	_run_options.setup = setup
	_run_options.changed.connect(_refresh_home)
	_screens[MISSIONS] = _build_screen(MISSIONS, _stack(_build_missions(), _run_options))
	_equipment = EquipmentPanel.new()
	_equipment.meta = meta
	_equipment.changed.connect(_refresh_home)
	_screens[EQUIPMENT] = _build_screen(EQUIPMENT, _equipment)
	_collection = CollectionPanel.new()
	_collection.meta = meta
	_screens[COLLECTION] = _build_screen(COLLECTION, _collection)
	_shop = ShopPanel.new()
	_shop.purchased.connect(func(_id: StringName) -> void: _refresh_home())
	_screens[SHOP] = _build_screen(SHOP, _shop)
	_shop.meta = meta
	_settings_panel = SettingsPanel.new()
	_screens[SETTINGS] = _build_screen(SETTINGS, _settings_panel)
	_settings_panel.settings = settings
	_settings_panel.settings_changed.connect(_apply_scale)

	_back = BackNavigation.new()
	add_child(_back)
	_back.back_requested.connect(back)
	_refresh_home()
	show_screen(HOME)
	_pulse_play()
	_attach_qa_bridge()


## Escala da interface (0.7-alpha): a mesma conta da partida (UiLayout), com largura lógica
## mínima de 640 em pé, porque as colunas do menu têm 600.
func _apply_scale() -> void:
	UiLayout.apply(get_window(), settings.ui_scale(), COLUMN_WIDTH + 40.0)
	_fit_home.call_deferred()


# ---------------------------------------------------------------- navegação


func current_screen() -> StringName:
	return _current


func show_screen(screen: StringName) -> void:
	if not _screens.has(screen):
		return
	for key in _screens:
		_screens[key].visible = key == screen
	_current = screen
	var panels := {
		CHARACTERS: _classes, MISSIONS: _run_options, EQUIPMENT: _equipment, COLLECTION: _collection
	}
	if panels.has(screen):
		panels[screen].refresh()
	if screen == SHOP:
		_shop.refresh()
	elif screen == SETTINGS:
		_settings_panel.refresh()
	elif screen == HOME:
		_refresh_home()
	screen_changed.emit(screen)


## Voltar: de qualquer tela para a inicial. Na inicial não faz nada (não há para onde ir).
func back() -> void:
	if _current != HOME:
		show_screen(HOME)


## Grava a escolha e abre a partida.
func start_run() -> void:
	if _starting:
		return
	_starting = true
	RunSetup.current = setup
	get_tree().change_scene_to_file(GAME_SCENE)


func play_button() -> Button:
	return _play


func nav_button(screen: StringName) -> Button:
	return _nav_buttons.get(screen)


func back_button(screen: StringName = _current) -> Button:
	return _back_buttons.get(screen)


func shop_panel() -> ShopPanel:
	return _shop


func settings_panel() -> SettingsPanel:
	return _settings_panel


func back_navigation() -> BackNavigation:
	return _back


# ---------------------------------------------------------------- telas


func _build_home() -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	_home_box = BoxContainer.new()
	_home_box.add_theme_constant_override("separation", 16)
	center.add_child(_home_box)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	column.add_theme_constant_override("separation", 16)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	_home_box.add_child(column)
	var title := UiStyle.label(68, UiStyle.GOLD)
	title.text = "Crônicas\nde Eudora"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_ecos = UiStyle.label(32, UiStyle.ACCENT)
	_ecos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_ecos)
	column.add_child(_spacer(24))
	_play = UiStyle.button("JOGAR", 56, 150, UiStyle.Kind.PRIMARY)
	_play.pressed.connect(start_run)
	column.add_child(_play)
	_selection = UiStyle.label(22, UiStyle.MUTED)
	_selection.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selection.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_selection)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.custom_minimum_size = Vector2(COLUMN_WIDTH, 0)
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	_home_box.add_child(grid)
	for screen: StringName in [CHARACTERS, MISSIONS, EQUIPMENT, COLLECTION, SHOP, SETTINGS]:
		var button := UiStyle.button(TITLES[screen], 30, 96)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(show_screen.bind(screen))
		grid.add_child(button)
		_nav_buttons[screen] = button
	_fit_home()
	return root


## Tela inicial: em pé, uma coluna; deitado (pouca altura), JOGAR à esquerda e os botões à
## direita, para nada ficar abaixo da borda (a coluna única tem cerca de 890 de altura).
func _fit_home() -> void:
	if _home_box == null or not is_inside_tree():
		return
	var area := get_viewport().get_visible_rect().size
	_home_box.vertical = area.y >= 960.0 or area.x < COLUMN_WIDTH * 2 + 80.0
	_home_box.add_theme_constant_override("separation", 16 if _home_box.vertical else 48)


## Tela secundária: "Voltar" e título no alto, conteúdo com rolagem (cabe na tela deitada).
func _build_screen(screen: StringName, content: Control) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 32)
	root.add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 20)
	margin.add_child(outer)
	var header := HBoxContainer.new()
	header.custom_minimum_size.x = COLUMN_WIDTH
	header.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	header.add_theme_constant_override("separation", 20)
	outer.add_child(header)
	var back_button := UiStyle.button("‹ Voltar", 28, 80, UiStyle.Kind.QUIET)
	back_button.custom_minimum_size.x = 190
	back_button.pressed.connect(back)
	header.add_child(back_button)
	_back_buttons[screen] = back_button
	var title := UiStyle.label(44, UiStyle.GOLD)
	title.text = TITLES[screen]
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	content.custom_minimum_size.x = COLUMN_WIDTH
	center.add_child(content)
	return root


func _build_characters() -> Control:
	var player := Player as Script
	var lines := [
		"Vida: %d" % roundi(player.get_property_default_value("base_max_hp")),
		"Velocidade: %s m/s" % _decimal(float(player.get_property_default_value("move_speed"))),
		"Arma inicial: %s" % WeaponCatalog.definition(WeaponCatalog.BOLT).name,
		"Esquiva: duplo toque no joystick",
	]
	return _choice_list(CHARACTER_NAME, lines)


func _build_missions() -> Control:
	var main_script := load(GAME_SCRIPT) as Script
	var boss_at := float(main_script.get_property_default_value("encounter_time"))
	var lines := [
		"Sobreviva às hordas e fique mais forte.",
		"Aos %s surge a Sentinela do Eco." % Hud.format_time(boss_at),
		"Vitória: derrotar a Sentinela.",
	]
	return _choice_list(MISSION_NAME, lines)


## Resumo no alto e a lista de escolhas embaixo.
func _stack(top: Control, bottom: Control) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	column.add_child(top)
	column.add_child(bottom)
	return column


## Lista com uma opção (a atual, já escolhida) e o aviso de que outras virão.
func _choice_list(title: String, lines: Array) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", UiStyle.box(Color(0.2, 0.16, 0.1, 0.95), UiStyle.GOLD, 3)
	)
	column.add_child(card)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	card.add_child(body)
	var name_label := UiStyle.label(34)
	name_label.text = title
	body.add_child(name_label)
	var chosen := UiStyle.label(24, UiStyle.GOLD)
	chosen.text = "Base de todas as partidas"
	body.add_child(chosen)
	for line: String in lines:
		var text := UiStyle.label(24, UiStyle.MUTED)
		text.text = line
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(text)
	var note := UiStyle.label(22, UiStyle.MUTED)
	note.text = COMING_SOON
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)
	return column


func _refresh_home() -> void:
	if _ecos == null:
		return
	_ecos.text = "Ecos: %d" % (meta.ecos if meta else 0)
	_selection.text = (
		"%s · %s" % [ClassPanel.selection_name(setup), RunOptionsPanel.selection_name(setup)]
	)


## Número com uma casa e vírgula, como no Brasil (5,0).
static func _decimal(value: float) -> String:
	return ("%.1f" % value).replace(".", ",")


func _spacer(height: int) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	return spacer


## O botão JOGAR brilha devagar: chama o polegar e mostra que o jogo está vivo.
func _pulse_play() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(_play, "modulate", Color(1.25, 1.2, 1.1), 0.9)
	tween.tween_property(_play, "modulate", Color.WHITE, 0.9)


## Ponte de testes do navegador: só na build "Web QA" (ver main.gd).
func _attach_qa_bridge() -> void:
	if not (OS.has_feature("web") and OS.has_feature("qa")):
		return
	if not ResourceLoader.exists(QA_BRIDGE_PATH):
		return
	add_child((load(QA_BRIDGE_PATH) as GDScript).new())
