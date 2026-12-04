class_name CollectionPanel
extends MenuList
## Coleção: conquistas, maestria por classe, bestiário, relíquias encontradas e o arsenal
## completo (todas as armas, com comportamento e elemento). Só leitura.

var meta: MetaProgress


## Relíquia de região (0.8-alpha): diz de onde vem e se já sai em todos os baús.
func region_note(r: Dictionary) -> String:
	var region := String(r.get("regiao", ""))
	if region == "":
		return ""
	var biome := String(ContentDB.entry("biomas", region).get("nome", region))
	if meta.profile.is_unlocked("reliquias_liberadas", String(r.id)):
		return " · Região: %s · liberada em todos os baús" % biome
	return " · Região: %s · só no baú da região até vencer o chefe de lá" % biome


func refresh() -> void:
	clear()
	if meta == null:
		return
	var profile := meta.profile
	var achievements := ContentDB.list("conquistas")
	var done := 0
	for a: Dictionary in achievements:
		done += 1 if profile.is_unlocked("conquistas", String(a.id)) else 0
	section("Conquistas (%d/%d)" % [done, achievements.size()])
	for a: Dictionary in achievements:
		var got := profile.is_unlocked("conquistas", String(a.id))
		var progress := mini(RunRewards.progress_of(meta, String(a.tipo)), int(a.meta))
		line(
			(
				"%s %s — %s (%d/%d)"
				% ["✔" if got else "·", a.nome, a.descricao, progress, int(a.meta)]
			),
			UiStyle.TEXT if got else UiStyle.MUTED
		)
	section("Maestria")
	for c: Dictionary in ContentDB.list("classes"):
		var xp := profile.mastery_xp(String(c.id))
		line("%s: nível %d (%d pontos)" % [c.nome, profile.mastery_level(String(c.id)), xp])
	section("Bestiário (%d/%d)" % [profile.data.bestiario.size(), EnemyTypes.count()])
	for kind in EnemyTypes.count():
		var info := EnemyTypes.info(kind)
		var kills := profile.bestiary_kills(String(info.id))
		var text := (
			"%s — %d abates" % [info.name, kills] if kills > 0 else "??? — ainda não encontrado"
		)
		line(text, UiStyle.TEXT if kills > 0 else UiStyle.MUTED)
	section(
		(
			"Relíquias encontradas (%d/%d)"
			% [profile.data.reliquias_vistas.size(), ContentDB.list("reliquias").size()]
		)
	)
	for r: Dictionary in ContentDB.list("reliquias"):
		var seen := profile.is_unlocked("reliquias_vistas", String(r.id))
		line(
			(
				"%s — %s%s" % [r.nome, r.descricao, region_note(r)]
				if seen
				else "??? (%s)%s" % [r.raridade, region_note(r)]
			),
			UiStyle.TEXT if seen else UiStyle.MUTED
		)
	section("Arsenal (%d armas)" % (WeaponCatalog.data_ids().size() + 3))
	for id in WeaponCatalog.all_ids() + WeaponCatalog.data_ids():
		var w := WeaponCatalog.definition(id)
		var element := String(
			ContentDB.entry("elementos", String(w.get("element", "fisico"))).get("nome", "Arcano")
		)
		var evo := WeaponCatalog.evolution_of_weapon(id)
		line("%s — %s · %s · evolui em %s" % [w.name, w.kind, element, evo.get("name", "-")])
