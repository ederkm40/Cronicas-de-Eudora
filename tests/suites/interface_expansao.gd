extends "res://tests/suites/base.gd"
## Interface da expansão: telas novas do menu, escolha de classe e de partida, equipamento,
## cosméticos, coleção, e a escolha chegando à partida. Tudo por toques (pressed).

const MENU_SCENE := "res://scenes/menu.tscn"
const TITLES_TO_CHECK := [&"personagens", &"missoes", &"equipamento", &"colecao", &"loja"]
const TESTS := [
	"test_menu_tem_seis_botoes_e_cabe_em_pe",
	"test_escolher_classe_livre",
	"test_classe_bloqueada_pede_ecos",
	"test_bioma_bloqueado_e_maldicao_alterna",
	"test_jogar_leva_classe_e_bioma_para_a_partida",
	"test_equipar_e_reciclar_pela_tela",
	"test_cosmetico_compra_e_veste",
	"test_colecao_mostra_conquistas_e_bestiario",
	"test_hud_nao_ganha_elementos_novos",
]


func _open_menu(meta_setup: Callable = Callable()) -> MainMenu:
	await _close_game()
	paused = false
	RunSetup.current = null
	_delete_save()
	if meta_setup.is_valid():
		var meta := MetaProgress.load_from(TEST_SAVE)
		meta_setup.call(meta)
		meta.save()
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	runner.root.add_child(menu)
	current_scene = menu
	game = menu
	await process_frame
	return menu


func test_menu_tem_seis_botoes_e_cabe_em_pe() -> void:
	var menu := await _open_menu()
	for screen in [MainMenu.EQUIPMENT, MainMenu.COLLECTION]:
		var button := menu.nav_button(screen)
		_check(button != null and button.is_visible_in_tree(), "botão %s" % screen)
		button.pressed.emit()
		_check(menu.current_screen() == screen, "abre %s" % screen)
		_check(menu.back_button().is_visible_in_tree(), "tem Voltar")
		menu.back()
	var home := menu.play_button().get_parent() as Control
	_check(home.get_combined_minimum_size().y <= 1180.0, "a inicial cabe em pé")
	for screen in TITLES_TO_CHECK:
		_check(menu.nav_button(screen).size.y >= 88.0, "botão grande para o polegar")


func test_escolher_classe_livre() -> void:
	var menu := await _open_menu()
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	var panel: ClassPanel = menu._classes
	var mage := panel.button_for("classe", "mago")
	_check(mage != null and mage.is_visible_in_tree(), "cartão do Mago")
	mage.pressed.emit()
	_check(menu.setup.class_id == &"mago", "Mago escolhido")
	_check(menu.setup.character_id == &"ilsa_vantera", "personagem da classe")
	_check(panel.button_for("classe", "mago").text.begins_with("✔"), "marcado como escolhido")
	menu.back()
	_check(menu._selection.text.contains("Mago"), "a inicial mostra a escolha")


func test_classe_bloqueada_pede_ecos() -> void:
	var menu := await _open_menu(func(m: MetaProgress) -> void: m.ecos = 100)
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	var panel: ClassPanel = menu._classes
	_check(panel.button_for("classe", "necromante").text.contains("80 Ecos"), "mostra o preço")
	panel.button_for("classe", "necromante").pressed.emit()
	# 0.8-alpha: o toque só mostra a classe no resumo; a compra é no botão do resumo.
	_check(menu.meta.ecos == 100 and menu.setup.class_id == &"", "o toque não compra")
	var card := menu.character_summary()
	_check(card.text().contains("BLOQUEADO") and card.text().contains("80 Ecos"), "resumo")
	card.action_button().pressed.emit()
	_check(menu.meta.ecos == 20, "pagou 80 Ecos")
	_check(menu.meta.profile.is_unlocked("classes", "necromante"), "desbloqueou")
	_check(menu.setup.class_id == &"necromante", "e escolheu")
	panel.button_for("classe", "paladino").pressed.emit()
	card.action_button().pressed.emit()
	_check(menu.setup.class_id == &"necromante", "sem Ecos, não troca para o Paladino")
	var saved := MetaProgress.load_from(TEST_SAVE)
	_check(
		saved.profile.is_unlocked("classes", "necromante") and saved.ecos == 20, "salvou a compra"
	)


func test_bioma_bloqueado_e_maldicao_alterna() -> void:
	var menu := await _open_menu()
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	var panel: RunOptionsPanel = menu._run_options
	panel.button_for("bioma", "brejo").pressed.emit()
	_check(menu.setup.biome_id == &"planicie", "brejo bloqueado")
	panel.button_for("dificuldade", "lenda").pressed.emit()
	_check(menu.setup.difficulty_id == &"viajante", "Lenda bloqueada sem vitória")
	panel.button_for("maldicao", "horda").pressed.emit()
	_check(menu.setup.curses == [&"horda"], "maldição ligada")
	panel.button_for("maldicao", "horda").pressed.emit()
	_check(menu.setup.curses.is_empty(), "maldição desligada")
	panel.button_for("missao", "cacador").pressed.emit()
	_check(menu.setup.mission_id == &"cacador", "missão escolhida")


func test_jogar_leva_classe_e_bioma_para_a_partida() -> void:
	var unlock := func(m: MetaProgress) -> void: m.profile.unlock("biomas", "picos")
	var menu := await _open_menu(unlock)
	menu._classes.choose("arqueiro")
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	menu._run_options.button_for("bioma", "picos").pressed.emit()
	menu.back()
	menu.play_button().pressed.emit()
	var main: Node = null
	for i in 10:
		await process_frame
		if current_scene != menu and current_scene != null and current_scene.is_inside_tree():
			main = current_scene
			break
	game = main
	_check(main != null and main.has_method("start_encounter"), "abriu a partida")
	if main == null:
		return
	_check(main.expansion.loadout.class_id == "arqueiro", "classe na partida")
	_check(main.expansion.biome.id == "picos", "bioma na partida")
	_check(main.arsenal.owns(&"arco_longo"), "arma do arqueiro")
	RunSetup.current = null


func test_equipar_e_reciclar_pela_tela() -> void:
	var add_items := func(m: MetaProgress) -> void:
		m.profile.add_item(
			{
				"espaco": "anel",
				"raridade": "raro",
				"nome": "Anel feroz",
				"afixos": ["feroz"],
				"unico": "",
				"conjunto": ""
			}
		)
		m.profile.add_item(
			{
				"espaco": "elmo",
				"raridade": "comum",
				"nome": "Elmo",
				"afixos": [],
				"unico": "",
				"conjunto": ""
			}
		)
	var menu := await _open_menu(add_items)
	menu.nav_button(MainMenu.EQUIPMENT).pressed.emit()
	var panel: EquipmentPanel = menu._equipment
	panel.button_for("item", "1").pressed.emit()
	_check(int(menu.meta.profile.data.equipado.anel) == 1, "equipou o anel")
	_check(_has_text(menu, "Anel feroz ·"), "aparece como equipado")
	panel.button_for("modo", "reciclar").pressed.emit()
	var ecos := menu.meta.ecos
	panel.button_for("item", "2").pressed.emit()
	_check(menu.meta.ecos > ecos and menu.meta.profile.items().size() == 1, "reciclou o elmo")
	_check(MetaProgress.load_from(TEST_SAVE).profile.items().size() == 1, "salvou")


func test_cosmetico_compra_e_veste() -> void:
	var menu := await _open_menu(func(m: MetaProgress) -> void: m.ecos = 50)
	menu.nav_button(MainMenu.EQUIPMENT).pressed.emit()
	var panel: EquipmentPanel = menu._equipment
	panel.button_for("cosmetico", "cor_rubi").pressed.emit()
	_check(
		menu.meta.ecos == 10 and menu.meta.profile.data.cosmetico == "cor_rubi", "comprou e vestiu"
	)
	panel.button_for("cosmetico", "cor_ouro").pressed.emit()
	_check(menu.meta.profile.data.cosmetico == "cor_rubi", "sem Ecos, não compra")
	RunSetup.current = null
	await _new_game(false, true)
	_check(game.player.body_color == Color.html("#e0304a"), "a cor chega à partida")


func test_colecao_mostra_conquistas_e_bestiario() -> void:
	var seed_profile := func(m: MetaProgress) -> void:
		m.profile.record_enemy("errante", 5)
		m.profile.unlock("conquistas", "primeiros_passos")
		m.profile.unlock("reliquias_liberadas", "coracao_de_geada")
	var menu := await _open_menu(seed_profile)
	menu.nav_button(MainMenu.COLLECTION).pressed.emit()
	_check(_has_text(menu, "Conquistas (1/30)"), "contagem de conquistas")
	_check(_has_text(menu, "Errante — 5 abates"), "bestiário")
	_check(_has_text(menu, "Arsenal (63 armas)"), "arsenal completo")
	_check(_has_text(menu, "Bestiário (1/38)"), "contagem do bestiário")
	# 0.8-alpha: relíquias de região dizem de onde vêm e se já foram liberadas.
	_check(_has_text(menu, "Picos Gélidos · liberada em todos os baús"), "regional liberada")
	_check(_has_text(menu, "Brejo Sombrio · só no baú da região"), "regional ainda presa")


func test_hud_nao_ganha_elementos_novos() -> void:
	await _new_class_game("mago")
	var controls: int = game.hud.find_children("*", "Control", true, false).size()
	await _new_game()
	var classic: int = game.hud.find_children("*", "Control", true, false).size()
	_check(controls == classic, "a tela de combate não ficou mais carregada (%d)" % controls)


func _has_text(node: Node, text: String) -> bool:
	for child in node.find_children("*", "Label", true, false):
		var label := child as Label
		if label.is_visible_in_tree() and text in label.text:
			return true
	return false
