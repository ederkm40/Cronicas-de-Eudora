class_name PauseMenu
extends Control
## Tela de pausa: resumo da build, "Ver build" (detalhes), as configurações (SettingsPanel, o
## mesmo painel do menu), Continuar e Encerrar partida. Abre pelo botão "II" do HUD, pelas
## teclas Esc e P e pelo voltar do celular. Funciona com o jogo pausado (process_mode = ALWAYS).
## 0.7-alpha: cabe em qualquer tela. O conteúdo rola na vertical (nunca para o lado), os
## botões Continuar e Encerrar ficam sempre à vista, e na tela deitada as opções usam duas
## colunas.

signal resumed
signal settings_changed
signal quit_requested  ## "Encerrar partida", depois de confirmar.
signal details_requested  ## "Ver build".

const COLUMN_WIDTH := 560.0
const WIDE_COLUMN_WIDTH := 1100.0
const QUIT_TEXT := "Encerrar partida"
const CONFIRM_TEXT := "Toque de novo para encerrar"

var settings: GameSettings:
	set(value):
		settings = value
		if _panel:
			_panel.settings = value
var build_text := Callable()  ## Resumo da build (classe, habilidade, sinergias); vazio = some.
var _panel: SettingsPanel
var _build: Label
var _details: Button
var _resume: Button
var _quit: Button
var _column: VBoxContainer
var _scroll: ScrollContainer
var _buttons: BoxContainer
var _confirming := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	add_child(UiStyle.backdrop(0.82))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 14)
	center.add_child(_column)
	var title := UiStyle.label(48)
	title.text = "Pausado"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_column.add_child(_scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	_scroll.add_child(content)
	_build = UiStyle.label(22)
	_build.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build.add_theme_color_override("font_color", Color(0.85, 0.8, 1.0))
	_build.visible = false
	content.add_child(_build)
	_details = UiStyle.button("Ver build e armas", 26, 72)
	_details.pressed.connect(func() -> void: details_requested.emit())
	content.add_child(_details)
	_panel = SettingsPanel.new()
	content.add_child(_panel)
	_panel.settings = settings
	_panel.settings_changed.connect(func() -> void: settings_changed.emit())
	_buttons = BoxContainer.new()
	_buttons.add_theme_constant_override("separation", 14)
	_column.add_child(_buttons)
	_resume = UiStyle.button("Continuar", 32, 88, UiStyle.Kind.PRIMARY)
	_resume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_resume.pressed.connect(close)
	_buttons.add_child(_resume)
	_quit = UiStyle.button(QUIT_TEXT, 24, 88, UiStyle.Kind.QUIET)
	_quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quit.pressed.connect(_on_quit)
	_buttons.add_child(_quit)
	get_viewport().size_changed.connect(_fit)
	_fit()


## Largura pela tela (duas colunas de opções quando é larga) e altura da parte que rola.
func _fit() -> void:
	var area := get_viewport().get_visible_rect().size
	var wide := area.x > area.y * 1.05 and area.x >= 1000.0
	var width := minf(WIDE_COLUMN_WIDTH if wide else COLUMN_WIDTH, area.x - 40.0)
	_column.custom_minimum_size = Vector2(width, 0)
	_panel.set_columns(2 if wide else 1)
	# Em pé, os dois botões ficam um embaixo do outro (o texto de confirmação é longo).
	_buttons.vertical = width < 760.0
	# Título (~60), botões e espaços: o resto é da lista que rola.
	var buttons := 190.0 if _buttons.vertical else 88.0
	var free := area.y - 40.0 - 60.0 - buttons - 28.0
	_scroll.custom_minimum_size = Vector2(width, clampf(free, 160.0, 1100.0))


func is_open() -> bool:
	return visible


func open() -> void:
	_panel.refresh()
	_build.text = String(build_text.call()) if build_text.is_valid() else ""
	_build.visible = _build.text != ""
	_set_confirming(false)
	_fit()
	visible = true


func close() -> void:
	if not visible:
		return
	visible = false
	resumed.emit()


func option_button(key: String) -> Button:
	return _panel.option_button(key)


func build_label() -> Label:
	return _build


func details_button() -> Button:
	return _details


func resume_button() -> Button:
	return _resume


func quit_button() -> Button:
	return _quit


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if visible and key and key.pressed and not key.echo:
		if key.physical_keycode == KEY_ESCAPE or key.physical_keycode == KEY_P:
			close()
			get_viewport().set_input_as_handled()


## Encerrar pede um segundo toque, para um toque sem querer não acabar com a partida.
func _on_quit() -> void:
	if not _confirming:
		_set_confirming(true)
		return
	_set_confirming(false)
	visible = false
	quit_requested.emit()


func _set_confirming(value: bool) -> void:
	_confirming = value
	_quit.text = CONFIRM_TEXT if value else QUIT_TEXT
