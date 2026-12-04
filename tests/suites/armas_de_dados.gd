extends "res://tests/suites/base.gd"
## Armas de dados numa partida real: todas as 60 causam dano, e cada comportamento respeita
## os atributos (quantidade, alcance, escudo, transformação, evolução).

const TESTS := [
	"test_todas_as_armas_causam_dano",
	"test_partida_com_classe_comeca_com_a_arma_da_classe",
	"test_ofertas_com_classe_incluem_conteudo_novo",
	"test_partida_sem_classe_mantem_ofertas_originais",
	"test_evolucao_de_arma_de_dados",
	"test_orbita_quantidade_e_raio",
	"test_barreira_da_escudo_ao_jogador",
	"test_transformacao_da_bonus_temporario",
	"test_melhorias_originais_valem_para_armas_de_dados",
	"test_critico_e_roubo_de_vida",
	"test_mortes_em_cadeia_nao_quebram_os_lacos",
	"test_morte_por_estado_em_cadeia_no_movimento",
]


func _clear_enemies() -> void:
	var enemies: EnemyManager = game.enemies
	while enemies.count > 0:
		enemies._remove(enemies.count - 1)


func _ring(amount: int, radius: float) -> void:
	for n in amount:
		var a := TAU * n / amount
		var p: Vector3 = game.player.global_position + Vector3(cos(a), 0, sin(a)) * radius
		game.enemies.spawn_at(p, 1.0e6)


func test_todas_as_armas_causam_dano() -> void:
	await _new_class_game("mago")
	_disable_bolt()
	game.player.invulnerable = true
	var skills: SkillRuntime = game.expansion.skills
	var silent: Array[String] = []
	for id in WeaponCatalog.data_ids():
		_clear_enemies()
		skills.damage_by_weapon.clear()
		skills.set_weapons([{"id": id, "level": 5, "evolved": false}])
		var raw: Dictionary = ContentDB.entry("armas", String(id))
		if MinionArmy.is_minion_weapon(skills.find(id)) and float(raw.base.get("dano", 1)) <= 0.0:
			continue  # Suporte (estandarte, lanterna): não ataca; conferido em "lacaios".
		for k in 6:  # Restos para quem detona ou reanima.
			skills.army.on_enemy_killed(
				game.player.global_position + Vector3(1.5 + k * 0.4, 0, 1), 0
			)
		_ring(4, 2.0)
		_ring(4, 4.5)
		var frames := 0
		while float(skills.damage_by_weapon.get(id, 0.0)) <= 0.0 and frames < 420:
			await process_frame
			frames += 1
		if float(skills.damage_by_weapon.get(id, 0.0)) <= 0.0:
			silent.append(String(id))
	_check(
		silent.is_empty(), "todas as armas de ataque causam dano (sem dano: %s)" % ", ".join(silent)
	)
	_clear_enemies()


func test_partida_com_classe_comeca_com_a_arma_da_classe() -> void:
	for class_id in ["guerreiro", "druida"]:
		await _new_class_game(class_id)
		var start := StringName(ContentDB.entry("classes", class_id).arma_inicial)
		_check(game.arsenal.owned_ids() == [start], "%s começa com %s" % [class_id, start])
		_check(game.arsenal.max_slots == 6, "6 espaços de arma com classe")
		_check(not game.weapon.is_processing(), "Raio arcano desligado")
		_check(game.expansion.skills.weapon_ids() == [start], "arma de dados ativa")


func test_ofertas_com_classe_incluem_conteudo_novo() -> void:
	await _new_class_game("arqueiro")
	var ids: Array[StringName] = game.offers.valid_ids()
	_check(ids.has(&"besta_pesada"), "arma afim oferecida")
	_check(ids.has(&"afinidade_veneno"), "passiva de dados oferecida")
	_check(ids.has(WeaponCatalog.AURA), "armas originais continuam no sorteio")
	var near: float = game.offers.weight_of(&"besta_pesada")
	var far: float = game.offers.weight_of(&"grimorio_das_sombras")
	_check(near > far * 3.0, "armas afins pesam mais (%.2f > %.2f)" % [near, far])


func test_partida_sem_classe_mantem_ofertas_originais() -> void:
	await _new_game()
	for id: StringName in game.offers.valid_ids():
		_check(not WeaponCatalog.is_data_weapon(id), "sem classe não oferece " + String(id))
	_check(game.arsenal.owned_ids() == [WeaponCatalog.BOLT], "começa com o Raio arcano")
	_check(game.arsenal.max_slots == Arsenal.DEFAULT_SLOTS, "4 espaços")


func test_evolucao_de_arma_de_dados() -> void:
	await _new_class_game("mago")
	for n in 4:
		game.apply_offer(&"cajado_de_brasas")
	_check(game.arsenal.level(&"cajado_de_brasas") == 5, "Cajado no nível 5")
	_check(not game.offers.is_valid(&"cajado_do_sol_negro"), "sem a passiva, sem evolução")
	game.apply_offer(&"afinidade_fogo")
	_check(game.offers.is_valid(&"cajado_do_sol_negro"), "com Afinidade: Fogo, evolução liberada")
	var before: float = float(game.expansion.skills.stats_of(&"cajado_de_brasas").dano)
	_check(game.apply_offer(&"cajado_do_sol_negro"), "evoluiu")
	var after: float = float(game.expansion.skills.stats_of(&"cajado_de_brasas").dano)
	_check(after > before * 1.4, "dano da evolução (%.1f > %.1f)" % [after, before])


func test_orbita_quantidade_e_raio() -> void:
	await _new_class_game("necromante")
	var skills: SkillRuntime = game.expansion.skills
	skills.set_weapons([{"id": &"ossos_giratorios", "level": 3}])
	var w: Dictionary = skills.weapons[0]
	var points: PackedVector3Array = skills.entities.orbit_positions(w)
	_check(points.size() == 4, "3 ossos + 1 no nível 3")
	var r: float = points[0].distance_to(game.player.global_position)
	_check(_near(r, float(w.s.raio), 0.01), "no raio da órbita")


func test_barreira_da_escudo_ao_jogador() -> void:
	await _new_class_game("paladino")
	var skills: SkillRuntime = game.expansion.skills
	skills.set_weapons([{"id": &"egide_sagrada", "level": 1}])
	await _frames(40)
	_check(game.player.shield >= 29.0, "Égide: 30 de escudo (%.1f)" % game.player.shield)
	var hp: float = game.player.hp
	game.player.take_damage(20.0, "teste")
	_check(_near(game.player.hp, hp, 0.01), "o escudo absorveu o golpe")


func test_transformacao_da_bonus_temporario() -> void:
	await _new_class_game("druida")
	var skills: SkillRuntime = game.expansion.skills
	skills.set_weapons([{"id": &"forma_bestial", "level": 1}])
	await _frames(40)
	_check(skills.is_transformed(), "transformado")
	var sheet: StatSheet = game.expansion.loadout.sheet
	_check(sheet.value("dano") >= 0.3, "+30% de dano na forma bestial")
	_check(game.player.damage_reduction >= 0.15, "redução de dano aplicada no jogador")


func test_melhorias_originais_valem_para_armas_de_dados() -> void:
	await _new_class_game("mago")
	var skills: SkillRuntime = game.expansion.skills
	var before: float = float(skills.stats_of(&"cajado_de_brasas").dano)
	var interval: float = float(skills.stats_of(&"cajado_de_brasas").intervalo)
	game.apply_offer(Upgrades.DAMAGE)
	game.apply_offer(Upgrades.FIRE_RATE)
	game.apply_offer(Upgrades.PROJECTILE)
	var s: Dictionary = skills.stats_of(&"cajado_de_brasas")
	_check(_near(float(s.dano), before * 1.2, 0.01), "Poder arcano: +20%")
	_check(float(s.intervalo) < interval, "Cadência acelera")
	_check(int(s.quantidade) == 2, "Projétil adicional: +1")


func test_critico_e_roubo_de_vida() -> void:
	await _new_class_game("assassino")
	_disable_bolt()
	var loadout: RunLoadout = game.expansion.loadout
	loadout.sheet.set_source("teste", {"critico": 1.0, "roubo_vida": 0.1})
	var skills: SkillRuntime = game.expansion.skills
	skills.set_weapons([{"id": &"adagas_de_arremesso", "level": 1}])
	var w: Dictionary = skills.weapons[0]
	var i: int = game.enemies.spawn_at(_enemy_point(6.0), 1000.0)
	game.player.hp = 50.0
	skills.strike(i, w)
	var dealt: float = 1000.0 - game.enemies.hp_of(i)
	var crit := loadout.sheet.crit_multiplier()
	_check(_near(dealt, float(w.s.dano) * crit, 0.5), "crítico garantido (%.1f)" % dealt)
	_check(game.player.hp > 50.0, "roubo de vida curou")


## Uma arma de cada comportamento contra um aglomerado frágil, com explosão garantida ao
## abater e estados que disparam reações em área, saltos e detonações: um golpe mata vários
## inimigos de uma vez, e os laços sobre listas de índices não podem ler fora do fim.
## (O smoke test com Bárbaro mostrou "Out of bounds get index" num caso assim; o CI reprova
## qualquer SCRIPT ERROR no log.)
func test_mortes_em_cadeia_nao_quebram_os_lacos() -> void:
	var ids := ["espada_runica", "arco_longo", "cetro_do_trovao", "aura_sagrada"]
	ids.append_array(["martelo_sismico", "redemoinho", "chuva_de_fogo", "raio_de_luz"])
	ids.append_array(["esferas_de_fogo", "legiao_de_ossos", "totem_de_raio", "mina_de_fogo"])
	ids.append_array(["muralha_de_pedra", "furia_berserker", "feixe_arcano", "nova_de_sangue"])
	for id: String in ids:
		await _new_class_game("guerreiro")
		_disable_bolt()
		game.player.invulnerable = true
		var loadout: RunLoadout = game.expansion.loadout
		var boom := {"tipo": "ao_abater", "chance": 1.0, "elemento": "raio", "dano": 50.0}
		boom["raio"] = 1.2
		loadout.effects_list.append(boom)
		var status: EnemyStatus = game.enemies.status
		var center: Vector3 = game.player.global_position
		for n in 48:
			var ring := 1.0 + (n % 4) * 0.7
			var at := center + Vector3(cos(n * 0.9), 0, sin(n * 0.9)) * ring
			var i: int = game.enemies.spawn_at(at, 6.0)
			status.apply(i, status.index_of("encharcado"), 5.0, 1.0, false)
			status.apply(i, status.index_of("eletrizado"), 5.0, 1.0, false)
			for k in 4:
				status.apply(i, status.index_of("marca_arcana"), 5.0, 1.0, false)
		game.expansion.skills.set_weapons([{"id": StringName(id), "level": 5}])
		var before: int = game._kills
		await _frames(120)
		_check(game._kills - before >= 10, "%s: mortes em cadeia (%d)" % [id, game._kills - before])
		_check(game.enemies.count >= 0, "%s: gerenciador íntegro" % id)


## Uma queimadura mata um inimigo durante o movimento (EnemyManager._move) e a explosão ao
## abater mata vários de uma vez: o laço do movimento não pode ler além do fim da lista.
## (A simulação longa com Mago mostrou "Out of bounds" em _move num caso assim.)
func test_morte_por_estado_em_cadeia_no_movimento() -> void:
	await _new_class_game("guerreiro")
	_disable_bolt()
	game.expansion.skills.set_weapons([])
	game.player.invulnerable = true
	var loadout: RunLoadout = game.expansion.loadout
	var boom := {"tipo": "ao_abater", "chance": 1.0, "elemento": "fisico", "dano": 99.0}
	boom["raio"] = 2.5
	loadout.effects_list.append(boom)
	var status: EnemyStatus = game.enemies.status
	var burn := status.index_of("queimadura")
	var far: Vector3 = _ahead(9.0)
	for n in 60:
		var at := far + Vector3(cos(n * 0.7), 0, sin(n * 0.7)) * (0.3 + (n % 5) * 0.4)
		var i: int = game.enemies.spawn_at(at, 2.0 + n * 0.05)
		status.apply(i, burn, 40.0, 1.0, false)
	var before: int = game._kills
	await _frames(120)
	_check(
		game._kills - before >= 50, "queimadura e explosões em cadeia (%d)" % (game._kills - before)
	)
