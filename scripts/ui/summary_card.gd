class_name SummaryCard
extends PanelContainer
## Cartão de resumo no alto das telas de Personagens e Missões (0.8-alpha). Mostra o que
## `SelectionInfo` devolve; a borda e a faixa de estado mudam com o estado (escolhido,
## disponível, concluído, bloqueado). O botão de ação só aparece quando há o que fazer
## (por exemplo, desbloquear uma classe com Ecos).

signal action_pressed(id: String)

const STATE_TEXT := {
	"escolhido": "✔ ESCOLHIDO",
	"disponivel": "DISPONÍVEL",
	"concluido": "✔ CONCLUÍDA",
	"bloqueado": "BLOQUEADO",
}
const STATE_COLOR := {
	"escolhido": UiStyle.GOLD,
	"disponivel": UiStyle.ACCENT,
	"concluido": Color(0.55, 0.9, 0.55),
	"bloqueado": UiStyle.MUTED,
}
const BACKGROUND := {
	"escolhido": Color(0.2, 0.16, 0.1, 0.95),
	"disponivel": Color(0.1, 0.12, 0.18, 0.95),
	"concluido": Color(0.1, 0.16, 0.11, 0.95),
	"bloqueado": Color(0.08, 0.08, 0.1, 0.95),
}

var info: Dictionary = {}
var _title: Label
var _subtitle: Label
var _state: Label
var _lines: VBoxContainer
var _action: Button


func _init() -> void:
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	add_child(body)
	_state = UiStyle.label(22, UiStyle.GOLD)
	body.add_child(_state)
	_title = UiStyle.label(34)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_title)
	_subtitle = UiStyle.label(24, UiStyle.GOLD)
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_subtitle)
	_lines = VBoxContainer.new()
	_lines.add_theme_constant_override("separation", 4)
	body.add_child(_lines)
	_action = UiStyle.button("", 26, 88, UiStyle.Kind.PRIMARY)
	_action.visible = false
	_action.pressed.connect(func() -> void: action_pressed.emit(String(info.get("id", ""))))
	body.add_child(_action)


func show_info(p_info: Dictionary) -> void:
	info = p_info
	var state := String(info.get("estado", "disponivel"))
	add_theme_stylebox_override(
		"panel", UiStyle.box(BACKGROUND.get(state, BACKGROUND.disponivel), STATE_COLOR[state], 3)
	)
	_state.text = STATE_TEXT.get(state, "")
	_state.add_theme_color_override("font_color", STATE_COLOR.get(state, UiStyle.TEXT))
	_title.text = String(info.get("titulo", ""))
	_subtitle.text = String(info.get("subtitulo", ""))
	for child in _lines.get_children():
		_lines.remove_child(child)
		child.queue_free()
	for line: String in info.get("linhas", []):
		var first := _lines.get_child_count() == 0
		var label := UiStyle.label(22, UiStyle.TEXT if first else UiStyle.MUTED)
		label.text = line
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lines.add_child(label)
	_action.text = String(info.get("acao", ""))
	_action.visible = _action.text != ""


func action_button() -> Button:
	return _action


## Todo o texto do cartão (para testes e para a ponte de QA).
func text() -> String:
	var parts: Array[String] = [_state.text, _title.text, _subtitle.text]
	for label: Label in _lines.get_children():
		parts.append(label.text)
	if _action.visible:
		parts.append(_action.text)
	return "\n".join(parts)
