extends "res://tests/suites/base.gd"
## Vertical slice da 0.7-alpha: o Mago como classe de referência (ressonância elemental,
## subclasses que jogam diferente, sinergia e relíquia novas) e o Brejo Sombrio como região
## de referência (evento Lírios do eco, bolhas avisadas, baú e relíquia da região, ambiente,
## som e recompensas no perfil, save versão 3).

const TESTS := [
	"test_ressonancia_conta_golpes_por_elemento",
	"test_eco_arcano_devolve_recurso",
	"test_eco_de_fogo_queima_varias_vezes",
	"test_piromante_prende_a_ressonancia_no_fogo",
	"test_criomante_dispara_na_esquiva",
	"test_tempestario_recarrega_mais_rapido",
	"test_convergencia_solta_dois_ecos",
	"test_grimorio_fortalece_os_ecos_e_e_so_do_mago",
	"test_medidor_diz_o_eco_em_texto",
	"test_lirios_completos_dao_bau_regional",
	"test_bolhas_avisam_antes_de_ferir",
	"test_lirios_murcham_sem_recompensa",
	"test_ambiente_e_som_do_brejo",
	"test_reliquia_regional_so_no_bau_da_regiao",
	"test_recompensas_da_regiao_no_perfil",
	"test_save_v2_migra_para_v3",
	"test_encontro_final_encerra_os_lirios",
]


func _mage(subclass: String = "", biome: String = "planicie") -> ClassMechanics:
	await _new_class_game("mago", biome)
	var mech: ClassMechanics = game.expansion.mechanics
	if subclass != "":
		game.expansion.loadout.choose_subclass(subclass)
		await _frames(2)
	return mech


func _fill(mech: ClassMechanics) -> void:
	mech.cooldown = 0.0
	mech.charge = mech.maximum()


func test_ressonancia_conta_golpes_por_elemento() -> void:
	var mech := await _mage()
	_check(mech.has_resonance(), "o Mago tem ressonância")
	game.arsenal.acquire(&"orbe_glacial")
	game._sync_weapons()
	for k in 5:
		mech.on_struck(&"orbe_glacial")
	for k in 2:
		mech.on_struck(&"cajado_de_brasas")
	mech.on_struck(&"hab:mago")  # a própria habilidade não conta
	_check(int(mech.resonance.get("gelo", 0)) == 5, "5 golpes de gelo: %s" % [mech.resonance])
	_check(int(mech.resonance.get("fogo", 0)) == 2, "2 golpes de fogo")
	_check(mech.resonant_elements() == ["gelo"], "eco dominante: gelo")
	_fill(mech)
	_check(mech.fire(game.player.global_position), "a Ruptura dispara")
	_check(int(mech.echoes.get("gelo", 0)) == 1, "saiu o eco de gelo")
	_check(mech.resonance.is_empty(), "a contagem zera")
	var w: Dictionary = game.expansion.skills.find(&"res:gelo")
	_check(not w.is_empty() and w.behavior == "nova", "eco de gelo é uma onda")


func test_eco_arcano_devolve_recurso() -> void:
	var mech := await _mage()
	_check(mech.resonant_elements() == ["arcano"], "sem golpes, o eco é arcano")
	_fill(mech)
	mech.fire(game.player.global_position)
	_check(_near(mech.charge, mech.maximum() * 0.3, 0.01), "devolve 30%% (%.2f)" % mech.charge)
	_check(int(mech.echoes.get("arcano", 0)) == 1, "eco arcano contado")


func test_eco_de_fogo_queima_varias_vezes() -> void:
	var mech := await _mage()
	_disable_bolt()
	for k in 3:
		mech.on_struck(&"cajado_de_brasas")
	var index := _spawn_still(1.5, 100000.0)
	_check(index >= 0, "alvo parado perto")
	_fill(mech)
	mech.fire(game.player.global_position)
	await _frames(int(60 * 3.5))
	var damage := float(game.expansion.skills.damage_by_weapon.get(&"res:fogo", 0.0))
	_check(damage > 9.0 * 3, "as brasas pulsaram várias vezes (%.0f de dano)" % damage)


func test_piromante_prende_a_ressonancia_no_fogo() -> void:
	var mech := await _mage("piromante")
	for k in 8:
		mech.on_struck(&"orbe_glacial")
	game.arsenal.acquire(&"orbe_glacial")
	_check(mech.resonant_elements()[0] == "fogo", "Piromante: sempre fogo primeiro")
	_check(int(mech.mechanic.get("ressonancia_repeticoes", 0)) == 10, "brasas duram o dobro")
	_check(mech.ability_name() == "Chuva de cinzas", "habilidade própria")


func test_criomante_dispara_na_esquiva() -> void:
	var mech := await _mage("criomante")
	_check(mech.fires_on_dodge(), "Criomante dispara na esquiva")
	mech.cooldown = 0.0
	mech.gain("abate", 999.0)
	await _frames(10)
	_check(mech.casts == 0 and mech.is_full(), "cheio, espera a esquiva")
	game.player.request_dodge(Vector3.FORWARD)
	await _frames(40)
	_check(mech.casts == 1, "a esquiva soltou a Nova glacial (%d)" % mech.casts)


func test_tempestario_recarrega_mais_rapido() -> void:
	var base := await _mage()
	var normal := float(base.mechanic.get("recarga", 10))
	var mech := await _mage("tempestario")
	_check(_near(float(mech.mechanic.recarga), 6.0), "recarga de 6 s (era %.0f)" % normal)
	_check(float(mech.mechanic.ganho.get("acerto", 0.0)) > 0.0, "golpes enchem a Sobrecarga")


func test_convergencia_solta_dois_ecos() -> void:
	var mech := await _mage()
	for id: StringName in [&"orbe_glacial", &"cetro_do_trovao"]:
		game.arsenal.acquire(id)
	game._sync_weapons()
	await _frames(2)
	var build: RunBuild = game.expansion.loadout.build
	_check(build.synergies.has("convergencia"), "Convergência ativa: %s" % [build.synergies])
	for k in 4:
		mech.on_struck(&"cetro_do_trovao")
	for k in 2:
		mech.on_struck(&"orbe_glacial")
	_check(
		mech.resonant_elements() == ["raio", "gelo"], "dois ecos: %s" % [mech.resonant_elements()]
	)
	_fill(mech)
	mech.fire(game.player.global_position)
	_check(mech.echoes.get("raio", 0) == 1 and mech.echoes.get("gelo", 0) == 1, "os dois saíram")


func test_grimorio_fortalece_os_ecos_e_e_so_do_mago() -> void:
	var mech := await _mage()
	var before := float(game.expansion.skills.find(&"res:gelo").raw.dano)
	_check(game.expansion.loadout.add_relic("grimorio_ressonante"), "o Mago recebe o Grimório")
	await _frames(2)
	var after := float(game.expansion.skills.find(&"res:gelo").raw.dano)
	_check(_near(after, before * 1.5, 0.05), "ecos +50%% (%.1f -> %.1f)" % [before, after])
	_fill(mech)
	mech.fire(game.player.global_position)
	_check(_near(mech.charge, mech.maximum() * 0.45, 0.01), "Refluxo devolve 45%")
	await _new_class_game("guerreiro")
	_check(not game.expansion.loadout.can_add_relic("grimorio_ressonante"), "não é do Guerreiro")


func test_medidor_diz_o_eco_em_texto() -> void:
	var mech := await _mage()
	for k in 3:
		mech.on_struck(&"cajado_de_brasas")
	await _frames(2)
	var footer: Control = game.hud.key_controls().rodape
	_check(_has_text(footer, "Fogo"), "o rodapé diz o próximo eco: Fogo")
	game.open_details()
	await _frames(2)
	_check(game.details.text().contains("Ressonância"), "detalhes explicam a ressonância")
	_check(game.details.text().contains("próximo eco: Fogo"), "e o próximo eco")


func _has_text(node: Node, text: String) -> bool:
	for child in node.find_children("*", "Label", true, false):
		if (child as Label).text.contains(text):
			return true
	return false


func _region() -> RegionEvent:
	return game.expansion.region


func test_lirios_completos_dao_bau_regional() -> void:
	await _mage("", "brejo")
	var region := _region()
	_check(region.is_enabled(), "o Brejo tem evento regional")
	region.start()
	_check(region.active and region.total == 4, "4 lírios")
	await _frames(2)
	_check(game.hud.event_text().contains("0/4"), "HUD: %s" % game.hud.event_text())
	var chests: WorldChests = game.expansion.chests
	var before := chests.count()
	for p in region.lily_positions().duplicate():
		game.player.global_position = p
		await _frames(2)
	_check(not region.active and region.completed == 1, "evento completo")
	_check(chests.count() == before + 1, "deixou um baú")
	_check(String(chests.chests.back().source) == "regiao", "baú regional")
	var offers: ChestOffers = game.expansion.chest_offers
	var ids := offers.prepare("raro", "regiao")
	var relics := ids.filter(
		func(id: StringName) -> bool: return offers.option(id).tipo == "reliquia"
	)
	_check(not relics.is_empty(), "o baú tem relíquia")
	_check(String(offers.option(relics[0]).valor) == "lirio_do_brejo", "a relíquia da região")
	_check(offers.title().begins_with("Baú regional"), "título do baú: %s" % offers.title())


func test_bolhas_avisam_antes_de_ferir() -> void:
	await _mage("", "brejo")
	var region := _region()
	game.player.invulnerable = false
	region.start()
	region._bubble_timer = 0.0
	await _frames(2)
	_check(game.effects.count > 0, "o aviso aparece no chão")
	var hp: float = game.player.hp
	var bubble: Dictionary = region._bubbles[0]
	game.player.global_position = bubble.pos
	region._bubble_timer = 99.0
	await _frames(20)
	_check(_near(game.player.hp, hp, 0.01), "antes do estouro, nada de dano")
	await _frames(60)
	_check(region.bubbles_popped >= 1, "a bolha estourou")
	_check(region.bubble_hits >= 1 and game.player.hp < hp, "quem fica dentro se fere")


func test_lirios_murcham_sem_recompensa() -> void:
	await _mage("", "brejo")
	var region := _region()
	var chests: WorldChests = game.expansion.chests
	var before := chests.count()
	region.start()
	region.time_left = 0.5
	region._bubble_timer = 99.0
	await _frames(45)
	_check(not region.active and region.failed == 1, "os lírios murcharam")
	_check(chests.count() == before, "sem baú")
	_check(game.hud.banner_text().contains("murcharam"), "aviso na tela")


func test_ambiente_e_som_do_brejo() -> void:
	await _mage("", "brejo")
	await _frames(3)
	var env: Environment = null
	for child in game.get_children():
		if child is WorldEnvironment:
			env = child.environment
	_check(env.fog_enabled, "neblina no Brejo")
	_check(game.sounds.ambience == &"brejo", "som ambiente do Brejo")
	_check(game.sounds.has_sound(&"sapo") and game.sounds.has_sound(&"bolha"), "sons novos")
	await _new_game()
	for child in game.get_children():
		if child is WorldEnvironment:
			env = child.environment
	_check(not env.fog_enabled, "arena original sem neblina")
	_check(not _region().is_enabled(), "arena original sem evento regional")
	_check(game.sounds.ambience == &"", "arena original sem som ambiente")


func test_reliquia_regional_so_no_bau_da_regiao() -> void:
	await _mage("", "brejo")
	var offers: ChestOffers = game.expansion.chest_offers
	offers.unlocked_relics = []
	var seen := false
	for k in 60:
		offers.prepare("lendario", "comum")
		for id: StringName in offers.options:
			if offers.option(id).tipo == "reliquia" and offers.option(id).valor == "lirio_do_brejo":
				seen = true
	_check(not seen, "baú comum não dá a relíquia da região")
	offers.unlocked_relics = ["lirio_do_brejo"]
	for k in 200:
		offers.prepare("lendario", "comum")
		for id: StringName in offers.options:
			if offers.option(id).tipo == "reliquia" and offers.option(id).valor == "lirio_do_brejo":
				seen = true
	_check(seen, "liberada no perfil, aparece em qualquer baú")


func test_recompensas_da_regiao_no_perfil() -> void:
	_delete_save()
	var meta := MetaProgress.load_from(TEST_SAVE)
	var summary := {"biome": "brejo", "region_events": 1, "region_relic": "lirio_do_brejo"}
	var report := RunRewards.apply(meta, summary)
	_check(report.region_first and report.region_ecos == 20, "primeira vez: +20 Ecos")
	_check(meta.ecos == 20, "Ecos somados (%d)" % meta.ecos)
	_check(report.region_unlock == "", "sem vitória, nada liberado")
	summary["won"] = true
	report = RunRewards.apply(meta, summary)
	_check(not report.region_first, "a segunda vez não paga de novo")
	_check(meta.profile.counter("regiao_brejo") == 2, "contador da região")
	_check(report.region_unlock == "lirio_do_brejo", "vencer o chefe libera a relíquia")
	_check(meta.profile.is_unlocked("reliquias_liberadas", "lirio_do_brejo"), "salva no perfil")
	_check(meta.save(), "salvou")
	var again := MetaProgress.load_from(TEST_SAVE)
	_check(again.profile.is_unlocked("reliquias_liberadas", "lirio_do_brejo"), "lido de volta")
	_delete_save()


func test_save_v2_migra_para_v3() -> void:
	_delete_save()
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	var old := {
		"versao": 2,
		"ecos": 77,
		"melhorias": {"vigor_ancestral": 2},
		"perfil": {"classes": ["mago", "guerreiro"], "maestria": {"mago": 250}},
	}
	file.store_string(JSON.stringify(old))
	file.close()
	var meta := MetaProgress.load_from(TEST_SAVE)
	_check(meta.load_note == "migrado de 2", "migrou (%s)" % meta.load_note)
	_check(meta.ecos == 77, "Ecos mantidos")
	_check(meta.level_of(MetaProgress.VIGOR) == 2, "melhoria mantida")
	_check(meta.profile.mastery_xp("mago") == 250, "maestria mantida")
	_check(meta.profile.data.reliquias_liberadas == [], "lista nova vazia")
	_check(meta.save(), "salvou")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	_check(int(data.versao) == 3, "agora versão 3")
	_delete_save()


func test_encontro_final_encerra_os_lirios() -> void:
	await _mage("", "brejo")
	var region := _region()
	region.start()
	game.start_encounter()
	await _frames(2)
	_check(not region.active, "no encontro final não há lírios")
	_check(region.lily_positions().is_empty(), "lírios somem")
	_check(game.hud.banner_text().contains("Matriarca do lodo"), "aviso com o nome do chefe")
