extends "res://tests/suites/base.gd"
## 0.8-alpha: eventos regionais nos Picos Gélidos e na Caldeira de Cinzas (perigos com
## lentidão e queimadura), relíquias dessas regiões, 3ª fase dos chefes regionais (Onda de
## choque) e o Baú do desafio. A Sentinela e a partida sem classe não mudam.

const TESTS := [
	"test_lentidao_e_queimadura_no_jogador",
	"test_cristais_de_geada_deixam_lento",
	"test_nucleos_de_cinza_queimam",
	"test_eventos_novos_dao_bau_e_reliquia_da_regiao",
	"test_brejo_continua_igual",
	"test_coracao_de_geada_solta_onda_na_esquiva",
	"test_chefe_regional_tem_terceira_fase",
	"test_onda_de_choque_fere_e_a_esquiva_atravessa",
	"test_sentinela_continua_com_duas_fases",
	"test_desafio_vencido_da_bau_epico",
	"test_desafio_perdido_da_bau_comum",
	"test_desafio_ignorado_some",
	"test_desafio_so_com_classe",
	"test_validador_confere_fases_e_regioes",
]


func _region() -> RegionEvent:
	return game.expansion.region


func test_lentidao_e_queimadura_no_jogador() -> void:
	await _new_game()
	var player: Player = game.player
	var speed := player.effective_speed()
	player.apply_slow(0.5, 1.0)
	_check(_near(player.effective_speed(), speed * 0.5, 0.01), "lento: metade da velocidade")
	player.apply_slow(0.8, 0.2)
	_check(_near(player.slow_factor, 0.5), "a lentidão mais forte vale")
	await _frames(75)
	_check(_near(player.effective_speed(), speed, 0.01), "a lentidão passa")
	var hp := player.hp
	player.apply_burn(4.0, 2.0, "Teste")
	await _frames(130)
	_check(_near(hp - player.hp, 8.0, 0.6), "queimadura: 4/s por 2 s (%.1f)" % (hp - player.hp))
	player.invulnerable = true
	hp = player.hp
	player.apply_burn(4.0, 1.0)
	await _frames(70)
	_check(_near(player.hp, hp), "invulnerável não queima")


func _hit_by_hazard(biome: String) -> RegionEvent:
	await _new_class_game("guerreiro", biome)
	var region := _region()
	game.player.invulnerable = false
	region.start()
	region._bubble_timer = 0.0
	await _frames(2)
	var spot: Vector3 = region._bubbles[0].pos
	region._bubble_timer = 99.0
	game.player.global_position = spot
	await _frames(80)
	return region


func test_cristais_de_geada_deixam_lento() -> void:
	var region := await _hit_by_hazard("picos")
	_check(region.name_text() == "Cristais de geada" and region.total == 5, "evento dos Picos")
	_check(region.bubble_hits >= 1, "a estalactite acertou")
	_check(game.player.slow_left > 0.0 and game.player.slow_factor < 1.0, "e deixou lento")
	_check(game.hud.event_text().contains("Cristais de geada"), "HUD do evento")


func test_nucleos_de_cinza_queimam() -> void:
	var region := await _hit_by_hazard("caldeira")
	_check(region.name_text() == "Núcleos de cinza" and region.total == 4, "evento da Caldeira")
	_check(region.bubble_hits >= 1, "o gêiser acertou")
	_check(game.player.burn_left > 0.0, "e queimou")
	_check(game.player.burn_source == "Gêiser de magma", "fonte do dano")


func test_eventos_novos_dao_bau_e_reliquia_da_regiao() -> void:
	for pair in [["picos", "coracao_de_geada"], ["caldeira", "brasa_eterna"]]:
		await _new_class_game("arqueiro", pair[0])
		var region := _region()
		var chests: WorldChests = game.expansion.chests
		var before := chests.count()
		region.start()
		region._bubble_timer = 99.0
		for p in region.lily_positions().duplicate():
			game.player.global_position = p
			await _frames(2)
		_check(region.completed == 1, "%s: evento completo" % pair[0])
		_check(chests.count() == before + 1, "%s: baú" % pair[0])
		_check(game.hud.banner_text().contains("coletados"), "%s: aviso de sucesso" % pair[0])
		var offers: ChestOffers = game.expansion.chest_offers
		var ids := offers.prepare("raro", "regiao")
		var relic := ""
		for id: StringName in ids:
			if offers.option(id).tipo == "reliquia":
				relic = String(offers.option(id).valor)
		_check(relic == pair[1], "%s: relíquia da região (%s)" % [pair[0], relic])
		var biome: Dictionary = game.expansion.biome
		_check(biome.reliquia_regional == pair[1], "%s: o perfil libera ao vencer" % pair[0])


func test_brejo_continua_igual() -> void:
	await _new_class_game("mago", "brejo")
	var region := _region()
	_check(region.item_name() == "Lírio", "item padrão")
	_check(region.end_text(false) == "Os Lírios do eco murcharam.", "frase padrão")
	_check(String(region.data.get("som_pontual", "sapo")) == "sapo", "o sapo continua")


func test_coracao_de_geada_solta_onda_na_esquiva() -> void:
	await _new_class_game("guerreiro", "picos")
	var loadout: RunLoadout = game.expansion.loadout
	_check(loadout.add_relic("coracao_de_geada"), "relíquia adicionada")
	await _frames(2)
	_check(loadout.sheet.value("reducao_dano") >= 0.05, "reduz o dano")
	var enemy: int = game.enemies.spawn_at(game.player.global_position + Vector3(2, 0, 0), 500.0)
	await _frames(2)
	var hp: float = game.enemies.hp_of(enemy)
	_check(game.player.request_dodge(Vector3.LEFT), "esquivou")
	await _frames(20)
	_check(game.enemies.hp_of(enemy) < hp, "a onda de gelo feriu o vizinho")


func _boss_game(biome: String) -> BossController:
	await _new_class_game("guerreiro", biome)
	game.player.invulnerable = true
	game.start_encounter()
	await _frames(5)
	return game.boss


func test_chefe_regional_tem_terceira_fase() -> void:
	var boss := await _boss_game("picos")
	_check(boss.phases.size() == 3, "o Rei da geada tem 3 fases")
	var index: int = game.enemies.boss_index()
	var top: float = game.enemies.max_hp_of(index)
	game.enemies._hp[index] = top * 0.45
	await _frames(3)
	_check(boss.phase == 2, "fase 2 com metade da vida")
	_check(_near(boss._speed_up(), 0.75), "fase 2: tempo 0,75")
	var before: int = game.enemies.count
	game.enemies._hp[index] = top * 0.2
	await _frames(3)
	_check(boss.phase == 3, "fase 3 com 25%")
	_check(_near(boss._speed_up(), 0.65), "fase 3: tempo 0,65")
	_check(boss.attack_order.has(BossController.State.PREPARAR_ONDA), "a onda entra no rodízio")
	_check(game.enemies.count >= before + 4, "chegam reforços")
	_check(game.hud.banner_text().contains("onda de choque"), "aviso: %s" % game.hud.banner_text())
	await _frames(2)
	_check(game.hud._boss_name.text.contains("desespero"), "barra do chefe: desespero")


func test_onda_de_choque_fere_e_a_esquiva_atravessa() -> void:
	var boss := await _boss_game("caldeira")
	var index: int = game.enemies.boss_index()
	var center: Vector3 = game.enemies.position_of(index)
	game.player.invulnerable = false
	game.player.global_position = center + Vector3(5, 0, 0)
	boss.phase = 3
	boss.phases = boss.phases  # 3 fases (Colosso de magma)
	boss.chase_speed = 0.0
	boss._enter(BossController.State.PREPARAR_ONDA)
	_check(game.effects.count > 0, "a onda é avisada no chão")
	var hp: float = game.player.hp
	await _frames(int(boss._windup(boss.wave_windup) * 60.0) + 70)
	_check(boss.wave_hits == 1 and game.player.hp < hp, "a onda acertou quem ficou parado")
	# Agora atravessando com a esquiva no momento em que a borda passa.
	game.player.global_position = center + Vector3(5, 0, 0)
	game.player._dodge_cooldown_left = 0.0
	boss._enter(BossController.State.ONDA)
	while boss._wave_radius < 4.0:
		await process_frame
	game.player.request_dodge(Vector3.FORWARD)
	await _frames(40)
	_check(boss.wave_hits == 1, "a esquiva atravessa a onda sem dano")


func test_sentinela_continua_com_duas_fases() -> void:
	await _new_game()
	game.player.invulnerable = true
	game.start_encounter()
	await _frames(5)
	var boss: BossController = game.boss
	_check(boss.phases.size() == 2, "a Sentinela tem 2 fases")
	var index: int = game.enemies.boss_index()
	game.enemies._hp[index] = 1.0
	await _frames(5)
	_check(boss.phase == 2, "nunca passa da fase 2")
	_check(not boss.attack_order.has(BossController.State.PREPARAR_ONDA), "sem onda")


func _challenge() -> ChallengeChest:
	await _new_class_game("guerreiro")
	var c: ChallengeChest = game.expansion.challenge
	game.player.invulnerable = true
	c.offer()
	await _frames(2)
	_check(game.hud.banner_text().contains("Baú do desafio"), "aviso do baú")
	game.player.global_position = c.position_of_chest()
	await _frames(3)
	_check(c.is_active(), "encostar abre o desafio")
	_check(game.hud.event_text().contains("elites 0/3"), "HUD: %s" % game.hud.event_text())
	return c


func test_desafio_vencido_da_bau_epico() -> void:
	var c := await _challenge()
	var chests: WorldChests = game.expansion.chests
	for k in 3:
		game.expansion.on_elite_killed(game.player.global_position, 1)
	var before := chests.count()
	await _frames(3)
	_check(not c.is_active() and c.won == 1, "desafio vencido")
	var mine := chests.chests.filter(func(x: Dictionary) -> bool: return x.source == "desafio")
	_check(chests.count() > before - 3 and mine.size() == 1, "um baú do desafio")
	_check(not mine.is_empty() and mine[0].rarity == "epico", "épico")
	game.expansion.chest_offers.prepare("epico", "desafio")
	_check(game.expansion.chest_offers.title() == "Baú do desafio · Épico", "título do baú")


func test_desafio_perdido_da_bau_comum() -> void:
	var c := await _challenge()
	c.time_left = 0.2
	await _frames(20)
	_check(c.lost == 1, "tempo esgotado")
	var chests: WorldChests = game.expansion.chests
	var mine := chests.chests.filter(func(x: Dictionary) -> bool: return x.source == "desafio")
	_check(mine.size() == 1 and mine[0].rarity == "comum", "baú comum (nada se perde)")


func test_desafio_ignorado_some() -> void:
	await _new_class_game("guerreiro")
	var c: ChallengeChest = game.expansion.challenge
	c.offer()
	c._timer = 0.1
	await _frames(15)
	_check(c.ignored == 1 and c.state == "esperando", "o baú ignorado some")
	_check(_near(c._timer, c.interval, 0.5), "e volta depois do intervalo")


func test_desafio_so_com_classe() -> void:
	await _new_game()
	_check(not game.expansion.challenge.enabled, "sem classe, não há baú do desafio")
	await _new_class_game("mago")
	_check(game.expansion.challenge.enabled, "com classe, há")
	_check(_near(game.expansion.challenge._timer, 240.0, 1.0), "o primeiro aos 4:00")


## Auditoria dos dados (0.8-alpha): fases fora de ordem, ataque de fase desconhecido e relíquia
## de região trocada são apontados; o catálogo atual não tem nenhum desses problemas.
func test_validador_confere_fases_e_regioes() -> void:
	ContentDB.reload()
	_check(ContentValidator.validate().is_empty(), "catálogo atual válido")
	var boss := ContentDB.entry("chefes", "rei_da_geada")
	var saved: Array = boss.fases.duplicate(true)
	boss.fases[2]["ataque"] = "meteoro"
	boss.fases[2]["limite"] = 0.9
	var biome := ContentDB.entry("biomas", "picos")
	biome["reliquia_regional"] = "lirio_do_brejo"
	var issues: Array[String] = []
	ContentValidator._check_regions(issues)
	var text := ", ".join(issues)
	_check(text.contains("fora de ordem"), "limites fora de ordem: %s" % text)
	_check(text.contains("meteoro"), "ataque desconhecido")
	_check(text.contains("relíquia regional inválida"), "relíquia de outra região")
	ContentDB.reload()
	_check(ContentDB.entry("chefes", "rei_da_geada").fases == saved, "dados restaurados")
