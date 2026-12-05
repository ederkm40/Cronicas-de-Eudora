class_name MusicRoomPanel
extends MenuList
## Sala de música (0.11-alpha): a demonstração do sistema de áudio, no menu.
## Toque um estado para ouvir a música dele; tocar outro faz a transição como na partida
## (camadas entrando e saindo na mesma peça, transição cruzada entre peças diferentes,
## continuação de onde parou). Também toca os efeitos sonoros de cada categoria.
## Os volumes ficam em Configurações e valem aqui na hora. Sair da tela para a música.

const STATES := [
	&"exploracao",
	&"combate",
	&"combate_intenso",
	&"chefe",
	&"chefe_furia",
	&"evento",
	&"vitoria",
	&"derrota",
]
## Efeito de exemplo de cada categoria do SoundBank.
const SAMPLES := {
	&"ataque": &"golpe",
	&"magia": &"magia",
	&"impacto": &"explosao",
	&"inimigo": &"abate",
	&"chefe": &"chefe",
	&"coleta": &"orbe",
	&"bau": &"bau",
	&"evolucao": &"evolucao",
	&"evento": &"fenda",
	&"interface": &"ui_confirmar",
	&"vitoria": &"vitoria",
	&"derrota": &"derrota",
	&"regiao": &"sino",
}

var sounds: SoundBank
var director: MusicDirector
var _status: Label
var _built := false


func _ready() -> void:
	sounds = SoundBank.new()
	add_child(sounds)
	option_pressed.connect(_on_option)
	visibility_changed.connect(_on_visibility)


func refresh() -> void:
	director = MusicDirector.ensure(get_tree())
	if _built:
		_update_status()
		return
	_built = true
	remove_child(sounds)  # clear() apaga os filhos; o banco de sons fica
	clear()
	add_child(sounds)
	section(
		"Como usar",
		(
			"Toque num estado para ouvir a música. Troque de estado para ouvir as transições:"
			+ " na mesma peça (exploração, combate, combate intenso) as camadas entram e saem"
			+ " sem reiniciar; entre peças há uma transição cruzada, e a peça volta de onde"
			+ " parou. Vitória e derrota tocam uma vez e travam a música até você tocar em"
			+ " Parar. Os volumes de música, efeitos e interface estão em Configurações."
		)
	)
	_status = UiStyle.label(22, UiStyle.TEXT)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)
	section("Música", "Composta para o jogo e gerada por código, sem arquivos de áudio.")
	var states: Dictionary = director.data.get("estados", {})
	for id: StringName in STATES:
		var info: Dictionary = states.get(String(id), {})
		var piece: Dictionary = director.data.get("pecas", {}).get(String(info.get("peca", "")), {})
		var detail := (
			"%s · camadas: %s"
			% [piece.get("nome", ""), ", ".join(PackedStringArray(info.get("camadas", [])))]
		)
		option("estado", String(id), String(info.get("nome", id)), detail, "normal")
	option("controle", "parar", "Parar a música", "Saída suave; solta a trava", "normal")
	section("Efeitos sonoros", "Um exemplo de cada categoria.")
	for category: StringName in SAMPLES:
		option(
			"efeito",
			String(category),
			String(SoundBank.CATEGORIES.get(category, category)),
			"Toca: %s" % SAMPLES[category],
			"normal"
		)
	_update_status()


func _process(_delta: float) -> void:
	if is_visible_in_tree() and _status != null:
		_update_status()


func _update_status() -> void:
	if director == null or _status == null:
		return
	var text := ""
	if not director.is_idle():
		text = "Gerando a música: %d%%. " % int(director.render_progress() * 100.0)
	if director.state == &"":
		text += "Nada tocando."
	else:
		var info: Dictionary = director.data.estados.get(String(director.state), {})
		text += "Tocando: %s" % info.get("nome", director.state)
		if director.locked:
			text += " (travado: toque em Parar)"
		var layers := director.layers_on()
		if not layers.is_empty():
			text += " · camadas: %s" % ", ".join(PackedStringArray(layers))
	_status.text = text


func _on_option(group: String, id: String) -> void:
	sounds.play(&"ui_clique")
	match group:
		"estado":
			director.request(StringName(id))
		"controle":
			director.stop_music(1.0)
		"efeito":
			sounds.play(SAMPLES[StringName(id)])
	_update_status()


func _on_visibility() -> void:
	if not is_visible_in_tree() and director != null and director.state != &"":
		director.stop_music(0.8)


func status_text() -> String:
	return _status.text if _status else ""
