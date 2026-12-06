extends SceneTree
## Teste rápido sem tela: roda uma partida simulada de ponta a ponta e confere o básico.
## Uso: godot --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd
## Sai com código 0 se tudo passou e 1 se algo falhou.
##
## Roteiro: abre o menu e toca em JOGAR -> joystick (toque e arraste) -> teclado (D)
## -> esquiva (Espaço) -> anda em círculos coletando orbes -> escolhe a primeira oferta
## sempre que sobe de nível (pode ser arma nova)
## -> aos 20 s força um elite e uma Fenda do Eco -> aos 40 s pausa com Esc e retoma
## -> aos 59,8 s força um level-up (e, com classe, um baú) para que o fim sempre caia com
## escolhas abertas -> ao chegar aos 60 s, para de andar e resolve tudo o que estiver pendente:
## espera os cartões destravarem (0,35 s), escolhe até não sobrar level-up nem baú, confere
## que nenhum painel ficou aberto e que a partida voltou a correr -> confere o ciclo inteiro.
##
## Expansão: com `-- --classe=mago --bioma=brejo` (bioma opcional) o roteiro escolhe a classe
## no menu, joga com as armas de dados e, aos 30 s, abre um baú forçado e escolhe a primeira
## opção. Confere dano das armas de dados, baú aberto e o relatório de fim (missão, maestria).
## 0.9-alpha: com `--classe=necromante`, aos 20 s o roteiro pega a Cripta de ossos, a Ruptura
## de restos e o Sino dos mortos pelo caminho das ofertas e confere lacaios, abates e restos.

const SIMULATED_SECONDS := 60.0
const SETTLE_LIMIT := 15.0  ## Segundos reais, depois dos 60 s, para resolver as escolhas.
const RESUME_FRAMES := 10  ## Quadros sem pausa para confirmar que a partida voltou a correr.

var _main: Node
var _menu: Node
var _menu_frames := 0
var _time := 0.0  ## Tempo real da simulação (corre mesmo com a partida pausada).
var _start_pos := Vector3.ZERO
var _touched := false
var _moved_with_joystick := false
var _key_start := Vector3.ZERO
var _key_phase := 0
var _key_play := 0.0  ## Tempo com a tecla D apertada e a partida correndo (sem pausas).
var _key_paused_frames := 0  ## Quadros pausados (level-up) com a tecla D apertada.
var _choices_made := 0
var _paused_frames := 0
var _dodge_phase := 0
var _event_phase := 0  ## 0.4: elite e fenda forçados, depois pausa pelo teclado.
var _pause_seen := false
var _failures: Array[String] = []
var _class_id := ""
var _biome_id := ""
var _chest_phase := 0
var _region_started := false
var _resonance_forced := false
var _challenge_phase := 0  ## 0.8: baú do desafio oferecido aos 50 s, aberto e vencido.
var _final_forced := false  ## Level-up (e baú) forçados perto do fim.
var _opened_before_final := 0  ## Baús abertos antes do baú forçado do fim.
var _settle_time := 0.0
var _resume_elapsed := -1.0
var _resume_frames := 0
var _resumed := false
var _necro_given := false


func _initialize() -> void:
	MetaProgress.path = "user://teste_smoke_progresso.json"
	GameSettings.path = "user://teste_config_simulacao.json"
	if FileAccess.file_exists(MetaProgress.path):
		DirAccess.remove_absolute(MetaProgress.path)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--classe="):
			_class_id = arg.trim_prefix("--classe=")
		elif arg.begins_with("--bioma="):
			_biome_id = arg.trim_prefix("--bioma=")
	# Começa como o jogador: pela cena inicial do projeto (o menu) e o botão JOGAR.
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	_menu = scene.instantiate()
	root.add_child(_menu)
	current_scene = _menu


## Toca em JOGAR no menu e espera a partida abrir (no máximo 2 s).
func _wait_for_game() -> bool:
	_menu_frames += 1
	if _menu_frames == 2:
		_check(_menu is MainMenu, "o jogo deveria abrir no menu")
		if _class_id != "":
			_menu.setup.class_id = StringName(_class_id)
			_menu.setup.character_id = StringName(_class_id)
		if _biome_id != "":
			_menu.setup.biome_id = StringName(_biome_id)
		_menu.play_button().pressed.emit()
	if current_scene != null and current_scene != _menu and current_scene.has_method("elapsed"):
		_main = current_scene
		_check(not is_instance_valid(_menu), "o menu deveria ser liberado ao jogar")
		return false
	if _menu_frames > 120:
		_check(false, "JOGAR deveria abrir a partida")
		for failure in _failures:
			printerr("FALHOU: " + failure)
		quit(1)
		return true
	return false


func _process(delta: float) -> bool:
	if _main == null:
		return _wait_for_game()
	_time += delta
	var player: Player = _main.player

	# Simula um dedo: toca, arrasta para a direita por 1 segundo e solta.
	if not _touched and _time > 0.2:
		_touched = true
		_start_pos = player.global_position
		_send_touch(true, Vector2(360, 900))
		_send_drag(Vector2(460, 900))
	if _touched and not _moved_with_joystick and _time > 1.2:
		_moved_with_joystick = true
		var moved := player.global_position.distance_to(_start_pos)
		_check(moved > 3.0, "joystick deveria mover o jogador (moveu %.2f m)" % moved)
		var right: Vector3 = _main.camera_rig.ground_right()
		var direction := (player.global_position - _start_pos).normalized()
		_check(
			direction.dot(right) > 0.95,
			"arrastar para a direita deveria andar para a direita da tela"
		)
		_send_touch(false, Vector2(460, 900))

	# Teclado: segura D por meio segundo.
	if _key_phase == 0 and _time > 1.5 and not paused:
		_key_phase = 1
		_key_start = player.global_position
		_send_key(KEY_D, true)
	elif _key_phase == 1:
		if paused:
			_key_paused_frames += 1
		else:
			_key_play += delta
	# Meio segundo de partida correndo: uma pausa de level-up no meio não encurta o teste.
	if _key_phase == 1 and _key_play >= 0.5:
		_key_phase = 2
		_send_key(KEY_D, false)
		var offset := player.global_position - _key_start
		_check(
			offset.length() > 1.5,
			(
				"a tecla D deveria mover o jogador (moveu %.2f m: %s; quadros pausados no meio: %d)"
				% [offset.length(), offset, _key_paused_frames]
			)
		)

	# Esquiva pelo teclado.
	if _dodge_phase == 0 and _key_phase == 2 and _time > 2.5 and not paused:
		_dodge_phase = 1
		_send_key(KEY_SPACE, true)
	elif _dodge_phase == 1 and _time > 2.6:
		_dodge_phase = 2
		_send_key(KEY_SPACE, false)

	# Depois dos controles, anda em círculos para coletar orbes.
	if _key_phase == 2:
		player.scripted_input = Vector2.from_angle(_time * 0.6)

	# 0.4: eventos e pausa numa partida real.
	if _event_phase == 0 and _time > 20.0 and not paused:
		_event_phase = 1
		_check(_main.director.spawn_elite() != -1, "o elite deveria aparecer")
		_main.director.start_rift()
	elif _event_phase == 1 and _time > 40.0 and not paused:
		_event_phase = 2
		# Mantém Esc pressionado entre quadros. Enviar pressionar e soltar no mesmo
		# _process pode não atravessar o ciclo de input do Godot no headless.
		_send_key(KEY_ESCAPE, true)
	elif _event_phase == 2 and _time > 40.1:
		_event_phase = 3
		_send_key(KEY_ESCAPE, false)
		_pause_seen = paused and _main.pause_menu.is_open()
		_main.pause_menu.close()

	_expansion_step()

	# Sobe de nível -> escolhe a primeira melhoria assim que os cartões destravam.
	var panel: LevelUpPanel = _main.level_up_panel
	if paused:
		_paused_frames += 1
	if panel.is_open() and not panel.is_locked():
		panel.choose(0)
		_choices_made += 1
	if _class_id != "":
		var chest_panel: LevelUpPanel = _main.expansion.chest_panel
		if chest_panel.is_open() and not chest_panel.is_locked():
			chest_panel.choose(0)
			_chest_phase = 2

	if not player.alive:
		_report()
		return true
	if not _final_forced and _time >= SIMULATED_SECONDS - 0.2:
		_force_final_choices()
	if _time >= SIMULATED_SECONDS:
		return _settle(delta)
	return false


## Perto do fim, força um level-up (e, com classe, um baú no jogador): o encerramento precisa
## lidar com escolhas abertas, e não só quando o acaso as deixa para o último segundo.
func _force_final_choices() -> void:
	_final_forced = true
	var progression: Progression = _main.progression
	progression.add_xp(progression.xp_to_next() - progression.xp)
	if _class_id != "":
		_opened_before_final = _main.expansion.chest_offers.opened
		_main.expansion.chests.spawn(_main.player.global_position, "comum", "teste")


## Depois do tempo mínimo: para de andar e só encerra quando não houver level-up nem baú
## pendente, nenhum painel aberto, a partida sem pausa e o tempo de jogo voltando a correr.
func _settle(delta: float) -> bool:
	_settle_time += delta
	_main.player.scripted_input = Vector2.ZERO
	if _settle_time > SETTLE_LIMIT:
		_check(false, "as escolhas pendentes deveriam se resolver em %.0f s" % SETTLE_LIMIT)
		_report()
		return true
	if _choices_pending():
		_resume_elapsed = -1.0
		return false
	if _resume_elapsed < 0.0:
		_resume_elapsed = _main.elapsed()
		_resume_frames = 0
		return false
	_resume_frames += 1
	if _resume_frames < RESUME_FRAMES:
		return false
	_resumed = _main.elapsed() > _resume_elapsed
	_report()
	return true


## Ainda há algo a resolver: pausa, painel aberto, level-up pendente ou baú esperando.
func _choices_pending() -> bool:
	if paused or _main.level_up_panel.is_open() or _main.progression.pending_level_ups > 0:
		return true
	var expansion: RunExpansion = _main.expansion
	if expansion.chest_panel.is_open() or expansion.pending_chests() > 0:
		return true
	# Com classe, o baú forçado no jogador precisa ter sido aberto (outros baús do mundo podem
	# estar longe, e o jogador parado não os alcança: isso não é escolha pendente).
	return _class_id != "" and expansion.chest_offers.opened <= _opened_before_final


func _report() -> void:
	var player: Player = _main.player
	var enemies: EnemyManager = _main.enemies
	print("Tempo simulado: %.1f s" % _time)
	print("Vida do jogador: %.1f / %.1f (vivo: %s)" % [player.hp, player.max_hp, player.alive])
	if not player.alive:
		print(
			(
				"O jogador morreu aos %.1f s: as verificações das fases seguintes não chegaram a rodar"
				% _time
			)
		)
	print("Inimigos ativos: %d" % enemies.count)
	print("Abates: %d" % _main._kills)
	var progression: Progression = _main.progression
	print(
		(
			"Nível: %d · XP coletada: %d · Melhorias escolhidas: %d"
			% [progression.level, progression.total_xp, _choices_made]
		)
	)
	var stacks := []
	for id in Upgrades.all_ids():
		stacks.append("%s=%d" % [id, _main.upgrades.stacks(id)])
	print("Melhorias: " + ", ".join(stacks))
	var weapons := []
	for id in _main.arsenal.owned_ids():
		weapons.append("%s=%d" % [id, _main.arsenal.level(id)])
	print("Armas: " + ", ".join(weapons))
	var stats: RunStats = _main.stats
	print("Dano por arma: %s · esquivas: %d" % [stats.damage_by_weapon, stats.dodges])
	_check(player.dodges_used == 1, "a tecla Espaço deveria esquivar uma vez")
	_check(stats.total_damage() > 0.0, "o dano causado deveria ser contado")
	_check(_moved_with_joystick, "o teste do joystick não chegou a rodar")
	_check(_key_phase == 2, "o teste do teclado não chegou a rodar")
	_check(_main._kills > 0, "a arma automática deveria matar inimigos")
	_check(enemies.count > 0 or _main._kills > 0, "inimigos deveriam aparecer")
	_check(progression.total_xp > 0, "deveria coletar experiência")
	_check(progression.level >= 2, "deveria subir pelo menos 1 nível em 60 s")
	_check(
		_choices_made == progression.level - 1, "cada nível ganho deveria ter uma opção escolhida"
	)
	_check(_paused_frames > 0, "a partida deveria ter pausado nas escolhas")
	_check(_event_phase == 3, "o roteiro de eventos e pausa não chegou ao fim")
	_check(_pause_seen, "Esc deveria abrir a pausa com as configurações")
	var played := 0
	for sound in _main.sounds.played:
		played += _main.sounds.played[sound]
	print(
		(
			"Sons tocados: %d · estouros de abate: %d · fenda ativa: %s"
			% [played, _main.feel.pops, _main.director.rift_active]
		)
	)
	_check(played > 0, "os sons deveriam tocar")
	# Música adaptativa (0.11-alpha): o diretor existe, gerou ou está gerando, e a partida
	# pediu um estado (a geração começa no menu e continua aos poucos na partida).
	var music := MusicDirector.find(self)
	_check(music != null, "o diretor de música deveria existir")
	if music != null:
		print(
			(
				"Música: estado %s · peça %s · geração %d%% · decks tocando %d"
				% [
					music.state,
					music.piece,
					int(music.render_progress() * 100),
					music.playing_decks()
				]
			)
		)
		_check(music.state != &"", "a partida deveria pedir um estado de música")
		_check(music.playing_decks() <= 2, "a música nunca usa mais que 2 decks")
	_check(_main.feel.pops > 0, "os abates deveriam ter estouro no chão")
	# 0.12-alpha: EnemyManager dividido (comportamentos e grade) e estados com máscara de bits.
	_check(enemies._b is EnemyBehaviors, "os comportamentos dos inimigos deveriam estar ligados")
	var masked := 0
	for i in enemies.count:
		masked += int((enemies.status._mask[i] != 0) == (enemies.status.active_count(i) > 0))
	_check(masked == enemies.count, "a máscara de estados deveria bater com os acúmulos")
	_check(not SystemTimings.enabled, "a medição por sistema fica desligada na partida")
	_check(not paused or not player.alive, "a partida não deveria terminar presa na pausa")
	if player.alive:
		print(
			(
				"Encerramento: %.2f s para resolver as escolhas finais · level-ups pendentes: %d"
				% [_settle_time, progression.pending_level_ups]
			)
		)
		_check(_final_forced, "o level-up final forçado deveria ter acontecido")
		_check(progression.pending_level_ups == 0, "nenhum level-up deveria ficar pendente")
		_check(not _main.level_up_panel.is_open(), "o painel de level-up deveria estar fechado")
		_check(not _main.expansion.chest_panel.is_open(), "o painel do baú deveria estar fechado")
		_check(_main.expansion.pending_chests() == 0, "nenhum baú deveria ficar esperando")
		_check(_resumed, "a partida deveria voltar a correr depois das escolhas")
	if _class_id != "":
		_report_expansion()
	if _failures.is_empty():
		print("SMOKE TEST: OK")
		quit(0)
	else:
		for failure in _failures:
			printerr("FALHOU: " + failure)
		quit(1)


## Expansão: aos 30 s, um baú raro aparece no jogador (abre por proximidade).
func _expansion_step() -> void:
	_region_step()
	_resonance_step()
	_challenge_step()
	_necromancy_step()
	if _class_id == "" or _chest_phase != 0 or _time < 30.0 or paused:
		return
	_chest_phase = 1
	var expansion: RunExpansion = _main.expansion
	expansion.chests.spawn(_main.player.global_position, "raro", "teste")


## 0.7-alpha: com ressonância (Mago), enche o recurso aos 45 s para a habilidade disparar
## e soltar o eco numa partida real, sem depender do acaso.
func _resonance_step() -> void:
	if _class_id == "" or paused or _resonance_forced or _time < 45.0:
		return
	var mechanics: ClassMechanics = _main.expansion.mechanics
	if not mechanics.has_resonance():
		return
	_resonance_forced = true
	mechanics.cooldown = 0.0
	mechanics.charge = 0.0
	mechanics.gain("abate", 9999.0)  # enche pelo caminho do jogo: dispara ao ficar cheio


## 0.9-alpha: o Necromante recebe três armas de necromancia pelo caminho das ofertas.
func _necromancy_step() -> void:
	if _class_id != "necromante" or paused or _necro_given or _time < 20.0:
		return
	_necro_given = true
	for id: StringName in [&"cripta_de_ossos", &"ruptura_de_restos", &"sino_dos_mortos"]:
		if _main.arsenal.can_acquire(id):
			_main.offers.apply(id, _main.player, _main.weapon)
	_main._sync_weapons()


## 0.7-alpha: num bioma com evento regional, começa o evento aos 35 s e vai até cada lírio.
func _region_step() -> void:
	if _class_id == "" or paused or _time < 35.0:
		return
	var region: RegionEvent = _main.expansion.region
	if not region.is_enabled():
		return
	if not _region_started:
		_region_started = true
		region.start()
	elif region.active and _time > 39.0 and not region.lily_positions().is_empty():
		_main.player.global_position = region.lily_positions()[0]


## 0.8-alpha: aos 50 s o Baú do desafio aparece; o jogador vai até ele, os elites chegam e
## são derrotados (dano direto, pelo mesmo caminho das armas) para o baú épico sair.
func _challenge_step() -> void:
	if _class_id == "" or paused or _time < 50.0:
		return
	var challenge: ChallengeChest = _main.expansion.challenge
	match _challenge_phase:
		0:
			_challenge_phase = 1
			challenge.offer()
		1:
			_main.player.global_position = challenge.position_of_chest()
			if challenge.is_active():
				_challenge_phase = 2
		2:
			var enemies: EnemyManager = _main.enemies
			for i in range(enemies.count - 1, -1, -1):
				# Uma morte pode levar outras junto (a lista encolhe mais de um): pula o que sumiu.
				if i >= enemies.count:
					continue
				if enemies._elite[i] != EnemyTypes.SEM_ELITE and enemies.boss_index() != i:
					enemies.damage(i, 1.0e7, &"teste")
			if not challenge.is_active():
				_challenge_phase = 3


## Expansão: confere a classe, as armas de dados, o baú e o relatório de fim.
func _report_expansion() -> void:
	var expansion: RunExpansion = _main.expansion
	# 0.10-alpha: decoração do chão do bioma numa partida real (peças em volta do jogador).
	var decor: BiomeDecor = expansion.obstacles.decor
	_check(decor != null, "o bioma da partida deveria ter decoração no chão")
	if decor:
		print("Decoração: %d peças em %d MultiMesh" % [decor.instance_total(), decor.layer_count()])
		_check(decor.instance_total() > 0, "a decoração deveria acompanhar o jogador")
	var data_damage := 0.0
	for id: Variant in expansion.skills.damage_by_weapon:
		data_damage += float(expansion.skills.damage_by_weapon[id])
	print(
		(
			"Classe: %s · bioma: %s · armas de dados: %s · dano delas: %.0f · baús: %d"
			% [
				_class_id,
				_main.setup.biome_id,
				expansion.skills.weapon_ids(),
				data_damage,
				expansion.chest_offers.opened,
			]
		)
	)
	_check(String(_main.setup.class_id) == _class_id, "a classe escolhida no menu deveria valer")
	_check(not expansion.skills.weapon_ids().is_empty(), "a classe deveria ter arma de dados")
	_check(data_damage > 0.0, "as armas de dados deveriam causar dano")
	_check(_chest_phase == 2, "o baú forçado deveria abrir e ter uma opção escolhida")
	_check(expansion.chest_offers.opened >= 1, "o baú deveria contar como aberto")
	if expansion.region.is_enabled():
		print(
			(
				"Evento regional: completos %d · falhos %d · bolhas %d (acertos %d)"
				% [
					expansion.region.completed,
					expansion.region.failed,
					expansion.region.bubbles_popped,
					expansion.region.bubble_hits,
				]
			)
		)
		_check(expansion.region.completed >= 1, "o evento regional deveria completar")
		_check(expansion.region.bubbles_popped >= 1, "as bolhas deveriam estourar")
	print(
		(
			"Baú do desafio: vencidos %d · perdidos %d · ignorados %d"
			% [expansion.challenge.won, expansion.challenge.lost, expansion.challenge.ignored]
		)
	)
	_check(expansion.challenge.won == 1, "o desafio forçado deveria ser vencido")
	if expansion.mechanics.has_resonance():
		print("Ecos da ressonância: %s" % [expansion.mechanics.echoes])
		_check(expansion.mechanics.casts >= 1, "a habilidade deveria disparar com o recurso cheio")
		_check(not expansion.mechanics.echoes.is_empty(), "a Ruptura deveria soltar ecos")
	if _class_id == "necromante":
		var army: MinionArmy = expansion.skills.army
		print("Lacaios: %s" % [army.report()])
		_check(_necro_given and int(army.stats.invocados) >= 4, "deveria erguer lacaios")
		_check(int(army.stats.abates) >= 1, "os lacaios deveriam abater inimigos")
		var corpse_use := int(army.stats.restos_detonados) + int(army.stats.revenantes)
		_check(corpse_use >= 1, "os restos deveriam ser detonados ou reanimados")
	expansion.finish(false, _time, _main._kills)
	_check(not expansion.last_report.is_empty(), "o fim da partida deveria gerar o relatório")
	print("Relatório da expansão: %s" % [expansion.extra_lines()])


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _send_touch(pressed: bool, position: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.pressed = pressed
	event.position = position
	Input.parse_input_event(event)


func _send_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _send_drag(position: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = position
	event.relative = Vector2(100, 0)
	Input.parse_input_event(event)
