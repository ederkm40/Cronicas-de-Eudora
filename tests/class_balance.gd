class_name ClassBalance
extends RefCounted
## Apoio ao modo "classes" de tests/balance_simulation.gd (0.6-alpha): o plano de partidas,
## as escolhas do piloto, a linha de dados de cada partida e o resumo por classe e subclasse.
## Instrumento de comparação técnica: o piloto não prova diversão nem equilíbrio humano.

const DEFAULT_SEEDS := [1, 2, 3]
## Ordem de preferência do piloto nos baús.
const CHEST_ORDER := ["essencia", "reliquia", "arma", "equipamento", "carga", "passiva", "cura"]


## Lista de partidas: classe × subclasse × bioma × semente.
static func plan(opts: Dictionary) -> Array[Dictionary]:
	var classes: Array[String] = []
	var wanted := String(opts.get("classes", "todas"))
	for c: Dictionary in ContentDB.list("classes"):
		if wanted == "todas" or wanted.split(",").has(String(c.id)):
			classes.append(String(c.id))
	var biomes: PackedStringArray = String(opts.get("biomas", "planicie")).split(",")
	var seeds: Array = []
	for s in String(opts.get("sementes", "")).split(",", false):
		seeds.append(int(s))
	if seeds.is_empty():
		seeds = DEFAULT_SEEDS
	var all_subs := String(opts.get("subclasses", "todas")) == "todas"
	var runs: Array[Dictionary] = []
	for class_id in classes:
		var subs: Array = RunLoadout.class_data(class_id).subclasses
		for biome in biomes:
			for seed_value: int in seeds:
				var chosen: Array = subs if all_subs else [subs[seed_value % subs.size()]]
				for sub: Dictionary in chosen:
					runs.append(
						{
							"classe": class_id,
							"subclasse": String(sub.id),
							"bioma": biome,
							"semente": seed_value
						}
					)
	return runs


## Escolha do level-up: a subclasse pedida; depois evoluções, armas que já tem, armas afins,
## outras armas e passivas. Entre iguais, a primeira (o sorteio já embaralhou as ofertas).
static func pick(
	game: Node, ids: Array[StringName], subclass: String, rng: RandomNumberGenerator
) -> int:
	var offers: LevelUpOffers = game.offers
	var loadout: RunLoadout = game.expansion.loadout
	var best := -1
	var best_score := -1.0
	for k in ids.size():
		var id := ids[k]
		var score := 1.0
		match offers.kind_of(id):
			LevelUpOffers.KIND_SUBCLASS:
				score = 100.0 if String(id).ends_with(":" + subclass) else 0.0
			LevelUpOffers.KIND_EVOLUTION:
				score = 50.0
			LevelUpOffers.KIND_WEAPON_UP:
				score = 30.0
			LevelUpOffers.KIND_NEW_WEAPON:
				score = 20.0 * loadout.affinity(id)
			_:
				score = 10.0 + rng.randf()
		if score > best_score:
			best_score = score
			best = k
	return maxi(best, 0)


## Escolhe no painel do baú (quando aberto e destravado), pela ordem de CHEST_ORDER.
## Devolve true se escolheu.
static func auto_pick_chest(game: Node) -> bool:
	var panel: LevelUpPanel = game.expansion.chest_panel
	if panel == null or not panel.is_open() or panel.is_locked():
		return false
	var offers: ChestOffers = game.expansion.chest_offers
	var ids := panel.choice_ids()
	var best := 0
	var best_rank := 999
	for k in ids.size():
		var rank := CHEST_ORDER.find(String(offers.option(ids[k]).get("tipo", "")))
		if rank != -1 and rank < best_rank:
			best_rank = rank
			best = k
	panel.choose(best)
	return true


## Dano por fonte: armas, habilidade da classe, efeitos e invocações.
static func damage_split(game: Node) -> Dictionary:
	var stats: RunStats = game.stats
	var skills: SkillRuntime = game.expansion.skills
	var out := {"armas": 0.0, "habilidade": 0.0, "efeitos": 0.0, "invocacoes": 0.0, "outros": 0.0}
	var by_source := {}
	for source: StringName in stats.damage_by_weapon:
		var amount := float(stats.damage_by_weapon[source])
		var key := String(source)
		by_source[key] = roundi(amount)
		var w := skills.find(source)
		if key.begins_with(ClassMechanics.ABILITY_PREFIX):
			out.habilidade += amount
		elif key.begins_with(ClassMechanics.EFFECT_PREFIX):
			out.efeitos += amount
		elif not w.is_empty() or WeaponCatalog.is_weapon(source):
			out.armas += amount
		else:
			out.outros += amount
		if not w.is_empty() and String(w.behavior) == "invocacao":
			out.invocacoes += amount
	out["por_fonte"] = by_source
	return out


## A linha de dados de uma partida (vai para o JSON "DADOS_CLASSE").
static func row(game: Node, run: Dictionary, limit: float) -> Dictionary:
	var t: float = game.elapsed()
	var stats: RunStats = game.stats
	var expansion: RunExpansion = game.expansion
	var mech: ClassMechanics = expansion.mechanics
	var split := damage_split(game)
	var total := stats.total_damage()
	var result := "vitoria" if game.is_victory() else ("derrota" if game.is_over() else "limite")
	return {
		"classe": run.classe,
		"subclasse": expansion.loadout.subclass_id,
		"subclasse_pedida": run.subclasse,
		"bioma": run.bioma,
		"semente": run.semente,
		"resultado": result,
		"tempo": snappedf(t, 0.1),
		"limite": limit,
		"nivel": game.progression.level,
		"xp": stats.orbs_xp,
		"abates": game.kills(),
		"dano_total": roundi(total),
		"dps": snappedf(total / maxf(t, 1.0), 0.1),
		"dano_armas": roundi(split.armas),
		"dano_habilidade": roundi(split.habilidade),
		"dano_efeitos": roundi(split.efeitos),
		"dano_invocacoes": roundi(split.invocacoes),
		"dano_por_fonte": split.por_fonte,
		"habilidade_usos": mech.casts,
		"posto": mech.rank,
		"reacoes": game.enemies.combat.reactions_total,
		"baus": expansion.chest_offers.opened,
		"baus_elite": expansion.chest_offers.elite_opened,
		"reliquias": expansion.loadout.relics.size(),
		"essencias": expansion.loadout.build.essences.size(),
		"sinergias": expansion.loadout.build.synergies,
		"elites": stats.elites_killed,
		"dano_recebido": roundi(stats.damage_taken),
		"dano_recebido_por_fonte": _rounded(stats.damage_taken_by_source),
		"vida_max": roundi(game.player.max_hp),
		"esquivas": stats.dodges,
	}


static func _rounded(values: Dictionary) -> Dictionary:
	var out := {}
	for k: Variant in values:
		out[String(k)] = roundi(float(values[k]))
	return out


## Resumo: médias por classe e por subclasse (tempo de sobrevivência, partidas que chegaram ao
## limite, nível, abates, DPS e a parte da habilidade e das invocações no dano).
static func summary(rows: Array[Dictionary]) -> Array[String]:
	var lines: Array[String] = ["", "Resumo por classe (médias):"]
	lines.append_array(_table(rows, "classe"))
	lines.append("")
	lines.append("Resumo por subclasse (médias):")
	lines.append_array(_table(rows, "subclasse"))
	return lines


static func _table(rows: Array[Dictionary], key: String) -> Array[String]:
	var groups := {}
	for r in rows:
		var k := String(r[key])
		if not groups.has(k):
			groups[k] = []
		groups[k].append(r)
	var out: Array[String] = [
		(
			"%-22s %4s %7s %6s %5s %7s %7s %6s %6s %5s"
			% ["", "n", "tempo", "vivo%", "nível", "abates", "DPS", "hab%", "invoc%", "reaç"]
		)
	]
	for k: String in groups:
		var list: Array = groups[k]
		var n := float(list.size())
		var sums := {"tempo": 0.0, "nivel": 0.0, "abates": 0.0, "dps": 0.0, "reacoes": 0.0}
		var alive := 0.0
		var ability := 0.0
		var summons := 0.0
		var total := 0.0
		for r: Dictionary in list:
			for s: String in sums:
				sums[s] += float(r[s])
			if r.resultado != "derrota":
				alive += 1.0
			ability += float(r.dano_habilidade) + float(r.dano_efeitos)
			summons += float(r.dano_invocacoes)
			total += maxf(1.0, float(r.dano_total))
		(
			out
			. append(
				(
					"%-22s %4d %7s %5.0f%% %5.1f %7.0f %7.1f %5.0f%% %5.0f%% %5.0f"
					% [
						k,
						int(n),
						Hud.format_time(sums.tempo / n),
						100.0 * alive / n,
						sums.nivel / n,
						sums.abates / n,
						sums.dps / n,
						100.0 * ability / total,
						100.0 * summons / total,
						sums.reacoes / n,
					]
				)
			)
		)
	return out
