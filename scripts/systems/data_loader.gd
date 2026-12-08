class_name DataLoader
extends RefCounted
## Carrega e valida os arquivos JSON de dados (atributos, classes, monstros).
## Dados ficam fora do código para permitir balanceamento sem tocar nos scripts.


static var _cache := {}


static func load_json(path: String) -> Dictionary:
	if _cache.has(path):
		return _cache[path]
	if not FileAccess.file_exists(path):
		push_error("DataLoader: arquivo não encontrado: %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("DataLoader: não foi possível abrir %s" % path)
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_cache[path] = parsed
		return parsed
	push_error("DataLoader: JSON inválido em %s" % path)
	return {}


static func attributes() -> Dictionary:
	return load_json("res://data/attributes.json")


static func classes() -> Dictionary:
	return load_json("res://data/classes.json")


static func skills() -> Dictionary:
	return load_json("res://data/skills.json")


static func skill_tree() -> Dictionary:
	return load_json("res://data/skill_tree.json")


static func items() -> Dictionary:
	return load_json("res://data/items.json")


static func monsters() -> Dictionary:
	return load_json("res://data/monsters.json")


static func quests() -> Dictionary:
	return load_json("res://data/quests.json")


static func recipes() -> Dictionary:
	return load_json("res://data/recipes.json")


## Validação simples: confere se as chaves obrigatórias existem.
static func validate_attributes(data: Dictionary) -> bool:
	if not data.has("atributos"):
		return false
	for key in ["FOR", "AGI", "VIT", "INT", "DES", "SOR"]:
		if not data["atributos"].has(key):
			return false
	return data.has("formulas") and data.has("classes_iniciais")


static func validate_classes(data: Dictionary) -> bool:
	if not data.has("classes"):
		return false
	for key in ["espadachim", "mago", "arqueiro", "gatuno"]:
		if not data["classes"].has(key):
			return false
	return true


static func validate_skills(data: Dictionary) -> bool:
	if not data.has("skills") or not data.has("classe_para_habilidade"):
		return false
	for key in ["golpe_poderoso", "bola_de_fogo", "flecha_dupla", "golpe_furtivo"]:
		if not data["skills"].has(key):
			return false
		var skill: Dictionary = data["skills"][key]
		for field in ["nome", "classe", "tipo", "custo_mp", "recarga", "multiplicador"]:
			if not skill.has(field):
				return false
	for class_id in ["espadachim", "mago", "arqueiro", "gatuno"]:
		if not data["classe_para_habilidade"].has(class_id):
			return false
	return true


static func validate_skill_tree(data: Dictionary) -> bool:
	if not data.has("skills"):
		return false
	var skills: Dictionary = data["skills"]
	for class_id in ["espadachim", "mago", "arqueiro", "gatuno"]:
		var count := 0
		for skill_id in skills:
			var skill: Dictionary = skills[skill_id]
			if str(skill.get("classe", "")) != class_id:
				continue
			count += 1
			for field in ["nome", "tipo", "nivel_min", "custo_pontos", "prerequisitos"]:
				if not skill.has(field):
					return false
			if str(skill.get("tipo", "")).begins_with("ativa"):
				for field in ["custo_mp", "recarga", "multiplicador"]:
					if not skill.has(field):
						return false
		if count < 3:
			return false
	return true


static func validate_items(data: Dictionary) -> bool:
	if not data.has("itens") or not data.has("loja"):
		return false
	var itens: Dictionary = data["itens"]
	for item_id in ["espada_ferro", "pocao_vida", "gosma_de_slime"]:
		if not itens.has(item_id):
			return false
		var item: Dictionary = itens[item_id]
		for field in ["nome", "tipo", "raridade", "preco_compra", "preco_venda", "bonus"]:
			if not item.has(field):
				return false
	return true


static func validate_monsters(data: Dictionary) -> bool:
	if not data.has("monstros"):
		return false
	var monstros: Dictionary = data["monstros"]
	for key in ["slime_verde", "lobo_cinzento", "cogumelo_venenoso", "rei_lobo"]:
		if not monstros.has(key):
			return false
		var m: Dictionary = monstros[key]
		for field in ["nome", "vida", "velocidade", "dano", "xp", "ouro", "drops"]:
			if not m.has(field):
				return false
	return true


static func validate_quests(data: Dictionary) -> bool:
	if not data.has("missoes"):
		return false
	var missoes: Dictionary = data["missoes"]
	for key in ["q_slimes", "q_gosmas", "q_rei_lobo"]:
		if not missoes.has(key):
			return false
		var q: Dictionary = missoes[key]
		for field in ["nome", "doador", "descricao", "objetivo", "recompensa"]:
			if not q.has(field):
				return false
		var obj: Dictionary = q["objetivo"]
		for field in ["tipo", "alvo", "quantidade"]:
			if not obj.has(field):
				return false
	return true


static func validate_recipes(data: Dictionary) -> bool:
	if not data.has("receitas"):
		return false
	var receitas: Dictionary = data["receitas"]
	for key in ["r_espada_ferro", "r_pocao_vida", "r_amuleto_floresta"]:
		if not receitas.has(key):
			return false
		var r: Dictionary = receitas[key]
		if not r.has("materiais") or not r.has("resultado"):
			return false
	return true
