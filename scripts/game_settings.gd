class_name GameSettings
extends RefCounted
## Configurações do jogador, salvas em `user://configuracoes.json` (separado do progresso).
## Controles para um dedo: mão (destro/canhoto, espelha a interface e o joystick fixo),
## modo do joystick (flutuante ou fixo), tamanho e altura do joystick fixo dentro de limites
## seguros. Também som, tremor de tela e números de dano.
## Versão 2 (0.7-alpha): acessibilidade. Escala da interface, alto contraste, efeitos
## reduzidos, mensagens longas e a linha de depuração (FPS e inimigos). Um arquivo da versão 1
## é lido normalmente: as chaves novas entram com o padrão e o resto é mantido.
## Versão 3 (0.11-alpha): volumes separados de música, efeitos e interface (0 a 100%, em
## passos de 10). Arquivos das versões 1 e 2 recebem os volumes padrão e mantêm o resto.
## "Som" continua sendo o liga/desliga geral: desligado, cala tudo, inclusive a música.
##
## O arquivo tem versão. Valores desconhecidos ou inválidos voltam ao padrão (o resto é
## mantido) e o motivo fica em `load_issues`; um JSON inválido é copiado como `.corrompido`.

const VERSION := 3
const DEFAULT_PATH := "user://configuracoes.json"
const HANDS := ["destro", "canhoto"]
const MODES := ["flutuante", "fixo"]
const SIZES := {"pequeno": 0.8, "medio": 1.0, "grande": 1.25}
const SIZE_ORDER := ["pequeno", "medio", "grande"]
## Altura do joystick fixo, em fração da tela (0 = topo). Limites seguros: longe das bordas.
const HEIGHTS := {"baixa": 0.84, "media": 0.76, "alta": 0.66}
const HEIGHT_ORDER := ["baixa", "media", "alta"]
const UI_SCALES := {"pequena": 0.9, "normal": 1.0, "grande": 1.15, "maxima": 1.3}
const UI_SCALE_ORDER := ["normal", "grande", "maxima", "pequena"]
const MESSAGES := {"normais": 1.0, "longas": 1.75}
const MESSAGE_ORDER := ["normais", "longas"]
const VOLUME_KEYS := ["volume_musica", "volume_efeitos", "volume_interface"]
const VOLUME_STEP := 10
const DEFAULTS := {
	"mao": "destro",
	"joystick_modo": "flutuante",
	"joystick_tamanho": "medio",
	"joystick_altura": "baixa",
	"som": true,
	"tremor": true,
	"numeros_dano": true,
	"escala_interface": "normal",
	"alto_contraste": false,
	"efeitos_reduzidos": false,
	"mensagens": "normais",
	"depuracao": false,
	"volume_musica": 60,
	"volume_efeitos": 100,
	"volume_interface": 80,
}

static var path := DEFAULT_PATH

var values := DEFAULTS.duplicate()
var load_issues: Array[String] = []
var loaded_version := 0  ## Versão do arquivo lido (0 = não havia arquivo).
var _path := DEFAULT_PATH


static func load_from(file_path: String = "") -> GameSettings:
	var settings := GameSettings.new()
	settings._path = file_path if file_path != "" else path
	if not FileAccess.file_exists(settings._path):
		return settings
	var json := JSON.new()
	var parsed := json.parse(FileAccess.get_file_as_string(settings._path))
	if parsed != OK or not (json.data is Dictionary):
		DirAccess.copy_absolute(settings._path, settings._path + ".corrompido")
		settings.load_issues.append("arquivo inválido: configurações padrão")
		return settings
	var data: Dictionary = json.data
	settings.loaded_version = int(data.get("versao", 1))
	for key in DEFAULTS:
		if data.has(key):
			settings.set_value(key, data[key])
	return settings


## Muda um valor se ele for válido. Retorna false (e registra) se for inválido.
func set_value(key: String, value: Variant) -> bool:
	if VOLUME_KEYS.has(key) and (value is float or value is int):
		value = int(round(value))  # o JSON lê números como float
	if not DEFAULTS.has(key) or not _is_valid(key, value):
		load_issues.append('valor inválido em "%s"' % key)
		return false
	values[key] = value
	return true


func _is_valid(key: String, value: Variant) -> bool:
	var options := {
		"mao": HANDS,
		"joystick_modo": MODES,
		"joystick_tamanho": SIZES.keys(),
		"joystick_altura": HEIGHTS.keys(),
		"escala_interface": UI_SCALES.keys(),
		"mensagens": MESSAGES.keys(),
	}
	if options.has(key):
		return value is String and (options[key] as Array).has(value)
	if VOLUME_KEYS.has(key):
		return value is int and value >= 0 and value <= 100
	return value is bool


## Volume (0 a 100) de "volume_musica", "volume_efeitos" ou "volume_interface".
func volume(key: String) -> int:
	return int(values.get(key, 100))


## Sobe ou desce um volume em passos de VOLUME_STEP, entre 0 e 100.
func adjust_volume(key: String, steps: int) -> void:
	if VOLUME_KEYS.has(key):
		values[key] = clampi(volume(key) + steps * VOLUME_STEP, 0, 100)


## Passa para a próxima opção de uma lista (botões da tela de pausa).
func cycle(key: String) -> void:
	var options: Array = []
	match key:
		"mao":
			options = HANDS
		"joystick_modo":
			options = MODES
		"joystick_tamanho":
			options = SIZE_ORDER
		"joystick_altura":
			options = HEIGHT_ORDER
		"escala_interface":
			options = UI_SCALE_ORDER
		"mensagens":
			options = MESSAGE_ORDER
		_ when VOLUME_KEYS.has(key):
			values[key] = 0 if volume(key) >= 100 else volume(key) + VOLUME_STEP
			return
		_:
			values[key] = not bool(values[key])
			return
	values[key] = options[(options.find(values[key]) + 1) % options.size()]


func save() -> bool:
	var data := values.duplicate()
	data["versao"] = VERSION
	var temp := _path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return DirAccess.rename_absolute(temp, _path) == OK


func left_handed() -> bool:
	return values.mao == "canhoto"


func joystick_scale() -> float:
	return SIZES[values.joystick_tamanho]


## Centro do joystick fixo em frações da tela: do lado do polegar.
func fixed_anchor() -> Vector2:
	return Vector2(0.28 if left_handed() else 0.72, HEIGHTS[values.joystick_altura])


func ui_scale() -> float:
	return UI_SCALES[values.escala_interface]


## Opções para o HUD: contraste, depuração e o multiplicador do tempo dos avisos.
func accessibility() -> Dictionary:
	return {
		"contraste": values.alto_contraste,
		"depuracao": values.depuracao,
		"mensagens": MESSAGES[values.mensagens],
	}
