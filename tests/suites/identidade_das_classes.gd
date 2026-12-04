extends "res://tests/suites/base.gd"
## 0.6-alpha: identidade das classes. Recurso e habilidade de cada uma das 12 classes e das
## 36 especializações, recarga mínima, disparo na esquiva, posto pelo nível, ganhos por
## fonte (movimento, parado, abate, reação), posturas, efeitos com gatilho, companheiros
## temporários, a partida sem classe (sem mecânica, sem medidor, sem resumo na pausa) e o
## disparo adiado para o quadro seguinte.

const TESTS := [
	"test_dados_das_mecanicas_e_especializacoes",
	"test_habilidade_de_cada_classe_tem_efeito",
	"test_habilidade_de_cada_subclasse_tem_efeito",
	"test_recarga_minima_entre_usos",
	"test_disparo_na_esquiva_no_ponto_de_chegada",
	"test_posto_sobe_com_o_nivel",
	"test_ganho_por_movimento_e_parado",
	"test_postura_parado_e_em_movimento",
	"test_efeitos_com_gatilho_disparam",
	"test_companheiros_temporarios_somem",
	"test_elite_enche_metade_do_recurso",
	"test_sem_classe_sem_mecanica",
	"test_medidor_e_resumo_da_build_na_pausa",
	"test_habilidade_sai_no_quadro_seguinte",
]


func _mech() -> ClassMechanics:
	return game.expansion.mechanics


## Seis inimigos parados e resistentes ao redor, para a habilidade ter alvo.
func _targets() -> void:
	for k in 6:
		var angle := TAU * k / 6.0
		var at: Vector3 = (
			game.player.global_position + Vector3(cos(angle), 0.0, sin(angle)) * (1.6 + k * 0.3)
		)
		var index: int = game.enemies.spawn_at(at, 5000.0)
		game.enemies._speed[index] = 0.0


## Enche o recurso e faz a habilidade disparar (esquivando, se for o caso). Devolve true se
## ela deixou marca no jogo: dano, escudo, companheiros, transformação ou algo no chão.
func _fire_and_observe() -> bool:
	var mech := _mech()
	var skills: SkillRuntime = game.expansion.skills
	var id := mech.ability_id()
	var shield_before: float = game.player.shield
	var before := mech.casts
	mech.add_fraction(1.0)
	if mech.fires_on_dodge():
		game.player.request_dodge(Vector3.RIGHT)
	await _frames(20)
	var entities := skills.entities
	var placed := 0
	for list in [entities.zones, entities.towers, entities.traps, entities.impacts]:
		for item: Dictionary in list:
			if item.weapon == id:
				placed += 1
	var effect: bool = (
		game.stats.damage_of(id) > 0.0
		or game.player.shield > shield_before
		or entities.temporary_summons() > 0
		or skills.is_transformed()
		or placed > 0
	)
	return mech.casts == before + 1 and effect


func test_dados_das_mecanicas_e_especializacoes() -> void:
	var issues := ContentValidator.validate()
	_check(issues.is_empty(), "catálogo válido com as mecânicas: %s" % ", ".join(issues))
	var resources := {}
	for c: Dictionary in ContentDB.list("classes"):
		var base := ClassMechanics.combined(String(c.id), "")
		_check(not base.is_empty(), "%s tem mecânica" % c.nome)
		resources[String(base.get("recurso", ""))] = true
		for s: Dictionary in c.subclasses:
			var spec := ClassMechanics.combined(String(c.id), String(s.id))
			var changed: bool = (
				spec.habilidade != base.habilidade
				or spec.ganho != base.ganho
				or spec.get("maximo") != base.get("maximo")
				or spec.get("disparo") != base.get("disparo")
				or s.get("efeitos", []).any(
					func(e: Dictionary) -> bool: return e.tipo in ["habilidade", "postura"]
				)
			)
			_check(changed, "%s muda a mecânica da classe de verdade" % s.nome)
	_check(resources.size() == 12, "12 recursos de classe diferentes (%d)" % resources.size())


func test_habilidade_de_cada_classe_tem_efeito() -> void:
	for c: Dictionary in ContentDB.list("classes"):
		await _new_class_game(String(c.id))
		game.player.invulnerable = true
		_targets()
		_check(_mech().is_active(), "%s: mecânica ativa" % c.nome)
		_check(await _fire_and_observe(), "%s: %s dispara e age" % [c.nome, _mech().ability_name()])


func test_habilidade_de_cada_subclasse_tem_efeito() -> void:
	for c: Dictionary in ContentDB.list("classes"):
		for s: Dictionary in c.subclasses:
			await _new_class_game(String(c.id))
			game.player.invulnerable = true
			game.progression.level = RunLoadout.SUBCLASS_LEVEL
			game.expansion.loadout.profile.add_mastery(String(c.id), 1000)
			_check(game.expansion.loadout.choose_subclass(String(s.id)), "escolheu %s" % s.nome)
			var expected := String(
				ClassMechanics.combined(String(c.id), String(s.id)).habilidade.nome
			)
			_check(_mech().ability_name() == expected, "%s: habilidade %s" % [s.nome, expected])
			_targets()
			_check(await _fire_and_observe(), "%s: %s dispara e age" % [s.nome, expected])


func test_recarga_minima_entre_usos() -> void:
	await _new_class_game("mago")
	game.player.invulnerable = true
	_targets()
	var mech := _mech()
	mech.add_fraction(1.0)
	_check(mech.casts == 1, "cheio: a Ruptura dispara")
	mech.add_fraction(1.0)
	_check(mech.casts == 1 and mech.is_full(), "na recarga, o recurso cheio espera")
	mech.cooldown = 0.05
	await _frames(6)
	_check(mech.casts == 2, "fim da recarga: dispara sozinha")


func test_disparo_na_esquiva_no_ponto_de_chegada() -> void:
	await _new_class_game("cavaleiro")
	game.player.invulnerable = true
	_targets()
	var mech := _mech()
	_check(mech.fires_on_dodge(), "a Investida dispara na esquiva")
	mech.add_fraction(1.0)
	await _frames(5)
	_check(mech.casts == 0 and mech.is_full(), "cheio, espera a esquiva")
	var start: Vector3 = game.player.global_position
	game.player.request_dodge(Vector3.RIGHT)
	await _frames(25)
	_check(mech.casts == 1, "a esquiva disparou a Investida")
	_check(game.player.global_position.distance_to(start) > 1.0, "depois de sair do lugar")
	_check(game.stats.damage_of(mech.ability_id()) > 0.0, "a Investida feriu")


func test_posto_sobe_com_o_nivel() -> void:
	await _new_class_game("guerreiro")
	var mech := _mech()
	await _frames(2)
	_check(mech.rank == 1, "posto 1 no começo")
	var skills: SkillRuntime = game.expansion.skills
	var weak := float(skills.find(mech.ability_id()).raw.dano)
	game.progression.level = 12
	await _frames(2)
	_check(mech.rank == 3, "nível 12: posto 3")
	_check(float(skills.find(mech.ability_id()).raw.dano) > weak * 1.4, "o golpe ficou mais forte")


func test_ganho_por_movimento_e_parado() -> void:
	await _new_class_game("arqueiro")
	game.player.invulnerable = true
	var mech := _mech()
	await _frames(70)
	_check(mech.gained_by_source.get("parado", 0.0) > 1.0, "Arqueiro parado enche o Foco")
	await _new_class_game("cavaleiro")
	game.player.invulnerable = true
	game.player.scripted_input = Vector2.RIGHT
	await _frames(70)
	game.player.scripted_input = Vector2.ZERO
	_check(_mech().gained_by_source.get("movendo", 0.0) > 0.5, "Cavaleiro andando enche o Ímpeto")
	_check(not _mech().gained_by_source.has("parado"), "parado não enche o Ímpeto")


func test_postura_parado_e_em_movimento() -> void:
	await _new_class_game("arqueiro")
	game.player.invulnerable = true
	game.progression.level = RunLoadout.SUBCLASS_LEVEL
	var loadout: RunLoadout = game.expansion.loadout
	loadout.profile.add_mastery("arqueiro", 1000)
	loadout.choose_subclass("atirador_de_elite")
	await _frames(20)
	_check(loadout.stance == "parado", "parado")
	var still := loadout.sheet.value("critico")
	game.player.scripted_input = Vector2.UP
	await _frames(20)
	_check(loadout.stance == "movendo", "andando")
	_check(_near(still - loadout.sheet.value("critico"), 0.15), "parado: +15% de crítico")
	game.player.scripted_input = Vector2.ZERO


func test_efeitos_com_gatilho_disparam() -> void:
	await _new_class_game("mago")
	game.player.invulnerable = true
	_targets()
	var loadout: RunLoadout = game.expansion.loadout
	var nova := {
		"nome": "Teste",
		"comportamento": "nova",
		"elemento": "fogo",
		"base": {"dano": 20, "raio": 3.0}
	}
	var expected := 0
	for trigger in ["ao_reagir", "ao_esquivar", "ao_receber_dano", "ao_abater"]:
		expected += 1
		loadout.effects_list = [{"tipo": "habilidade", "gatilho": trigger, "habilidade": nova}]
		_mech().rebuild()
		match trigger:
			"ao_reagir":
				_mech().on_reaction()
			"ao_esquivar":
				_mech().on_dodged()
			"ao_receber_dano":
				_mech().on_damaged(5.0)
			"ao_abater":
				_mech().on_enemy_killed()
		_check(_mech().effect_casts.get(&"efeito:0", 0) == expected, "efeito %s disparou" % trigger)
	await _frames(2)
	_check(game.stats.damage_of(&"efeito:0") > 0.0, "e feriu os inimigos (no quadro seguinte)")


func test_companheiros_temporarios_somem() -> void:
	await _new_class_game("necromante")
	game.player.invulnerable = true
	var mech := _mech()
	var entities: SkillEntities = game.expansion.skills.entities
	var army: MinionArmy = game.expansion.skills.army
	var permanent := entities.summons.size()
	mech.add_fraction(1.0)
	await _frames(2)
	var amount := int(game.expansion.skills.find(mech.ability_id()).s.quantidade)
	_check(amount >= 3, "Exército dos mortos: 3 esqueletos ou mais (%d)" % amount)
	var temps := army.minions.filter(func(m: Dictionary) -> bool: return m.temp)
	_check(temps.size() == amount, "todos chegaram como lacaios (%d)" % temps.size())
	_check(army.count("esqueleto_guerreiro") >= amount, "são guerreiros esqueletos")
	for m in army.minions:
		if m.temp:
			m.time = 0.05
	await _frames(6)
	temps = army.minions.filter(func(m: Dictionary) -> bool: return m.temp)
	_check(temps.is_empty(), "somem depois do tempo")
	_check(entities.summons.size() == permanent, "os da arma de invocação continuam")


func test_elite_enche_metade_do_recurso() -> void:
	await _new_class_game("necromante")
	var mech := _mech()
	game.expansion.on_elite_killed(_enemy_point(3.0), EnemyTypes.BLINDADO)
	_check(_near(mech.ratio(), ClassMechanics.ELITE_CHARGE), "metade das Almas por um elite")


func test_sem_classe_sem_mecanica() -> void:
	await _new_game()
	_check(not _mech().is_active(), "sem classe: nenhuma mecânica")
	_mech().gain("abate", 50.0)
	_check(_mech().casts == 0 and _mech().charge == 0.0, "não acumula recurso")
	await _frames(3)
	_check(game.hud.class_meter_ratio() < 0.0, "sem medidor de classe no HUD")
	game.open_pause()
	_check(not game.pause_menu.build_label().visible, "a pausa não mostra resumo de build")
	game.pause_menu.close()


func test_medidor_e_resumo_da_build_na_pausa() -> void:
	await _new_class_game("monge")
	await _frames(3)
	_check(game.hud.class_meter_ratio() >= 0.0, "medidor do Chi visível")
	_mech().add_fraction(1.0)
	await _frames(2)
	_check(game.hud.class_meter_ratio() >= 1.0, "medidor cheio")
	game.open_pause()
	var text: String = game.pause_menu.build_label().text
	_check(game.pause_menu.build_label().visible, "a pausa mostra a build")
	_check(text.contains("Monge") and text.contains("Rajada de golpes"), "classe e habilidade")
	_check(text.contains("Sinergias"), "linha das sinergias")
	game.pause_menu.close()


## Os ganchos (abate, reação, acerto) chegam no meio de um golpe: a habilidade sai no quadro
## seguinte, para não matar inimigos e trocar os índices que o golpe ainda vai usar.
func test_habilidade_sai_no_quadro_seguinte() -> void:
	await _new_class_game("mago")
	game.player.invulnerable = true
	_targets()
	var mech := _mech()
	mech.charge = maxf(1.0, float(mech.mechanic.get("maximo", 10.0))) - 0.01
	mech.on_reaction()
	_check(mech.casts == 1, "a reação encheu a Sobrecarga e a Ruptura foi pedida")
	_check(game.stats.damage_of(mech.ability_id()) == 0.0, "nada de dano no meio do golpe")
	await _frames(2)
	_check(game.stats.damage_of(mech.ability_id()) > 0.0, "a Ruptura feriu no quadro seguinte")
