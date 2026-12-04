class_name RunOptionsPanel
extends MenuList
## Tela da partida: missão, bioma, dificuldade e maldições. Biomas e a dificuldade Lenda
## são liberados vencendo; as maldições somam recompensa.

signal changed
signal shown(id: String)  ## O resumo deve mostrar outra missão (escolhida ou só vista).

var meta: MetaProgress
var setup: RunSetup
var shown_mission := ""  ## Missão mostrada no resumo (0.8-alpha).
var _synced := false


func _ready() -> void:
	option_pressed.connect(_on_pressed)


func refresh() -> void:
	clear()
	if meta == null or setup == null:
		return
	if not _synced:
		shown_mission = String(setup.mission_id)
		_synced = true
	section("Missão", "Toque numa missão para escolher e ver os detalhes no resumo.")
	for m: Dictionary in ContentDB.list("missoes"):
		option(
			"missao",
			String(m.id),
			SelectionInfo.mission_title(m),
			_mission_detail(m),
			_mission_state(m)
		)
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


func _mission_state(m: Dictionary) -> String:
	if SelectionInfo.mission_lock(meta, m) != "":
		return "bloqueado_foco" if shown_mission == m.id else "bloqueado"
	if String(setup.mission_id) == m.id:
		return "escolhido"
	return "concluido" if meta.profile.counter("missao_" + String(m.id)) > 0 else "normal"


func _mission_detail(m: Dictionary) -> String:
	var lock := SelectionInfo.mission_lock(meta, m)
	if lock != "":
		return "Bloqueada: %s" % lock
	var reward := " · +%d Ecos" % int(m.recompensa) if int(m.recompensa) > 0 else ""
	var done := " · concluída" if meta.profile.counter("missao_" + String(m.id)) > 0 else ""
	return String(m.descricao) + reward + done


## Volta o resumo para a escolha atual (ao entrar na tela).
func sync_with_setup() -> void:
	_synced = false
	refresh()


func is_difficulty_unlocked(id: String) -> bool:
	var rule: Dictionary = ContentDB.entry("dificuldades", id).get("desbloqueio", {})
	return rule.get("tipo", "livre") == "livre" or meta.victories >= int(rule.get("quantidade", 1))


func _on_pressed(group: String, id: String) -> void:
	match group:
		"missao":
			shown_mission = id
			if SelectionInfo.mission_lock(meta, ContentDB.entry("missoes", id)) == "":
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
	if group == "missao":
		shown.emit(id)


static func selection_name(p_setup: RunSetup) -> String:
	var mission := ContentDB.entry("missoes", String(p_setup.mission_id))
	var biome := ContentDB.entry("biomas", String(p_setup.biome_id))
	return "%s · %s" % [SelectionInfo.mission_title(mission), biome.get("nome", "")]
