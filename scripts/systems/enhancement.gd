class_name Enhancement
extends RefCounted
## Aprimoramento de equipamentos (Etapa 5): cada item equipável pode subir
## até o nível +5, gastando ouro e Pedras de Forja. Cada nível soma +1 em
## cada atributo que o item já tem de bônus. O bônus extra é somado ao
## bônus de equipamento no Main (ver notas de integração): ele entra no
## `stats.equipment_bonus` junto com `Equipment.bonus()`.
## Não depende de nós de cena: pode ser testado sem abrir o jogo.

const MAX_LEVEL := 5
const MATERIAL_ID := "pedra_de_forja"
const GOLD_FRACTION := 0.2

var levels := {}


func level(item_id: String) -> int:
	return int(levels.get(item_id, 0))


## Bônus extra do item aprimorado: +1 por nível em cada atributo do bônus-base.
func bonus_for(item_id: String, items_data: Dictionary) -> Dictionary:
	var lv := level(item_id)
	if lv <= 0:
		return {}
	var item: Dictionary = items_data.get("itens", {}).get(item_id, {})
	var base: Dictionary = item.get("bonus", {})
	var extra := {}
	for attr in base:
		extra[attr] = lv
	return extra


## Soma do bônus extra de tudo que está equipado.
func bonus_for_equipment(equipment: Equipment, items_data: Dictionary) -> Dictionary:
	var total := {}
	for slot in Equipment.SLOTS:
		var item_id := equipment.equipped(slot)
		if item_id == "":
			continue
		var extra := bonus_for(item_id, items_data)
		for attr in extra:
			total[attr] = int(total.get(attr, 0)) + int(extra[attr])
	return total


## Custo do próximo nível: ouro (fração do preço de compra, crescente)
## e Pedras de Forja (nível + 1). Devolve {} se o item não for aprimorável.
func cost_for(item_id: String, items_data: Dictionary) -> Dictionary:
	var lv := level(item_id)
	if lv >= MAX_LEVEL:
		return {}
	var item: Dictionary = items_data.get("itens", {}).get(item_id, {})
	if item.is_empty():
		return {}
	if str(item.get("tipo", "")) not in Equipment.SLOTS:
		return {}
	var gold := int(round(float(item.get("preco_compra", 0)) * GOLD_FRACTION * (lv + 1)))
	return {"ouro": maxi(gold, 1), "materiais": {MATERIAL_ID: lv + 1}}


func can_enhance(item_id: String, inventory: Inventory, gold: int, items_data: Dictionary, owned: bool = true) -> bool:
	if not owned:
		return false
	var cost := cost_for(item_id, items_data)
	if cost.is_empty():
		return false
	if gold < int(cost.get("ouro", 0)):
		return false
	var mats: Dictionary = cost.get("materiais", {})
	for mat_id in mats:
		if not inventory.has(str(mat_id), int(mats[mat_id])):
			return false
	return true


## Aplica o aprimoramento: consome ouro e materiais, sobe um nível.
## `owned` diz se o item está no inventário ou equipado (o custo em
## materiais sempre sai do inventário). Falha sem ouro, sem materiais,
## no nível máximo ou com item inválido.
func enhance(item_id: String, inventory: Inventory, stats: PlayerStats, items_data: Dictionary, owned: bool = true) -> bool:
	if not owned:
		return false
	var cost := cost_for(item_id, items_data)
	if cost.is_empty():
		return false
	if stats.gold < int(cost.get("ouro", 0)):
		return false
	var mats: Dictionary = cost.get("materiais", {})
	for mat_id in mats:
		if not inventory.has(str(mat_id), int(mats[mat_id])):
			return false
	stats.gold -= int(cost.get("ouro", 0))
	for mat_id in mats:
		inventory.remove_item(str(mat_id), int(mats[mat_id]))
	levels[item_id] = level(item_id) + 1
	return true


func to_dict() -> Dictionary:
	return {"levels": levels.duplicate()}


static func from_dict(data: Dictionary) -> Enhancement:
	var e := Enhancement.new()
	var saved: Dictionary = data.get("levels", {})
	e.levels = {}
	for key in saved:
		e.levels[str(key)] = int(saved[key])
	return e
