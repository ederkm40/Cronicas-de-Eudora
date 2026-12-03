class_name RunExpansion
extends Node
## Liga à partida os sistemas da expansão, sem inchar o main.gd: classe e subclasse
## (RunLoadout), armas de dados (SkillRuntime), baús (WorldChests e ChestOffers), bioma
## (chão, inimigos, obstáculos, perigos, chefe), dificuldade e maldições, cosmético e o
## fim de partida (RunRewards: missão, maestria, bestiário, conquistas, equipamento).

var game: Node  ## main.gd
var setup: RunSetup
var loadout: RunLoadout
var skills: SkillRuntime
var chests: WorldChests
var chest_offers: ChestOffers
var chest_panel: LevelUpPanel
var obstacles: WorldObstacles
var biome := {}
var boss_variant := {}
var mods := {}
var last_report := {}
var _pending_chests: Array[Dictionary] = []
var _kills_by_id := {}
var _refreshing := false


## Arma inicial da partida: a da classe, ou o Raio arcano sem classe.
static func starting_weapon(p_setup: RunSetup) -> StringName:
	var data := ContentDB.entry("classes", String(p_setup.class_id))
	return StringName(data.arma_inicial) if not data.is_empty() else WeaponCatalog.BOLT


## Monta tudo. Chamado pelo main depois de criar jogador, inimigos, armas e ofertas.
func build(p_game: Node, ui: CanvasLayer) -> void:
	game = p_game
	setup = game.setup
	mods = setup.modifiers()
	var meta: MetaProgress = game.meta
	var profile := meta.profile
	skills = SkillRuntime.new()
	skills.name = "ArmasDeDados"
	skills.player = game.player
	skills.enemies = game.enemies
	skills.effects = game.effects
	game.add_child(skills)
	loadout = RunLoadout.new()
	loadout.name = "Equipamento"
	loadout.player = game.player
	loadout.enemies = game.enemies
	loadout.skills = skills
	loadout.arsenal = game.arsenal
	loadout.progression = game.progression
	loadout.profile = profile
	game.add_child(loadout)
	var equipment := Equipment.equipped_stats(profile.equipped_items())
	loadout.setup(String(setup.character_id), String(setup.class_id), {}, equipment)
	skills.sheet = loadout.sheet
	game.upgrades.sheet = loadout.sheet
	game.upgrades.skills = skills
	loadout.sheet.changed.connect(_on_sheet_changed)
	if loadout.has_class():
		game.arsenal.max_slots = 6
		game.offers.data_pool = true
	game.offers.loadout = loadout
	_build_chests(ui)
	# Sem classe, a partida é a original: nenhum baú (nem do tempo, nem da fenda, nem do chefe).
	chests.enabled = loadout.has_class()
	_apply_biome()
	_apply_modifiers()
	_apply_cosmetic(profile)
	game.player.dodged.connect(func(_d: Vector3) -> void: loadout.on_dodged())
	game.player.damaged.connect(func(amount: float, _s: String) -> void: loadout.on_damaged(amount))
	loadout.subclass_chosen.connect(_on_subclass_chosen)
	loadout.relic_added.connect(_on_relic)


func _build_chests(ui: CanvasLayer) -> void:
	chest_offers = ChestOffers.new(game.upgrades, game.arsenal, game.player)
	chest_offers.loadout = loadout
	chest_offers.data_pool = game.offers.data_pool
	chest_offers.luck = loadout.sheet.value("sorte")
	chests = WorldChests.new()
	chests.name = "Baus"
	chests.player = game.player
	chests.effects = game.effects
	chests.offers = chest_offers
	chests.interval_multiplier = 1.0 / maxf(0.25, float(mods.get("baus", 1.0)))
	game.add_child(chests)
	chests.chest_opened.connect(_on_chest_opened)
	chest_panel = LevelUpPanel.new()
	chest_panel.name = "PainelDoBau"
	ui.add_child(chest_panel)
	chest_panel.chosen.connect(_on_chest_chosen)


func _apply_biome() -> void:
	biome = ContentDB.entry("biomas", String(setup.biome_id))
	if biome.is_empty():
		biome = ContentDB.entry("biomas", "planicie")
	var kinds := PackedInt32Array()
	for enemy_id: String in biome.get("inimigos", []):
		var kind := EnemyTypes.kind_by_id(enemy_id)
		if kind >= 0:
			kinds.append(kind)
	EnemyTypes.biome_kinds = kinds
	obstacles = WorldObstacles.new()
	obstacles.name = "Obstaculos"
	obstacles.player = game.player
	# Sem classe, na Planície, a arena é a original: sem obstáculos, perigos nem altares, e
	# sem gastar o gerador aleatório global (isso mudaria hordas e ofertas da partida).
	if not is_original_arena():
		obstacles.setup(biome, randi())
	game.add_child(obstacles)
	obstacles.altar_used.connect(
		func(_p: Vector3) -> void: game.hud.show_banner("Altar: +30% de vida", 2.0)
	)
	var boss_info := EnemyTypes.info(EnemyTypes.CHEFE)
	boss_variant = ContentDB.entry("chefes", String(biome.get("chefe", "sentinela_do_eco")))
	if boss_variant.is_empty():
		return
	boss_info["name"] = String(boss_variant.nome)
	boss_info["color"] = Color.html(String(boss_variant.cor))
	var resist := {}
	for e: String in boss_variant.get("resistencias", {}):
		resist[e] = float(boss_variant.resistencias[e])
	for e: String in boss_variant.get("vulnerabilidades", {}):
		resist[e] = float(resist.get(e, 0.0)) - float(boss_variant.vulnerabilidades[e])
	boss_info["resist"] = resist
	var boss: BossController = game.boss
	boss.max_hp *= float(boss_variant.get("vida", 1.0)) * float(mods.get("vida_inimigos", 1.0))
	var order: Array = []
	for attack: String in boss_variant.get("ataques", []):
		if BossController.ATTACK_IDS.has(attack):
			order.append(BossController.ATTACK_IDS[attack])
	if not order.is_empty():
		boss.attack_order = order


## Partida sem classe na Planície: o jogo original, sem nada da expansão no mundo.
func is_original_arena() -> bool:
	return not loadout.has_class() and String(biome.get("id", "")) == "planicie"


## Cores do chão do bioma (o main chama depois de criar o chão). Na arena original, o chão
## continua o de sempre.
func paint_ground(ground: MeshInstance3D) -> void:
	if is_original_arena():
		return
	var colors: Array = biome.get("chao", [])
	if ground == null or colors.size() < 2 or not (ground.material_override is ShaderMaterial):
		return
	var material: ShaderMaterial = ground.material_override
	material.set_shader_parameter("base_color", Color.html(String(colors[0])))
	material.set_shader_parameter("line_color", Color.html(String(colors[1])))


func _apply_modifiers() -> void:
	var enemies: EnemyManager = game.enemies
	enemies.hp_multiplier = float(mods.vida_inimigos)
	enemies.damage_multiplier = float(mods.dano_inimigos)
	enemies.amount_multiplier = float(mods.quantidade)
	enemies.base_speed *= float(mods.velocidade_inimigos)
	game.upgrades.meta_hp_multiplier *= maxf(0.25, float(mods.vida_jogador))
	game.orbs.magnet_radius *= maxf(0.2, float(mods.ima)) * (1.0 + loadout.sheet.value("ima"))
	game.director.elite_interval /= maxf(0.25, float(mods.elites))


func _apply_cosmetic(profile: PlayerProfile) -> void:
	var cosmetic := ContentDB.entry("cosmeticos", String(profile.data.cosmetico))
	if cosmetic.get("tipo", "") == "cor":
		game.player.body_color = Color.html(String(cosmetic.cor))


## Sincroniza as armas de dados com o Arsenal e liga/desliga o Raio arcano.
func sync_weapons() -> void:
	var list: Array = []
	for id in game.arsenal.owned_ids():
		if WeaponCatalog.is_data_weapon(id):
			list.append(
				{"id": id, "level": game.arsenal.level(id), "evolved": game.arsenal.is_evolved(id)}
			)
	skills.set_weapons(list)
	var bolt: bool = game.arsenal.owns(WeaponCatalog.BOLT)
	game.weapon.set_process(bolt)
	game.weapon.visible = bolt


func _on_sheet_changed() -> void:
	if _refreshing:
		return
	_refreshing = true
	loadout.apply_to_combat()
	game.upgrades.refresh(game.player, game.weapon)
	_refreshing = false


func on_enemy_killed(where: Vector3, kind: int) -> void:
	loadout.on_enemy_killed(where)
	var id := String(EnemyTypes.info(kind).id)
	_kills_by_id[id] = int(_kills_by_id.get(id, 0)) + 1


func on_rift_completed(where: Vector3) -> void:
	if not loadout.has_class():
		return
	chests.spawn(where + Vector3(1.5, 0, 0), chest_offers.roll_rarity(2), "evento")


func on_boss_died(where: Vector3) -> void:
	if not loadout.has_class():
		return
	chests.spawn(where, "lendario", "chefe")
	chest_offers.items_found.append(Equipment.roll_item(chest_offers.rng, chest_offers.luck, 2))


func _on_chest_opened(rarity: String, source: String) -> void:
	_pending_chests.append({"rarity": rarity, "source": source})


func _process(_delta: float) -> void:
	if _pending_chests.is_empty() or game.is_over() or game.get_tree().paused:
		return
	if game.level_up_panel.is_open() or game.progression.pending_level_ups > 0:
		return  # o level-up vem antes; o baú espera a vez
	var chest: Dictionary = _pending_chests.pop_front()
	chest_offers.luck = loadout.sheet.value("sorte")
	var ids := chest_offers.prepare(String(chest.rarity), String(chest.source))
	game.get_tree().paused = true
	game.joystick.set_enabled(false)
	chest_panel.open(game.progression.level, ids, chest_offers)
	game.sounds.play(&"evolucao")


## Baús já tocados que ainda esperam a vez de abrir (o level-up vem antes).
func pending_chests() -> int:
	return _pending_chests.size()


func _on_chest_chosen(id: StringName) -> void:
	chest_offers.apply(id, game.player, game.weapon)
	game._sync_weapons()
	chest_panel.close()
	game.get_tree().paused = false
	game.joystick.set_enabled(true)


func _on_subclass_chosen(id: String) -> void:
	game.hud.show_banner("Subclasse: %s!" % RunLoadout.subclass_data(id).nome, 2.5)


func _on_relic(id: String) -> void:
	game.hud.show_banner("Relíquia: %s" % ContentDB.entry("reliquias", id).nome, 2.0)


## Fim de partida: resumo para o perfil e linhas extras da tela de resultados.
func finish(won: bool, elapsed: float, kills: int) -> void:
	var meta: MetaProgress = game.meta
	var bonus := int(round(float(game.ecos_earned) * (float(mods.get("recompensa", 1.0)) - 1.0)))
	meta.ecos += maxi(bonus, -game.ecos_earned) + chest_offers.ecos_found
	var summary := {
		"seconds": elapsed,
		"kills": kills,
		"won": won,
		"class_id": loadout.class_id,
		"biome": String(biome.get("id", "planicie")),
		"difficulty": String(setup.difficulty_id),
		"curses": setup.curses,
		"reactions": game.enemies.combat.reactions_total,
		"evolutions": game.stats.evolutions,
		"chests": chest_offers.opened,
		"legendary_chests": chest_offers.legendary_opened,
		"elites": game.stats.elites_killed,
		"weapons": game.arsenal.owned_ids().size(),
		"relics": loadout.relics.size(),
		"level_with_hp": game.progression.level >= 15 and game.player.hp > game.player.max_hp * 0.5,
		"kills_by_kind": _kills_by_id,
		"items": chest_offers.items_found,
		"mission": String(setup.mission_id),
		"ecos": game.ecos_earned,
	}
	last_report = RunRewards.apply(meta, summary)


func extra_lines() -> Array:
	var lines: Array = []
	if loadout.has_class():
		var name := String(RunLoadout.class_data(loadout.class_id).nome)
		if loadout.subclass_id != "":
			name += " · " + String(RunLoadout.subclass_data(loadout.subclass_id).nome)
		lines.append(["Classe", name])
	lines.append(["Bioma", String(biome.get("nome", ""))])
	lines.append(["Reações elementais", str(game.enemies.combat.reactions_total)])
	lines.append(["Baús abertos", str(chest_offers.opened)])
	lines.append(["Relíquias", str(loadout.relics.size())])
	if last_report.get("mission", false):
		lines.append(["Missão concluída", "+%d Ecos" % int(last_report.mission_ecos)])
	if int(last_report.get("items", 0)) > 0:
		lines.append(["Equipamentos guardados", str(last_report.items)])
	for a: String in last_report.get("achievements", []):
		lines.append(["Conquista", String(ContentDB.entry("conquistas", a).nome)])
	return lines
