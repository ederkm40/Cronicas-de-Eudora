class_name MainMenu
extends Control
## Menu inicial: a primeira tela do jogo. Mostra o título, os Ecos e o botão JOGAR, e leva
## às telas de Personagens, Missões, Loja e Configurações. Toda tela tem "Voltar"; o voltar
## do navegador ou do Android e o Esc fazem o mesmo (BackNavigation).
##
## Ao tocar em JOGAR, o menu grava a escolha em `RunSetup.current` e troca para a partida.
## 0.8-alpha: Personagens e Missões têm um resumo (`SummaryCard`) refeito a cada escolha, a
## partir de `setup` (a mesma escolha que vai para a partida) e de `SelectionInfo`.

signal screen_changed(screen: StringName)

const GAME_SCENE := "res://scenes/main.tscn"
const QA_BRIDGE_PATH := "res://scripts/web_bridge.gd"
const COLUMN_WIDTH := 600
const NARROW_COLUMN := 500  ## Coluna no celular em pé (0.8-alpha): texto maior em 320 px.
const WIDE_SPLIT := COLUMN_WIDTH * 2 + 80  ## Largura lógica a partir da qual há 2 colunas.
const HOME := &"inicio"
const CHARACTERS := &"personagens"
const MISSIONS := &"missoes"
const SHOP := &"loja"
const SETTINGS := &"configuracoes"
const EQUIPMENT := &"equipamento"
const COLLECTION := &"colecao"
const LICENSES := &"licencas"
const MUSIC_ROOM := &"musica"
const TITLES := {
	CHARACTERS: "Personagens",
	MISSIONS: "Missões",
	EQUIPMENT: "Equipamento",
	COLLECTION: "Coleção",
	SHOP: "Loja",
	SETTINGS: "Configurações",
	LICENSES: "Licenças",
	MUSIC_ROOM: "Sala de música",
}
const CHARACTER_NAME := "Personagem padrão"
const MISSION_NAME := "Partida padrão"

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
var _licenses: LicensesPanel
var _music_room: MusicRoomPanel
var _home_box: BoxContainer  ## Tela inicial: coluna (em pé) ou duas colunas (deitado).
var _character_card: SummaryCard
var _mission_card: SummaryCard
var _column_width := COLUMN_WIDTH
var _columns: Array[Control] = []  ## Controles com a largura da coluna (mudam juntos).
var _sides := {}  ## tela -> ScrollContainer à esquerda (resumo, só em tela larga)
var _stacks := {}  ## tela -> coluna com resumo e lista (em pé)
var _cards := {}  ## tela -> SummaryCard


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
	_character_card = SummaryCard.new()
	_classes.shown.connect(_on_shown.bind(_character_card))
	_character_card.action_pressed.connect(_on_character_action)
	_screens[CHARACTERS] = _build_screen(CHARACTERS, _stack(_character_card, _classes))
	_cards[CHARACTERS] = _character_card
	_run_options = RunOptionsPanel.new()
	_run_options.meta = meta
	_run_options.setup = setup
	_run_options.changed.connect(_refresh_home)
	_mission_card = SummaryCard.new()
	_run_options.shown.connect(_on_shown.bind(_mission_card))
	_screens[MISSIONS] = _build_screen(MISSIONS, _stack(_mission_card, _run_options))
	_cards[MISSIONS] = _mission_card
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
	_settings_panel.settings_changed.connect(_apply_audio)
	_apply_audio()
	# Música (0.11-alpha): o diretor começa a gerar as peças já no menu; a partida que
	# terminou deixa de tocar.
	MusicDirector.ensure(get_tree()).stop_music(1.0)
	_music_room = MusicRoomPanel.new()
	_screens[MUSIC_ROOM] = _build_screen(MUSIC_ROOM, _music_room)
	_licenses = LicensesPanel.new()
	_licenses.layout_changed.connect(func(focus: Control) -> void: scroll_to.call_deferred(focus))
	_screens[LICENSES] = _build_screen(LICENSES, _licenses)

	_back = BackNavigation.new()
	add_child(_back)
	_back.back_requested.connect(back)
	_refresh_home()
	show_screen(HOME)
	_pulse_play()
	_attach_qa_bridge()


## Escala da interface (0.7-alpha): a mesma conta da partida (UiLayout), com largura lógica
## mínima de 40 a mais que a coluna. 0.8-alpha: no celular em pé a coluna tem 500 (e não
## 600), para o texto não encolher demais em telas de 320 px.
func _apply_scale() -> void:
	var portrait := UiLayout.current_mode(get_window()) == UiLayout.Mode.PHONE_PORTRAIT
	_column_width = NARROW_COLUMN if portrait else COLUMN_WIDTH
	UiLayout.apply(get_window(), settings.ui_scale(), _column_width + 40.0)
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
		CHARACTERS: _classes,
		MISSIONS: _run_options,
		EQUIPMENT: _equipment,
		COLLECTION: _collection,
		LICENSES: _licenses,
		MUSIC_ROOM: _music_room,
	}
	if screen == CHARACTERS or screen == MISSIONS:
		panels[screen].sync_with_setup()
		_refresh_summaries()
	elif panels.has(screen):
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


func music_room() -> MusicRoomPanel:
	return _music_room


## Volumes e "Som" (0.11-alpha): barramentos de áudio, valem também para a sala de música.
func _apply_audio() -> void:
	AudioBuses.apply(settings)
	if _music_room and _music_room.sounds:
		_music_room.sounds.enabled = settings.values.som


func licenses_panel() -> LicensesPanel:
	return _licenses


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
	_columns.append(column)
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
	_columns.append(grid)
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	_home_box.add_child(grid)
	for screen: StringName in [
		CHARACTERS, MISSIONS, EQUIPMENT, COLLECTION, SHOP, SETTINGS, MUSIC_ROOM, LICENSES
	]:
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
	_home_box.vertical = area.y >= 960.0 or area.x < WIDE_SPLIT
	_home_box.add_theme_constant_override("separation", 16 if _home_box.vertical else 48)
	for control in _columns:
		control.custom_minimum_size.x = _column_width
	_fit_split(area.x >= WIDE_SPLIT)


## Personagens e Missões em tela larga (deitado): o resumo fica à esquerda, sempre à vista, e a
## lista à direita. Em pé, o resumo volta para o alto da lista (uma coluna só).
func _fit_split(wide: bool) -> void:
	for screen: StringName in _cards:
		var card: SummaryCard = _cards[screen]
		var side: ScrollContainer = _sides[screen]
		var target: Control = side.get_child(0) if wide else _stacks[screen]
		if card.get_parent() != target:
			card.get_parent().remove_child(card)
			target.add_child(card)
			if not wide:
				target.move_child(card, 0)
		side.visible = wide


## Tela secundária: "Voltar" e título no alto, conteúdo com rolagem (cabe na tela deitada).
func _build_screen(screen: StringName, content: Control) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 32)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	root.add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 20)
	margin.add_child(outer)
	var header := HBoxContainer.new()
	header.custom_minimum_size.x = COLUMN_WIDTH
	_columns.append(header)
	header.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	header.add_theme_constant_override("separation", 20)
	outer.add_child(header)
	var back_button := UiStyle.button("‹ Voltar", 28, 80, UiStyle.Kind.QUIET)
	back_button.custom_minimum_size.x = 168
	back_button.pressed.connect(back)
	header.add_child(back_button)
	_back_buttons[screen] = back_button
	var title := UiStyle.label(44, UiStyle.GOLD)
	title.text = TITLES[screen]
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	outer.add_child(row)
	var side := ScrollContainer.new()
	side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side.visible = false
	row.add_child(side)
	var side_column := VBoxContainer.new()
	side_column.custom_minimum_size.x = COLUMN_WIDTH
	side.add_child(side_column)
	_sides[screen] = side
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	content.custom_minimum_size.x = COLUMN_WIDTH
	_columns.append(content)
	center.add_child(content)
	return root


## Refaz os dois resumos a partir da escolha atual (ou da classe/missão só vista).
func _refresh_summaries() -> void:
	if _character_card == null or meta == null:
		return
	_character_card.show_info(SelectionInfo.character(meta, setup, _classes.shown_id))
	_mission_card.show_info(SelectionInfo.mission(meta, setup, _run_options.shown_mission))


## Depois de um toque na lista, a tela rola até o resumo: a mudança aparece na hora, mesmo
## quando o cartão tocado estava lá embaixo.
func _on_shown(_id: String, card: SummaryCard) -> void:
	_refresh_summaries()
	scroll_to.call_deferred(card)


func character_summary() -> SummaryCard:
	return _character_card


func mission_summary() -> SummaryCard:
	return _mission_card


func class_panel() -> ClassPanel:
	return _classes


func run_options_panel() -> RunOptionsPanel:
	return _run_options


## Rola a tela atual até o controle (como o dedo faria) e devolve se ele ficou visível.
## Um controle mais alto que a área (o resumo, no celular deitado) fica com o topo à vista.
func scroll_to(control: Control) -> bool:
	var node := control.get_parent()
	while node != null and not (node is ScrollContainer):
		node = node.get_parent()
	if node is ScrollContainer:
		var scroll := node as ScrollContainer
		var top := control.get_global_rect().position.y - scroll.get_global_rect().position.y
		if control.size.y >= scroll.size.y or top < 0.0:
			scroll.scroll_vertical += int(top)
		else:
			scroll.ensure_control_visible(control)
	return control.is_visible_in_tree()


## Botão do resumo de uma classe bloqueada: desbloqueia com Ecos e já escolhe.
func _on_character_action(id: String) -> void:
	_classes.choose(id)
	_refresh_summaries()


## Resumo no alto e a lista de escolhas embaixo.
func _stack(top: Control, bottom: Control) -> Control:
	var column := VBoxContainer.new()
	_stacks[CHARACTERS if bottom == _classes else MISSIONS] = column
	column.add_theme_constant_override("separation", 24)
	column.add_child(top)
	column.add_child(bottom)
	return column


func _refresh_home() -> void:
	if _ecos == null:
		return
	_ecos.text = "Ecos: %d" % (meta.ecos if meta else 0)
	_selection.text = (
		"%s · %s" % [ClassPanel.selection_name(setup), RunOptionsPanel.selection_name(setup)]
	)
	_refresh_summaries()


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
