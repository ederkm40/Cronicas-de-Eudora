class_name SoundBank
extends Node
## Efeitos sonoros gerados por código (sem arquivos de áudio externos): cada som é uma onda
## curta sintetizada uma vez ao abrir o jogo e guardada como AudioStreamWAV (16 bits, mono).
## Uma fila pequena de players toca os sons; cada som tem um intervalo mínimo entre repetições,
## para uma horda inteira morrendo não virar ruído. Funciona também na pausa (sons de menu).
##
## No navegador, o áudio só começa depois do primeiro toque ou clique (regra dos navegadores).
##
## 0.11-alpha (SoundBank v2): cada som tem uma categoria (CATEGORY_OF) e toca no barramento
## dela (AudioBuses): os efeitos no "Efeitos", os da interface no "Interface", com filas de
## players separadas e de tamanho fixo (um clique de menu nunca rouba a voz de uma explosão e
## nenhum player é criado durante o jogo). O som ambiente toca no barramento "Ambiente".
## Sons novos podem ser registrados em tempo de execução com `register()`.

const RATE := 22050
const VOICES := 10  ## Players dos efeitos (fila circular).
const UI_VOICES := 3  ## Players da interface.
## Categorias de efeitos sonoros. A interface toca no barramento próprio; o resto, em Efeitos.
const CATEGORIES := {
	&"ataque": "Ataques e golpes",
	&"magia": "Magias e habilidades",
	&"impacto": "Impactos e explosões",
	&"inimigo": "Inimigos",
	&"chefe": "Chefes",
	&"coleta": "Coletas",
	&"bau": "Baús",
	&"evolucao": "Evoluções e níveis",
	&"evento": "Eventos e avisos",
	&"interface": "Interface",
	&"vitoria": "Vitória",
	&"derrota": "Derrota",
	&"regiao": "Sons das regiões",
}
const CATEGORY_OF := {
	&"golpe": &"ataque",
	&"esquiva": &"ataque",
	&"magia": &"magia",
	&"mao_da_cripta": &"magia",
	&"explosao": &"impacto",
	&"dano": &"impacto",
	&"abate": &"inimigo",
	&"chefe": &"chefe",
	&"fase": &"chefe",
	&"orbe": &"coleta",
	&"bau": &"bau",
	&"nivel": &"evolucao",
	&"evolucao": &"evolucao",
	&"alerta": &"evento",
	&"fenda": &"evento",
	&"vitoria": &"vitoria",
	&"derrota": &"derrota",
	&"ui_clique": &"interface",
	&"ui_voltar": &"interface",
	&"ui_confirmar": &"interface",
}
## Intervalo mínimo (s) entre duas vezes o mesmo som.
const MIN_GAP := {
	&"golpe": 0.07,
	&"abate": 0.06,
	&"orbe": 0.06,
	&"dano": 0.25,
	&"explosao": 0.12,
	&"bolha": 0.1,
	&"gelo_quebra": 0.1,
	&"magma": 0.1,
	&"mao_da_cripta": 0.1,
}
const VOLUME_DB := {
	&"golpe": -16.0,
	&"abate": -14.0,
	&"orbe": -20.0,
	&"dano": -9.0,
	&"explosao": -8.0,
	&"esquiva": -11.0,
	&"nivel": -8.0,
	&"alerta": -9.0,
	&"evolucao": -6.0,
	&"fenda": -9.0,
	&"chefe": -5.0,
	&"vitoria": -6.0,
	&"sapo": -18.0,
	&"bolha": -14.0,
	&"lirio": -9.0,
	&"cristal": -9.0,
	&"brasa": -9.0,
	&"gelo_quebra": -13.0,
	&"magma": -12.0,
	&"fase": -6.0,
	&"sino": -9.0,
	&"mao_da_cripta": -12.0,
	&"magia": -12.0,
	&"bau": -8.0,
	&"derrota": -6.0,
	&"ui_clique": -14.0,
	&"ui_voltar": -15.0,
	&"ui_confirmar": -12.0,
}

## Duração de cada som (s). A forma da onda vem da função `_wave_<nome>`.
const LENGTHS := {
	&"golpe": 0.05,
	&"abate": 0.09,
	&"orbe": 0.05,
	&"dano": 0.14,
	&"explosao": 0.4,
	&"esquiva": 0.16,
	&"nivel": 0.36,
	&"alerta": 0.26,
	&"evolucao": 0.6,
	&"fenda": 0.45,
	&"chefe": 0.8,
	&"vitoria": 0.7,
	&"sapo": 0.28,
	&"bolha": 0.18,
	&"lirio": 0.42,
	&"cristal": 0.4,
	&"brasa": 0.35,
	&"gelo_quebra": 0.2,
	&"magma": 0.32,
	&"fase": 0.9,
	&"sino": 0.9,
	&"mao_da_cripta": 0.28,
	&"magia": 0.3,
	&"bau": 0.55,
	&"derrota": 1.4,
	&"ui_clique": 0.04,
	&"ui_voltar": 0.07,
	&"ui_confirmar": 0.16,
}
## Som ambiente contínuo de cada região (0.7-alpha), em laço. Gerado só quando a região usa.
const AMBIENCE_SECONDS := 4.0
const AMBIENCE_DB := -26.0

## Sons já gerados, guardados entre partidas: "Jogar de novo" não sintetiza tudo de novo.
static var _cache := {}

var enabled := true  ## Configuração "Som".
var played := {}  ## Som -> vezes tocado (usado pelos testes).
var ambience := &""  ## Som ambiente tocando agora (testes).

var _streams := {}
var _registered := {}  ## som -> {stream, categoria, volume_db, intervalo} (register())
var _players: Array[AudioStreamPlayer] = []
var _ui_players: Array[AudioStreamPlayer] = []
var _next := 0
var _next_ui := 0
var _last := {}
var _clock := 0.0
var _ambience_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioBuses.ensure()
	_build()
	for i in VOICES:
		_players.append(_new_player(AudioBuses.SFX))
	for i in UI_VOICES:
		_ui_players.append(_new_player(AudioBuses.UI))


func _new_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"audio", clock)


func _tick(delta: float) -> void:
	_clock += delta
	# "Som" desligado na pausa também cala o ambiente; religado, ele volta.
	if _ambience_player and ambience != &"":
		if not enabled and _ambience_player.playing:
			_ambience_player.stop()
		elif enabled and not _ambience_player.playing:
			play_ambience(ambience)


## Toca um som pelo nome. Retorna false se o som não existe, está desligado ou repetiu cedo.
func play(sound: StringName, pitch: float = 1.0) -> bool:
	if not enabled or not has_sound(sound):
		return false
	var extra: Dictionary = _registered.get(sound, {})
	var gap: float = extra.get("intervalo", MIN_GAP.get(sound, 0.0))
	if _clock - float(_last.get(sound, -100.0)) < gap:
		return false
	_last[sound] = _clock
	played[sound] = int(played.get(sound, 0)) + 1
	var player: AudioStreamPlayer
	if category_of(sound) == &"interface":
		player = _ui_players[_next_ui]
		_next_ui = (_next_ui + 1) % _ui_players.size()
	else:
		player = _players[_next]
		_next = (_next + 1) % _players.size()
	player.stream = extra.get("stream", _streams.get(sound))
	player.volume_db = extra.get("volume_db", VOLUME_DB.get(sound, -10.0))
	player.pitch_scale = pitch
	player.play()
	return true


## Registra um som novo (gerado ou carregado) numa categoria. Substitui um registro anterior
## com o mesmo nome; os sons de fábrica (LENGTHS) continuam como estão.
func register(
	sound: StringName,
	stream: AudioStream,
	category: StringName = &"impacto",
	volume_db: float = -10.0,
	min_gap: float = 0.0
) -> void:
	_registered[sound] = {
		"stream": stream, "categoria": category, "volume_db": volume_db, "intervalo": min_gap
	}


## Categoria de um som (CATEGORIES). Sons sem categoria contam como efeitos de região.
func category_of(sound: StringName) -> StringName:
	if _registered.has(sound):
		return _registered[sound].categoria
	return CATEGORY_OF.get(sound, &"regiao")


## Para um som que esteja tocando agora (em qualquer player).
func stop(sound: StringName) -> void:
	var stream: AudioStream = stream_of(sound)
	for player in _players + _ui_players:
		if player.stream == stream and player.playing:
			player.stop()


## Para todos os efeitos e o som ambiente (a música é do MusicDirector).
func stop_all() -> void:
	for player in _players + _ui_players:
		player.stop()
	if _ambience_player:
		_ambience_player.stop()


## Players criados por este banco (fixo: VOICES + UI_VOICES + 1 do ambiente).
func player_count() -> int:
	var total := 0
	for child in get_children():
		if child is AudioStreamPlayer:
			total += 1
	return total


## Quantos players estão tocando agora (testes e a sala de música).
func playing_count() -> int:
	var total := 0
	for player in _players + _ui_players:
		total += int(player.playing)
	return total


## Começa o som ambiente da região em laço (ou para, com &""). Respeita "Som".
func play_ambience(name: StringName) -> void:
	ambience = name
	if _ambience_player == null:
		_ambience_player = _new_player(AudioBuses.AMBIENCE)
		_ambience_player.volume_db = AMBIENCE_DB
	_ambience_player.stop()
	if name == &"" or not enabled or not has_method("_ambience_" + String(name)):
		return
	var key := StringName("ambiente_" + String(name))
	if not _cache.has(key):
		var stream := _make(AMBIENCE_SECONDS, Callable(self, "_ambience_" + String(name)))
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = int(AMBIENCE_SECONDS * RATE)
		_cache[key] = stream
	_ambience_player.stream = _cache[key]
	_ambience_player.play()


func has_sound(sound: StringName) -> bool:
	return _streams.has(sound) or _registered.has(sound)


func stream_of(sound: StringName) -> AudioStream:
	if _registered.has(sound):
		return _registered[sound].stream
	return _streams.get(sound)


# ---------------------------------------------------------------- síntese


func _build() -> void:
	if _cache.is_empty():
		for sound: StringName in LENGTHS:
			_cache[sound] = _make(LENGTHS[sound], Callable(self, "_wave_" + String(sound)))
	_streams = _cache


func _wave_golpe(t: float, n: float) -> float:
	return n * _decay(t, 0.05)


func _wave_abate(t: float, _n: float) -> float:
	return _sine(t, lerpf(760.0, 300.0, t / 0.09)) * _decay(t, 0.09) * 0.8


func _wave_orbe(t: float, _n: float) -> float:
	return _sine(t, 1320.0 + 600.0 * t / 0.05) * _decay(t, 0.05) * 0.5


func _wave_dano(t: float, n: float) -> float:
	return (_sine(t, 140.0) * 0.7 + n * 0.3) * _decay(t, 0.14)


func _wave_explosao(t: float, n: float) -> float:
	return (n * 0.8 + _sine(t, 60.0) * 0.5) * pow(1.0 - t / 0.4, 2.0)


func _wave_esquiva(t: float, n: float) -> float:
	return n * sin(PI * t / 0.16) * 0.55


func _wave_nivel(t: float, _n: float) -> float:
	var note := 523.25 if t < 0.12 else (659.25 if t < 0.24 else 783.99)
	return _sine(t, note) * _decay(fmod(t, 0.12) + 0.02, 0.2) * 0.7


func _wave_alerta(t: float, _n: float) -> float:
	var tone := 220.0 if t < 0.13 else 330.0
	return signf(_sine(t, tone)) * 0.25 * _decay(fmod(t, 0.13), 0.2)


func _wave_evolucao(t: float, _n: float) -> float:
	var chord := _sine(t, 392.0) + _sine(t, 493.88) + _sine(t, 587.33 + 40.0 * t)
	return chord * 0.28 * _decay(t, 0.6)


func _wave_fenda(t: float, _n: float) -> float:
	return (_sine(t, 440.0 + 30.0 * sin(t * 40.0)) + _sine(t, 660.0)) * 0.3 * _decay(t, 0.45)


func _wave_chefe(t: float, _n: float) -> float:
	var tone := _sine(t, 70.0) + _sine(t, 140.5) * 0.5 + _sine(t, 211.0) * 0.25
	return tone * 0.45 * _decay(t, 0.8)


func _wave_vitoria(t: float, _n: float) -> float:
	var note := 523.25 if t < 0.18 else (659.25 if t < 0.36 else 1046.5)
	return _sine(t, note) * 0.6 * _decay(fmod(t, 0.18) + 0.02, 0.3)


func _wave_sapo(t: float, _n: float) -> float:
	# Dois pulsos graves com vibrato: um coaxar curto.
	var pulse := 1.0 if fmod(t, 0.14) < 0.1 else 0.0
	return _sine(t, 110.0 + 25.0 * sin(t * 90.0)) * pulse * _decay(t, 0.28) * 0.7


func _wave_bolha(t: float, n: float) -> float:
	return (_sine(t, lerpf(180.0, 520.0, t / 0.18)) * 0.7 + n * 0.15) * _decay(t, 0.18)


func _wave_lirio(t: float, _n: float) -> float:
	var chime := _sine(t, 880.0) + _sine(t, 1318.5) * 0.6 + _sine(t, 1760.0) * 0.3
	return chime * 0.3 * _decay(t, 0.42)


## 0.8-alpha: sons dos eventos dos Picos e da Caldeira e da mudança de fase do chefe.
func _wave_cristal(t: float, _n: float) -> float:
	var chime := _sine(t, 1567.98) + _sine(t, 2349.3) * 0.5 + _sine(t, 3135.96) * 0.25
	return chime * 0.28 * _decay(t, 0.4)


func _wave_brasa(t: float, n: float) -> float:
	return (_sine(t, 330.0 + 200.0 * t) * 0.5 + n * 0.25) * _decay(t, 0.35)


func _wave_gelo_quebra(t: float, n: float) -> float:
	return (n * 0.6 + _sine(t, 2200.0) * 0.3) * _decay(t, 0.2)


func _wave_magma(t: float, n: float) -> float:
	return (_sine(t, lerpf(90.0, 50.0, t / 0.32)) * 0.6 + n * 0.3) * _decay(t, 0.32)


func _wave_fase(t: float, _n: float) -> float:
	var tone := _sine(t, 55.0 + 30.0 * t) + _sine(t, 110.0 + 60.0 * t) * 0.5
	return tone * 0.5 * _decay(t, 0.9)


## 0.9-alpha (Necrópole): sino fúnebre (parciais desafinados, como um sino de bronze) e o
## baque das mãos que saem da cripta.
func _wave_sino(t: float, _n: float) -> float:
	var bell := _sine(t, 392.0) + _sine(t, 470.4) * 0.5 + _sine(t, 784.0) * 0.4
	bell += _sine(t, 1043.0) * 0.25 * _decay(t, 0.3)
	return bell * 0.22 * _decay(t, 0.9)


func _wave_mao_da_cripta(t: float, n: float) -> float:
	var thud := _sine(t, lerpf(120.0, 60.0, t / 0.28)) * 0.6
	return (thud + n * 0.35 * _decay(t, 0.12)) * _decay(t, 0.28)


## 0.11-alpha: magia (brilho que sobe), baú (fecho e moedas), derrota (descida lenta em
## menor) e os sons da interface (clique seco, voltar mais grave, confirmar em duas notas).
func _wave_magia(t: float, n: float) -> float:
	var shimmer := _sine(t, lerpf(600.0, 1400.0, t / 0.3)) + _sine(t, lerpf(900.0, 2100.0, t / 0.3))
	return (shimmer * 0.3 + n * 0.08) * _decay(t, 0.3)


func _wave_bau(t: float, n: float) -> float:
	if t < 0.08:
		return (n * 0.5 + _sine(t, 180.0) * 0.5) * _decay(t, 0.08)
	var c := t - 0.08
	var coins := _sine(c, 1975.5) * 0.3 + _sine(c, 2637.0) * 0.2 + _sine(c, 3135.9) * 0.15
	return coins * _decay(fmod(c, 0.12) + 0.01, 0.16) * _decay(c, 0.47)


func _wave_derrota(t: float, _n: float) -> float:
	var notes := [293.66, 261.63, 233.08, 220.0]  # Ré, Dó, Si bemol, Lá: descida em Ré menor
	var index := mini(int(t / 0.35), 3)
	var local := t - index * 0.35
	var tone: float = notes[index]
	var voice := _sine(t, tone) + _sine(t, tone * 2.0) * 0.25 + _sine(t, tone * 0.5) * 0.4
	var length := 1.05 if index == 3 else 0.35
	return voice * 0.32 * _decay(local + 0.01, length + 0.02) * _decay(t, 1.4) * 1.0


func _wave_ui_clique(t: float, n: float) -> float:
	return (_sine(t, 1800.0) * 0.5 + n * 0.2) * _decay(t, 0.04)


func _wave_ui_voltar(t: float, _n: float) -> float:
	return _sine(t, lerpf(900.0, 520.0, t / 0.07)) * 0.6 * _decay(t, 0.07)


func _wave_ui_confirmar(t: float, _n: float) -> float:
	var tone := 659.25 if t < 0.07 else 987.77
	return _sine(t, tone) * 0.5 * _decay(fmod(t, 0.07) + 0.005, 0.1)


## Necrópole: coro grave (duas notas em quinta que respiram) e vento fino entre as lápides.
func _ambience_necropole(t: float, n: float) -> float:
	var breath := 0.5 + 0.5 * sin(TAU * t / AMBIENCE_SECONDS)
	var choir := (_sine(t, 73.42) + _sine(t, 110.0) * 0.6) * breath
	return choir * 0.3 + n * 0.07 * (1.0 - breath * 0.5)


## Picos: vento alto e assobiado, que sobe e desce em 4 s.
func _ambience_picos(t: float, n: float) -> float:
	var gust := 0.5 + 0.5 * sin(TAU * t / AMBIENCE_SECONDS)
	return n * 0.18 * gust + _sine(t, 880.0) * 0.03 * gust


## Caldeira: ronco grave de lava e estalos de brasa.
func _ambience_caldeira(t: float, n: float) -> float:
	var rumble := _sine(t, 41.0) * (0.6 + 0.4 * sin(TAU * t * 2.0 / AMBIENCE_SECONDS))
	var crackle := n * 0.3 if fmod(t * 7.0, 1.0) < 0.04 else 0.0
	return rumble * 0.4 + n * 0.06 + crackle


## Brejo: vento baixo (ruído suave) e um zumbido grave que sobe e desce; o laço fecha sem
## estalo porque as ondas completam ciclos inteiros em 4 s.
func _ambience_brejo(t: float, n: float) -> float:
	var hum := _sine(t, 55.0) * (0.5 + 0.5 * sin(TAU * t / AMBIENCE_SECONDS))
	var insects := _sine(t, 2750.0) * 0.06 * maxf(0.0, sin(TAU * t * 2.0))
	return hum * 0.35 + n * 0.12 + insects


## Gera `seconds` de áudio a partir de f(tempo, ruído) -> amostra em -1..1.
func _make(seconds: float, f: Callable) -> AudioStreamWAV:
	var frames := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = frames  # sempre o mesmo som
	for i in frames:
		var t := float(i) / RATE
		var sample := clampf(float(f.call(t, rng.randf_range(-1.0, 1.0))), -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream


static func _sine(t: float, frequency: float) -> float:
	return sin(TAU * frequency * t)


static func _decay(t: float, length: float) -> float:
	return clampf(1.0 - t / length, 0.0, 1.0) * clampf(t / 0.004, 0.0, 1.0)
