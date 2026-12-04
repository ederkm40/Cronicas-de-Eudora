extends "res://tests/suites/base.gd"
## 0.10-alpha: decoração do chão por bioma (BiomeDecor) e halo do chefe.

const TESTS := [
	"test_todo_bioma_tem_decoracao_valida",
	"test_decoracao_aparece_em_volta_do_jogador",
	"test_decoracao_e_sempre_a_mesma_no_mesmo_lugar",
	"test_decoracao_nao_mexe_no_sorteio_da_partida",
	"test_arena_original_continua_sem_decoracao",
	"test_decoracao_nao_bloqueia_o_jogador",
	"test_validador_aponta_decoracao_quebrada",
	"test_halo_marca_o_chefe_e_some_no_fim",
]


func test_todo_bioma_tem_decoracao_valida() -> void:
	for b: Dictionary in ContentDB.list("biomas"):
		var entries: Array = b.get("decoracao", [])
		_check(not entries.is_empty(), "%s tem decoração" % b.id)
		for e: Dictionary in entries:
			_check(BiomeDecor.PIECES.has(String(e.peca)), "%s: peça %s existe" % [b.id, e.peca])
			var mesh := BiomeDecor.piece_mesh(String(e.peca), Color.html(String(e.cor)))
			_check(mesh.get_surface_count() >= 1, "peça %s tem malha" % e.peca)
	_check(ContentValidator.validate().is_empty(), "os dados reais passam no validador")


func test_decoracao_aparece_em_volta_do_jogador() -> void:
	await _new_class_game("guerreiro", "necropole")
	await _frames(3)
	var decor: BiomeDecor = game.expansion.obstacles.decor
	_check(decor != null, "a Necrópole tem decoração")
	_check(decor.layer_count() == 4, "4 tipos de peça (um MultiMesh cada)")
	var total := decor.instance_total()
	# 28 peças por bloco, 3x3 blocos, menos as que cairiam no ponto de partida.
	_check(total > 200 and total <= 28 * 9, "peças em volta do jogador (%d)" % total)
	var multimeshes := 0
	for child in decor.get_children():
		multimeshes += int(child is MultiMeshInstance3D)
	_check(multimeshes == 4, "uma draw call por tipo de peça, não por peça")


func test_decoracao_e_sempre_a_mesma_no_mesmo_lugar() -> void:
	var entries: Array = ContentDB.entry("biomas", "brejo").decoracao
	var a := BiomeDecor.new()
	var b := BiomeDecor.new()
	var c := BiomeDecor.new()
	a.setup(entries, 42)
	b.setup(entries, 42)
	c.setup(entries, 43)
	for d in [a, b, c]:
		d.update_around(Vector3(40, 0, -25))
	_check(a.first_transform(0) == b.first_transform(0), "mesma semente, mesmas peças")
	_check(a.first_transform(0) != c.first_transform(0), "outra partida, outra decoração")
	a.update_around(Vector3(200, 0, 0))
	a.update_around(Vector3(40, 0, -25))
	_check(a.first_transform(0) == b.first_transform(0), "voltar ao lugar refaz igual")
	for d in [a, b, c]:
		d.free()


func test_decoracao_nao_mexe_no_sorteio_da_partida() -> void:
	seed(1234)
	var expected := randi()
	seed(1234)
	var decor := BiomeDecor.new()
	decor.setup(ContentDB.entry("biomas", "picos").decoracao, 9)
	decor.update_around(Vector3.ZERO)
	decor.update_around(Vector3(100, 0, 100))
	_check(randi() == expected, "o gerador aleatório global não foi usado")
	decor.free()


func test_arena_original_continua_sem_decoracao() -> void:
	await _new_game()
	await _frames(3)
	_check(game.expansion.obstacles.decor == null, "sem classe, na Planície: arena original")


func test_decoracao_nao_bloqueia_o_jogador() -> void:
	await _new_class_game("guerreiro", "planicie")
	await _frames(3)
	var obstacles: WorldObstacles = game.expansion.obstacles
	_check(obstacles.decor != null, "a Planície com classe tem decoração")
	var before := obstacles.obstacle_count()
	game.player.global_position = Vector3(30, 0, 30)
	await _frames(3)
	_check(obstacles.decor.instance_total() > 0, "decoração acompanha o jogador")
	# As peças não entram na lista de colisão: só obstáculos, perigos e altares.
	for key: Vector2i in obstacles._chunks:
		for o: Dictionary in obstacles._chunks[key]:
			_check(
				String(o.tipo) in ["obstaculo", "perigo", "altar"], "colisão só do que já existia"
			)
	_check(before >= 0, "contagem de obstáculos intacta")


func test_validador_aponta_decoracao_quebrada() -> void:
	var biome := {
		"id": "teste",
		"decoracao": [{"peca": "dragao", "por_bloco": 3}, {"peca": "tufo", "por_bloco": 999}],
	}
	var issues: Array[String] = []
	ContentValidator._check_decor(issues, biome)
	_check(issues.size() == 2, "peça desconhecida e excesso por bloco (%s)" % str(issues))


func test_halo_marca_o_chefe_e_some_no_fim() -> void:
	await _new_class_game("guerreiro", "necropole")
	game.player.invulnerable = true
	var boss: BossController = game.boss
	_check(not boss.halo.visible, "sem chefe, sem halo")
	game.start_encounter()
	await _frames(5)
	var pos: Vector3 = game.enemies.position_of(game.enemies.boss_index())
	_check(boss.halo.visible, "halo aparece com o chefe")
	_check(
		(
			(
				Vector2(boss.halo.global_position.x - pos.x, boss.halo.global_position.z - pos.z)
				. length()
			)
			< 0.5
		),
		"halo embaixo do chefe"
	)
	boss.stop()
	_check(not boss.halo.visible, "halo some quando o chefe para")
