class_name AutoWeapon
extends Node3D
## Raio arcano, a arma inicial: atira sozinha no inimigo mais próximo dentro do alcance.
## Os projéteis também usam arrays + MultiMesh, como os inimigos.
## Os valores base ficam nos @export. As melhorias mexem só nos modificadores abaixo,
## e os valores usados na partida (efetivos) são calculados a partir dos dois.

const SHOT_HEIGHT := 0.7

@export var fire_interval := 0.45  ## Segundos entre disparos, sem melhorias.
@export var attack_range := 11.0  ## Metros, sem melhorias.
@export var projectile_speed := 14.0
@export var projectile_damage := 10.0  ## Dano por projétil, sem melhorias.
@export var projectile_lifetime := 1.2  ## Segundos, sem melhorias (cresce junto com o alcance).
@export var hit_radius := 0.55
@export var spread_degrees := 10.0  ## Abertura entre projéteis quando há mais de um por disparo.
@export var max_projectiles := 256
@export var knockback := 1.2  ## Impulso (m/s) que cada acerto dá no inimigo.
@export_group("Raio em cadeia (evolução)")
@export var chain_targets := 2  ## Saltos por acerto (3 se o alvo estiver em chamas).
@export var chain_range := 4.0
@export var chain_damage_share := 0.6

# Modificadores das melhorias (1.0 e 0 = sem melhoria).
var damage_multiplier := 1.0
var fire_rate_multiplier := 1.0
var range_multiplier := 1.0
var extra_projectiles := 0

var player: Player
var enemies: EnemyManager
var shots_fired := 0  ## Total de projéteis disparados na partida (usado pelos testes).
var effects: GroundEffects
var chain_enabled := false  ## Raio em cadeia (evolução do Raio arcano).
var chain_hits := 0  ## Saltos da cadeia na partida (usado pelos testes).

var _positions := PackedVector3Array()
var _velocities := PackedVector3Array()
var _life := PackedFloat32Array()
var _cooldown := 0.0
var _multimesh: MultiMesh


func _ready() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	sphere.radial_segments = 8
	sphere.rings = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.85, 0.3)
	sphere.material = material

	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.mesh = sphere
	_multimesh.instance_count = max_projectiles
	_multimesh.visible_instance_count = 0

	var instance := MultiMeshInstance3D.new()
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-5000, -10, -5000), Vector3(10000, 20, 10000))
	add_child(instance)


func effective_damage() -> float:
	return projectile_damage * damage_multiplier


func effective_fire_interval() -> float:
	return fire_interval / fire_rate_multiplier


func effective_range() -> float:
	return attack_range * range_multiplier


func projectiles_per_shot() -> int:
	return 1 + extra_projectiles


func active_projectiles() -> int:
	return _positions.size()


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"armas", clock)


func _tick(delta: float) -> void:
	if player == null or not player.alive:
		return
	_try_fire(delta)
	_move_projectiles(delta)
	_draw_instances()


func _try_fire(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0 or _positions.size() >= max_projectiles:
		return
	var origin := player.global_position
	var target := _pick_target(origin)
	if target == -1:
		_cooldown = 0.0
		return
	var to_target := enemies.position_of(target) - origin
	to_target.y = 0.0
	var aim := to_target.normalized()
	# Vários projéteis saem em leque, centrados no alvo.
	var shots := projectiles_per_shot()
	var lifetime := projectile_lifetime * range_multiplier
	for k in shots:
		if _positions.size() >= max_projectiles:
			break
		var offset := deg_to_rad(spread_degrees) * (k - (shots - 1) * 0.5)
		_positions.append(Vector3(origin.x, SHOT_HEIGHT, origin.z))
		_velocities.append(aim.rotated(Vector3.UP, offset) * projectile_speed)
		_life.append(lifetime)
		shots_fired += 1
	_cooldown = effective_fire_interval()


## Mira o chefe quando ele está ao alcance; senão, o inimigo mais próximo.
## Assim o encontro final é decidido pelo chefe, e não por quem estiver mais perto na horda.
func _pick_target(origin: Vector3) -> int:
	var boss := enemies.boss_index()
	if boss != -1:
		var p := enemies.position_of(boss)
		var reach := effective_range()
		if Vector2(p.x - origin.x, p.z - origin.z).length_squared() <= reach * reach:
			return boss
	return enemies.nearest(origin, effective_range())


func _move_projectiles(delta: float) -> void:
	var i := _positions.size() - 1
	while i >= 0:
		_positions[i] += _velocities[i] * delta
		_life[i] -= delta
		var hit := enemies.hit_at(_positions[i], hit_radius)
		if hit != -1:
			_strike(hit, _velocities[i].normalized())
			_remove(i)
		elif _life[i] <= 0.0:
			_remove(i)
		i -= 1


## Um acerto: dano, empurrão e, com o Raio em cadeia, os saltos para os vizinhos.
func _strike(hit: int, direction: Vector3) -> void:
	var where := enemies.position_of(hit)
	var hit_id := enemies.id_of(hit)
	var burning := enemies.status_of(hit) & EnemyManager.STATUS_BURN != 0
	var amount := effective_damage()
	if amount <= 0.0:
		return
	enemies.apply_effects(hit, 0.0, 0.0, 0.0, direction * knockback)
	var killed := enemies.damage(hit, amount, WeaponCatalog.BOLT)
	if not chain_enabled:
		return
	# Vizinhos mais próximos do ponto do acerto, sem repetir o alvo atingido.
	var hops := chain_targets + (1 if burning else 0)
	var bonus := 1.25 if burning else 1.0
	var candidates := []
	for index in enemies.indices_in_radius(where, chain_range):
		if not killed and enemies.id_of(index) == hit_id:
			continue
		candidates.append([enemies.position_of(index).distance_squared_to(where), index])
	candidates.sort()
	var chosen := PackedInt32Array()
	for k in mini(hops, candidates.size()):
		chosen.append(candidates[k][1])
	chosen.sort()
	amount *= chain_damage_share * bonus
	for k in range(chosen.size() - 1, -1, -1):  # do maior índice para o menor
		var target := chosen[k]
		chain_hits += 1
		if effects:
			var to := enemies.position_of(target) - where
			effects.warn_strip(where, to, to.length(), 0.18, 0.12, Color(0.6, 1.0, 1.0, 0.9))
		enemies.damage(target, amount, WeaponCatalog.BOLT)


func _remove(index: int) -> void:
	var last := _positions.size() - 1
	_positions[index] = _positions[last]
	_velocities[index] = _velocities[last]
	_life[index] = _life[last]
	_positions.resize(last)
	_velocities.resize(last)
	_life.resize(last)


func _draw_instances() -> void:
	_multimesh.visible_instance_count = _positions.size()
	for i in _positions.size():
		_multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, _positions[i]))
