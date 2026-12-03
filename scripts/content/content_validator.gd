class_name ContentValidator
extends RefCounted
## Confere os catálogos de res://data: ids únicos, referências entre tabelas, atributos
## conhecidos e comportamentos existentes. Devolve a lista de problemas (vazia = tudo certo).
## Rodado pelos testes (tests/suites/catalogo.gd) a cada mudança.


static func validate() -> Array[String]:
	var issues: Array[String] = []
	issues.append_array(ContentDB.load_errors)
	for table_name: Variant in ContentDB.table_names():
		var ids := {}
		for e: Variant in ContentDB.list(String(table_name)):
			if e is Dictionary and e.has("id"):
				if ids.has(e.id):
					issues.append("%s: id repetido %s" % [table_name, e.id])
				ids[e.id] = true
	_check_classes(issues)
	_check_weapons(issues)
	_check_world(issues)
	_check_items(issues)
	return issues


static func _attrs(issues: Array[String], where: String, attrs: Variant) -> void:
	if not (attrs is Dictionary):
		issues.append("%s: atributos não são um objeto" % where)
		return
	for key: String in attrs:
		if not StatSheet.is_known(key):
			issues.append("%s: atributo desconhecido %s" % [where, key])


static func _element(issues: Array[String], where: String, element: String) -> void:
	if ContentDB.element_index(element) < 0:
		issues.append("%s: elemento desconhecido %s" % [where, element])


static func _check_classes(issues: Array[String]) -> void:
	for c: Dictionary in ContentDB.list("classes"):
		var where := "classe " + String(c.id)
		_attrs(issues, where, c.atributos)
		_attrs(issues, where + " passiva", c.passiva.get("atributos", {}))
		for e: String in c.elementos:
			_element(issues, where, e)
		for w: String in [c.arma_inicial] + Array(c.armas_afins):
			if not ContentDB.has_entry("armas", w):
				issues.append("%s: arma inexistente %s" % [where, w])
		if c.subclasses.size() != 3:
			issues.append("%s: deveria ter 3 subclasses" % where)
		for s: Dictionary in c.subclasses:
			_attrs(issues, "subclasse " + String(s.id), s.atributos)
			if not ContentDB.has_entry("armas", String(s.arma_assinatura)):
				issues.append("subclasse %s: arma inexistente" % s.id)
	for p: Dictionary in ContentDB.list("personagens"):
		_attrs(issues, "personagem " + String(p.id), p.atributos)
		if String(p.classe) != "" and not ContentDB.has_entry("classes", String(p.classe)):
			issues.append("personagem %s: classe inexistente" % p.id)


static func _check_weapons(issues: Array[String]) -> void:
	var behaviors := ContentDB.ids("comportamentos")
	for w: Dictionary in ContentDB.list("armas"):
		var where := "arma " + String(w.id)
		if not behaviors.has(String(w.comportamento)):
			issues.append("%s: comportamento desconhecido" % where)
		_element(issues, where, String(w.elemento))
		for passive: String in w.evolucao.requer:
			if Upgrades.definition(StringName(passive)).is_empty():
				issues.append("%s: evolução pede passiva inexistente %s" % [where, passive])
		if WeaponStats.compute(String(w.id), 5).is_empty():
			issues.append("%s: sem atributos" % where)
	for p: Dictionary in ContentDB.list("passivas"):
		_attrs(issues, "passiva " + String(p.id), p.por_nivel)
	for r: Dictionary in ContentDB.list("reliquias"):
		_attrs(issues, "relíquia " + String(r.id), r.atributos)
	for r: Dictionary in ContentDB.list("reacoes"):
		_element(issues, "reação " + String(r.id), String(r.elemento))
		if not ContentDB.has_entry("estados", String(r.estado)):
			issues.append("reação %s: estado inexistente" % r.id)


static func _check_world(issues: Array[String]) -> void:
	var behaviors: Array = ContentDB.table("comportamentos_inimigos")
	for e: Dictionary in ContentDB.list("inimigos"):
		if not behaviors.has(String(e.comportamento)):
			issues.append("inimigo %s: comportamento desconhecido" % e.id)
		for element: String in e.resistencias.keys() + e.vulnerabilidades.keys():
			_element(issues, "inimigo " + String(e.id), element)
		for b: String in e.biomas:
			if not ContentDB.has_entry("biomas", b):
				issues.append("inimigo %s: bioma inexistente %s" % [e.id, b])
	for b: Dictionary in ContentDB.list("biomas"):
		for enemy: String in b.inimigos:
			if not ContentDB.has_entry("inimigos", enemy):
				issues.append("bioma %s: inimigo inexistente %s" % [b.id, enemy])
		if not ContentDB.has_entry("chefes", String(b.chefe)):
			issues.append("bioma %s: chefe inexistente" % b.id)
	for c: Dictionary in ContentDB.list("chefes"):
		for attack: String in c.ataques:
			if not BossController.ATTACK_IDS.has(attack):
				issues.append("chefe %s: ataque desconhecido %s" % [c.id, attack])


static func _check_items(issues: Array[String]) -> void:
	for a: Dictionary in ContentDB.list("afixos"):
		if not StatSheet.is_known(String(a.atributo)):
			issues.append("afixo %s: atributo desconhecido" % a.id)
	for u: Dictionary in ContentDB.list("unicos"):
		_attrs(issues, "único " + String(u.id), u.atributos)
		if not ContentDB.has_entry("espacos", String(u.espaco)):
			issues.append("único %s: espaço inexistente" % u.id)
		if String(u.conjunto) != "" and not ContentDB.has_entry("conjuntos", String(u.conjunto)):
			issues.append("único %s: conjunto inexistente" % u.id)
	for s: Dictionary in ContentDB.list("conjuntos"):
		for pieces: String in s.bonus:
			_attrs(issues, "conjunto " + String(s.id), s.bonus[pieces])
