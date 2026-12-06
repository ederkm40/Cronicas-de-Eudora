extends "res://tests/suites/base.gd"
## Robustez técnica da 0.12-alpha: as otimizações não podem mudar nenhum resultado.
## - Música (MusicSynth): a mesma "impressão" de cada camada da 0.11, cache liberado no fim,
##   geração em passos curtos (inclusive volume e conversão) e a ordem e o orçamento de geração.
## - Estados elementais (EnemyStatus): a máscara de bits dá o mesmo que percorrer tudo.
## - Grade dos inimigos (EnemyGrid): mesma separação e mesmo "quem está aqui" que a conta direta.
## - EnemyManager dividido (EnemyBehaviors): os tipos continuam com o mesmo comportamento.
## - Cenários de estresse e tempos por sistema (SystemTimings).

const SCENARIOS := preload("res://scripts/benchmark/stress_scenarios.gd")
const LOADS := preload("res://scripts/benchmark/stress_loads.gd")
## RMS (passo de 14 amostras) de cada camada, medido na 0.11-alpha (antes da otimização).
const FINGERPRINT := {
	"trilha": [2717.6, 2778.7, 1913.8, 1697.0],
	"chefe": [3189.8, 2929.0, 2511.1],
	"evento": [6953.5],
	"vitoria": [6326.6],
	"derrota": [6563.7],
}
const TESTS := [
	"test_musica_igual_a_011",
	"test_cache_da_musica_liberado",
	"test_geracao_em_passos_curtos",
	"test_ordem_e_orcamento_da_geracao",
	"test_estados_mascara_igual_a_percorrer_tudo",
	"test_estados_consultas_iguais_a_regra",
	"test_grade_separacao_igual_a_conta_direta",
	"test_grade_espalhada_usa_dicionario",
	"test_acerto_por_ponto_igual_a_conta_direta",
	"test_comportamentos_separados",
	"test_catalogo_de_cenarios",
	"test_cargas_dos_cenarios",
	"test_tempos_por_sistema",
]


func _pieces() -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MusicDirector.DATA))
	return data.pecas


func _rms(wav: AudioStreamWAV) -> float:
	var bytes := wav.data
	var total := 0.0
	var n := 0
	for j in range(0, bytes.size() - 1, 28):
		var v := float(bytes.decode_s16(j))
		total += v * v
		n += 1
	return sqrt(total / maxf(n, 1.0))


func test_musica_igual_a_011() -> void:
	var pieces := _pieces()
	for id: String in FINGERPRINT:
		var synth := MusicSynth.new(id, pieces[id])
		while not synth.step(100000):
			pass
		var expected: Array = FINGERPRINT[id]
		_check(synth.layers.size() == expected.size(), "%s: mesmas camadas" % id)
		for i in mini(synth.layers.size(), expected.size()):
			var rms := _rms(synth.stream.get_sync_stream(i))
			var ref := float(expected[i])
			_check(
				absf(rms - ref) <= ref * 0.005,
				"%s/%s: RMS %.1f igual ao da 0.11 (%.1f)" % [id, synth.layers[i], rms, ref]
			)


func test_cache_da_musica_liberado() -> void:
	MusicSynth.clear_cache()
	_check(MusicSynth.cache_bytes() == 0, "cache vazio depois de limpar")
	var synth := MusicSynth.new("evento", _pieces().evento)
	while not synth.step(100000):
		pass
	_check(synth.is_done(), "peça pronta")
	_check(MusicSynth.cache_bytes() == 0, "as notas brutas são soltas quando a peça fica pronta")
	_check(synth._pcm.is_empty(), "o buffer de conversão também")
	# No meio da geração o cache existe (é ele que evita gerar a mesma nota duas vezes).
	var other := MusicSynth.new("trilha", _pieces().trilha)
	var peak := 0
	while not other.step(2000):
		peak = maxi(peak, MusicSynth.cache_bytes())
	_check(peak > 0, "durante a geração as notas ficam em cache (pico %d bytes)" % peak)
	_check(MusicSynth.cache_bytes() == 0, "e são soltas no fim")


## Com orçamento mínimo, cada passo faz um pedaço só: nenhuma etapa vira um passo enorme.
func test_geracao_em_passos_curtos() -> void:
	MusicSynth.clear_cache()
	var synth := MusicSynth.new("trilha", _pieces().trilha)
	var per_stage := {}
	var guard := 0
	while guard < 200000:
		guard += 1
		var stage := synth._stage
		per_stage[stage] = int(per_stage.get(stage, 0)) + 1
		if synth.step(1):
			break
	_check(synth.is_done(), "terminou em %d passos" % guard)
	var samples := synth.length * synth.layers.size()
	_check(int(per_stage.get("notas", 0)) > 10, "notas em vários passos")
	_check(
		int(per_stage.get("volume", 0)) >= synth.length / (MusicSynth.CHUNK * 3),
		"volume em vários passos (%d)" % int(per_stage.get("volume", 0))
	)
	_check(
		int(per_stage.get("converter", 0)) >= samples / MusicSynth.CONVERT_CHUNK,
		"conversão em vários passos (%d)" % int(per_stage.get("converter", 0))
	)


func test_ordem_e_orcamento_da_geracao() -> void:
	_check(
		MusicDirector.GENERATION_ORDER == ["trilha", "derrota", "vitoria", "evento", "chefe"],
		"a trilha primeiro, o chefe por último (é o que toca mais tarde)"
	)
	var pieces := _pieces()
	for id: String in pieces:
		_check(MusicDirector.GENERATION_ORDER.has(id), "%s está na ordem de geração" % id)
	var director := MusicDirector.new()
	director.render_budget_usec = 2500
	_check(director.current_budget_usec() == 2500, "sem espera: o orçamento normal")
	director._pending = &"chefe"
	_check(
		director.current_budget_usec() == director.pending_budget_usec,
		"peça esperada: orçamento maior (%d µs)" % director.pending_budget_usec
	)
	director.render_budget_usec = 9000
	_check(director.current_budget_usec() == 9000, "nunca menor que o normal")
	director.free()


## Uma sequência sorteada de golpes, ticks, limpezas e remoções em dois EnemyStatus: um usa
## a máscara (0.12), o outro percorre todos os estados (como na 0.11). Tudo tem de bater.
func test_estados_mascara_igual_a_percorrer_tudo() -> void:
	var fast := EnemyStatus.new()
	var slow := EnemyStatus.new()
	slow._full = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 1205
	for n in 12:
		fast.append()
		slow.append()
	var mismatches := 0
	for step in 3000:
		var count := fast._count
		var i := rng.randi() % count
		var roll := rng.randf()
		if roll < 0.45:
			var s := rng.randi() % fast.size
			var hit := rng.randf_range(1.0, 30.0)
			var can_freeze := rng.randf() < 0.5
			var a := fast.apply(i, s, hit, 1.0, can_freeze)
			var b := slow.apply(i, s, hit, 1.0, can_freeze)
			mismatches += int(a != b)
		elif roll < 0.85:
			var delta := rng.randf_range(0.01, 0.5)
			fast.last_heal = 0.0
			slow.last_heal = 0.0
			mismatches += int(fast.tick(i, delta) != slow.tick(i, delta))
			mismatches += int(fast.last_heal != slow.last_heal)
		elif roll < 0.92:
			var s := rng.randi() % fast.size
			fast.clear(i, s)
			slow.clear(i, s)
		elif roll < 0.96 and count > 4:
			fast.remove(i)
			slow.remove(i)
		else:
			fast.append()
			slow.append()
		for k in fast._count:
			mismatches += int(fast.speed_factor(k) != slow.speed_factor(k))
			mismatches += int(fast.damage_taken(k) != slow.damage_taken(k))
			mismatches += int(fast.armor_loss(k) != slow.armor_loss(k))
			mismatches += int(fast.contact_factor(k) != slow.contact_factor(k))
			mismatches += int(fast.jump_fraction(k) != slow.jump_fraction(k))
			mismatches += int(fast.active_count(k) != slow.active_count(k))
			for s in fast.size:
				var on := fast._stacks[k * fast.size + s] > 0
				mismatches += int(on != bool((fast._mask[k] >> s) & 1))
	_check(mismatches == 0, "3000 operações, nenhuma diferença (%d)" % mismatches)
	_check(fast._stacks == slow._stacks and fast._timer == slow._timer, "mesmos acúmulos")


## As consultas batem com a conta feita direto nas regras do JSON (como na 0.11).
func test_estados_consultas_iguais_a_regra() -> void:
	var st := EnemyStatus.new()
	st.append()
	st.append()
	_check(st.speed_factor(0) == 1.0 and st.damage_taken(0) == 1.0, "sem estado: neutro")
	_check(st.active_count(0) == 0 and st._mask[0] == 0, "sem estado: máscara vazia")
	for s in st.size:
		st.apply(1, s, 10.0, 1.0, false)
	var slow := 1.0
	var taken := 0.0
	var jump := 0.0
	for s in st.size:
		var stacks := st.stacks(1, s)
		if stacks > 0 and st.rules[s].has("lentidao"):
			slow -= float(st.rules[s].lentidao) * stacks
		if stacks > 0 and st.rules[s].has("dano_recebido"):
			taken += float(st.rules[s].dano_recebido) * stacks
		if stacks > 0 and st.rules[s].has("salto"):
			jump = maxf(jump, float(st.rules[s].salto))
	_check(st.speed_factor(1) == maxf(slow, 0.25), "lentidão igual à regra")
	_check(st.damage_taken(1) == 1.0 + taken, "dano recebido igual à regra")
	_check(st.jump_fraction(1) == jump, "salto igual à regra")
	_check(st.speed_factor(0) == 1.0, "o outro inimigo continua sem estado")
	st.remove(0)
	_check(st.active_count(0) > 0, "a remoção leva a máscara junto com o inimigo")


func _brute_separation(i: int, positions: PackedVector3Array, count: int, radius: float) -> Vector3:
	var push := Vector3.ZERO
	var pos := positions[i]
	for j in count:
		if j == i:
			continue
		var away := Vector3(pos.x - positions[j].x, 0.0, pos.z - positions[j].z)
		var d_sq := away.length_squared()
		if d_sq < radius * radius and d_sq > 0.0001:
			push += away / sqrt(d_sq) * (radius - sqrt(d_sq))
	return push


func test_grade_separacao_igual_a_conta_direta() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var positions := PackedVector3Array()
	for n in 300:
		positions.append(Vector3(rng.randf_range(-12, 12), 0.0, rng.randf_range(-12, 12)))
	var grid := EnemyGrid.new()
	grid.build(positions, positions.size())
	_check(grid._dense, "inimigos juntos: array denso")
	var worst := 0.0
	for i in positions.size():
		var a := grid.separation(i, positions[i], positions, positions.size(), 0.75)
		var b := _brute_separation(i, positions, positions.size(), 0.75)
		worst = maxf(worst, (a - b).length())
	_check(worst < 0.0001, "separação igual à conta com todos (diferença %.7f)" % worst)
	grid.build(positions, 0)
	_check(grid.sorted.is_empty(), "grade vazia sem inimigos")


func test_grade_espalhada_usa_dicionario() -> void:
	var positions := PackedVector3Array(
		[Vector3(0, 0, 0), Vector3(0.5, 0, 0.2), Vector3(900, 0, 900), Vector3(900.4, 0, 900)]
	)
	var grid := EnemyGrid.new()
	grid.build(positions, positions.size())
	_check(not grid._dense, "muito espalhados: dicionário (sem array gigante)")
	for i in positions.size():
		var a := grid.separation(i, positions[i], positions, positions.size(), 0.75)
		var b := _brute_separation(i, positions, positions.size(), 0.75)
		_check((a - b).length() < 0.0001, "separação certa no modo dicionário (%d)" % i)
	_check(grid.first(-5000, -5000) == -1, "célula fora do retângulo: vazia")


func test_acerto_por_ponto_igual_a_conta_direta() -> void:
	await _new_game()
	var enemies: EnemyManager = game.enemies
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var kinds := [EnemyTypes.COMUM, EnemyTypes.RESISTENTE, EnemyTypes.RAPIDO]
	for n in 120:
		var point := _ahead(4.0) + Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 6))
		_spawn_still(0.0, 50.0, kinds[n % kinds.size()])
		enemies.set_position_of(enemies.count - 1, point)
	enemies._grid.build(enemies._positions, enemies.count)
	var wrong := 0
	for n in 400:
		var p := _ahead(4.0) + Vector3(rng.randf_range(-7, 7), 0, rng.randf_range(-7, 7))
		var got := enemies.hit_at(p, 0.4)
		var touching := false
		for i in enemies.count:
			var reach := 0.4 + enemies.body_radius(i) - EnemyManager.BASE_BODY_RADIUS
			var q := enemies.position_of(i)
			if Vector2(q.x - p.x, q.z - p.z).length_squared() < reach * reach:
				touching = true
		if got != -1:
			var reach := 0.4 + enemies.body_radius(got) - EnemyManager.BASE_BODY_RADIUS
			var q := enemies.position_of(got)
			wrong += int(Vector2(q.x - p.x, q.z - p.z).length_squared() >= reach * reach)
		wrong += int(touching != (got != -1))
	_check(wrong == 0, "hit_at acha alguém sempre que alguém toca o ponto (%d erros)" % wrong)
	for i in enemies.count:
		var kind := enemies.kind_of(i)
		_check(
			enemies.body_radius(i) == float(EnemyTypes.info(kind).radius),
			"raio em cache igual ao do tipo"
		)
	await _close_game()


func test_comportamentos_separados() -> void:
	await _new_game()
	var enemies: EnemyManager = game.enemies
	_check(enemies._b is EnemyBehaviors and enemies._b.m == enemies, "comportamentos ligados")
	# Investida: perto do jogador, prepara (para) e depois avança.
	var charge_kind := -1
	for k in EnemyTypes.count():
		if EnemyTypes.base_of(k) == EnemyTypes.INVESTIDA:
			charge_kind = k
			break
	_check(charge_kind != -1, "existe um tipo de investida")
	var charger := _spawn_still(5.0, 999.0, charge_kind)
	var dir := Vector3(-1, 0, 0)
	var v := enemies._b.charge_velocity(charger, dir, 5.0, 0.016)
	_check(enemies.state_of(charger) == EnemyManager.ACTIVE, "a investida começa a preparar")
	_check(v == dir * enemies._speed[charger], "no quadro do aviso ainda anda")
	_check(enemies._b.charge_velocity(charger, dir, 5.0, 0.016) == Vector3.ZERO, "parada no aviso")
	# Volátil: acende o pavio perto e explode depois.
	var bomb := _spawn_still(1.0, 999.0, EnemyTypes.EXPLOSIVO)
	var id := enemies.id_of(bomb)
	enemies._b.exploder_tick(bomb, enemies.position_of(bomb), 1.0, 0.016)
	_check(enemies.state_of(bomb) == EnemyManager.ACTIVE, "pavio aceso")
	var exploded := enemies._b.exploder_tick(bomb, enemies.position_of(bomb), 1.0, 5.0)
	_check(exploded and _index_of_id(id) == -1, "explodiu e saiu da lista")
	# Tecelão: protege quem está perto, mas não o chefe nem outro tecelão.
	_clear_enemies()
	var weaver := _spawn_still(5.0, 999.0, EnemyTypes.TECELAO)
	var near := _spawn_still(6.0, 999.0)
	var far := _spawn_still(30.0, 999.0)
	enemies._b.update_weavers()
	_check(enemies._shielded[near] == 1 and enemies._shielded[far] == 0, "escudo só de perto")
	_check(enemies._shielded[weaver] == 0, "o tecelão não protege a si mesmo")
	await _close_game()


func test_catalogo_de_cenarios() -> void:
	var suite := SCENARIOS.suite()
	_check(suite.size() == 7, "7 cenários na suíte")
	for id in suite:
		var c: Dictionary = SCENARIOS.get_config(id)
		_check(c.id == id and c.has("nome") and c.has("descricao"), "%s tem nome e descrição" % id)
		for key: String in SCENARIOS.BASE:
			_check(c.has(key), "%s tem o campo %s" % [id, key])
		_check(int(c.horda) > 0 and int(c.janelas) > 0 and float(c.segundos) > 0, "%s mede" % id)
	var base: Dictionary = SCENARIOS.get_config("padrao")
	_check(
		base.horda == 240 and base.chefe and base.classe == "necromante" and base.janelas == 3,
		"o cenário da 0.11 (linha de base do CI) não mudou"
	)
	_check(SCENARIOS.get_config("nao_existe").id == "padrao", "desconhecido: usa o padrão")
	_check(SCENARIOS.get_config("recuperacao").recuperacao, "recuperação mede a volta")
	_check(not SCENARIOS.get_config("recuperacao").chefe, "recuperação sem chefe (tudo morre)")


func test_cargas_dos_cenarios() -> void:
	await _new_class_game("mago", "caldeira")
	var config: Dictionary = SCENARIOS.get_config("carga_elevada")
	config["baus_cada_s"] = 0.0  # a tela de baú pausaria o teste
	config["fenda_cada_s"] = 0.0
	config["musica_cada_s"] = 0.0
	for n in 40:
		game.enemies.spawn_at(_enemy_point(6.0 + n * 0.1), 500.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var loads: RefCounted = LOADS.new()
	loads.setup(game, config, rng)
	game.player.invulnerable = true
	for n in 60:
		loads.tick(1.0 / 60.0)
		await process_frame
	var applied: Dictionary = loads.applied
	_check(int(applied.projeteis_por_s) >= 3, "projéteis disparados (%d)" % applied.projeteis_por_s)
	_check(int(applied.explosoes_por_s) >= 5, "explosões (%d)" % applied.explosoes_por_s)
	_check(int(applied.reacoes_por_s) >= 9, "reações (%d)" % applied.reacoes_por_s)
	_check(game.hazards.count == 8, "8 poças mantidas (%d)" % game.hazards.count)
	_check(int(applied.sons_por_s) >= 7, "sons (%d)" % applied.sons_por_s)
	loads.active = false
	var before: int = applied.projeteis_por_s
	loads.tick(1.0)
	_check(applied.projeteis_por_s == before, "desligadas, as cargas param")
	await _close_game()


func test_tempos_por_sistema() -> void:
	SystemTimings.reset()
	SystemTimings.enabled = false
	_check(SystemTimings.begin() == 0, "desligado: não lê o relógio")
	SystemTimings.end(&"x", 0)
	_check(SystemTimings.take().is_empty(), "desligado: nada registrado")
	SystemTimings.enabled = true
	var clock := SystemTimings.begin()
	OS.delay_usec(300)
	SystemTimings.end(&"x", clock)
	SystemTimings.end(&"x", SystemTimings.begin())
	var taken := SystemTimings.take()
	_check(taken.has(&"x") and int(taken[&"x"]) >= 300, "soma o tempo do sistema")
	_check(SystemTimings.take().is_empty(), "take() zera")
	SystemTimings.enabled = false
	await _new_game()
	SystemTimings.enabled = true
	await _frames(3)
	var systems := SystemTimings.take()
	SystemTimings.enabled = false
	for name: StringName in [&"inimigos", &"partida", &"jogador", &"hud", &"camera"]:
		_check(systems.has(name), "a partida mede o sistema %s" % name)
	await _close_game()
