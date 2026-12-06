class_name RegionEvent
extends Node3D
## Evento próprio de uma região (0.7-alpha, "evento_regional" em res://data/biomas.json).
## Hoje só o Brejo Sombrio tem um: "Lírios do eco". De tempos em tempos brotam lírios em volta
## do jogador; coletar todos antes do tempo acabar dá um baú da região (com a relíquia da
## região). Enquanto os lírios estão abertos, bolhas de lodo estouram perto do jogador: cada
## uma é avisada no chão (disco) antes de estourar e fere quem estiver dentro.
## Risco e recompensa: ir atrás dos lírios (muitas vezes na lama, que já deixa lento) no meio
## das bolhas.
##
## Os lírios são desenhados por um único MultiMesh (no máximo `MAX_LILIES`), sem um nó por
## lírio. Pausável como o resto da partida. Também toca o som ambiente da região.
##
## 0.8-alpha: o mesmo evento serve a outras regiões só com dados. Chaves opcionais (os padrões
## são os do Brejo, que não mudou): "coleta" (nome, cor, brilho, forma, som), e em "bolhas":
## nome, cor, som, "lento" {fator, duracao} e "queimadura" {dps, duracao} em quem for atingido;
## "som_pontual" (som de fundo de tempos em tempos; "" = nenhum), "sucesso" e "falha".

signal started
signal finished(success: bool, where: Vector3)
signal lily_collected(count: int, total: int)

const MAX_LILIES := 8
const PICK_RADIUS := 1.3

var player: Player
var effects: GroundEffects
var sounds: SoundBank
var data := {}  ## "evento_regional" do bioma
var active := false
var collected := 0
var total := 0
var time_left := 0.0
var completed := 0  ## Eventos completados nesta partida.
var failed := 0
var bubbles_popped := 0
var bubble_hits := 0
var _next_start := 0.0
var _lilies := PackedVector3Array()
var _bubble_timer := 0.0
var _bubbles: Array[Dictionary] = []  ## {pos, time}
var _mesh: MultiMesh
var _rng := RandomNumberGenerator.new()
var _croak_timer := 4.0


## Liga o evento com os dados do bioma. Sem "evento_regional", fica parado.
func setup(region: Dictionary, seed_value: int) -> void:
	data = region
	_rng.seed = seed_value
	_next_start = float(data.get("inicio", 75.0))
	var multimesh := MultiMeshInstance3D.new()
	_mesh = MultiMesh.new()
	_mesh.transform_format = MultiMesh.TRANSFORM_3D
	var look: Dictionary = data.get("coleta", {})
	var prism := PrismMesh.new()
	prism.size = (
		Vector3(0.5, 1.3, 0.5) if look.get("forma", "") == "cristal" else Vector3(0.7, 0.9, 0.7)
	)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.html(String(look.get("cor", "#d9ffe6")))
	material.emission_enabled = true
	material.emission = Color.html(String(look.get("brilho", "#66ffbf")))
	material.emission_energy_multiplier = 1.4
	prism.material = material
	_mesh.mesh = prism
	_mesh.instance_count = MAX_LILIES
	_mesh.visible_instance_count = 0
	multimesh.multimesh = _mesh
	multimesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(multimesh)


func is_enabled() -> bool:
	return not data.is_empty()


func name_text() -> String:
	return String(data.get("nome", ""))


## Nome de cada item coletado ("Lírio", "Cristal"...).
func item_name() -> String:
	return String(data.get("coleta", {}).get("nome", "Lírio"))


## Frase do fim do evento (sucesso ou falha), dos dados ou a padrão.
func end_text(success: bool) -> String:
	if success:
		return String(data.get("sucesso", "%s completos!" % name_text()))
	return String(data.get("falha", "Os %s murcharam." % name_text()))


## Começa o evento agora (testes e o temporizador).
func start() -> void:
	if active or not is_enabled() or player == null:
		return
	active = true
	collected = 0
	total = clampi(int(data.get("quantidade", 4)), 1, MAX_LILIES)
	time_left = float(data.get("duracao", 25.0))
	_lilies.clear()
	var near: Array = data.get("distancia", [7.0, 13.0])
	for i in total:
		var angle := TAU * (float(i) + _rng.randf_range(-0.3, 0.3)) / total
		var dist := _rng.randf_range(float(near[0]), float(near[1]))
		_lilies.append(player.global_position + Vector3(cos(angle), 0.0, sin(angle)) * dist)
	_bubble_timer = 1.0
	_draw_lilies()
	started.emit()


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"mundo", clock)


func _tick(delta: float) -> void:
	if player == null or not is_enabled() or not player.alive:
		return
	_ambience(delta)
	if not active:
		_next_start -= delta
		if _next_start <= 0.0:
			_next_start = float(data.get("intervalo", 150.0))
			start()
		return
	time_left -= delta
	_pick_lilies()
	_update_bubbles(delta)
	if active and time_left <= 0.0:
		_finish(false)


func _pick_lilies() -> void:
	var p := player.global_position
	var i := _lilies.size() - 1
	while i >= 0:
		var flat := _lilies[i] - p
		flat.y = 0.0
		if flat.length() <= PICK_RADIUS:
			_lilies.remove_at(i)
			collected += 1
			lily_collected.emit(collected, total)
			if effects:
				effects.burst(p, 0.3, 1.6, 0.4, Color(0.6, 1.0, 0.8, 0.9))
			if sounds:
				sounds.play(StringName(data.get("coleta", {}).get("som", "lirio")))
		i -= 1
	_draw_lilies()
	if collected >= total:
		_finish(true)


func _update_bubbles(delta: float) -> void:
	var cfg: Dictionary = data.get("bolhas", {})
	_bubble_timer -= delta
	if _bubble_timer <= 0.0 and not cfg.is_empty():
		_bubble_timer = float(cfg.get("intervalo", 1.6))
		var spot := (
			player.global_position
			+ Vector3(_rng.randf_range(-5.0, 5.0), 0.0, _rng.randf_range(-5.0, 5.0))
		)
		var warn := float(cfg.get("atraso", 1.1))
		if effects:
			var tint := Color.html(String(cfg.get("cor", "#8cd94d")))
			tint.a = 0.6
			effects.warn_disc(spot, float(cfg.get("raio", 2.0)), warn, tint)
		_bubbles.append({"pos": spot, "time": warn})
	for k in range(_bubbles.size() - 1, -1, -1):
		_bubbles[k].time = float(_bubbles[k].time) - delta
		if float(_bubbles[k].time) <= 0.0:
			_pop(_bubbles[k].pos, cfg)
			_bubbles.remove_at(k)


func _pop(where: Vector3, cfg: Dictionary) -> void:
	bubbles_popped += 1
	var radius := float(cfg.get("raio", 2.0))
	if effects:
		var tint := Color.html(String(cfg.get("cor", "#80cc40")))
		tint.a = 0.9
		effects.burst(where, 0.4, radius, 0.35, tint)
	if sounds:
		sounds.play(StringName(cfg.get("som", "bolha")))
	var flat := player.global_position - where
	flat.y = 0.0
	if flat.length() <= radius:
		bubble_hits += 1
		var source := String(cfg.get("nome", "Bolha de lodo"))
		player.take_damage(float(cfg.get("dano", 10.0)), source)
		var slow: Dictionary = cfg.get("lento", {})
		if not slow.is_empty():
			player.apply_slow(float(slow.get("fator", 0.6)), float(slow.get("duracao", 1.5)))
		var burn: Dictionary = cfg.get("queimadura", {})
		if not burn.is_empty():
			player.apply_burn(float(burn.get("dps", 4.0)), float(burn.get("duracao", 3.0)), source)


func _finish(success: bool) -> void:
	active = false
	_lilies.clear()
	_bubbles.clear()
	_draw_lilies()
	if success:
		completed += 1
	else:
		failed += 1
	finished.emit(success, player.global_position)


## Para de vez (encontro final): some com os lírios e as bolhas, sem resultado.
func stop() -> void:
	active = false
	_lilies.clear()
	_bubbles.clear()
	_draw_lilies()
	set_process(false)


## Texto do HUD: "Lírios do eco: 2/4 · 14 s".
func hud_text() -> String:
	if not active:
		return ""
	return "%s: %d/%d · %d s" % [name_text(), collected, total, ceili(maxf(time_left, 0.0))]


func progress() -> float:
	return float(collected) / maxf(1.0, float(total)) if active else -1.0


func lily_positions() -> PackedVector3Array:
	return _lilies


func _draw_lilies() -> void:
	if _mesh == null:
		return
	_mesh.visible_instance_count = _lilies.size()
	for i in _lilies.size():
		var bob := Transform3D(Basis.IDENTITY, _lilies[i] + Vector3(0, 0.6, 0))
		_mesh.set_instance_transform(i, bob)


## Som pontual de fundo: coaxar no Brejo (o som contínuo fica no SoundBank).
func _ambience(delta: float) -> void:
	var sound := String(data.get("som_pontual", "sapo"))
	if sounds == null or sound == "":
		return
	_croak_timer -= delta
	if _croak_timer <= 0.0:
		_croak_timer = _rng.randf_range(3.5, 8.0)
		sounds.play(StringName(sound), _rng.randf_range(0.8, 1.2))
