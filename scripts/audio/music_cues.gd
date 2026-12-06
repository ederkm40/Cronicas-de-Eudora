class_name MusicCues
extends Node
## Escolhe o estado da música a partir do que acontece na partida (0.11-alpha). Só lê o
## estado do jogo (não muda nada nele) e pede ao MusicDirector, 4 vezes por segundo:
##
## - fim da partida: vitória ou derrota (toca uma vez e trava);
## - chefe vivo: chefe; da 2ª fase em diante, chefe em fúria;
## - Fenda aberta, evento de região ou desafio ativo: evento especial;
## - senão, pela quantidade de inimigos vivos: exploração, combate ou combate intenso, com
##   folga (histerese) para não ficar trocando quando o número oscila perto do limite;
## - pausa: a música abaixa.

@export var combat_enemies := 25  ## A partir de quantos inimigos é combate.
@export var intense_enemies := 110  ## A partir de quantos inimigos é combate intenso.
@export var hysteresis := 0.7  ## Para sair de um nível, o número cai abaixo de 70% do limite.
@export var interval := 0.25

var game: Node  ## Main
var director: MusicDirector
var level := 0  ## 0 exploração, 1 combate, 2 combate intenso
var _timer := 0.0
var _finished := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	director = MusicDirector.ensure(get_tree())
	director.render_budget_usec = 2500  # na partida, a geração divide o quadro com o jogo
	director.release()
	director.set_ducked(false)
	update()


func _exit_tree() -> void:
	if director != null and is_instance_valid(director):
		director.render_budget_usec = 8000
		director.set_ducked(false)


func _process(delta: float) -> void:
	var clock := SystemTimings.begin()
	_tick(delta)
	SystemTimings.end(&"audio", clock)


func _tick(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = interval
		update()


## Estado que a partida pede agora.
func desired_state() -> StringName:
	if game.is_over():
		return &"vitoria" if game.is_victory() else &"derrota"
	if game.enemies.boss_index() != -1:
		return &"chefe_furia" if game.boss.phase >= 2 else &"chefe"
	if _event_active():
		return &"evento"
	var count: int = game.enemies.count
	if level < 2 and count >= intense_enemies:
		level = 2
	elif level == 2 and count < intense_enemies * hysteresis:
		level = 1
	if level < 1 and count >= combat_enemies:
		level = 1
	elif level == 1 and count < combat_enemies * hysteresis:
		level = 0
	return [&"exploracao", &"combate", &"combate_intenso"][level]


func update() -> void:
	if game == null or director == null:
		return
	if _finished:
		return
	var wanted := desired_state()
	director.request(wanted)
	_finished = wanted == &"vitoria" or wanted == &"derrota"
	director.set_ducked(get_tree().paused and not game.is_over())


func _event_active() -> bool:
	if game.director.rift_active:
		return true
	var expansion: RunExpansion = game.expansion
	if expansion == null:
		return false
	if expansion.region != null and expansion.region.active:
		return true
	return expansion.challenge != null and expansion.challenge.is_active()
