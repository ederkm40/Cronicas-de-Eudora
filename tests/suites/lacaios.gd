extends "res://tests/suites/base.gd"
## 0.9-alpha: lacaios com vida e função (MinionArmy), fragmentos de alma, restos, reanimação,
## sacrifício, regras que mudam o exército e os inimigos que reagem aos lacaios.

const TESTS := [
	"test_arma_de_lacaio_ergue_lacaios_permanentes",
	"test_cada_arma_de_lacaio_tem_seu_arquetipo",
	"test_lacaios_atacam_e_abatem",
	"test_lacaio_caido_volta_pela_fila",
	"test_fragmentos_reerguem_na_hora",
	"test_limites_por_arquetipo_e_total",
	"test_mare_de_almas",
	"test_restos_detonados",
	"test_reanimar_ergue_revenantes_temporarios",
	"test_sacrificio_consome_um_lacaio_e_cura",
	"test_lacaio_nao_deixa_restos",
	"test_regra_poucos_e_fortes",
	"test_regras_elemento_e_explosao",
	"test_guardiao_atrai_e_protege",
	"test_cacador_persegue_lacaios",
	"test_drenador_e_falange",
	"test_estandarte_fortalece_os_vizinhos",
	"test_hud_e_resultados_mostram_lacaios",
	"test_sem_lacaios_nada_muda",
	"test_unico_com_regra_entra_na_partida",
]


func _army() -> MinionArmy:
	return game.expansion.skills.army


func _skills() -> SkillRuntime:
	return game.expansion.skills


func _arm(id: String, level: int = 1) -> MinionArmy:
	_skills().set_weapons([{"id": id, "level": level, "evolved": false}])
	return _army()


func test_arma_de_lacaio_ergue_lacaios_permanentes() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos")
	var wanted := int(_skills().find(&"cripta_de_ossos").s.quantidade)
	_check(wanted == 4, "3 da arma + 1 da classe (Necromante): %d" % wanted)
	_check(army.count("esqueleto_guerreiro") == wanted, "%d guerreiros" % army.count())
	_check(army.active, "exército ativo")
	var m: Dictionary = army.minions[0]
	_check(float(m.max_hp) > 30.0 and not m.temp, "têm vida (%.0f) e são permanentes" % m.max_hp)
	await _frames(3)
	_check(army._renderer.visible_count("esqueleto") == wanted, "desenhados como esqueletos")
	_arm("cripta_de_ossos", 5)
	_check(army.count("esqueleto_guerreiro") >= 6, "nível 5: 6 ou mais (%d)" % army.count())


func test_cada_arma_de_lacaio_tem_seu_arquetipo() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var forms := {}
	for w: Dictionary in ContentDB.list("armas"):
		if String(w.comportamento) != "lacaio":
			continue
		var army := _arm(String(w.id))
		var arch := String(w.lacaio)
		_check(army.count(arch) >= 1, "%s ergue %s" % [w.id, arch])
		forms[String(MinionArmy.archetype(arch).forma)] = true
	_check(forms.size() >= 11, "silhuetas distintas: %d" % forms.size())


func test_lacaios_atacam_e_abatem() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	_disable_bolt()
	var army := _arm("cripta_de_ossos", 5)
	for k in 4:
		_spawn_still(2.5 + k * 0.5, 30.0)
	var frames := 0
	while int(army.stats.abates) == 0 and frames < 600:
		await process_frame
		frames += 1
	_check(int(army.stats.abates) > 0, "lacaios abateram (%d quadros)" % frames)
	_check(float(_skills().damage_by_weapon.get(&"cripta_de_ossos", 0.0)) > 0.0, "dano na arma")
	_check(army.souls > 0.0, "abates dos lacaios dão fragmentos (%.2f)" % army.souls)


func test_lacaio_caido_volta_pela_fila() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos")
	var full := army.count()
	army.souls = 0.0
	army._hurt(0, 9999.0)
	_check(army.count() == full - 1 and army._queue.size() == 1, "caiu e entrou na fila")
	_check(int(army.stats.caidos) == 1, "contado como caído")
	army._queue[0].time = 0.05
	await _frames(6)
	_check(army.count() == full and int(army.stats.reerguidos) == 1, "voltou sozinho")


func test_fragmentos_reerguem_na_hora() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos")
	var full := army.count()
	army.souls = 5.0
	army._hurt(0, 9999.0)
	await _frames(2)
	_check(army.count() == full, "voltou na hora")
	_check(_near(army.souls, 3.0), "custou 2 fragmentos (%.1f)" % army.souls)


func test_limites_por_arquetipo_e_total() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("pedra_tumular", 5)
	_check(army.count("guardiao_tumular") <= 2, "no máximo 2 guardiões")
	var list: Array = []
	for id in ["cripta_de_ossos", "aljava_ossea", "lamento_espectral", "carcacas_volateis"]:
		list.append({"id": id, "level": 5, "evolved": true})
	_skills().extra_projectiles = 0
	game.expansion.loadout.sheet.set_source("teste", {"invocacoes": 20})
	_skills().set_weapons(list)
	_check(army.count() <= MinionArmy.config("limite_total"), "teto total (%d)" % army.count())
	_check(army.count() >= 30, "mas um exército grande cabe (%d)" % army.count())
	game.expansion.loadout.sheet.clear_source("teste")


func test_mare_de_almas() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos")
	var started := [0]
	army.tide_started.connect(func() -> void: started[0] += 1)
	army.gain(30.0)
	_check(started[0] == 1 and army.tide_left > 0.0, "fragmentos no máximo: Maré")
	_check(army.souls == 0.0 and int(army.stats.mares) == 1, "zera e conta a maré")
	_check(army.hud_text().contains("Maré!"), "HUD avisa a maré")


func test_restos_detonados() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	_disable_bolt()
	var army := _arm("ruptura_de_restos", 3)
	var spot := _enemy_point(3.0)
	army.on_enemy_killed(spot, EnemyTypes.COMUM)
	_check(army.corpses.size() == 1, "abate deixa restos")
	var index := _spawn_still(3.0, 400.0)
	var id: int = game.enemies.id_of(index)
	var hp: float = game.enemies.hp_of(index)
	_check(army.detonate(_skills().find(&"ruptura_de_restos")), "detonou")
	_check(army.corpses.is_empty(), "consumiu os restos")
	_check(game.enemies.hp_of(_index_of_id(id)) < hp, "feriu quem estava perto")
	_check(not army.detonate(_skills().find(&"ruptura_de_restos")), "sem restos, não dispara")


func test_reanimar_ergue_revenantes_temporarios() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("sino_dos_mortos", 1)
	for k in 3:
		army.on_enemy_killed(_enemy_point(2.0 + k), EnemyTypes.RAPIDO)
	_check(army.reanimate(_skills().find(&"sino_dos_mortos")), "reanimou")
	_check(army.count("revenante") == 3, "2 + 1 da classe (%d)" % army.count("revenante"))
	_check(army.corpses.is_empty(), "restos consumidos")
	army.on_enemy_killed(_enemy_point(30.0), EnemyTypes.RAPIDO)
	_check(not army.reanimate(_skills().find(&"sino_dos_mortos")), "restos longe: nada")
	var r: Dictionary = army.minions[0]
	_check(r.temp and r.tint.a > 0.0, "temporário, com a cor de quem era")
	for m in army.minions:
		m.time = 0.05
	await _frames(5)
	_check(army.count("revenante") == 0, "somem no fim")


func test_sacrificio_consome_um_lacaio_e_cura() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	_disable_bolt()
	_skills().set_weapons(
		[
			{"id": "cripta_de_ossos", "level": 1, "evolved": false},
			{"id": "adaga_ritual", "level": 1, "evolved": false}
		]
	)
	var army := _army()
	var full := army.count()
	game.player.hp = game.player.max_hp * 0.5
	var hp: float = game.player.hp
	_check(army.sacrifice(_skills().find(&"adaga_ritual")), "sacrificou")
	_check(army.count() == full - 1 and int(army.stats.sacrificios) == 1, "um lacaio a menos")
	_check(army._queue.size() == 1, "o sacrificado volta pela fila")
	_check(game.player.hp > hp, "o sacrifício cura")


func test_lacaio_nao_deixa_restos() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos")
	army.corpses.clear()
	army._hurt(0, 9999.0)
	_check(army.corpses.is_empty(), "lacaio caído não vira resto (sem laço infinito)")
	army.raise_revenants(_skills().find(&"cripta_de_ossos"), 5, 5.0, Vector3.ZERO, 99.0)
	_check(army.count("revenante") == 0, "sem restos, sem revenantes")


func test_regra_poucos_e_fortes() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("cripta_de_ossos", 5)
	var many := army.count()
	var life := float(army.minions[0].max_hp)
	game.expansion.loadout.add_relic("coroa_do_lich")
	_check(army.count() == ceili(many * 0.5), "metade (%d de %d)" % [army.count(), many])
	_check(float(army.minions[0].max_hp) > life * 2.0, "cada um bem mais forte")


func test_regras_elemento_e_explosao() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	_disable_bolt()
	var army := _arm("cripta_de_ossos")
	game.expansion.loadout.add_relic("cinza_de_pira")
	var attack := army._damage(army.minions[0], _skills().find(&"cripta_de_ossos"), 1.0)
	_check(String(attack.element_id) == "fogo", "lacaios batem com Fogo")
	var index := _spawn_still(0.0, 400.0)
	var id: int = game.enemies.id_of(index)
	army.minions[0].pos = game.enemies.position_of(index)
	army._hurt(0, 9999.0)
	_check(game.enemies.hp_of(_index_of_id(id)) < 400.0, "explodiu ao cair")


func test_guardiao_atrai_e_protege() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var army := _arm("pedra_tumular")
	await _frames(20)
	_check(game.enemies.decoys.size() == army.count(), "cada guardião vira isca")
	game.expansion.loadout.add_relic("elo_tumular")
	await _frames(20)
	_check(game.expansion.loadout.sheet.value("reducao_dano") >= 0.15, "guarda compartilhada")
	_skills().set_weapons([])
	await _frames(20)
	_check(army.count() == 0, "sem a arma, os guardiões se vão")
	_check(game.enemies.decoys.is_empty(), "sem guardião, sem isca")
	_check(game.expansion.loadout.sheet.value("reducao_dano") < 0.15, "e sem a proteção")


func test_cacador_persegue_lacaios() -> void:
	await _new_class_game("necromante", "necropole")
	game.player.invulnerable = true
	var army := _arm("pedra_tumular")
	var kind := EnemyTypes.kind_by_id("cacador_de_ossos")
	_check(EnemyTypes.base_of(kind) == EnemyTypes.CACADOR, "Caçador de ossos é caçador")
	var guard: Dictionary = army.minions[0]
	guard.pos = game.player.global_position + Vector3(0, 0, 6)
	await _frames(15)
	var index: int = game.enemies.spawn_at(
		game.player.global_position + Vector3(6, 0, 6), 50.0, kind
	)
	var id: int = game.enemies.id_of(index)
	var before: float = game.enemies.position_of(index).distance_to(guard.pos)
	await _frames(30)
	var after: float = game.enemies.position_of(_index_of_id(id)).distance_to(guard.pos)
	_check(after < before - 0.5, "foi atrás do lacaio (%.1f -> %.1f)" % [before, after])


func test_drenador_e_falange() -> void:
	await _new_class_game("guerreiro", "necropole")
	var drainer := EnemyTypes.kind_by_id("drenador_de_almas")
	_check(EnemyTypes.base_of(drainer) == EnemyTypes.DRENADOR, "Drenador de almas")
	game.player.invulnerable = false
	var hp: float = game.player.hp
	var index: int = game.enemies.spawn_at(_enemy_point(2.6), 50.0, drainer)
	game.enemies._speed[index] = 0.0
	await _frames(60)
	_check(game.player.hp < hp and game.enemies.drained > 0.0, "drena vida de longe")
	_clear_enemies()
	var phalanx := EnemyTypes.kind_by_id("falange_de_lapides")
	var first: int = game.enemies.spawn_at(_enemy_point(8.0), 50.0, phalanx)
	await _frames(40)
	_check(game.enemies.state_of(first) == EnemyManager.NORMAL, "sozinha: normal")
	for k in 3:
		game.enemies.spawn_at(_enemy_point(8.0) + Vector3(0.6 * (k + 1), 0, 0), 50.0, phalanx)
	await _frames(40)
	_check(game.enemies.state_of(0) == EnemyManager.ACTIVE, "em grupo: mais forte")


func test_estandarte_fortalece_os_vizinhos() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	_skills().set_weapons(
		[
			{"id": "cripta_de_ossos", "level": 1, "evolved": false},
			{"id": "estandarte_dos_mortos", "level": 1, "evolved": false}
		]
	)
	var army := _army()
	await _frames(3)
	var buffs: Array = army._banner_points()
	_check(buffs.size() == 1, "um estandarte ativo")
	_check(float(buffs[0][2]) > 0.0 and float(buffs[0][3]) > 0.0, "dá dano e cadência")


func test_hud_e_resultados_mostram_lacaios() -> void:
	await _new_class_game("arqueiro")
	game.player.invulnerable = true
	var army := _arm("aljava_ossea")
	army.gain(4.0)
	await _frames(3)
	_check(army.hud_text().begins_with("Lacaios 2 · Almas 4/30"), army.hud_text())
	_check(game.hud._class_label.text.contains("Lacaios 2"), "no medidor da classe")
	var lines: Array = game.expansion.extra_lines()
	var found := false
	for line: Array in lines:
		found = found or String(line[0]) == "Lacaios invocados"
	_check(found, "resultados mostram os lacaios")


func test_sem_lacaios_nada_muda() -> void:
	await _new_game()
	var army := _army()
	_check(not army.active, "sem classe: exército inativo")
	army.on_enemy_killed(_enemy_point(2.0), EnemyTypes.COMUM)
	_check(army.corpses.is_empty() and army.souls == 0.0, "sem restos nem fragmentos")
	await _frames(5)
	_check(game.enemies.decoys.is_empty() and game.enemies.hunt_points.is_empty(), "sem iscas")
	_check(army.hud_text() == "", "nada no HUD")


func test_unico_com_regra_entra_na_partida() -> void:
	var items := [{"espaco": "anel", "raridade": "lendario", "unico": "anel_do_sacrificio"}]
	var effects := Equipment.equipped_effects(items)
	_check(effects.size() == 1 and String(effects[0].regra) == "explodir_ao_morrer", "efeito lido")
	_check(Equipment.describe(items[0]).contains("explodem"), "a descrição mostra a regra")
	await _new_class_game("necromante")
	var loadout: RunLoadout = game.expansion.loadout
	loadout.equipment_effects = effects
	loadout._rebuild_effects()
	_check(not _army().rule("explodir_ao_morrer").is_empty(), "a regra vale na partida")
