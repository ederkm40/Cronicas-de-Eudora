class_name ArsenalStrip
extends HBoxContainer
## Arsenal compacto do HUD (0.7-alpha): um ícone por arma, no lugar da antiga linha de texto
## que passava da borda da tela no celular. Cada ícone é um quadrado com a sigla da arma, a
## borda na cor do elemento, o nível embaixo ("3/5") e a marca "EVO" quando a arma evoluiu.
## A informação não depende só da cor: sigla, nível e marca são texto.
##
## O último ícone é "Build": ele, ou qualquer ícone, pede o painel de detalhes
## (BuildDetailsPanel), com nomes, níveis, evolução, sinergias e relíquias. Os ícones encolhem
## para caber na largura disponível (nunca rolam para o lado).

signal details_requested

const MAX_CHIP := 64.0
const MIN_CHIP := 48.0
const GAP := 8

var entries: Array[Dictionary] = []
var high_contrast := false
var _available := 0.0
var _chip := MAX_CHIP


func _ready() -> void:
	add_theme_constant_override("separation", GAP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Lista de armas: [{id, short, name, level, max, evolved, color}]. Refaz os ícones.
func set_entries(list: Array[Dictionary]) -> void:
	entries = list.duplicate()
	_rebuild()


## Largura disponível: os ícones encolhem para caber.
func fit_width(width: float) -> void:
	_available = width
	var count := entries.size() + 1
	var wanted := (width - GAP * (count - 1)) / maxf(1.0, count)
	var chip := clampf(floorf(wanted), MIN_CHIP, MAX_CHIP)
	if not is_equal_approx(chip, _chip):
		_chip = chip
		_rebuild()


func chip_size() -> float:
	return _chip


func chips() -> Array[Button]:
	var out: Array[Button] = []
	for child in get_children():
		if child is Button:
			out.append(child)
	return out


func details_button() -> Button:
	var list := chips()
	return list.back() if not list.is_empty() else null


func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for entry in entries:
		add_child(_make_chip(entry))
	var more := _make_chip({"short": "Build", "name": "Build", "color": UiStyle.ACCENT})
	add_child(more)


func _make_chip(entry: Dictionary) -> Button:
	var color: Color = entry.get("color", Color.WHITE)
	var chip := Button.new()
	chip.custom_minimum_size = Vector2(_chip, _chip)
	chip.focus_mode = Control.FOCUS_NONE
	chip.tooltip_text = String(entry.get("name", ""))
	var back := Color(0.06, 0.05, 0.09, 0.92 if high_contrast else 0.72)
	var border := 3 if entry.get("evolved", false) or high_contrast else 2
	for state in ["normal", "hover", "pressed", "disabled"]:
		var box := UiStyle.box(back, color, border)
		box.set_corner_radius_all(10)
		box.content_margin_left = 2
		box.content_margin_right = 2
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		chip.add_theme_stylebox_override(state, box)
	chip.pressed.connect(func() -> void: details_requested.emit())
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 0)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(stack)
	var is_more := not entry.has("level")
	var short := _label(maxi(20, int(_chip * 0.36)), color.lightened(0.35))
	short.text = String(entry.get("short", "?"))
	stack.add_child(short)
	if not is_more:
		var tag := _label(20, Color(1, 0.92, 0.6) if entry.evolved else UiStyle.TEXT)
		tag.text = "EVO" if entry.evolved else "%d/%d" % [int(entry.level), int(entry.max)]
		stack.add_child(tag)
	return chip


func _label(font_size: int, color: Color) -> Label:
	var label := UiStyle.label(font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Sigla de duas ou três letras para um nome: "Cajado de brasas" -> "CB", "Raio arcano" -> "RA".
static func short_name(name: String) -> String:
	var words: Array[String] = []
	for word in name.split(" ", false):
		if word.length() > 2:
			words.append(word)
	if words.is_empty():
		return name.substr(0, 2).to_upper()
	if words.size() == 1:
		return words[0].substr(0, 2).capitalize()
	return (words[0].substr(0, 1) + words[1].substr(0, 1)).to_upper()
