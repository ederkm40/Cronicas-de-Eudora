class_name SystemTimings
extends RefCounted
## Tempo de processamento por sistema (0.12-alpha). Desligado no jogo: cada sistema chama
## `begin()` e `end()` no seu `_process`, e com `enabled = false` isso custa só a leitura de
## uma variável (sem consultar o relógio). A cena de estresse liga, lê e zera a cada quadro
## (`take()`), para saber quanto cada sistema gastou.
##
## Os nomes são agrupados (várias armas em "armas", vários sistemas do mundo em "mundo").

static var enabled := false
static var _totals := {}  ## nome -> microssegundos acumulados desde o último take()


## Começo da medição: o relógio agora, ou 0 com a medição desligada.
static func begin() -> int:
	return Time.get_ticks_usec() if enabled else 0


## Fim da medição de um sistema (soma, se o mesmo nome aparecer mais de uma vez no quadro).
static func end(name: StringName, start: int) -> void:
	if start == 0:
		return
	_totals[name] = int(_totals.get(name, 0)) + Time.get_ticks_usec() - start


## Tempos acumulados (µs por sistema) desde a última chamada; zera para o próximo quadro.
static func take() -> Dictionary:
	var out := _totals
	_totals = {}
	return out


static func reset() -> void:
	_totals = {}
