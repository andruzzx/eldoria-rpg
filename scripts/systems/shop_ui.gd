class_name ShopUI
extends PanelContainer
## Loja do comerciante Fenn (Etapa 3): abas Comprar / Vender / Criar.
## Montada em código. Emite "changed" após cada transação (o Main salva)
## e "closed" quando o jogador fecha a loja.

signal changed
signal closed

const RARITY_COLORS := {
	"comum": Color("#d8d8d8"),
	"incomum": Color("#58b368"),
	"raro": Color("#5a8fd8"),
	"epico": Color("#a05ad8"),
	"lendario": Color("#e8912a"),
}

var _stats: PlayerStats
var _inventory: Inventory
var _items_data := {}
var _recipes_data := {}
var _box: VBoxContainer
var _content: VBoxContainer
var _gold_label: Label
var _tab := "comprar"


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(560, 560)
	size = Vector2(560, 560)
	position = Vector2(360, 60)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_box)


func setup(stats: PlayerStats, inventory: Inventory, items_data: Dictionary, recipes_data: Dictionary) -> void:
	_stats = stats
	_inventory = inventory
	_items_data = items_data
	_recipes_data = recipes_data
	refresh()


func refresh() -> void:
	if _box == null or _stats == null:
		return
	for child in _box.get_children():
		child.queue_free()
	var title := Label.new()
	title.text = "Loja do Comerciante Fenn"
	title.add_theme_font_size_override("font_size", 20)
	_box.add_child(title)
	_gold_label = Label.new()
	_gold_label.text = "Seu ouro: %d" % _stats.gold
	_box.add_child(_gold_label)
	var tabs := HBoxContainer.new()
	for tab in ["comprar", "vender", "criar"]:
		var btn := Button.new()
		btn.text = tab.capitalize()
		btn.disabled = _tab == tab
		btn.pressed.connect(_on_tab.bind(tab))
		tabs.add_child(btn)
	_box.add_child(tabs)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 4)
	_box.add_child(_content)
	match _tab:
		"comprar":
			_build_buy()
		"vender":
			_build_sell()
		"criar":
			_build_craft()
	var close_btn := Button.new()
	close_btn.text = "Fechar"
	close_btn.pressed.connect(_on_close)
	_box.add_child(close_btn)


func _rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, Color("#d8d8d8"))


func _row(label_text: String, button_text: String, callable: Callable, disabled: bool) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(340, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(label)
	var btn := Button.new()
	btn.text = button_text
	btn.disabled = disabled
	btn.pressed.connect(callable)
	row.add_child(btn)
	_content.add_child(row)


func _build_buy() -> void:
	var itens: Dictionary = _items_data.get("itens", {})
	for item_id in _items_data.get("loja", []):
		if not itens.has(item_id):
			continue
		var item: Dictionary = itens[item_id]
		_row("%s (%s) — %d ouro" % [item.get("nome", item_id), item.get("raridade", ""), Shop.price_buy(item)],
			"Comprar", _on_buy.bind(item_id), not Shop.can_buy(item_id, _stats, _items_data))


func _build_sell() -> void:
	var itens: Dictionary = _items_data.get("itens", {})
	for item_id in _inventory.items:
		if not itens.has(item_id):
			continue
		var item: Dictionary = itens[item_id]
		_row("%s x%d — vende por %d ouro" % [item.get("nome", item_id), _inventory.count(item_id), Shop.price_sell(item)],
			"Vender", _on_sell.bind(item_id), false)


func _build_craft() -> void:
	var receitas: Dictionary = _recipes_data.get("receitas", {})
	var itens: Dictionary = _items_data.get("itens", {})
	for recipe_id in receitas:
		var recipe: Dictionary = receitas[recipe_id]
		var result: Dictionary = recipe.get("resultado", {})
		var result_name := str(itens.get(result.get("item", ""), {}).get("nome", result.get("item", "")))
		var parts: Array[String] = []
		var materiais: Dictionary = recipe.get("materiais", {})
		for mat_id in materiais:
			var mat_name := str(itens.get(mat_id, {}).get("nome", mat_id))
			parts.append("%dx %s (tem %d)" % [int(materiais[mat_id]), mat_name, _inventory.count(str(mat_id))])
		_row("%s ← %s" % [result_name, ", ".join(parts)],
			"Criar", _on_craft.bind(recipe_id), not Crafting.can_craft(recipe_id, _inventory, _recipes_data))


func _on_tab(tab: String) -> void:
	_tab = tab
	refresh()


func _on_buy(item_id: String) -> void:
	if Shop.buy(item_id, _stats, _inventory, _items_data):
		refresh()
		changed.emit()


func _on_sell(item_id: String) -> void:
	if Shop.sell(item_id, _stats, _inventory, _items_data):
		refresh()
		changed.emit()


func _on_craft(recipe_id: String) -> void:
	if Crafting.craft(recipe_id, _inventory, _recipes_data) != "":
		refresh()
		changed.emit()


func _on_close() -> void:
	visible = false
	closed.emit()
