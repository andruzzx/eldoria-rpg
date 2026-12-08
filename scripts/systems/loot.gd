class_name Loot
extends RefCounted
## Rolagem de drops (Etapa 3): recebe a tabela de drops de um monstro
## (data/monsters.json) e devolve os itens sorteados. Sem nós de cena.

## Cada entrada da tabela: {"item": id, "chance": 0.0–1.0, "quantidade": n}.
## Chance 1.0 sempre entrega; 0.0 nunca entrega.
static func roll_drops(drop_table: Array, rng: RandomNumberGenerator) -> Array[String]:
	var drops: Array[String] = []
	for entry in drop_table:
		var drop: Dictionary = entry
		var chance := float(drop.get("chance", 0.0))
		if rng.randf() < chance:
			var amount := int(drop.get("quantidade", 1))
			for i in amount:
				drops.append(str(drop.get("item", "")))
	return drops
