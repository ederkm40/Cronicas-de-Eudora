class_name Hud
extends Control
## Interface da partida. 0.7-alpha: arranjo responsivo (UiLayout) para celular em pé, celular
## deitado, tablet e computador, reorganizado e não só reduzido.
##
## - Em cima, num painel translúcido: pausa, vida (com números), nível e experiência, tempo e
##   abates. Em pé, tudo em duas linhas compactas; deitado, um bloco à esquerda e o tempo à
##   direita, com a barra do chefe no meio.
## - Barra do chefe destacada (nome, fase em texto e porcentagem), sem cobrir nada.
## - Evento em andamento com barra de progresso.
## - Arsenal em ícones compactos (ArsenalStrip); tocar abre os detalhes (BuildDetailsPanel).
## - Avisos no meio da tela com quebra de linha, largura limitada e até 3 de uma vez: um aviso
##   novo não apaga o anterior antes do tempo de leitura.
## - Rodapé: recurso da classe e esquiva. FPS e inimigos só com a opção de depuração.
## O fim da partida fica em ResultsScreen.

signal pause_requested
signal details_requested

const MAX_COLUMN_WIDTH := 720
const LANDSCAPE_BLOCK := 540.0  ## Largura do bloco de vida/arsenal na tela deitada.
const BANNER_MAX := 3
const BANNER_MIN_SECONDS := 2.0
const HP_COLOR := Color(0.85, 0.25, 0.3)
const XP_COLOR := Color(0.35, 0.95, 1.0)
const BOSS_COLOR := Color(0.9, 0.3, 0.75)

var mode := UiLayout.Mode.PHONE_PORTRAIT
var wide := false  ## Tela deitada: o chefe vai para o meio da linha de cima.
var forced_mode := -1  ## Testes: força um modo (-1 = pelo tamanho da tela).
var message_multiplier := 1.0  ## "Mensagens longas" nas configurações.
var high_contrast := false
var arsenal: ArsenalStrip  ## Ícones das armas (tocar abre os detalhes).

var _margin: MarginContainer
var _column: VBoxContainer
var _top_panel: PanelContainer
var _top_row: HBoxContainer
var _pause_button: Button
var _vitals: VBoxContainer
var _hp_bar: ProgressBar
var _hp_text: Label
var _level_label: Label
var _xp_bar: ProgressBar
var _boss_slot: VBoxContainer  ## Lugar do chefe no meio da linha de cima (tela deitada).
var _clock: VBoxContainer
var _time_label: Label
var _kills_label: Label
var _boss_box: PanelContainer
var _boss_name: Label
var _boss_bar: ProgressBar
var _boss_text: Label
var _event_box: HBoxContainer
var _event_label: Label
var _event_bar: ProgressBar
var _banner_panel: PanelContainer
var _banner: Label
var _banners: Array[Dictionary] = []  ## [{text, time}]
var _footer: HFlowContainer
var _class_label: Label
var _class_bar: ProgressBar
var _dodge_label: Label
var _dodge_bar: ProgressBar
var _debug: Label
var _weapons_text := ""
var _left_handed := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_margin)
	_column = _vbox(10)
	_margin.add_child(_column)
	_build_top()
	_build_boss()
	_event_box = HBoxContainer.new()
	_event_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_box.add_theme_constant_override("separation", 10)
	_event_box.visible = false
	_column.add_child(_event_box)
	_event_label = _make_label(24)
	_event_label.add_theme_color_override("font_color", Color(0.85, 0.72, 1.0))
	_event_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_event_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_event_box.add_child(_event_label)
	_event_bar = _make_bar(Color(0.75, 0.55, 1.0), 12)
	_event_bar.custom_minimum_size.x = 140
	_event_bar.max_value = 1.0
	_event_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_event_box.add_child(_event_bar)
	arsenal = ArsenalStrip.new()
	arsenal.details_requested.connect(func() -> void: details_requested.emit())
	_column.add_child(arsenal)
	_build_banner()
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(spacer)
	_build_footer()
	_debug = _make_label(20)
	_debug.modulate = Color(1, 1, 1, 0.7)
	_debug.visible = false
	_column.add_child(_debug)
	get_viewport().size_changed.connect(relayout)
	relayout()


func _build_top() -> void:
	_top_panel = PanelContainer.new()
	_top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(_top_panel)
	_top_row = HBoxContainer.new()
	_top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_row.add_theme_constant_override("separation", 12)
	_top_panel.add_child(_top_row)
	_pause_button = UiStyle.button("II", 30, 72)
	_pause_button.custom_minimum_size.x = 88
	_pause_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pause_button.pressed.connect(func() -> void: pause_requested.emit())
	_top_row.add_child(_pause_button)
	_vitals = _vbox(6)
	_vitals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vitals.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_row.add_child(_vitals)
	_hp_bar = _make_bar(HP_COLOR, 30)
	_vitals.add_child(_hp_bar)
	_hp_text = _make_label(20)
	_hp_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_bar.add_child(_hp_text)
	var xp_row := HBoxContainer.new()
	xp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_row.add_theme_constant_override("separation", 8)
	_vitals.add_child(xp_row)
	_level_label = _make_label(22)
	_level_label.custom_minimum_size = Vector2(76, 0)
	xp_row.add_child(_level_label)
	_xp_bar = _make_bar(XP_COLOR, 14)
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xp_row.add_child(_xp_bar)
	_boss_slot = _vbox(0)
	_boss_slot.alignment = BoxContainer.ALIGNMENT_CENTER
	_boss_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_slot.visible = false
	_top_row.add_child(_boss_slot)
	_clock = _vbox(0)
	_clock.alignment = BoxContainer.ALIGNMENT_CENTER
	_clock.custom_minimum_size = Vector2(118, 0)
	_top_row.add_child(_clock)
	_time_label = _make_label(30)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.add_child(_time_label)
	_kills_label = _make_label(20)
	_kills_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.add_child(_kills_label)


func _build_boss() -> void:
	_boss_box = PanelContainer.new()
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_box.visible = false
	_column.add_child(_boss_box)
	var stack := _vbox(4)
	_boss_box.add_child(stack)
	_boss_name = _make_label(24)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name.add_theme_color_override("font_color", UiStyle.GOLD)
	_boss_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	stack.add_child(_boss_name)
	_boss_bar = _make_bar(BOSS_COLOR, 26)
	_boss_bar.max_value = 1.0
	stack.add_child(_boss_bar)
	_boss_text = _make_label(20)
	_boss_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_bar.add_child(_boss_text)


func _build_banner() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_banner_panel.visible = false
	_column.add_child(_banner_panel)
	_banner = _make_label(28)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	_banner_panel.add_child(_banner)


func _build_footer() -> void:
	# Duas peças que quebram de linha se a tela for estreita (nunca passam da borda).
	_footer = HFlowContainer.new()
	_footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_footer.alignment = FlowContainer.ALIGNMENT_END
	_footer.add_theme_constant_override("h_separation", 22)
	_footer.add_theme_constant_override("v_separation", 6)
	_column.add_child(_footer)
	# Recurso da classe (0.6): à esquerda da esquiva; só aparece com classe.
	var class_box := HBoxContainer.new()
	class_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	class_box.add_theme_constant_override("separation", 8)
	_footer.add_child(class_box)
	_class_label = _make_label(20)
	_class_label.visible = false
	class_box.add_child(_class_label)
	_class_bar = _make_bar(Color(0.7, 0.5, 1.0), 12)
	_class_bar.custom_minimum_size = Vector2(110, 12)
	_class_bar.max_value = 1.0
	_class_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_class_bar.visible = false
	class_box.add_child(_class_bar)
	var dodge_box := HBoxContainer.new()
	dodge_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dodge_box.add_theme_constant_override("separation", 8)
	_footer.add_child(dodge_box)
	_dodge_label = _make_label(20)
	dodge_box.add_child(_dodge_label)
	_dodge_bar = _make_bar(Color(0.5, 1.0, 1.0), 12)
	_dodge_bar.custom_minimum_size = Vector2(90, 12)
	_dodge_bar.max_value = 1.0
	_dodge_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dodge_box.add_child(_dodge_bar)


# ---------------------------------------------------------------- arranjo


## Refaz o arranjo para o tamanho atual da tela (chamado sozinho quando a tela muda).
func relayout() -> void:
	if _margin == null:
		return
	var area := get_viewport().get_visible_rect().size
	if forced_mode >= 0:
		mode = forced_mode as UiLayout.Mode
	else:
		mode = UiLayout.current_mode(get_window())
	wide = area.x > area.y * 1.05
	var safe := UiLayout.safe_margins(get_window())
	var side := maxf(safe[0], safe[2])
	if not wide:
		side = maxf(side, (area.x - MAX_COLUMN_WIDTH) * 0.5)
	_margin.add_theme_constant_override("margin_left", int(maxf(safe[0], side)))
	_margin.add_theme_constant_override("margin_right", int(maxf(safe[2], side)))
	_margin.add_theme_constant_override("margin_top", int(safe[1]))
	_margin.add_theme_constant_override("margin_bottom", int(safe[3]))
	var inner := area.x - maxf(safe[0], side) - maxf(safe[2], side)
	_place_boss(wide)
	_place_banner(wide)
	var block := minf(inner, LANDSCAPE_BLOCK) if wide else inner
	for c: Control in [_event_box, arsenal]:
		c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if wide else Control.SIZE_FILL
		c.custom_minimum_size.x = block if c == _event_box else 0.0
	arsenal.fit_width(block)
	_banner.custom_minimum_size.x = 0
	_banner_panel.custom_minimum_size.x = 0
	var banner_width := minf(inner, 620.0)
	_banner.custom_minimum_size.x = minf(banner_width - 24.0, 560.0)
	_apply_panel_styles()


## Na tela deitada a barra do chefe vai para o meio da linha de cima; em pé, fica embaixo dela.
func _place_boss(wide: bool) -> void:
	var parent := _boss_box.get_parent()
	if wide and parent != _boss_slot:
		parent.remove_child(_boss_box)
		_boss_slot.add_child(_boss_box)
	elif not wide and parent != _column:
		parent.remove_child(_boss_box)
		_column.add_child(_boss_box)
		_column.move_child(_boss_box, 1)
	_boss_slot.visible = wide
	_boss_slot.custom_minimum_size.x = 0.0


## Deitado, os avisos vão para o meio da linha de cima (embaixo do chefe), longe do personagem,
## que fica no centro da tela; em pé, ficam embaixo do arsenal.
func _place_banner(is_wide: bool) -> void:
	var target: Container = _boss_slot if is_wide else _column
	if _banner_panel.get_parent() != target:
		_banner_panel.reparent(target)
		if not is_wide:
			_column.move_child(_banner_panel, arsenal.get_index() + 1)
	_banner.add_theme_font_size_override("font_size", 20 if is_wide else 28)


func _apply_panel_styles() -> void:
	var alpha := 0.86 if high_contrast else 0.5
	var top := UiStyle.box(Color(0.04, 0.03, 0.07, alpha), Color(1, 1, 1, 0.18), 1)
	top.set_content_margin_all(8)
	_top_panel.add_theme_stylebox_override("panel", top)
	var boss := UiStyle.box(Color(0.08, 0.02, 0.08, maxf(alpha, 0.7)), UiStyle.GOLD, 2)
	boss.set_content_margin_all(6)
	_boss_box.add_theme_stylebox_override("panel", boss)
	var banner := UiStyle.box(Color(0.03, 0.02, 0.06, maxf(alpha, 0.66)), Color(1, 0.85, 0.45), 1)
	banner.set_content_margin_all(10)
	_banner_panel.add_theme_stylebox_override("panel", banner)
	var outline := 10 if high_contrast else 6
	for label in find_children("*", "Label", true, false):
		(label as Label).add_theme_constant_override("outline_size", outline)


## Opções de acessibilidade: {"contraste": bool, "depuracao": bool, "mensagens": float}.
func set_accessibility(options: Dictionary) -> void:
	high_contrast = bool(options.get("contraste", false))
	arsenal.high_contrast = high_contrast
	arsenal.set_entries(arsenal.entries)
	_debug.visible = bool(options.get("depuracao", false))
	message_multiplier = float(options.get("mensagens", 1.0))
	_apply_panel_styles()


## Retângulos que não viram joystick: o botão de pausa e o arsenal.
func touch_blocked_rects() -> Array[Rect2]:
	return [_pause_button.get_global_rect(), arsenal.get_global_rect()]


## Controles visíveis que importam para os testes de tela: nome -> Control.
func key_controls() -> Dictionary:
	var out := {
		"topo": _top_panel,
		"pausa": _pause_button,
		"vida": _hp_bar,
		"xp": _xp_bar,
		"tempo": _clock,
		"arsenal": arsenal,
		"rodape": _footer,
	}
	if _boss_box.is_visible_in_tree():
		out["chefe"] = _boss_box
	if _event_box.visible:
		out["evento"] = _event_box
	if _banner_panel.visible:
		out["aviso"] = _banner_panel
	if _debug.visible:
		out["depuracao"] = _debug
	return out


# ---------------------------------------------------------------- dados


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"hud", clock)


func _tick(delta: float) -> void:
	if _banners.is_empty():
		return
	var changed := false
	for i in range(_banners.size() - 1, -1, -1):
		if float(_banners[i].time) <= 0.0:
			continue  # 0 = fica até o próximo aviso
		_banners[i].time = float(_banners[i].time) - delta
		if float(_banners[i].time) <= 0.0:
			_banners.remove_at(i)
			changed = true
	if changed:
		_refresh_banner()


func _make_bar(color: Color, height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, height)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(6)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(1, 1, 1, 0.14)
	back.border_color = Color(1, 1, 1, 0.25)
	back.set_border_width_all(1)
	back.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	return bar


func _make_label(font_size: int) -> Label:
	var label := UiStyle.label(font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _vbox(separation: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", separation)
	return box


func update_stats(
	elapsed: float,
	kills: int,
	hp: float,
	max_hp: float,
	enemy_count: int,
	level: int = 1,
	xp: int = 0,
	xp_needed: int = 1
) -> void:
	_time_label.text = format_time(elapsed)
	_kills_label.text = "%d abates" % kills
	_hp_bar.max_value = max_hp
	_hp_bar.value = hp
	_hp_text.text = "%d / %d" % [ceili(maxf(hp, 0.0)), int(max_hp)]
	_level_label.text = "Nv %d" % level
	_xp_bar.max_value = xp_needed
	_xp_bar.value = xp
	if _debug.visible:
		_debug.text = "FPS %d · Inimigos %d" % [Engine.get_frames_per_second(), enemy_count]


## Fração de uma barra: "xp" ou "chefe" (-1 se a do chefe está escondida).
func bar_ratio(which: String) -> float:
	if which == "chefe":
		return _boss_bar.value if _boss_box.visible else -1.0
	return _xp_bar.value / _xp_bar.max_value


## Espelha a interface para canhotos: pausa do lado direito, rodapé do lado esquerdo.
func set_left_handed(left: bool) -> void:
	_left_handed = left
	_top_row.move_child(_pause_button, _top_row.get_child_count() - 1 if left else 0)
	_top_row.move_child(_clock, 0 if left else _top_row.get_child_count() - 1)
	for label: Label in [_time_label, _kills_label]:
		label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_RIGHT
		)
	_footer.alignment = FlowContainer.ALIGNMENT_BEGIN if left else FlowContainer.ALIGNMENT_END


func pause_button() -> Button:
	return _pause_button


## Evento em andamento. `progress` de 0 a 1 mostra a barra; negativo esconde.
func set_event(text: String, progress: float = -1.0) -> void:
	_event_label.text = text
	_event_box.visible = text != ""
	_event_bar.visible = progress >= 0.0
	_event_bar.value = clampf(progress, 0.0, 1.0)


func event_text() -> String:
	return _event_label.text


## Arsenal: [{id, short, name, level, max, evolved, color}]. Guarda também o texto completo.
func set_weapons(list: Array[Dictionary]) -> void:
	var names: Array[String] = []
	for entry in list:
		var text := String(entry.name)
		if not entry.evolved and int(entry.max) > 1:
			text += " %d" % int(entry.level)
		names.append(text)
	_weapons_text = " · ".join(names)
	arsenal.set_entries(list)
	relayout()


## Nomes e níveis das armas em texto (detalhes, leitores de tela e testes).
func weapons_text() -> String:
	return _weapons_text


## Barra de vida do chefe. `ratio` de 0 a 1.
func set_boss(visible_bar: bool, ratio: float = 1.0, title: String = "") -> void:
	_boss_box.visible = visible_bar
	_boss_bar.value = ratio
	_boss_name.text = title
	_boss_text.text = "%d%%" % ceili(clampf(ratio, 0.0, 1.0) * 100.0)


func boss_bar_visible() -> bool:
	return _boss_box.visible


## Aviso no meio da tela por alguns segundos (0 = fica até o próximo aviso). Fica no mínimo
## `BANNER_MIN_SECONDS` (vezes a opção "mensagens longas") e não apaga os anteriores: até
## `BANNER_MAX` avisos aparecem juntos, o mais novo em cima.
func show_banner(text: String, seconds: float = 3.0) -> void:
	_banners = _banners.filter(
		func(b: Dictionary) -> bool: return float(b.time) > 0.0 and b.text != text
	)
	var time := 0.0
	if seconds > 0.0:
		time = maxf(seconds, BANNER_MIN_SECONDS) * message_multiplier
	_banners.push_front({"text": text, "time": time})
	while _banners.size() > BANNER_MAX:
		_banners.pop_back()
	_refresh_banner()


func _refresh_banner() -> void:
	var lines: Array[String] = []
	for b in _banners:
		lines.append(String(b.text))
	_banner.text = "\n".join(lines)
	_banner_panel.visible = not lines.is_empty()


func banner_text() -> String:
	return _banner.text


## Medidor do recurso da classe (Sobrecarga, Fé, Combo...). Sem classe, fica escondido.
## O texto diz o estado ("pronta") para não depender só da cor.
func set_class_meter(shown: bool, ratio: float, text: String, color: Color) -> void:
	_class_bar.visible = shown
	_class_label.visible = shown
	if not shown:
		return
	_class_bar.value = ratio
	_class_label.text = text
	_class_label.modulate = Color(1, 1, 1, 1.0 if ratio >= 1.0 else 0.8)
	var fill := _class_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		fill.bg_color = color


func class_meter_ratio() -> float:
	return _class_bar.value if _class_bar.visible else -1.0


## 1 = esquiva pronta.
func set_dodge(charge: float) -> void:
	_dodge_bar.value = charge
	_dodge_label.text = "Esquiva pronta" if charge >= 1.0 else "Esquiva"
	_dodge_label.modulate = Color(0.6, 1.0, 1.0) if charge >= 1.0 else Color(1, 1, 1, 0.65)


static func format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [total / 60, total % 60]
