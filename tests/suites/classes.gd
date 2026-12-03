extends "res://tests/suites/base.gd"
## Classes e subclasses numa partida real: atributos, subclasse no nível 8, maestria,
## gatilhos (ao abater, vida baixa, a cada abates, executar, ao acertar) e defesa.

const TESTS := [
	"test_todas_as_classes_abrem_partida",
	"test_atributos_da_classe_na_ficha",
	"test_subclasse_oferecida_no_nivel_8",
	"test_escolher_subclasse_da_arma_e_atributos",
	"test_subclasse_bloqueada_pela_maestria",
	"test_gatilho_ao_abater_explode",
	"test_vida_baixa_aumenta_dano",
	"test_executor_executa",
	"test_defesa_armadura_reducao_e_esquiva",
	"test_espinhos_ferem_quem_encosta",
	"test_personagem_soma_atributos",
	"test_todas_as_subclasses_funcionam",
	"test_arma_inicial_de_toda_classe_mata",
]


func test_todas_as_classes_abrem_partida() -> void:
	for c: Dictionary in ContentDB.list("classes"):
		await _new_class_game(String(c.id))
		var loadout: RunLoadout = game.expansion.loadout
		_check(loadout.class_id == c.id, "%s: classe na partida" % c.nome)
		game.player.invulnerable = true
		game.enemies.spawn_at(_enemy_point(3.0), 50.0)
		await _frames(90)
		_check(game.stats.total_damage() > 0.0, "%s: arma inicial causa dano" % c.nome)


func test_atributos_da_classe_na_ficha() -> void:
	await _new_class_game("guerreiro")
	var sheet: StatSheet = game.expansion.loadout.sheet
	var data := ContentDB.entry("classes", "guerreiro")
	for key: String in data.atributos:
		var expected := float(data.atributos[key]) + float(data.passiva.atributos.get(key, 0.0))
		_check(_near(sheet.source("classe").get(key, 0.0), expected), "guerreiro: " + key)
	_check(game.player.armor > 0.0, "armadura chegou ao jogador")


func test_subclasse_oferecida_no_nivel_8() -> void:
	await _new_class_game("mago")
	_check(game.offers.loadout.subclass_choices().is_empty(), "antes do nível 8, nada")
	game.progression.level = RunLoadout.SUBCLASS_LEVEL
	var choices: Array[StringName] = game.offers.roll_for_level_up()
	_check(choices == [&"subclasse:piromante"], "só a subclasse liberada (maestria 0)")
	_check(game.offers.tag_of(choices[0]).begins_with("SUBCLASSE"), "cartão de subclasse")
	_check(game.offers.name_of(choices[0]) == "Piromante", "nome no cartão")
	_check(not game.offers.can_reroll(), "não troca a escolha de subclasse")


func test_escolher_subclasse_da_arma_e_atributos() -> void:
	await _new_class_game("mago")
	game.progression.level = RunLoadout.SUBCLASS_LEVEL
	_check(game.apply_offer(&"subclasse:piromante"), "escolheu Piromante")
	var loadout: RunLoadout = game.expansion.loadout
	_check(loadout.subclass_id == "piromante", "subclasse registrada")
	_check(game.arsenal.owns(&"chuva_de_fogo"), "ganhou a arma de assinatura")
	# Cajado de brasas + Chuva de fogo = duas armas de fogo: a sinergia Inferno (+15%) ativa.
	_check(loadout.build.synergies.has("inferno"), "duas armas de fogo ativam o Inferno")
	_check(
		_near(loadout.sheet.value("dano_fogo"), 0.1 + 0.25 + 0.15),
		"+25% de fogo da subclasse (e +15% do Inferno)"
	)
	_check(game.offers.loadout.subclass_choices().is_empty(), "não oferece de novo")
	_check(not loadout.choose_subclass("criomante"), "não troca de subclasse")


func test_subclasse_bloqueada_pela_maestria() -> void:
	await _new_class_game("mago")
	var loadout: RunLoadout = game.expansion.loadout
	_check(not loadout.is_subclass_unlocked("tempestario"), "Tempestário pede maestria 4")
	loadout.profile.add_mastery("mago", 4 * PlayerProfile.MASTERY_PER_LEVEL)
	_check(loadout.is_subclass_unlocked("tempestario"), "liberado com maestria 4")
	game.progression.level = 9
	_check(loadout.subclass_choices().size() == 3, "três opções com maestria 4")


func test_gatilho_ao_abater_explode() -> void:
	await _new_class_game("mago")
	_disable_bolt()
	var loadout: RunLoadout = game.expansion.loadout
	loadout.effects_list = [
		{"tipo": "ao_abater", "chance": 1.0, "elemento": "fogo", "dano": 50, "raio": 3.0}
	]
	var a: int = game.enemies.spawn_at(_enemy_point(6.0), 10.0)
	game.enemies.spawn_at(_enemy_point(7.0), 1000.0)
	game.enemies.damage(a, 100.0)
	await process_frame
	_check(game.enemies.hp_of(0) < 1000.0, "o abate explodiu no vizinho")
	_check(int(loadout.triggered.get("ao_abater", 0)) == 1, "gatilho contado")


func test_vida_baixa_aumenta_dano() -> void:
	await _new_class_game("barbaro")
	var loadout: RunLoadout = game.expansion.loadout
	var base := loadout.sheet.value("dano")
	game.player.hp = game.player.max_hp * 0.2
	await _frames(2)
	_check(loadout.sheet.value("dano") > base, "Fúria: mais dano com vida baixa")
	game.player.hp = game.player.max_hp
	await _frames(2)
	_check(_near(loadout.sheet.value("dano"), base), "volta ao normal")


func test_executor_executa() -> void:
	await _new_class_game("assassino")
	_disable_bolt()
	var skills: SkillRuntime = game.expansion.skills
	skills.execute_below = 0.15
	skills.set_weapons([{"id": &"adagas_de_arremesso", "level": 1}])
	var i: int = game.enemies.spawn_at(_enemy_point(6.0), 1000.0)
	game.enemies.damage(i, 900.0)
	skills.strike(i, skills.weapons[0])
	_check(game.enemies.count == 0, "abaixo de 15% de vida, executado")


func test_defesa_armadura_reducao_e_esquiva() -> void:
	await _new_game()
	var p: Player = game.player
	p.armor = 30.0
	var hp := p.hp
	p.take_damage(20.0, "teste")
	_check(_near(hp - p.hp, 10.0, 0.01), "30 de armadura: metade do dano")
	p.armor = 0.0
	p.damage_reduction = 0.5
	hp = p.hp
	p.take_damage(20.0, "teste")
	_check(_near(hp - p.hp, 10.0, 0.01), "redução de 50%")
	p.damage_reduction = 0.0
	p.evade_chance = 1.0
	p.max_hp = 1.0e6
	p.hp = p.max_hp
	hp = p.hp
	seed(7)
	for n in 50:
		p.take_damage(1.0, "teste")
		p.time_since_hit = 99.0
	var lost := int(round(hp - p.hp))
	_check(lost + p.evaded == 50, "cada golpe ou foi evitado ou causou dano (%d)" % lost)
	_check(p.evaded >= 15 and p.evaded <= 45, "esquiva limitada a 60%% (%d/50)" % p.evaded)
	p.hp = p.max_hp
	p.evade_chance = 0.0
	p.elemental_resist = 0.5
	hp = p.hp
	p.take_damage(20.0, "Lançador")
	_check(_near(hp - p.hp, 10.0, 0.01), "resistência elemental vale fora do contato")


func test_espinhos_ferem_quem_encosta() -> void:
	await _new_class_game("guerreiro")
	_disable_bolt()
	game.expansion.skills.set_weapons([])
	game.expansion.loadout.sheet.set_source("teste", {"espinhos": 20.0})
	var i: int = game.enemies.spawn_at(game.player.global_position + Vector3(0.5, 0, 0), 1000.0)
	await _frames(70)
	_check(game.enemies.hp_of(i) < 1000.0, "espinhos feriram (%.0f)" % game.enemies.hp_of(i))


func test_personagem_soma_atributos() -> void:
	var run := RunSetup.new()
	run.character_id = &"hald_brunar"
	run.class_id = &"guerreiro"
	RunSetup.current = run
	await _new_game()
	RunSetup.current = null
	var sheet: StatSheet = game.expansion.loadout.sheet
	_check(_near(sheet.source("personagem").get("armadura", 0.0), 2.0), "Hald: +2 de armadura")


## As 36 subclasses: cada uma é oferecida no nível 8 (com maestria suficiente), entra na
## ficha e dá a arma de assinatura.
func test_todas_as_subclasses_funcionam() -> void:
	var total := 0
	for c: Dictionary in ContentDB.list("classes"):
		for sub: Dictionary in c.subclasses:
			await _new_class_game(String(c.id))
			var loadout: RunLoadout = game.expansion.loadout
			loadout.profile.add_mastery(String(c.id), 10 * PlayerProfile.MASTERY_PER_LEVEL)
			game.progression.level = RunLoadout.SUBCLASS_LEVEL
			var offer := StringName(LevelUpOffers.SUBCLASS_PREFIX + String(sub.id))
			_check(loadout.subclass_choices().has(offer), "%s oferecida" % sub.id)
			_check(game.apply_offer(offer), "%s escolhida" % sub.id)
			_check(loadout.subclass_id == String(sub.id), "%s registrada" % sub.id)
			_check(
				game.arsenal.owns(StringName(sub.arma_assinatura)),
				"%s dá %s" % [sub.id, sub.arma_assinatura]
			)
			_check(loadout.sheet.has_source("subclasse"), "%s entra na ficha" % sub.id)
			total += 1
	_check(total == 36, "36 subclasses (%d)" % total)


## A arma inicial de cada classe, sozinha, mata Errantes que chegam perto em 6 s.
func test_arma_inicial_de_toda_classe_mata() -> void:
	for c: Dictionary in ContentDB.list("classes"):
		await _new_class_game(String(c.id))
		_disable_bolt()
		game.player.invulnerable = true
		var before: int = game._kills
		for n in 6:
			var angle := TAU * n / 6.0
			game.enemies.spawn_at(_ahead(0.0) + Vector3(cos(angle), 0, sin(angle)) * 3.0, 20.0)
		await _frames(360)
		_check(game._kills > before, "%s: %s matou (%d)" % [c.id, c.arma_inicial, game._kills])
