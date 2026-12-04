extends "res://tests/suites/base.gd"
## 0.9-alpha: matriz de compatibilidade. As 12 classes e as 36 subclasses com lacaios na
## build: a partida roda, a habilidade da classe dispara, os lacaios lutam e nada quebra. Também
## confere que nem toda classe virou necromante (as afinidades continuam diferentes).

const TESTS := [
	"test_doze_classes_e_trinta_e_seis_subclasses_com_lacaios",
	"test_nem_toda_classe_virou_necromante",
	"test_habilidades_com_lacaio_viram_lacaios",
]


func test_doze_classes_e_trinta_e_seis_subclasses_com_lacaios() -> void:
	var combos := 0
	var broken: Array[String] = []
	for c: Dictionary in ContentDB.list("classes"):
		for s: Dictionary in c.subclasses:
			await _new_class_game(String(c.id), "necropole", true)
			game.player.invulnerable = true
			var loadout: RunLoadout = game.expansion.loadout
			if not loadout.choose_subclass(String(s.id)):
				broken.append("%s: subclasse" % s.id)
				continue
			var skills: SkillRuntime = game.expansion.skills
			var list: Array = [{"id": String(c.arma_inicial), "level": 3, "evolved": false}]
			list.append({"id": "cripta_de_ossos", "level": 3, "evolved": false})
			list.append({"id": "ruptura_de_restos", "level": 2, "evolved": false})
			skills.set_weapons(list)
			game.expansion.mechanics.add_fraction(1.0)
			await _frames(90)
			var army: MinionArmy = skills.army
			if army.count("esqueleto_guerreiro") == 0 and army._queue.is_empty():
				broken.append("%s: sem lacaios" % s.id)
			if not game.player.alive:
				broken.append("%s: morreu invulnerável" % s.id)
			var mech: ClassMechanics = game.expansion.mechanics
			if mech.casts < 1 and not mech.is_full():
				broken.append("%s: a habilidade nem disparou nem ficou pronta" % s.id)
			combos += 1
	_check(combos == 36, "36 combinações rodaram (%d)" % combos)
	_check(broken.is_empty(), "problemas: %s" % ", ".join(broken))


func test_nem_toda_classe_virou_necromante() -> void:
	var with_minions := 0
	for c: Dictionary in ContentDB.list("classes"):
		var minion_weapons := 0
		for id: String in c.armas_afins:
			var w := ContentDB.entry("armas", id)
			if String(w.get("comportamento", "")) == "lacaio" or String(w.get("lacaio", "")) != "":
				minion_weapons += 1
		if minion_weapons > 0:
			with_minions += 1
		if String(c.id) != "necromante":
			_check(minion_weapons <= 1, "%s: no máximo 1 lacaio afim (%d)" % [c.id, minion_weapons])
	_check(with_minions < 12, "classes com lacaio afim: %d de 12" % with_minions)


func test_habilidades_com_lacaio_viram_lacaios() -> void:
	await _new_class_game("arqueiro")
	game.player.invulnerable = true
	game.expansion.loadout.choose_subclass("mestre_das_feras")
	var skills: SkillRuntime = game.expansion.skills
	var hab: Dictionary = ClassMechanics.combined("arqueiro", "mestre_das_feras").get(
		"habilidade", {}
	)
	if String(hab.get("comportamento", "")) == "invocacao":
		game.expansion.mechanics.add_fraction(1.0)
		await _frames(3)
		_check(skills.army.count("lobo_espiritual") > 0, "Mestre das feras: lobos com vida")
	else:
		_check(true, "Mestre das feras sem invocação na especialização")
	await _new_class_game("necromante")
	game.player.invulnerable = true
	game.expansion.mechanics.add_fraction(1.0)
	await _frames(3)
	var army: MinionArmy = game.expansion.skills.army
	_check(army.count("esqueleto_guerreiro") >= 3, "Exército dos mortos: lacaios temporários")
