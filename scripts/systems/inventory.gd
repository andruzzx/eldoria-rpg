class_name Inventory
extends RefCounted
## Inventário (Etapa 3): poções de vida, materiais, equipamentos e itens
## de missão, todos no mesmo dicionário id → quantidade.
## Ouro vive em PlayerStats.gold; moedas coletadas no mundo entram no
## Game.coins (sessão) e o ouro de monstros vai para o stats.

const POTION_ID := "pocao_vida"
const POTION_HEAL_FRACTION := 0.4
const POTION_HEAL_MIN := 30
const STARTING_POTIONS := 3

var items := {POTION_ID: STARTING_POTIONS}


func potion_count() -> int:
	return count(POTION_ID)


func count(item_id: String) -> int:
	return int(items.get(item_id, 0))


func has(item_id: String, amount: int = 1) -> bool:
	return count(item_id) >= amount


func add_item(item_id: String, amount: int = 1) -> void:
	items[item_id] = count(item_id) + amount


func remove_item(item_id: String, amount: int = 1) -> bool:
	if not has(item_id, amount):
		return false
	var left := count(item_id) - amount
	if left <= 0:
		items.erase(item_id)
	else:
		items[item_id] = left
	return true


func add_potion(amount: int = 1) -> void:
	add_item(POTION_ID, amount)


## Usa uma poção: cura 40% da vida máxima (mínimo 30). Falha sem poção
## ou com a vida cheia.
func use_potion(stats: PlayerStats) -> bool:
	if potion_count() <= 0:
		return false
	if stats.hp >= stats.hp_max():
		return false
	var heal := maxi(int(stats.hp_max() * POTION_HEAL_FRACTION), POTION_HEAL_MIN)
	stats.hp = mini(stats.hp + heal, stats.hp_max())
	remove_item(POTION_ID, 1)
	return true


func to_dict() -> Dictionary:
	return {"items": items.duplicate()}


static func from_dict(data: Dictionary) -> Inventory:
	var inv := Inventory.new()
	var saved: Dictionary = data.get("items", {})
	inv.items = {}
	for key in saved:
		inv.items[str(key)] = int(saved[key])
	if not inv.items.has(POTION_ID):
		inv.items[POTION_ID] = STARTING_POTIONS
	return inv
