class_name BossController
extends Node3D
## Sentinela do Eco: o chefe do encontro final (aos 10 minutos).
##
## O corpo do chefe vive no EnemyManager (assim todas as armas o acertam do mesmo jeito);
## este nó só decide o que ele faz, com uma máquina de estados simples:
##
##   PERSEGUIR -> (investida | erupção | rajada, em rodízio) -> RECUPERAR -> PERSEGUIR
##
## Todo ataque perigoso tem aviso antes: faixa no chão (investida), círculos no chão (erupção)
## ou o chefe brilhando (rajada). Com metade da vida, entra na fase 2: avisos mais curtos,
## mais erupções, rajada dupla e um grupo de reforços.
##
## 0.8-alpha: as fases vêm de "fases" em res://data/chefes.json (`phases`): "limite" (fração da
## vida), "tempo" (multiplicador de avisos e pausas), e numa 3ª fase "ataque" (um ataque novo
## que entra no rodízio) e "reforcos". Os chefes regionais têm 3 fases; a Sentinela continua
## com 2 e com os mesmos números. O ataque novo é a Onda de choque: o chefe brilha, e um anel
## sai dele e se espalha pelo chão; quem estiver na borda quando ela passa leva dano (dá
## para atravessar com a esquiva, que deixa invulnerável).
##
## 0.9-alpha: Ritual (Necrópole). O chefe para e canaliza por alguns segundos, vulnerável (+50%
## de dano), chamando servos e drenando os lacaios do jogador por perto. Se levar dano suficiente
## (`ritual_break` da vida máxima) durante o canal, o ritual quebra e ele fica atordoado. Se
## terminar, cura um pouco e solta uma explosão avisada em volta. Pune exército parado e recompensa
## quem concentra dano na hora certa.
signal phase_changed(phase: int)
signal vulnerability_changed(vulnerable: bool)
signal attack_warned  ## Um ataque perigoso começou a ser avisado (som de alerta).

enum State {
	INATIVO,
	PERSEGUIR,
	PREPARAR_INVESTIDA,
	INVESTIDA,
	PREPARAR_ERUPCAO,
	PREPARAR_RAJADA,
	RECUPERAR,
	ATORDOADO,
	PREPARAR_PRISAO,
	PREPARAR_ONDA,
	ONDA,
	RITUAL,
}

const ATTACK_IDS := {
	"investida": State.PREPARAR_INVESTIDA,
	"erupcao": State.PREPARAR_ERUPCAO,
	"rajada": State.PREPARAR_RAJADA,
	"prisao": State.PREPARAR_PRISAO,
	"onda": State.PREPARAR_ONDA,
	"ritual": State.RITUAL,
}
const ATTACKS := [
	State.PREPARAR_INVESTIDA,
	State.PREPARAR_ERUPCAO,
	State.PREPARAR_RAJADA,
	State.PREPARAR_PRISAO,
]
const DANGER := Color(1.0, 0.2, 0.25, 0.45)

@export var max_hp := 3800.0
@export var chase_speed := 2.4
@export var chase_time := 2.2  ## Segundos perseguindo entre um ataque e outro.
@export var charge_windup := 1.0
@export var charge_speed := 16.0
@export var charge_length := 9.0
@export var charge_width := 1.8
@export var charge_damage := 28.0
@export var eruption_windup := 1.1
@export var eruption_radius := 2.0
@export var eruption_damage := 30.0
@export var volley_windup := 0.7
@export var volley_count := 14
@export var volley_speed := 6.0
@export var volley_damage := 12.0
@export var recover_time := 1.4  ## Janela em que o chefe fica parado entre ataques.
@export var stun_time := 2.0  ## Depois da investida: atordoado e recebendo +50% de dano.
@export var prison_windup := 1.3
@export var prison_radius := 3.6  ## Distância dos círculos ao jogador.
@export var prison_cells := 10  ## Círculos do anel (2 vizinhos ficam de fora: a saída).
@export var prison_cell_radius := 1.25
@export var prison_damage := 26.0
@export var phase_two_ratio := 0.5
@export var reinforcements := 6
@export_group("Onda de choque (3ª fase)")
@export var wave_windup := 1.2
@export var wave_speed := 7.0  ## Metros por segundo (mais rápido que o jogador a pé).
@export var wave_max_radius := 12.0
@export var wave_width := 1.2  ## Espessura da borda que fere.
@export var wave_damage := 24.0
@export_group("Ritual (Necrópole, 0.9-alpha)")
@export var ritual_time := 3.5
@export var ritual_break := 0.08  ## Fração da vida máxima que quebra o ritual.
@export var ritual_heal := 0.05
@export var ritual_radius := 4.5
@export var ritual_damage := 30.0
@export var ritual_servants := 3
@export var ritual_drain := 18.0  ## Dano por segundo nos lacaios a até 7 m.

## Ordem dos ataques (as variantes de chefe por bioma trocam; ver res://data/chefes.json).
var attack_order: Array = ATTACKS.duplicate()
var enemies: EnemyManager
var player: Player
var effects: GroundEffects
var projectiles: EnemyProjectiles
var state := State.INATIVO
var phase := 1
var attack_counts := {}  ## Nome do ataque -> vezes que foi usado (testes e telemetria).
var phases: Array = []  ## "fases" do chefe (vazio = as 2 fases originais).
var wave_hits := 0  ## Vezes que a Onda de choque acertou o jogador (testes).
var minions: MinionArmy  ## Lacaios do jogador (o Ritual os drena). Pode ser nulo.
## Halo no chão sob o chefe (0.10-alpha): distingue o chefe no meio da horda, mesmo quando
## ele tem a mesma forma dos inimigos do bioma. Pulsa devagar; não pulsa com efeitos reduzidos.
var halo: MeshInstance3D
var reduced_motion := false

var _time := 0.0
var _cycle := 0
var _charge_direction := Vector3.ZERO
var _charge_travelled := 0.0
var _charge_hit := false
var _eruptions := PackedVector3Array()
var _telegraphs: Array[int] = []
var _second_ring := -1.0  ## Tempo até a segunda rajada da fase 2 (-1 = nenhuma).
var _last_player_pos := Vector3.ZERO
var _crown: MeshInstance3D
var _wave_center := Vector3.ZERO
var _wave_radius := 0.0
var _wave_hit := false
var _ritual_hp := 0.0


func _ready() -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 0.75
	ring.outer_radius = 0.95
	ring.rings = 24
	ring.ring_segments = 6
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.55, 0.9)
	ring.material = material
	_crown = MeshInstance3D.new()
	_crown.mesh = ring
	_crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_crown.visible = false
	add_child(_crown)
	var disc := TorusMesh.new()
	disc.inner_radius = 1.35
	disc.outer_radius = 1.6
	disc.rings = 32
	disc.ring_segments = 4
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(1.0, 0.55, 0.9, 0.55)
	disc.material = glow
	halo = MeshInstance3D.new()
	halo.mesh = disc
	halo.scale = Vector3(1.0, 0.08, 1.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.visible = false
	add_child(halo)


## Cria o chefe em `at` e começa o combate. Retorna o índice dele no EnemyManager.
func spawn(at: Vector3) -> int:
	var index := enemies.spawn_at(at, max_hp, EnemyTypes.CHEFE)
	phase = 1
	_cycle = 0
	_enter(State.PERSEGUIR)
	_crown.visible = true
	halo.visible = true
	_last_player_pos = player.global_position
	if effects:
		effects.burst(at, 0.5, 4.0, 0.8, Color(1.0, 0.4, 0.85, 0.9))
	return index


func is_active() -> bool:
	return state != State.INATIVO


func state_name() -> String:
	return State.keys()[state]


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"chefe", clock)


func _tick(delta: float) -> void:
	if state == State.INATIVO:
		return
	var index := enemies.boss_index()
	if index == -1:
		stop()
		return
	if player == null or not player.alive:
		return
	var pos := enemies.position_of(index)
	var target := player.global_position
	var player_velocity := (target - _last_player_pos) / maxf(delta, 0.0001)
	_last_player_pos = target
	_crown.global_position = Vector3(pos.x, 2.9, pos.z)
	_crown.rotate_y(delta * (2.0 if phase == 1 else 2.0 + 2.0 * float(phase - 1)))
	var pulse := 1.0 if reduced_motion else 1.0 + 0.06 * sin(_time * 3.0)
	halo.global_position = Vector3(pos.x, 0.05, pos.z)
	halo.scale = Vector3(pulse, 0.08, pulse)
	var ratio := enemies.hp_of(index) / maxf(enemies.max_hp_of(index), 1.0)
	if phase == 1 and ratio <= _phase_limit(2, phase_two_ratio):
		_enter_phase_two(pos)
	elif phase == 2 and phases.size() >= 3 and ratio <= _phase_limit(3, 0.0):
		_enter_phase_three(pos)
	if _second_ring >= 0.0:
		_second_ring -= delta
		if _second_ring < 0.0:
			_fire_ring(enemies.position_of(index), PI / float(volley_count))
	_time += delta
	var to_player := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
	match state:
		State.PERSEGUIR:
			if to_player.length() > 1.2:
				_move(index, pos, to_player.normalized() * chase_speed * delta)
			if _time >= chase_time * _speed_up():
				_enter(attack_order[_cycle % attack_order.size()])
				_cycle += 1
		State.PREPARAR_INVESTIDA:
			_tint(Color(1.0, 0.3, 0.3), _time / _windup(charge_windup))
			if _time >= _windup(charge_windup):
				_enter(State.INVESTIDA)
		State.INVESTIDA:
			_update_charge(index, pos, delta)
		State.PREPARAR_ERUPCAO:
			_tint(Color(1.0, 0.55, 0.2), _time / _windup(eruption_windup))
			if _time >= _windup(eruption_windup):
				_erupt()
				_enter(State.RECUPERAR)
		State.PREPARAR_RAJADA:
			_tint(Color(0.9, 0.5, 1.0), _time / _windup(volley_windup))
			if _time >= _windup(volley_windup):
				_fire_ring(pos, 0.0)
				if phase >= 2:
					_second_ring = 0.35
				_count_attack("rajada")
				_enter(State.RECUPERAR)
		State.RECUPERAR:
			_tint(Color.WHITE, 0.0)
			if _time >= recover_time * _speed_up():
				_enter(State.PERSEGUIR)
		State.ATORDOADO:
			_tint(Color.WHITE, 0.0)
			if _time >= stun_time:
				_set_vulnerable(false)
				_enter(State.PERSEGUIR)
		State.PREPARAR_PRISAO:
			_tint(Color(0.4, 1.0, 0.9), _time / _windup(prison_windup))
			if _time >= _windup(prison_windup):
				_close_prison()
				_enter(State.RECUPERAR)
		State.PREPARAR_ONDA:
			_tint(Color(1.0, 0.95, 0.5), _time / _windup(wave_windup))
			if _time >= _windup(wave_windup):
				_enter(State.ONDA)
		State.ONDA:
			_update_wave(delta)
		State.RITUAL:
			_update_ritual(index, pos, delta)
	if state == State.PREPARAR_ERUPCAO and _eruptions.is_empty():
		_plan_eruptions(target, player_velocity)
	if state == State.PREPARAR_PRISAO and _eruptions.is_empty():
		_plan_prison(target)


func _enter(next: State) -> void:
	state = next
	_time = 0.0
	if ATTACKS.has(next):
		attack_warned.emit()
	if effects:
		var active := _telegraphs.filter(func(id: int) -> bool: return effects.is_active(id))
		_telegraphs.assign(active)
	var index := enemies.boss_index()
	if index == -1:
		return
	var pos := enemies.position_of(index)
	match next:
		State.PREPARAR_INVESTIDA:
			var to_player := player.global_position - pos
			to_player.y = 0.0
			_charge_direction = Vector3.FORWARD
			if to_player.length() > 0.1:
				_charge_direction = to_player.normalized()
			if effects:
				_telegraphs.append(
					effects.warn_strip(
						pos,
						_charge_direction,
						charge_length + 1.0,
						charge_width,
						_windup(charge_windup),
						DANGER
					)
				)
		State.INVESTIDA:
			_charge_travelled = 0.0
			_charge_hit = false
			_count_attack("investida")
		State.PREPARAR_ERUPCAO, State.PREPARAR_PRISAO:
			_eruptions.clear()
		State.PREPARAR_ONDA:
			if effects:
				_telegraphs.append(
					effects.warn_disc(pos, 2.5, _windup(wave_windup), Color(1.0, 0.9, 0.3, 0.5))
				)
		State.RITUAL:
			attack_warned.emit()
			_ritual_hp = enemies.hp_of(index)
			_set_vulnerable(true)
			_count_attack("ritual")
			if effects:
				_telegraphs.append(
					effects.warn_disc(pos, ritual_radius, ritual_time, Color(0.5, 1.0, 0.7, 0.4))
				)
			for k in ritual_servants:
				var angle := TAU * float(k) / maxf(1.0, float(ritual_servants))
				var kind := EnemyTypes.COMUM
				var hp := enemies.base_hp * enemies.time_hp_multiplier()
				enemies.spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 2.5, hp, kind)
		State.ONDA:
			_wave_center = pos
			_wave_radius = 0.5
			_wave_hit = false
			_count_attack("onda")
			if effects:
				var travel := (wave_max_radius - _wave_radius) / wave_speed
				effects.burst(
					pos, _wave_radius, wave_max_radius, travel, Color(1.0, 0.85, 0.3, 0.95)
				)


func _update_charge(index: int, pos: Vector3, delta: float) -> void:
	var step := minf(charge_speed * delta, charge_length - _charge_travelled)
	_move(index, pos, _charge_direction * step)
	_charge_travelled += step
	var now := enemies.position_of(index)
	var reach := enemies.body_radius(index) + 0.5
	var p := player.global_position
	if not _charge_hit and Vector2(p.x - now.x, p.z - now.z).length() < reach:
		if not player.is_invulnerable():
			_charge_hit = true
			player.take_damage(charge_damage, EnemyTypes.display_name(EnemyTypes.CHEFE))
	if _charge_travelled >= charge_length - 0.001:
		# A investida termina com o chefe atordoado: a janela para contra-atacar.
		_set_vulnerable(true)
		_enter(State.ATORDOADO)


## Erupções: uma onde o jogador está, uma onde ele vai estar e outras ao redor.
func _plan_eruptions(target: Vector3, player_velocity: Vector3) -> void:
	_eruptions.append(target)
	var ahead := player_velocity
	ahead.y = 0.0
	if ahead.length() > 0.5:
		_eruptions.append(target + ahead.normalized() * 2.6)
	var extra := 2 if phase == 1 else 4
	for k in extra:
		var angle := TAU * float(k) / float(extra) + randf() * 0.6
		_eruptions.append(target + Vector3(cos(angle), 0.0, sin(angle)) * 3.4)
	if effects:
		for point in _eruptions:
			_telegraphs.append(
				effects.warn_disc(point, eruption_radius, _windup(eruption_windup), DANGER)
			)


## Prisão de ecos: um anel de círculos em volta do jogador, com uma saída de dois círculos.
func _plan_prison(target: Vector3) -> void:
	var gap := randi() % prison_cells
	for k in prison_cells:
		if k == gap or k == (gap + 1) % prison_cells:
			continue
		var angle := TAU * float(k) / float(prison_cells)
		_eruptions.append(target + Vector3(cos(angle), 0.0, sin(angle)) * prison_radius)
	if effects:
		for point in _eruptions:
			var warn := Color(0.3, 1.0, 0.85, 0.45)
			_telegraphs.append(
				effects.warn_disc(point, prison_cell_radius, _windup(prison_windup), warn)
			)


func _close_prison() -> void:
	_count_attack("prisão")
	var p := player.global_position
	var hit := false
	for point in _eruptions:
		if effects:
			effects.burst(point, 0.3, prison_cell_radius, 0.3, Color(0.4, 1.0, 0.9, 0.9))
		if not hit and Vector2(p.x - point.x, p.z - point.z).length() <= prison_cell_radius:
			hit = true
	if hit:
		player.take_damage(prison_damage, EnemyTypes.display_name(EnemyTypes.CHEFE))
	_eruptions.clear()


func _set_vulnerable(value: bool) -> void:
	if enemies.boss_vulnerable == value:
		return
	enemies.boss_vulnerable = value
	vulnerability_changed.emit(value)


func _erupt() -> void:
	_count_attack("erupção")
	var p := player.global_position
	var hit := false
	for point in _eruptions:
		if effects:
			effects.burst(point, 0.3, eruption_radius, 0.3, Color(1.0, 0.55, 0.2, 0.9))
		if not hit and Vector2(p.x - point.x, p.z - point.z).length() <= eruption_radius:
			hit = true
	if hit:
		player.take_damage(eruption_damage, EnemyTypes.display_name(EnemyTypes.CHEFE))
	_eruptions.clear()


func _fire_ring(center: Vector3, offset: float) -> void:
	if projectiles == null:
		return
	for k in volley_count:
		var angle := offset + TAU * float(k) / float(volley_count)
		projectiles.fire(
			center,
			Vector3(cos(angle), 0.0, sin(angle)),
			volley_speed,
			volley_damage,
			4.0,
			EnemyTypes.CHEFE
		)


func _enter_phase_two(pos: Vector3) -> void:
	phase = 2
	phase_changed.emit(2)
	if effects:
		effects.burst(pos, 0.5, 5.0, 0.7, Color(1.0, 0.3, 0.6, 0.9))
	for k in reinforcements:
		var angle := TAU * float(k) / float(reinforcements)
		# Um Tecelão vem junto e protege o chefe: vale a pena derrubá-lo primeiro.
		var kind := EnemyTypes.EXPLOSIVO if k % 2 == 0 else EnemyTypes.RAPIDO
		if k == 0:
			kind = EnemyTypes.TECELAO
		var hp := enemies.base_hp * float(EnemyTypes.info(kind).hp) * enemies.time_hp_multiplier()
		enemies.spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 3.0, hp, kind)


## A borda da onda anda `wave_speed` m/s; fere uma vez quem estiver nela (sem esquiva).
func _update_wave(delta: float) -> void:
	_wave_radius += wave_speed * delta
	var p := player.global_position
	var dist := Vector2(p.x - _wave_center.x, p.z - _wave_center.z).length()
	if not _wave_hit and absf(dist - _wave_radius) <= wave_width * 0.5:
		_wave_hit = true
		if not player.is_invulnerable():
			wave_hits += 1
		player.take_damage(wave_damage, EnemyTypes.display_name(EnemyTypes.CHEFE))
	if _wave_radius >= wave_max_radius:
		_enter(State.RECUPERAR)


## Canal do Ritual: drena lacaios; quebra com dano suficiente; senão cura e explode.
func _update_ritual(index: int, pos: Vector3, delta: float) -> void:
	_tint(Color(0.5, 1.0, 0.7), 0.4 + 0.4 * sin(_time * 10.0))
	if minions:
		minions.damage_area(pos, 7.0, ritual_drain * delta)
	if _ritual_hp - enemies.hp_of(index) >= enemies.max_hp_of(index) * ritual_break:
		_count_attack("ritual_quebrado")
		if effects:
			effects.burst(pos, 0.4, 3.0, 0.4, Color(1.0, 1.0, 1.0, 0.8))
			for id in _telegraphs:
				effects.cancel(id)
		_telegraphs.clear()
		_enter(State.ATORDOADO)  # continua vulnerável durante o atordoamento
		return
	if _time < _windup(ritual_time):
		return
	_set_vulnerable(false)
	var heal := enemies.max_hp_of(index) * ritual_heal
	enemies.heal(index, heal)
	if effects:
		effects.burst(pos, 0.5, ritual_radius, 0.35, Color(0.5, 1.0, 0.7, 0.9))
	var p := player.global_position
	if Vector2(p.x - pos.x, p.z - pos.z).length() <= ritual_radius:
		player.take_damage(ritual_damage, EnemyTypes.display_name(EnemyTypes.CHEFE))
	_enter(State.RECUPERAR)


## Fração da vida em que a fase `n` começa ("limite" nos dados, ou o padrão).
func _phase_limit(n: int, fallback: float) -> float:
	if phases.size() >= n:
		return float(phases[n - 1].get("limite", fallback))
	return fallback


## 3ª fase (só chefes com 3 fases nos dados): avisos ainda mais curtos, o ataque novo entra
## no rodízio e chega um grupo de reforços.
func _enter_phase_three(pos: Vector3) -> void:
	phase = 3
	var data: Dictionary = phases[2]
	var attack := String(data.get("ataque", ""))
	if ATTACK_IDS.has(attack):
		attack_order.append(ATTACK_IDS[attack])
		_cycle = attack_order.size() - 1  # o ataque novo vem logo
	phase_changed.emit(3)
	if effects:
		effects.burst(pos, 0.5, 6.0, 0.8, Color(1.0, 0.85, 0.3, 0.95))
	var count := int(data.get("reforcos", 0))
	for k in count:
		var angle := TAU * float(k) / maxf(1.0, float(count))
		var kind := EnemyTypes.EXPLOSIVO if k % 2 == 0 else EnemyTypes.RAPIDO
		var hp := enemies.base_hp * float(EnemyTypes.info(kind).hp) * enemies.time_hp_multiplier()
		enemies.spawn_at(pos + Vector3(cos(angle), 0.0, sin(angle)) * 3.5, hp, kind)


func _move(index: int, pos: Vector3, step: Vector3) -> void:
	enemies.set_position_of(index, pos + step)


func _tint(color: Color, strength: float) -> void:
	enemies.boss_tint = Color(color.r, color.g, color.b, clampf(strength, 0.0, 1.0) * 0.8)


## Na fase 2 os avisos e as pausas ficam 25% mais curtos (ou o "tempo" da fase nos dados).
func _windup(seconds: float) -> float:
	return seconds * _speed_up()


func _speed_up() -> float:
	if phase == 1:
		return 1.0
	if phases.size() >= phase:
		return float(phases[phase - 1].get("tempo", 0.75))
	return 0.75


func _count_attack(attack: String) -> void:
	attack_counts[attack] = attack_counts.get(attack, 0) + 1


## Encerra o comportamento do chefe (morte ou fim da partida).
func stop() -> void:
	state = State.INATIVO
	_set_vulnerable(false)
	_crown.visible = false
	halo.visible = false
	enemies.boss_tint = Color(0, 0, 0, 0)
	_second_ring = -1.0
	if effects:
		for id in _telegraphs:
			effects.cancel(id)
	_telegraphs.clear()
