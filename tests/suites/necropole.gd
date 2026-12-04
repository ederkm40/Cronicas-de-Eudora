extends "res://tests/suites/base.gd"
## 0.9-alpha: Necrópole Silente (bioma completo), o Rei sem túmulo e o Ritual, missões e
## conquistas dos lacaios, e o validador dos dados novos.

const TESTS := [
	"test_necropole_tem_identidade_propria",
	"test_sinos_funebres_com_maos_que_prendem",
	"test_sinos_dao_bau_e_reliquia_regional",
	"test_rei_sem_tumulo_usa_o_ritual",
	"test_ritual_drena_lacaios_e_chama_servos",
	"test_ritual_quebra_com_dano_concentrado",
	"test_ritual_completo_cura_e_explode",
	"test_sentinela_nao_ganhou_ritual",
	"test_missoes_e_conquistas_dos_lacaios",
	"test_necropole_libera_com_vitoria_no_brejo",
	"test_validador_aponta_lacaio_quebrado",
]


func _boss_game(class_id: String = "guerreiro") -> BossController:
	await _new_class_game(class_id, "necropole")
	game.player.invulnerable = true
	game.start_encounter()
	await _frames(5)
	return game.boss


func test_necropole_tem_identidade_propria() -> void:
	await _new_class_game("guerreiro", "necropole")
	var biome: Dictionary = game.expansion.biome
	_check(String(biome.nome) == "Necrópole Silente", "bioma carregado")
	_check(EnemyTypes.biome_kinds.size() == 6, "6 inimigos próprios")
	var shapes := {}
	for kind in EnemyTypes.biome_kinds:
		shapes[String(EnemyTypes.info(kind).shape)] = true
	_check(shapes.has("espectral") and shapes.has("escudo"), "silhuetas novas")
	var obstacles: WorldObstacles = game.expansion.obstacles
	await _frames(3)
	var slabs := 0
	for child in obstacles.get_children():
		if child is MeshInstance3D and child.mesh is BoxMesh:
			slabs += 1
	_check(slabs > 0, "lápides no chão (%d)" % slabs)
	_check(obstacles.hazard == "cova", "perigo: covas abertas")
	await _frames(3)
	_check(game.sounds.ambience == &"necropole", "som ambiente próprio")
	_check(game.sounds.has_sound(&"sino") and game.sounds.has_sound(&"mao_da_cripta"), "sons")


func test_sinos_funebres_com_maos_que_prendem() -> void:
	await _new_class_game("guerreiro", "necropole")
	var region: RegionEvent = game.expansion.region
	game.player.invulnerable = false
	region.start()
	_check(region.name_text() == "Sinos fúnebres" and region.total == 4, "evento da Necrópole")
	region._bubble_timer = 0.0
	await _frames(2)
	var spot: Vector3 = region._bubbles[0].pos
	region._bubble_timer = 99.0
	game.player.global_position = spot
	await _frames(80)
	_check(region.bubble_hits >= 1, "as mãos da cripta acertaram")
	_check(game.player.slow_factor < 1.0 and game.player.slow_left > 0.0, "e prenderam (lento)")


func test_sinos_dao_bau_e_reliquia_regional() -> void:
	await _new_class_game("necromante", "necropole")
	var region: RegionEvent = game.expansion.region
	var chests: WorldChests = game.expansion.chests
	var before := chests.count()
	region.start()
	region._bubble_timer = 99.0
	for p in region.lily_positions().duplicate():
		game.player.global_position = p
		await _frames(2)
	_check(region.completed == 1, "evento completo (%d)" % region.completed)
	var got: int = chests.count() + game.expansion.pending_chests()
	_check(got == before + 1, "dá baú (%d -> %d)" % [before, got])
	var offers: ChestOffers = game.expansion.chest_offers
	_check(offers.region_relic == "lanterna_do_coveiro", "relíquia da região")
	var relic := ContentDB.entry("reliquias", "lanterna_do_coveiro")
	_check(String(relic.efeitos[0].tipo) == "lacaios", "a relíquia muda uma regra dos lacaios")


func test_rei_sem_tumulo_usa_o_ritual() -> void:
	var boss := await _boss_game()
	_check(EnemyTypes.display_name(EnemyTypes.CHEFE) == "Rei sem túmulo", "nome do chefe")
	_check(boss.attack_order.has(BossController.State.RITUAL), "o Ritual está no rodízio")
	_check(boss.phases.size() == 3, "3 fases")
	_check(boss.minions == game.expansion.skills.army, "o chefe enxerga os lacaios")


func test_ritual_drena_lacaios_e_chama_servos() -> void:
	var boss := await _boss_game("necromante")
	var army: MinionArmy = game.expansion.skills.army
	game.expansion.skills.set_weapons([{"id": "cripta_de_ossos", "level": 1, "evolved": false}])
	var index: int = game.enemies.boss_index()
	var center: Vector3 = game.enemies.position_of(index)
	boss.chase_speed = 0.0
	for m in army.minions:
		m.pos = center + Vector3(2, 0, 0)
	var life := 0.0
	for m in army.minions:
		life += float(m.hp)
	var before: int = game.enemies.count
	boss._enter(BossController.State.RITUAL)
	_check(game.enemies.count == before + boss.ritual_servants, "chamou servos")
	_check(game.enemies.boss_vulnerable, "vulnerável durante o canal")
	await _frames(30)
	var now := 0.0
	for m in army.minions:
		now += float(m.hp)
	_check(
		now < life or int(army.stats.caidos) > 0, "drenou os lacaios (%.0f -> %.0f)" % [life, now]
	)


func test_ritual_quebra_com_dano_concentrado() -> void:
	var boss := await _boss_game()
	var index: int = game.enemies.boss_index()
	boss.chase_speed = 0.0
	boss._enter(BossController.State.RITUAL)
	await _frames(2)
	var top: float = game.enemies.max_hp_of(index)
	game.enemies.damage(index, top * 0.12)
	await _frames(2)
	_check(boss.state == BossController.State.ATORDOADO, "o ritual quebrou: atordoado")
	_check(int(boss.attack_counts.get("ritual_quebrado", 0)) == 1, "contado")
	_check(game.enemies.boss_vulnerable, "continua vulnerável no atordoamento")


func test_ritual_completo_cura_e_explode() -> void:
	var boss := await _boss_game()
	var index: int = game.enemies.boss_index()
	boss.chase_speed = 0.0
	var top: float = game.enemies.max_hp_of(index)
	game.enemies._hp[index] = top * 0.6
	game.player.invulnerable = false
	game.player.global_position = game.enemies.position_of(index) + Vector3(2, 0, 0)
	var hp: float = game.player.hp
	boss.ritual_time = 0.3
	boss._enter(BossController.State.RITUAL)
	await _frames(30)
	_check(boss.state != BossController.State.RITUAL, "o ritual terminou")
	var ratio: float = game.enemies.hp_of(index) / top
	_check(ratio > 0.62, "curou (%.2f)" % ratio)
	_check(game.player.hp < hp, "a explosão acertou quem ficou perto")
	_check(not game.enemies.boss_vulnerable, "deixou de estar vulnerável")


func test_sentinela_nao_ganhou_ritual() -> void:
	await _new_game()
	_check(not game.boss.attack_order.has(BossController.State.RITUAL), "Sentinela sem ritual")
	_check(game.boss.attack_order == BossController.ATTACKS, "rodízio original")


func test_missoes_e_conquistas_dos_lacaios() -> void:
	var general := ContentDB.entry("missoes", "general_dos_mortos")
	_check(RunRewards.mission_done(general, {"minions": 40}), "40 lacaios: missão")
	_check(not RunRewards.mission_done(general, {"minions": 39}), "39 não basta")
	var tide := ContentDB.entry("missoes", "mare_de_almas")
	_check(RunRewards.mission_done(tide, {"tides": 2}), "2 marés: missão")
	await _new_class_game("necromante", "necropole")
	var army: MinionArmy = game.expansion.skills.army
	game.expansion.skills.set_weapons([{"id": "cripta_de_ossos", "level": 5, "evolved": false}])
	army.stats.invocados = 600
	game.expansion.finish(false, 120.0, 10)
	var meta: MetaProgress = game.meta
	_check(meta.profile.counter("lacaios") >= 600, "lacaios somados no perfil")
	_check(meta.profile.is_unlocked("conquistas", "legiao_eterna"), "Legião eterna")


func test_necropole_libera_com_vitoria_no_brejo() -> void:
	await _new_game()
	var profile: PlayerProfile = game.meta.profile
	_check(not profile.is_unlocked("biomas", "necropole"), "começa bloqueada")
	profile.add_counter("vitoria_bioma_brejo")
	var opened := profile.refresh_biome_unlocks()
	_check(opened.has("necropole"), "vencer no Brejo libera a Necrópole")


func test_validador_aponta_lacaio_quebrado() -> void:
	var issues: Array[String] = []
	ContentValidator._minion_ref(issues, "teste", {"comportamento": "lacaio"})
	_check(issues.size() == 1, "lacaio sem arquétipo")
	issues.clear()
	ContentValidator._minion_ref(issues, "teste", {"lacaio": "dragao_inventado"})
	_check(issues.size() == 1, "arquétipo inexistente")
	issues.clear()
	ContentValidator._effects(issues, "teste", [{"tipo": "lacaios", "regra": "voar"}])
	_check(issues.size() == 1, "regra desconhecida")
	ContentDB.reload()
	_check(ContentValidator.validate().is_empty(), "os dados reais passam")
