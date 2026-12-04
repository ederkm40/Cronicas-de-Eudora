class_name MinionBehaviors
extends RefCounted
## Comportamentos dos lacaios (0.9-alpha), separados de MinionArmy para manter cada arquivo
## pequeno: corpo a corpo (e o arco do Ceifador), atirador, conjurador, espectro, guardião,
## explosivo, lanterna e devorador, mais o rastro venenoso. Cada função recebe o lacaio (`m`),
## o arquétipo, a arma de origem, o alvo e o poder do quadro; o estado continua em MinionArmy.

var army: MinionArmy


func act_melee(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	if t < 0:
		army._move_to(m, army._slot(m, 1.8), speed, delta)
		return
	var enemies := army.runtime.enemies
	var goal := enemies.position_of(t)
	var reach := float(arch.get("alcance", 1.0)) + enemies.body_radius(t)
	var around := goal + Vector3(cos(float(m.slot)), 0.0, sin(float(m.slot))) * reach * 0.7
	var dist: float = m.pos.distance_to(goal)
	if dist > reach:
		army._move_to(m, around, speed, delta)
	elif m.cd <= 0.0:
		m.cd = float(arch.get("intervalo", 0.8)) * float(w.s.get("intervalo", 0.8)) / 0.8
		m.facing = (goal - m.pos).normalized()
		if String(arch.get("comportamento", "")) != "ceifador":
			army._hit(t, m, army._damage(m, w, power))
			return
		# Ceifador: arco largo de foice, acerta todos ao alcance à frente.
		var attack := army._damage(m, w, power)
		var radius := float(arch.get("raio", 2.4)) * (1.0 + army._v("area"))
		for i in enemies.indices_in_radius(m.pos, radius):
			if i < enemies.count and (enemies.position_of(i) - m.pos).dot(m.facing) > -0.2:
				army._hit(i, m, attack)
		if army.runtime.effects:
			army.runtime.effects.burst(
				m.pos + m.facing * radius * 0.5, 0.1, radius * 0.6, 0.2, army._color(m, 0.5)
			)


func act_shooter(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	army._move_to(m, army._slot(m, 2.6), speed, delta)
	if t < 0 or m.cd > 0.0:
		return
	var goal := army.runtime.enemies.position_of(t)
	if goal.distance_to(m.pos) > float(arch.get("alcance", 8.0)):
		return
	m.cd = float(arch.get("intervalo", 1.1)) * float(w.s.get("intervalo", 0.8)) / 0.8
	var dir: Vector3 = goal - m.pos
	dir.y = 0.0
	m.facing = dir.normalized()
	(
		army
		. _bolts
		. append(
			{
				"pos": m.pos + Vector3(0, 0.7, 0),
				"dir": dir.normalized(),
				"left": float(arch.get("alcance", 8.0)) + 1.0,
				"attack": army._damage(m, w, power),
				"minion": m,
				"jumps": int(arch.get("saltos", 0)),
				"color": army._color(m, 1.0),
			}
		)
	)


func act_caster(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	army._move_to(m, army._slot(m, 2.2), speed, delta)
	if t < 0 or m.cd > 0.0:
		return
	var goal := army.runtime.enemies.position_of(t)
	if goal.distance_to(m.pos) > float(arch.get("alcance", 7.0)):
		return
	m.cd = float(arch.get("intervalo", 2.4)) * float(w.s.get("intervalo", 0.8)) / 0.8
	var radius := float(arch.get("raio", 1.8)) * (1.0 + army._v("area"))
	var attack := army._damage(m, w, power)
	army._blasts.append(
		{"pos": goal, "time": 0.45, "radius": radius, "attack": attack, "minion": m}
	)
	if army.runtime.effects:
		army.runtime.effects.warn_disc(goal, radius, 0.45, army._color(m, 0.45))


func act_specter(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	if t < 0:
		army._move_to(m, army._slot(m, 1.6), speed, delta)
		return
	var goal := army.runtime.enemies.position_of(t)
	var through: Vector3 = goal + m.facing * 1.5
	if army._move_to(m, through, speed, delta) < 0.3:
		m.rt = 0.0  # atravessou: escolhe outro
	if m.cd <= 0.0:
		m.cd = float(arch.get("intervalo", 0.45))
		var attack := army._damage(m, w, power)
		for i in army.runtime.enemies.indices_in_radius(m.pos, float(arch.get("alcance", 0.9))):
			if i < army.runtime.enemies.count:
				army._hit(i, m, attack)


func act_guardian(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	var home := army.runtime.player.global_position
	var post := army._slot(m, 1.7)
	if t >= 0:
		var threat := army.runtime.enemies.position_of(t)
		post = home + (threat - home).normalized() * 1.7
	army._move_to(m, post, speed, delta)
	if m.cd > 0.0:
		return
	var radius := float(arch.get("raio", 1.6))
	var near := army.runtime.enemies.indices_in_radius(m.pos, radius + 0.4)
	if near.is_empty():
		return
	m.cd = float(arch.get("intervalo", 1.4))
	var attack := army._damage(m, w, power)
	for i in near:
		if i < army.runtime.enemies.count:
			var away: Vector3 = army.runtime.enemies.position_of(i) - m.pos
			away.y = 0.0
			army.runtime.enemies.apply_effects(i, 0.0, 0.0, 0.0, away.normalized() * 3.0)
			army._hit(i, m, attack)
	if army.runtime.effects:
		army.runtime.effects.burst(m.pos, 0.3, radius, 0.25, army._color(m, 0.6))


func act_bomb(
	k: int,
	m: Dictionary,
	arch: Dictionary,
	w: Dictionary,
	t: int,
	power: float,
	speed: float,
	delta: float
) -> void:
	if t < 0:
		army._move_to(m, army._slot(m, 1.5), speed, delta)
		return
	var goal := army.runtime.enemies.position_of(t)
	if army._move_to(m, goal, speed, delta) > float(arch.get("alcance", 0.9)):
		return
	var radius := float(arch.get("raio", 2.6)) * (1.0 + army._v("area"))
	var attack := army._damage(m, w, power)
	for i in army.runtime.enemies.indices_in_radius(m.pos, radius):
		if i < army.runtime.enemies.count:
			army._hit(i, m, attack)
	if army.runtime.effects:
		army.runtime.effects.burst(m.pos, 0.3, radius, 0.4, army._color(m, 0.8))
	army._fall(k, false)


func act_lantern(m: Dictionary, arch: Dictionary, speed: float, delta: float) -> void:
	var home := army.runtime.player.global_position
	var a := float(m.slot) + Time.get_ticks_msec() * 0.0015
	army._move_to(m, home + Vector3(cos(a), 0.0, sin(a)) * 1.1, speed, delta)
	if m.cd > 0.0:
		return
	m.cd = float(arch.get("intervalo", 4.0))
	army.gain(float(arch.get("gera_fragmentos", 1.0)))
	army.runtime.player.heal(float(arch.get("cura", 2.0)))
	if army.runtime.effects:
		army.runtime.effects.burst(m.pos, 0.1, 0.8, 0.3, army._color(m, 0.7))


func act_ghoul(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	var hungry := float(m.hp) < float(m.max_hp) * 0.7 or t < 0
	if hungry:
		var best := -1
		var near := 6.0
		for c in army.corpses.size():
			var d: float = army.corpses[c].pos.distance_to(m.pos)
			if d < near:
				near = d
				best = c
		if best >= 0:
			if army._move_to(m, army.corpses[best].pos, speed, delta) < 0.5:
				army.corpses.remove_at(best)
				m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.3)
				var cap := float(arch.get("crescimento_maximo", 1.0))
				m.grow = minf(cap, float(m.grow) + float(arch.get("crescimento", 0.04)))
				m.size = 1.0 + float(m.grow) * 0.4
			return
	act_melee(m, arch, w, t, power, speed, delta)


func tick_trail(m: Dictionary, delta: float) -> void:
	var trail := army.rule("rastro_venenoso")
	if trail.is_empty():
		return
	m.trail = float(m.trail) - delta
	if m.trail <= 0.0:
		m.trail = float(trail.get("intervalo", 3.0))
		for i in army.runtime.enemies.indices_in_radius(m.pos, 1.4):
			if i < army.runtime.enemies.count:
				var s := army.runtime.enemies.status.index_of("envenenado")
				army.runtime.enemies.status.apply(i, s, float(trail.get("dano", 6.0)))
		if army.runtime.effects:
			army.runtime.effects.warn_disc(m.pos, 1.4, 1.0, Color(0.5, 0.9, 0.3, 0.35))
