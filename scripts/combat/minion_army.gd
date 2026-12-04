class_name MinionArmy
extends Node3D
## Lacaios do jogador (0.9-alpha, `PROPOSTO_NAO_APROVADO`): criaturas com vida, função e alvo
## próprios, lidas de res://data/invocacoes.json. Vem das armas de comportamento "lacaio" (e das
## "invocacao" que dizem qual lacaio chamam), das habilidades de classe e da reanimação de restos.
##
## - Permanentes (das armas): quando caem, voltam sozinhos depois de "reerguer" s, ou na hora se
##   houver fragmentos de alma ("custo_reerguer").
## - Temporários (habilidades, revenantes): somem no fim da duração e não voltam.
## - Fragmentos de alma: cada abate dá um pouco (mais se foi um lacaio), elites e chefes dão
##   muito. Com o máximo, vem a Maré de almas: os lacaios ficam mais fortes por alguns segundos.
## - Restos: os inimigos mortos deixam restos por alguns segundos (só com lacaios ou armas de
##   restos na build). Servem para explodir, reanimar e alimentar o Carniçal. Um lacaio nunca
##   deixa resto: não existe ciclo de morte que gere lacaios sem fim.
## - Regras (efeito "lacaios" de relíquias, sinergias e subclasses) mudam o funcionamento.
##
## Desempenho: alvo escolhido a cada RETARGET s (escalonado), dano sofrido a cada DAMAGE_TICK s,
## desenho por forma num MultiMesh cada.

signal minion_died(arch: StringName, where: Vector3)
signal tide_started

const DATA := "invocacoes"
const RETARGET := 0.3
const DAMAGE_TICK := 0.25
const MINION_CONTACT := 0.5  ## Fração do dano de contato do inimigo que um lacaio sofre.
const MAX_ATTACKERS := 4
const LEASH := 11.0  ## Distância do jogador além da qual o lacaio não persegue.
const BOLT_SPEED := 16.0
const RULES := [
	"elemento",
	"explodir_ao_morrer",
	"poucos_e_fortes",
	"almas_por_dano",
	"raio_salta",
	"rastro_venenoso",
	"guarda_compartilhada",
	"maldicao_fortalece",
	"restos_reerguem",
]

var runtime: SkillRuntime
var minions: Array[Dictionary] = []
var corpses: Array[Dictionary] = []  ## {pos, time, color, size}
var souls := 0.0
var tide_left := 0.0
var active := false  ## Há lacaios, restos ou regras na build: colhe almas e restos.
var stats := {
	"invocados": 0,
	"caidos": 0,
	"reerguidos": 0,
	"abates": 0,
	"fragmentos": 0.0,
	"mares": 0,
	"sacrificios": 0,
	"restos_detonados": 0,
	"revenantes": 0,
}
var _rules: Array[Dictionary] = []
var _queue: Array[Dictionary] = []  ## Permanentes caídos esperando voltar.
var _bolts: Array[Dictionary] = []
var _blasts: Array[Dictionary] = []  ## Explosões avisadas dos magos.
var _damage_timer := 0.0
var _hunt_timer := 0.0
var _damage_pool := 0.0  ## Dano acumulado para a regra "almas_por_dano".
var _proxies := {}
var _renderer: MinionRenderer


func _ready() -> void:
	_renderer = MinionRenderer.new()
	_renderer.name = "Desenho"
	add_child(_renderer)


# ---------------------------------------------------------------- dados


static func archetype(id: String) -> Dictionary:
	return ContentDB.entry("arquetipos", id)


static func config(key: String) -> Variant:
	var t: Variant = ContentDB.table(key)
	return t if t != null else {}


func _cfg(key: String, fallback: float) -> float:
	var table: Dictionary = MinionArmy.config("fragmentos")
	return float(table.get(key, fallback))


func _v(key: String) -> float:
	return runtime.sheet.value(key) if runtime and runtime.sheet else 0.0


## Regras ativas (efeitos "lacaios" da build). Chamado pela expansão quando a build muda.
func set_rules(effects: Array) -> void:
	_rules.clear()
	for e: Dictionary in effects:
		if String(e.get("tipo", "")) == "lacaios":
			_rules.append(e)
	_proxies.clear()
	if runtime:
		sync(runtime.weapons)
	_update_active()


## A regra ativa com esse nome (vazia se não houver). Várias iguais: vale a primeira.
func rule(name: String) -> Dictionary:
	for r in _rules:
		if String(r.get("regra", "")) == name:
			return r
	return {}


func _update_active() -> void:
	var has_source := false
	if runtime:
		for w in runtime.weapons:
			if is_minion_weapon(w) or w.behavior in ["restos", "reanimar", "sacrificio"]:
				has_source = true
	active = has_source or not _rules.is_empty() or not minions.is_empty()


static func is_minion_weapon(w: Dictionary) -> bool:
	return (
		String(w.get("behavior", "")) == "lacaio"
		or String(w.get("minion", "")) != "" and String(w.get("behavior", "")) == "invocacao"
	)


# ---------------------------------------------------------------- quantidade


## Ajusta os lacaios permanentes às armas atuais (chamado sempre que a ficha ou as armas mudam).
func sync(weapons: Array[Dictionary]) -> void:
	_proxies.clear()
	var wanted := {}
	for w in weapons:
		if is_minion_weapon(w):
			wanted[w.id] = _wanted(w)
	var k := minions.size() - 1
	while k >= 0:
		var m := minions[k]
		if not m.temp and not wanted.has(m.weapon):
			minions.remove_at(k)
		k -= 1
	_queue = _queue.filter(func(q: Dictionary) -> bool: return wanted.has(q.weapon))
	for w in weapons:
		if not wanted.has(w.id):
			continue
		var have := _permanent_count(w.id)
		while have > int(wanted[w.id]):
			_drop_one(w.id)
			have -= 1
		while have < int(wanted[w.id]) and _room():
			_spawn(w, _arch_of(w), false, 0.0, true)
			have += 1
		for m in minions:
			if m.weapon == w.id and not m.temp:
				_rescale(m, w)
	_update_active()


func _wanted(w: Dictionary) -> int:
	var arch := _arch_of(w)
	var n := maxi(1, int(w.s.get("quantidade", 1)))
	var strong := rule("poucos_e_fortes")
	if not strong.is_empty():
		n = maxi(1, ceili(n * float(strong.get("quantidade", 0.5))))
	if arch.has("limite"):
		n = mini(n, int(arch.limite) + int(_v("invocacoes") * 0.5))
	return n


func _limit_total() -> int:
	return int(MinionArmy.config("limite_total")) if MinionArmy.config("limite_total") else 36


func _room() -> bool:
	return minions.size() < _limit_total()


func _permanent_count(weapon: StringName) -> int:
	var n := 0
	for m in minions:
		if m.weapon == weapon and not m.temp:
			n += 1
	for q in _queue:
		if q.weapon == weapon:
			n += 1
	return n


func _drop_one(weapon: StringName) -> void:
	for k in _queue.size():
		if _queue[k].weapon == weapon:
			_queue.remove_at(k)
			return
	for k in minions.size():
		if minions[k].weapon == weapon and not minions[k].temp:
			minions.remove_at(k)
			return


func _arch_of(w: Dictionary) -> Dictionary:
	var id := String(w.get("minion", ""))
	var arch := MinionArmy.archetype(id)
	return arch if not arch.is_empty() else MinionArmy.archetype("esqueleto_guerreiro")


## Quantos lacaios vivos (de um arquétipo, ou todos).
func count(arch: String = "") -> int:
	if arch == "":
		return minions.size()
	var n := 0
	for m in minions:
		if String(m.arch) == arch:
			n += 1
	return n


# ---------------------------------------------------------------- criação


func _spawn(w: Dictionary, arch: Dictionary, temp: bool, duration: float, fx: bool) -> Dictionary:
	var origin := runtime.player.global_position
	var angle := randf() * TAU
	var m := {
		"arch": StringName(arch.id),
		"weapon": w.id,
		"pos": origin + Vector3(cos(angle), 0.0, sin(angle)) * 1.4,
		"hp": 1.0,
		"max_hp": 1.0,
		"cd": randf_range(0.0, 0.4),
		"rt": randf_range(0.0, RETARGET),
		"target": -1,
		"tid": -1,
		"temp": temp,
		"time": duration,
		"grow": 0.0,
		"flash": 0.0,
		"facing": Vector3.FORWARD,
		"slot": randf() * TAU,
		"tint": Color(0, 0, 0, 0),
		"size": 1.0,
		"trail": 0.0,
		"src": w,
	}
	_rescale(m, w)
	m.hp = m.max_hp
	minions.append(m)
	stats.invocados += 1
	if fx and runtime.effects:
		runtime.effects.burst(m.pos, 0.2, 1.3, 0.35, _color(m, 0.8))
	return m


func _rescale(m: Dictionary, w: Dictionary) -> void:
	var arch := MinionArmy.archetype(String(m.arch))
	var life := float(w.s.get("vida", 40.0)) * float(arch.get("vida", 1.0))
	life *= 1.0 + _v("vida_lacaio")
	var strong := rule("poucos_e_fortes")
	if not strong.is_empty():
		life *= 1.0 + float(strong.get("poder", 1.0))
	var ratio := float(m.hp) / maxf(float(m.max_hp), 0.01)
	m.max_hp = life
	m.hp = life * clampf(ratio, 0.0, 1.0)


## Companheiros temporários de habilidades e efeitos: somem depois de `duration` s.
func summon_temporary(w: Dictionary, amount: int, duration: float) -> int:
	var arch := _arch_of(w)
	var made := 0
	for n in amount:
		if not _room():
			break
		_spawn(w, arch, true, duration, true)
		made += 1
	_update_active()
	return made


## Reanima até `amount` restos como revenantes temporários (consome os restos).
func raise_revenants(w: Dictionary, amount: int, duration: float, near: Vector3, reach: float) -> int:
	var arch := MinionArmy.archetype("revenante")
	var made := 0
	var k := corpses.size() - 1
	while k >= 0 and made < amount and _room():
		var c := corpses[k]
		if c.pos.distance_to(near) <= reach:
			var m := _spawn(w, arch, true, duration, true)
			m.pos = c.pos
			m.tint = c.color
			m.size = c.size
			corpses.remove_at(k)
			made += 1
			stats.revenantes += 1
		k -= 1
	return made


# ---------------------------------------------------------------- almas e restos


## Um inimigo morreu (qualquer causa). Elite = 1, chefe = 2.
func on_enemy_killed(where: Vector3, kind: int, rank: int = 0) -> void:
	if not active:
		return
	var info := EnemyTypes.info(kind)
	var table: Dictionary = MinionArmy.config("restos")
	corpses.append(
		{
			"pos": Vector3(where.x, 0.0, where.z),
			"time": float(table.get("duracao", 9.0)),
			"color": info.get("color", Color(0.6, 0.6, 0.6)),
			"size": clampf(float(info.get("radius", 0.32)) / 0.32, 0.7, 2.2),
		}
	)
	while corpses.size() > int(table.get("maximo", 24)):
		corpses.remove_at(0)
	match rank:
		1:
			gain(_cfg("elite", 4.0))
		2:
			gain(_cfg("chefe", 10.0))
		_:
			gain(_cfg("abate", 0.06))
	var raise := rule("restos_reerguem")
	if not raise.is_empty() and randf() < float(raise.get("chance", 0.1)):
		var w := _proxy_weapon()
		if not w.is_empty():
			raise_revenants(w, 1, float(raise.get("duracao", 6.0)), where, 1.0)


func _proxy_weapon() -> Dictionary:
	for w in runtime.weapons:
		if is_minion_weapon(w):
			return w
	return {"id": &"revenante", "s": {"dano": 10.0, "vida": 40.0}, "minion": "revenante"}


## Soma fragmentos de alma. No máximo, começa a Maré de almas.
func gain(amount: float) -> void:
	if amount <= 0.0:
		return
	amount *= 1.0 + _v("fragmentos")
	stats.fragmentos = float(stats.fragmentos) + amount
	souls = minf(souls + amount, _cfg("maximo", 30.0))
	if souls >= _cfg("maximo", 30.0) and tide_left <= 0.0 and not minions.is_empty():
		_start_tide()


## Gasta fragmentos (armas de sacrifício, reerguer). Retorna false se não havia o bastante.
func spend(amount: float) -> bool:
	if souls < amount:
		return false
	souls -= amount
	return true


func _start_tide() -> void:
	souls = 0.0
	tide_left = _cfg("mare_duracao", 6.0)
	stats.mares += 1
	for m in minions:
		m.hp = minf(m.max_hp, m.hp + m.max_hp * _cfg("mare_cura", 0.5))
	if runtime.effects:
		runtime.effects.burst(runtime.player.global_position, 0.5, 6.0, 0.6, Color(0.6, 1.0, 0.8, 0.7))
	tide_started.emit()


## Detona até `quantidade` restos perto do jogador (comportamento "restos").
func detonate(w: Dictionary) -> bool:
	var origin := runtime.player.global_position
	var reach := float(w.s.get("alcance", 9.0))
	var amount := maxi(1, int(w.s.get("quantidade", 3)))
	var radius := float(w.s.get("raio", 2.0))
	var done := 0
	var k := corpses.size() - 1
	while k >= 0 and done < amount:
		var c := corpses[k]
		k -= 1
		if c.pos.distance_to(origin) > reach:
			continue
		corpses.remove_at(k + 1)
		done += 1
		for i in runtime.enemies.indices_in_radius(c.pos, radius * float(c.size)):
			if i < runtime.enemies.count:
				runtime.strike(i, w)
		if runtime.effects:
			runtime.effects.burst(c.pos, 0.2, radius * float(c.size), 0.3, runtime.element_color(w))
	stats.restos_detonados = int(stats.restos_detonados) + done
	return done > 0


## Comportamento "reanimar": ergue revenantes dos restos ao redor.
func reanimate(w: Dictionary) -> bool:
	var made := raise_revenants(
		w,
		maxi(1, int(w.s.get("quantidade", 2))),
		float(w.s.get("duracao", 8.0)),
		runtime.player.global_position,
		float(w.s.get("alcance", 9.0))
	)
	return made > 0


## Comportamento "sacrificio": o lacaio permanente mais ferido vira uma explosão; ele volta
## pela fila de sempre. Sem lacaio, consome fragmentos (se houver) para uma explosão menor.
func sacrifice(w: Dictionary) -> bool:
	var pick := -1
	var lowest := 2.0
	for k in minions.size():
		var m := minions[k]
		var ratio := float(m.hp) / float(m.max_hp)
		if not m.temp and ratio < lowest:
			lowest = ratio
			pick = k
	var where := runtime.player.global_position
	var power := 1.0
	if pick >= 0:
		var m := minions[pick]
		where = m.pos
		power = 1.0 + float(m.max_hp) / 60.0
		_fall(pick, false)
		stats.sacrificios += 1
	elif spend(float(w.s.get("custo", 3.0))):
		power = 0.6
	else:
		return false
	var radius := float(w.s.get("raio", 3.0))
	for i in runtime.enemies.indices_in_radius(where, radius):
		if i < runtime.enemies.count:
			runtime.strike(i, w, power)
	runtime.player.heal(runtime.player.max_hp * float(w.s.get("cura", 0.03)))
	if runtime.effects:
		runtime.effects.burst(where, 0.3, radius, 0.45, runtime.element_color(w))
	return true


## Dano em área contra os lacaios (ataques do chefe, perigos). Retorna quantos acertou.
func damage_area(center: Vector3, radius: float, amount: float) -> int:
	var hits := 0
	var k := minions.size() - 1
	while k >= 0:
		var m := minions[k]
		if m.pos.distance_to(center) <= radius and not _untouchable(m):
			hits += 1
			_hurt(k, amount)
		k -= 1
	return hits


func _untouchable(m: Dictionary) -> bool:
	return bool(MinionArmy.archetype(String(m.arch)).get("intocavel", false))


func _hurt(k: int, amount: float) -> void:
	var m := minions[k]
	var armor := float(MinionArmy.archetype(String(m.arch)).get("armadura", 0.0))
	m.hp -= amount * (1.0 - armor)
	m.flash = 0.12
	if m.hp <= 0.0:
		_fall(k, true)


## Um lacaio caiu: efeitos de morte, fila para voltar (permanentes) e aviso.
func _fall(k: int, killed: bool) -> void:
	var m := minions[k]
	minions.remove_at(k)
	stats.caidos += 1
	if runtime.effects:
		runtime.effects.burst(m.pos, 0.1, 0.9, 0.3, Color(0.75, 0.75, 0.8, 0.6))
	var boom := rule("explodir_ao_morrer")
	if not boom.is_empty() and killed:
		var element := maxi(ContentDB.element_index(String(boom.get("elemento", "sombra"))), 0)
		var dmg := float(boom.get("dano", 20.0)) * (1.0 + _v("dano_lacaio"))
		var radius := float(boom.get("raio", 2.0))
		for i in runtime.enemies.indices_in_radius(m.pos, radius):
			if i < runtime.enemies.count:
				runtime.enemies.hit_element(i, dmg, element, m.weapon)
		if runtime.effects:
			var color := ContentDB.element_color(element)
			color.a = 0.75
			runtime.effects.burst(m.pos, 0.2, radius, 0.35, color)
	if not m.temp:
		var arch := MinionArmy.archetype(String(m.arch))
		_queue.append({"weapon": m.weapon, "time": float(arch.get("reerguer", 8.0))})
	minion_died.emit(m.arch, m.pos)


# ---------------------------------------------------------------- quadro a quadro


func _process(delta: float) -> void:
	if runtime == null or runtime.player == null or not runtime.player.alive:
		return
	if tide_left > 0.0:
		tide_left -= delta
	_tick_corpses(delta)
	_tick_queue(delta)
	var buffs := _banner_points()
	var k := minions.size() - 1
	while k >= 0:
		if k < minions.size():
			_tick_minion(k, delta, buffs)
		k -= 1
	_tick_bolts(delta)
	_tick_blasts(delta)
	_damage_timer -= delta
	if _damage_timer <= 0.0:
		_damage_timer = DAMAGE_TICK
		_take_hits()
	_hunt_timer -= delta
	if _hunt_timer <= 0.0:
		_hunt_timer = 0.25
		_share_points()
	_renderer.draw(self)


func _tick_corpses(delta: float) -> void:
	var k := corpses.size() - 1
	while k >= 0:
		corpses[k].time -= delta
		if corpses[k].time <= 0.0:
			corpses.remove_at(k)
		k -= 1


func _tick_queue(delta: float) -> void:
	var cost := _cfg("custo_reerguer", 2.0)
	var k := _queue.size() - 1
	while k >= 0:
		var q := _queue[k]
		q.time -= delta
		var w := runtime.find(q.weapon)
		if w.is_empty():
			_queue.remove_at(k)
		elif _room() and (q.time <= 0.0 or souls >= cost and spend(cost)):
			_queue.remove_at(k)
			_spawn(w, _arch_of(w), false, 0.0, true)
			stats.reerguidos += 1
		k -= 1


## Estandartes vivos: [posição, raio, bônus de dano, bônus de cadência, cura].
func _banner_points() -> Array:
	var out := []
	for m in minions:
		if String(m.arch) == "estandarte_osseo" or _behavior(m) == "estandarte":
			var arch := MinionArmy.archetype(String(m.arch))
			out.append(
				[
					m.pos,
					float(arch.get("raio", 5.0)),
					float(arch.get("bonus_dano", 0.25)),
					float(arch.get("bonus_cadencia", 0.2)),
					float(arch.get("cura", 0.04))
				]
			)
	return out


func _behavior(m: Dictionary) -> String:
	return String(MinionArmy.archetype(String(m.arch)).get("comportamento", "corpo_a_corpo"))


func _tick_minion(k: int, delta: float, buffs: Array) -> void:
	var m := minions[k]
	var arch := MinionArmy.archetype(String(m.arch))
	if m.temp:
		m.time -= delta
		if m.time <= 0.0:
			minions.remove_at(k)
			if runtime.effects:
				runtime.effects.burst(m.pos, 0.1, 0.7, 0.25, _color(m, 0.4))
			return
	var w := runtime.find(m.weapon)
	if w.is_empty() and not m.temp:
		minions.remove_at(k)
		return
	if w.is_empty():
		w = m.src  # Temporário de um efeito (não fica na lista de armas): usa a ficha da origem.
	if m.flash > 0.0:
		m.flash -= delta
	var power := 1.0
	var haste := 1.0
	for b: Array in buffs:
		if m.pos.distance_to(b[0]) <= float(b[1]) and _behavior(m) != "estandarte":
			power += float(b[2])
			haste += float(b[3])
			m.hp = minf(m.max_hp, m.hp + m.max_hp * float(b[4]) * delta)
	if tide_left > 0.0:
		power += _cfg("mare_dano", 0.5)
		haste += 0.3
	m.cd -= delta * haste * (1.0 + _v("velocidade_lacaio"))
	m.rt -= delta
	if m.rt <= 0.0:
		m.rt = RETARGET
		_retarget(m, arch)
	var t := _valid_target(m)
	var speed := float(arch.get("velocidade", 5.0)) * (1.0 + _v("velocidade_lacaio"))
	if tide_left > 0.0:
		speed *= 1.3
	match String(arch.get("comportamento", "corpo_a_corpo")):
		"atirador":
			_act_shooter(m, arch, w, t, power, speed, delta)
		"conjurador":
			_act_caster(m, arch, w, t, power, speed, delta)
		"espectro":
			_act_specter(m, arch, w, t, power, speed, delta)
		"guardiao":
			_act_guardian(m, arch, w, t, power, speed, delta)
		"estandarte":
			_move_to(m, _slot(m, 1.4), speed, delta)
		"explosivo":
			_act_bomb(k, m, arch, w, t, power, speed, delta)
		"lanterna":
			_act_lantern(m, arch, speed, delta)
		"devorador":
			_act_ghoul(m, arch, w, t, power, speed, delta)
		_:
			_act_melee(m, arch, w, t, power, speed, delta)
	_tick_trail(m, delta)


func _valid_target(m: Dictionary) -> int:
	var t := int(m.target)
	var enemies := runtime.enemies
	if t < 0 or t >= enemies.count or enemies.id_of(t) != int(m.tid):
		m.target = -1
		return -1
	return t


func _retarget(m: Dictionary, arch: Dictionary) -> void:
	var enemies := runtime.enemies
	var home := runtime.player.global_position
	var pick := -1
	match String(arch.get("alvo", "proximo")):
		"ameaca":
			pick = enemies.nearest(home, 9.0)
		"elite":
			var best := -1.0
			for i in enemies.indices_in_radius(home, 10.0):
				if enemies.hp_of(i) > best:
					best = enemies.hp_of(i)
					pick = i
		"distante":
			var reach := float(arch.get("alcance", 8.0))
			var far := -1.0
			for i in enemies.indices_in_radius(m.pos, reach):
				var d := enemies.position_of(i).distance_to(m.pos)
				if EnemyTypes.base_of(enemies.kind_of(i)) == EnemyTypes.ATIRADOR:
					d += 50.0  # atiradores primeiro
				if d > far:
					far = d
					pick = i
		"denso":
			pick = _densest(home)
		_:
			pick = enemies.nearest(m.pos, 9.0)
	if pick >= 0 and enemies.position_of(pick).distance_to(home) > LEASH:
		pick = -1
	m.target = pick
	m.tid = enemies.id_of(pick) if pick >= 0 else -1


## O inimigo com mais vizinhos (amostra de até 10 perto do jogador).
func _densest(home: Vector3) -> int:
	var enemies := runtime.enemies
	var near := enemies.indices_in_radius(home, 9.0)
	var best := -1
	var most := -1
	var step := maxi(1, near.size() / 10)
	var n := 0
	while n < near.size():
		var i := near[n]
		var around := enemies.indices_in_radius(enemies.position_of(i), 2.0).size()
		if around > most:
			most = around
			best = i
		n += step
	return best


func _slot(m: Dictionary, radius: float) -> Vector3:
	var home := runtime.player.global_position
	var a := float(m.slot) + Time.get_ticks_msec() * 0.0002
	return home + Vector3(cos(a), 0.0, sin(a)) * radius


func _move_to(m: Dictionary, goal: Vector3, speed: float, delta: float) -> float:
	var to: Vector3 = goal - m.pos
	to.y = 0.0
	var dist := to.length()
	if dist > 0.05:
		var step := minf(speed * delta, dist)
		m.pos += to / dist * step
		m.facing = to / dist
	return dist


func _damage(m: Dictionary, w: Dictionary, power: float) -> Dictionary:
	var key := "%s:%s" % [m.weapon, m.arch]
	if not _proxies.has(key):
		var arch := MinionArmy.archetype(String(m.arch))
		var element := int(w.get("element", 0))
		var element_id := String(w.get("element_id", "fisico"))
		var inherit := rule("elemento")
		if not inherit.is_empty():
			element_id = String(inherit.get("elemento", element_id))
			element = maxi(ContentDB.element_index(element_id), 0)
		var extra: Dictionary = w.get("extra", {})
		if arch.has("estado"):
			extra = {"estado": arch.estado, "chance": 0.35}
		if not inherit.is_empty() and inherit.has("estado"):
			extra = {"estado": inherit.estado, "chance": float(inherit.get("chance", 0.3))}
		var strong := rule("poucos_e_fortes")
		var mult := float(arch.get("dano", 1.0)) * (1.0 + _v("dano_lacaio"))
		if not strong.is_empty():
			mult *= 1.0 + float(strong.get("poder", 1.0))
		_proxies[key] = {
			"id": m.weapon,
			"s": {"dano": float(w.s.get("dano", 8.0)) * mult},
			"extra": extra,
			"element": element,
			"element_id": element_id,
		}
	var proxy: Dictionary = _proxies[key]
	return {
		"id": proxy.id,
		"s": {"dano": float(proxy.s.dano) * power * (1.0 + float(m.grow))},
		"extra": proxy.extra,
		"element": proxy.element,
		"element_id": proxy.element_id,
	}


## Golpe de lacaio: conta abates, alma e as regras de acerto.
func _hit(i: int, m: Dictionary, attack: Dictionary, scale: float = 1.0) -> bool:
	var enemies := runtime.enemies
	if i < 0 or i >= enemies.count:
		return false
	var curse := rule("maldicao_fortalece")
	if not curse.is_empty():
		var cursed := enemies.status.index_of("amaldicoado")
		if enemies.status.has(i, cursed):
			scale *= 1.0 + float(curse.get("bonus", 0.4))
	var where := enemies.position_of(i)
	var killed := runtime.strike(i, attack, scale)
	var per := rule("almas_por_dano")
	if not per.is_empty():
		_damage_pool += float(attack.s.dano) * scale
		var step := float(per.get("por", 250.0))
		while _damage_pool >= step:
			_damage_pool -= step
			gain(1.0)
	var jump := rule("raio_salta")
	if not jump.is_empty() and randf() < float(jump.get("chance", 0.25)):
		_jump_bolt(where, attack, int(jump.get("saltos", 2)))
	if killed:
		stats.abates += 1
		var arch := MinionArmy.archetype(String(m.arch))
		gain(_cfg("abate_lacaio", 0.35) + float(arch.get("fragmentos_por_abate", 0.0)))
	return killed


func _jump_bolt(from: Vector3, attack: Dictionary, jumps: int) -> void:
	var enemies := runtime.enemies
	var bolt := attack.duplicate()
	bolt["element"] = maxi(ContentDB.element_index("raio"), 0)
	bolt["s"] = {"dano": float(attack.s.dano) * 0.5}
	bolt["extra"] = {}
	var point := from
	for n in jumps:
		var next := enemies.nearest(point, 3.5)
		if next < 0 or enemies.position_of(next).distance_to(point) < 0.05:
			break
		var to := enemies.position_of(next)
		if runtime.effects:
			runtime.effects.burst(to, 0.05, 0.5, 0.15, Color(1.0, 0.95, 0.4, 0.9))
		runtime.strike(next, bolt)
		point = to + Vector3(0.01, 0, 0)


# ---------------------------------------------------------------- comportamentos


func _act_melee(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	if t < 0:
		_move_to(m, _slot(m, 1.8), speed, delta)
		return
	var enemies := runtime.enemies
	var goal := enemies.position_of(t)
	var reach := float(arch.get("alcance", 1.0)) + enemies.body_radius(t)
	var around := goal + Vector3(cos(float(m.slot)), 0.0, sin(float(m.slot))) * reach * 0.7
	var dist: float = m.pos.distance_to(goal)
	if dist > reach:
		_move_to(m, around, speed, delta)
	elif m.cd <= 0.0:
		m.cd = float(arch.get("intervalo", 0.8)) * float(w.s.get("intervalo", 0.8)) / 0.8
		m.facing = (goal - m.pos).normalized()
		if String(arch.get("comportamento", "")) != "ceifador":
			_hit(t, m, _damage(m, w, power))
			return
		# Ceifador: arco largo de foice, acerta todos ao alcance à frente.
		var attack := _damage(m, w, power)
		var radius := float(arch.get("raio", 2.4)) * (1.0 + _v("area"))
		for i in enemies.indices_in_radius(m.pos, radius):
			if i < enemies.count and (enemies.position_of(i) - m.pos).dot(m.facing) > -0.2:
				_hit(i, m, attack)
		if runtime.effects:
			runtime.effects.burst(m.pos + m.facing * radius * 0.5, 0.1, radius * 0.6, 0.2, _color(m, 0.5))


func _act_shooter(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	_move_to(m, _slot(m, 2.6), speed, delta)
	if t < 0 or m.cd > 0.0:
		return
	var goal := runtime.enemies.position_of(t)
	if goal.distance_to(m.pos) > float(arch.get("alcance", 8.0)):
		return
	m.cd = float(arch.get("intervalo", 1.1)) * float(w.s.get("intervalo", 0.8)) / 0.8
	var dir: Vector3 = goal - m.pos
	dir.y = 0.0
	m.facing = dir.normalized()
	(
		_bolts
		. append(
			{
				"pos": m.pos + Vector3(0, 0.7, 0),
				"dir": dir.normalized(),
				"left": float(arch.get("alcance", 8.0)) + 1.0,
				"attack": _damage(m, w, power),
				"minion": m,
				"jumps": int(arch.get("saltos", 0)),
				"color": _color(m, 1.0),
			}
		)
	)


func _tick_bolts(delta: float) -> void:
	var enemies := runtime.enemies
	var k := _bolts.size() - 1
	while k >= 0:
		var b := _bolts[k]
		k -= 1
		var step := BOLT_SPEED * delta
		b.pos += b.dir * step
		b.left -= step
		var hit := enemies.hit_at(b.pos, 0.4)
		if hit >= 0:
			var where := enemies.position_of(hit)
			_hit(hit, b.minion, b.attack)
			if int(b.jumps) > 0:
				_jump_bolt(where, b.attack, int(b.jumps))
			_bolts.remove_at(k + 1)
		elif b.left <= 0.0:
			_bolts.remove_at(k + 1)


func bolt_points() -> Array:
	var out := []
	for b in _bolts:
		out.append([b.pos, b.dir, b.color])
	return out


func _act_caster(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	_move_to(m, _slot(m, 2.2), speed, delta)
	if t < 0 or m.cd > 0.0:
		return
	var goal := runtime.enemies.position_of(t)
	if goal.distance_to(m.pos) > float(arch.get("alcance", 7.0)):
		return
	m.cd = float(arch.get("intervalo", 2.4)) * float(w.s.get("intervalo", 0.8)) / 0.8
	var radius := float(arch.get("raio", 1.8)) * (1.0 + _v("area"))
	var attack := _damage(m, w, power)
	_blasts.append({"pos": goal, "time": 0.45, "radius": radius, "attack": attack, "minion": m})
	if runtime.effects:
		runtime.effects.warn_disc(goal, radius, 0.45, _color(m, 0.45))


func _tick_blasts(delta: float) -> void:
	var k := _blasts.size() - 1
	while k >= 0:
		var b := _blasts[k]
		k -= 1
		b.time -= delta
		if b.time > 0.0:
			continue
		_blasts.remove_at(k + 1)
		for i in runtime.enemies.indices_in_radius(b.pos, b.radius):
			if i < runtime.enemies.count:
				_hit(i, b.minion, b.attack)
		if runtime.effects:
			runtime.effects.burst(b.pos, 0.2, b.radius, 0.3, _color(b.minion, 0.7))


func _act_specter(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	if t < 0:
		_move_to(m, _slot(m, 1.6), speed, delta)
		return
	var goal := runtime.enemies.position_of(t)
	var through: Vector3 = goal + m.facing * 1.5
	if _move_to(m, through, speed, delta) < 0.3:
		m.rt = 0.0  # atravessou: escolhe outro
	if m.cd <= 0.0:
		m.cd = float(arch.get("intervalo", 0.45))
		var attack := _damage(m, w, power)
		for i in runtime.enemies.indices_in_radius(m.pos, float(arch.get("alcance", 0.9))):
			if i < runtime.enemies.count:
				_hit(i, m, attack)


func _act_guardian(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	var home := runtime.player.global_position
	var post := _slot(m, 1.7)
	if t >= 0:
		var threat := runtime.enemies.position_of(t)
		post = home + (threat - home).normalized() * 1.7
	_move_to(m, post, speed, delta)
	if m.cd > 0.0:
		return
	var radius := float(arch.get("raio", 1.6))
	var near := runtime.enemies.indices_in_radius(m.pos, radius + 0.4)
	if near.is_empty():
		return
	m.cd = float(arch.get("intervalo", 1.4))
	var attack := _damage(m, w, power)
	for i in near:
		if i < runtime.enemies.count:
			var away: Vector3 = runtime.enemies.position_of(i) - m.pos
			away.y = 0.0
			runtime.enemies.apply_effects(i, 0.0, 0.0, 0.0, away.normalized() * 3.0)
			_hit(i, m, attack)
	if runtime.effects:
		runtime.effects.burst(m.pos, 0.3, radius, 0.25, _color(m, 0.6))


func _act_bomb(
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
		_move_to(m, _slot(m, 1.5), speed, delta)
		return
	var goal := runtime.enemies.position_of(t)
	if _move_to(m, goal, speed, delta) > float(arch.get("alcance", 0.9)):
		return
	var radius := float(arch.get("raio", 2.6)) * (1.0 + _v("area"))
	var attack := _damage(m, w, power)
	for i in runtime.enemies.indices_in_radius(m.pos, radius):
		if i < runtime.enemies.count:
			_hit(i, m, attack)
	if runtime.effects:
		runtime.effects.burst(m.pos, 0.3, radius, 0.4, _color(m, 0.8))
	_fall(k, false)


func _act_lantern(m: Dictionary, arch: Dictionary, speed: float, delta: float) -> void:
	var home := runtime.player.global_position
	var a := float(m.slot) + Time.get_ticks_msec() * 0.0015
	_move_to(m, home + Vector3(cos(a), 0.0, sin(a)) * 1.1, speed, delta)
	if m.cd > 0.0:
		return
	m.cd = float(arch.get("intervalo", 4.0))
	gain(float(arch.get("gera_fragmentos", 1.0)))
	runtime.player.heal(float(arch.get("cura", 2.0)))
	if runtime.effects:
		runtime.effects.burst(m.pos, 0.1, 0.8, 0.3, _color(m, 0.7))


func _act_ghoul(
	m: Dictionary, arch: Dictionary, w: Dictionary, t: int, power: float, speed: float, delta: float
) -> void:
	var hungry := float(m.hp) < float(m.max_hp) * 0.7 or t < 0
	if hungry:
		var best := -1
		var near := 6.0
		for c in corpses.size():
			var d: float = corpses[c].pos.distance_to(m.pos)
			if d < near:
				near = d
				best = c
		if best >= 0:
			if _move_to(m, corpses[best].pos, speed, delta) < 0.5:
				corpses.remove_at(best)
				m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.3)
				var cap := float(arch.get("crescimento_maximo", 1.0))
				m.grow = minf(cap, float(m.grow) + float(arch.get("crescimento", 0.04)))
				m.size = 1.0 + float(m.grow) * 0.4
			return
	_act_melee(m, arch, w, t, power, speed, delta)


func _tick_trail(m: Dictionary, delta: float) -> void:
	var trail := rule("rastro_venenoso")
	if trail.is_empty():
		return
	m.trail = float(m.trail) - delta
	if m.trail <= 0.0:
		m.trail = float(trail.get("intervalo", 3.0))
		for i in runtime.enemies.indices_in_radius(m.pos, 1.4):
			if i < runtime.enemies.count:
				var s := runtime.enemies.status.index_of("envenenado")
				runtime.enemies.status.apply(i, s, float(trail.get("dano", 6.0)))
		if runtime.effects:
			runtime.effects.warn_disc(m.pos, 1.4, 1.0, Color(0.5, 0.9, 0.3, 0.35))


# ---------------------------------------------------------------- dano sofrido e iscas


func _take_hits() -> void:
	var enemies := runtime.enemies
	var share := rule("guarda_compartilhada")
	var k := minions.size() - 1
	while k >= 0:
		var m := minions[k]
		k -= 1
		if _untouchable(m):
			continue
		var near := enemies.indices_in_radius(m.pos, 0.85)
		var total := 0.0
		var n := 0
		for i in near:
			if n >= MAX_ATTACKERS:
				break
			n += 1
			var kind := enemies.kind_of(i)
			var dps := float(EnemyTypes.info(kind).contact_dps) * MINION_CONTACT
			if EnemyTypes.base_of(kind) == EnemyTypes.CACADOR:
				dps *= 4.0  # caçadores de lacaios
			total += dps * enemies.damage_multiplier
		if total > 0.0:
			_hurt(k + 1, total * DAMAGE_TICK)
	if runtime.sheet == null:
		return
	if not share.is_empty() and count("guardiao_tumular") > 0:
		runtime.sheet.set_source("guarda_tumular", {"reducao_dano": float(share.get("reducao", 0.2))})
	else:
		runtime.sheet.clear_source("guarda_tumular")


## Passa ao EnemyManager onde ficam as iscas (guardiões) e os lacaios (para os caçadores).
func _share_points() -> void:
	var enemies := runtime.enemies
	var decoys := PackedVector3Array()
	var radii := PackedFloat32Array()
	for m in minions:
		var arch := MinionArmy.archetype(String(m.arch))
		if float(arch.get("atrair", 0.0)) > 0.0 and decoys.size() < 3:
			decoys.append(m.pos)
			radii.append(float(arch.atrair))
	enemies.decoys = decoys
	enemies.decoy_radii = radii
	var prey := PackedVector3Array()
	for m in minions:
		if not _untouchable(m):
			prey.append(m.pos)
	enemies.hunt_points = prey


func _color(m: Dictionary, alpha: float) -> Color:
	var color: Color = m.tint if m.tint.a > 0.0 else Color(MinionArmy.archetype(String(m.arch)).get("cor", "#ffffff"))
	var inherit := rule("elemento")
	if not inherit.is_empty():
		color = color.lerp(ContentDB.element_color(maxi(ContentDB.element_index(String(inherit.elemento)), 0)), 0.5)
	color.a = alpha
	return color


func color_of(m: Dictionary) -> Color:
	var c := _color(m, 1.0)
	if m.flash > 0.0:
		c = c.lerp(Color.WHITE, 0.7)
	if tide_left > 0.0:
		c = c.lerp(Color(0.6, 1.0, 0.8), 0.35)
	return c


## Resumo para os resultados e o painel de build.
func report() -> Dictionary:
	var out := stats.duplicate()
	out["vivos"] = minions.size()
	out["fragmentos_agora"] = souls
	return out


## Texto curto para o HUD: "Lacaios 6 · Almas 12/30".
func hud_text() -> String:
	if not active:
		return ""
	var text := "Lacaios %d · Almas %d/%d" % [minions.size(), floori(souls), int(_cfg("maximo", 30.0))]
	if tide_left > 0.0:
		text += " · Maré!"
	return text
