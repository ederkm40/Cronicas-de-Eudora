class_name SkillEntities
extends Node3D
## O que as armas de dados deixam no mundo: projéteis, órbitas, zonas, invocações, torres,
## armadilhas e impactos avisados. Tudo em listas simples e desenhado com um MultiMesh só
## (esferas com cor e tamanho por instância). Zonas e avisos usam o GroundEffects.

const CAPACITY := 600
const FLOATS := 16
const ORBIT_HIT_COOLDOWN := 0.5
const ZONE_TICK := 0.5

var runtime: SkillRuntime

var projectiles: Array[Dictionary] = []
var zones: Array[Dictionary] = []
var summons: Array[Dictionary] = []
var towers: Array[Dictionary] = []
var traps: Array[Dictionary] = []
var impacts: Array[Dictionary] = []
var _orbit_angle := {}
var _orbit_cooldown := {}  ## "arma:id do inimigo" -> tempo
var _multimesh: MultiMesh
var _buffer := PackedFloat32Array()


func _ready() -> void:
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 10
	sphere.rings = 5
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sphere.material = material
	_multimesh.mesh = sphere
	_multimesh.instance_count = CAPACITY
	_multimesh.visible_instance_count = 0
	_buffer.resize(CAPACITY * FLOATS)
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-5000, -10, -5000), Vector3(10000, 20, 10000))
	add_child(instance)


## Ajusta as invocações ao número atual (e remove as de armas que saíram).
func sync(weapons: Array[Dictionary]) -> void:
	var by_id := {}
	for w in weapons:
		by_id[w.id] = w
	var kept: Array[Dictionary] = []
	for s in summons:
		var keep: bool = by_id.has(s.weapon) and not MinionArmy.is_minion_weapon(by_id[s.weapon])
		if keep or s.has("time"):
			kept.append(s)
	summons = kept
	for w in weapons:
		if w.behavior != "invocacao" or MinionArmy.is_minion_weapon(w):
			continue
		var want := maxi(1, int(w.s.get("quantidade", 1)))
		var have := 0
		for s in summons:
			if s.weapon == w.id and not s.has("time"):
				have += 1
		var origin := runtime.player.global_position if runtime.player else Vector3.ZERO
		while have < want:
			var angle := randf() * TAU
			(
				summons
				. append(
					{
						"weapon": w.id,
						"pos": origin + Vector3(cos(angle), 0.0, sin(angle)) * 1.2,
						"cd": 0.0,
					}
				)
			)
			have += 1


func _weapon(id: StringName) -> Dictionary:
	return runtime.find(id)


## Companheiros temporários (habilidades de classe e efeitos): somem depois de `duration` s.
func summon(w: Dictionary, amount: int, duration: float) -> void:
	var origin := runtime.player.global_position
	for n in amount:
		var angle := TAU * n / maxi(1, amount) + randf() * 0.5
		var pos := origin + Vector3(cos(angle), 0.0, sin(angle)) * 1.2
		summons.append({"weapon": w.id, "pos": pos, "cd": 0.0, "time": duration})


func temporary_summons() -> int:
	var n := 0
	for s in summons:
		if s.has("time"):
			n += 1
	return n


## Disparo das armas com temporizador. Retorna false se não havia alvo (tenta de novo logo).
func fire(w: Dictionary) -> bool:
	var player := runtime.player
	var enemies := runtime.enemies
	var origin := player.global_position
	match String(w.behavior):
		"projetil":
			var target := enemies.nearest(origin, float(w.s.alcance))
			if target < 0:
				return false
			var forward := enemies.position_of(target) - origin
			forward.y = 0.0
			_shoot(w, origin, forward.normalized())
		"zona":
			var center := origin
			if int(w.s.get("alvo", 1)) == 1:
				var target := enemies.nearest(origin, float(w.s.get("alcance", 8.0)))
				if target < 0:
					return false
				center = enemies.position_of(target)
			for n in maxi(1, int(w.s.get("quantidade", 1))):
				var spot := center + _jitter(1.2 * n)
				zones.append({"weapon": w.id, "pos": spot, "time": float(w.s.duracao), "tick": 0.0})
				if runtime.effects:
					runtime.effects.warn_disc(
						spot, float(w.s.raio), float(w.s.duracao), runtime.element_color(w, 0.35)
					)
		"impacto":
			var spots := _targets(origin, float(w.s.get("alcance", 9.0)), int(w.s.quantidade))
			if spots.is_empty():
				return false
			for spot in spots:
				impacts.append({"weapon": w.id, "pos": spot, "time": float(w.s.get("atraso", 0.6))})
				if runtime.effects:
					runtime.effects.warn_disc(
						spot,
						float(w.s.raio),
						float(w.s.get("atraso", 0.6)),
						runtime.element_color(w)
					)
		"torre":
			_place(towers, w, origin, float(w.s.duracao))
		"armadilha":
			_place(traps, w, origin, float(w.s.duracao))
		"orbita", "invocacao":
			return true
	return true


func _shoot(w: Dictionary, origin: Vector3, forward: Vector3) -> void:
	var amount := maxi(1, int(w.s.get("quantidade", 1)))
	var spread := deg_to_rad(float(w.s.get("espalhamento", 12.0)))
	for n in amount:
		var offset := (
			0.0 if amount == 1 else lerpf(-spread * 0.5, spread * 0.5, float(n) / (amount - 1))
		)
		if amount > 1 and spread >= TAU * 0.75:
			offset = TAU * n / amount
		var dir := forward.rotated(Vector3.UP, offset)
		(
			projectiles
			. append(
				{
					"weapon": w.id,
					"pos": origin + Vector3(0, 0.6, 0),
					"dir": dir,
					"left": float(w.s.alcance),
					"pierce": int(w.s.get("perfuracao", 0)),
					"hit": {},
				}
			)
		)


func _place(list: Array[Dictionary], w: Dictionary, origin: Vector3, duration: float) -> void:
	var mine := 0
	for item in list:
		if item.weapon == w.id:
			mine += 1
	if mine >= maxi(1, int(w.s.get("quantidade", 1))):
		for k in list.size():
			if list[k].weapon == w.id:
				list.remove_at(k)
				break
	list.append({"weapon": w.id, "pos": origin + _jitter(0.8), "time": duration, "cd": 0.3})


func _jitter(size: float) -> Vector3:
	return Vector3(randf_range(-size, size), 0.0, randf_range(-size, size))


## Pontos sobre até `amount` inimigos aleatórios no alcance.
func _targets(origin: Vector3, reach: float, amount: int) -> Array[Vector3]:
	var found := runtime.enemies.indices_in_radius(origin, reach)
	var spots: Array[Vector3] = []
	if found.is_empty():
		return spots
	for n in amount:
		spots.append(runtime.enemies.position_of(found[randi() % found.size()]))
	return spots


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"habilidades", clock)


func _tick(delta: float) -> void:
	if runtime == null or runtime.player == null or not runtime.player.alive:
		return
	_move_projectiles(delta)
	_orbits(delta)
	_tick_zones(delta)
	_tick_impacts(delta)
	_tick_summons(delta)
	_tick_towers(delta)
	_tick_traps(delta)
	_draw()


func _move_projectiles(delta: float) -> void:
	var enemies := runtime.enemies
	var k := projectiles.size() - 1
	while k >= 0:
		var p := projectiles[k]
		var w := _weapon(p.weapon)
		if w.is_empty():
			projectiles.remove_at(k)
			k -= 1
			continue
		var speed := float(w.s.get("velocidade", 12.0))
		if float(w.s.get("teleguiado", 0.0)) > 0.0:
			var target := enemies.nearest(p.pos, 6.0)
			if target >= 0:
				var want: Vector3 = enemies.position_of(target) + Vector3(0, 0.6, 0) - p.pos
				want.y = 0.0
				p.dir = p.dir.slerp(want.normalized(), clampf(6.0 * delta, 0.0, 1.0)).normalized()
		var step := speed * delta
		p.pos += p.dir * step
		p.left -= step
		var hit := enemies.hit_at(p.pos, 0.35)
		var done: bool = p.left <= 0.0
		if hit >= 0 and not p.hit.has(enemies.id_of(hit)):
			p.hit[enemies.id_of(hit)] = true
			var blast := float(w.s.get("raio_explosao", 0.0))
			if blast > 0.0:
				for i in enemies.indices_in_radius(p.pos, blast):
					runtime.strike(i, w)
				if runtime.effects:
					runtime.effects.burst(p.pos, 0.2, blast, 0.25, runtime.element_color(w))
			else:
				runtime.strike(hit, w)
			p.pierce -= 1
			done = done or p.pierce < 0
		if done:
			projectiles.remove_at(k)
		k -= 1


func orbit_positions(w: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var count := maxi(1, int(w.s.get("quantidade", 1)))
	var angle := float(_orbit_angle.get(w.id, 0.0))
	var center := runtime.player.global_position
	for n in count:
		var a := angle + TAU * n / count
		out.append(center + Vector3(cos(a), 0.0, sin(a)) * float(w.s.get("raio", 2.0)))
	return out


func _orbits(delta: float) -> void:
	var enemies := runtime.enemies
	for key in _orbit_cooldown.keys():
		_orbit_cooldown[key] -= delta
		if _orbit_cooldown[key] <= 0.0:
			_orbit_cooldown.erase(key)
	for w in runtime.weapons:
		if w.behavior != "orbita":
			continue
		_orbit_angle[w.id] = (
			float(_orbit_angle.get(w.id, 0.0)) + float(w.s.get("giro", 3.0)) * delta
		)
		for point in orbit_positions(w):
			for i in enemies.indices_in_radius(point, 0.55):
				if i >= enemies.count:
					continue  # um golpe pode matar vários: a lista pode ter encolhido
				var key := "%s:%d" % [w.id, enemies.id_of(i)]
				if _orbit_cooldown.has(key):
					continue
				_orbit_cooldown[key] = float(w.s.get("recarga_acerto", ORBIT_HIT_COOLDOWN))
				runtime.strike(i, w)


func _tick_zones(delta: float) -> void:
	var k := zones.size() - 1
	while k >= 0:
		var z := zones[k]
		var w := _weapon(z.weapon)
		z.time -= delta
		z.tick -= delta
		if w.is_empty() or z.time <= 0.0:
			zones.remove_at(k)
		elif z.tick <= 0.0:
			z.tick = ZONE_TICK
			for i in runtime.enemies.indices_in_radius(z.pos, float(w.s.raio)):
				if i >= runtime.enemies.count:
					continue  # um golpe pode matar vários: a lista pode ter encolhido
				if w.element_id == "vento":  # puxa antes do golpe: depois ele pode ter morrido
					var pull: Vector3 = z.pos - runtime.enemies.position_of(i)
					runtime.enemies.apply_effects(i, 0.0, 0.0, 0.0, pull.normalized() * 1.5)
				runtime.strike(i, w, ZONE_TICK * 2.0)
		k -= 1


func _tick_impacts(delta: float) -> void:
	var k := impacts.size() - 1
	while k >= 0:
		var hit := impacts[k]
		hit.time -= delta
		if hit.time <= 0.0:
			var w := _weapon(hit.weapon)
			impacts.remove_at(k)
			if not w.is_empty():
				for i in runtime.enemies.indices_in_radius(hit.pos, float(w.s.raio)):
					runtime.strike(i, w)
				if runtime.effects:
					runtime.effects.burst(
						hit.pos, 0.3, float(w.s.raio), 0.3, runtime.element_color(w)
					)
		k -= 1


func _tick_summons(delta: float) -> void:
	var enemies := runtime.enemies
	var home := runtime.player.global_position
	var k := summons.size() - 1
	while k >= 0:
		var s := summons[k]
		k -= 1
		var w := _weapon(s.weapon)
		if s.has("time"):
			s.time -= delta
			if s.time <= 0.0 or w.is_empty():
				summons.remove_at(k + 1)
				continue
		if w.is_empty():
			continue
		s.cd -= delta
		var target := enemies.nearest(s.pos, float(w.s.get("raio", 9.0)))
		var goal: Vector3 = home
		if target >= 0 and enemies.position_of(target).distance_to(home) < 11.0:
			goal = enemies.position_of(target)
		var to: Vector3 = goal - s.pos
		to.y = 0.0
		var reach := float(w.s.get("alcance", 1.0))
		if target >= 0 and to.length() <= reach + enemies.body_radius(target):
			if s.cd <= 0.0:
				s.cd = float(w.s.get("intervalo", 0.8))
				runtime.strike(target, w)
		elif to.length() > 1.4 or target >= 0:
			s.pos += to.normalized() * minf(float(w.s.get("velocidade", 6.0)) * delta, to.length())


func _tick_towers(delta: float) -> void:
	var k := towers.size() - 1
	while k >= 0:
		var t := towers[k]
		var w := _weapon(t.weapon)
		t.time -= delta
		t.cd -= delta
		if w.is_empty() or t.time <= 0.0:
			towers.remove_at(k)
		elif t.cd <= 0.0:
			var target := runtime.enemies.nearest(t.pos, float(w.s.get("alcance", 7.0)))
			if target >= 0:
				t.cd = float(w.s.get("cadencia", 0.7))
				var where := runtime.enemies.position_of(target)
				runtime.strike(target, w)
				if runtime.effects:
					runtime.effects.burst(where, 0.1, 0.6, 0.15, runtime.element_color(w))
		k -= 1


func _tick_traps(delta: float) -> void:
	var k := traps.size() - 1
	while k >= 0:
		var t := traps[k]
		var w := _weapon(t.weapon)
		t.time -= delta
		t.cd -= delta
		var radius := float(w.s.get("raio", 2.0)) if not w.is_empty() else 0.0
		if w.is_empty() or t.time <= 0.0:
			traps.remove_at(k)
		elif t.cd <= 0.0 and runtime.enemies.hit_at(t.pos, radius * 0.5) >= 0:
			traps.remove_at(k)
			for i in runtime.enemies.indices_in_radius(t.pos, radius):
				runtime.strike(i, w)
			if runtime.effects:
				runtime.effects.burst(t.pos, 0.3, radius, 0.3, runtime.element_color(w))
		k -= 1


func _draw() -> void:
	var n := 0
	for p in projectiles:
		n = _put(n, p.pos, 0.28, _weapon(p.weapon))
	for w in runtime.weapons:
		if w.behavior == "orbita":
			for point in orbit_positions(w):
				n = _put(n, point + Vector3(0, 0.7, 0), 0.45, w)
	for s in summons:
		n = _put(n, s.pos + Vector3(0, 0.45, 0), 0.55, _weapon(s.weapon))
	for t in towers:
		n = _put(n, t.pos + Vector3(0, 0.8, 0), 0.7, _weapon(t.weapon))
	for t in traps:
		n = _put(n, t.pos + Vector3(0, 0.08, 0), 0.4, _weapon(t.weapon))
	_multimesh.buffer = _buffer
	_multimesh.visible_instance_count = n


func _put(n: int, pos: Vector3, size: float, w: Dictionary) -> int:
	if n >= CAPACITY or w.is_empty():
		return n
	var b := n * FLOATS
	var color := runtime.element_color(w, 1.0)
	_buffer[b + 0] = size
	_buffer[b + 1] = 0.0
	_buffer[b + 2] = 0.0
	_buffer[b + 3] = pos.x
	_buffer[b + 4] = 0.0
	_buffer[b + 5] = size
	_buffer[b + 6] = 0.0
	_buffer[b + 7] = pos.y
	_buffer[b + 8] = 0.0
	_buffer[b + 9] = 0.0
	_buffer[b + 10] = size
	_buffer[b + 11] = pos.z
	_buffer[b + 12] = color.r
	_buffer[b + 13] = color.g
	_buffer[b + 14] = color.b
	_buffer[b + 15] = 1.0
	return n + 1


func count_all() -> int:
	return projectiles.size() + zones.size() + summons.size() + towers.size() + traps.size()
