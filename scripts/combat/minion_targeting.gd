class_name MinionTargeting
extends RefCounted
## Escolha de alvos dos lacaios, dano que eles sofrem dos inimigos e as iscas e presas que o
## exército passa ao EnemyManager (0.12: saiu de MinionArmy, que passava de 950 linhas).
## O código é o mesmo da 0.11, só mudou de arquivo; o estado dos lacaios continua em
## MinionArmy (`army`).

var army: MinionArmy
var _guarding := false  ## A Guarda tumular está valendo (só mexe na ficha quando muda).


func _init(owner: MinionArmy) -> void:
	army = owner


func valid_target(m: Dictionary) -> int:
	var t := int(m.target)
	var enemies := army.runtime.enemies
	if t < 0 or t >= enemies.count or enemies.id_of(t) != int(m.tid):
		m.target = -1
		return -1
	return t


func retarget(m: Dictionary, arch: Dictionary) -> void:
	var enemies := army.runtime.enemies
	var home := army.runtime.player.global_position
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
			pick = densest(home)
		_:
			pick = enemies.nearest(m.pos, 9.0)
	if pick >= 0 and enemies.position_of(pick).distance_to(home) > MinionArmy.LEASH:
		pick = -1
	m.target = pick
	m.tid = enemies.id_of(pick) if pick >= 0 else -1


## O inimigo com mais vizinhos (amostra de até 10 perto do jogador).
func densest(home: Vector3) -> int:
	var enemies := army.runtime.enemies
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


func take_hits() -> void:
	var enemies := army.runtime.enemies
	var share := army.rule("guarda_compartilhada")
	var k := army.minions.size() - 1
	while k >= 0:
		var m := army.minions[k]
		k -= 1
		if army._untouchable(m):
			continue
		var near := enemies.indices_in_radius(m.pos, 0.85)
		var total := 0.0
		var n := 0
		for i in near:
			if n >= MinionArmy.MAX_ATTACKERS:
				break
			n += 1
			var kind := enemies.kind_of(i)
			var dps := float(EnemyTypes.info(kind).contact_dps) * MinionArmy.MINION_CONTACT
			if EnemyTypes.base_of(kind) == EnemyTypes.CACADOR:
				dps *= 4.0  # caçadores de lacaios
			total += dps * enemies.damage_multiplier
		if total > 0.0:
			army._hurt(k + 1, total * MinionArmy.DAMAGE_TICK)
	var guarding := not share.is_empty() and army.count("guardiao_tumular") > 0
	if army.runtime.sheet == null or guarding == _guarding:
		return
	_guarding = guarding  # só mexe na ficha quando muda (a ficha recalcula todas as armas)
	if guarding:
		army.runtime.sheet.set_source(
			"guarda_tumular", {"reducao_dano": float(share.get("reducao", 0.2))}
		)
	else:
		army.runtime.sheet.clear_source("guarda_tumular")


## Passa ao EnemyManager onde ficam as iscas (guardiões) e os lacaios (para os caçadores).
func share_points() -> void:
	var enemies := army.runtime.enemies
	var decoys := PackedVector3Array()
	var radii := PackedFloat32Array()
	for m in army.minions:
		var arch := army._arch(m)
		if float(arch.get("atrair", 0.0)) > 0.0 and decoys.size() < 3:
			decoys.append(m.pos)
			radii.append(float(arch.atrair))
	enemies.decoys = decoys
	enemies.decoy_radii = radii
	var prey := PackedVector3Array()
	for m in army.minions:
		if not army._untouchable(m):
			prey.append(m.pos)
	enemies.hunt_points = prey
