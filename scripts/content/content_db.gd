class_name ContentDB
extends RefCounted
## Banco de conteúdo do jogo: lê os catálogos em `res://data/*.json` uma vez e guarda em cache.
## Cada arquivo tem `{"versao": 1, "<tabela>": [...]}`. As tabelas de todos os arquivos são
## juntadas num dicionário só (nome da tabela -> lista de entradas com "id").
##
## Para criar conteúdo novo (arma, classe, inimigo, relíquia...), acrescente uma entrada no
## JSON certo e rode os testes: `ContentValidator` confere ids e referências.

const DATA_DIR := "res://data"
const FILES := [
	"elementos",
	"classes",
	"armas",
	"passivas",
	"reliquias",
	"equipamentos",
	"inimigos",
	"chefes",
	"biomas",
	"dificuldades",
	"missoes",
	"conquistas",
	"cosmeticos",
	"personagens",
	"builds",
	"invocacoes",
]

static var _tables := {}
static var _index := {}
static var _loaded := false
static var load_errors: Array[String] = []


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_tables.clear()
	_index.clear()
	load_errors.clear()
	for file_name: String in FILES:
		var path := "%s/%s.json" % [DATA_DIR, file_name]
		if not FileAccess.file_exists(path):
			load_errors.append("arquivo ausente: " + path)
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (parsed is Dictionary):
			load_errors.append("JSON inválido: " + path)
			continue
		for key: String in parsed:
			if key == "versao" or key == "descricao":
				continue
			_tables[key] = parsed[key]
	for name: String in _tables:
		var value: Variant = _tables[name]
		if value is Array:
			var by_id := {}
			for entry: Variant in value:
				if entry is Dictionary and entry.has("id"):
					by_id[String(entry.id)] = entry
			_index[name] = by_id
	for issue in load_errors:
		push_warning("ContentDB: " + issue)


## Recarrega os arquivos (usado pelos testes).
static func reload() -> void:
	_loaded = false
	ensure_loaded()


## A tabela inteira (lista ou valor), ou null.
static func table(name: String) -> Variant:
	ensure_loaded()
	return _tables.get(name)


## Lista de entradas de uma tabela (vazia se não existir).
static func list(name: String) -> Array:
	var value: Variant = table(name)
	return value if value is Array else []


## Uma entrada pelo id (vazio se não existir).
static func entry(name: String, id: String) -> Dictionary:
	ensure_loaded()
	return _index.get(name, {}).get(id, {})


static func has_entry(name: String, id: String) -> bool:
	return not entry(name, id).is_empty()


static func ids(name: String) -> Array[String]:
	var out: Array[String] = []
	for e: Variant in list(name):
		if e is Dictionary and e.has("id"):
			out.append(String(e.id))
	return out


static func table_names() -> Array:
	ensure_loaded()
	return _tables.keys()


## Índice de um elemento (0 = físico), ou -1.
static func element_index(id: String) -> int:
	var elements := list("elementos")
	for i in elements.size():
		if elements[i].id == id:
			return i
	return -1


static func element_id(index: int) -> String:
	var elements := list("elementos")
	return String(elements[index].id) if index >= 0 and index < elements.size() else "fisico"


static func element_color(index: int) -> Color:
	var elements := list("elementos")
	if index < 0 or index >= elements.size():
		return Color.WHITE
	return Color.html(String(elements[index].cor))
