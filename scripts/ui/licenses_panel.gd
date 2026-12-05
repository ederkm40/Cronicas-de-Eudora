class_name LicensesPanel
extends MenuList
## Tela "Licenças" do menu (0.11-alpha): créditos e avisos legais do que vai no jogo.
##
## - O jogo: autoria e conteúdo (tudo feito para o projeto; sons e música gerados em código).
## - Godot Engine: o texto da licença MIT e os componentes de terceiros do motor, com as
##   licenças completas. Tudo é lido do próprio motor que está rodando
##   (`Engine.get_license_text`, `get_copyright_info`, `get_license_info`), e não copiado à
##   mão: a lista sempre corresponde ao executável publicado.
## - Componentes de terceiros do jogo (addons, fontes, imagens, sons): lidos de
##   `res://data/licencas.json`, o mesmo manifesto que a verificação automática
##   (`tools/licencas/verificar_dependencias.py`) confere.
## - Ferramentas usadas só no desenvolvimento (não vão no jogo), para transparência.
##
## Os textos longos (componentes do motor e as licenças completas) abrem com um toque: a tela
## abre leve no celular e o texto só é montado quando alguém pede.

signal layout_changed(focus: Control)  ## A tela foi remontada; `focus` deve ficar à vista.

const MANIFEST := "res://data/licencas.json"
const TOGGLE_HEIGHT := 72

var _manifest := {}
var _expanded := {}  ## seção -> bool
var _toggles := {}  ## seção -> Button


func refresh() -> void:
	clear()
	_toggles.clear()
	_manifest = load_manifest()
	var game: Dictionary = _manifest.get("jogo", {})
	section(String(game.get("nome", "Crônicas de Eudora")))
	line(String(game.get("conteudo", "")), UiStyle.TEXT)
	line(String(game.get("licenca", "")))

	var engine: Dictionary = _manifest.get("motor", {})
	section(
		"Godot Engine — licença MIT",
		"Este jogo foi feito com o Godot Engine %s (godotengine.org)." % engine.get("versao", "")
	)
	line(Engine.get_license_text(), UiStyle.TEXT)

	var components := Engine.get_copyright_info()
	section(
		"Componentes do motor (%d)" % components.size(),
		"Partes de terceiros incluídas no Godot, com os autores e a licença de cada uma."
	)
	_toggle("componentes", "Mostrar a lista")
	if _expanded.get("componentes", false):
		line(component_list(components))

	var licenses := Engine.get_license_info()
	section(
		"Textos completos das licenças (%d)" % licenses.size(),
		"Cada licença citada na lista de componentes do motor."
	)
	for id: String in licenses:
		_toggle("licenca:" + id, id)
		if _expanded.get("licenca:" + id, false):
			line(String(licenses[id]))

	section("Componentes de terceiros do jogo")
	var extras: Array = _manifest.get("componentes", [])
	if extras.is_empty():
		line(
			"Nenhum. O jogo não usa addons, fontes, imagens, modelos, sons ou músicas de terceiros.",
			UiStyle.TEXT
		)
	for c: Dictionary in extras:
		line("%s %s — %s" % [c.get("nome", ""), c.get("versao", ""), c.get("licenca", "")])
		if String(c.get("aviso", "")) != "":
			line(String(c.aviso))

	var tools: Array = _manifest.get("ferramentas_desenvolvimento", [])
	section(
		"Usadas só no desenvolvimento",
		"Ferramentas de teste e verificação do projeto. Não fazem parte do jogo."
	)
	var names: PackedStringArray = []
	for t: Dictionary in tools:
		names.append("%s (%s)" % [t.get("nome", ""), t.get("licenca", "")])
	line(", ".join(names))


## Lê o manifesto. Sem o arquivo (não deveria acontecer), a tela mostra só o motor.
static func load_manifest() -> Dictionary:
	if not FileAccess.file_exists(MANIFEST):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	return parsed if parsed is Dictionary else {}


## Uma linha por componente: nome, autores (copyright) e licenças.
static func component_list(components: Array) -> String:
	var lines: PackedStringArray = []
	for c: Dictionary in components:
		var owners: PackedStringArray = []
		var ids: PackedStringArray = []
		for part: Dictionary in c.get("parts", []):
			for owner: String in part.get("copyright", []):
				if not owners.has(owner):
					owners.append(owner)
			var license := String(part.get("license", ""))
			if license != "" and not ids.has(license):
				ids.append(license)
		lines.append("• %s — © %s — %s" % [c.get("name", ""), "; ".join(owners), ", ".join(ids)])
	return "\n".join(lines)


func is_expanded(key: String) -> bool:
	return _expanded.get(key, false)


func toggle_button(key: String) -> Button:
	return _toggles.get(key)


## Abre ou fecha um texto longo e remonta a tela.
func toggle(key: String) -> void:
	_expanded[key] = not _expanded.get(key, false)
	refresh()
	layout_changed.emit(_toggles.get(key))


func _toggle(key: String, title: String) -> void:
	var open: bool = _expanded.get(key, false)
	var button := UiStyle.button(
		("▾ " if open else "▸ ") + title, 22, TOGGLE_HEIGHT, UiStyle.Kind.QUIET
	)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(toggle.bind(key))
	add_child(button)
	_toggles[key] = button
