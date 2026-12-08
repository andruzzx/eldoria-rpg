class_name Equipment
extends RefCounted
## Equipamentos (Etapa 3): 3 espaços — arma, armadura e acessório.
## Os bônus vêm de data/items.json e são somados por atributo.
## Não depende de nós de cena: pode ser testado sem abrir o jogo.

const SLOTS := ["arma", "armadura", "acessorio"]

var slots := {"arma": "", "armadura": "", "acessorio": ""}


func equipped(slot: String) -> String:
	return str(slots.get(slot, ""))


## Espaço que um item ocupa (o "tipo" dele em items.json).
static func slot_for(item: Dictionary) -> String:
	var tipo := str(item.get("tipo", ""))
	if SLOTS.has(tipo):
		return tipo
	return ""


## Equipa um item do inventário. Se o espaço já tinha item, o antigo
## volta para o inventário. Falha sem o item ou com tipo inválido.
func equip(item_id: String, inventory: Inventory, items_data: Dictionary) -> bool:
	var itens: Dictionary = items_data.get("itens", {})
	if not itens.has(item_id):
		return false
	var slot := slot_for(itens[item_id])
	if slot == "":
		return false
	if not inventory.has(item_id):
		return false
	var old := equipped(slot)
	inventory.remove_item(item_id, 1)
	if old != "":
		inventory.add_item(old, 1)
	slots[slot] = item_id
	return true


## Desequipa o item de um espaço, devolvendo-o ao inventário.
func unequip(slot: String, inventory: Inventory) -> bool:
	if not SLOTS.has(slot):
		return false
	var item_id := equipped(slot)
	if item_id == "":
		return false
	slots[slot] = ""
	inventory.add_item(item_id, 1)
	return true


## Soma dos bônus de atributos de tudo que está equipado.
func bonus(items_data: Dictionary) -> Dictionary:
	var itens: Dictionary = items_data.get("itens", {})
	var total := {}
	for slot in SLOTS:
		var item_id := equipped(slot)
		if item_id == "" or not itens.has(item_id):
			continue
		var item_bonus: Dictionary = itens[item_id].get("bonus", {})
		for attr in item_bonus:
			total[attr] = int(total.get(attr, 0)) + int(item_bonus[attr])
	return total


func to_dict() -> Dictionary:
	return {"slots": slots.duplicate()}


static func from_dict(data: Dictionary) -> Equipment:
	var eq := Equipment.new()
	var saved: Dictionary = data.get("slots", {})
	for slot in SLOTS:
		eq.slots[slot] = str(saved.get(slot, ""))
	return eq
