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
