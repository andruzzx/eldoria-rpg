class_name EnemyData
extends RefCounted
## Dados dos monstros da Etapa 4 (Minas, Caverna e Cidade): vivem em
## data/enemies.json, separado de data/monsters.json (Etapas 1–3) para
## não tocar em arquivos compartilhados. O carregador é o
## DataLoader.load_json genérico; a validação segue o mesmo padrão do
## DataLoader.validate_monsters.


static func load_data() -> Dictionary:
	return DataLoader.load_json("res://data/enemies.json")


static func monster(monster_id: String) -> Dictionary:
	var monstros: Dictionary = load_data().get("monstros", {})
	return monstros.get(monster_id, {})


## Validação simples: confere se os monstros da Etapa 4 existem e têm
## os campos obrigatórios.
static func validate(data: Dictionary) -> bool:
	if not data.has("monstros"):
		return false
	var monstros: Dictionary = data["monstros"]
	for key in ["morcego_da_mina", "esqueleto_mineiro", "golem_de_pedra", "morcego_da_caverna", "aranha_venenosa", "esqueleto_guerreiro", "guardiao_da_caverna"]:
		if not monstros.has(key):
			return false
		var m: Dictionary = monstros[key]
		for field in ["nome", "vida", "velocidade", "dano", "xp", "ouro", "drops"]:
			if not m.has(field):
				return false
	return true
