class_name MenuList
extends VBoxContainer
## Lista simples para o menu: seções com título e linhas de botões grandes (um toque).
## Cada linha tem título, detalhe e um estado (escolhido, bloqueado). Os painéis de classe,
## partida, equipamento e coleção montam o conteúdo com `section()` e `option()`.

signal option_pressed(group: String, id: String)

const SELECTED := Color(0.2, 0.16, 0.1, 0.95)
const NORMAL := Color(0.1, 0.09, 0.14, 0.95)
const LOCKED := Color(0.08, 0.08, 0.1, 0.9)
const MARKS := {"escolhido": "✔ ", "concluido": "★ ", "bloqueado": "× ", "bloqueado_foco": "× "}
const BORDERS := {
	"escolhido": UiStyle.GOLD,
	"concluido": Color(0.55, 0.9, 0.55, 0.7),
	"bloqueado_foco": UiStyle.ACCENT,
}

var _buttons := {}  ## "grupo:id" -> Button


func _init() -> void:
	add_theme_constant_override("separation", 10)


func clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_buttons.clear()


func section(title: String, note: String = "") -> void:
	var label := UiStyle.label(30, UiStyle.GOLD)
	label.text = title
	add_child(label)
	if note != "":
		var hint := UiStyle.label(20, UiStyle.MUTED)
		hint.text = note
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(hint)


## Linha que pode ser tocada. `state`: "escolhido", "normal", "concluido", "bloqueado" ou
## "bloqueado_foco" (bloqueado, mas é o que o resumo mostra agora). Na 0.8-alpha, os estados
## também mudam a borda e a marca do título, não só a cor do fundo.
func option(group: String, id: String, title: String, detail: String, state: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 88)
	button.text = "%s%s\n%s" % [MARKS.get(state, ""), title, detail]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 22)
	var locked := state.begins_with("bloqueado")
	var color := SELECTED if state == "escolhido" else (LOCKED if locked else NORMAL)
	var border: Color = BORDERS.get(state, Color(1, 1, 1, 0.18))
	for style_name in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(style_name, UiStyle.box(color, border, 2))
	button.add_theme_color_override("font_color", UiStyle.MUTED if locked else UiStyle.TEXT)
	button.pressed.connect(func() -> void: option_pressed.emit(group, id))
	add_child(button)
	_buttons["%s:%s" % [group, id]] = button
	return button


## Linha só de leitura (coleção, bestiário...).
func line(text: String, color: Color = UiStyle.MUTED) -> void:
	var label := UiStyle.label(22, color)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)


func button_for(group: String, id: String) -> Button:
	return _buttons.get("%s:%s" % [group, id])
