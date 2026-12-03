class_name RunSetup
extends RefCounted
## O pacote que o menu entrega à partida: personagem, classe, missão, bioma, dificuldade e
## maldições. O menu preenche `RunSetup.current` antes de trocar de cena, e a partida lê com
## `take()`. Sem classe (personagem "padrao"), a partida é a original: Raio arcano e as
## ofertas originais.

const DEFAULT_CHARACTER := &"padrao"
const DEFAULT_MISSION := &"padrao"
const DEFAULT_BIOME := &"planicie"
const DEFAULT_DIFFICULTY := &"viajante"

## Escolha feita no menu para a próxima partida (null = partida aberta sem passar pelo menu,
## como nos testes).
static var current: RunSetup

var character_id: StringName = DEFAULT_CHARACTER
var mission_id: StringName = DEFAULT_MISSION
var class_id: StringName = &""
var biome_id: StringName = DEFAULT_BIOME
var difficulty_id: StringName = DEFAULT_DIFFICULTY
var curses: Array[StringName] = []


## A escolha atual, ou a padrão. Não apaga `current`: "Jogar de novo" repete a mesma escolha.
static func take() -> RunSetup:
	return current if current != null else RunSetup.new()


## Multiplicadores da dificuldade e das maldições: vida_inimigos, dano_inimigos, quantidade,
## velocidade_inimigos, vida_jogador, ima, baus, elites e recompensa.
func modifiers() -> Dictionary:
	var d := ContentDB.entry("dificuldades", String(difficulty_id))
	var out := {
		"vida_inimigos": float(d.get("vida_inimigos", 1.0)),
		"dano_inimigos": float(d.get("dano_inimigos", 1.0)),
		"quantidade": float(d.get("quantidade", 1.0)),
		"recompensa": float(d.get("recompensa", 1.0)),
		"velocidade_inimigos": 1.0,
		"vida_jogador": 1.0,
		"ima": 1.0,
		"baus": 1.0,
		"elites": 1.0,
	}
	for curse_id in curses:
		var c := ContentDB.entry("maldicoes", String(curse_id))
		for key: String in c:
			if out.has(key):
				out[key] = float(out[key]) + float(c[key])
	return out


func to_dict() -> Dictionary:
	var curse_list: Array[String] = []
	for c in curses:
		curse_list.append(String(c))
	return {
		"personagem": String(character_id),
		"missao": String(mission_id),
		"classe": String(class_id),
		"bioma": String(biome_id),
		"dificuldade": String(difficulty_id),
		"maldicoes": curse_list,
	}
