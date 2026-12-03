extends "res://tests/suites/base.gd"
## Baús, raridades, relíquias e equipamento persistente.

const TESTS := [
	"test_raridade_dos_baus_segue_os_pesos",
	"test_sorte_melhora_a_raridade",
	"test_bau_oferece_tres_opcoes",
	"test_bau_no_chao_abre_ao_encostar",
	"test_reliquia_soma_atributos_e_tem_limite",
	"test_equipamento_gerado_tem_afixos",
	"test_conjunto_da_bonus_por_pecas",
	"test_inventario_equipar_e_reciclar",
	"test_equipamento_entra_na_ficha_da_partida",
	"test_chefe_deixa_bau_lendario_e_item",
	"test_bau_e_level_up_juntos_um_de_cada_vez",
	"test_partida_sem_classe_nao_tem_baus",
]


func _offers() -> ChestOffers:
	var upgrades := Upgrades.new()
	var offers := ChestOffers.new(upgrades, Arsenal.new(), null)
	offers.rng.seed = 42
	return offers


func test_raridade_dos_baus_segue_os_pesos() -> void:
	var offers := _offers()
	var counts := {"comum": 0, "raro": 0, "epico": 0, "lendario": 0}
	for n in 4000:
		counts[offers.roll_rarity()] += 1
	_check(counts.comum > 2200 and counts.comum < 2750, "comum ~62%% (%d)" % counts.comum)
	_check(counts.raro > 850 and counts.raro < 1250, "raro ~26%% (%d)" % counts.raro)
	_check(counts.epico > 250 and counts.epico < 520, "épico ~9,5%% (%d)" % counts.epico)
	_check(counts.lendario > 40 and counts.lendario < 170, "lendário ~2,5%% (%d)" % counts.lendario)
	var ok := true
	for n in 300:
		ok = ok and offers.roll_rarity(2) in ["epico", "lendario"]
	_check(ok, "raridade mínima sempre respeitada")


func test_sorte_melhora_a_raridade() -> void:
	var plain := _offers()
	var lucky := _offers()
	lucky.luck = 1.0
	var a := 0
	var b := 0
	for n in 3000:
		a += 1 if plain.roll_rarity() == "lendario" else 0
		b += 1 if lucky.roll_rarity() == "lendario" else 0
	_check(b > a * 3, "sorte 100%%: muito mais lendários (%d > %d)" % [b, a])


func test_bau_oferece_tres_opcoes() -> void:
	await _new_class_game("mago")
	var offers: ChestOffers = game.expansion.chest_offers
	var ids := offers.prepare("epico", "comum")
	_check(ids.size() == 3, "três opções")
	var kinds := []
	for id in ids:
		kinds.append(offers.option(id).tipo)
		_check(offers.name_of(id) != "" and offers.tag_of(id).begins_with("BAÚ ÉPICO"), "cartão")
	_check(kinds.has("reliquia") and kinds.has("equipamento"), "épico traz relíquia e equipamento")
	_check(offers.apply(ids[kinds.find("reliquia")], game.player, game.weapon), "relíquia aplicada")
	_check(game.expansion.loadout.relics.size() == 1, "uma relíquia")


func test_bau_no_chao_abre_ao_encostar() -> void:
	await _new_class_game("mago")
	var chests: WorldChests = game.expansion.chests
	chests.spawn(game.player.global_position + Vector3(0.5, 0, 0), "raro", "comum")
	await _frames(3)
	_check(chests.count() == 0, "o baú abriu")
	_check(game.expansion.chest_panel.is_open() and game.get_tree().paused, "painel do baú aberto")
	while game.expansion.chest_panel.is_locked():
		await process_frame
	game.expansion.chest_panel.choose(0)
	await _frames(2)
	_check(not game.get_tree().paused, "a partida continua")
	_check(game.expansion.chest_offers.opened == 1, "baú contado")


func test_reliquia_soma_atributos_e_tem_limite() -> void:
	await _new_class_game("guerreiro")
	var loadout: RunLoadout = game.expansion.loadout
	_check(loadout.add_relic("selo_do_guardiao"), "relíquia 1")
	_check(_near(loadout.sheet.value("escudo"), 25.0), "Selo: +25 de escudo")
	_check(not loadout.add_relic("selo_do_guardiao"), "sem repetir")
	loadout.add_relic("pena_do_vento")
	loadout.add_relic("calice_rubro")
	_check(not loadout.add_relic("dente_do_lobo"), "limite de 3 relíquias")
	_check(loadout.profile.is_unlocked("reliquias_vistas", "pena_do_vento"), "coleção registra")


func test_equipamento_gerado_tem_afixos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var all_ok := true
	for n in 50:
		var item := Equipment.roll_item(rng, 0.0, 2)
		all_ok = all_ok and Equipment.rarity_index(item.raridade) >= 2
		if item.unico == "":
			all_ok = all_ok and item.afixos.size() == int(Equipment.rarity(item.raridade).afixos)
		all_ok = all_ok and not Equipment.stats_of(item).is_empty()
	_check(all_ok, "raridade mínima, afixos pela raridade e atributos")
	var item := {
		"espaco": "anel", "raridade": "raro", "afixos": ["feroz"], "unico": "", "conjunto": ""
	}
	var stats := Equipment.stats_of(item)
	_check(_near(float(stats.critico), 0.03 * 1.3), "base do anel x poder do raro")
	_check(_near(float(stats.dano), 0.04 * 1.3), "afixo feroz x poder")


func test_conjunto_da_bonus_por_pecas() -> void:
	var a := {
		"espaco": "armadura",
		"raridade": "lendario",
		"unico": "couraca_da_vigilia",
		"conjunto": "vigilia"
	}
	var b := {
		"espaco": "elmo", "raridade": "lendario", "unico": "elmo_da_vigilia", "conjunto": "vigilia"
	}
	var c := {
		"espaco": "amuleto",
		"raridade": "lendario",
		"unico": "escudo_da_vigilia",
		"conjunto": "vigilia"
	}
	var two := Equipment.equipped_stats([a, b])
	_check(_near(float(two.armadura), 6.0 + 2.0 + 4.0), "2 peças: +4 de armadura do conjunto")
	var three := Equipment.equipped_stats([a, b, c])
	_check(_near(float(three.escudo), 20.0 + 30.0), "3 peças: +30 de escudo")


func test_inventario_equipar_e_reciclar() -> void:
	var profile := PlayerProfile.from_dict({})
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	_check(profile.add_item(Equipment.roll_item(rng, 0.0, 0, "anel")), "guardou")
	_check(profile.add_item(Equipment.roll_item(rng, 0.0, 0, "anel")), "guardou outro")
	var first := int(profile.items()[0].uid)
	var second := int(profile.items()[1].uid)
	_check(first != second, "uids diferentes")
	_check(profile.equip(first) and profile.equipped_items().size() == 1, "equipou")
	_check(profile.equip(second) and int(profile.data.equipado.anel) == second, "substituiu")
	var value := profile.salvage(second)
	_check(value >= 2 and profile.equipped_items().is_empty(), "reciclou e desequipou")
	_check(profile.items().size() == 1, "um item restante")


func test_equipamento_entra_na_ficha_da_partida() -> void:
	_delete_save()
	var meta := MetaProgress.load_from(TEST_SAVE)
	var item := {
		"espaco": "armadura",
		"raridade": "lendario",
		"unico": "couraca_da_vigilia",
		"conjunto": "vigilia",
		"afixos": []
	}
	meta.profile.add_item(item)
	meta.profile.equip(int(meta.profile.items()[0].uid))
	meta.save()
	var run := RunSetup.new()
	run.class_id = &"guerreiro"
	RunSetup.current = run
	await _new_game(false, true)
	RunSetup.current = null
	var sheet: StatSheet = game.expansion.loadout.sheet
	_check(
		_near(float(sheet.source("equipamento").get("armadura", 0.0)), 6.0),
		"armadura do equipamento"
	)


func test_chefe_deixa_bau_lendario_e_item() -> void:
	await _new_class_game("mago")
	game.expansion.on_boss_died(_enemy_point(4.0))
	_check(game.expansion.chests.chests.back().rarity == "lendario", "baú lendário do chefe")
	_check(game.expansion.chest_offers.items_found.size() == 1, "item garantido")


## Baú e level-up no mesmo quadro: o level-up vem primeiro, o baú espera, e a partida só
## continua depois dos dois.
func test_bau_e_level_up_juntos_um_de_cada_vez() -> void:
	await _new_class_game("mago")
	var chest_panel: LevelUpPanel = game.expansion.chest_panel
	game.expansion.chests.spawn(game.player.global_position + Vector3(0.3, 0, 0), "raro", "comum")
	_grant_level()
	await _frames(3)
	_check(game.level_up_panel.is_open(), "level-up aberto primeiro")
	_check(not chest_panel.is_open(), "o baú espera a vez")
	while game.level_up_panel.is_locked():
		await process_frame
	game.level_up_panel.choose(0)
	await _frames(3)
	_check(chest_panel.is_open() and game.get_tree().paused, "depois abre o baú")
	_check(not game.level_up_panel.is_open(), "sem os dois painéis ao mesmo tempo")
	while chest_panel.is_locked():
		await process_frame
	chest_panel.choose(0)
	await _frames(2)
	_check(not game.get_tree().paused, "a partida continua depois dos dois")


## Sem classe, a partida é a original: nenhum baú do tempo, da Fenda do Eco ou do chefe, e
## (na Planície) nenhum obstáculo. As simulações de equilíbrio dão o mesmo resultado do main
## de antes da expansão (relatório da correção).
## (O CI do main falhou porque um baú abria na partida sem classe e ninguém o escolhia.)
func test_partida_sem_classe_nao_tem_baus() -> void:
	await _new_game()
	var expansion: RunExpansion = game.expansion
	_check(not expansion.chests.enabled, "baús do tempo desligados")
	await _frames(3)
	expansion.on_rift_completed(game.player.global_position)
	expansion.on_boss_died(game.player.global_position)
	await _frames(3)
	_check(expansion.chests.count() == 0, "fenda e chefe não deixam baú")
	_check(expansion.pending_chests() == 0, "nenhum baú esperando")
	_check(not expansion.chest_panel.is_open(), "painel do baú fechado")
	_check(expansion.chest_offers.items_found.is_empty(), "o chefe não deixa equipamento")
	_check(not game.get_tree().paused, "a partida não pausa")
	_check(expansion.is_original_arena(), "sem classe na Planície: arena original")
	await _frames(30)
	_check(expansion.obstacles.obstacle_count() == 0, "arena original sem obstáculos")
	await _new_class_game("mago")
	_check(game.expansion.chests.enabled, "com classe, os baús continuam")
	_check(not game.expansion.is_original_arena(), "com classe, o mundo da expansão")
	await _frames(30)
	_check(game.expansion.obstacles.obstacle_count() > 0, "com classe, a Planície tem obstáculos")
