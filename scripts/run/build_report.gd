class_name BuildReport
extends RefCounted
## Monta os dados do arsenal para o HUD (ícones) e as seções do painel de detalhes da build
## (0.7-alpha), a partir do estado real da partida: Arsenal, Upgrades, RunStats e, com classe,
## RunExpansion (mecânica, sinergias, essências, relíquias).

## Elemento das armas originais (as de dados trazem o próprio).
const ORIGINAL_ELEMENTS := {
	&"raio_arcano": "arcano",
	&"aura_de_brasas": "fogo",
	&"lamina_orbital": "fisico",
}


## Um item por arma: {id, short, name, level, max, evolved, color, element}.
static func weapon_entries(arsenal: Arsenal) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in arsenal.owned_ids():
		var definition := WeaponCatalog.definition(id)
		var evolved := arsenal.is_evolved(id)
		var name := String(definition.name)
		if evolved:
			name = String(WeaponCatalog.evolution_of_weapon(id).name)
		var element := String(definition.get("element", ORIGINAL_ELEMENTS.get(id, "fisico")))
		(
			out
			. append(
				{
					"id": id,
					"short": ArsenalStrip.short_name(String(definition.name)),
					"name": name,
					"level": arsenal.level(id),
					"max": maxi(1, WeaponCatalog.max_level(id)),
					"evolved": evolved,
					"element": element,
					"color": ContentDB.element_color(ContentDB.element_index(element)),
				}
			)
		)
	return out


## Seções do painel de detalhes: [{titulo, linhas}].
static func sections(game: Node) -> Array:
	var arsenal: Arsenal = game.arsenal
	var upgrades: Upgrades = game.upgrades
	var stats: RunStats = game.stats
	var weapons: Array[String] = []
	for entry in weapon_entries(arsenal):
		var id: StringName = entry.id
		var line := "%s (%s) · nível %d/%d" % [entry.name, entry.short, entry.level, entry.max]
		line += " · %s" % _element_name(String(entry.element))
		line += " · " + evolution_text(arsenal, upgrades, id)
		var damage := int(stats.damage_of(id))
		if damage > 0:
			line += " · %d de dano" % damage
		weapons.append(line)
	var slots := "Espaços de arma: %d de %d" % [arsenal.owned_ids().size(), arsenal.max_slots]
	weapons.append(slots)
	var passives: Array[String] = []
	for id in Upgrades.all_ids():
		if upgrades.stacks(id) > 0:
			var d := Upgrades.definition(id)
			passives.append("%s %d/%d" % [d.name, upgrades.stacks(id), int(d.max)])
	var out: Array = [{"titulo": "Armas", "linhas": weapons}]
	var expansion: RunExpansion = game.expansion
	if expansion and expansion.loadout.has_class():
		out.append({"titulo": "Classe", "linhas": expansion.class_lines()})
	out.append({"titulo": "Passivas", "linhas": passives})
	if expansion and expansion.loadout.has_class():
		out.append({"titulo": "Sinergias e relíquias", "linhas": expansion.build_lines()})
	return out


## "evoluída", "pronta para evoluir" ou o que falta ("nível 5 + Cadência 2").
static func evolution_text(arsenal: Arsenal, upgrades: Upgrades, id: StringName) -> String:
	if arsenal.is_evolved(id):
		return "EVOLUÍDA"
	var evo := WeaponCatalog.evolution_of_weapon(id)
	if evo.is_empty():
		return "sem evolução"
	if arsenal.can_evolve(evo.id, upgrades):
		return "PRONTA para evoluir (%s) no próximo nível" % evo.name
	var missing: Array[String] = []
	if arsenal.level(id) < int(evo.weapon_level):
		missing.append("nível %d" % int(evo.weapon_level))
	for req: StringName in evo.requires:
		var need := int(evo.requires[req])
		if upgrades.stacks(req) < need:
			missing.append("%s %d" % [Upgrades.definition(req).name, need])
	return "evolui em %s com: %s" % [evo.name, ", ".join(missing)]


static func _element_name(id: String) -> String:
	var entry := ContentDB.entry("elementos", id)
	return String(entry.get("nome", id))
