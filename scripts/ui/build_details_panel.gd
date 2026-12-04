class_name BuildDetailsPanel
extends Control
## Detalhes da build sob demanda (0.7-alpha). Abre ao tocar no arsenal do HUD ou em "Ver build"
## na pausa, com o jogo pausado. Mostra o que não cabe no HUD: cada arma com nome, nível,
## evolução (feita, pronta ou o que falta), dano causado; a mecânica da classe; as passivas;
## sinergias, essências e relíquias. Lista vertical com rolagem (nunca para o lado).
## Funciona com o jogo pausado (process_mode = ALWAYS).

signal closed

const COLUMN_WIDTH := 640.0

var _title: Label
var _scroll: ScrollContainer
var _list: VBoxContainer
var _close: Button
var _column: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	add_child(UiStyle.backdrop(0.9))
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var center := CenterContainer.new()
	margin.add_child(center)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 12)
	center.add_child(_column)
	_title = UiStyle.label(40)
	_title.text = "Sua build"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(_title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	_scroll.add_child(_list)
	_close = UiStyle.button("Voltar ao jogo", 30, 88, UiStyle.Kind.PRIMARY)
	_close.pressed.connect(close)
	_column.add_child(_close)
	get_viewport().size_changed.connect(_fit)
	_fit()


## Cabe em qualquer tela: largura até COLUMN_WIDTH e altura da lista pelo espaço que sobra.
func _fit() -> void:
	var area := get_viewport().get_visible_rect().size
	var width := minf(COLUMN_WIDTH, area.x - 48.0)
	_column.custom_minimum_size = Vector2(width, 0)
	_scroll.custom_minimum_size = Vector2(width, maxf(160.0, area.y - 48.0 - 60.0 - 100.0 - 24.0))


func is_open() -> bool:
	return visible


## Mostra as seções: [{"titulo": String, "linhas": Array[String]}].
func open(sections: Array) -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for section: Dictionary in sections:
		var lines: Array = section.get("linhas", [])
		if lines.is_empty():
			continue
		var head := UiStyle.label(28, UiStyle.GOLD)
		head.text = String(section.titulo)
		_list.add_child(head)
		for line: String in lines:
			var label := UiStyle.label(22)
			label.text = line
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_list.add_child(label)
	_fit()
	visible = true


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func close_button() -> Button:
	return _close


## Textos mostrados agora (testes).
func text() -> String:
	var out: Array[String] = []
	for child in _list.get_children():
		if child is Label:
			out.append((child as Label).text)
	return "\n".join(out)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if visible and key and key.pressed and not key.echo:
		if key.physical_keycode in [KEY_ESCAPE, KEY_P, KEY_TAB]:
			close()
			get_viewport().set_input_as_handled()
