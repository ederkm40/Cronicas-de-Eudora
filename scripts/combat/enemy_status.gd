class_name EnemyStatus
extends RefCounted
## Estados elementais de todos os inimigos, em arrays compactos (um bloco por inimigo).
## As regras de cada estado vêm de res://data/elementos.json ("estados"). Quem aplica é o
## ElementalCombat; o EnemyManager consulta lentidão, dano recebido, armadura e dano por segundo.
##
## Desempenho (0.12): cada inimigo tem uma máscara de bits com os estados ativos. Quem não tem
## nenhum estado (a maioria) responde na hora, sem percorrer a lista de estados; quem tem, só
## olha os estados ligados, na mesma ordem de antes (os resultados são idênticos). Os números
## das regras ficam em arrays de 64 bits (o mesmo valor do JSON), sem consultar dicionários.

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
var _mask := PackedInt32Array()  ## Bit s ligado = o estado s tem acúmulos (0.12).
var _full := false  ## Mais de 30 estados: sem máscara (sempre percorre todos).
## Números das regras por estado (0 quando a regra não tem a chave): mesma conta de antes.
var _slow := PackedFloat64Array()
var _taken := PackedFloat64Array()
var _armor := PackedFloat64Array()
var _dealt := PackedFloat64Array()
var _jump := PackedFloat64Array()
var _steal := PackedFloat64Array()


func _init() -> void:
	for state: Dictionary in ContentDB.list("estados"):
		state_ids.append(String(state.id))
		rules.append(state)
	size = state_ids.size()
	_full = size > 30
	for rule in rules:
		_slow.append(float(rule.get("lentidao", 0.0)))
		_taken.append(float(rule.get("dano_recebido", 0.0)))
		_armor.append(float(rule.get("armadura", 0.0)))
		_dealt.append(float(rule.get("dano_causado", 0.0)))
		_jump.append(float(rule.get("salto", 0.0)))
		_steal.append(float(rule.get("roubo_vida", 0.0)))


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
	_mask.append(0)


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
		_mask[index] = _mask[last]
	_count = last
	_stacks.resize(_count * size)
	_timer.resize(_count * size)
	_dot.resize(_count * size)
	_frozen.resize(_count)
	_stun.resize(_count)
	_mask.resize(_count)


## Liga ou desliga o bit do estado `s` conforme os acúmulos.
func _sync_bit(i: int, s: int) -> void:
	if _stacks[i * size + s] > 0:
		_mask[i] |= 1 << s
	else:
		_mask[i] &= ~(1 << s)


## Nenhum estado ativo (com máscara): as consultas devolvem o valor neutro na hora.
func _none(i: int) -> bool:
	return not _full and _mask[i] == 0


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
		_sync_bit(i, s)
		if can_freeze:
			_frozen[i] = float(rule.get("congelamento", 1.0)) * potency
			return FROZE
	if rule.has("detona_em") and stacks >= int(rule.detona_em):
		_stacks[k] = 0
		_timer[k] = 0.0
		_sync_bit(i, s)
		return DETONATE
	_sync_bit(i, s)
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
		_sync_bit(i, s)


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
	if _none(i):
		return total
	var b := i * size
	for s in size:
		var k := b + s
		if _stacks[k] == 0:
			continue
		_timer[k] -= delta
		if _timer[k] <= 0.0:
			_stacks[k] = 0
			_dot[k] = 0.0
			_mask[i] &= ~(1 << s)
			continue
		if _dot[k] > 0.0:
			var dealt := _dot[k] * _stacks[k] * delta
			total += dealt
			last_heal += dealt * _steal[s]
	return total


## Multiplicador de velocidade (0 = parado por congelamento ou atordoamento).
func speed_factor(i: int) -> float:
	if _frozen[i] > 0.0 or _stun[i] > 0.0:
		return 0.0
	var factor := 1.0
	if _none(i):
		return factor
	var b := i * size
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has("lentidao"):
			factor -= _slow[s] * _stacks[b + s]
	return maxf(factor, 0.25)


## Multiplicador do dano recebido (maldição, vulnerável, desequilibrado).
func damage_taken(i: int) -> float:
	return 1.0 + _sum(i, _taken, "dano_recebido")


## Pontos de armadura perdidos (abalado), em fração.
func armor_loss(i: int) -> float:
	return _sum(i, _armor, "armadura")


## Multiplicador do dano de contato (ofuscado).
func contact_factor(i: int) -> float:
	return maxf(0.2, 1.0 - _flag(i, _dealt, "dano_causado"))


## Fração de cada golpe que salta para outro inimigo (eletrizado).
func jump_fraction(i: int) -> float:
	return _flag(i, _jump, "salto")


func active_count(i: int) -> int:
	if _none(i):
		return 0
	var n := 0
	for s in size:
		if _stacks[i * size + s] > 0:
			n += 1
	return n


## Soma valor × acúmulos dos estados ativos que têm a chave (mesma ordem e conta de antes).
func _sum(i: int, values: PackedFloat64Array, key: String) -> float:
	var total := 0.0
	if _none(i):
		return total
	var b := i * size
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has(key):
			total += values[s] * _stacks[b + s]
	return total


func _flag(i: int, values: PackedFloat64Array, key: String) -> float:
	var best := 0.0
	if _none(i):
		return best
	var b := i * size
	for s in size:
		if _stacks[b + s] > 0 and rules[s].has(key):
			best = maxf(best, values[s])
	return best
