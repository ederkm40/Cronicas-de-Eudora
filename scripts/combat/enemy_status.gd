class_name EnemyStatus
extends RefCounted
## Estados elementais de todos os inimigos, em arrays compactos (um bloco por inimigo).
## As regras de cada estado vêm de res://data/elementos.json ("estados"). Quem aplica é o
## ElementalCombat; o EnemyManager consulta lentidão, dano recebido, armadura e dano por segundo.

const NONE := 0
const FROZE := 1  ## O acúmulo congelou o alvo.
const DETONATE := 2  ## O acúmulo detonou a marca.

var state_ids: Array[String] = []
var rules: Array[Dictionary] = []
var size := 0  ## Quantos estados existem (tamanho do bloco de cada inimigo).

var last_heal := 0.0  ## Cura gerada pelo sangramento no último tick (o EnemyManager repassa).

var _stacks := PackedByteArray()
var _timer := PackedFloat32Array()
var _dot := PackedFloat32Array()  ## Dano por segundo de cada acúmulo.
var _frozen := PackedFloat32Array()
var _stun := PackedFloat32Array()
var _count := 0


func _init() -> void:
	for state: Dictionary in ContentDB.list("estados"):
		state_ids.append(String(state.id))
		rules.append(state)
	size = state_ids.size()


func index_of(state: String) -> int:
	return state_ids.find(state)


func append() -> void:
	_count += 1
	_stacks.resize(_count * size)
	_timer.resize(_count * size)
	_dot.resize(_count * size)
	var b := (_count - 1) * size
	for s in size:
		_stacks[b + s] = 0
		_timer[b + s] = 0.0
		_dot[b + s] = 0.0
	_frozen.append(0.0)
	_stun.append(0.0)


## O último inimigo ocupa o lugar de `index` (o mesmo que o EnemyManager faz).
func remove(index: int) -> void:
	var last := _count - 1
	if index != last:
		for s in size:
			_stacks[index * size + s] = _stacks[last * size + s]
			_timer[index * size + s] = _timer[last * size + s]
			_dot[index * size + s] = _dot[last * size + s]
		_frozen[index] = _frozen[last]
		_stun[index] = _stun[last]
	_count = last
	_stacks.resize(_count * size)
	_timer.resize(_count * size)
	_dot.resize(_count * size)
	_frozen.resize(_count)
	_stun.resize(_count)


## Aplica um acúmulo do estado `s`. `hit` é o dano do golpe; `potency` aumenta duração e força.
## Retorna NONE, FROZE ou DETONATE.
func apply(i: int, s: int, hit: float, potency: float = 1.0, can_freeze: bool = true) -> int:
	if s < 0 or i < 0 or i >= _count:
		return NONE
	var rule := rules[s]
	var k := i * size + s
	var stacks := mini(_stacks[k] + 1, int(rule.get("max_acumulos", 1)))
	_stacks[k] = stacks
	_timer[k] = maxf(_timer[k], float(rule.get("duracao", 2.0)) * (0.5 + 0.5 * potency))
	if rule.has("dps"):
		_dot[k] = maxf(_dot[k], hit * float(rule.dps) * potency)
	if rule.get("atordoa", false) and can_freeze:
		_stun[i] = maxf(_stun[i], float(rule.get("duracao", 1.0)))
	if rule.has("congela_em") and stacks >= int(rule.congela_em):
		_stacks[k] = 0
		if can_freeze:
			_frozen[i] = float(rule.get("congelamento", 1.0)) * potency
			return FROZE
	if rule.has("detona_em") and stacks >= int(rule.detona_em):
		_stacks[k] = 0
		_timer[k] = 0.0
		return DETONATE
	return NONE


func stun(i: int, seconds: float) -> void:
	_stun[i] = maxf(_stun[i], seconds)


func freeze(i: int, seconds: float) -> void:
	_frozen[i] = maxf(_frozen[i], seconds)


func thaw(i: int) -> void:
	_frozen[i] = 0.0


func clear(i: int, s: int) -> void:
	if s >= 0:
		_stacks[i * size + s] = 0
		_timer[i * size + s] = 0.0


func stacks(i: int, s: int) -> int:
	return _stacks[i * size + s] if s >= 0 and i < _count else 0


func has(i: int, s: int) -> bool:
	return stacks(i, s) > 0


func is_frozen(i: int) -> bool:
	return _frozen[i] > 0.0


func is_stunned(i: int) -> bool:
	return _stun[i] > 0.0


## Passa o tempo de um inimigo. Retorna o dano contínuo deste quadro (queimadura, veneno,
## sangramento) e guarda em `last_heal` a parte que cura o jogador.
func tick(i: int, delta: float) -> float:
	last_heal = 0.0
	if _frozen[i] > 0.0:
		_frozen[i] -= delta
	if _stun[i] > 0.0:
		_stun[i] -= delta
	var total := 0.0
	var b := i * size
	for s in size:
		var k := b + s
		if _stacks[k] == 0:
			continue
		_timer[k] -= delta
		if _timer[k] <= 0.0:
			_stacks[k] = 0
			_dot[k] = 0.0
			continue
		if _dot[k] > 0.0:
			var dealt := _dot[k] * _stacks[k] * delta
			total += dealt
			last_heal += dealt * float(rules[s].get("roubo_vida", 0.0))
	return total


## Multiplicador de velocidade (0 = parado por congelamento ou atordoamento).
func speed_factor(i: int) -> float:
	if _frozen[i] > 0.0 or _stun[i] > 0.0:
		return 0.0
	var factor := 1.0
	var b := i * size
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has("lentidao"):
			factor -= float(rules[s].lentidao) * _stacks[b + s]
	return maxf(factor, 0.25)


## Multiplicador do dano recebido (maldição, vulnerável, desequilibrado).
func damage_taken(i: int) -> float:
	return 1.0 + _sum(i, "dano_recebido")


## Pontos de armadura perdidos (abalado), em fração.
func armor_loss(i: int) -> float:
	return _sum(i, "armadura")


## Multiplicador do dano de contato (ofuscado).
func contact_factor(i: int) -> float:
	return maxf(0.2, 1.0 - _flag(i, "dano_causado"))


## Fração de cada golpe que salta para outro inimigo (eletrizado).
func jump_fraction(i: int) -> float:
	return _flag(i, "salto")


func active_count(i: int) -> int:
	var n := 0
	for s in size:
		if _stacks[i * size + s] > 0:
			n += 1
	return n


func _sum(i: int, key: String) -> float:
	var total := 0.0
	var b := i * size
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has(key):
			total += float(rules[s][key]) * _stacks[b + s]
	return total


func _flag(i: int, key: String) -> float:
	var b := i * size
	var best := 0.0
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has(key):
			best = maxf(best, float(rules[s][key]))
	return best
