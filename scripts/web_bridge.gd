extends Node
## Ponte de testes para o navegador. Existe só na build "Web QA" (funcionalidade de
## exportação `qa`), usada pelos testes do Playwright no CI. A build de produção ("Web"),
## publicada no site e nas prévias, exclui este arquivo (`exclude_filter` do preset) e
## `main.gd` só carrega a ponte quando a funcionalidade `qa` existe. Sem `class_name` de
## propósito: nada no jogo depende desta classe.
##
## Funciona no menu (MainMenu: `tela` = "menu") e na partida (`tela` = "partida").
## A cada 0,1 s escreve o estado da partida em `window.__eudora` (posição, vida, nível,
## esquivas, tela de level-up, tela de resultados, chefe) e a posição dos botões na tela,
## em frações da tela (0 a 1). Assim os testes do Playwright tocam nos botões de verdade.
## Também lê comandos de `window.__eudoraComandos` para preparar situações (dar XP, chamar
## o chefe, armas, horda, fenda), sem atalhos no caminho que está sendo testado (toque,
## gesto, botão).

const INTERVAL := 0.1

var _game: Node
var _timer := 0.0
var _active := false
var _target: Button  ## Último cartão do menu pedido com "ver:grupo:id".


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_game = get_parent()
	if not (OS.has_feature("web") and OS.has_feature("qa")):
		return
	_active = true
	# Termina com "void 0": o eval não devolve objetos do JS para o Godot converter.
	var setup := "window.__eudoraComandos = window.__eudoraComandos || []; void 0"
	JavaScriptBridge.eval(setup, true)


func _process(delta: float) -> void:
	if not _active:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = INTERVAL
	_run_commands()
	JavaScriptBridge.eval("window.__eudora = %s; void 0" % JSON.stringify(snapshot()), true)


func _run_commands() -> void:
	var raw: Variant = JavaScriptBridge.eval(
		"JSON.stringify((window.__eudoraComandos || []).splice(0))", true
	)
	if not (raw is String):
		return
	var list: Variant = JSON.parse_string(raw)
	if not (list is Array):
		return
	for command in list:
		execute(str(command))


## Executa um comando de teste ("nome" ou "nome:valor").
func execute(command: String) -> void:
	var parts := command.split(":")
	var value := parts[1] if parts.size() > 1 else ""
	if _game is MainMenu:
		_menu_command(parts)
		return
	var enemies: EnemyManager = _game.enemies
	match parts[0]:
		"xp":
			_game.progression.add_xp(int(value))
		"hordas":
			enemies.spawning_enabled = value == "1"
		"invulneravel":
			_game.player.invulnerable = value == "1"
		"limpar":
			while enemies.count > 0:
				enemies._remove(enemies.count - 1)
		"chefe":
			_game.start_encounter()
		"chefe_vida":
			if enemies.boss_index() != -1:
				enemies._hp[enemies.boss_index()] = float(value)
		"morrer":
			_game.player.invulnerable = false
			_game.player.take_damage(1.0e9, "teste")
		"armas":
			for id: StringName in [&"lamina_orbital", &"aura_de_brasas"]:
				_game.arsenal.acquire(id)
			_game._sync_weapons()
		"fenda":
			_game.director.start_rift()
		"horda":
			for k in int(value):
				var angle := TAU * k / maxf(1.0, float(value))
				var offset := Vector3(cos(angle), 0.0, sin(angle)) * (6.0 + k % 7)
				enemies.spawn_at(_game.player.global_position + offset)


## Menu: "ecos:N", "ver:grupo:id" (rola até o cartão; o toque é do Playwright, de verdade)
## e "medir_desempenho" (abre a cena de medição de desempenho).
func _menu_command(parts: PackedStringArray) -> void:
	var menu: MainMenu = _game
	if parts[0] == "ecos":
		menu.meta.ecos = int(parts[1])
		menu.show_screen(menu.current_screen())
	elif parts[0] == "ver" and parts.size() == 3:
		var list: MenuList = (
			menu.class_panel() if parts[1] == "classe" else menu.run_options_panel()
		)
		_target = list.button_for(parts[1], parts[2])
		if _target:
			menu.scroll_to(_target)
	elif parts[0] == "medir_desempenho":
		# Cena de estresse da 0.11-alpha (só existe na build de QA): ver StressBenchmark.
		get_tree().change_scene_to_file.call_deferred("res://scenes/benchmark.tscn")
	elif parts[0] == "topo":
		var card: Control = (
			menu.character_summary()
			if menu.current_screen() == MainMenu.CHARACTERS
			else menu.mission_summary()
		)
		menu.scroll_to(card)


func snapshot() -> Dictionary:
	if _game is MainMenu:
		return menu_snapshot()
	var player: Player = _game.player
	var panel: LevelUpPanel = _game.level_up_panel
	var results: ResultsScreen = _game.results
	var enemies: EnemyManager = _game.enemies
	var weapons := {}
	for id in _game.arsenal.owned_ids():
		weapons[String(id)] = _game.arsenal.level(id)
	var boss_index := enemies.boss_index()
	return {
		"tela": "partida",
		"partida": _game.get_instance_id(),
		"tempo": _game.elapsed(),
		"pausado": get_tree().paused,
		"x": player.global_position.x,
		"z": player.global_position.z,
		"vida": player.hp,
		"vida_max": player.max_hp,
		"classe": String(_game.setup.class_id),
		"missao": String(_game.setup.mission_id),
		"vivo": player.alive,
		"nivel": _game.progression.level,
		"xp_total": _game.progression.total_xp,
		"esquivas": player.dodges_used,
		"gestos_esquiva": _game.joystick.dodge_gestures,
		"esquiva_pronta": player.dodge_ready(),
		"inimigos": enemies.count,
		"abates": _game.kills(),
		"armas": weapons,
		"fim": _game.is_over(),
		"vitoria": _game.is_victory(),
		"chefe": boss_index != -1,
		"chefe_vida": enemies.hp_of(boss_index) if boss_index != -1 else 0.0,
		"painel":
		{
			"aberto": panel.is_open(),
			"travado": panel.is_locked(),
			"opcoes": panel.choice_ids().map(func(id: StringName) -> String: return String(id)),
			"cartoes": panel.card_buttons().map(_rect),
			"bloquear": panel.lock_buttons().map(_rect),
			"trocar": _rect(panel.reroll_button()),
			"trocas": _game.offers.rerolls_left,
			"bloqueios": _game.offers.banishes_left,
		},
		"resultados":
		{
			"aberto": results.is_open(),
			"reiniciar": _rect(results.restart_button()),
			"menu": _rect(results.menu_button()),
			"titulo": results.title_text(),
		},
		"pausa":
		{
			"aberta": _game.pause_menu.is_open(),
			"botao": _rect(_game.hud.pause_button()),
			"mao": _rect(_game.pause_menu.option_button("mao")),
			"continuar": _rect(_game.pause_menu.resume_button()),
			"encerrar": _rect(_game.pause_menu.quit_button()),
			"canhoto": _game.settings.left_handed(),
		},
		"joystick_ativo": _game.joystick.is_active(),
		"hud": _hud_snapshot(),
	}


## HUD responsivo (0.7-alpha): modo do layout, blocos na tela, ícones do arsenal e o painel
## de detalhes da build, para os testes de tela estreita no navegador.
func _hud_snapshot() -> Dictionary:
	var hud: Hud = _game.hud
	var blocks := {}
	var controls := hud.key_controls()
	for key: String in controls:
		blocks[key] = _rect(controls[key])
	var details: BuildDetailsPanel = _game.details
	return {
		"modo": UiLayout.MODE_NAMES[hud.mode],
		"largo": hud.wide,
		"blocos": blocks,
		"armas": hud.arsenal.chips().map(_rect),
		"detalhes":
		{
			"aberto": details.is_open(),
			"fechar": _rect(details.close_button()),
			"texto": details.text().left(600),
		},
	}


func menu_snapshot() -> Dictionary:
	var menu: MainMenu = _game
	var buttons := {}
	for screen in [MainMenu.CHARACTERS, MainMenu.MISSIONS, MainMenu.SHOP, MainMenu.SETTINGS]:
		buttons[String(screen)] = _rect(menu.nav_button(screen))
	var back: Button = menu.back_button()
	return {
		"tela": "menu",
		"menu":
		{
			"id": menu.get_instance_id(),
			"tela": String(menu.current_screen()),
			"jogar": _rect(menu.play_button()),
			"botoes": buttons,
			"voltar": _rect(back) if back else [],
			"ecos": menu.meta.ecos,
			"mao": _rect(menu.settings_panel().option_button("mao")),
			"canhoto": menu.settings.left_handed(),
			"comprar_vigor": _rect(menu.shop_panel().buy_button(MetaProgress.VIGOR)),
			"vigor": menu.meta.level_of(MetaProgress.VIGOR),
			"classe": String(menu.setup.class_id),
			"missao": String(menu.setup.mission_id),
			"selecao": menu._selection.text,
			"resumo_personagem": menu.character_summary().text(),
			"resumo_missao": menu.mission_summary().text(),
			"acao": _rect(menu.character_summary().action_button()),
			"alvo": _rect(_target) if is_instance_valid(_target) else [],
			"cartao_personagem": _rect(menu.character_summary()),
			"cartao_missao": _rect(menu.mission_summary()),
		},
	}


## Retângulo do controle em frações da área visível: [x, y, largura, altura].
func _rect(control: Control) -> Array:
	if control == null:
		return []
	var size := get_viewport().get_visible_rect().size
	var r := control.get_global_rect()
	return [r.position.x / size.x, r.position.y / size.y, r.size.x / size.x, r.size.y / size.y]
