class_name RunExpansion
extends Node
## Liga à partida os sistemas da expansão, sem inchar o main.gd: classe e subclasse
## (RunLoadout), armas de dados (SkillRuntime), baús (WorldChests e ChestOffers), bioma
## (chão, inimigos, obstáculos, perigos, chefe), dificuldade e maldições, cosmético e o
## fim de partida (RunRewards: missão, maestria, bestiário, conquistas, equipamento).
## 0.6-alpha: mecânica da classe (ClassMechanics), sinergias e essências (RunBuild) e o baú
## de elite (todo elite derrotado deixa um, com essência, arma e equipamento).

const CLASS_CHEST_INTERVAL := 120.0  ## Com a recompensa de elite, baús do tempo ficam mais raros.
const ELITE_NAMES := {1: "veloz", 2: "blindado", 3: "gerador"}

var game: Node  ## main.gd
var setup: RunSetup
var loadout: RunLoadout
var mechanics: ClassMechanics
var skills: SkillRuntime
var chests: WorldChests
var chest_offers: ChestOffers
var chest_panel: LevelUpPanel
var obstacles: WorldObstacles
var region: RegionEvent  ## Evento da região (0.7-alpha); parado sem "evento_regional".
var challenge: ChallengeChest  ## Baú do desafio (0.8-alpha); só com classe.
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
	loadout.equipment_effects = Equipment.equipped_effects(profile.equipped_items())
	loadout.setup(String(setup.character_id), String(setup.class_id), {}, equipment)
	skills.sheet = loadout.sheet
	game.boss.minions = skills.army
	mechanics = ClassMechanics.new()
	mechanics.name = "MecanicaDaClasse"
	mechanics.loadout = loadout
	mechanics.skills = skills
	mechanics.player = game.player
	mechanics.progression = game.progression
	game.add_child(mechanics)
	loadout.effects_changed.connect(mechanics.rebuild)
	loadout.effects_changed.connect(func() -> void: skills.army.set_rules(loadout.effects_list))
	skills.army.set_rules(loadout.effects_list)
	mechanics.rebuild()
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
	chests.interval = CLASS_CHEST_INTERVAL
	_apply_biome()
	_apply_modifiers()
	_apply_cosmetic(profile)
	game.player.dodged.connect(func(_d: Vector3) -> void: loadout.on_dodged())
	game.player.damaged.connect(func(amount: float, _s: String) -> void: loadout.on_damaged(amount))
	loadout.subclass_chosen.connect(_on_subclass_chosen)
	loadout.relic_added.connect(_on_relic)
	if loadout.has_class():
		_connect_mechanics()
		game.pause_menu.build_text = build_summary


func _connect_mechanics() -> void:
	game.player.dodged.connect(func(_d: Vector3) -> void: mechanics.on_dodged())
	game.player.damaged.connect(
		func(amount: float, _s: String) -> void: mechanics.on_damaged(amount)
	)
	skills.struck.connect(func(id: StringName, _a: float) -> void: mechanics.on_struck(id))
	game.enemies.combat.reaction.connect(
		func(_id: String, _p: Vector3) -> void: mechanics.on_reaction()
	)
	mechanics.rank_changed.connect(_on_rank_changed)
	mechanics.charge_full.connect(_on_charge_full)
	loadout.build.synergy_activated.connect(_on_synergy)


func _build_chests(ui: CanvasLayer) -> void:
	chest_offers = ChestOffers.new(game.upgrades, game.arsenal, game.player)
	chest_offers.loadout = loadout
	chest_offers.mechanics = mechanics
	chest_offers.reward_multiplier = float(mods.get("recompensa", 1.0))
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
	_build_challenge()
	chest_panel = LevelUpPanel.new()
	chest_panel.name = "PainelDoBau"
	ui.add_child(chest_panel)
	chest_panel.chosen.connect(_on_chest_chosen)


func _build_challenge() -> void:
	challenge = ChallengeChest.new()
	challenge.name = "BauDoDesafio"
	challenge.player = game.player
	challenge.effects = game.effects
	challenge.director = game.director
	challenge.chests = chests
	challenge.enabled = loadout.has_class()
	game.add_child(challenge)
	challenge.offered.connect(
		func(_w: Vector3) -> void:
			game.hud.show_banner(
				(
					"Um Baú do desafio apareceu! Abra para enfrentar %d elites por um baú épico."
					% challenge.elites
				),
				4.0
			)
	)
	challenge.started.connect(
		func(n: int) -> void:
			game.hud.show_banner("Desafio: derrote %d elites!" % n, 2.5)
			game.sounds.play(&"alerta")
	)
	challenge.finished.connect(
		func(success: bool, _w: Vector3) -> void:
			game.hud.show_banner(
				"Desafio vencido: baú épico!" if success else "Tempo esgotado: baú comum.", 2.5
			)
	)
	challenge.expired.connect(func() -> void: game.hud.show_banner("O Baú do desafio sumiu.", 2.0))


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
	_build_region()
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
	boss.phases = boss_variant.get("fases", [])


## Região de referência (0.7-alpha): evento regional, relíquia da região, luz, neblina e som.
## Nada disso existe na arena original.
func _build_region() -> void:
	region = RegionEvent.new()
	region.name = "EventoRegional"
	region.player = game.player
	region.effects = game.effects
	game.add_child(region)
	if is_original_arena():
		return
	region.setup(biome.get("evento_regional", {}), randi())
	region.started.connect(_on_region_started)
	region.finished.connect(_on_region_finished)
	region.lily_collected.connect(
		func(n: int, total: int) -> void:
			game.hud.show_banner("%s %d/%d" % [region.item_name(), n, total], 1.5)
	)
	chest_offers.region_relic = String(biome.get("reliquia_regional", ""))
	chest_offers.unlocked_relics = game.meta.profile.data.get("reliquias_liberadas", [])
	_apply_ambience(biome.get("ambiente", {}))


## Luz, fundo e neblina da região (cores em res://data/biomas.json).
func _apply_ambience(look: Dictionary) -> void:
	if look.is_empty():
		return
	for child in game.get_children():
		if child is WorldEnvironment:
			var env: Environment = (child as WorldEnvironment).environment
			env.background_color = Color.html(String(look.get("fundo", "#121016")))
			env.ambient_light_color = Color.html(String(look.get("luz", "#8c80a6")))
			env.ambient_light_energy = float(look.get("energia_luz", 0.6))
			if look.has("neblina"):
				env.fog_enabled = true
				env.fog_light_color = Color.html(String(look.neblina))
				env.fog_density = float(look.get("densidade_neblina", 0.02))
				env.fog_sky_affect = 0.0
		elif child is DirectionalLight3D and look.has("sol"):
			(child as DirectionalLight3D).light_color = Color.html(String(look.sol))


func _on_region_started() -> void:
	game.hud.show_banner(String(region.data.get("aviso", region.name_text())), 4.0)
	game.sounds.play(&"fenda")


## Evento completo (todos os itens coletados): baú da região (com classe) ou cura (sem classe).
func _on_region_finished(success: bool, where: Vector3) -> void:
	game.hud.show_banner(region.end_text(success), 2.5)
	if not success:
		return
	var reward: Dictionary = region.data.get("recompensa", {})
	if chests.enabled:
		var min_tier := int(reward.get("raridade_minima", 1))
		chests.spawn(where + Vector3(1.2, 0, 0), chest_offers.roll_rarity(min_tier), "regiao")
	else:
		game.player.heal(game.player.max_hp * 0.3)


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
	loadout.build.set_weapons(list)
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
	mechanics.on_enemy_killed()
	skills.army.on_enemy_killed(where, kind)
	var id := String(EnemyTypes.info(kind).id)
	_kills_by_id[id] = int(_kills_by_id.get(id, 0)) + 1


## Elite derrotado (com classe): metade do recurso da classe e um baú de elite no lugar,
## de raridade maior conforme o risco (dificuldade e maldições).
func on_elite_killed(where: Vector3, modifier: int) -> void:
	_bonus_souls("elite")
	if not loadout.has_class():
		return
	challenge.on_elite_killed()
	mechanics.add_fraction(ClassMechanics.ELITE_CHARGE)
	var elite := String(ELITE_NAMES.get(modifier, "veloz"))
	chests.spawn(where, chest_offers.elite_rarity(), "elite_" + elite)


func on_rift_completed(where: Vector3) -> void:
	if not loadout.has_class():
		return
	chests.spawn(where + Vector3(1.5, 0, 0), chest_offers.roll_rarity(2), "evento")


func on_boss_died(where: Vector3) -> void:
	_bonus_souls("chefe")
	if not loadout.has_class():
		return
	chests.spawn(where, "lendario", "chefe")
	chest_offers.items_found.append(Equipment.roll_item(chest_offers.rng, chest_offers.luck, 2))


## Fragmentos de alma extras por elite ou chefe (só se a build tem lacaios ou restos).
func _bonus_souls(key: String) -> void:
	if skills.army.active:
		var table: Dictionary = MinionArmy.config("fragmentos")
		skills.army.gain(float(table.get(key, 0.0)))


## Linhas dos lacaios para os resultados (vazio se a build não usou lacaios).
func _army_lines() -> Array:
	var r := skills.army.report()
	if int(r.invocados) == 0 and int(r.restos_detonados) == 0 and int(r.sacrificios) == 0:
		return []
	var lines: Array = [["Lacaios invocados", "%d (%d caídos)" % [r.invocados, r.caidos]]]
	lines.append(["Fragmentos de alma", "%d · %d marés" % [int(r.fragmentos), r.mares]])
	if int(r.revenantes) > 0:
		lines.append(["Revenantes", str(r.revenantes)])
	if int(r.restos_detonados) + int(r.sacrificios) > 0:
		lines.append(["Restos e sacrifícios", "%d / %d" % [r.restos_detonados, r.sacrificios]])
	return lines


func _on_chest_opened(rarity: String, source: String) -> void:
	_pending_chests.append({"rarity": rarity, "source": source})


func _process(_delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(_delta)
	SystemTimings.end(&"mundo", clock)


func _tick(_delta: float) -> void:
	if region and region.sounds == null and game.sounds and region.is_enabled():
		region.sounds = game.sounds
		game.sounds.play_ambience(StringName(biome.get("som_ambiente", "")))
	if mechanics.is_active():
		var c := ContentDB.element_color(int(skills.find(mechanics.ability_id()).get("element", 0)))
		if mechanics.has_resonance():
			c = ContentDB.element_color(ContentDB.element_index(mechanics.resonant_elements()[0]))
		game.hud.set_class_meter(true, mechanics.ratio(), _meter_text(), c)
	elif skills.army.active:
		var ratio := skills.army.souls / float(MinionArmy.config("fragmentos").get("maximo", 30.0))
		game.hud.set_class_meter(true, ratio, skills.army.hud_text(), Color(0.6, 1.0, 0.8))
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
	game.sounds.play(&"bau")


## Baús já tocados que ainda esperam a vez de abrir (o level-up vem antes).
func pending_chests() -> int:
	return _pending_chests.size()


func _on_chest_chosen(id: StringName) -> void:
	chest_offers.apply(id, game.player, game.weapon)
	game._sync_weapons()
	chest_panel.close()
	game.get_tree().paused = false
	game.joystick.set_enabled(true)


## Texto do medidor: o estado ("pronta") e, com ressonância, o próximo eco em texto (a cor
## da barra é a do elemento, mas a informação não depende só dela).
func _meter_text() -> String:
	var text := String(mechanics.mechanic.get("recurso", ""))
	if mechanics.is_full() and mechanics.fires_on_dodge():
		text = "%s pronta: esquive!" % mechanics.ability_name()
	elif mechanics.is_full():
		text += " cheia"
	if mechanics.has_resonance():
		var next := mechanics.resonant_elements()
		var names: Array[String] = []
		for e in next:
			names.append(String(ContentDB.entry("elementos", e).get("nome", e)))
		text += " · " + "+".join(names)
	if skills.army.active:
		text += " · " + skills.army.hud_text()
	return text


func _on_rank_changed(rank: int) -> void:
	if rank > 1:
		game.hud.show_banner("%s: posto %d" % [mechanics.ability_name(), rank], 2.0)


func _on_charge_full() -> void:
	if mechanics.fires_on_dodge():
		game.hud.show_banner("%s pronta: esquive para usar" % mechanics.ability_name(), 1.6)


func _on_synergy(id: String) -> void:
	game.hud.show_banner("Sinergia: %s" % BuildSynergies.data(id).nome, 2.5)
	game.sounds.play(&"evolucao")


func _on_subclass_chosen(id: String) -> void:
	var data := RunLoadout.subclass_data(id)
	var spec: Dictionary = data.get("especializacao", {})
	game.hud.show_banner("%s: %s!" % [data.nome, spec.get("nome", "")], 2.5)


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
		"region_events": region.completed if region else 0,
		"region_relic": String(biome.get("reliquia_regional", "")),
		"minions": int(skills.army.stats.invocados),
		"tides": int(skills.army.stats.mares),
	}
	last_report = RunRewards.apply(meta, summary)


## Resumo da build para a pausa: classe e habilidade, sinergias (e a próxima ao alcance),
## essências e relíquias.
func build_summary() -> String:
	if not loadout.has_class():
		return ""
	return "\n".join(class_lines().slice(0, 1) + build_lines())


## Classe, subclasse e habilidade (painel de detalhes e pausa).
func class_lines() -> Array[String]:
	var lines: Array[String] = []
	var name := String(RunLoadout.class_data(loadout.class_id).nome)
	if loadout.subclass_id != "":
		name += " · " + String(RunLoadout.subclass_data(loadout.subclass_id).nome)
	var details := mechanics.detail_lines()
	lines.append("%s — %s" % [name, details[0] if not details.is_empty() else ""])
	var spec: Dictionary = RunLoadout.subclass_data(loadout.subclass_id).get("especializacao", {})
	if not spec.is_empty():
		lines.append("%s: %s" % [spec.get("nome", ""), spec.get("descricao", "")])
	for line in details.slice(1):
		lines.append(line)
	return lines


## Sinergias (e a próxima ao alcance), essências e relíquias.
func build_lines() -> Array[String]:
	var lines: Array[String] = []
	var active: Array[String] = []
	for id in loadout.build.synergies:
		active.append(String(BuildSynergies.data(id).nome))
	var near := ""
	for s: Dictionary in BuildSynergies.all():
		if not loadout.build.synergies.has(String(s.id)):
			var missing: String = BuildSynergies.missing_text(s, loadout.build.state())
			if missing != "":
				near = "%s (%s)" % [s.nome, missing]
				break
	var synergy_line := "Sinergias: " + (", ".join(active) if not active.is_empty() else "nenhuma")
	if near != "":
		synergy_line += " · perto: " + near
	lines.append(synergy_line)
	var essences: Array[String] = []
	for id in loadout.build.essences:
		essences.append(String(ContentDB.entry("essencias", id).nome))
	(
		lines
		. append(
			(
				"Essências %d/%d%s"
				% [
					essences.size(),
					RunBuild.ESSENCE_SLOTS,
					(": " + ", ".join(essences)) if not essences.is_empty() else "",
				]
			)
		)
	)
	var relics: Array[String] = []
	for id in loadout.relics:
		relics.append(String(ContentDB.entry("reliquias", id).nome))
	(
		lines
		. append(
			(
				"Relíquias %d/%d%s"
				% [
					relics.size(),
					loadout.relic_slots,
					(": " + ", ".join(relics)) if not relics.is_empty() else "",
				]
			)
		)
	)
	return lines


func extra_lines() -> Array:
	var lines: Array = []
	if loadout.has_class():
		var name := String(RunLoadout.class_data(loadout.class_id).nome)
		if loadout.subclass_id != "":
			name += " · " + String(RunLoadout.subclass_data(loadout.subclass_id).nome)
		lines.append(["Classe", name])
		if mechanics.is_active():
			lines.append([mechanics.ability_name(), "%d vezes" % mechanics.casts])
	lines.append_array(_army_lines())
	if loadout.has_class():
		if not loadout.build.synergies.is_empty():
			var names: Array[String] = []
			for id in loadout.build.synergies:
				names.append(String(BuildSynergies.data(id).nome))
			lines.append(["Sinergias", ", ".join(names)])
		if not loadout.build.essences.is_empty():
			lines.append(["Essências de elite", str(loadout.build.essences.size())])
	lines.append(["Bioma", String(biome.get("nome", ""))])
	if region and region.is_enabled():
		lines.append([region.name_text(), "%d completos" % region.completed])
	if last_report.get("region_first", false):
		lines.append(["Primeiros %s" % region.name_text(), "+%d Ecos" % last_report.region_ecos])
	if String(last_report.get("region_unlock", "")) != "":
		var relic := ContentDB.entry("reliquias", last_report.region_unlock)
		lines.append(["Relíquia liberada", "%s (em todos os baús)" % relic.get("nome", "")])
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
