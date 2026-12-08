class_name Crafting
extends RefCounted
## Fabricação (Etapa 3): receitas em data/recipes.json.
## Consome os materiais do inventário e entrega o item criado.
## Sem nós de cena; a interface (shop_ui.gd) só chama estas funções.

static func can_craft(recipe_id: String, inventory: Inventory, recipes_data: Dictionary) -> bool:
	var receitas: Dictionary = recipes_data.get("receitas", {})
	if not receitas.has(recipe_id):
		return false
	var materiais: Dictionary = receitas[recipe_id].get("materiais", {})
	for item_id in materiais:
		if not inventory.has(str(item_id), int(materiais[item_id])):
			return false
	return true


## Cria o item: consome os materiais e entrega o resultado.
## Retorna o id do item criado, ou "" se não deu para criar.
static func craft(recipe_id: String, inventory: Inventory, recipes_data: Dictionary) -> String:
	if not can_craft(recipe_id, inventory, recipes_data):
		return ""
	var receita: Dictionary = recipes_data["receitas"][recipe_id]
	var materiais: Dictionary = receita.get("materiais", {})
	for item_id in materiais:
		inventory.remove_item(str(item_id), int(materiais[item_id]))
	var resultado: Dictionary = receita.get("resultado", {})
	var result_id := str(resultado.get("item", ""))
	var amount := int(resultado.get("quantidade", 1))
	if result_id != "":
		inventory.add_item(result_id, amount)
	return result_id
