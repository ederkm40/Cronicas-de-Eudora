class_name MusicSynth
extends RefCounted
## Gera uma peça musical inteira por código (0.11-alpha; mais rápida na 0.12), a partir da
## partitura em `data/musica.json`. Sem arquivos de áudio: cada nota é sintetizada (tabela de onda,
## corda dedilhada Karplus-Strong, sinos, tambores) e misturada na camada dela.
##
## A geração é feita em fatias (`step(orçamento_em_µs)`): o MusicDirector chama um pouco a
## cada quadro, sem travar o jogo. Cada nota diferente é gerada uma vez só e reaproveitada
## sempre que se repete na peça. Nas peças em laço, o final das notas que passa do
## fim volta para o começo: o laço fecha sem corte.
##
## Resultado: um AudioStreamSynchronized com uma faixa (AudioStreamWAV de 16 bits) por camada,
## todas do mesmo tamanho; o volume de cada camada muda em tempo real (música adaptativa).

const RATE := 22050
const TABLE_SIZE := 2048
const TABLE_MASK := 2047
const CHUNK := 4096  ## Amostras por passo (geração ou mistura) antes de olhar o relógio.
const CONVERT_CHUNK := 8192  ## Amostras convertidas para 16 bits por passo (0.12).
const TABLE_HARMONICS := 3  ## Harmônicos somados por passo ao montar uma tabela (0.12).
const NOTE_NAMES := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
## Instrumentos de tabela de onda: ataque e soltura (s), desafinação do 2º oscilador,
## vibrato (profundidade), decaimento exponencial (1/s) e sopro (ruído).
const WAVE := {
	"pad": {"ataque": 0.35, "soltura": 0.5, "desafinar": 0.004, "vibrato": 0.0, "decai": 0.0},
	"flauta":
	{
		"ataque": 0.05,
		"soltura": 0.12,
		"desafinar": 0.0,
		"vibrato": 0.006,
		"decai": 0.0,
		"sopro": 0.05
	},
	"coro": {"ataque": 0.3, "soltura": 0.5, "desafinar": 0.003, "vibrato": 0.004, "decai": 0.0},
	"cordas": {"ataque": 0.008, "soltura": 0.06, "desafinar": 0.002, "vibrato": 0.0, "decai": 3.0},
	"baixo": {"ataque": 0.005, "soltura": 0.08, "desafinar": 0.0, "vibrato": 0.0, "decai": 1.2},
}
const HARP_SECONDS := 1.1  ## Quanto a harpa soa depois do toque.
const BELL_SECONDS := 2.2
## Tambores: símbolo da partitura -> [som, força].
const DRUMS := {
	"K": ["bumbo", 1.0],
	"k": ["bumbo", 0.55],
	"S": ["caixa", 0.8],
	"s": ["caixa", 0.45],
	"T": ["tom", 0.9],
	"t": ["tom", 0.55],
	"H": ["chocalho", 0.5],
}
const DRUM_SECONDS := {"bumbo": 0.45, "caixa": 0.25, "tom": 0.5, "chocalho": 0.07}

## Notas já geradas (instrumento:nota:duração -> amostras) da peça em geração. Esvaziado
## quando uma peça fica pronta (0.12).
static var _notes := {}
static var _tables := {}
static var _table_jobs := {}  ## Tabelas sendo montadas (chave -> estado).

var id := ""
var title := ""
var loop := true
var bpm := 96.0
var length := 0  ## Amostras da peça (o laço inteiro).
var layers: Array[String] = []  ## Camadas na ordem das faixas do AudioStreamSynchronized.
var stream: AudioStreamSynchronized
var work_usec := 0  ## Tempo total gasto gerando (relatórios e testes).
var notes_total := 0

var _buffers := {}  ## camada -> PackedFloat32Array
var _events: Array = []  ## [início, camada, chave, instrumento, nota, duração, ganho]
var _event := 0
var _mix_from := 0  ## Posição da mistura dentro da nota atual.
var _rendering := false  ## Gerando a nota do evento atual (ainda não está no cache).
var _nbuf := PackedFloat32Array()
var _npos := 0
var _nstate := {}
var _stage := "notas"  ## notas -> volume -> converter -> pronto
var _stage_index := 0
var _gain := 1.0
var _peak := 0.0
var _scan := 0  ## Posição da varredura (volume) ou da conversão (camada atual).
var _pcm := PackedByteArray()  ## Camada em conversão, já em 16 bits.


func _init(piece_id: String, data: Dictionary) -> void:
	id = piece_id
	title = String(data.get("nome", piece_id))
	loop = bool(data.get("laco", true))
	bpm = float(data.get("bpm", 96))
	var beats := int(data.get("tempos", 4))
	var chords := String(data.get("acordes", "")).split(" ", false)
	var bars := int(data.get("compassos", chords.size()))
	var beat := 60.0 / bpm * RATE
	length = int(bars * beats * beat)
	var tail := 0 if loop else int(2.5 * RATE)
	for track: Dictionary in data.get("faixas", []):
		var layer := String(track.get("camada", "base"))
		if not layers.has(layer):
			layers.append(layer)
			var buffer := PackedFloat32Array()
			buffer.resize(length + tail)
			_buffers[layer] = buffer
		_add_track(track, layer, chords, beats, beat)
	_events.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	notes_total = _events.size()


## Gera até `budget_usec` microssegundos. Retorna true quando a peça está pronta.
func step(budget_usec: int) -> bool:
	var start := Time.get_ticks_usec()
	while _stage != "pronto" and Time.get_ticks_usec() - start < budget_usec:
		match _stage:
			"notas":
				_step_notes()
			"volume":
				_step_volume()
			"converter":
				_step_convert()
	work_usec += Time.get_ticks_usec() - start
	return _stage == "pronto"


func is_done() -> bool:
	return _stage == "pronto"


## 0 a 1 (aproximado: conta as notas misturadas).
func progress() -> float:
	if _stage == "pronto":
		return 1.0
	return 0.9 * _event / maxf(1.0, _events.size())


func seconds() -> float:
	return float(length) / RATE


# ------------------------------------------------------------------- partitura


func _add_track(track: Dictionary, layer: String, chords: Array, beats: int, beat: float) -> void:
	var inst := String(track.get("instrumento", "pad"))
	var gain := float(track.get("volume", 0.5))
	var octave := int(track.get("oitava", 4))
	if track.has("notas"):
		var t := 0.0
		for token: String in String(track.notas).split(" ", false):
			var dur := float(token.get_slice(":", 1))
			var name := token.get_slice(":", 0)
			if name != "-":
				_note_event(layer, inst, note_number(name), t * beat, dur * beat, gain)
			t += dur
		return
	if track.has("ritmo"):
		var patterns: Array = [String(track.ritmo)]
		if track.has("ritmo_fim"):
			patterns.append(String(track.ritmo_fim))
		var step_len := beat / 4.0
		var bars := int(length / (beats * beat))
		for bar in bars:
			var pattern: String = (
				patterns[1] if patterns.size() > 1 and bar % 4 == 3 else patterns[0]
			)
			for i in pattern.length():
				var symbol := pattern[i]
				if DRUMS.has(symbol):
					var drum: Array = DRUMS[symbol]
					var at := int(bar * beats * beat + i * step_len)
					_events.append(
						[at, layer, "tambor:" + String(drum[0]), drum[0], 0, 0, gain * drum[1]]
					)
		return
	var pattern := String(track.get("padrao", "sustentado"))
	for bar in chords.size():
		var tones := chord_tones(String(chords[bar]), octave)
		var t0 := bar * beats * beat
		match pattern:
			"sustentado":
				for n in tones:
					_note_event(layer, inst, n, t0, beats * beat, gain)
			"arpejo":
				var order := [0, 1, 2, 3, 2, 1, 3, 1]
				var arp := [tones[0], tones[1], tones[2], tones[0] + 12]
				for i in beats * 2:
					_note_event(layer, inst, arp[order[i % 8]], t0 + i * beat / 2.0, beat, gain)
			"baixo":
				var root: int = tones[0]
				_note_event(layer, inst, root, t0, beat * 1.5, gain)
				_note_event(layer, inst, root, t0 + beat * 1.5, beat * 0.5, gain * 0.8)
				_note_event(layer, inst, root + 7, t0 + beat * 2.0, beat, gain * 0.9)
				_note_event(layer, inst, root, t0 + beat * 3.0, beat, gain * 0.9)
			"ostinato":
				var cell := [0, 0, 7, 0, 12, 0, 7, 0]
				for i in beats * 2:
					var accent := 1.0 if i % 2 == 0 else 0.7
					_note_event(
						layer,
						inst,
						tones[0] + cell[i % 8],
						t0 + i * beat / 2.0,
						beat * 0.45,
						gain * accent
					)
			"sinos":
				_note_event(layer, inst, tones[0] + 12, t0, beat * 2.0, gain)
				_note_event(layer, inst, tones[2] + 12, t0 + beat * 2.0, beat * 2.0, gain * 0.7)


func _note_event(
	layer: String, inst: String, note: int, at: float, dur: float, gain: float
) -> void:
	var samples := int(dur)
	match inst:
		"harpa":
			samples = int(HARP_SECONDS * RATE)
		"sinos":
			samples = int(BELL_SECONDS * RATE)
		_:
			samples += int(float(WAVE.get(inst, WAVE.pad).soltura) * RATE)
	var key := "%s:%d:%d" % [inst, note, samples]
	_events.append([int(at), layer, key, inst, note, samples, gain])


## Número MIDI de um nome de nota ("D5", "C#4", "Bb3").
static func note_number(name: String) -> int:
	var pitch: int = NOTE_NAMES.get(name.substr(0, 1).to_upper(), 0)
	var rest := name.substr(1)
	if rest.begins_with("#"):
		pitch += 1
		rest = rest.substr(1)
	elif rest.begins_with("b"):
		pitch -= 1
		rest = rest.substr(1)
	return 12 * (int(rest) + 1) + pitch


## Fundamental, terça e quinta de um acorde ("Dm", "Bb", "C#m"), dentro de uma oitava que
## começa em Ré: as vozes andam pouco de um acorde para o outro.
static func chord_tones(chord: String, octave: int) -> Array:
	var minor := chord.ends_with("m")
	var root_name := chord.trim_suffix("m")
	var pc := posmod(note_number(root_name + "0") - 12, 12)
	var base := 12 * (octave + 1) + 2
	var out := []
	for interval in [0, 3 if minor else 4, 7]:
		out.append(base + posmod(pc + interval - 2, 12))
	return out


static func frequency(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)


# ------------------------------------------------------------------- geração


func _step_notes() -> void:
	if _event >= _events.size():
		_stage = "volume"
		return
	var ev: Array = _events[_event]
	var key: String = ev[2]
	if not _notes.has(key):
		if not _rendering:
			_start_note(ev)
		_render_chunk(ev)
		return
	var src: PackedFloat32Array = _notes[key]
	var out: PackedFloat32Array = _buffers[ev[1]]
	_buffers[ev[1]] = PackedFloat32Array()  # a cópia local fica sozinha: sem copiar o buffer
	var gain: float = ev[6]
	var start: int = ev[0]
	var size := out.size()
	var stop := mini(src.size(), _mix_from + CHUNK)
	# Dois trechos sem teste por amostra: até o fim do buffer e, nas peças em laço, o que
	# passa do fim volta para o começo.
	var direct_end := clampi(size - start, _mix_from, stop)
	for i in range(_mix_from, direct_end):
		out[start + i] += src[i] * gain
	if direct_end < stop and loop:
		var shift := start - length
		var wrap_end := mini(stop, size - shift)
		for i in range(maxi(direct_end, -shift), wrap_end):
			out[shift + i] += src[i] * gain
	_buffers[ev[1]] = out
	_mix_from = stop
	if _mix_from >= src.size():
		_mix_from = 0
		_event += 1


func _start_note(ev: Array) -> void:
	_rendering = true
	_nbuf = PackedFloat32Array()
	if String(ev[2]).begins_with("tambor:"):
		_nbuf.resize(int(DRUM_SECONDS[String(ev[3])] * RATE))
	else:
		_nbuf.resize(int(ev[5]))
	_npos = 0
	_nstate = {"p1": 0.0, "p2": 0.0, "g": 1.0, "seed": hash(ev[2])}


func _render_chunk(ev: Array) -> void:
	var inst_name: String = ev[3]
	if WAVE.has(inst_name) and not _table_step(inst_name, int(ev[4])):
		return  # a tabela de onda ainda está sendo montada (em fatias)
	var buf := _nbuf
	_nbuf = PackedFloat32Array()
	var stop := mini(buf.size(), _npos + CHUNK)
	var inst: String = ev[3]
	if String(ev[2]).begins_with("tambor:"):
		_drum(buf, inst, _npos, stop)
	elif inst == "harpa":
		_harp(buf, frequency(ev[4]), _npos, stop)
	elif inst == "sinos":
		_bell(buf, frequency(ev[4]), _npos, stop)
	else:
		_wave(buf, inst, int(ev[4]), int(ev[5]), _npos, stop)
	_npos = stop
	if _npos >= buf.size():
		_notes[ev[2]] = buf
		_rendering = false
	else:
		_nbuf = buf


## Tabela de onda com 2 osciladores (desafinados), envelope, vibrato e decaimento.
## Para gastar menos por amostra, o laço principal só tem o que cada instrumento usa
## (vibrato, 2º oscilador, sopro, decaimento) e o envelope é aplicado depois, só no ataque
## e na soltura (no meio da nota ele vale 1).
func _wave(
	buf: PackedFloat32Array, inst: String, note: int, total: int, from: int, to: int
) -> void:
	var cfg: Dictionary = WAVE.get(inst, WAVE.pad)
	var table := _table(inst, note)
	var freq := frequency(note)
	var inc1 := freq * TABLE_SIZE / RATE
	var inc2 := inc1 * (1.0 + float(cfg.desafinar))
	var attack := maxf(1.0, float(cfg.ataque) * RATE)
	var release := maxf(1.0, float(cfg.soltura) * RATE)
	var hold := total - release
	var vib := float(cfg.vibrato)
	var breath := float(cfg.get("sopro", 0.0))
	var decay := exp(-float(cfg.decai) / RATE)
	var two := float(cfg.desafinar) > 0.0
	var p1: float = _nstate.p1
	var p2: float = _nstate.p2
	var g: float = _nstate.g
	if vib > 0.0 and two and breath <= 0.0:
		# Coro: vibrato por recorrência (y[n+1] = c·y[n] − y[n−1] dá sin(passo·n)), começando
		# pela fórmula exata em cada fatia.
		var vib_step := TAU * 5.1 / RATE
		var c := 2.0 * cos(vib_step)
		var y_prev := sin(vib_step * (from - 1))
		var y := sin(vib_step * from)
		var ramp_end := RATE * 0.3
		for i in range(from, to):
			var mod := 1.0 + vib * y * minf(1.0, i / ramp_end)
			var next := c * y - y_prev
			y_prev = y
			y = next
			p1 += inc1 * mod
			if p1 >= TABLE_SIZE:
				p1 -= TABLE_SIZE
			p2 += inc2 * mod
			if p2 >= TABLE_SIZE:
				p2 -= TABLE_SIZE
			buf[i] = (table[int(p1) & TABLE_MASK] + table[int(p2) & TABLE_MASK]) * 0.5 * g
			g *= decay
	elif vib > 0.0 or breath > 0.0:
		# Flauta e coro: vibrato e sopro, amostra por amostra (como antes).
		var rng := RandomNumberGenerator.new()
		rng.seed = int(_nstate.seed) + from
		var vib_step := TAU * 5.1 / RATE
		for i in range(from, to):
			var mod := 1.0
			if vib > 0.0:
				mod += vib * sin(vib_step * i) * minf(1.0, i / (RATE * 0.3))
			p1 += inc1 * mod
			if p1 >= TABLE_SIZE:
				p1 -= TABLE_SIZE
			var s: float = table[int(p1) & TABLE_MASK]
			if two:
				p2 += inc2 * mod
				if p2 >= TABLE_SIZE:
					p2 -= TABLE_SIZE
				s = (s + table[int(p2) & TABLE_MASK]) * 0.5
			if breath > 0.0:
				s += rng.randf_range(-breath, breath)
			buf[i] = s * g
			g *= decay
	elif two:
		for i in range(from, to):
			p1 += inc1
			if p1 >= TABLE_SIZE:
				p1 -= TABLE_SIZE
			p2 += inc2
			if p2 >= TABLE_SIZE:
				p2 -= TABLE_SIZE
			buf[i] = (table[int(p1) & TABLE_MASK] + table[int(p2) & TABLE_MASK]) * 0.5 * g
			g *= decay
	else:
		for i in range(from, to):
			p1 += inc1
			if p1 >= TABLE_SIZE:
				p1 -= TABLE_SIZE
			buf[i] = table[int(p1) & TABLE_MASK] * g
			g *= decay
	# Envelope: subida no ataque, descida na soltura.
	for i in range(from, mini(to, ceili(attack))):
		buf[i] *= minf(1.0, i / attack)
	for i in range(maxi(from, int(hold) + 1), to):
		buf[i] *= maxf(0.0, 1.0 - (i - hold) / release)
	_nstate.p1 = p1
	_nstate.p2 = p2
	_nstate.g = g


## Corda dedilhada (Karplus-Strong): o próprio buffer é a linha de atraso.
func _harp(buf: PackedFloat32Array, freq: float, from: int, to: int) -> void:
	var period := RATE / freq - 0.5
	var whole := int(period)
	var frac := period - whole
	var damping := pow(0.001, 1.0 / (HARP_SECONDS * 0.9 * freq))
	var fade_from := buf.size() - int(0.1 * RATE)
	if from == 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(_nstate.seed)
		var last := 0.0
		for i in mini(whole + 2, buf.size()):
			last = last * 0.5 + rng.randf_range(-1.0, 1.0) * 0.5  # toque macio (ruído filtrado)
			buf[i] = last
		from = whole + 2
	for i in range(from, to):
		var a := buf[i - whole]
		var b := buf[i - whole - 1]
		var c := buf[i - whole - 2]
		var delayed := lerpf(a, b, frac)
		var next := lerpf(b, c, frac)
		buf[i] = damping * 0.5 * (delayed + next)
	if to > fade_from:
		for i in range(maxi(from, fade_from), to):
			buf[i] *= 1.0 - float(i - fade_from) / (buf.size() - fade_from)


## Sino: parciais desafinados (como bronze), cada um com o próprio decaimento.
## Cada parcial é uma senoide amortecida, calculada por recorrência (y[n+1] = c·y[n] − r²·y[n−1],
## com c = 2·r·cos(ω)): duas multiplicações por amostra em vez de um seno e uma exponencial.
## No começo de cada fatia, o estado é recalculado pela fórmula exata (sem acumular erro).
func _bell(buf: PackedFloat32Array, freq: float, from: int, to: int) -> void:
	if to <= from:
		return
	var ratios := [1.0, 2.01, 2.76, 4.07, 5.4]
	var amps := [1.0, 0.55, 0.4, 0.22, 0.15]
	var decays := [1.6, 2.4, 3.2, 4.5, 6.0]
	var mix := PackedFloat32Array()
	mix.resize(to - from)
	for k in 5:
		var w: float = TAU * freq * ratios[k] / RATE
		var r: float = exp(-decays[k] / RATE)
		var amp: float = amps[k]
		var c := 2.0 * r * cos(w)
		var r2 := r * r
		# y[n] = amp · r^n · sin(ω·n), a partir de n = from - 1 e n = from.
		var y_prev := amp * pow(r, from - 1) * sin(w * (from - 1))
		var y := amp * pow(r, from) * sin(w * from)
		for n in to - from:
			mix[n] += y
			var next := c * y - r2 * y_prev
			y_prev = y
			y = next
	for i in range(from, to):
		buf[i] = mix[i - from] * 0.45 * minf(1.0, i / 40.0)


func _drum(buf: PackedFloat32Array, kind: String, from: int, to: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = from + 17
	var total := float(buf.size())
	var phase: float = _nstate.p1
	for i in range(from, to):
		var t := float(i) / RATE
		var left := 1.0 - i / total
		var s := 0.0
		match kind:
			"bumbo":
				phase += TAU * lerpf(45.0, 110.0, exp(-t * 30.0)) / RATE
				s = sin(phase) * exp(-t * 7.0) + rng.randf_range(-1.0, 1.0) * 0.15 * exp(-t * 80.0)
			"caixa":
				phase += TAU * 185.0 / RATE
				s = (
					sin(phase) * 0.4 * exp(-t * 18.0)
					+ rng.randf_range(-1.0, 1.0) * 0.5 * exp(-t * 14.0)
				)
			"tom":
				phase += TAU * lerpf(70.0, 95.0, exp(-t * 12.0)) / RATE
				s = sin(phase) * exp(-t * 6.0)
			"chocalho":
				s = rng.randf_range(-1.0, 1.0) * 0.35 * exp(-t * 60.0)
		buf[i] = s * left * minf(1.0, i / 20.0)
	_nstate.p1 = phase


## Uma volta da forma de onda do instrumento (harmônicos somados), normalizada.
static func _table(inst: String, note: int) -> PackedFloat32Array:
	while not _table_step(inst, note):
		pass
	return _tables[_table_key(inst, note)]


static func _table_key(inst: String, note: int) -> String:
	return inst + (":%d" % note if inst == "coro" else "")


## Monta a tabela de onda aos poucos: no máximo TABLE_HARMONICS harmônicos por chamada
## (cada um são 2048 senos). Na 0.11 a tabela do coro era montada inteira num passo
## (cerca de 9 ms). Retorna true quando a tabela está pronta.
static func _table_step(inst: String, note: int) -> bool:
	var key := _table_key(inst, note)
	if _tables.has(key):
		return true
	if not _table_jobs.has(key):
		var empty := PackedFloat32Array()
		empty.resize(TABLE_SIZE)
		_table_jobs[key] = {"amps": _harmonics(inst, note), "k": 0, "table": empty}
	var job: Dictionary = _table_jobs[key]
	var amps: Array = job.amps
	var table: PackedFloat32Array = job.table
	job.table = PackedFloat32Array()  # a cópia local fica sozinha: sem copiar a tabela
	var k0: int = job.k
	var k1 := mini(amps.size(), k0 + TABLE_HARMONICS)
	for k in range(k0, k1):
		var amp := float(amps[k])
		var w := TAU * (k + 1) / TABLE_SIZE
		for i in TABLE_SIZE:
			table[i] += sin(w * i) * amp
	job.k = k1
	if k1 < amps.size():
		job.table = table
		return false
	var peak := 0.0
	for i in TABLE_SIZE:
		peak = maxf(peak, absf(table[i]))
	for i in TABLE_SIZE:
		table[i] /= maxf(peak, 0.0001)
	_tables[key] = table
	_table_jobs.erase(key)
	return true


## Amplitudes dos harmônicos de cada instrumento.
static func _harmonics(inst: String, note: int) -> Array:
	var amps := []
	match inst:
		"flauta":
			amps = [1.0, 0.22, 0.07, 0.03]
		"cordas":
			for k in range(1, 11):
				amps.append(1.0 / k)
		"baixo":
			amps = [1.0, 0.55, 0.25, 0.12, 0.05]
		"coro":
			# Vogal "a": harmônicos realçados perto dos formantes (700, 1150 e 2600 Hz).
			var f0 := frequency(note)
			for k in range(1, 24):
				var f := f0 * k
				if f > RATE * 0.45:
					break
				var a := 0.0
				for formant: Array in [
					[700.0, 1.0, 130.0], [1150.0, 0.6, 150.0], [2600.0, 0.25, 250.0]
				]:
					a += formant[1] * exp(-pow((f - formant[0]) / formant[2], 2.0))
				amps.append(a + 0.02 / k)
		_:  # pad: dente de serra suave
			for k in range(1, 15):
				amps.append(exp(-k / 5.0) / k)
	return amps


# ------------------------------------------------------------------- final


## Mede o pico com todas as camadas juntas e escolhe o ganho para não estourar (0,8).
## Em fatias (0.12): antes, a varredura inteira acontecia num quadro só (cerca de 70 ms na trilha).
func _step_volume() -> void:
	var size: int = (_buffers[layers[0]] as PackedFloat32Array).size()
	var all := []
	for layer in layers:
		all.append(_buffers[layer])
	var stride := 3  # amostra 1 de cada 3: basta para achar o pico
	var stop := mini(size, _scan + CHUNK * stride)
	var peak := _peak
	for i in range(_scan, stop, stride):
		var s := 0.0
		for buffer: PackedFloat32Array in all:
			s += buffer[i]
		peak = maxf(peak, absf(s))
	_peak = peak
	# O passo é múltiplo de 3: a próxima fatia continua nas mesmas amostras de antes.
	_scan = stop
	if _scan >= size:
		_gain = 0.8 / maxf(_peak, 0.05)
		_scan = 0
		_stage = "converter"


## Converte as camadas em fatias: amostras em float × ganho -> 16 bits (pelo motor, um pedaço
## por vez) -> AudioStreamWAV. Antes (0.11), cada camada era convertida inteira num quadro
## (até uns 70 ms na trilha); agora cada passo converte no máximo CONVERT_CHUNK amostras.
func _step_convert() -> void:
	if _stage_index == 0 and _scan == 0:
		stream = AudioStreamSynchronized.new()
		stream.stream_count = layers.size()
	var layer: String = layers[_stage_index]
	var buffer: PackedFloat32Array = _buffers[layer]
	_buffers[layer] = PackedFloat32Array()
	var size := length if loop else buffer.size()
	var stop := mini(size, _scan + CONVERT_CHUNK)
	for i in range(_scan, stop):
		buffer[i] *= _gain
	_pcm.append_array(to_wav(buffer.slice(_scan, stop)).data)
	_scan = stop
	if _scan < size:
		_buffers[layer] = buffer
		return
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = _pcm
	_pcm = PackedByteArray()
	_scan = 0
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = size
	stream.set_sync_stream(_stage_index, wav)
	_stage_index += 1
	if _stage_index >= layers.size():
		_buffers.clear()
		# As notas geradas só servem durante a geração (as peças quase não repetem notas
		# entre si, porque a duração entra na chave). Guardá-las custava 27 MB para sempre.
		_notes.clear()
		_stage = "pronto"


## Amostras float (-1..1) em AudioStreamWAV de 16 bits. A conversão é feita pelo motor
## (load_from_buffer de um WAV em float), muito mais rápido que amostra por amostra.
static func to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := samples.to_byte_array()
	var header := PackedByteArray()
	header.resize(44)
	header.encode_u32(0, 0x46464952)  # "RIFF"
	header.encode_u32(4, 36 + data.size())
	header.encode_u32(8, 0x45564157)  # "WAVE"
	header.encode_u32(12, 0x20746D66)  # "fmt "
	header.encode_u32(16, 16)
	header.encode_u16(20, 3)  # float
	header.encode_u16(22, 1)  # mono
	header.encode_u32(24, RATE)
	header.encode_u32(28, RATE * 4)
	header.encode_u16(32, 4)
	header.encode_u16(34, 32)
	header.encode_u32(36, 0x61746164)  # "data"
	header.encode_u32(40, data.size())
	header.append_array(data)
	return AudioStreamWAV.load_from_buffer(header, {"edit/trim": false, "edit/normalize": false})


## Bytes guardados no cache de notas (medições e testes).
static func cache_bytes() -> int:
	var total := 0
	for key: String in _notes:
		total += (_notes[key] as PackedFloat32Array).size() * 4
	return total


## Esquece as notas geradas (testes).
static func clear_cache() -> void:
	_notes.clear()
	_tables.clear()
	_table_jobs.clear()
