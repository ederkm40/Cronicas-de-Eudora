extends RefCounted
## Cargas provocadas pela cena de estresse (0.12-alpha), conforme o cenário
## (stress_scenarios.gd). Cada carga tem um ritmo (por segundo ou a cada N segundos) e é
## aplicada no tempo do jogo, com o sorteio fixo da cena: a mesma carga em qualquer
## velocidade de máquina. Só usa a interface pública dos sistemas do jogo (as mesmas
## chamadas que armas, inimigos e eventos fazem numa partida).
##
## `active = false` desliga tudo (fase de recuperação).

## Sons de combate que o jogo já toca nas partidas.
const SOUNDS := [&"golpe", &"abate", &"dano", &"explosao", &"orbe", &"magia", &"mao_da_cripta"]
## Estados da música que o cenário alterna (todos os da partida, menos vitória e derrota).
const MUSIC := [&"exploracao", &"combate", &"combate_intenso", &"evento", &"chefe", &"chefe_furia"]
## Pares de elementos que, em sequência, provocam reações (ver data/elementos.json).
const ELEMENT_PAIRS := [
	["agua", "raio"],
	["fogo", "gelo"],
	["veneno", "fogo"],
	["agua", "fogo"],
	["sombra", "luz"],
	["fogo", "vento"],
]

var game: Node
var config := {}
var rng: RandomNumberGenerator
var active := true
## Quantas vezes cada carga foi aplicada (vai para o relatório).
var applied := {}

var _acc := {}  ## carga -> acumulador de tempo
var _music_index := 0
var _pair_index := 0
var _lacaio_weapon := {}


func setup(game_node: Node, scenario: Dictionary, random: RandomNumberGenerator) -> void:
	game = game_node
	config = scenario
	rng = random
	for key in [
		"elites_cada_s",
		"projeteis_por_s",
		"explosoes_por_s",
		"reacoes_por_s",
		"estados_por_s",
		"baus_cada_s",
		"sons_por_s",
		"musica_cada_s",
		"fenda_cada_s",
	]:
		_acc[key] = 0.0
		applied[key] = 0
	applied["zonas"] = 0
	applied["lacaios_invocados"] = 0
	if float(config.get("musica_cada_s", 0.0)) > 0.0 and game.music != null:
		# A troca de música é do cenário: os gatilhos da partida param de pedir estados.
		game.music.process_mode = Node.PROCESS_MODE_DISABLED


## Uma passada: aplica o que venceu desde o último quadro.
func tick(delta: float) -> void:
	if not active or game == null or not game.player.alive:
		return
	_keep_hazards()
	_keep_minions()
	_rate("projeteis_por_s", delta, _enemy_projectile)
	_rate("explosoes_por_s", delta, _explosion)
	_rate("reacoes_por_s", delta, _reaction)
	_rate("estados_por_s", delta, _status)
	_rate("sons_por_s", delta, _sound)
	_every("elites_cada_s", delta, _elite)
	_every("baus_cada_s", delta, _chest)
	_every("musica_cada_s", delta, _music)
	_every("fenda_cada_s", delta, _rift)


## Carga "por segundo": quantas couberem no tempo passado (pode ser mais de uma por quadro).
func _rate(key: String, delta: float, action: Callable) -> void:
	var per_second := float(config.get(key, 0.0))
	if per_second <= 0.0:
		return
	_acc[key] += delta * per_second
	while _acc[key] >= 1.0:
		_acc[key] -= 1.0
		action.call()
		applied[key] += 1


## Carga "a cada N segundos".
func _every(key: String, delta: float, action: Callable) -> void:
	var period := float(config.get(key, 0.0))
	if period <= 0.0:
		return
	_acc[key] += delta
	if _acc[key] >= period:
		_acc[key] -= period
		action.call()
		applied[key] += 1


func _around_player(near: float, far: float) -> Vector3:
	var angle := rng.randf() * TAU
	var where: Vector3 = (
		game.player.global_position
		+ Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(near, far)
	)
	where.y = 0.0
	return where


func _random_enemy() -> int:
	var count: int = game.enemies.count
	return -1 if count == 0 else rng.randi() % count


func _keep_hazards() -> void:
	var wanted := int(config.get("zonas", 0))
	while wanted > 0 and game.hazards.count < mini(wanted, game.hazards.max_zones):
		game.hazards.add(_around_player(2.0, 9.0))
		applied["zonas"] += 1


## Mantém o exército no alvo com invocações temporárias (a mesma chamada do Sino e da Adaga).
func _keep_minions() -> void:
	var wanted := int(config.get("lacaios_alvo", 0))
	if wanted <= 0:
		return
	var army: MinionArmy = game.expansion.skills.army
	if army.minions.size() >= wanted:
		return
	if _lacaio_weapon.is_empty():
		for w: Dictionary in game.expansion.skills.weapons:
			if String(w.get("behavior", "")) == "lacaio":
				_lacaio_weapon = w
				break
	if _lacaio_weapon.is_empty():
		return
	applied["lacaios_invocados"] += army.summon_temporary(
		_lacaio_weapon, wanted - army.minions.size(), 20.0
	)


func _enemy_projectile() -> void:
	var from := _around_player(6.0, 9.0)
	var to_player: Vector3 = game.player.global_position - from
	game.enemy_projectiles.fire(from, to_player, 6.5, 4.0, 3.5, EnemyTypes.ATIRADOR)


func _explosion() -> void:
	var color := Color(1.0, 0.6, 0.2, 0.8)
	game.effects.burst(_around_player(0.0, 8.0), 0.3, rng.randf_range(1.5, 3.0), 0.4, color)


## Dois golpes seguidos de elementos que reagem entre si, no mesmo inimigo: estado + reação.
func _reaction() -> void:
	var index := _random_enemy()
	if index == -1 or index == game.enemies.boss_index():
		return
	var pair: Array = ELEMENT_PAIRS[_pair_index % ELEMENT_PAIRS.size()]
	_pair_index += 1
	var id: int = game.enemies.id_of(index)
	game.enemies.hit_element(index, 2.0, ContentDB.element_index(pair[0]), &"estresse")
	# O primeiro golpe pode ter matado (e trocado os índices): confere pelo id.
	if index < game.enemies.count and game.enemies.id_of(index) == id:
		game.enemies.hit_element(index, 2.0, ContentDB.element_index(pair[1]), &"estresse")


func _status() -> void:
	var index := _random_enemy()
	if index == -1:
		return
	game.enemies.apply_effects(index, 1.0, 2.0, 1.5, Vector3.ZERO)


func _sound() -> void:
	game.sounds.play(SOUNDS[rng.randi() % SOUNDS.size()], rng.randf_range(0.9, 1.1))


func _elite() -> void:
	game.director.spawn_elite()


## Um baú perto do caminho do jogador (que anda em círculo): ele passa por cima e abre.
func _chest() -> void:
	var chests: WorldChests = game.expansion.chests
	chests.spawn(_around_player(1.0, 2.5), "comum", "comum")


func _music() -> void:
	var director := MusicDirector.find(game.get_tree())
	if director == null:
		return
	director.request(MUSIC[_music_index % MUSIC.size()])
	_music_index += 1


func _rift() -> void:
	if not game.director.rift_active:
		game.director.start_rift()
