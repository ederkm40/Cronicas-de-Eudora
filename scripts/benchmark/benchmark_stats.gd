extends RefCounted
## Estatística da medição de desempenho (0.11-alpha): resumos por janela e a combinação
## das janelas, com o critério de estabilidade. Sem estado: só funções estáticas.
## Sem `class_name`: fica fora da build publicada (ver stress_benchmark.gd).

## Coeficiente de variação máximo (desvio / média) do tempo de quadro médio entre as janelas
## para a medição ser considerada estável.
const STABLE_CV := 0.15


## Média, mínimo, máximo e percentis (p50, p95, p99) de uma série.
static func summary(values: PackedFloat32Array) -> Dictionary:
	if values.is_empty():
		return {"n": 0, "media": 0.0, "min": 0.0, "max": 0.0, "p50": 0.0, "p95": 0.0, "p99": 0.0}
	var sorted := values.duplicate()
	sorted.sort()
	var total := 0.0
	for v in sorted:
		total += v
	return {
		"n": sorted.size(),
		"media": snappedf(total / sorted.size(), 0.001),
		"min": snappedf(sorted[0], 0.001),
		"max": snappedf(sorted[sorted.size() - 1], 0.001),
		"p50": snappedf(percentile(sorted, 0.50), 0.001),
		"p95": snappedf(percentile(sorted, 0.95), 0.001),
		"p99": snappedf(percentile(sorted, 0.99), 0.001),
	}


## Percentil por interpolação linear numa série JÁ ordenada.
static func percentile(sorted: PackedFloat32Array, q: float) -> float:
	if sorted.is_empty():
		return 0.0
	var pos := clampf(q, 0.0, 1.0) * (sorted.size() - 1)
	var lo := int(floor(pos))
	var hi := mini(lo + 1, sorted.size() - 1)
	return lerpf(sorted[lo], sorted[hi], pos - lo)


## Média da fração `fraction` de maiores valores (ex.: 1% dos quadros mais lentos).
static func mean_of_worst(values: PackedFloat32Array, fraction: float) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	var n := maxi(1, int(ceil(sorted.size() * fraction)))
	var total := 0.0
	for i in n:
		total += sorted[sorted.size() - 1 - i]
	return total / n


## Coeficiente de variação (desvio padrão / média) de uma lista de números.
static func coefficient_of_variation(values: Array) -> float:
	if values.size() < 2:
		return 0.0
	var mean := 0.0
	for v in values:
		mean += float(v)
	mean /= values.size()
	if is_zero_approx(mean):
		return 0.0
	var acc := 0.0
	for v in values:
		acc += pow(float(v) - mean, 2.0)
	return sqrt(acc / (values.size() - 1)) / absf(mean)


static func median(values: Array) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	var mid := sorted.size() / 2
	if sorted.size() % 2 == 1:
		return float(sorted[mid])
	return (float(sorted[mid - 1]) + float(sorted[mid])) / 2.0


## Combina as janelas: mediana entre janelas de cada métrica e a estabilidade.
## O resultado só é "estavel" se o tempo de quadro médio variou até STABLE_CV entre janelas.
static func combine(windows: Array) -> Dictionary:
	var pick := func(path: Array) -> Array:
		var out := []
		for w: Dictionary in windows:
			var v: Variant = w
			for key: String in path:
				v = v[key]
			out.append(float(v))
		return out
	var frame_means: Array = pick.call(["quadro_ms", "media"])
	var cv := coefficient_of_variation(frame_means)
	return {
		"fps_medio": snappedf(median(pick.call(["fps_medio"])), 0.01),
		"fps_1pct_baixo": snappedf(median(pick.call(["fps_1pct_baixo"])), 0.01),
		"quadro_ms_medio": snappedf(median(frame_means), 0.001),
		"quadro_ms_p50": snappedf(median(pick.call(["quadro_ms", "p50"])), 0.001),
		"quadro_ms_p95": snappedf(median(pick.call(["quadro_ms", "p95"])), 0.001),
		"quadro_ms_p99": snappedf(median(pick.call(["quadro_ms", "p99"])), 0.001),
		"draw_calls_mediana": median(pick.call(["draw_calls", "p50"])),
		"draw_calls_max": median(pick.call(["draw_calls", "max"])),
		"objetos_mediana": median(pick.call(["objetos", "p50"])),
		"primitivas_mediana": median(pick.call(["primitivas", "p50"])),
		"inimigos_mediana": median(pick.call(["inimigos", "p50"])),
		"lacaios_mediana": median(pick.call(["lacaios", "p50"])),
		"entidades_mediana": median(pick.call(["entidades", "p50"])),
		"efeitos_mediana": median(pick.call(["efeitos", "p50"])),
		"cv_quadro": snappedf(cv, 0.0001),
		"estavel": windows.size() >= 2 and cv <= STABLE_CV,
	}


## Calibração da CPU (0.12-alpha): tempo (ms) de uma conta fixa em GDScript, o menor de
## `rounds` tentativas. Não mede o jogo: mede a máquina. Duas medições só são comparáveis
## quando a calibração das duas ficou próxima (ver tools/desempenho/comparar_desempenho.py);
## no CI, cada rodada pode cair numa máquina diferente.
static func calibrate(rounds: int = 5) -> float:
	var best := INF
	for r in rounds:
		var start := Time.get_ticks_usec()
		var acc := Vector3.ZERO
		var x := 0.5
		for i in 60000:
			x = fmod(x * 1.000037 + 0.123, 7.0)
			acc += Vector3(sin(x), x * 0.5, float(i & 255)).normalized()
		var elapsed := (Time.get_ticks_usec() - start) / 1000.0
		if acc.x == 12345.0:  # nunca: só impede que a conta seja descartada
			elapsed += 1.0
		best = minf(best, elapsed)
	return snappedf(best, 0.01)
