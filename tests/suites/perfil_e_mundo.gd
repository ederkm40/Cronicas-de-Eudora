extends "res://tests/suites/base.gd"
## Save versão 2 (perfil), progressão permanente e o mundo (biomas, obstáculos, perigos,
## dificuldade, maldições, chefes por bioma e comportamentos novos de inimigo).

const TESTS := [
	"test_migracao_v1_para_v2_mantem_dados",
	"test_perfil_salva_e_carrega",
	"test_versao_futura_nao_salva_perfil",
	"test_perfil_invalido_vira_seguro",
	"test_classes_livres_e_compra",
	"test_fim_de_partida_atualiza_perfil",
	"test_conquistas_dao_ecos_uma_vez",
	"test_missoes_concluem",
	"test_bioma_troca_chao_inimigos_e_chefe",
	"test_obstaculos_empurram_e_altar_cura",
	"test_dificuldade_e_maldicoes",
	"test_investida_e_invocador",
	"test_todos_os_biomas_montam_a_partida",
]


func _write(text: String) -> void:
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_migracao_v1_para_v2_mantem_dados() -> void:
	_delete_save()
	_write(
		(
			'{"versao": 1, "ecos": 77, "estatisticas": {"partidas": 4},'
			+ ' "melhorias": {"vigor_ancestral": 2}, "extra": 5}'
		)
	)
	var meta := MetaProgress.load_from(TEST_SAVE)
	_check(meta.load_note == "migrado de 1", "migrou (%s)" % meta.load_note)
	_check(
		meta.ecos == 77 and meta.runs == 4 and meta.level_of(MetaProgress.VIGOR) == 2,
		"dados mantidos"
	)
	_check(meta.profile.is_unlocked("classes", "mago"), "classes livres no perfil novo")
	_check(meta.save(), "salvou")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	var current := int(data.versao) == MetaProgress.VERSION
	_check(current and data.perfil is Dictionary, "versão atual com perfil")
	_check(int(data.extra) == 5, "campo desconhecido mantido")


func test_perfil_salva_e_carrega() -> void:
	_delete_save()
	var meta := MetaProgress.load_from(TEST_SAVE)
	meta.profile.add_mastery("mago", 250)
	meta.profile.unlock("classes", "druida")
	meta.profile.record_enemy("errante", 12)
	meta.profile.data["campo_futuro"] = {"x": 1}
	meta.save()
	var again := MetaProgress.load_from(TEST_SAVE)
	_check(again.profile.mastery_level("mago") == 2, "maestria 2")
	_check(again.profile.is_unlocked("classes", "druida"), "desbloqueio salvo")
	_check(again.profile.bestiary_kills("errante") == 12, "bestiário salvo")
	_check(again.profile.data.has("campo_futuro"), "campo desconhecido do perfil mantido")


func test_versao_futura_nao_salva_perfil() -> void:
	_delete_save()
	var text := '{"versao": 9, "ecos": 5, "perfil": {"maestria": {"mago": 500}}}'
	_write(text)
	var meta := MetaProgress.load_from(TEST_SAVE)
	_check(meta.read_only and meta.profile.mastery_level("mago") == 5, "lê o perfil futuro")
	_check(not meta.save(), "não salva")
	_check(FileAccess.get_file_as_string(TEST_SAVE) == text, "arquivo intacto")


func test_perfil_invalido_vira_seguro() -> void:
	_delete_save()
	_write(
		(
			'{"versao": 3, "ecos": 9, "perfil": {"classes": "x",'
			+ ' "inventario": [1, {"uid": 1, "espaco": "anel"}], "maestria": []}}'
		)
	)
	var meta := MetaProgress.load_from(TEST_SAVE)
	_check(meta.ecos == 9, "Ecos mantidos")
	_check(meta.profile.is_unlocked("classes", "mago"), "classes recompostas")
	_check(meta.profile.items().size() == 1, "item inválido descartado")
	_write('{"versao": 3, "ecos": 9, "perfil": [1]}')
	meta = MetaProgress.load_from(TEST_SAVE)
	_check(meta.load_note == "ajustado" and meta.ecos == 9, "perfil não-objeto: ajustado")


func test_classes_livres_e_compra() -> void:
	var profile := PlayerProfile.from_dict({})
	for id in ["mago", "clerigo", "arqueiro", "guerreiro"]:
		_check(profile.is_unlocked("classes", id), id + " livre")
	_check(not profile.is_unlocked("classes", "necromante"), "necromante bloqueado")
	_check(PlayerProfile.class_cost("necromante") == 80, "custa 80 Ecos")
	_check(
		profile.is_unlocked("biomas", "planicie") and not profile.is_unlocked("biomas", "brejo"),
		"biomas"
	)
	profile.add_counter("vitoria_bioma_planicie")
	_check(profile.refresh_biome_unlocks() == ["brejo"], "vencer a planície libera o brejo")


func test_fim_de_partida_atualiza_perfil() -> void:
	await _new_class_game("arqueiro")
	game.player.invulnerable = true
	game.enemies.spawn_at(_enemy_point(3.0), 5.0, EnemyTypes.kind_by_id("lodoso"))
	await _frames(60)
	game.quit_run()
	await _frames(3)
	var saved := MetaProgress.load_from(TEST_SAVE)
	_check(saved.profile.mastery_xp("arqueiro") >= 0, "maestria registrada")
	_check(saved.profile.bestiary_kills("lodoso") == 1, "bestiário registrou o abate")
	_check(
		saved.profile.is_unlocked("conquistas", "primeiros_passos"), "conquista da primeira partida"
	)


func test_conquistas_dao_ecos_uma_vez() -> void:
	_delete_save()
	var meta := MetaProgress.load_from(TEST_SAVE)
	meta.runs = 1
	var first := RunRewards.check_achievements(meta)
	_check(first == ["primeiros_passos"], "uma conquista nova")
	_check(meta.ecos == 10, "10 Ecos")
	_check(RunRewards.check_achievements(meta).is_empty() and meta.ecos == 10, "não repete")


func test_missoes_concluem() -> void:
	var hunter := ContentDB.entry("missoes", "cacador")
	_check(RunRewards.mission_done(hunter, {"kills": 800}), "800 abates")
	_check(not RunRewards.mission_done(hunter, {"kills": 799}), "799 não")
	var explorer := ContentDB.entry("missoes", "explorador")
	_check(
		RunRewards.mission_done(explorer, {"won": true, "biome": "santuario"}),
		"vencer no santuário"
	)
	_check(
		not RunRewards.mission_done(explorer, {"won": true, "biome": "brejo"}), "outro bioma não"
	)


func test_bioma_troca_chao_inimigos_e_chefe() -> void:
	await _new_class_game("mago", "caldeira")
	_check(game.expansion.biome.id == "caldeira", "bioma na partida")
	_check(
		EnemyTypes.biome_kinds.has(EnemyTypes.kind_by_id("magmatico")),
		"inimigos do bioma no sorteio"
	)
	var picked := {}
	for n in 400:
		picked[EnemyTypes.pick(400.0, randf())] = true
	_check(
		picked.has(EnemyTypes.kind_by_id("diabrete_de_cinza")), "o sorteio traz inimigos do bioma"
	)
	_check(EnemyTypes.display_name(EnemyTypes.CHEFE) == "Colosso de magma", "chefe do bioma")
	var order: Array = game.boss.attack_order
	_check(order[0] == BossController.State.PREPARAR_ERUPCAO, "ordem de ataques do chefe")
	_check(game.boss.max_hp > 3800.0, "chefe mais forte")
	var material: ShaderMaterial = game._ground.material_override
	_check(material.get_shader_parameter("base_color") == Color.html("#2a1a14"), "chão do bioma")
	await _new_game()
	_check(
		EnemyTypes.biome_kinds.is_empty() or game.expansion.biome.id == "planicie",
		"planície padrão"
	)


func test_obstaculos_empurram_e_altar_cura() -> void:
	await _new_class_game("mago", "brejo")
	var obstacles: WorldObstacles = game.expansion.obstacles
	await _frames(2)
	_check(obstacles.obstacle_count() > 0, "obstáculos gerados")
	var pos: Vector3 = game.player.global_position + Vector3(30, 0, 30)
	var chunk := Vector2i(
		floori(pos.x / WorldObstacles.CHUNK), floori(pos.z / WorldObstacles.CHUNK)
	)
	obstacles._chunks[chunk] = [
		{"node": Node3D.new(), "pos": pos, "raio": 1.0, "tipo": "obstaculo", "usado": false}
	]
	obstacles.add_child(obstacles._chunks[chunk][0].node)
	game.player.global_position = pos + Vector3(0.3, 0, 0)
	obstacles._collide(chunk, 0.016)
	_check(game.player.global_position.distance_to(pos) >= 1.3, "empurrado para fora")
	obstacles._chunks[chunk] = [
		{"node": Node3D.new(), "pos": pos, "raio": 1.0, "tipo": "altar", "usado": false}
	]
	obstacles.add_child(obstacles._chunks[chunk][0].node)
	game.player.global_position = pos
	game.player.hp = 10.0
	obstacles._collide(chunk, 0.016)
	_check(game.player.hp > 10.0 + game.player.max_hp * 0.25, "altar curou")
	obstacles._chunks[chunk] = [
		{"node": Node3D.new(), "pos": pos, "raio": 2.0, "tipo": "perigo", "usado": false}
	]
	obstacles.add_child(obstacles._chunks[chunk][0].node)
	obstacles._collide(chunk, 0.016)
	_check(game.player.terrain_multiplier < 1.0, "lama desacelera")


func test_dificuldade_e_maldicoes() -> void:
	var run := RunSetup.new()
	run.difficulty_id = &"lenda"
	run.curses = [&"horda", &"fragilidade"]
	var mods := run.modifiers()
	_check(_near(float(mods.vida_inimigos), 1.5), "Lenda: +50% de vida")
	_check(_near(float(mods.quantidade), 1.45), "Lenda + Horda")
	_check(_near(float(mods.vida_jogador), 0.75), "Fragilidade")
	_check(_near(float(mods.recompensa), 1.6 + 0.15 + 0.2), "recompensa somada")
	RunSetup.current = run
	await _new_game()
	RunSetup.current = null
	_check(_near(game.enemies.hp_multiplier, 1.5), "vida dos inimigos na partida")
	_check(game.player.max_hp < 80.0, "vida do jogador reduzida (%.0f)" % game.player.max_hp)


func test_investida_e_invocador() -> void:
	await _new_game()
	_disable_bolt()
	game.player.invulnerable = true
	var ram := EnemyTypes.kind_by_id("javali_do_eco")
	var i: int = game.enemies.spawn_at(_enemy_point(5.0), 1000.0, ram)
	await _frames(3)
	_check(game.enemies.state_of(i) == EnemyManager.ACTIVE, "a investida prepara (aviso)")
	var summoner := EnemyTypes.kind_by_id("invocador_errante")
	game.enemies.spawn_at(_enemy_point(9.0), 1000.0, summoner)
	var before: int = game.enemies.count
	await _frames(int(60 * 6.5))
	_check(game.enemies.count >= before + 2, "o invocador chamou reforços")


## Os 5 biomas: chão, inimigos do bioma no sorteio e a variante do chefe.
func test_todos_os_biomas_montam_a_partida() -> void:
	for b: Dictionary in ContentDB.list("biomas"):
		await _new_class_game("guerreiro", String(b.id))
		var id := String(b.id)
		_check(game.expansion.biome.get("id", "") == id, "%s: bioma na partida" % id)
		var material: ShaderMaterial = game._ground.material_override
		_check(
			material.get_shader_parameter("base_color") == Color.html(String(b.chao[0])),
			"%s: chão" % id
		)
		for enemy_id: String in b.inimigos:
			_check(
				EnemyTypes.biome_kinds.has(EnemyTypes.kind_by_id(enemy_id)),
				"%s: %s no sorteio" % [id, enemy_id]
			)
		var boss := ContentDB.entry("chefes", String(b.chefe))
		_check(
			EnemyTypes.display_name(EnemyTypes.CHEFE) == String(boss.nome),
			"%s: chefe %s" % [id, boss.nome]
		)
		_check(game.boss.attack_order.size() == boss.ataques.size(), "%s: ataques" % id)
