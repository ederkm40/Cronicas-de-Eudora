class_name EquipmentPanel
extends MenuList
## Equipamento persistente (fora da partida): os 5 espaços equipados, o inventário (tocar
## equipa ou substitui), reciclar o item em Ecos e os cosméticos comprados com Ecos.
## Os itens chegam pelos baús épicos, lendários, secretos e pelo chefe.

signal changed

var meta: MetaProgress
var salvage_mode := false


func _ready() -> void:
	option_pressed.connect(_on_pressed)


func refresh() -> void:
	clear()
	if meta == null:
		return
	var profile := meta.profile
	section("Equipado", "Bônus somados: %s" % _bonus_text(profile))
	for slot: Dictionary in ContentDB.list("espacos"):
		var uid := int(profile.data.equipado.get(slot.id, 0))
		var item := profile._item(uid)
		var text := (
			"vazio" if item.is_empty() else "%s · %s" % [item.nome, Equipment.describe(item)]
		)
		line("%s: %s" % [slot.nome, text], UiStyle.TEXT if not item.is_empty() else UiStyle.MUTED)
	section(
		"Inventário (%d)" % profile.items().size(),
		"Toque para equipar. Modo reciclar: toque para trocar o item por Ecos."
	)
	option(
		"modo",
		"reciclar",
		"Modo reciclar: %s" % ("ligado" if salvage_mode else "desligado"),
		"",
		"escolhido" if salvage_mode else "normal"
	)
	if profile.items().is_empty():
		line("Nenhum item ainda. Abra baús épicos ou derrote o chefe.")
	for item: Dictionary in profile.items():
		var equipped := int(profile.data.equipado.get(item.espaco, 0)) == int(item.uid)
		var rarity := String(Equipment.rarity(String(item.raridade)).get("nome", ""))
		var detail := "%s · %s · %s" % [rarity, item.espaco, Equipment.describe(item)]
		option(
			"item",
			str(int(item.uid)),
			String(item.nome),
			detail,
			"escolhido" if equipped else "normal"
		)
	section("Cosméticos", "Só visual: a cor do seu personagem.")
	for c: Dictionary in ContentDB.list("cosmeticos"):
		var owned := profile.is_unlocked("cosmeticos", String(c.id))
		var state := (
			"escolhido" if profile.data.cosmetico == c.id else ("normal" if owned else "bloqueado")
		)
		var detail := "Seu" if owned else "%d Ecos" % int(c.custo)
		option("cosmetico", String(c.id), String(c.nome), "%s · %s" % [c.tipo, detail], state)


func _bonus_text(profile: PlayerProfile) -> String:
	var stats := Equipment.equipped_stats(profile.equipped_items())
	if stats.is_empty():
		return "nenhum"
	var parts: Array[String] = []
	for key: String in stats:
		parts.append("%s %s" % [key.replace("_", " "), snappedf(float(stats[key]), 0.01)])
	return ", ".join(parts)


func _on_pressed(group: String, id: String) -> void:
	var profile := meta.profile
	match group:
		"modo":
			salvage_mode = not salvage_mode
		"item":
			if salvage_mode:
				meta.ecos += profile.salvage(int(id))
			else:
				profile.equip(int(id))
		"cosmetico":
			buy_or_wear(id)
	meta.save()
	refresh()
	changed.emit()


## Compra (se puder) e veste um cosmético. Devolve true se ficou vestido.
func buy_or_wear(id: String) -> bool:
	var profile := meta.profile
	var cosmetic := ContentDB.entry("cosmeticos", id)
	if cosmetic.is_empty():
		return false
	if not profile.is_unlocked("cosmeticos", id):
		if meta.read_only or meta.ecos < int(cosmetic.custo):
			return false
		meta.ecos -= int(cosmetic.custo)
		profile.unlock("cosmeticos", id)
	profile.data.cosmetico = id
	return true
