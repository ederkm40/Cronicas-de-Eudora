extends "res://tests/suites/base.gd"
## Motor elemental numa partida real: estados, reações, resistências e imunidades.

const FOGO := 1
const AGUA := 2
const GELO := 3
const TERRA := 4
const VENTO := 5
const RAIO := 6
const LUZ := 7
const SOMBRA := 8
const VENENO := 9
const SANGUE := 10
const ARCANO := 11

const TESTS := [
	"test_ordem_dos_elementos",
	"test_queimadura_causa_dano_continuo",
	"test_gelo_desacelera_e_congela",
	"test_terra_reduz_armadura",
	"test_sombra_aumenta_dano_recebido",
	"test_veneno_acumula",
	"test_marca_arcana_detona",
	"test_eletrocucao_atinge_vizinhos",
	"test_estilhaco_e_eclipse_multiplicam",
	"test_incendio_espalha_queimadura",
	"test_resistencia_vulnerabilidade_imunidade",
	"test_chefe_nao_congela",
	"test_sangramento_cura_o_jogador",
	"test_eletrizado_salta",
	"test_todo_elemento_aplica_seu_estado",
	"test_todas_as_reacoes_disparam",
]


func _setup() -> void:
	await _new_game()
	_disable_bolt()
	game.player.invulnerable = true


func _enemy(distance: float, hp: float = 1000.0, kind: int = EnemyTypes.COMUM) -> int:
	return game.enemies.spawn_at(_enemy_point(distance), hp, kind)


func test_ordem_dos_elementos() -> void:
	var ids := ["fisico", "fogo", "agua", "gelo", "terra", "vento", "raio", "luz", "sombra"]
	ids.append_array(["veneno", "sangue", "arcano"])
	for i in ids.size():
		_check(ContentDB.element_id(i) == ids[i], "elemento %d = %s" % [i, ids[i]])


func test_queimadura_causa_dano_continuo() -> void:
	await _setup()
	var i: int = _enemy(6.0)
	game.enemies.hit_element(i, 100.0, FOGO)
	var after_hit: float = game.enemies.hp_of(i)
	_check(_near(after_hit, 900.0, 0.5), "golpe de 100")
	_check(game.enemies.status.has(i, game.enemies.status.index_of("queimadura")), "queimando")
	await _frames(60)
	_check(game.enemies.hp_of(0) < after_hit - 20.0, "queimadura tirou vida em 1 s")


func test_gelo_desacelera_e_congela() -> void:
	await _setup()
	var i: int = _enemy(8.0)
	var status: EnemyStatus = game.enemies.status
	game.enemies.hit_element(i, 1.0, GELO)
	_check(_near(status.speed_factor(i), 0.85), "um acúmulo: 15% mais lento")
	game.enemies.hit_element(i, 1.0, GELO)
	game.enemies.hit_element(i, 1.0, GELO)
	_check(status.is_frozen(i) and status.speed_factor(i) == 0.0, "três acúmulos congelam")
	var before: Vector3 = game.enemies.position_of(i)
	await _frames(20)
	_check(game.enemies.position_of(i).distance_to(before) < 0.05, "congelado não anda")


func test_terra_reduz_armadura() -> void:
	await _setup()
	var i: int = _enemy(6.0, 1000.0, EnemyTypes.RESISTENTE)
	game.enemies.damage(i, 100.0)
	var plain: float = 1000.0 - game.enemies.hp_of(i)
	_check(_near(plain, 65.0, 0.5), "Couraçado ignora 35%")
	for n in 3:
		game.enemies.hit_element(i, 0.01, TERRA)
	var hp: float = game.enemies.hp_of(i)
	game.enemies.damage(i, 100.0)
	_check(
		hp - game.enemies.hp_of(i) > 99.0,
		"Abalado x3 tira a armadura (%.1f)" % (hp - game.enemies.hp_of(i))
	)


func test_sombra_aumenta_dano_recebido() -> void:
	await _setup()
	var i: int = _enemy(6.0)
	game.enemies.hit_element(i, 0.01, SOMBRA)
	var hp: float = game.enemies.hp_of(i)
	game.enemies.damage(i, 100.0)
	_check(_near(hp - game.enemies.hp_of(i), 108.0, 0.1), "amaldiçoado recebe +8%")


func test_veneno_acumula() -> void:
	await _setup()
	var i: int = _enemy(6.0)
	var status: EnemyStatus = game.enemies.status
	var poison := status.index_of("envenenado")
	for n in 8:
		game.enemies.hit_element(i, 10.0, VENENO)
	_check(status.stacks(i, poison) == 6, "veneno para em 6 acúmulos")


func test_marca_arcana_detona() -> void:
	await _setup()
	var a: int = _enemy(6.0)
	_enemy(6.8)
	for n in 4:
		game.enemies.hit_element(a, 10.0, ARCANO)
	var neighbor_before: float = game.enemies.hp_of(1)
	game.enemies.hit_element(a, 10.0, ARCANO)
	_check(game.enemies.hp_of(1) < neighbor_before - 10.0, "a quinta marca detona em área")
	_check(
		game.enemies.status.stacks(a, game.enemies.status.index_of("marca_arcana")) == 0,
		"marca zerada"
	)


func test_eletrocucao_atinge_vizinhos() -> void:
	await _setup()
	var a: int = _enemy(6.0)
	_enemy(7.5)
	game.enemies.hit_element(a, 1.0, AGUA)
	var before: float = game.enemies.hp_of(1)
	game.enemies.hit_element(a, 50.0, RAIO)
	_check(game.enemies.hp_of(1) < before - 50.0, "Eletrocução: 120% em 2,5 m")
	_check(int(game.enemies.combat.reactions_by_id.get("eletrocucao", 0)) == 1, "reação contada")
	_check(
		not game.enemies.status.has(a, game.enemies.status.index_of("encharcado")),
		"consumiu o encharcado"
	)


func test_estilhaco_e_eclipse_multiplicam() -> void:
	await _setup()
	var a: int = _enemy(6.0)
	for n in 3:
		game.enemies.hit_element(a, 0.01, GELO)
	var hp: float = game.enemies.hp_of(a)
	game.enemies.hit_element(a, 50.0, 0)
	_check(_near(hp - game.enemies.hp_of(a), 100.0, 0.5), "Estilhaço: físico no congelado dobra")
	var b: int = _enemy(9.0)
	game.enemies.hit_element(b, 0.01, SOMBRA)
	hp = game.enemies.hp_of(b)
	game.enemies.hit_element(b, 50.0, LUZ)
	_check(hp - game.enemies.hp_of(b) > 99.0, "Eclipse: luz no amaldiçoado dobra")


func test_incendio_espalha_queimadura() -> void:
	await _setup()
	var a: int = _enemy(6.0)
	var b: int = _enemy(7.0)
	game.enemies.hit_element(a, 10.0, FOGO)
	game.enemies.hit_element(a, 1.0, VENTO)
	var burn: int = game.enemies.status.index_of("queimadura")
	_check(game.enemies.status.has(b, burn), "Incêndio: o vizinho pegou fogo")


func test_resistencia_vulnerabilidade_imunidade() -> void:
	await _setup()
	var magma := EnemyTypes.kind_by_id("magmatico")
	var i: int = _enemy(6.0, 1000.0, magma)
	var armor := float(EnemyTypes.info(magma).armor)
	game.enemies.hit_element(i, 100.0, FOGO)
	var fire: float = 1000.0 - game.enemies.hp_of(i)
	_check(_near(fire, 100.0 * 0.1 * (1.0 - armor), 0.5), "resiste 90%% ao fogo (%.1f)" % fire)
	_check(
		not game.enemies.status.has(i, game.enemies.status.index_of("queimadura")),
		"imune a queimar"
	)
	var hp: float = game.enemies.hp_of(i)
	game.enemies.hit_element(i, 100.0, AGUA)
	_check(
		_near(hp - game.enemies.hp_of(i), 160.0 * (1.0 - armor), 0.5), "vulnerável à água (+60%)"
	)


func test_chefe_nao_congela() -> void:
	await _setup()
	var boss: int = game.enemies.spawn_at(_enemy_point(8.0), 5000.0, EnemyTypes.CHEFE)
	for n in 3:
		game.enemies.hit_element(boss, 1.0, GELO)
	_check(not game.enemies.status.is_frozen(boss), "o chefe não congela")
	_check(game.enemies.status.speed_factor(boss) > 0.0, "só fica mais lento")


func test_sangramento_cura_o_jogador() -> void:
	await _setup()
	game.player.invulnerable = false
	game.player.hp = 50.0
	var i: int = _enemy(6.0)
	for n in 3:
		game.enemies.hit_element(i, 100.0, SANGUE)
	await _frames(60)
	_check(game.player.hp > 50.0, "sangramento curou (%.1f)" % game.player.hp)


func test_eletrizado_salta() -> void:
	await _setup()
	var a: int = _enemy(6.0)
	_enemy(8.0)
	game.enemies.hit_element(a, 1.0, RAIO)
	var before: float = game.enemies.hp_of(1)
	game.enemies.damage(a, 0.0)
	game.enemies.hit_element(a, 100.0, 0)
	_check(_near(before - game.enemies.hp_of(1), 30.0, 0.5), "30% do golpe saltou")


## Cada elemento de dados (menos o Físico) aplica o estado declarado em elementos.json.
func test_todo_elemento_aplica_seu_estado() -> void:
	await _setup()
	var status: EnemyStatus = game.enemies.status
	var k := 0
	for e: Dictionary in ContentDB.list("elementos"):
		if String(e.estado) == "":
			continue
		k += 1
		var i: int = _spread(k)
		game.enemies.hit_element(i, 1.0, ContentDB.element_index(String(e.id)))
		var state := status.index_of(String(e.estado))
		_check(status.has(i, state), "%s aplica %s" % [e.id, e.estado])


## Cada reação de elementos.json dispara quando o elemento atinge um alvo no estado pedido.
func test_todas_as_reacoes_disparam() -> void:
	await _setup()
	var status: EnemyStatus = game.enemies.status
	var combat: ElementalCombat = game.enemies.combat
	var k := 0
	for r: Dictionary in ContentDB.list("reacoes"):
		k += 1
		var i: int = _spread(k)
		_spread(k, 0.8)
		var state := status.index_of(String(r.estado))
		if bool(r.get("requer_congelado", false)):
			status.freeze(i, 2.0)
		else:
			status.apply(i, state, 10.0, 1.0, false)
		var before := int(combat.reactions_by_id.get(String(r.id), 0))
		game.enemies.hit_element(i, 10.0, ContentDB.element_index(String(r.elemento)))
		_check(
			int(combat.reactions_by_id.get(String(r.id), 0)) == before + 1,
			"reação %s dispara (%s + %s)" % [r.id, r.estado, r.elemento]
		)


## Inimigos de teste separados (20 m entre grupos) para que um teste não afete o outro.
func _spread(group: int, offset: float = 0.0) -> int:
	var at: Vector3 = game.player.global_position + Vector3(6.0 + offset, 0.0, group * 20.0)
	return game.enemies.spawn_at(at, 1.0e6)
