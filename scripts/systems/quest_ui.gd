class_name QuestUI
extends PanelContainer
## Diário de missões (Etapa 3): missões ativas com progresso, missões
## disponíveis para aceitar e concluídas. Montado em código.
## Emite "changed" após aceitar/concluir (o Main salva) e "closed".

signal changed
signal closed
## Pedido de conclusão de missão: o Main aplica a recompensa (precisa
## do stats) e atualiza os painéis.
signal complete_requested(quest_id: String)

var _quests: Quests
var _quests_data := {}
var _inventory: Inventory
var _box: VBoxContainer


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(540, 520)
	size = Vector2(540, 520)
	position = Vector2(370, 80)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_box)


func setup(quests: Quests, quests_data: Dictionary, inventory: Inventory) -> void:
	_quests = quests
	_quests_data = quests_data
	_inventory = inventory
	refresh()


func refresh() -> void:
	if _box == null or _quests == null:
		return
	for child in _box.get_children():
		child.queue_free()
	var title := Label.new()
	title.text = "Diário de Missões"
	title.add_theme_font_size_override("font_size", 20)
	_box.add_child(title)
	var missoes: Dictionary = _quests_data.get("missoes", {})
	_add_section("Ativas")
	var any_active := false
	for quest_id in missoes:
		if _quests.status(quest_id) in [Quests.STATUS_ACTIVE, Quests.STATUS_READY]:
			any_active = true
			_add_quest(quest_id, missoes[quest_id], true)
	if not any_active:
		_add_label("Nenhuma missão ativa. Fale com o Aldeão Bram ou aceite uma abaixo.", 13)
	_add_section("Disponíveis")
	var any_available := false
	for quest_id in missoes:
		if _quests.status(quest_id) == Quests.STATUS_AVAILABLE:
			any_available = true
			_add_quest(quest_id, missoes[quest_id], false)
	if not any_available:
		_add_label("Nenhuma missão disponível no momento.", 13)
	_add_section("Concluídas")
	var any_done := false
	for quest_id in missoes:
		if _quests.status(quest_id) == Quests.STATUS_DONE:
			any_done = true
			_add_label("✓ %s" % missoes[quest_id].get("nome", quest_id), 14)
	if not any_done:
		_add_label("Nenhuma missão concluída ainda.", 13)
	var close_btn := Button.new()
	close_btn.text = "Fechar [L]"
	close_btn.pressed.connect(_on_close)
	_box.add_child(close_btn)


func _add_quest(quest_id: String, quest: Dictionary, active: bool) -> void:
	_add_label("%s (de %s)" % [quest.get("nome", quest_id), quest.get("doador", "?")], 15)
	_add_label(quest.get("descricao", ""), 13)
	var obj: Dictionary = quest.get("objetivo", {})
	var reward: Dictionary = quest.get("recompensa", {})
	_add_label("Objetivo: %d/%d  •  Recompensa: %d XP, %d ouro" % [
		_quests.progress(quest_id), _quests.target(quest_id, _quests_data),
		int(reward.get("xp", 0)), int(reward.get("ouro", 0))], 13)
	if active:
		if _quests.status(quest_id) == Quests.STATUS_READY:
			var btn := Button.new()
			btn.text = "Concluir missão"
			btn.pressed.connect(_on_complete.bind(quest_id))
			_box.add_child(btn)
	else:
		var btn := Button.new()
		btn.text = "Aceitar missão"
		btn.pressed.connect(_on_accept.bind(quest_id))
		_box.add_child(btn)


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


func _on_accept(quest_id: String) -> void:
	if _quests.accept(quest_id, _quests_data):
		refresh()
		changed.emit()


func _on_complete(quest_id: String) -> void:
	complete_requested.emit(quest_id)


func _on_close() -> void:
	visible = false
	closed.emit()
