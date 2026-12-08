class_name Shop
extends RefCounted
## Regras de compra e venda (Etapa 3): preços em data/items.json.
## Sem nós de cena; a interface (shop_ui.gd) só chama estas funções.

static func price_buy(item: Dictionary) -> int:
	return int(item.get("preco_compra", 0))


static func price_sell(item: Dictionary) -> int:
	return int(item.get("preco_venda", 0))


static func can_buy(item_id: String, stats: PlayerStats, items_data: Dictionary) -> bool:
	var itens: Dictionary = items_data.get("itens", {})
	if not itens.has(item_id):
		return false
	return stats.gold >= price_buy(itens[item_id])


## Compra: tira o ouro e entrega o item. Falha sem ouro ou sem o item.
static func buy(item_id: String, stats: PlayerStats, inventory: Inventory, items_data: Dictionary) -> bool:
	if not can_buy(item_id, stats, items_data):
		return false
	var item: Dictionary = items_data["itens"][item_id]
	stats.gold -= price_buy(item)
	inventory.add_item(item_id, 1)
	return true


## Vende: tira o item do inventário e paga o preço de venda.
## Equipamentos equipados não podem ser vendidos.
static func sell(item_id: String, stats: PlayerStats, inventory: Inventory, items_data: Dictionary) -> bool:
	var itens: Dictionary = items_data.get("itens", {})
	if not itens.has(item_id):
		return false
	if not inventory.has(item_id):
		return false
	inventory.remove_item(item_id, 1)
	stats.gold += price_sell(itens[item_id])
	return true
