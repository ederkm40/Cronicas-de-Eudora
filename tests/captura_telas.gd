extends SceneTree
## Captura de tela de uma partida real num tamanho de janela (ferramenta de desenvolvimento,
## fora do CI). Precisa de tela (no Linux sem tela: xvfb-run) e do renderizador de verdade:
##   xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tests/captura_telas.gd \
##     -- --largura=390 --altura=844 --estado=chefe --saida=/tmp/hud.png
## Estados: combate, lirios, chefe, levelup, bau, pausa, detalhes, resultados.
## 0.10-alpha: `--classe=` e `--bioma=` (padrão mago/brejo); estados `exercito` (horda, lacaios
## e restos) e `chefe_exercito` (chefe com lacaios em cena), pensados para o Necromante na
## Necrópole; `--inimigos=` muda o tamanho da horda (padrão 140).
## Menu (0.8-alpha): menu:inicio, menu:personagens, menu:missoes, menu:equipamento,
## menu:colecao, menu:loja, menu:configuracoes (Personagens com o Mago escolhido e o
## Necromante bloqueado à vista; Missões com o Caçador).

const MAIN_SCENE := "res://scenes/main.tscn"
const MENU_SCENE := "res://scenes/menu.tscn"


func _init() -> void:
	var args := {
		"largura": "390",
		"altura": "844",
		"estado": "combate",
		"saida": "/tmp/hud.png",
		"classe": "mago",
		"bioma": "brejo",
		"inimigos": "140",
	}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--") and arg.contains("="):
			var parts := arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1]
	_run.call_deferred(args)


func _run(args: Dictionary) -> void:
	GameSettings.path = "user://captura_configuracoes.json"
	MetaProgress.path = "user://captura_progresso.json"
	root.size = Vector2i(int(args.largura), int(args.altura))
	if String(args.estado).begins_with("menu"):
		await _menu(String(args.estado).get_slice(":", 1), String(args.saida))
		return
	var run := RunSetup.new()
	run.class_id = StringName(args.classe)
	run.biome_id = StringName(args.bioma)
	RunSetup.current = run
	var game: Node = (load(MAIN_SCENE) as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await _frames(5)
	game.player.invulnerable = true
	_give_weapons(game, String(args.estado))
	var horde := int(args.inimigos)
	for k in horde:
		var angle := TAU * k / float(horde)
		var p: Vector3 = game.player.global_position
		# 0.10: alterna o inimigo comum com os tipos do bioma; 3 elites (uma de cada modificador).
		var kind := EnemyTypes.COMUM
		if not EnemyTypes.biome_kinds.is_empty() and k % 3 != 0:
			kind = EnemyTypes.biome_kinds[k % EnemyTypes.biome_kinds.size()]
		var where: Vector3 = p + Vector3(cos(angle), 0, sin(angle)) * (5.0 + k % 9)
		game.enemies.spawn_at(where, -1.0, kind, k / 7 + 1 if k < 21 and k % 7 == 0 else 0)
	await _frames(90)
	game.orbs.collected.disconnect(game._on_xp_collected)  # sem level-up no meio da captura
	while game.level_up_panel.is_open() or game.expansion.chest_panel.is_open():
		var aberto: LevelUpPanel = game.level_up_panel
		if game.expansion.chest_panel.is_open():
			aberto = game.expansion.chest_panel  # baú de elite que caiu durante a espera
		aberto._unlock_timer = 0.0
		aberto.choose(0)
		await _frames(2)
	match String(args.estado):
		"combate":
			game.director.start_rift()
		"lirios":
			game.expansion.region.start()
		"chefe", "chefe_exercito":
			game.start_encounter()
		"levelup":
			game.progression.add_xp(game.progression.xp_to_next())
		"bau":
			game.expansion.chests.spawn(game.player.global_position, "epico", "elite_blindado")
		"pausa":
			game.open_pause()
		"detalhes":
			game.open_details()
		"resultados":
			game.player.invulnerable = false
			game.player.take_damage(1.0e9, "captura")
	await _frames(45)
	while String(args.estado) != "levelup" and game.level_up_panel.is_open():
		game.level_up_panel._unlock_timer = 0.0
		game.level_up_panel.choose(0)
		await _frames(30)
	while String(args.estado) != "bau" and game.expansion.chest_panel.is_open():
		game.expansion.chest_panel._unlock_timer = 0.0
		game.expansion.chest_panel.choose(0)
		await _frames(30)
	var image := root.get_texture().get_image()
	image.save_png(String(args.saida))
	print("captura: ", args.saida, " ", image.get_size())
	quit()


## Armas da captura: o Mago com fogo, gelo e raio; nos estados de exército, a necromancia.
func _give_weapons(game: Node, state: String) -> void:
	if state.ends_with("exercito"):
		for id: StringName in [
			&"cripta_de_ossos",
			&"aljava_ossea",
			&"grimorio_espectral",
			&"estandarte_dos_mortos",
			&"ruptura_de_restos",
		]:
			game.arsenal.acquire(id)
		game.arsenal.level_up(&"cripta_de_ossos")
		game.arsenal.level_up(&"cripta_de_ossos")
	else:
		for id: StringName in [
			&"orbe_glacial", &"cetro_do_trovao", &"foco_arcano", &"chuva_de_fogo"
		]:
			game.arsenal.acquire(id)
		game.arsenal.level_up(&"cajado_de_brasas")
		game.arsenal.level_up(&"cajado_de_brasas")
	game._sync_weapons()


func _menu(screen: String, output: String) -> void:
	RunSetup.current = null
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await _frames(5)
	menu.class_panel().choose("mago")
	menu.show_screen(MainMenu.MISSIONS)
	menu.run_options_panel().button_for("missao", "cacador").pressed.emit()
	menu.show_screen(StringName(screen if screen != "" else "inicio"))
	if screen == "personagens_bloqueado":
		menu.show_screen(MainMenu.CHARACTERS)
		menu.class_panel().button_for("classe", "necromante").pressed.emit()
	await _frames(30)
	var image := root.get_texture().get_image()
	image.save_png(output)
	print("captura: ", output, " ", image.get_size())
	quit()


func _frames(n: int) -> void:
	for i in n:
		await process_frame
