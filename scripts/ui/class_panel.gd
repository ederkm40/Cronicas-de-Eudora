class_name ClassPanel
extends MenuList
## Tela de personagens e classes: escolher a classe (o personagem dela vem junto), comprar
## classes bloqueadas com Ecos e ver as subclasses com a maestria pedida.
## "Viajante" é o personagem original, sem classe.

signal changed

var meta: MetaProgress
var setup: RunSetup


func _ready() -> void:
	option_pressed.connect(_on_pressed)


func refresh() -> void:
	clear()
	if meta == null or setup == null:
		return
	section("Personagem", "Toque numa classe para escolher. As bloqueadas custam Ecos.")
	var free_state := "escolhido" if String(setup.class_id) == "" else "normal"
	option("classe", "", MainMenu.CHARACTER_NAME, "Viajante · sem classe · Raio arcano", free_state)
	for c: Dictionary in ContentDB.list("classes"):
		var id := String(c.id)
		var unlocked := meta.profile.is_unlocked("classes", id)
		var state := "escolhido" if String(setup.class_id) == id else "normal"
		var detail := (
			"%s · %s · Maestria %d"
			% [
				c.papel,
				WeaponCatalog.definition(StringName(c.arma_inicial)).name,
				meta.profile.mastery_level(id)
			]
		)
		if not unlocked:
			state = "bloqueado"
			detail = "Desbloquear: %d Ecos · %s" % [PlayerProfile.class_cost(id), c.papel]
		option("classe", id, String(c.nome), detail, state)
	if String(setup.class_id) != "":
		_subclasses(ContentDB.entry("classes", String(setup.class_id)))


func _subclasses(c: Dictionary) -> void:
	section(
		"Subclasses de %s" % c.nome,
		"Escolhidas no nível %d da partida." % RunLoadout.SUBCLASS_LEVEL
	)
	var level := meta.profile.mastery_level(String(c.id))
	for s: Dictionary in c.subclasses:
		var needed := int(s.desbloqueio.maestria)
		var lock := "" if level >= needed else " · pede maestria %d" % needed
		line("%s — %s%s" % [s.nome, s.estilo, lock], UiStyle.TEXT if lock == "" else UiStyle.MUTED)
	line("Passiva: %s — %s" % [c.passiva.nome, c.passiva.descricao])


## Escolhe a classe (compra se preciso). Devolve true se ficou escolhida.
func choose(id: String) -> bool:
	if id != "" and not meta.profile.is_unlocked("classes", id):
		var cost := PlayerProfile.class_cost(id)
		if meta.read_only or meta.ecos < cost:
			return false
		meta.ecos -= cost
		meta.profile.unlock("classes", id)
		meta.save()
	setup.class_id = StringName(id)
	setup.character_id = RunSetup.DEFAULT_CHARACTER
	for p: Dictionary in ContentDB.list("personagens"):
		if id != "" and p.classe == id:
			setup.character_id = StringName(p.id)
	refresh()
	changed.emit()
	return true


func _on_pressed(_group: String, id: String) -> void:
	choose(id)


## Nome da escolha atual (para a tela inicial).
static func selection_name(p_setup: RunSetup) -> String:
	if String(p_setup.class_id) == "":
		return MainMenu.CHARACTER_NAME
	var character := ContentDB.entry("personagens", String(p_setup.character_id))
	var c := ContentDB.entry("classes", String(p_setup.class_id))
	return "%s (%s)" % [character.get("nome", ""), c.get("nome", "")]
