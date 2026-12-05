class_name SettingsPanel
extends VBoxContainer
## Lista de configurações (GameSettings), usada na pausa e no menu. Cada botão troca o valor
## ao ser tocado, salva na hora e emite `settings_changed`. Como as duas telas leem e gravam
## o mesmo arquivo, o que muda num lugar vale no outro.
## Volumes (0.11-alpha): cada um tem "−", o valor em % e "+", com botões do tamanho do polegar.
## O botão do meio também passa para o próximo valor (de 100% volta a 0%).

signal settings_changed

const LABELS := {
	"mao": "Mão",
	"joystick_modo": "Joystick",
	"joystick_tamanho": "Tamanho do joystick",
	"joystick_altura": "Altura do joystick fixo",
	"som": "Som",
	"volume_musica": "Volume da música",
	"volume_efeitos": "Volume dos efeitos",
	"volume_interface": "Volume da interface",
	"tremor": "Tremor de tela",
	"numeros_dano": "Números de dano",
	"escala_interface": "Tamanho da interface",
	"alto_contraste": "Alto contraste",
	"efeitos_reduzidos": "Efeitos reduzidos",
	"mensagens": "Avisos na tela",
	"depuracao": "FPS e inimigos",
}
const VALUE_NAMES := {
	"destro": "Destro",
	"canhoto": "Canhoto",
	"flutuante": "Flutuante",
	"fixo": "Fixo",
	"pequeno": "Pequeno",
	"medio": "Médio",
	"grande": "Grande",
	"baixa": "Baixa",
	"media": "Média",
	"alta": "Alta",
	"pequena": "Pequena",
	"normal": "Normal",
	"maxima": "Máxima",
	"normais": "Normais",
	"longas": "Mais longos",
}

var settings: GameSettings:
	set(value):
		settings = value
		refresh()
var _buttons := {}  ## chave -> botão
var _steppers := {}  ## volume -> [botão "−", botão "+"]
var _grid: GridContainer


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	_grid = GridContainer.new()
	_grid.columns = 1
	_grid.add_theme_constant_override("h_separation", 28)
	_grid.add_theme_constant_override("v_separation", 12)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_grid)
	for key in LABELS:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := UiStyle.label(26)
		name_label.text = LABELS[key]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(name_label)
		var button := UiStyle.button("", 24, 72)
		button.custom_minimum_size.x = 180
		button.pressed.connect(_toggle.bind(key))
		if GameSettings.VOLUME_KEYS.has(key):
			button.custom_minimum_size.x = 104
			var less := _step_button("−", key, -1)
			var more := _step_button("+", key, 1)
			row.add_child(less)
			row.add_child(button)
			row.add_child(more)
			_steppers[key] = [less, more]
		else:
			row.add_child(button)
		_grid.add_child(row)
		_buttons[key] = button
	refresh()


## Duas colunas na tela deitada (0.7-alpha): as opções cabem sem rolar tanto.
func set_columns(count: int) -> void:
	if _grid:
		_grid.columns = maxi(1, count)


func option_button(key: String) -> Button:
	return _buttons.get(key)


## Botões "−" (direction -1) e "+" (direction 1) de um volume.
func step_button(key: String, direction: int) -> Button:
	var pair: Array = _steppers.get(key, [])
	if pair.is_empty():
		return null
	return pair[0] if direction < 0 else pair[1]


func _step_button(text: String, key: String, direction: int) -> Button:
	var button := UiStyle.button(text, 30, 72)
	button.custom_minimum_size.x = 72
	button.pressed.connect(_step.bind(key, direction))
	return button


func _step(key: String, direction: int) -> void:
	if settings == null:
		return
	settings.adjust_volume(key, direction)
	settings.save()
	refresh()
	settings_changed.emit()


## Mostra os valores atuais (chame depois de outra tela mudar o arquivo).
func refresh() -> void:
	if settings == null or _buttons.is_empty():
		return
	for key in _buttons:
		var value: Variant = settings.values[key]
		var text := str(VALUE_NAMES.get(value, str(value)))
		if value is bool:
			text = "Ligado" if value else "Desligado"
		if GameSettings.VOLUME_KEYS.has(key):
			text = "%d%%" % int(value)
			_steppers[key][0].disabled = int(value) <= 0
			_steppers[key][1].disabled = int(value) >= 100
		_buttons[key].text = text
	var fixed: bool = settings.values.joystick_modo == "fixo"
	_buttons["joystick_altura"].disabled = not fixed


func _toggle(key: String) -> void:
	if settings == null:
		return
	settings.cycle(key)
	settings.save()
	refresh()
	settings_changed.emit()
