class_name SelectionInfo
extends RefCounted
## Fonte única do resumo das telas de Personagens e Missões (0.8-alpha). Lê a escolha atual
## (`RunSetup`), o perfil (`MetaProgress`) e os catálogos (`ContentDB`), e devolve um
## dicionário que o `SummaryCard` mostra:
##   titulo, subtitulo, estado ("escolhido", "disponivel", "concluido" ou "bloqueado"),
##   linhas (Array[String]), acao (texto do botão, "" = sem botão), custo (Ecos).
## Os números são os mesmos que a partida usa (Player.BASE_*, ficha de atributos, Loja,
## equipamento e maldições), sem inventar nada.

const GAME_SCRIPT := "res://scripts/main.gd"
const DEFAULT_CHARACTER_NAME := "Viajante"
## Nomes dos atributos em português (os que aparecem nas classes e personagens).
const ATTRIBUTE_NAMES := {
	"vida_max": "Vida máxima",
	"velocidade": "Velocidade",
	"area": "Área",
	"dano": "Dano",
	"cadencia": "Cadência",
	"duracao": "Duração",
	"critico": "Crítico",
	"armadura": "Armadura",
	"escudo": "Escudo",
	"regeneracao": "Regeneração (vida/s)",
	"roubo_vida": "Roubo de vida",
	"esquiva_chance": "Chance de evitar golpes",
	"reducao_dano": "Redução de dano",
	"perfuracao": "Perfuração",
	"invocacoes": "Invocações",
	"potencia_estado": "Potência dos estados",
	"dano_fogo": "Dano de fogo",
	"dano_gelo": "Dano de gelo",
	"dano_raio": "Dano de raio",
	"dano_luz": "Dano de luz",
	"dano_sombra": "Dano de sombra",
	"dano_terra": "Dano de terra",
	"dano_fisico": "Dano físico",
}
const FLAT := ["armadura", "escudo", "regeneracao", "perfuracao", "invocacoes", "projeteis"]
## Objetivo de cada tipo de missão (o número vem de "meta").
const GOALS := {
	"vencer": "Derrotar o chefe do bioma.",
	"abates": "Derrotar %d inimigos numa partida.",
	"tempo": "Sobreviver %s numa partida.",
	"elites": "Derrotar %d elites numa partida.",
	"baus": "Abrir %d baús numa partida.",
	"reacoes": "Provocar %d reações elementais numa partida.",
	"armas": "Ter %d armas ao mesmo tempo.",
	"evolucoes": "Evoluir %d arma(s) numa partida.",
	"reliquias": "Ter %d relíquias numa partida.",
	"nivel_com_vida": "Chegar ao nível %d com mais de 50% de vida.",
	"vencer_lenda": "Derrotar o chefe na dificuldade Lenda.",
	"lacaios": "Invocar %d lacaios numa partida (armas de lacaio ou habilidades).",
	"mares": "Provocar %d Marés de almas numa partida (fragmentos no máximo).",
}

# ---------------------------------------------------------------- personagem


## Resumo do personagem da classe `class_id` ("" = Viajante, sem classe).
static func character(meta: MetaProgress, setup: RunSetup, class_id: String) -> Dictionary:
	var data := ContentDB.entry("classes", class_id) if class_id != "" else {}
	var person := _character_of(class_id)
	var chosen := String(setup.class_id) == class_id
	var unlocked := class_id == "" or meta.profile.is_unlocked("classes", class_id)
	var info := {
		"titulo": String(person.get("nome", DEFAULT_CHARACTER_NAME)),
		"subtitulo":
		(
			"%s · sem classe" % MainMenu.CHARACTER_NAME
			if data.is_empty()
			else "Classe: %s" % data.nome
		),
		"estado": "escolhido" if chosen else ("disponivel" if unlocked else "bloqueado"),
		"linhas": [] as Array[String],
		"acao": "",
		"custo": 0,
		"id": class_id,
	}
	var lines: Array[String] = info.linhas
	if not unlocked:
		var cost := PlayerProfile.class_cost(class_id)
		info.custo = cost
		info.acao = "Desbloquear por %d Ecos" % cost
		lines.append("Bloqueado. Custa %d Ecos (você tem %d)." % [cost, meta.ecos])
	elif chosen:
		lines.append("Escolhido para a próxima partida.")
	else:
		lines.append("Liberado. Toque no cartão abaixo para escolher.")
	if data.is_empty():
		lines.append(String(person.get("descricao", "")))
	else:
		lines.append(String(data.descricao))
		lines.append("Papel: %s" % data.papel)
	var attributes := attributes_of(class_id)
	lines.append("Vida inicial: %d" % roundi(starting_hp(meta, setup, attributes)))
	lines.append("Velocidade: %s m/s" % _decimal(starting_speed(meta, attributes)))
	var weapon := StringName(data.get("arma_inicial", String(WeaponCatalog.BOLT)))
	lines.append("Arma inicial: %s" % _weapon_name(weapon))
	lines.append("Esquiva: duplo toque no joystick")
	if not data.is_empty():
		_class_lines(meta, data, lines)
	var described := describe_attributes(attributes)
	lines.append("Atributos: %s" % (described if described != "" else "nenhum bônus"))
	return info


static func _class_lines(meta: MetaProgress, data: Dictionary, lines: Array[String]) -> void:
	var mechanic: Dictionary = data.get("mecanica", {})
	if not mechanic.is_empty():
		var skill: Dictionary = mechanic.get("habilidade", {})
		lines.append("Habilidade: %s (%s)" % [skill.get("nome", ""), mechanic.get("nome", "")])
	var passive: Dictionary = data.get("passiva", {})
	if not passive.is_empty():
		lines.append("Passiva: %s — %s" % [passive.nome, passive.descricao])
	var level := meta.profile.mastery_level(String(data.id))
	var names: Array[String] = []
	for s: Dictionary in data.get("subclasses", []):
		var needed := int(s.get("desbloqueio", {}).get("maestria", 0))
		names.append(s.nome if level >= needed else "%s (maestria %d)" % [s.nome, needed])
	lines.append(
		"Especializações (nível %d da partida): %s" % [RunLoadout.SUBCLASS_LEVEL, ", ".join(names)]
	)
	lines.append("Maestria atual: %d" % level)


## Personagem da classe (o primeiro de `personagens.json` com essa classe).
static func _character_of(class_id: String) -> Dictionary:
	for p: Dictionary in ContentDB.list("personagens"):
		if String(p.get("classe", "")) == class_id:
			return p
	return {}


## Atributos do personagem, da classe e da passiva somados, como `RunLoadout.setup`.
static func attributes_of(class_id: String) -> Dictionary:
	var out: Dictionary = {}
	var sources: Array = [_character_of(class_id).get("atributos", {})]
	if class_id != "":
		var data := ContentDB.entry("classes", class_id)
		sources.append(data.get("atributos", {}))
		sources.append(data.get("passiva", {}).get("atributos", {}))
	for source: Dictionary in sources:
		for key: String in source:
			out[key] = float(out.get(key, 0.0)) + float(source[key])
	return out


## Vida com que a partida começa: base x Loja x maldições x (1 + vida_max da ficha), a
## mesma conta de `Upgrades.refresh` e `RunExpansion` (equipamento incluso).
static func starting_hp(meta: MetaProgress, setup: RunSetup, attributes: Dictionary) -> float:
	var equipment := Equipment.equipped_stats(meta.profile.equipped_items())
	var sheet_hp := 1.0 + float(attributes.get("vida_max", 0.0))
	sheet_hp += float(equipment.get("vida_max", 0.0))
	var meta_hp := meta.hp_multiplier() * maxf(0.25, float(setup.modifiers().vida_jogador))
	return Player.BASE_MAX_HP * meta_hp * maxf(sheet_hp, 0.2)


static func starting_speed(meta: MetaProgress, attributes: Dictionary) -> float:
	var equipment := Equipment.equipped_stats(meta.profile.equipped_items())
	var bonus := float(attributes.get("velocidade", 0.0)) + float(equipment.get("velocidade", 0.0))
	return Player.BASE_SPEED * (1.0 + bonus)


## "Vida máxima −10%, Área +10%, Armadura +2".
static func describe_attributes(attributes: Dictionary) -> String:
	var parts: Array[String] = []
	for key: String in attributes:
		var value := float(attributes[key])
		if is_zero_approx(value):
			continue
		var label := String(ATTRIBUTE_NAMES.get(key, key.replace("_", " ")))
		var sign := "+" if value > 0.0 else "−"
		var amount := (
			_decimal(absf(value)).trim_suffix(",0")
			if FLAT.has(key)
			else "%d%%" % roundi(absf(value) * 100.0)
		)
		parts.append("%s %s%s" % [label, sign, amount])
	return ", ".join(parts)


# ---------------------------------------------------------------- missão


## Resumo da missão `mission_id`, com as condições conferidas contra a escolha atual.
static func mission(meta: MetaProgress, setup: RunSetup, mission_id: String) -> Dictionary:
	var m := ContentDB.entry("missoes", mission_id)
	var chosen := String(setup.mission_id) == mission_id
	var lock := mission_lock(meta, m)
	var done := meta.profile.counter("missao_" + mission_id)
	var state := "disponivel"
	if lock != "":
		state = "bloqueado"
	elif chosen:
		state = "escolhido"
	elif done > 0:
		state = "concluido"
	var info := {
		"titulo": mission_title(m),
		"subtitulo": String(m.get("descricao", "")),
		"estado": state,
		"linhas": [] as Array[String],
		"acao": "",
		"custo": 0,
		"id": mission_id,
	}
	var lines: Array[String] = info.linhas
	if lock != "":
		lines.append("Bloqueada: %s" % lock)
	elif chosen:
		lines.append("Escolhida para a próxima partida.")
	else:
		lines.append("Disponível. Toque no cartão abaixo para escolher.")
	lines.append("Objetivo: %s" % goal_text(m))
	for condition in conditions(meta, setup, m):
		lines.append(condition)
	var reward := int(m.get("recompensa", 0))
	lines.append(
		(
			"Recompensa: +%d Ecos ao concluir (além dos Ecos da partida)" % reward
			if reward > 0
			else "Recompensa: só os Ecos normais da partida"
		)
	)
	lines.append(
		"Progresso: concluída %d vez(es)" % done if done > 0 else "Progresso: ainda não concluída"
	)
	return info


static func mission_title(m: Dictionary) -> String:
	var id := String(m.get("id", ""))
	return MainMenu.MISSION_NAME if id == "padrao" else String(m.get("nome", id))


static func goal_text(m: Dictionary) -> String:
	var kind := String(m.get("tipo", ""))
	var goal := int(m.get("meta", 1))
	if kind.begins_with("vencer_bioma_"):
		var biome := ContentDB.entry("biomas", kind.substr(13))
		return "Derrotar o chefe em %s." % biome.get("nome", "?")
	var text := String(GOALS.get(kind, String(m.get("descricao", ""))))
	if not text.contains("%"):
		return text
	if kind == "tempo":
		return text % Hud.format_time(goal)
	return text.replace("50%", "50%%") % goal


## O que impede a missão (vazio = liberada): o bioma ou a dificuldade que ela pede.
static func mission_lock(meta: MetaProgress, m: Dictionary) -> String:
	var kind := String(m.get("tipo", ""))
	if kind == "vencer_lenda" and not _difficulty_unlocked(meta, "lenda"):
		return "libere a dificuldade Lenda (vença uma partida)."
	if kind.begins_with("vencer_bioma_"):
		var biome_id := kind.substr(13)
		if not meta.profile.is_unlocked("biomas", biome_id):
			return "libere o bioma %s." % ContentDB.entry("biomas", biome_id).get("nome", "?")
	return ""


## Condições: onde a partida acontece, quando vem o chefe e se a escolha atual serve.
static func conditions(meta: MetaProgress, setup: RunSetup, m: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var biome := ContentDB.entry("biomas", String(setup.biome_id))
	var difficulty := ContentDB.entry("dificuldades", String(setup.difficulty_id))
	out.append(
		"Partida: %s, dificuldade %s" % [biome.get("nome", "?"), difficulty.get("nome", "?")]
	)
	var boss := ContentDB.entry("chefes", String(biome.get("chefe", "sentinela_do_eco")))
	out.append(
		(
			"Chefe: %s, aos %s"
			% [boss.get("nome", "Sentinela do Eco"), Hud.format_time(encounter_time())]
		)
	)
	var kind := String(m.get("tipo", ""))
	if kind == "vencer_lenda" and setup.difficulty_id != &"lenda":
		out.append("Atenção: só conta na dificuldade Lenda (escolha abaixo).")
	if kind.begins_with("vencer_bioma_") and String(setup.biome_id) != kind.substr(13):
		var wanted := ContentDB.entry("biomas", kind.substr(13))
		out.append("Atenção: só conta em %s (escolha abaixo)." % wanted.get("nome", "?"))
	if not setup.curses.is_empty():
		out.append("Maldições ligadas: %d" % setup.curses.size())
	if meta.read_only:
		out.append("Save de versão futura: o progresso não será salvo.")
	return out


static func encounter_time() -> float:
	var script := load(GAME_SCRIPT) as Script
	return float(script.get_script_constant_map().get("ENCOUNTER_TIME", 600.0))


static func _difficulty_unlocked(meta: MetaProgress, id: String) -> bool:
	var rule: Dictionary = ContentDB.entry("dificuldades", id).get("desbloqueio", {})
	return rule.get("tipo", "livre") == "livre" or meta.victories >= int(rule.get("quantidade", 1))


static func _weapon_name(id: StringName) -> String:
	return String(WeaponCatalog.definition(id).get("name", String(id)))


static func _decimal(value: float) -> String:
	return ("%.1f" % value).replace(".", ",")
