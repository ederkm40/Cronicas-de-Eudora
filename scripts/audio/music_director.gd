class_name MusicDirector
extends Node
## Música adaptativa (0.11-alpha). Um nó só, persistente (filho da raiz, sobrevive à troca
## de cena), que gera as peças de `data/musica.json` aos poucos (MusicSynth) e toca o
## estado pedido: exploração, combate, combate intenso, chefe (e fúria), evento especial,
## vitória e derrota.
##
## - Dois "decks" (AudioStreamPlayer no barramento Musica): trocar de peça faz uma transição
##   cruzada suave; a peça que sai guarda a posição e, ao voltar, continua de onde parou.
## - Mesmo peça, outro estado (ex.: exploração -> combate): só as camadas mudam de volume,
##   sem reiniciar nada.
## - Prioridade: vitória e derrota travam a música até `release()`; pedidos de prioridade
##   menor são ignorados enquanto isso.
## - Pedir o estado que já toca não faz nada (nunca toca em dobro).
## - Pausa: a música abaixa (`set_ducked`), sem parar.
## - Peças ainda não geradas: o pedido fica guardado e começa quando ficar pronta.
## Os players são fixos (2 decks); nenhum é criado depois.

signal state_changed(state: StringName)

const NODE_NAME := "DiretorDeMusica"
const DATA := "res://data/musica.json"
const SILENT_DB := -60.0
const DUCK_DB := -10.0
const LOCKED_PRIORITY := 100
const GENERATION_ORDER: Array[String] = ["trilha", "derrota", "vitoria", "evento", "chefe"]

## Peças já geradas (id -> MusicSynth pronto), guardadas entre partidas.
static var _ready_pieces := {}
static var _instance: MusicDirector

@export var crossfade := 2.0  ## Segundos da transição entre peças.
@export var layer_fade := 1.5  ## Segundos para uma camada entrar ou sair.
@export var stinger_fade := 0.4  ## Saída rápida da música quando entra vitória/derrota.
@export var render_budget_usec := 8000  ## Tempo por quadro para gerar música.
## Enquanto um estado pedido espera a peça ficar pronta (o jogador está sem música), a
## geração usa pelo menos este orçamento por quadro (0.12).
@export var pending_budget_usec := 6000

var state := &""  ## Estado atual (ou pedido e esperando a peça ficar pronta).
var piece := &""  ## Peça tocando agora.
var locked := false
var ducked := false
var data := {}
var transitions := 0  ## Trocas de peça feitas (testes).

var _decks: Array[AudioStreamPlayer] = []
var _active := 0
var _positions := {}  ## peça -> posição (s) onde parou
var _layers_on := {}  ## camada -> bool (peça atual)
var _queue: Array[StringName] = []
var _job: MusicSynth
var _pending := &""  ## Estado esperando a peça ficar pronta.
var _duck: AudioEffectAmplify
var _tweens := {}


## O diretor da árvore (cria se não existir). Fica na raiz, fora das cenas.
static func ensure(tree: SceneTree) -> MusicDirector:
	var found := find(tree)
	if found != null:
		return found
	var director := MusicDirector.new()
	director.name = NODE_NAME
	_instance = director
	director._setup()
	tree.root.add_child.call_deferred(director)  # a raiz pode estar ocupada montando a cena
	return director


static func find(tree: SceneTree) -> MusicDirector:
	if is_instance_valid(_instance) and not _instance.is_queued_for_deletion():
		return _instance
	if tree == null or tree.root == null:
		return null
	_instance = tree.root.get_node_or_null(NODE_NAME) as MusicDirector
	return _instance


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_setup()


func _setup() -> void:
	if not _decks.is_empty():
		return
	AudioBuses.ensure()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	data = parsed if parsed is Dictionary else {}
	for i in 2:
		var deck := AudioStreamPlayer.new()
		deck.bus = AudioBuses.MUSIC
		deck.volume_db = SILENT_DB
		add_child(deck)
		_decks.append(deck)
	_ensure_duck()
	# Ordem de geração: o tema das partidas primeiro; depois derrota e vitória (curtas e
	# podem ser pedidas cedo, se o herói cair logo); evento e chefe só aparecem depois de
	# alguns minutos de partida (0.12).
	for id in GENERATION_ORDER:
		if data.get("pecas", {}).has(id) and not _ready_pieces.has(StringName(id)):
			_queue.append(StringName(id))


func _ensure_duck() -> void:
	var bus := AudioServer.get_bus_index(AudioBuses.MUSIC)
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectAmplify:
			_duck = AudioServer.get_bus_effect(bus, i)
			return
	_duck = AudioEffectAmplify.new()
	AudioServer.add_bus_effect(bus, _duck)


func _process(_delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(_delta)
	SystemTimings.end(&"audio", clock)


func _tick(_delta: float) -> void:
	if _job == null and not _queue.is_empty():
		var id: StringName = _queue.pop_front()
		_job = MusicSynth.new(String(id), data.pecas[String(id)])
	if _job != null and _job.step(current_budget_usec()):
		_ready_pieces[StringName(_job.id)] = _job
		_job = null
		if _pending != &"" and is_ready(_piece_of(_pending)):
			var waiting := _pending
			_pending = &""
			state = &""
			request(waiting)


## Pede um estado (ver "estados" em data/musica.json). Retorna false se foi ignorado.
func request(new_state: StringName) -> bool:
	var info: Dictionary = data.get("estados", {}).get(String(new_state), {})
	if info.is_empty():
		return false
	var priority := int(info.get("prioridade", 0))
	if locked and priority < LOCKED_PRIORITY:
		return false
	if new_state == state:
		return true
	var target := StringName(info.peca)
	state = new_state
	state_changed.emit(new_state)
	if not is_ready(target):
		_pending = new_state
		_prioritize(target)
		return true
	_pending = &""
	var layers: Array = info.get("camadas", [])
	var stinger: bool = not bool(data.pecas[String(target)].get("laco", true))
	if stinger:
		locked = true
	if target == piece and _decks[_active].playing:
		_set_layers(layers, layer_fade)
	else:
		_switch_piece(target, layers, stinger)
	return true


## Para a música (com transição) e solta a trava de vitória/derrota.
func stop_music(fade: float = 1.0) -> void:
	release()
	_remember_position()
	state = &""
	_pending = &""
	piece = &""
	for deck in _decks:
		_fade_deck(deck, SILENT_DB, fade, true)


## Solta a trava de vitória/derrota (nova partida).
func release() -> void:
	locked = false


## Abaixa a música (pausa) ou volta ao normal.
func set_ducked(value: bool) -> void:
	if value == ducked or _duck == null:
		return
	ducked = value
	_kill_tween("duck")
	var tween := create_tween()
	tween.tween_property(_duck, "volume_db", DUCK_DB if value else 0.0, 0.4)
	_tweens["duck"] = tween


## Orçamento de geração deste quadro: o normal, ou mais, se alguém espera a peça.
func current_budget_usec() -> int:
	if _pending != &"":
		return maxi(render_budget_usec, pending_budget_usec)
	return render_budget_usec


func is_ready(id: StringName) -> bool:
	return _ready_pieces.has(id)


## Nada esperando para ser gerado (a medição de desempenho espera por isso).
func is_idle() -> bool:
	return _job == null and _queue.is_empty()


## Gera tudo agora, de uma vez (testes e a sala de música, se o jogador pedir).
func render_all_now() -> void:
	while not is_idle():
		_process(0.0)
		if _job != null:
			_job.step(1000000000)


func render_progress() -> float:
	var total := float(data.get("pecas", {}).size())
	var done := float(_ready_pieces.size())
	if _job != null:
		done += _job.progress()
	return done / maxf(1.0, total)


func piece_info(id: StringName) -> MusicSynth:
	return _ready_pieces.get(id)


func layers_on() -> Array[String]:
	var out: Array[String] = []
	for layer: String in _layers_on:
		if _layers_on[layer]:
			out.append(layer)
	return out


## Volume (dB) da camada na peça tocando agora.
func layer_volume_db(layer: String) -> float:
	var info := piece_info(piece)
	var deck := _decks[_active]
	if info == null or deck.stream == null:
		return SILENT_DB
	var index := info.layers.find(layer)
	if index == -1:
		return SILENT_DB
	return (deck.stream as AudioStreamSynchronized).get_sync_stream_volume(index)


func playing_decks() -> int:
	var total := 0
	for deck in _decks:
		total += int(deck.playing)
	return total


func deck(index: int) -> AudioStreamPlayer:
	return _decks[index]


func active_deck() -> AudioStreamPlayer:
	return _decks[_active]


func saved_position(id: StringName) -> float:
	return float(_positions.get(id, 0.0))


## Volta ao começo: para tudo e esquece posições (testes). As peças geradas ficam.
func reset() -> void:
	for key in _tweens.keys():
		_kill_tween(key)
	for deck in _decks:
		deck.stop()
		deck.volume_db = SILENT_DB
	if _duck:
		_duck.volume_db = 0.0
	state = &""
	piece = &""
	_pending = &""
	locked = false
	ducked = false
	_positions.clear()
	_layers_on.clear()
	transitions = 0


func _piece_of(state_id: StringName) -> StringName:
	return StringName(data.get("estados", {}).get(String(state_id), {}).get("peca", ""))


func _prioritize(id: StringName) -> void:
	if _job != null and StringName(_job.id) == id:
		return
	_queue.erase(id)
	_queue.push_front(id)


func _remember_position() -> void:
	var deck := _decks[_active]
	if piece != &"" and deck.playing:
		var info := piece_info(piece)
		if info != null and info.loop:
			_positions[piece] = deck.get_playback_position()


func _switch_piece(target: StringName, layers: Array, stinger: bool) -> void:
	_remember_position()
	var old := _decks[_active]
	_active = 1 - _active
	var deck := _decks[_active]
	var info := piece_info(target)
	_kill_tween(deck)
	deck.stop()
	deck.stream = info.stream
	piece = target
	transitions += 1
	_layers_on.clear()
	for i in info.layers.size():
		var on := layers.has(info.layers[i])
		_layers_on[info.layers[i]] = on
		info.stream.set_sync_stream_volume(i, 0.0 if on else SILENT_DB)
	var start := 0.0 if stinger else fmod(saved_position(target), info.seconds())
	deck.volume_db = 0.0 if stinger else SILENT_DB
	deck.play(start)
	var fade_out := stinger_fade if stinger else crossfade
	_fade_deck(old, SILENT_DB, fade_out, true)
	if not stinger:
		_fade_deck(deck, 0.0, crossfade, false)


func _set_layers(layers: Array, fade: float) -> void:
	var info := piece_info(piece)
	var stream := _decks[_active].stream as AudioStreamSynchronized
	for i in info.layers.size():
		var layer: String = info.layers[i]
		var on := layers.has(layer)
		if _layers_on.get(layer, false) == on:
			continue
		_layers_on[layer] = on
		var key := "camada:" + layer
		_kill_tween(key)
		var from := stream.get_sync_stream_volume(i)
		var to := 0.0 if on else SILENT_DB
		var tween := create_tween()
		# Em amplitude (não em dB): a entrada e a saída soam lineares.
		tween.tween_method(
			func(v: float) -> void: stream.set_sync_stream_volume(i, linear_to_db(maxf(v, 0.001))),
			db_to_linear(from),
			db_to_linear(to),
			fade
		)
		_tweens[key] = tween


func _fade_deck(deck: AudioStreamPlayer, to_db: float, fade: float, stop_after: bool) -> void:
	_kill_tween(deck)
	if not deck.playing:
		deck.volume_db = to_db
		return
	var tween := create_tween()
	tween.tween_method(
		func(v: float) -> void: deck.volume_db = linear_to_db(maxf(v, 0.001)),
		db_to_linear(deck.volume_db),
		db_to_linear(to_db),
		maxf(0.01, fade)
	)
	if stop_after:
		tween.tween_callback(deck.stop)
	_tweens[deck] = tween


func _kill_tween(key: Variant) -> void:
	var tween: Tween = _tweens.get(key)
	if tween != null and tween.is_valid():
		tween.kill()
	_tweens.erase(key)
