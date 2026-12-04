class_name MusicaProcedural
extends RefCounted
## Duas faixas curtas em laço, sintetizadas em código (sem arquivo de áudio), só para o
## protótipo ter "música" de verdade para testar a transição: uma calma (exploração) e uma
## tensa (combate). Notas e ritmo próprios, sem relação com músicas de outros jogos.

const RATE := 22050
const SEGUNDOS := 8.0

## Lá menor - Fá - Dó - Sol (frequências das fundamentais, em Hz).
const ACORDES := [220.0, 174.61, 261.63, 196.0]


static func faixa(nome: String) -> AudioStreamWAV:
	var total := int(SEGUNDOS * RATE)
	var dados := PackedByteArray()
	dados.resize(total * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in total:
		var t := float(i) / RATE
		var v := _calma(t) if nome == "calma" else _combate(t, rng.randf() * 2.0 - 1.0)
		dados.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = dados
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = total
	return s


static func _onda(t: float, f: float) -> float:
	return sin(TAU * f * t)


## 2 s por acorde: um fundo suave e um arpejo lento de três notas.
static func _calma(t: float) -> float:
	var raiz: float = ACORDES[int(t / 2.0) % ACORDES.size()]
	var fundo := (_onda(t, raiz * 0.5) + _onda(t, raiz * 0.75) * 0.5) * 0.18
	var passo := fmod(t, 0.5)
	var nota: float = raiz * [1.0, 1.2, 1.5, 2.0][int(t / 0.5) % 4]
	var arpejo := _onda(t, nota) * exp(-passo * 5.0) * 0.28
	return fundo + arpejo


## Pulso grave a 150 batidas por minuto, uma nota "quadrada" e um chiado de prato.
static func _combate(t: float, ruido: float) -> float:
	var raiz: float = ACORDES[int(t / 2.0) % ACORDES.size()]
	var batida := fmod(t, 0.4)
	var grave := _onda(t, raiz * 0.25) * exp(-batida * 9.0) * 0.55
	var meia := fmod(t, 0.2)
	var nota := signf(_onda(t, raiz * (1.5 if int(t / 0.2) % 4 == 3 else 1.0))) * 0.08
	nota *= exp(-meia * 6.0)
	var prato := ruido * exp(-fmod(t + 0.2, 0.4) * 30.0) * 0.12
	return grave + nota + prato
