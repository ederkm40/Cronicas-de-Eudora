class_name ContentValidator
extends RefCounted
## Confere os catálogos de res://data: ids únicos, referências entre tabelas, atributos
## conhecidos e comportamentos existentes. Devolve a lista de problemas (vazia = tudo certo).
## Rodado pelos testes (tests/suites/catalogo.gd) a cada mudança.

## Fontes de recurso das mecânicas de classe (ClassMechanics.gain).
const GAIN_SOURCES := [
	"abate", "reacao", "esquiva", "dano_recebido", "acerto", "movendo", "parado", "tempo"
]
const EFFECT_TRIGGERS := [
	"ao_abater", "ao_reagir", "ao_esquivar", "ao_receber_dano", "habilidade_de_classe"
]
const SYNERGY_KEYS := [
	"classe",
	"subclasse",
	"elementos",
	"comportamentos",
	"elementos_distintos",
	"evolucoes",
	"reliquias",
	"essencias"
]
const MINION_BEHAVIORS := [
	"corpo_a_corpo",
	"atirador",
	"conjurador",
	"espectro",
	"guardiao",
	"estandarte",
	"devorador",
	"explosivo",
	"ceifador",
	"lanterna",
]
const MINION_TARGETS := ["proximo", "elite", "distante", "ameaca", "denso"]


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
	_check_mechanics(issues)
	_check_builds(issues)
	_check_regions(issues)
	_check_references(issues)
	_check_minions(issues)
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
		_minion_ref(issues, where, w)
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
		_effects(issues, "único " + String(u.id), u.get("efeitos", []))
	for r: Dictionary in ContentDB.list("reliquias"):
		_effects(issues, "relíquia " + String(r.id), r.get("efeitos", []))
	for s: Dictionary in ContentDB.list("conjuntos"):
		for pieces: String in s.bonus:
			_attrs(issues, "conjunto " + String(s.id), s.bonus[pieces])


## 0.8-alpha: fases dos chefes, eventos regionais e relíquias de região.
static func _check_regions(issues: Array[String]) -> void:
	for c: Dictionary in ContentDB.list("chefes"):
		var last := 2.0
		for phase: Dictionary in c.get("fases", []):
			var limit := float(phase.get("limite", -1.0))
			if limit <= 0.0 or limit > 1.0 or limit >= last:
				issues.append("chefe %s: limites de fase fora de ordem" % c.id)
			last = limit
			if float(phase.get("tempo", 1.0)) <= 0.0:
				issues.append("chefe %s: tempo de fase inválido" % c.id)
			var attack := String(phase.get("ataque", ""))
			if attack != "" and not BossController.ATTACK_IDS.has(attack):
				issues.append("chefe %s: ataque de fase desconhecido %s" % [c.id, attack])
	for b: Dictionary in ContentDB.list("biomas"):
		var relic := String(b.get("reliquia_regional", ""))
		if relic != "":
			var r := ContentDB.entry("reliquias", relic)
			if r.is_empty() or String(r.get("regiao", "")) != String(b.id):
				issues.append("bioma %s: relíquia regional inválida %s" % [b.id, relic])
		_check_decor(issues, b)
		var event: Dictionary = b.get("evento_regional", {})
		if event.is_empty():
			continue
		var amount := int(event.get("quantidade", 4))
		if amount < 1 or amount > RegionEvent.MAX_LILIES:
			issues.append("bioma %s: quantidade do evento fora de 1..8" % b.id)
		var hazard: Dictionary = event.get("bolhas", {})
		if float(hazard.get("atraso", 1.0)) <= 0.0:
			issues.append("bioma %s: perigo sem aviso antes" % b.id)


## 0.10-alpha: peças de decoração do chão conhecidas e dentro do teto por bloco.
static func _check_decor(issues: Array[String], b: Dictionary) -> void:
	for decor: Dictionary in b.get("decoracao", []):
		if not BiomeDecor.PIECES.has(String(decor.get("peca", ""))):
			issues.append("bioma %s: peça de decoração desconhecida %s" % [b.id, decor.get("peca")])
		if int(decor.get("por_bloco", 0)) > BiomeDecor.MAX_PER_CHUNK:
			issues.append("bioma %s: decoração acima do teto por bloco" % b.id)


## Referências entre tabelas: personagem -> classe, relíquia -> classes e região.
static func _check_references(issues: Array[String]) -> void:
	for p: Dictionary in ContentDB.list("personagens"):
		var class_id := String(p.get("classe", ""))
		if class_id != "" and not ContentDB.has_entry("classes", class_id):
			issues.append("personagem %s: classe inexistente %s" % [p.id, class_id])
		_attrs(issues, "personagem " + String(p.id), p.get("atributos", {}))
	for r: Dictionary in ContentDB.list("reliquias"):
		for class_id: String in r.get("classes", []):
			if not ContentDB.has_entry("classes", class_id):
				issues.append("relíquia %s: classe inexistente %s" % [r.id, class_id])
		var region := String(r.get("regiao", ""))
		if region != "" and not ContentDB.has_entry("biomas", region):
			issues.append("relíquia %s: região inexistente %s" % [r.id, region])


## Uma habilidade no formato de arma: comportamento, elemento e estado extra existentes.
static func _ability(issues: Array[String], where: String, h: Variant) -> void:
	if not (h is Dictionary) or String(h.get("nome", "")) == "":
		issues.append("%s: habilidade sem nome" % where)
		return
	if not ContentDB.ids("comportamentos").has(String(h.get("comportamento", ""))):
		issues.append("%s: comportamento desconhecido" % where)
	_element(issues, where, String(h.get("elemento", "fisico")))
	var extra: Dictionary = h.get("estado_extra", {})
	if not extra.is_empty() and not ContentDB.has_entry("estados", String(extra.get("estado", ""))):
		issues.append("%s: estado extra inexistente %s" % [where, extra.get("estado", "")])
	if WeaponStats.compute_from(h, 5).is_empty():
		issues.append("%s: sem atributos" % where)
	_minion_ref(issues, where, h)


static func _effects(issues: Array[String], where: String, list: Array) -> void:
	for e: Dictionary in list:
		match String(e.get("tipo", "")):
			"habilidade":
				if not EFFECT_TRIGGERS.has(String(e.get("gatilho", ""))):
					issues.append("%s: gatilho desconhecido %s" % [where, e.get("gatilho", "")])
				_ability(issues, where, e.get("habilidade", {}))
			"postura":
				if not ["parado", "movendo"].has(String(e.get("modo", ""))):
					issues.append("%s: postura com modo desconhecido" % where)
				_attrs(issues, where, e.get("atributos", {}))
			"ganho_de_carga":
				if not GAIN_SOURCES.has(String(e.get("fonte", ""))):
					issues.append("%s: fonte de carga desconhecida" % where)
			"lacaios":
				if not MinionArmy.RULES.has(String(e.get("regra", ""))):
					issues.append(
						"%s: regra de lacaios desconhecida %s" % [where, e.get("regra", "")]
					)


static func _check_mechanics(issues: Array[String]) -> void:
	for c: Dictionary in ContentDB.list("classes"):
		var where := "mecânica de " + String(c.id)
		var m: Dictionary = c.get("mecanica", {})
		if m.is_empty():
			issues.append(where + ": ausente")
			continue
		for source: String in m.get("ganho", {}):
			if not GAIN_SOURCES.has(source):
				issues.append("%s: fonte desconhecida %s" % [where, source])
		_ability(issues, where, m.get("habilidade", {}))
		_resonance(issues, where, m.get("ressonancia", {}))
		_effects(issues, "classe " + String(c.id), c.get("efeitos", []))
		for s: Dictionary in c.subclasses:
			var sub_where := "especialização de " + String(s.id)
			var spec: Dictionary = s.get("especializacao", {})
			if String(spec.get("nome", "")) == "" or String(spec.get("descricao", "")) == "":
				issues.append(sub_where + ": sem nome ou descrição")
			for source: String in spec.get("mecanica", {}).get("ganho", {}):
				if not GAIN_SOURCES.has(source):
					issues.append("%s: fonte desconhecida %s" % [sub_where, source])
			var combined := ClassMechanics.combined(String(c.id), String(s.id))
			var fixed := String(combined.get("ressonancia_fixa", ""))
			if fixed != "" and not combined.get("ressonancia", {}).get("ecos", {}).has(fixed):
				issues.append("%s: ressonância fixa sem eco %s" % [sub_where, fixed])
			_ability(issues, sub_where, combined.get("habilidade", {}))
			_effects(issues, "subclasse " + String(s.id), s.get("efeitos", []))


## Ressonância (0.7-alpha): cada eco é de um elemento existente e tem habilidade ou devolução.
static func _resonance(issues: Array[String], where: String, r: Dictionary) -> void:
	if r.is_empty():
		return
	var ecos: Dictionary = r.get("ecos", {})
	if ecos.is_empty():
		issues.append(where + ": ressonância sem ecos")
	for element: String in ecos:
		_element(issues, where, element)
		var eco: Dictionary = ecos[element]
		if eco.has("habilidade"):
			_ability(issues, "%s (eco %s)" % [where, element], eco.habilidade)
		elif not eco.has("devolve"):
			issues.append("%s: eco %s sem efeito" % [where, element])
	_element(issues, where, String(r.get("padrao", "arcano")))


static func _check_builds(issues: Array[String]) -> void:
	for s: Dictionary in ContentDB.list("sinergias"):
		var where := "sinergia " + String(s.id)
		var req: Dictionary = s.get("requisitos", {})
		if req.is_empty():
			issues.append(where + ": sem requisitos")
		for key: String in req:
			if not SYNERGY_KEYS.has(key):
				issues.append("%s: requisito desconhecido %s" % [where, key])
		for e: String in req.get("elementos", {}):
			_element(issues, where, e)
		for b: String in req.get("comportamentos", {}):
			if not ContentDB.ids("comportamentos").has(b):
				issues.append("%s: comportamento desconhecido %s" % [where, b])
		for id: String in req.get("classe", []):
			if not ContentDB.has_entry("classes", id):
				issues.append("%s: classe inexistente %s" % [where, id])
		for id: String in req.get("subclasse", []):
			if RunLoadout.subclass_data(id).is_empty():
				issues.append("%s: subclasse inexistente %s" % [where, id])
		_attrs(issues, where, s.get("atributos", {}))
		_effects(issues, where, s.get("efeitos", []))
	for e: Dictionary in ContentDB.list("essencias"):
		var where := "essência " + String(e.id)
		if not ["veloz", "blindado", "gerador"].has(String(e.get("elite", ""))):
			issues.append(where + ": tipo de elite desconhecido")
		_attrs(issues, where, e.get("atributos", {}))
		_effects(issues, where, e.get("efeitos", []))


## Lacaios (0.9-alpha): a arma "lacaio" precisa dizer o arquétipo, e o arquétipo precisa existir.
static func _minion_ref(issues: Array[String], where: String, h: Dictionary) -> void:
	var arch := String(h.get("lacaio", ""))
	if String(h.get("comportamento", "")) == "lacaio" and arch == "":
		issues.append("%s: comportamento lacaio sem a chave lacaio" % where)
	if arch != "" and not ContentDB.has_entry("arquetipos", arch):
		issues.append("%s: arquétipo de lacaio inexistente %s" % [where, arch])


static func _check_minions(issues: Array[String]) -> void:
	for a: Dictionary in ContentDB.list("arquetipos"):
		var where := "lacaio " + String(a.id)
		if not MINION_BEHAVIORS.has(String(a.get("comportamento", ""))):
			issues.append("%s: comportamento desconhecido" % where)
		if not MinionRenderer.FORMS.has(String(a.get("forma", ""))):
			issues.append("%s: forma sem desenho" % where)
		if not MINION_TARGETS.has(String(a.get("alvo", ""))):
			issues.append("%s: alvo desconhecido" % where)
		if a.has("estado") and not ContentDB.has_entry("estados", String(a.estado)):
			issues.append("%s: estado inexistente" % where)
		for key: String in ["vida", "dano", "velocidade", "intervalo"]:
			if not a.has(key) or float(a[key]) < 0.0:
				issues.append("%s: sem %s" % [where, key])
