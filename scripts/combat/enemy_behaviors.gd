class_name EnemyBehaviors
extends RefCounted
## Comportamento de cada tipo de inimigo (0.12: saiu do EnemyManager, que ficou com os dados,
## o laço do quadro, o nascimento, as consultas e o dano). Cada função cuida de um tipo e
## devolve a velocidade dele no quadro; os dados continuam nos arrays do EnemyManager (`m`).
## O código é o mesmo da 0.11, só mudou de arquivo: os resultados não mudam.

var m: EnemyManager


func _init(manager: EnemyManager) -> void:
	m = manager


## Investida: ao chegar a 6 m, para e brilha (aviso) e então avança rápido em linha reta.
func charge_velocity(i: int, dir: Vector3, dist: float, delta: float) -> Vector3:
	m._timer[i] -= delta
	if m._state[i] == EnemyManager.ACTIVE:
		if m._timer[i] > 0.6:
			return Vector3.ZERO  # preparando
		if m._timer[i] > 0.0:
			return knock_dir(i) * m._speed[i] * 3.2
		m._state[i] = EnemyManager.NORMAL
		m._timer[i] = 2.5
		return dir * m._speed[i]
	if dist < 6.0 and m._timer[i] <= 0.0:
		m._state[i] = EnemyManager.ACTIVE
		m._timer[i] = 1.2
		m._knock[i] = dir * 0.001  # guarda a direção da investida
	return dir * m._speed[i]


func knock_dir(i: int) -> Vector3:
	return m._knock[i].normalized() if m._knock[i].length_squared() > 0.0 else Vector3.ZERO


## Caçador (0.9-alpha): vai atrás do lacaio mais próximo (até 12 m); sem lacaio, do jogador.
func hunt_dir(pos: Vector3, fallback: Vector3) -> Vector3:
	var best := 144.0
	var goal := Vector3.ZERO
	for p in m.hunt_points:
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
func lure_dir(pos: Vector3, fallback: Vector3) -> Vector3:
	for k in m.decoys.size():
		var to := m.decoys[k] - pos
		to.y = 0.0
		if to.length() <= m.decoy_radii[k]:
			return to.normalized() if to.length_squared() > 0.0025 else Vector3.ZERO
	return fallback


## Falange: com 3 ou mais da falange a até 2,5 m, anda 50% mais rápido e bate 50% mais forte.
## Conferido a cada 0,5 s (o grupo muda devagar).
func phalanx(i: int, pos: Vector3, delta: float) -> float:
	m._timer[i] -= delta
	if m._timer[i] <= 0.0:
		m._timer[i] = 0.5
		var allies := 0
		for j in m.indices_in_radius(pos, 2.5):
			if j != i and m._k_base[m._kind[j]] == EnemyTypes.FALANGE:
				allies += 1
		m._state[i] = EnemyManager.ACTIVE if allies >= 2 else EnemyManager.NORMAL
	return 1.5 if m._state[i] == EnemyManager.ACTIVE else 1.0


## Drenador: chega a 2,5 m e drena 4 de vida/s do jogador, curando a si mesmo; não encosta.
func drain(i: int, dir: Vector3, dist: float, delta: float) -> Vector3:
	if dist < 3.0 and m.player.alive and not m.player.is_invulnerable():
		var amount := 4.0 * m.damage_multiplier * delta
		m.player.take_damage(amount, "Dreno")
		m.drained += amount
		m._hp[i] = minf(m._max_hp[i], m._hp[i] + amount * 2.0)
	if dist < 2.2:
		return -dir * m._speed[i] * 0.4
	return dir * m._speed[i]


## Invocador: a cada 6 s chama dois Errantes ao lado.
func summon_tick(i: int, pos: Vector3, delta: float) -> void:
	m._timer[i] -= delta
	if m._timer[i] > 0.0:
		return
	m._timer[i] = 6.0
	for n in 2:
		var angle := randf() * TAU
		var hp := m.base_hp * m.time_hp_multiplier() * m.hp_multiplier * 0.8
		m.spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 1.4, hp, EnemyTypes.COMUM)
	if m.effects:
		m.effects.burst(pos, 0.4, 1.8, 0.4, Color(0.7, 0.4, 1.0, 0.8))


## Tecelão: fica atrás, a 7–9,5 m, andando de lado. O perigo dele é proteger os outros.
func keep_distance(i: int, dir: Vector3, dist: float, near: float, far: float) -> Vector3:
	if dist > far:
		return dir * m._speed[i]
	if dist < near:
		return -dir * m._speed[i]
	var side := 1.0 if m._ids[i] % 2 == 0 else -1.0
	return Vector3(-dir.z, 0.0, dir.x) * side * m._speed[i] * 0.6


## Semeador: chega a ~3,5 m, rodeia o jogador e deixa poças de cinzas no caminho.
func sower_velocity(i: int, pos: Vector3, dir: Vector3, dist: float, delta: float) -> Vector3:
	m._timer[i] -= delta
	if m._timer[i] <= 0.0 and dist < 9.0:
		m._timer[i] = m.sower_interval * randf_range(0.85, 1.15)
		if m.hazards:
			m.hazards.add(pos)
	if dist > 4.5:
		return dir * m._speed[i]
	var side := 1.0 if m._ids[i] % 2 == 0 else -1.0
	return (Vector3(-dir.z, 0.0, dir.x) * side + dir * (dist - 3.5) * 0.4) * m._speed[i]


## Elite gerador: chama dois Errantes ao redor de tempos em tempos.
func elite_spawner(i: int, pos: Vector3, delta: float) -> void:
	m._timer[i] -= delta
	if m._timer[i] > 0.0:
		return
	m._timer[i] = m.elite_spawner_interval
	for k in 2:
		var angle := randf() * TAU
		var hp := m.base_hp * m.time_hp_multiplier()
		m.spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 1.6, hp, EnemyTypes.COMUM)
	if m.effects:
		m.effects.burst(pos, 0.4, 2.0, 0.4, Color(1.0, 0.85, 0.3, 0.8))


## Quem está perto de um Tecelão fica protegido neste quadro.
func update_weavers() -> void:
	m._weavers.resize(0)
	for i in m.count:
		if m._k_base[m._kind[i]] == EnemyTypes.TECELAO:
			m._weavers.append(m._positions[i])
	var r_sq := m.weaver_radius * m.weaver_radius
	for i in m.count:
		var shielded := 0
		# O chefe não recebe escudo: a luta contra ele fica previsível.
		var kind := m._kind[i]
		if (
			not m._weavers.is_empty()
			and m._k_base[kind] != EnemyTypes.TECELAO
			and kind != EnemyTypes.CHEFE
		):
			var p := m._positions[i]
			for w in m._weavers:
				if Vector2(p.x - w.x, p.z - w.z).length_squared() < r_sq:
					shielded = 1
					break
		m._shielded[i] = shielded


func reposition(i: int) -> void:
	m._positions[i] = m._random_spawn_point()
	m._state[i] = EnemyManager.NORMAL
	if m._fx[i] != 0 and m.effects:
		m.effects.cancel(m._fx[i])
	m._fx[i] = 0
	if m._k_base[m._kind[i]] == EnemyTypes.ATIRADOR:
		m._timer[i] = m.shooter_interval * randf_range(0.4, 1.0)


## Espreitador: mira um pouco à frente do jogador e acelera quando chega perto.
func rapid_velocity(i: int, pos: Vector3, target: Vector3, dist: float) -> Vector3:
	var lead := minf(dist / maxf(m._speed[i], 0.1), 0.6)
	var aim := target + m._player_velocity * lead - pos
	aim.y = 0.0
	if aim.length_squared() < 0.0025:
		return Vector3.ZERO
	var boost := 1.3 if dist < 4.0 else 1.0
	return aim.normalized() * m._speed[i] * boost


## Lançador: fica entre 6 e 8,5 m, anda de lado e para para atirar (com aviso).
## Só atira dentro da tela, para nunca acertar o jogador de um lugar que ele não vê.
func shooter_velocity(
	i: int, pos: Vector3, dir: Vector3, dist: float, half: Vector2, delta: float
) -> Vector3:
	if m._state[i] == EnemyManager.ACTIVE:
		m._timer[i] -= delta
		if m._timer[i] <= 0.0:
			m._state[i] = EnemyManager.NORMAL
			m._timer[i] = m.shooter_interval * randf_range(0.85, 1.15)
			if m.projectiles:
				m.projectiles.fire(
					pos,
					dir,
					m.shooter_projectile_speed,
					m.shooter_projectile_damage,
					3.5,
					EnemyTypes.ATIRADOR
				)
		return Vector3.ZERO
	var on_screen := m.camera_rig.is_on_screen(pos, m.player.global_position, half, 0.6)
	if on_screen and dist < m.shooter_max_distance + 2.5:
		m._timer[i] -= delta
		if m._timer[i] <= 0.0:
			m._state[i] = EnemyManager.ACTIVE
			m._timer[i] = m.shooter_windup
			return Vector3.ZERO
	if dist > m.shooter_max_distance or not on_screen:
		return dir * m._speed[i]
	if dist < m.shooter_min_distance:
		return -dir * m._speed[i]
	var side := 1.0 if m._ids[i] % 2 == 0 else -1.0
	return Vector3(-dir.z, 0.0, dir.x) * side * m._speed[i] * 0.5


## Volátil: acende o pavio perto do jogador e explode depois do aviso.
## Retorna true se explodiu (e saiu da lista).
func exploder_tick(i: int, pos: Vector3, dist: float, delta: float) -> bool:
	if m._state[i] == EnemyManager.NORMAL:
		if dist < m.exploder_trigger_distance:
			m._state[i] = EnemyManager.ACTIVE
			m._timer[i] = m.exploder_fuse
			if m.effects:
				var warn := Color(1.0, 0.35, 0.1, 0.42)
				m._fx[i] = m.effects.warn_disc(pos, m.exploder_radius, m.exploder_fuse, warn)
		return false
	m._timer[i] -= delta
	if m._timer[i] > 0.0:
		return false
	if dist <= m.exploder_radius:
		m.player.take_damage(m.exploder_damage, "Volátil")
	if m.effects:
		m.effects.burst(pos, 0.4, m.exploder_radius, 0.35, Color(1.0, 0.65, 0.2, 0.9))
	if m.stats:
		m.stats.explosions += 1
	m._fx[i] = 0
	m._remove(i)
	m.enemy_exploded.emit(pos)
	return true
