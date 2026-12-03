class_name RunOptionsPanel
extends MenuList
## Tela da partida: missão, bioma, dificuldade e maldições. Biomas e a dificuldade Lenda
## são liberados vencendo; as maldições somam recompensa.

signal changed

var meta: MetaProgress
var setup: RunSetup


func _ready() -> void:
	option_pressed.connect(_on_pressed)


func refresh() -> void:
	clear()
	if meta == null or setup == null:
		return
	section("Missão")
	for m: Dictionary in ContentDB.list("missoes"):
		var state := "escolhido" if String(setup.mission_id) == m.id else "normal"
		var reward := " · +%d Ecos" % int(m.recompensa) if int(m.recompensa) > 0 else ""
		var title := MainMenu.MISSION_NAME if m.id == "padrao" else String(m.nome)
		option("missao", String(m.id), title, String(m.descricao) + reward, state)
	section("Bioma")
	for b: Dictionary in ContentDB.list("biomas"):
		var unlocked := meta.profile.is_unlocked("biomas", String(b.id))
		var state := "escolhido" if String(setup.biome_id) == b.id else "normal"
		var detail := String(b.descricao)
		if not unlocked:
			state = "bloqueado"
			detail = (
				"Vença em %s para liberar."
				% ContentDB.entry("biomas", String(b.desbloqueio.bioma)).nome
			)
		option("bioma", String(b.id), String(b.nome), detail, state)
	section("Dificuldade")
	for d: Dictionary in ContentDB.list("dificuldades"):
		var state := "escolhido" if String(setup.difficulty_id) == d.id else "normal"
		if not is_difficulty_unlocked(String(d.id)):
			state = "bloqueado"
		var detail := "%s · recompensa x%s" % [d.descricao, MainMenu._decimal(float(d.recompensa))]
		option("dificuldade", String(d.id), String(d.nome), detail, state)
	section("Maldições", "Opcionais: deixam a partida mais difícil e dão mais Ecos.")
	for c: Dictionary in ContentDB.list("maldicoes"):
		var on := setup.curses.has(StringName(c.id))
		var detail := "%s · +%d%% Ecos" % [c.descricao, roundi(float(c.recompensa) * 100)]
		option("maldicao", String(c.id), String(c.nome), detail, "escolhido" if on else "normal")


func is_difficulty_unlocked(id: String) -> bool:
	var rule: Dictionary = ContentDB.entry("dificuldades", id).get("desbloqueio", {})
	return rule.get("tipo", "livre") == "livre" or meta.victories >= int(rule.get("quantidade", 1))


func _on_pressed(group: String, id: String) -> void:
	match group:
		"missao":
			setup.mission_id = StringName(id)
		"bioma":
			if not meta.profile.is_unlocked("biomas", id):
				return
			setup.biome_id = StringName(id)
		"dificuldade":
			if not is_difficulty_unlocked(id):
				return
			setup.difficulty_id = StringName(id)
		"maldicao":
			var curse := StringName(id)
			if setup.curses.has(curse):
				setup.curses.erase(curse)
			else:
				setup.curses.append(curse)
	refresh()
	changed.emit()


static func selection_name(p_setup: RunSetup) -> String:
	var mission := ContentDB.entry("missoes", String(p_setup.mission_id))
	var biome := ContentDB.entry("biomas", String(p_setup.biome_id))
	var title := (
		MainMenu.MISSION_NAME
		if p_setup.mission_id == &"padrao"
		else String(mission.get("nome", ""))
	)
	return "%s · %s" % [title, biome.get("nome", "")]
