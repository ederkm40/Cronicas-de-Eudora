class_name MusicaNativa
extends Node
## Alternativa própria para música, só com recursos do Godot: dois AudioStreamPlayer
## que se alternam, com transição suave (crossfade) por Tween. É o mínimo que o jogo
## precisaria para ter música sem depender de addon.

const MUDO_DB := -80.0

var bus := "Master"
var _players: Array[AudioStreamPlayer] = []
var _ativo := 0
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = bus
		p.volume_db = MUDO_DB
		add_child(p)
		_players.append(p)


## Troca para `faixa` em `transicao` segundos (0 = troca seca). A mesma faixa não reinicia.
func tocar(faixa: AudioStream, transicao: float = 0.0) -> void:
	var atual := _players[_ativo]
	if atual.playing and atual.stream == faixa:
		return
	var proximo := _players[1 - _ativo]
	_ativo = 1 - _ativo
	proximo.stream = faixa
	proximo.volume_db = MUDO_DB if transicao > 0.0 else 0.0
	proximo.play()
	if _tween:
		_tween.kill()
	if transicao <= 0.0:
		atual.stop()
		return
	_tween = create_tween().set_parallel()
	_tween.tween_property(proximo, "volume_db", 0.0, transicao).set_ease(Tween.EASE_OUT)
	_tween.tween_property(atual, "volume_db", MUDO_DB, transicao).set_ease(Tween.EASE_IN)
	_tween.chain().tween_callback(atual.stop)


func parar(transicao: float = 0.5) -> void:
	var atual := _players[_ativo]
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(atual, "volume_db", MUDO_DB, maxf(transicao, 0.01))
	_tween.tween_callback(atual.stop)


func volumes() -> Array:
	return [_players[0].volume_db, _players[1].volume_db]


func tocando() -> int:
	return int(_players[0].playing) + int(_players[1].playing)
