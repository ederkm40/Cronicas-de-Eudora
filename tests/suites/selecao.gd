extends "res://tests/suites/base.gd"
## Seleção de personagem e de missão (0.8-alpha). Reproduz os bugs da 0.7: o resumo no alto
## ficava em "Personagem padrão"/"Partida padrão" com qualquer escolha, e mostrava "Vida: 0" e
## "Velocidade: 0,0 m/s" no jogo exportado. Agora o resumo segue a escolha, mostra os números
## que a partida usa, e a escolha é a que vai para a partida.

const MENU_SCENE := "res://scenes/menu.tscn"
const TESTS := [
	"test_valores_base_sao_constantes",
	"test_resumo_segue_cada_classe",
	"test_resumo_da_classe_bloqueada_mostra_preco",
	"test_selecao_sobrevive_a_navegacao",
	"test_resumo_segue_cada_missao",
	"test_missao_bloqueada_nao_e_escolhida",
	"test_missao_concluida_e_progresso",
	"test_condicoes_acompanham_bioma",
	"test_vida_do_resumo_e_a_da_partida",
	"test_partida_usa_a_missao_escolhida",
	"test_save_guarda_conclusoes_sem_migrar",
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


static func _unlock_all(m: MetaProgress) -> void:
	for c: Dictionary in ContentDB.list("classes"):
		m.profile.unlock("classes", String(c.id))


## A causa do "Vida: 0": o valor padrão de um @export não existe no jogo exportado.
func test_valores_base_sao_constantes() -> void:
	_check(Player.BASE_MAX_HP == 100.0 and Player.BASE_SPEED == 5.0, "constantes do jogador")
	var player := Player.new()
	_check(player.base_max_hp == Player.BASE_MAX_HP, "o @export usa a constante (vida)")
	_check(player.move_speed == Player.BASE_SPEED, "o @export usa a constante (velocidade)")
	player.free()
	_check(SelectionInfo.encounter_time() == 600.0, "hora do chefe lida da constante")


func test_resumo_segue_cada_classe() -> void:
	var menu := await _open_menu(_unlock_all)
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	var panel: ClassPanel = menu._classes
	var card := menu.character_summary()
	for c: Dictionary in ContentDB.list("classes"):
		var id := String(c.id)
		panel.button_for("classe", id).pressed.emit()
		var text := card.text()
		var person := SelectionInfo._character_of(id)
		_check(menu.setup.class_id == StringName(id), "%s escolhido" % id)
		_check(card.info.estado == "escolhido", "%s: estado escolhido" % id)
		_check(text.contains(String(person.nome)), "%s: nome do personagem" % id)
		_check(text.contains("Classe: %s" % c.nome), "%s: classe" % id)
		_check(not text.contains(MainMenu.CHARACTER_NAME), "%s: não é o padrão" % id)
		_check(not text.contains("Vida inicial: 0\n"), "%s: vida não é 0" % id)
		_check(not text.contains("Velocidade: 0,0"), "%s: velocidade não é 0" % id)
		var weapon := String(WeaponCatalog.definition(StringName(c.arma_inicial)).name)
		_check(text.contains("Arma inicial: %s" % weapon), "%s: arma inicial" % id)
		_check(text.contains("Passiva: %s" % c.passiva.nome), "%s: passiva" % id)
		_check(text.contains("Especializações"), "%s: especializações" % id)
		_check(panel.button_for("classe", id).text.begins_with("✔"), "%s: cartão marcado" % id)
	panel.button_for("classe", "").pressed.emit()
	_check(card.text().contains("Vida inicial: 100"), "Viajante: vida 100")
	_check(card.text().contains("Velocidade: 5,0 m/s"), "Viajante: velocidade 5,0")
	_check(card.text().contains("Arma inicial: Raio arcano"), "Viajante: Raio arcano")


func test_resumo_da_classe_bloqueada_mostra_preco() -> void:
	var menu := await _open_menu(func(m: MetaProgress) -> void: m.ecos = 50)
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	var panel: ClassPanel = menu._classes
	var card := menu.character_summary()
	panel.button_for("classe", "mago").pressed.emit()
	panel.button_for("classe", "necromante").pressed.emit()
	_check(menu.setup.class_id == &"mago", "olhar a bloqueada não troca a escolha")
	_check(card.info.estado == "bloqueado", "estado bloqueado")
	_check(card.text().contains("Custa 80 Ecos (você tem 50)"), "preço e saldo")
	_check(card.action_button().visible, "botão de desbloquear")
	_check(panel.button_for("classe", "necromante").text.begins_with("×"), "marca de bloqueio")
	card.action_button().pressed.emit()
	_check(menu.setup.class_id == &"mago" and menu.meta.ecos == 50, "sem Ecos, nada muda")
	panel.button_for("classe", "guerreiro").pressed.emit()
	_check(card.info.estado == "escolhido" and not card.action_button().visible, "liberada")


func test_selecao_sobrevive_a_navegacao() -> void:
	var menu := await _open_menu()
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	menu._classes.button_for("classe", "arqueiro").pressed.emit()
	menu._classes.button_for("classe", "necromante").pressed.emit()  # só olha (bloqueada)
	menu.back()
	_check(menu._selection.text.contains("Arqueiro"), "a inicial mostra o Arqueiro")
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	menu._run_options.button_for("missao", "cacador").pressed.emit()
	menu.back()
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	var card := menu.character_summary()
	_check(card.text().contains("Classe: Arqueiro"), "volta mostrando a escolha, não a vista")
	_check(card.info.estado == "escolhido", "e como escolhida")
	menu.back()
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	_check(menu.mission_summary().text().contains("Caçador"), "missão mantida")
	_check(menu._run_options.button_for("missao", "cacador").text.begins_with("✔"), "marcada")


func test_resumo_segue_cada_missao() -> void:
	var unlock := func(m: MetaProgress) -> void:
		m.victories = 1
		m.profile.unlock("biomas", "santuario")
		m.profile.unlock("biomas", "necropole")
	var menu := await _open_menu(unlock)
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	var card := menu.mission_summary()
	for m: Dictionary in ContentDB.list("missoes"):
		var id := String(m.id)
		menu._run_options.button_for("missao", id).pressed.emit()
		var text := card.text()
		_check(menu.setup.mission_id == StringName(id), "%s escolhida" % id)
		_check(card.info.estado == "escolhido", "%s: estado" % id)
		_check(text.contains(SelectionInfo.mission_title(m)), "%s: nome" % id)
		_check(text.contains(String(m.descricao)), "%s: descrição" % id)
		_check(text.contains("Objetivo: "), "%s: objetivo" % id)
		_check(text.contains("Recompensa: "), "%s: recompensa" % id)
		_check(text.contains("Progresso: "), "%s: progresso" % id)
		_check(text.contains("Chefe: "), "%s: condições" % id)
		if int(m.recompensa) > 0:
			_check(text.contains("+%d Ecos" % int(m.recompensa)), "%s: Ecos" % id)
		_check(not text.contains("%d"), "%s: sem formato cru" % id)
	_check(card.text().contains("Derrotar o chefe em Necrópole Silente."), "objetivo do bioma")


func test_missao_bloqueada_nao_e_escolhida() -> void:
	var menu := await _open_menu()
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	var panel: RunOptionsPanel = menu._run_options
	var card := menu.mission_summary()
	for id in ["matador_de_chefes", "explorador"]:
		_check(panel.button_for("missao", id).text.begins_with("×"), "%s marcada bloqueada" % id)
		panel.button_for("missao", id).pressed.emit()
		_check(menu.setup.mission_id == &"padrao", "%s não é escolhida" % id)
		_check(card.info.estado == "bloqueado", "%s: resumo bloqueado" % id)
		_check(card.text().contains("Bloqueada: libere"), "%s: diz o que falta" % id)
	menu.back()
	_check(menu._selection.text.contains(MainMenu.MISSION_NAME), "a inicial segue na padrão")


func test_missao_concluida_e_progresso() -> void:
	var meta := MetaProgress.new()
	var report := RunRewards.apply(meta, {"mission": "cacador", "kills": 900, "seconds": 300.0})
	_check(report.mission and meta.profile.counter("missao_cacador") == 1, "conta por missão")
	var done := func(m: MetaProgress) -> void: m.profile.add_counter("missao_cacador", 2)
	var menu := await _open_menu(done)
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	var panel: RunOptionsPanel = menu._run_options
	_check(panel.button_for("missao", "cacador").text.begins_with("★"), "cartão concluído")
	panel.button_for("missao", "sobrevivente").pressed.emit()
	panel.button_for("missao", "cacador").pressed.emit()
	_check(menu.mission_summary().text().contains("concluída 2 vez(es)"), "progresso")


func test_condicoes_acompanham_bioma() -> void:
	var unlock := func(m: MetaProgress) -> void: m.profile.unlock("biomas", "brejo")
	var menu := await _open_menu(unlock)
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	var card := menu.mission_summary()
	_check(card.text().contains("Planície do Eco"), "bioma atual")
	menu._run_options.button_for("bioma", "brejo").pressed.emit()
	_check(card.text().contains("Brejo Sombrio"), "o resumo segue o bioma")
	_check(card.text().contains("Matriarca do lodo"), "e o chefe do bioma")
	menu._run_options.button_for("maldicao", "horda").pressed.emit()
	_check(card.text().contains("Maldições ligadas: 1"), "e as maldições")


## O número do resumo é o mesmo da partida (classe, Loja e equipamento).
func test_vida_do_resumo_e_a_da_partida() -> void:
	for id in ["mago", "barbaro"]:
		var buy := func(m: MetaProgress) -> void:
			_unlock_all(m)
			m._levels[MetaProgress.VIGOR] = 2
		var menu := await _open_menu(buy)
		menu._classes.choose(id)
		var info := SelectionInfo.character(menu.meta, menu.setup, id)
		var expected := -1
		for line: String in info.linhas:
			if line.begins_with("Vida inicial: "):
				expected = int(line.substr(14))
		var main := await _play(menu)
		_check(main != null, "%s: abriu a partida" % id)
		if main == null:
			return
		_check(expected > 100 or id == "mago", "%s: Loja na conta" % id)
		_check(roundi(main.player.max_hp) == expected, "%s: vida %d" % [id, expected])
		RunSetup.current = null


func test_partida_usa_a_missao_escolhida() -> void:
	var menu := await _open_menu()
	menu.nav_button(MainMenu.MISSIONS).pressed.emit()
	menu._run_options.button_for("missao", "colecionador").pressed.emit()
	menu.nav_button(MainMenu.CHARACTERS).pressed.emit()
	menu._classes.button_for("classe", "guerreiro").pressed.emit()
	var main := await _play(menu)
	_check(main != null, "abriu a partida")
	if main == null:
		return
	_check(main.setup.mission_id == &"colecionador", "missão escolhida na partida")
	_check(main.expansion.loadout.class_id == "guerreiro", "classe escolhida na partida")
	RunSetup.current = null


func _play(menu: MainMenu) -> Node:
	menu.back()
	menu.play_button().pressed.emit()
	for i in 10:
		await process_frame
		if current_scene != menu and current_scene != null and current_scene.is_inside_tree():
			game = current_scene
			return current_scene
	return null


## As conclusões por missão ficam em "contadores" (dicionário livre do perfil): o save
## continua na versão 3, um save da 0.7 sem elas abre igual, e elas sobrevivem a salvar e abrir.
func test_save_guarda_conclusoes_sem_migrar() -> void:
	await _close_game()
	_delete_save()
	var old := {
		"versao": 3,
		"ecos": 12,
		"perfil": {"contadores": {"missoes": 2}, "reliquias_liberadas": ["lirio_do_brejo"]},
	}
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var meta := MetaProgress.load_from(TEST_SAVE)
	_check(meta.ecos == 12 and meta.profile.counter("missoes") == 2, "save da 0.7 abre igual")
	_check(meta.profile.counter("missao_cacador") == 0, "sem conclusões por missão ainda")
	RunRewards.apply(meta, {"mission": "cacador", "kills": 801, "seconds": 100.0})
	_check(meta.save(), "salvou")
	var again := MetaProgress.load_from(TEST_SAVE)
	_check(again.profile.counter("missao_cacador") == 1, "conclusão guardada")
	_check(again.profile.counter("missoes") == 3, "total antigo continua contando")
	_check(int(again.to_dict().get("versao", 0)) == 3, "save continua v3")
	_check(again.profile.is_unlocked("reliquias_liberadas", "lirio_do_brejo"), "nada se perdeu")
