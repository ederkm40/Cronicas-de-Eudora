class_name SoundBank
extends Node
## Efeitos sonoros gerados por código (sem arquivos de áudio externos): cada som é uma onda
## curta sintetizada uma vez ao abrir o jogo e guardada como AudioStreamWAV (16 bits, mono).
## Uma fila pequena de players toca os sons; cada som tem um intervalo mínimo entre repetições,
## para uma horda inteira morrendo não virar ruído. Funciona também na pausa (sons de menu).
##
## No navegador, o áudio só começa depois do primeiro toque ou clique (regra dos navegadores).

const RATE := 22050
const VOICES := 10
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
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
var _clock := 0.0
var _ambience_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func _process(delta: float) -> void:
	_clock += delta
	# "Som" desligado na pausa também cala o ambiente; religado, ele volta.
	if _ambience_player and ambience != &"":
		if not enabled and _ambience_player.playing:
			_ambience_player.stop()
		elif enabled and not _ambience_player.playing:
			play_ambience(ambience)


## Toca um som pelo nome. Retorna false se o som não existe, está desligado ou repetiu cedo.
func play(sound: StringName, pitch: float = 1.0) -> bool:
	if not enabled or not _streams.has(sound):
		return false
	var gap: float = MIN_GAP.get(sound, 0.0)
	if _clock - float(_last.get(sound, -100.0)) < gap:
		return false
	_last[sound] = _clock
	played[sound] = int(played.get(sound, 0)) + 1
	var player := _players[_next]
	_next = (_next + 1) % _players.size()
	player.stream = _streams[sound]
	player.volume_db = VOLUME_DB.get(sound, -10.0)
	player.pitch_scale = pitch
	player.play()
	return true


## Começa o som ambiente da região em laço (ou para, com &""). Respeita "Som".
func play_ambience(name: StringName) -> void:
	ambience = name
	if _ambience_player == null:
		_ambience_player = AudioStreamPlayer.new()
		_ambience_player.volume_db = AMBIENCE_DB
		add_child(_ambience_player)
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
	return _streams.has(sound)


func stream_of(sound: StringName) -> AudioStreamWAV:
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
