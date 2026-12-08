extends Control
## Tela de título (Etapa 2): nome do herói, escolha de classe entre as 4
## iniciais (dados em data/classes.json) e Novo Jogo / Continuar.
## A interface é montada em código para não depender de edição manual da cena.
## O personagem escolhido vai para Game.session_stats e a cena principal o usa.

var _selected_class := "espadachim"
var _name_input: LineEdit
var _desc_label: Label
var _continue_button: Button
var _class_buttons: Array[Button] = []


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#1c1917")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	var title := Label.new()
	title.text = "ELDORIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("#e5b878"))
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Um RPG 2D de fantasia medieval"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#b3a794"))
	box.add_child(subtitle)

	var name_label := Label.new()
	name_label.text = "Nome do herói:"
	box.add_child(name_label)

	_name_input = LineEdit.new()
	_name_input.text = "Herói de Aldoria"
	_name_input.custom_minimum_size = Vector2(360, 0)
	box.add_child(_name_input)

	var class_label := Label.new()
	class_label.text = "Escolha sua classe:"
	box.add_child(class_label)

	var class_row := HBoxContainer.new()
	class_row.add_theme_constant_override("separation", 8)
	box.add_child(class_row)

	var classes: Dictionary = DataLoader.classes().get("classes", {})
	var group := ButtonGroup.new()
	for class_id in ["espadachim", "mago", "arqueiro", "gatuno"]:
		var data: Dictionary = classes.get(class_id, {})
		var btn := Button.new()
		btn.text = str(data.get("nome", class_id))
		btn.toggle_mode = true
		btn.button_group = group
		btn.pressed.connect(_on_class_pressed.bind(class_id))
		class_row.add_child(btn)
		_class_buttons.append(btn)
	_class_buttons[0].button_pressed = true

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.custom_minimum_size = Vector2(360, 0)
	box.add_child(_desc_label)
	_on_class_pressed("espadachim")

	var new_button := Button.new()
	new_button.text = "Novo Jogo"
	new_button.pressed.connect(_on_new_game)
	box.add_child(new_button)

	_continue_button = Button.new()
	_continue_button.text = "Continuar"
	_continue_button.disabled = not SaveManager.has_save()
	_continue_button.pressed.connect(_on_continue)
	box.add_child(_continue_button)

	var hint := Label.new()
	hint.text = "A/D mover • Espaço pular • J atacar • K habilidade • Q poção • C atributos • H progressão • L missões"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("#b3a794"))
	box.add_child(hint)


func _on_class_pressed(class_id: String) -> void:
	_selected_class = class_id
	var classes: Dictionary = DataLoader.classes().get("classes", {})
	var data: Dictionary = classes.get(class_id, {})
	var attrs: Dictionary = data.get("atributos_base", {})
	var skill_id := Combat.skill_for_class(class_id)
	var skills: Dictionary = DataLoader.skills().get("skills", {})
	var skill: Dictionary = skills.get(skill_id, {})
	_desc_label.text = "%s\n%s\nAtributos: FOR %d • AGI %d • VIT %d • INT %d • DES %d • SOR %d\nHabilidade: %s — %s" % [
		data.get("nome", class_id),
		data.get("descricao", ""),
		int(attrs.get("FOR", 0)), int(attrs.get("AGI", 0)), int(attrs.get("VIT", 0)),
		int(attrs.get("INT", 0)), int(attrs.get("DES", 0)), int(attrs.get("SOR", 0)),
		skill.get("nome", ""), skill.get("descricao", ""),
	]


func _on_new_game() -> void:
	var stats := PlayerStats.new()
	var name := _name_input.text.strip_edges()
	stats.char_name = name if name != "" else "Herói de Aldoria"
	stats.apply_class(_selected_class, DataLoader.classes())
	Game.session_stats = stats
	Game.session_inventory = Inventory.new()
	Game.session_equipment = Equipment.new()
	Game.session_quests = Quests.new()
	Game.session_achievements = Achievements.new()
	Game.session_enhancement = Enhancement.new()
	Game.reset_run()
	SaveManager.save_game(stats, Game.session_inventory, Game.session_equipment, Game.session_quests, Game.session_achievements, Game.session_enhancement)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_continue() -> void:
	var stats := SaveManager.load_game()
	if stats == null:
		return
	Game.session_stats = stats
	Game.session_inventory = SaveManager.load_inventory()
	Game.session_equipment = SaveManager.load_equipment()
	Game.session_quests = SaveManager.load_quests()
	Game.session_achievements = SaveManager.load_achievements()
	Game.session_enhancement = SaveManager.load_enhancement()
	Game.reset_run()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
