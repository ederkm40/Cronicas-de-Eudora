extends "res://tests/suites/base.gd"
## 0.6-alpha: builds e recompensas. Sinergias (avaliação, ficha, dica no cartão, ganho de
## carga), essências de elite (limite, atributos, efeitos), baú de elite (três escolhas de
## natureza diferente, raridade pelo risco, só com classe) e o espaçamento dos baús do tempo.

const TESTS := [
	"test_sinergias_pela_composicao_da_build",
	"test_sinergia_entra_na_ficha_e_avisa",
	"test_cartao_de_arma_mostra_a_sinergia",
	"test_cartao_da_subclasse_mostra_a_especializacao",
	"test_sinergia_acelera_o_recurso_da_classe",
	"test_elite_deixa_bau_de_elite",
	"test_bau_de_elite_tem_tres_escolhas_diferentes",
	"test_essencia_aplica_atributos_e_limite",
	"test_eco_da_elite_quando_as_essencias_acabam",
	"test_raridade_do_bau_de_elite_pelo_risco",
	"test_essencia_com_efeito_na_esquiva",
	"test_sem_classe_elite_nao_deixa_bau",
	"test_baus_do_tempo_mais_espacados_com_classe",
	"test_resultados_mostram_a_build",
]


func _build(class_id: String, weapons: Array, extra: Dictionary = {}) -> Dictionary:
	var list: Array = []
	for w: String in weapons:
		list.append({"id": w, "evolved": false})
	var b := {
		"class_id": class_id, "subclass_id": "", "weapons": list, "relics": [], "essences": []
	}
	b.merge(extra, true)
	return b


func test_sinergias_pela_composicao_da_build() -> void:
	var fire := _build("mago", ["cajado_de_brasas", "chuva_de_fogo"])
	_check(BuildSynergies.active(fire).has("inferno"), "duas armas de fogo: Inferno")
	_check(
		not BuildSynergies.active(_build("mago", ["cajado_de_brasas"])).has("inferno"),
		"uma só não basta"
	)
	var steam := _build("mago", ["cajado_de_brasas", "jato_de_agua"])
	_check(BuildSynergies.active(steam).has("vapor"), "fogo + água: Vapor")
	var holy := _build("guerreiro", ["raio_de_luz", "julgamento"])
	_check(not BuildSynergies.active(holy).has("luz_sagrada"), "Luz sagrada pede Clérigo/Paladino")
	holy.class_id = "paladino"
	_check(BuildSynergies.active(holy).has("luz_sagrada"), "Paladino com duas de luz: Luz sagrada")
	var relics := _build("mago", [], {"relics": ["a", "b", "c"]})
	_check(BuildSynergies.active(relics).has("colecionador"), "três relíquias: Colecionador")
	var evolved := _build("mago", ["cajado_de_brasas"])
	evolved.weapons[0].evolved = true
	_check(BuildSynergies.active(evolved).has("evoluido"), "uma evolução: Arma lendária")
	_check(
		(
			BuildSynergies.would_activate("chuva_de_fogo", _build("mago", ["cajado_de_brasas"]))
			== ["inferno"]
		),
		"prevê a sinergia que a arma ativaria"
	)
	_check(
		BuildSynergies.missing_text(BuildSynergies.data("inferno"), _build("mago", [])).contains(
			"2"
		),
		"diz o que falta"
	)


func test_sinergia_entra_na_ficha_e_avisa() -> void:
	await _new_class_game("mago")
	var loadout: RunLoadout = game.expansion.loadout
	var before := loadout.sheet.value("dano_fogo")
	game.apply_offer(&"chuva_de_fogo")
	await _frames(2)
	_check(loadout.build.synergies.has("inferno"), "Inferno ativa")
	_check(_near(loadout.sheet.value("dano_fogo") - before, 0.15), "+15% de fogo na ficha")
	_check(game.hud.banner_text().contains("Inferno"), "aviso na tela")


func test_cartao_de_arma_mostra_a_sinergia() -> void:
	await _new_class_game("mago")
	var detail: String = game.offers.detail_of(&"chuva_de_fogo")
	_check(detail.contains("ativa: Inferno"), "o cartão diz que ativa o Inferno: " + detail)
	_check(
		not game.offers.detail_of(&"pilar_de_terra").contains("ativa"), "sem sinergia, sem aviso"
	)


func test_cartao_da_subclasse_mostra_a_especializacao() -> void:
	await _new_class_game("mago")
	var detail: String = game.offers.detail_of(&"subclasse:piromante")
	_check(detail.contains("Chuva de cinzas"), "o cartão nomeia a especialização")
	_check(detail.contains("Assinatura"), "e a arma de assinatura")


func test_sinergia_acelera_o_recurso_da_classe() -> void:
	await _new_class_game("necromante")
	var mech: ClassMechanics = game.expansion.mechanics
	mech.on_enemy_killed()
	var base := mech.charge
	mech.charge = 0.0
	game.apply_offer(&"lobos_espirituais")
	await _frames(2)
	_check(game.expansion.loadout.build.synergies.has("pacto_das_almas"), "Pacto das almas ativa")
	mech.on_enemy_killed()
	_check(_near(mech.charge, base + 0.3), "cada abate rende +0,3 de Almas")


func _kill_elite(modifier: int) -> void:
	var index: int = game.enemies.spawn_at(_enemy_point(3.0), 10.0, EnemyTypes.COMUM, modifier)
	game.enemies.damage(index, 99999.0, &"teste")
	await _frames(2)


func test_elite_deixa_bau_de_elite() -> void:
	await _new_class_game("guerreiro")
	game.player.invulnerable = true
	var chests: WorldChests = game.expansion.chests
	var before := chests.count()
	await _kill_elite(EnemyTypes.VELOZ)
	_check(chests.count() == before + 1, "o elite deixou um baú")
	_check(String(chests.chests.back().source) == "elite_veloz", "baú de elite veloz")


func test_bau_de_elite_tem_tres_escolhas_diferentes() -> void:
	await _new_class_game("guerreiro")
	var offers: ChestOffers = game.expansion.chest_offers
	var ids := offers.prepare("raro", "elite_blindado")
	var kinds: Array[String] = []
	for id in ids:
		kinds.append(String(offers.option(id).tipo))
	_check(ids.size() == 3, "três escolhas")
	_check(
		kinds == ["essencia", "arma", "equipamento"], "essência, arma e equipamento: %s" % [kinds]
	)
	var essence := String(offers.option(ids[0]).valor)
	_check(ContentDB.entry("essencias", essence).elite == "blindado", "essência do tipo do elite")
	_check(offers.tag_of(ids[0]).begins_with("BAÚ DE ELITE"), "cartão identifica o baú de elite")
	_check(offers.detail_of(ids[0]) != "", "cartão mostra os atributos da essência")


func test_essencia_aplica_atributos_e_limite() -> void:
	await _new_class_game("guerreiro")
	var loadout: RunLoadout = game.expansion.loadout
	var armor := loadout.sheet.value("armadura")
	_check(loadout.build.add_essence("essencia_da_couraca"), "pegou a Couraça")
	_check(_near(loadout.sheet.value("armadura") - armor, 4.0), "+4 de armadura")
	_check(not loadout.build.add_essence("essencia_da_couraca"), "não repete")
	loadout.build.add_essence("essencia_da_pressa")
	loadout.build.add_essence("essencia_do_eco")
	_check(not loadout.build.add_essence("essencia_do_espinho"), "limite de 3")
	_check(loadout.build.synergies.has("cacador_de_elites"), "três essências: Caçador de elites")


func test_eco_da_elite_quando_as_essencias_acabam() -> void:
	await _new_class_game("guerreiro")
	var loadout: RunLoadout = game.expansion.loadout
	loadout.build.add_essence("essencia_da_couraca")
	loadout.build.add_essence("essencia_do_espinho")
	var offers: ChestOffers = game.expansion.chest_offers
	var ids := offers.prepare("raro", "elite_blindado")
	_check(String(offers.option(ids[0]).tipo) == "carga", "sem essência de blindado: Eco da elite")
	game.player.invulnerable = true
	offers.apply(ids[0], game.player, game.weapon)
	_check(game.expansion.mechanics.casts == 1, "o Eco da elite dispara a habilidade da classe")


func test_raridade_do_bau_de_elite_pelo_risco() -> void:
	await _new_class_game("guerreiro")
	var offers: ChestOffers = game.expansion.chest_offers
	offers.reward_multiplier = 1.0
	_check(offers.elite_rarity() == "raro", "Viajante: raro")
	offers.reward_multiplier = 1.6
	_check(offers.elite_rarity() == "epico", "Lenda: épico")
	var run := RunSetup.new()
	run.class_id = &"guerreiro"
	run.difficulty_id = &"lenda"
	RunSetup.current = run
	await _new_game()
	RunSetup.current = null
	_check(game.expansion.chest_offers.elite_rarity() == "epico", "a dificuldade chega ao baú")


func test_essencia_com_efeito_na_esquiva() -> void:
	await _new_class_game("assassino")
	game.player.invulnerable = true
	var loadout: RunLoadout = game.expansion.loadout
	loadout.build.add_essence("essencia_do_relampago")
	game.enemies.spawn_at(_enemy_point(1.5), 5000.0)
	game.player.request_dodge(Vector3.LEFT)
	await _frames(3)
	var mech: ClassMechanics = game.expansion.mechanics
	var fired := 0
	for id: StringName in mech.effect_casts:
		fired += int(mech.effect_casts[id])
	_check(fired >= 1, "a esquiva soltou o relâmpago")


func test_sem_classe_elite_nao_deixa_bau() -> void:
	await _new_game()
	game.player.invulnerable = true
	await _kill_elite(EnemyTypes.GERADOR)
	_check(game.expansion.chests.count() == 0, "sem classe, nenhum baú de elite")
	_check(game.stats.elites_killed == 1, "o elite morreu (recompensa original: orbes e cura)")


func test_baus_do_tempo_mais_espacados_com_classe() -> void:
	await _new_class_game("guerreiro")
	_check(
		_near(game.expansion.chests.interval, RunExpansion.CLASS_CHEST_INTERVAL),
		"baú do tempo a cada 120 s (era 75)"
	)


func test_resultados_mostram_a_build() -> void:
	await _new_class_game("mago")
	game.apply_offer(&"chuva_de_fogo")
	game.expansion.loadout.build.add_essence("essencia_da_pressa")
	await _frames(2)
	var labels: Array[String] = []
	for line: Array in game.expansion.extra_lines():
		labels.append(String(line[0]))
	_check(labels.has("Ruptura arcana"), "usos da habilidade da classe")
	_check(labels.has("Sinergias"), "sinergias ativas")
	_check(labels.has("Essências de elite"), "essências")
