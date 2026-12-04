extends "res://tests/suites/base.gd"
## Catálogos de res://data: quantidades, referências, atributos e as regras de crescimento.

const TESTS := [
	"test_catalogos_carregam_sem_problemas",
	"test_quantidades_do_conteudo",
	"test_doze_classes_com_tres_subclasses",
	"test_todos_os_comportamentos_tem_arma",
	"test_crescimento_marcos_e_evolucao",
	"test_armas_de_dados_no_catalogo",
	"test_passivas_de_dados_no_upgrades",
	"test_inimigos_de_dados_no_enemy_types",
	"test_inimigos_tem_resistencia_e_vulnerabilidade",
	"test_validador_acha_referencia_quebrada",
]


func test_catalogos_carregam_sem_problemas() -> void:
	ContentDB.reload()
	var issues := ContentValidator.validate()
	_check(issues.is_empty(), "catálogos válidos: %s" % ", ".join(issues.slice(0, 5)))
	for file_name: String in ContentDB.FILES:
		_check(FileAccess.file_exists("res://data/%s.json" % file_name), "existe " + file_name)


func test_quantidades_do_conteudo() -> void:
	var expected := {
		"elementos": 12,
		"estados": 13,
		"reacoes": 12,
		"classes": 12,
		"armas": 76,
		"comportamentos": 18,
		"passivas": 37,
		"reliquias": 29,
		"inimigos": 36,
		"chefes": 6,
		"biomas": 6,
		"dificuldades": 3,
		"maldicoes": 8,
		"missoes": 15,
		"conquistas": 33,
		"cosmeticos": 12,
		"personagens": 13,
		"raridades": 5,
		"espacos": 5,
		"conjuntos": 5,
	}
	for table: String in expected:
		var size := ContentDB.list(table).size()
		_check(
			size == int(expected[table]), "%s: %d (esperado %d)" % [table, size, expected[table]]
		)
	_check(EnemyTypes.count() == 44, "44 tipos de inimigo no total")


func test_doze_classes_com_tres_subclasses() -> void:
	var names := []
	var subclasses := 0
	for c: Dictionary in ContentDB.list("classes"):
		names.append(c.nome)
		subclasses += c.subclasses.size()
		_check(not c.elementos.is_empty(), "%s tem afinidades elementais" % c.nome)
		_check(c.armas_afins.has(c.arma_inicial), "%s: arma inicial entre as afins" % c.nome)
		_check(
			c.passiva.has("nome") and c.has("balanceamento"), "%s: passiva e balanceamento" % c.nome
		)
		var unlocks := []
		for s: Dictionary in c.subclasses:
			unlocks.append(int(s.desbloqueio.maestria))
		_check(unlocks == [0, 2, 4], "%s: subclasses liberam na maestria 0, 2 e 4" % c.nome)
	_check(subclasses == 36, "36 subclasses")
	for n in ["Mago", "Clérigo", "Assassino", "Arqueiro", "Guerreiro", "Necromante", "Paladino"]:
		_check(names.has(n), "classe " + n)
	for n in ["Engenheiro", "Monge", "Bárbaro", "Cavaleiro", "Druida"]:
		_check(names.has(n), "classe " + n)
	_check(RunLoadout.subclass_data("lich").get("nome", "") == "Lich", "subclasse Lich")
	_check(RunLoadout.class_of_subclass("xama_primal") == "druida", "Xamã Primal é do Druida")


func test_todos_os_comportamentos_tem_arma() -> void:
	var used := {}
	for w: Dictionary in ContentDB.list("armas"):
		used[w.comportamento] = true
	for b: String in ContentDB.ids("comportamentos"):
		_check(used.has(b), "há arma com o comportamento " + b)
	var elements := {}
	for w: Dictionary in ContentDB.list("armas"):
		elements[w.elemento] = true
	_check(elements.size() == 12, "armas cobrem os 12 elementos (%d)" % elements.size())


func test_crescimento_marcos_e_evolucao() -> void:
	var one := WeaponStats.compute("arco_longo", 1)
	var five := WeaponStats.compute("arco_longo", 5)
	_check(_near(float(one.dano), 12.0), "dano base 12")
	_check(_near(float(five.dano), 12.0 * (1.0 + 0.2 * 4)), "dano cresce 20% por nível")
	_check(int(one.quantidade) == 1 and int(five.quantidade) == 2, "marco do nível 2: +1 flecha")
	_check(int(five.perfuracao) == 2, "marco do nível 4: +1 perfuração")
	var evolved := WeaponStats.compute("arco_longo", 5, true)
	_check(_near(float(evolved.dano), float(five.dano) * 1.4), "evolução multiplica o dano")
	_check(int(evolved.quantidade) == 4, "evolução soma flechas")
	_check(float(five.intervalo) < float(one.intervalo), "intervalo diminui com o nível")
	_check(WeaponStats.describe_change("arco_longo", 1).contains("Dano"), "texto da mudança")


func test_armas_de_dados_no_catalogo() -> void:
	_check(WeaponCatalog.data_ids().size() == 76, "76 armas de dados")
	_check(WeaponCatalog.is_data_weapon(&"espada_runica"), "Espada rúnica é de dados")
	_check(not WeaponCatalog.is_data_weapon(WeaponCatalog.BOLT), "Raio arcano é original")
	_check(WeaponCatalog.max_level(&"mina_de_fogo") == 5, "nível máximo 5")
	var evo := WeaponCatalog.evolution_of_weapon(&"cajado_de_brasas")
	_check(evo.get("id", &"") == &"cajado_do_sol_negro", "evolução do Cajado de brasas")
	_check(evo.requires.has(&"afinidade_fogo"), "pede Afinidade: Fogo")
	_check(WeaponCatalog.all_evolutions().size() == 79, "79 evoluções (3 originais + 76)")
	_check(WeaponCatalog.all_ids().size() == 3, "partida sem classe continua com as 3 originais")


func test_passivas_de_dados_no_upgrades() -> void:
	var upgrades := Upgrades.new()
	_check(Upgrades.data_ids().size() == 37, "37 passivas de dados")
	_check(Upgrades.all_ids().size() == 7, "as 7 melhorias originais continuam")
	var sheet := StatSheet.new()
	upgrades.sheet = sheet
	var player := Player.new()
	var bolt := AutoWeapon.new()
	upgrades.apply(&"couraca", player, bolt)
	upgrades.apply(&"couraca", player, bolt)
	_check(_near(sheet.value("armadura"), 6.0), "Couraça 2: +6 de armadura")
	_check(upgrades.describe_next(&"couraca").contains("» +9"), "texto da próxima Couraça")
	_check(upgrades.is_maxed(&"multiplicidade") == false, "multiplicidade disponível")
	player.free()
	bolt.free()


func test_inimigos_de_dados_no_enemy_types() -> void:
	var kind := EnemyTypes.kind_by_id("golem_de_neve")
	_check(kind >= EnemyTypes.COUNT, "inimigo de dados depois dos originais")
	_check(EnemyTypes.base_of(kind) == EnemyTypes.RESISTENTE, "golem usa o comportamento tanque")
	_check(
		EnemyTypes.base_of(EnemyTypes.kind_by_id("salamandra")) == EnemyTypes.INVESTIDA, "investida"
	)
	_check(
		EnemyTypes.base_of(EnemyTypes.kind_by_id("xama_lodoso")) == EnemyTypes.INVOCADOR,
		"invocador"
	)
	_check(EnemyTypes.display_name(kind) == "Golem de neve", "nome")
	_check(EnemyTypes.base_of(EnemyTypes.RAPIDO) == EnemyTypes.RAPIDO, "originais mantêm o tipo")
	var mesh := EnemyRenderer.make_mesh(kind)
	_check(mesh is BoxMesh, "forma caixa")


func test_inimigos_tem_resistencia_e_vulnerabilidade() -> void:
	var kind := EnemyTypes.kind_by_id("magmatico")
	_check(EnemyTypes.resistance(kind, "fogo") > 0.5, "magmático resiste a fogo")
	_check(EnemyTypes.resistance(kind, "agua") < 0.0, "magmático é vulnerável a água")
	_check(EnemyTypes.is_immune(kind, "queimadura"), "magmático não queima")
	_check(EnemyTypes.resistance(EnemyTypes.COMUM, "fogo") == 0.0, "Errante é neutro")


func test_validador_acha_referencia_quebrada() -> void:
	var issues: Array[String] = []
	ContentValidator._attrs(issues, "teste", {"atributo_inventado": 1})
	_check(issues.size() == 1, "atributo desconhecido é apontado")
	issues.clear()
	ContentValidator._element(issues, "teste", "plasma")
	_check(issues.size() == 1, "elemento desconhecido é apontado")
	_check(StatSheet.is_known("dano_fogo") and not StatSheet.is_known("dano_plasma"), "chaves")
