class_name RunRewards
extends RefCounted
## Fim de partida: missão, maestria, bestiário, contadores, desbloqueios de bioma,
## equipamento encontrado e conquistas. Tudo vai para o perfil (MetaProgress.profile).
## `summary` traz: seconds, kills, won, class_id, biome, difficulty, curses (Array),
## reactions, evolutions, chests, legendary_chests, elites, weapons, relics, level,
## hp_ratio_at_15, kills_by_kind (id -> abates), items (Array de itens), mission.


## Aplica tudo e devolve o que aconteceu (para a tela de resultados).
static func apply(meta: MetaProgress, summary: Dictionary) -> Dictionary:
	var profile := meta.profile
	var report := {
		"mission": false,
		"mission_ecos": 0,
		"achievements": [],
		"items": 0,
		"region_first": false,
		"region_ecos": 0,
		"region_unlock": "",
	}
	var mission := ContentDB.entry("missoes", String(summary.get("mission", "padrao")))
	if not mission.is_empty() and mission_done(mission, summary):
		report.mission = true
		report.mission_ecos = int(mission.recompensa)
		meta.ecos += int(mission.recompensa)
		profile.add_counter("missoes")
		# 0.8-alpha: conclusões por missão (o menu mostra "concluída"). Saves antigos só têm o
		# total "missoes"; as conclusões por missão contam a partir desta versão.
		profile.add_counter("missao_" + String(mission.id))
	var class_id := String(summary.get("class_id", ""))
	if class_id != "":
		profile.add_mastery(
			class_id,
			mastery_reward(
				float(summary.get("seconds", 0.0)),
				int(summary.get("kills", 0)),
				summary.get("won", false)
			)
		)
		var played: Array = profile.data.contadores.get("classes_jogadas", [])
		if not (played is Array):
			played = []
		if not played.has(class_id):
			played.append(class_id)
		profile.data.contadores["classes_jogadas"] = played
		_set_max(profile, "maestria", profile.mastery_level(class_id))
	var kinds: Dictionary = summary.get("kills_by_kind", {})
	for enemy_id: String in kinds:
		profile.record_enemy(enemy_id, int(kinds[enemy_id]))
	profile.add_counter("reacoes", int(summary.get("reactions", 0)))
	profile.add_counter("evolucoes", int(summary.get("evolutions", 0)))
	profile.add_counter("baus", int(summary.get("chests", 0)))
	profile.add_counter("baus_lendarios", int(summary.get("legendary_chests", 0)))
	profile.add_counter("lacaios", int(summary.get("minions", 0)))
	profile.add_counter("ecos_total", int(summary.get("ecos", 0)) + report.mission_ecos)
	if summary.get("won", false):
		profile.add_counter("vitoria_bioma_" + String(summary.get("biome", "planicie")))
		if String(summary.get("difficulty", "")) == "lenda":
			profile.add_counter("vitorias_lenda")
		_set_max(profile, "vitoria_maldicoes", summary.get("curses", []).size())
	_region_rewards(meta, summary, report)
	profile.refresh_biome_unlocks()
	for item: Dictionary in summary.get("items", []):
		if profile.add_item(item):
			report.items += 1
			if item.get("raridade", "") == "lendario":
				profile.add_counter("equip_lendario")
	report.achievements = check_achievements(meta)
	return report


## Região (0.7-alpha): o primeiro evento regional completado dá Ecos uma vez; vencer o chefe
## da região libera a relíquia da região em todos os baús, para sempre (não é só número).
static func _region_rewards(meta: MetaProgress, summary: Dictionary, report: Dictionary) -> void:
	var profile := meta.profile
	var biome_id := String(summary.get("biome", ""))
	var biome := ContentDB.entry("biomas", biome_id)
	var events := int(summary.get("region_events", 0))
	if events > 0:
		var key := "regiao_" + biome_id
		if profile.counter(key) == 0:
			var reward: Dictionary = biome.get("evento_regional", {}).get("recompensa", {})
			report.region_first = true
			report.region_ecos = int(reward.get("ecos_primeira_vez", 0))
			meta.ecos += report.region_ecos
		profile.add_counter(key, events)
	var relic := String(summary.get("region_relic", ""))
	if summary.get("won", false) and relic != "":
		if profile.unlock("reliquias_liberadas", relic):
			report.region_unlock = relic


## Maestria ganha numa partida: 1 a cada 10 s, 1 a cada 50 abates e 30 por vitória.
static func mastery_reward(seconds: float, kills: int, won: bool) -> int:
	return int(seconds / 10.0) + int(kills / 50.0) + (30 if won else 0)


static func _set_max(profile: PlayerProfile, key: String, value: int) -> void:
	profile.data.contadores[key] = maxi(profile.counter(key), value)


static func mission_done(mission: Dictionary, s: Dictionary) -> bool:
	var goal := float(mission.meta)
	match String(mission.tipo):
		"vencer":
			return s.get("won", false)
		"abates":
			return float(s.get("kills", 0)) >= goal
		"tempo":
			return float(s.get("seconds", 0.0)) >= goal
		"elites":
			return float(s.get("elites", 0)) >= goal
		"baus":
			return float(s.get("chests", 0)) >= goal
		"reacoes":
			return float(s.get("reactions", 0)) >= goal
		"armas":
			return float(s.get("weapons", 0)) >= goal
		"evolucoes":
			return float(s.get("evolutions", 0)) >= goal
		"reliquias":
			return float(s.get("relics", 0)) >= goal
		"nivel_com_vida":
			return s.get("level_with_hp", false)
		"vencer_lenda":
			return s.get("won", false) and s.get("difficulty", "") == "lenda"
		"lacaios":
			return float(s.get("minions", 0)) >= goal
		"mares":
			return float(s.get("tides", 0)) >= goal
	if String(mission.tipo).begins_with("vencer_bioma_"):
		return s.get("won", false) and s.get("biome", "") == String(mission.tipo).substr(13)
	return false


## Valor atual de um tipo de conquista no perfil.
static func progress_of(meta: MetaProgress, kind: String) -> int:
	var profile := meta.profile
	match kind:
		"partidas":
			return meta.runs
		"vitorias":
			return meta.victories
		"abates":
			return meta.total_kills
		"classes_jogadas":
			var played: Variant = profile.data.contadores.get("classes_jogadas", [])
			return played.size() if played is Array else 0
		"bestiario":
			return profile.data.bestiario.size()
		"reliquias_vistas":
			return profile.data.reliquias_vistas.size()
		"equipamentos":
			return profile.items().size()
		"vitorias_lenda":
			return profile.counter("vitorias_lenda")
	return profile.counter(kind)


## Libera as conquistas alcançadas (10 Ecos cada, uma vez). Devolve os ids novos.
static func check_achievements(meta: MetaProgress) -> Array[String]:
	var fresh: Array[String] = []
	var reward := int(
		ContentDB.table("recompensa_conquista") if ContentDB.table("recompensa_conquista") else 10
	)
	for a: Dictionary in ContentDB.list("conquistas"):
		if meta.profile.is_unlocked("conquistas", String(a.id)):
			continue
		if progress_of(meta, String(a.tipo)) >= int(a.meta):
			meta.profile.unlock("conquistas", String(a.id))
			meta.ecos += reward
			fresh.append(String(a.id))
	return fresh
