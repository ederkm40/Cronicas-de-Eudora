class_name EnemyGrid
extends RefCounted
## Grade espacial dos inimigos, montada uma vez por quadro pelo EnemyManager (0.12: saiu de
## dentro dele). Serve a separação entre inimigos e o "quem está neste ponto" dos projéteis.
##
## Como funciona: cada inimigo vira uma chave (célula << 16) | índice e a lista é ordenada
## com a ordenação nativa. Assim os inimigos de uma célula ficam juntos e em ordem de índice.
## Na 0.11 o começo de cada célula ficava num dicionário; agora fica num array denso que cobre
## só o retângulo de células ocupadas (bem mais barato de consultar). Se os inimigos estiverem
## espalhados demais (retângulo maior que MAX_CELLS), volta ao dicionário. Os vizinhos
## visitados e a ordem da visita são os mesmos nos dois casos: o resultado não muda.

const CELL := 1.5
const INDEX_BITS := 16
const INDEX_MASK := (1 << INDEX_BITS) - 1
const MAX_CELLS := 65536  ## Acima disso (inimigos muito espalhados), usa o dicionário.

## (célula local << 16) | índice, ordenado.
var sorted := PackedInt64Array()
var _start := PackedInt32Array()  ## célula local -> posição em `sorted` (-1 = vazia).
var _sparse := {}  ## Usado só quando o retângulo passa de MAX_CELLS.
var _dense := true
var _min_x := 0
var _min_z := 0
var _w := 0
var _h := 0


## Agrupa os `count` primeiros pontos por célula.
func build(positions: PackedVector3Array, count: int) -> void:
	sorted.resize(count)
	if count == 0:
		_w = 0
		_h = 0
		_dense = true
		return
	var min_x := floori(positions[0].x / CELL)
	var max_x := min_x
	var min_z := floori(positions[0].z / CELL)
	var max_z := min_z
	for i in range(1, count):
		var p := positions[i]
		var cx := floori(p.x / CELL)
		var cz := floori(p.z / CELL)
		min_x = mini(min_x, cx)
		max_x = maxi(max_x, cx)
		min_z = mini(min_z, cz)
		max_z = maxi(max_z, cz)
	_min_x = min_x
	_min_z = min_z
	_w = max_x - min_x + 1
	_h = max_z - min_z + 1
	_dense = _w * _h <= MAX_CELLS
	for i in count:
		var p := positions[i]
		var cell := (floori(p.x / CELL) - min_x) * _h + (floori(p.z / CELL) - min_z)
		sorted[i] = (cell << INDEX_BITS) | i
	sorted.sort()
	if _dense:
		_start.resize(_w * _h)
		_start.fill(-1)
	else:
		_sparse.clear()
	var previous := -1
	for k in count:
		var cell := sorted[k] >> INDEX_BITS
		if cell != previous:
			if _dense:
				_start[cell] = k
			else:
				_sparse[cell] = k
			previous = cell


## Posição em `sorted` onde a célula (x, z) começa, ou -1 se ela está vazia.
func first(x: int, z: int) -> int:
	var lx := x - _min_x
	var lz := z - _min_z
	if lx < 0 or lz < 0 or lx >= _w or lz >= _h:
		return -1
	if _dense:
		return _start[lx * _h + lz]
	return _sparse.get(lx * _h + lz, -1)


## Célula local de (x, z), para comparar com `sorted[k] >> INDEX_BITS`.
func local(x: int, z: int) -> int:
	return (x - _min_x) * _h + (z - _min_z)


## Empurrão de separação do inimigo `i` (mesma conta da 0.11, mesma ordem de vizinhos).
func separation(
	i: int, pos: Vector3, positions: PackedVector3Array, count: int, radius: float
) -> Vector3:
	var push := Vector3.ZERO
	var sep_sq := radius * radius
	var cx := floori(pos.x / CELL)
	var cz := floori(pos.z / CELL)
	var n := sorted.size()
	for x in range(cx - 1, cx + 2):
		var lx := x - _min_x
		if lx < 0 or lx >= _w:
			continue
		for z in range(cz - 1, cz + 2):
			var lz := z - _min_z
			if lz < 0 or lz >= _h:
				continue
			var cell := lx * _h + lz
			var k: int = _start[cell] if _dense else _sparse.get(cell, -1)
			if k == -1:
				continue
			while k < n and (sorted[k] >> INDEX_BITS) == cell:
				var j := sorted[k] & INDEX_MASK
				k += 1
				if j == i or j >= count:
					continue
				var other := positions[j]
				var away := Vector3(pos.x - other.x, 0.0, pos.z - other.z)
				var d_sq := away.length_squared()
				if d_sq < sep_sq and d_sq > 0.0001:
					var d := sqrt(d_sq)
					push += away / d * (radius - d)
	return push
