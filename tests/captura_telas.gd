extends SceneTree
## Captura de tela de uma partida real num tamanho de janela (ferramenta de desenvolvimento,
## fora do CI). Precisa de tela (no Linux sem tela: xvfb-run) e do renderizador de verdade:
##   xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tests/captura_telas.gd \
##     -- --largura=390 --altura=844 --estado=chefe --saida=/tmp/hud.png
## Estados: combate, lirios, chefe, levelup, bau, pausa, detalhes, resultados.
## Menu (0.8-alpha): menu:inicio, menu:personagens, menu:missoes, menu:equipamento,
## menu:colecao, menu:loja, menu:configuracoes (Personagens com o Mago escolhido e o
## Necromante bloqueado à vista; Missões com o Caçador).

const MAIN_SCENE := "res://scenes/main.tscn"
const MENU_SCENE := "res://scenes/menu.tscn"


func _init() -> void:
	var args := {"largura": "390", "altura": "844", "estado": "combate", "saida": "/tmp/hud.png"}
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
	run.class_id = &"mago"
	run.biome_id = &"brejo"
	RunSetup.current = run
	var game: Node = (load(MAIN_SCENE) as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await _frames(5)
	game.player.invulnerable = true
	for id: StringName in [&"orbe_glacial", &"cetro_do_trovao", &"foco_arcano", &"chuva_de_fogo"]:
		game.arsenal.acquire(id)
	game.arsenal.level_up(&"cajado_de_brasas")
	game.arsenal.level_up(&"cajado_de_brasas")
	game._sync_weapons()
	for k in 140:
		var angle := TAU * k / 140.0
		var p: Vector3 = game.player.global_position
		game.enemies.spawn_at(p + Vector3(cos(angle), 0, sin(angle)) * (5.0 + k % 9))
	await _frames(90)
	game.orbs.collected.disconnect(game._on_xp_collected)  # sem level-up no meio da captura
	while game.level_up_panel.is_open():
		game.level_up_panel.choose(0)
		await _frames(2)
	match String(args.estado):
		"combate":
			game.director.start_rift()
		"lirios":
			game.expansion.region.start()
		"chefe":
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
	var image := root.get_texture().get_image()
	image.save_png(String(args.saida))
	print("captura: ", args.saida, " ", image.get_size())
	quit()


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
