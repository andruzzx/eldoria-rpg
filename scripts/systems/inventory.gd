class_name Inventory
extends RefCounted
## Inventário simples (Etapa 2): poções de vida e contagem de itens.
## Ouro vive em PlayerStats.gold; moedas coletadas no mundo entram no
## Game.coins (sessão) e o ouro de monstros vai para o stats.
## Itens futuros (armas, armaduras, materiais) usam o mesmo dicionário.

const POTION_ID := "pocao_vida"
const POTION_HEAL_FRACTION := 0.4
const POTION_HEAL_MIN := 30
const STARTING_POTIONS := 3

var items := {POTION_ID: STARTING_POTIONS}


func potion_count() -> int:
	return int(items.get(POTION_ID, 0))


func add_potion(amount: int = 1) -> void:
	items[POTION_ID] = potion_count() + amount


## Usa uma poção: cura 40% da vida máxima (mínimo 30). Falha sem poção
## ou com a vida cheia.
func use_potion(stats: PlayerStats) -> bool:
	if potion_count() <= 0:
		return false
	if stats.hp >= stats.hp_max():
		return false
	var heal := maxi(int(stats.hp_max() * POTION_HEAL_FRACTION), POTION_HEAL_MIN)
	stats.hp = mini(stats.hp + heal, stats.hp_max())
	items[POTION_ID] = potion_count() - 1
	return true


func to_dict() -> Dictionary:
	return {"items": items.duplicate()}


static func from_dict(data: Dictionary) -> Inventory:
	var inv := Inventory.new()
	var saved: Dictionary = data.get("items", {})
	inv.items = {POTION_ID: int(saved.get(POTION_ID, STARTING_POTIONS))}
	return inv
