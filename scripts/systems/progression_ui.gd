class_name ProgressionUI
extends PanelContainer
## Painel de progressão (Etapa 3): distribuir pontos de atributo,
## desbloquear habilidades da árvore, ativar habilidades e equipar /
## desequipar itens. Montado em código. Emite "changed" após cada ação
## para o Main salvar e atualizar a HUD.

signal changed

var _stats: PlayerStats
var _equipment: Equipment
var _inventory: Inventory
var _items_data := {}
var _tree_data := {}
var _box: VBoxContainer


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(540, 560)
	size = Vector2(540, 560)
	position = Vector2(370, 60)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_box)


func setup(stats: PlayerStats, equipment: Equipment, inventory: Inventory, items_data: Dictionary, tree_data: Dictionary) -> void:
	_stats = stats
	_equipment = equipment
	_inventory = inventory
	_items_data = items_data
	_tree_data = tree_data
	refresh()


func refresh() -> void:
	if _box == null or _stats == null:
		return
	for child in _box.get_children():
		child.queue_free()
	_add_title("Progressão — %s (Nv %d)" % [_stats.char_name, _stats.level])
	_add_label("Pontos de atributo: %d   •   Pontos de habilidade: %d" % [_stats.stat_points, _stats.skill_points])
	_add_section("Atributos")
	for attr in PlayerStats.STAT_KEYS:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s: %d" % [attr, _stats.effective_attr(attr)]
		label.custom_minimum_size = Vector2(220, 0)
		row.add_child(label)
		var btn := Button.new()
		btn.text = "+1"
		btn.disabled = _stats.stat_points <= 0
		btn.pressed.connect(_on_add_stat.bind(attr))
		row.add_child(btn)
		_box.add_child(row)
	_add_section("Habilidades — %s" % _stats.class_id)
	var skills: Dictionary = _tree_data.get("skills", {})
	for skill_id in skills:
		var skill: Dictionary = skills[skill_id]
		if str(skill.get("classe", "")) != _stats.class_id:
			continue
		var unlocked := _stats.unlocked_skills.has(skill_id)
		var is_active: bool = _stats.active_skill_id == skill_id
		var status := "Desbloqueada" if unlocked else "Bloqueada (Nv %d)" % int(skill.get("nivel_min", 1))
		if is_active:
			status = "Ativa ✓"
		_add_label("%s — %s" % [skill.get("nome", skill_id), status])
		_add_label("  %s" % skill.get("descricao", ""), 13)
		if not unlocked:
			var btn := Button.new()
			btn.text = "Desbloquear (1 ponto de habilidade)"
			btn.disabled = _stats.skill_points < int(skill.get("custo_pontos", 1)) or _stats.level < int(skill.get("nivel_min", 1))
			btn.pressed.connect(_on_unlock_skill.bind(skill_id))
			_box.add_child(btn)
		elif str(skill.get("tipo", "")).begins_with("ativa") and not is_active:
			var use_btn := Button.new()
			use_btn.text = "Usar esta habilidade"
			use_btn.pressed.connect(_on_set_active_skill.bind(skill_id))
			_box.add_child(use_btn)
	_add_section("Equipamentos")
	for slot in Equipment.SLOTS:
		var equipped_id := _equipment.equipped(slot)
		var row := HBoxContainer.new()
		var label := Label.new()
		var item_name := _item_name(equipped_id) if equipped_id != "" else "— vazio —"
		label.text = "%s: %s" % [slot.capitalize(), item_name]
		label.custom_minimum_size = Vector2(300, 0)
		row.add_child(label)
		if equipped_id != "":
			var btn := Button.new()
			btn.text = "Desequipar"
			btn.pressed.connect(_on_unequip.bind(slot))
			row.add_child(btn)
		_box.add_child(row)
	_add_label("Na mochila (equipáveis):", 14)
	var itens: Dictionary = _items_data.get("itens", {})
	for item_id in _inventory.items:
		if not itens.has(item_id):
			continue
		var item: Dictionary = itens[item_id]
		if Equipment.slot_for(item) == "":
			continue
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s x%d" % [item.get("nome", item_id), _inventory.count(item_id)]
		label.custom_minimum_size = Vector2(300, 0)
		row.add_child(label)
		var btn := Button.new()
		btn.text = "Equipar"
		btn.pressed.connect(_on_equip.bind(item_id))
		row.add_child(btn)
		_box.add_child(row)
	var close_btn := Button.new()
	close_btn.text = "Fechar [H]"
	close_btn.pressed.connect(func() -> void: visible = false)
	_box.add_child(close_btn)


func _item_name(item_id: String) -> String:
	var itens: Dictionary = _items_data.get("itens", {})
	if itens.has(item_id):
		return str(itens[item_id].get("nome", item_id))
	return item_id


func _add_title(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 20)
	_box.add_child(label)


func _add_section(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	_box.add_child(label)


func _add_label(text: String, font_size: int = 14) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	_box.add_child(label)


func _on_add_stat(attr: String) -> void:
	if _stats.allocate_stat(attr):
		refresh()
		changed.emit()


func _on_unlock_skill(skill_id: String) -> void:
	if _stats.unlock_skill(skill_id, _tree_data):
		refresh()
		changed.emit()


func _on_set_active_skill(skill_id: String) -> void:
	_stats.active_skill_id = skill_id
	refresh()
	changed.emit()


func _on_equip(item_id: String) -> void:
	if _equipment.equip(item_id, _inventory, _items_data):
		refresh()
		changed.emit()


func _on_unequip(slot: String) -> void:
	if _equipment.unequip(slot, _inventory):
		refresh()
		changed.emit()
