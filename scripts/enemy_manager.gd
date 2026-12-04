class_name EnemyManager
extends Node3D
## Controla todos os inimigos de uma vez, sem um nó por inimigo.
## Os dados ficam em arrays paralelos; o desenho fica com o EnemyRenderer (um MultiMesh
## por tipo de inimigo).
## Assim dá para ter centenas de inimigos na tela no celular.
##
## Tipos (ver EnemyTypes): Errante (comum), Espreitador (rápido), Couraçado (resistente),
## Lançador (atirador), Volátil (explosivo) e o chefe, Sentinela do Eco. O comportamento
## de cada tipo fica em _move(). O chefe só é movido pelo BossController.
##
## Índices mudam quando um inimigo morre (o último ocupa o lugar dele). Por isso nenhum
## sistema guarda índices de um quadro para o outro: quem precisa de memória por inimigo
## usa os arrays daqui (como a recarga da lâmina) ou o id estável (`id_of`).

signal enemy_killed(position: Vector3, kind: int, xp: int)
signal enemy_exploded(position: Vector3)
signal boss_died(position: Vector3)
signal elite_killed(position: Vector3, kind: int, modifier: int)
## Golpe no chefe ou num elite (para os números de dano). `vulnerable` = chefe atordoado.
signal important_hit(position: Vector3, amount: float, vulnerable: bool)

const CELL := 1.5
const INDEX_BITS := 16
const INDEX_MASK := (1 << INDEX_BITS) - 1
const CELL_OFFSET := 1 << 20  ## Deixa as coordenadas de célula sempre positivas.
const FLASH_TIME := 0.1
const BOSS_CAPACITY := 2
## Raio do inimigo comum: o alcance dos acertos é medido a partir dele.
const BASE_BODY_RADIUS := 0.32
const NORMAL := 0
const ACTIVE := 1  ## Lançador preparando o disparo ou Volátil com o pavio aceso.
const BURN_SOURCE := &"aura_de_brasas"  ## A queimadura vem da Coroa de cinzas (Aura evoluída).
const SLOW_FACTOR := 0.55  ## Velocidade de um inimigo com Lentidão.
const KNOCK_DECAY := 9.0  ## Quão rápido o empurrão perde força.
const STATUS_BURN := 1
const STATUS_SLOW := 2
const STATUS_SHIELD := 4
const STATUS_ELITE := 8

@export var max_enemies := 300
@export var base_speed := 2.2  ## Velocidade do comum. Os outros tipos escalam a partir dela.
@export var base_hp := 20.0
@export var hp_growth_per_minute := 0.35  ## +35% de vida por minuto de partida.
@export var contact_radius := 0.8  ## Para o inimigo comum; tipos maiores alcançam um pouco mais.
@export var max_contact_hitters := 5  ## No máximo 5 inimigos causam dano ao mesmo tempo.
@export var separation_radius := 0.75
@export var separation_strength := 4.0
@export var spawn_interval_start := 1.0
@export var spawn_interval_min := 0.12
@export var spawn_margin := 2.5  ## Distância extra fora da tela onde os inimigos nascem.
@export var batch_growth_seconds := 30.0  ## A cada N segundos, +1 inimigo por leva.
@export_group("Lançador")
@export var shooter_min_distance := 6.0
@export var shooter_max_distance := 8.5
@export var shooter_interval := 3.2
@export var shooter_windup := 0.55  ## Tempo parado e brilhando antes de disparar (aviso).
@export var shooter_projectile_speed := 6.5
@export var shooter_projectile_damage := 8.0
@export_group("Tecelão e Semeador")
@export var weaver_radius := 3.5  ## Inimigos a essa distância de um Tecelão ficam protegidos.
@export var weaver_reduction := 0.4  ## Fração do dano que a proteção absorve.
@export var sower_interval := 4.5  ## Segundos entre as poças de cinzas do Semeador.
@export var elite_spawner_interval := 7.0  ## Elite gerador: segundos entre reforços.
@export_group("Volátil")
@export var exploder_trigger_distance := 1.9
@export var exploder_fuse := 0.85  ## Tempo entre o aviso e a explosão.
@export var exploder_radius := 2.4
@export var exploder_damage := 26.0

var player: Player
var camera_rig: CameraRig
var projectiles: EnemyProjectiles
var effects: GroundEffects
var stats: RunStats
var elapsed := 0.0
var spawning_enabled := true  ## Desligado pelos testes para controlar os inimigos um a um.
var spawn_rate_multiplier := 1.0  ## Menor que 1 = hordas mais lentas (usado no encontro final).
## Tipos que deixam de nascer (o encontro final tira os Lançadores novos: os tiros que contam
## são os do chefe). Os que já estão em campo continuam.
var excluded_kinds: Array[int] = []
var boss_tint := Color(0, 0, 0, 0)  ## Brilho do chefe nos avisos de ataque (a = intensidade).
var boss_vulnerable := false  ## Chefe atordoado: recebe +50% de dano (BossController).
var hazards: HazardZones  ## Poças de cinzas do Semeador.
var count: int:
	get:
		return _positions.size()

## Estados elementais e o motor de reações (res://data/elementos.json).
var status: EnemyStatus
var combat: ElementalCombat
var damage_multiplier := 1.0  ## Dificuldade e maldições: dano de contato e de ataques.
var hp_multiplier := 1.0  ## Dificuldade e maldições: vida dos inimigos que nascem.
var amount_multiplier := 1.0  ## Dificuldade e maldições: ritmo das hordas.
## Lacaios do jogador (0.9-alpha, MinionArmy): guardiões atraem quem passa perto (iscas) e os
## caçadores vão atrás dos lacaios. Vazios sem lacaios: nada muda.
var decoys := PackedVector3Array()
var decoy_radii := PackedFloat32Array()
var hunt_points := PackedVector3Array()
var drained := 0.0  ## Vida drenada do jogador pelos drenadores (estatística).

var _positions := PackedVector3Array()
var _hp := PackedFloat32Array()
var _max_hp := PackedFloat32Array()
var _speed := PackedFloat32Array()
var _push := PackedVector3Array()  ## Empurrão de separação calculado no último quadro.
var _kind := PackedByteArray()
var _state := PackedByteArray()
var _timer := PackedFloat32Array()  ## Lançador: recarga ou preparo. Volátil: pavio.
var _blade_cd := PackedFloat32Array()  ## Tempo até a lâmina orbital poder acertar de novo.
var _flash := PackedFloat32Array()
var _fx := PackedInt32Array()  ## Aviso no chão ligado ao inimigo (0 = nenhum).
var _ids := PackedInt32Array()
var _elite := PackedByteArray()  ## Modificador de elite (EnemyTypes.SEM_ELITE = comum).
var _burn := PackedFloat32Array()  ## Segundos de Queimadura restantes.
var _burn_dps := PackedFloat32Array()
var _slow := PackedFloat32Array()  ## Segundos de Lentidão restantes.
var _knock := PackedVector3Array()  ## Empurrão recebido (perde força com o tempo).
var _shielded := PackedByteArray()  ## 1 = protegido por um Tecelão neste quadro.
var _weavers := PackedVector3Array()  ## Posição dos Tecelões no quadro (são poucos).
var _next_id := 1
var _boss_index := -1
var _spawn_timer := 0.0
var _frame := 0
var _last_player_pos := Vector3.ZERO
var _player_velocity := Vector3.ZERO
var _renderer: EnemyRenderer
var _colors := PackedColorArray()  ## Cor de cada inimigo no quadro (reaproveitado).
## (célula << 16) | índice, ordenado: inimigos agrupados por célula.
var _sorted := PackedInt64Array()
var _cell_start := {}  ## célula -> posição em _sorted onde ela começa.


func _init() -> void:
	status = EnemyStatus.new()
	combat = ElementalCombat.new(self, status)


func _ready() -> void:
	_renderer = EnemyRenderer.new()
	_renderer.name = "Desenho"
	add_child(_renderer)
	_renderer.setup(max_enemies, BOSS_CAPACITY)
	if player:
		_last_player_pos = player.global_position


func _process(delta: float) -> void:
	if player == null or not player.alive:
		return
	elapsed += delta
	if spawning_enabled:
		_spawn(delta)
	_move(delta)
	_draw_instances()


# ---------------------------------------------------------------- nascimento


func time_hp_multiplier() -> float:
	return 1.0 + hp_growth_per_minute * elapsed / 60.0


func _speed_for(kind: int) -> float:
	return float(EnemyTypes.info(kind).speed) * base_speed / 2.2


func _spawn(delta: float) -> void:
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	var interval := maxf(spawn_interval_min, spawn_interval_start - elapsed * 0.012)
	_spawn_timer = interval / maxf(spawn_rate_multiplier * amount_multiplier, 0.05)
	var batch := 1 + int(elapsed / batch_growth_seconds)
	for i in batch:
		if count >= max_enemies:
			return
		var kind := EnemyTypes.pick(elapsed, randf())
		if excluded_kinds.has(kind):
			kind = EnemyTypes.COMUM
		var hp := base_hp * float(EnemyTypes.info(kind).hp) * time_hp_multiplier() * hp_multiplier
		_append(_random_spawn_point(), kind, hp, _speed_for(kind) * randf_range(0.85, 1.15))


## Cria um inimigo num ponto exato. Usado pelos testes e pelos eventos (chefe, reforços).
## Sem `hp`, usa a vida base do tipo (sem o crescimento por tempo).
## `elite` (EnemyTypes.VELOZ, BLINDADO ou GERADOR) cria a versão elite: 8x a vida e maior.
func spawn_at(
	point: Vector3, hp: float = -1.0, kind: int = EnemyTypes.COMUM, elite: int = 0
) -> int:
	if count >= max_enemies and kind != EnemyTypes.CHEFE and elite == 0:
		return -1
	if hp <= 0.0:
		hp = base_hp * float(EnemyTypes.info(kind).hp)
	var speed := _speed_for(kind)
	if elite != EnemyTypes.SEM_ELITE:
		hp *= EnemyTypes.ELITE_HP
		if elite == EnemyTypes.VELOZ:
			speed *= 1.5
	var index := _append(point, kind, hp, speed)
	_elite[index] = elite
	if elite == EnemyTypes.GERADOR:
		_timer[index] = elite_spawner_interval
	return index


func _append(point: Vector3, kind: int, hp: float, speed: float) -> int:
	_positions.append(Vector3(point.x, 0.0, point.z))
	_hp.append(hp)
	_max_hp.append(hp)
	_speed.append(speed)
	_push.append(Vector3.ZERO)
	_kind.append(kind)
	_state.append(NORMAL)
	var first_timer := 0.0
	var base := EnemyTypes.base_of(kind)
	if base == EnemyTypes.ATIRADOR:
		first_timer = shooter_interval * randf_range(0.4, 1.0)
	elif base == EnemyTypes.SEMEADOR or base == EnemyTypes.INVOCADOR:
		first_timer = sower_interval * randf_range(0.3, 1.0)
	_timer.append(first_timer)
	_blade_cd.append(0.0)
	_flash.append(0.0)
	_fx.append(0)
	_elite.append(EnemyTypes.SEM_ELITE)
	_burn.append(0.0)
	_burn_dps.append(0.0)
	_slow.append(0.0)
	_knock.append(Vector3.ZERO)
	_shielded.append(0)
	_ids.append(_next_id)
	_next_id += 1
	status.append()
	if kind == EnemyTypes.CHEFE:
		_boss_index = count - 1
	return count - 1


## Um ponto numa elipse logo fora da área visível, ao redor do jogador.
func _random_spawn_point() -> Vector3:
	var half := camera_rig.visible_ground_half_extent()
	var angle := randf() * TAU
	var point := (
		player.global_position
		+ camera_rig.ground_right() * cos(angle) * (half.x + spawn_margin)
		+ camera_rig.ground_forward() * sin(angle) * (half.y + spawn_margin)
	)
	point.y = 0.0
	return point


# ---------------------------------------------------------------- movimento e ataques


func _move(delta: float) -> void:
	_frame += 1
	_build_grid()
	var target := player.global_position
	if delta > 0.0:
		_player_velocity = (target - _last_player_pos) / delta
		if _player_velocity.length() > 30.0:  # teleporte ou reinício: ignora
			_player_velocity = Vector3.ZERO
	_last_player_pos = target
	var half := camera_rig.visible_ground_half_extent()
	var too_far := (half.y + spawn_margin) * 2.0
	var sep_sq := separation_radius * separation_radius
	var hitters := 0
	var contact_dps := 0.0
	_update_weavers()

	# De trás para a frente: se um Volátil explodir (e sair da lista), o último inimigo
	# ocupa o lugar dele, e esse já foi processado neste quadro.
	var i := count - 1
	while i >= 0:
		if i >= count:
			# Uma morte (queimadura, explosão ao abater, reação) pode levar vários de uma vez:
			# a lista encolheu mais de um, então volta para o último que ainda existe.
			i = count - 1
			continue
		var kind := _kind[i]
		if _flash[i] > 0.0:
			_flash[i] -= delta
		if _blade_cd[i] > 0.0:
			_blade_cd[i] -= delta
		if _tick_statuses(i, delta):
			i -= 1
			continue  # morreu queimando
		var pos := _positions[i]
		var to_player := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
		var dist := to_player.length()
		if dist < _contact_reach(i) and hitters < max_contact_hitters:
			hitters += 1
			var hit := float(EnemyTypes.info(kind).contact_dps)
			hit *= status.contact_factor(i) * damage_multiplier
			if _state[i] == ACTIVE and EnemyTypes.base_of(kind) == EnemyTypes.FALANGE:
				hit *= 1.5
			contact_dps += hit * (EnemyTypes.ELITE_CONTACT if _elite[i] != 0 else 1.0)
		if kind == EnemyTypes.CHEFE:
			i -= 1
			continue
		if dist > too_far:
			_reposition(i)
			i -= 1
			continue

		# A separação é recalculada para metade dos inimigos a cada quadro (alternando).
		# A outra metade reaproveita o empurrão anterior: quase não se nota e corta o custo.
		if (i + _frame) % 2 == 0:
			_push[i] = _separation(i, pos, sep_sq)
		var base := EnemyTypes.base_of(kind)
		var weight := 0.3 if base == EnemyTypes.RESISTENTE else 1.0
		var velocity := _push[i] * separation_strength * weight
		var dir := to_player / dist if dist > 0.05 else Vector3.ZERO
		if base == EnemyTypes.CACADOR:
			dir = _hunt_dir(pos, dir)
		elif not decoys.is_empty():
			dir = _lure_dir(pos, dir)
		var slow := (SLOW_FACTOR if _slow[i] > 0.0 else 1.0) * status.speed_factor(i)
		if _elite[i] == EnemyTypes.GERADOR:
			_elite_spawner(i, pos, delta)
		match base:
			EnemyTypes.RAPIDO:
				velocity += _rapid_velocity(i, pos, target, dist) * slow
			EnemyTypes.ATIRADOR:
				velocity += _shooter_velocity(i, pos, dir, dist, half, delta) * slow
			EnemyTypes.TECELAO:
				velocity += _keep_distance(i, dir, dist, 7.0, 9.5) * slow
			EnemyTypes.SEMEADOR:
				velocity += _sower_velocity(i, pos, dir, dist, delta) * slow
			EnemyTypes.INVESTIDA:
				velocity += _charge_velocity(i, dir, dist, delta) * slow
			EnemyTypes.FALANGE:
				velocity += dir * _speed[i] * slow * _phalanx(i, pos, delta)
			EnemyTypes.DRENADOR:
				velocity += _drain(i, dir, dist, delta) * slow
			EnemyTypes.INVOCADOR:
				velocity += _keep_distance(i, dir, dist, 6.0, 8.5) * slow
				_summon_tick(i, pos, delta)
			EnemyTypes.EXPLOSIVO:
				if _exploder_tick(i, pos, dist, delta):
					i -= 1
					continue
				if _state[i] == NORMAL:
					velocity += dir * _speed[i] * slow
				else:
					velocity = Vector3.ZERO  # pavio aceso: para e incha
			_:
				velocity += dir * _speed[i] * slow
		velocity += _knock[i]
		_knock[i] *= exp(-KNOCK_DECAY * delta)
		_positions[i] = pos + velocity * delta
		i -= 1

	if hitters > 0:
		player.take_damage(contact_dps * delta, "Contato")


## Estados por inimigo. Retorna true se o inimigo morreu de queimadura (e saiu da lista).
func _tick_statuses(i: int, delta: float) -> bool:
	if _slow[i] > 0.0:
		_slow[i] -= delta
	var dot := status.tick(i, delta)
	if status.last_heal > 0.0 and player:
		player.heal(status.last_heal)
	if dot > 0.0 and _hurt(i, dot, &"estado", false):
		return true
	if _burn[i] <= 0.0:
		return false
	_burn[i] -= delta
	return _hurt(i, _burn_dps[i] * delta, BURN_SOURCE, false)


## Investida: ao chegar a 6 m, para e brilha (aviso) e então avança rápido em linha reta.
func _charge_velocity(i: int, dir: Vector3, dist: float, delta: float) -> Vector3:
	_timer[i] -= delta
	if _state[i] == ACTIVE:
		if _timer[i] > 0.6:
			return Vector3.ZERO  # preparando
		if _timer[i] > 0.0:
			return _knock_dir(i) * _speed[i] * 3.2
		_state[i] = NORMAL
		_timer[i] = 2.5
		return dir * _speed[i]
	if dist < 6.0 and _timer[i] <= 0.0:
		_state[i] = ACTIVE
		_timer[i] = 1.2
		_knock[i] = dir * 0.001  # guarda a direção da investida
	return dir * _speed[i]


func _knock_dir(i: int) -> Vector3:
	return _knock[i].normalized() if _knock[i].length_squared() > 0.0 else Vector3.ZERO


## Caçador (0.9-alpha): vai atrás do lacaio mais próximo (até 12 m); sem lacaio, do jogador.
func _hunt_dir(pos: Vector3, fallback: Vector3) -> Vector3:
	var best := 144.0
	var goal := Vector3.ZERO
	for p in hunt_points:
		var d := pos.distance_squared_to(p)
		if d < best:
			best = d
			goal = p
	if best >= 144.0:
		return fallback
	var to := goal - pos
	to.y = 0.0
	return to.normalized() if to.length_squared() > 0.0025 else fallback


## Isca: quem passa perto de um guardião vai até ele em vez de ir até o jogador.
func _lure_dir(pos: Vector3, fallback: Vector3) -> Vector3:
	for k in decoys.size():
		var to := decoys[k] - pos
		to.y = 0.0
		if to.length() <= decoy_radii[k]:
			return to.normalized() if to.length_squared() > 0.0025 else Vector3.ZERO
	return fallback


## Falange: com 3 ou mais da falange a até 2,5 m, anda 50% mais rápido e bate 50% mais forte.
## Conferido a cada 0,5 s (o grupo muda devagar).
func _phalanx(i: int, pos: Vector3, delta: float) -> float:
	_timer[i] -= delta
	if _timer[i] <= 0.0:
		_timer[i] = 0.5
		var allies := 0
		for j in indices_in_radius(pos, 2.5):
			if j != i and EnemyTypes.base_of(_kind[j]) == EnemyTypes.FALANGE:
				allies += 1
		_state[i] = ACTIVE if allies >= 2 else NORMAL
	return 1.5 if _state[i] == ACTIVE else 1.0


## Drenador: chega a 2,5 m e drena 4 de vida/s do jogador, curando a si mesmo; não encosta.
func _drain(i: int, dir: Vector3, dist: float, delta: float) -> Vector3:
	if dist < 3.0 and player.alive and not player.is_invulnerable():
		var amount := 4.0 * damage_multiplier * delta
		player.take_damage(amount, "Dreno")
		drained += amount
		_hp[i] = minf(_max_hp[i], _hp[i] + amount * 2.0)
	if dist < 2.2:
		return -dir * _speed[i] * 0.4
	return dir * _speed[i]


## Invocador: a cada 6 s chama dois Errantes ao lado.
func _summon_tick(i: int, pos: Vector3, delta: float) -> void:
	_timer[i] -= delta
	if _timer[i] > 0.0:
		return
	_timer[i] = 6.0
	for n in 2:
		var angle := randf() * TAU
		var hp := base_hp * time_hp_multiplier() * hp_multiplier * 0.8
		spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 1.4, hp, EnemyTypes.COMUM)
	if effects:
		effects.burst(pos, 0.4, 1.8, 0.4, Color(0.7, 0.4, 1.0, 0.8))


## Tecelão: fica atrás, a 7–9,5 m, andando de lado. O perigo dele é proteger os outros.
func _keep_distance(i: int, dir: Vector3, dist: float, near: float, far: float) -> Vector3:
	if dist > far:
		return dir * _speed[i]
	if dist < near:
		return -dir * _speed[i]
	var side := 1.0 if _ids[i] % 2 == 0 else -1.0
	return Vector3(-dir.z, 0.0, dir.x) * side * _speed[i] * 0.6


## Semeador: chega a ~3,5 m, rodeia o jogador e deixa poças de cinzas no caminho.
func _sower_velocity(i: int, pos: Vector3, dir: Vector3, dist: float, delta: float) -> Vector3:
	_timer[i] -= delta
	if _timer[i] <= 0.0 and dist < 9.0:
		_timer[i] = sower_interval * randf_range(0.85, 1.15)
		if hazards:
			hazards.add(pos)
	if dist > 4.5:
		return dir * _speed[i]
	var side := 1.0 if _ids[i] % 2 == 0 else -1.0
	return (Vector3(-dir.z, 0.0, dir.x) * side + dir * (dist - 3.5) * 0.4) * _speed[i]


## Elite gerador: chama dois Errantes ao redor de tempos em tempos.
func _elite_spawner(i: int, pos: Vector3, delta: float) -> void:
	_timer[i] -= delta
	if _timer[i] > 0.0:
		return
	_timer[i] = elite_spawner_interval
	for k in 2:
		var angle := randf() * TAU
		var hp := base_hp * time_hp_multiplier()
		spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 1.6, hp, EnemyTypes.COMUM)
	if effects:
		effects.burst(pos, 0.4, 2.0, 0.4, Color(1.0, 0.85, 0.3, 0.8))


## Quem está perto de um Tecelão fica protegido neste quadro.
func _update_weavers() -> void:
	_weavers.resize(0)
	for i in count:
		if EnemyTypes.base_of(_kind[i]) == EnemyTypes.TECELAO:
			_weavers.append(_positions[i])
	var r_sq := weaver_radius * weaver_radius
	for i in count:
		var shielded := 0
		# O chefe não recebe escudo: a luta contra ele fica previsível.
		var kind := _kind[i]
		if (
			not _weavers.is_empty()
			and EnemyTypes.base_of(kind) != EnemyTypes.TECELAO
			and kind != EnemyTypes.CHEFE
		):
			var p := _positions[i]
			for w in _weavers:
				if Vector2(p.x - w.x, p.z - w.z).length_squared() < r_sq:
					shielded = 1
					break
		_shielded[i] = shielded


func _reposition(i: int) -> void:
	_positions[i] = _random_spawn_point()
	_state[i] = NORMAL
	if _fx[i] != 0 and effects:
		effects.cancel(_fx[i])
	_fx[i] = 0
	if EnemyTypes.base_of(_kind[i]) == EnemyTypes.ATIRADOR:
		_timer[i] = shooter_interval * randf_range(0.4, 1.0)


## Espreitador: mira um pouco à frente do jogador e acelera quando chega perto.
func _rapid_velocity(i: int, pos: Vector3, target: Vector3, dist: float) -> Vector3:
	var lead := minf(dist / maxf(_speed[i], 0.1), 0.6)
	var aim := target + _player_velocity * lead - pos
	aim.y = 0.0
	if aim.length_squared() < 0.0025:
		return Vector3.ZERO
	var boost := 1.3 if dist < 4.0 else 1.0
	return aim.normalized() * _speed[i] * boost


## Lançador: fica entre 6 e 8,5 m, anda de lado e para para atirar (com aviso).
## Só atira dentro da tela, para nunca acertar o jogador de um lugar que ele não vê.
func _shooter_velocity(
	i: int, pos: Vector3, dir: Vector3, dist: float, half: Vector2, delta: float
) -> Vector3:
	if _state[i] == ACTIVE:
		_timer[i] -= delta
		if _timer[i] <= 0.0:
			_state[i] = NORMAL
			_timer[i] = shooter_interval * randf_range(0.85, 1.15)
			if projectiles:
				projectiles.fire(
					pos,
					dir,
					shooter_projectile_speed,
					shooter_projectile_damage,
					3.5,
					EnemyTypes.ATIRADOR
				)
		return Vector3.ZERO
	var on_screen := camera_rig.is_on_screen(pos, player.global_position, half, 0.6)
	if on_screen and dist < shooter_max_distance + 2.5:
		_timer[i] -= delta
		if _timer[i] <= 0.0:
			_state[i] = ACTIVE
			_timer[i] = shooter_windup
			return Vector3.ZERO
	if dist > shooter_max_distance or not on_screen:
		return dir * _speed[i]
	if dist < shooter_min_distance:
		return -dir * _speed[i]
	var side := 1.0 if _ids[i] % 2 == 0 else -1.0
	return Vector3(-dir.z, 0.0, dir.x) * side * _speed[i] * 0.5


## Volátil: acende o pavio perto do jogador e explode depois do aviso.
## Retorna true se explodiu (e saiu da lista).
func _exploder_tick(i: int, pos: Vector3, dist: float, delta: float) -> bool:
	if _state[i] == NORMAL:
		if dist < exploder_trigger_distance:
			_state[i] = ACTIVE
			_timer[i] = exploder_fuse
			if effects:
				var warn := Color(1.0, 0.35, 0.1, 0.42)
				_fx[i] = effects.warn_disc(pos, exploder_radius, exploder_fuse, warn)
		return false
	_timer[i] -= delta
	if _timer[i] > 0.0:
		return false
	if dist <= exploder_radius:
		player.take_damage(exploder_damage, "Volátil")
	if effects:
		effects.burst(pos, 0.4, exploder_radius, 0.35, Color(1.0, 0.65, 0.2, 0.9))
	if stats:
		stats.explosions += 1
	_fx[i] = 0
	_remove(i)
	enemy_exploded.emit(pos)
	return true


func _separation(i: int, pos: Vector3, sep_sq: float) -> Vector3:
	var push := Vector3.ZERO
	var cx := floori(pos.x / CELL)
	var cz := floori(pos.z / CELL)
	for x in range(cx - 1, cx + 2):
		for z in range(cz - 1, cz + 2):
			var cell := _cell_key(x, z)
			var k: int = _cell_start.get(cell, -1)
			if k == -1:
				continue
			while k < _sorted.size() and (_sorted[k] >> INDEX_BITS) == cell:
				var j := _sorted[k] & INDEX_MASK
				k += 1
				if j == i or j >= count:
					continue
				var other := _positions[j]
				var away := Vector3(pos.x - other.x, 0.0, pos.z - other.z)
				var d_sq := away.length_squared()
				if d_sq < sep_sq and d_sq > 0.0001:
					var d := sqrt(d_sq)
					push += away / d * (separation_radius - d)
	return push


## Agrupa os inimigos por célula com uma ordenação nativa (rápida), sem criar arrays por célula.
func _build_grid() -> void:
	_sorted.resize(count)
	for i in count:
		var pos := _positions[i]
		_sorted[i] = (_cell_key(floori(pos.x / CELL), floori(pos.z / CELL)) << INDEX_BITS) | i
	_sorted.sort()
	_cell_start.clear()
	var previous := -1
	for k in _sorted.size():
		var cell := _sorted[k] >> INDEX_BITS
		if cell != previous:
			_cell_start[cell] = k
			previous = cell


static func _cell_key(x: int, z: int) -> int:
	return ((x + CELL_OFFSET) << 21) | (z + CELL_OFFSET)


# ---------------------------------------------------------------- desenho


## Calcula a cor de cada inimigo e entrega tudo ao EnemyRenderer de uma vez.
func _draw_instances() -> void:
	_colors.resize(count)
	for i in count:
		_colors[i] = _color_of(i, _kind[i])
	_renderer.draw(count, _positions, _kind, _elite, _colors)


## Cor de cada inimigo neste quadro: pisca branco ao levar dano e brilha nos avisos.
func _color_of(i: int, kind: int) -> Color:
	var color: Color = EnemyTypes.info(kind).color
	var base := EnemyTypes.base_of(kind)
	if (base == EnemyTypes.ATIRADOR or base == EnemyTypes.INVESTIDA) and _state[i] == ACTIVE:
		color = color.lerp(Color(1.0, 0.85, 1.0), 0.75)
	elif base == EnemyTypes.EXPLOSIVO and _state[i] == ACTIVE:
		var progress := 1.0 - _timer[i] / exploder_fuse
		var blink := 0.5 + 0.5 * sin(elapsed * lerpf(18.0, 50.0, progress))
		color = color.lerp(Color(1.0, 1.0, 0.85), blink)
	elif kind == EnemyTypes.CHEFE and boss_tint.a > 0.0:
		color = color.lerp(Color(boss_tint.r, boss_tint.g, boss_tint.b), boss_tint.a)
	if _elite[i] != 0:
		color = color.lerp(Color(1.0, 0.82, 0.3), 0.35 + 0.15 * sin(elapsed * 4.0))
	if _burn[i] > 0.0:
		color = color.lerp(Color(1.0, 0.45, 0.1), 0.35 + 0.2 * sin(elapsed * 20.0 + i))
	elif _slow[i] > 0.0:
		color = color.lerp(Color(0.5, 0.75, 1.0), 0.45)
	if _shielded[i] != 0:
		color = color.lerp(Color(0.45, 1.0, 0.95), 0.3)
	if kind == EnemyTypes.CHEFE and boss_vulnerable:
		color = color.lerp(Color(1.0, 1.0, 1.0), 0.35 + 0.25 * sin(elapsed * 12.0))
	if _flash[i] > 0.0:
		color = color.lerp(Color.WHITE, 0.7)
	return color


# ---------------------------------------------------------------- consultas e dano


## Índice do inimigo mais próximo dentro do alcance, ou -1.
func nearest(from: Vector3, max_range: float) -> int:
	var best := -1
	var best_sq := max_range * max_range
	for i in count:
		var d_sq := Vector2(_positions[i].x - from.x, _positions[i].z - from.z).length_squared()
		if d_sq < best_sq:
			best_sq = d_sq
			best = i
	return best


## Primeiro inimigo tocando um ponto (para projéteis), ou -1. `radius` vale para o inimigo
## comum; tipos maiores são acertados de um pouco mais longe. Usa a grade do quadro.
func hit_at(point: Vector3, radius: float) -> int:
	if _boss_index != -1:
		var reach := radius + body_radius(_boss_index) - BASE_BODY_RADIUS
		var boss := _positions[_boss_index]
		if Vector2(boss.x - point.x, boss.z - point.z).length_squared() < reach * reach:
			return _boss_index
	var cx := floori(point.x / CELL)
	var cz := floori(point.z / CELL)
	for x in range(cx - 1, cx + 2):
		for z in range(cz - 1, cz + 2):
			var cell := _cell_key(x, z)
			var k: int = _cell_start.get(cell, -1)
			if k == -1:
				continue
			while k < _sorted.size() and (_sorted[k] >> INDEX_BITS) == cell:
				var j := _sorted[k] & INDEX_MASK
				k += 1
				if j >= count or j == _boss_index:
					continue
				var reach := radius + body_radius(j) - BASE_BODY_RADIUS
				var p := _positions[j]
				if Vector2(p.x - point.x, p.z - point.z).length_squared() < reach * reach:
					return j
	return -1


## Todos os inimigos cujo corpo toca o círculo (centro, raio), do maior índice para o menor.
## Nessa ordem dá para aplicar dano em todos: quem morre só troca de lugar com índices maiores.
func indices_in_radius(center: Vector3, radius: float) -> PackedInt32Array:
	var found := PackedInt32Array()
	for i in range(count - 1, -1, -1):
		var reach := radius + body_radius(i)
		var p := _positions[i]
		if Vector2(p.x - center.x, p.z - center.z).length_squared() < reach * reach:
			found.append(i)
	return found


func body_radius(index: int) -> float:
	return float(EnemyTypes.info(_kind[index]).radius)


## Distância em que o inimigo encosta no jogador e causa dano de contato.
func _contact_reach(index: int) -> float:
	return contact_radius + body_radius(index) - BASE_BODY_RADIUS


func position_of(index: int) -> Vector3:
	return _positions[index]


func set_position_of(index: int, point: Vector3) -> void:
	_positions[index] = Vector3(point.x, 0.0, point.z)


func hp_of(index: int) -> float:
	return _hp[index]


func max_hp_of(index: int) -> float:
	return _max_hp[index]


func kind_of(index: int) -> int:
	return _kind[index]


func id_of(index: int) -> int:
	return _ids[index]


func state_of(index: int) -> int:
	return _state[index]


func boss_index() -> int:
	return _boss_index


## A lâmina orbital acerta cada inimigo no máximo uma vez a cada `cooldown` segundos.
## Retorna true (e começa a recarga) se o inimigo pode ser cortado agora.
func try_blade_hit(index: int, cooldown: float) -> bool:
	if _blade_cd[index] > 0.0:
		return false
	_blade_cd[index] = cooldown
	return true


## Aplica dano (já descontada a resistência do tipo). Retorna true se o inimigo morreu.
## `source` é o id da arma, para as estatísticas da partida.
func damage(index: int, amount: float, source: StringName = &"") -> bool:
	if index < 0 or index >= count or amount <= 0.0:
		return false
	return _hurt(index, amount, source, true)


## Dano depois da resistência do tipo, da proteção do Tecelão, da elite blindada e
## da vulnerabilidade do chefe. `flash` = piscar em branco (a queimadura não pisca).
func _hurt(index: int, amount: float, source: StringName, flash: bool) -> bool:
	var kind := _kind[index]
	var armor := float(EnemyTypes.info(kind).armor)
	if _elite[index] == EnemyTypes.BLINDADO:
		armor = minf(armor + 0.3, 0.75)
	armor = maxf(armor - status.armor_loss(index), 0.0)
	var dealt := amount * (1.0 - armor) * status.damage_taken(index)
	if _shielded[index] != 0:
		dealt *= 1.0 - weaver_reduction
	if kind == EnemyTypes.CHEFE and boss_vulnerable:
		dealt *= 1.5
	if stats:
		stats.record_damage(source, minf(dealt, maxf(_hp[index], 0.0)), kind)
	_hp[index] -= dealt
	if flash:
		_flash[index] = FLASH_TIME
		if kind == EnemyTypes.CHEFE or _elite[index] != EnemyTypes.SEM_ELITE:
			var weak_point := kind == EnemyTypes.CHEFE and boss_vulnerable
			important_hit.emit(_positions[index], dealt, weak_point)
	if _hp[index] > 0.0:
		return false
	var where := _positions[index]
	var xp := int(EnemyTypes.info(kind).xp)
	var elite := _elite[index]
	_remove(index)
	if stats:
		stats.record_kill(source, kind)
	if kind == EnemyTypes.CHEFE:
		boss_died.emit(where)
	if elite != EnemyTypes.SEM_ELITE:
		elite_killed.emit(where, kind, elite)
	enemy_killed.emit(where, kind, xp)
	return true


## Golpe elemental (armas de dados): resistências, estados e reações. `element` é o índice
## do elemento em ContentDB (0 = físico). Retorna true se o inimigo morreu.
func hit_element(index: int, amount: float, element: int, source: StringName = &"") -> bool:
	return combat.strike(index, amount, element, source)


## Estados e empurrão de um golpe (armas evoluídas e Raio). Zeros = nada.
## burn_dps/burn_seconds: Queimadura; slow_seconds: Lentidão; knock: impulso em m/s.
## O chefe não é empurrado; Couraçados e elites, só um pouco.
func apply_effects(
	index: int, burn_dps: float, burn_seconds: float, slow_seconds: float, knock: Vector3
) -> void:
	if index < 0 or index >= count:
		return
	if burn_seconds > 0.0:
		_burn[index] = maxf(_burn[index], burn_seconds)
		_burn_dps[index] = maxf(_burn_dps[index], burn_dps)
	if slow_seconds > 0.0 and _kind[index] != EnemyTypes.CHEFE:
		_slow[index] = maxf(_slow[index], slow_seconds)
	if knock != Vector3.ZERO and _kind[index] != EnemyTypes.CHEFE:
		var heavy := EnemyTypes.base_of(_kind[index]) == EnemyTypes.RESISTENTE
		var weight := 0.3 if heavy or _elite[index] != 0 else 1.0
		_knock[index] += Vector3(knock.x, 0.0, knock.z) * weight


## Cura um inimigo (sem passar da vida máxima). Usado pelo Ritual do chefe da Necrópole.
func heal(index: int, amount: float) -> void:
	if index >= 0 and index < count:
		_hp[index] = minf(_max_hp[index], _hp[index] + amount)


## Estados do inimigo agora, em bits: STATUS_BURN, STATUS_SLOW, STATUS_SHIELD, STATUS_ELITE.
func status_of(index: int) -> int:
	var flags := 0
	if _burn[index] > 0.0:
		flags |= STATUS_BURN
	if _slow[index] > 0.0:
		flags |= STATUS_SLOW
	if _shielded[index] != 0:
		flags |= STATUS_SHIELD
	if _elite[index] != EnemyTypes.SEM_ELITE:
		flags |= STATUS_ELITE
	return flags


## Remove um inimigo: o último ocupa o lugar dele em todos os arrays.
func _remove(index: int) -> void:
	if _fx[index] != 0 and effects:
		effects.cancel(_fx[index])
	var last := count - 1
	if index == _boss_index:
		_boss_index = -1
	if last == _boss_index:
		_boss_index = index
	_positions[index] = _positions[last]
	_hp[index] = _hp[last]
	_max_hp[index] = _max_hp[last]
	_speed[index] = _speed[last]
	_push[index] = _push[last]
	_kind[index] = _kind[last]
	_state[index] = _state[last]
	_timer[index] = _timer[last]
	_blade_cd[index] = _blade_cd[last]
	_flash[index] = _flash[last]
	_fx[index] = _fx[last]
	_ids[index] = _ids[last]
	_elite[index] = _elite[last]
	_burn[index] = _burn[last]
	_burn_dps[index] = _burn_dps[last]
	_slow[index] = _slow[last]
	_knock[index] = _knock[last]
	_shielded[index] = _shielded[last]
	status.remove(index)
	_positions.resize(last)
	_hp.resize(last)
	_max_hp.resize(last)
	_speed.resize(last)
	_push.resize(last)
	_kind.resize(last)
	_state.resize(last)
	_timer.resize(last)
	_blade_cd.resize(last)
	_flash.resize(last)
	_fx.resize(last)
	_ids.resize(last)
	_elite.resize(last)
	_burn.resize(last)
	_burn_dps.resize(last)
	_slow.resize(last)
	_knock.resize(last)
	_shielded.resize(last)
