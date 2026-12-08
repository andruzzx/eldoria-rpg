extends Node2D
## Cena principal (Etapa 2): monta o HUD de RPG (vida, mana, XP, nível,
## habilidade com recarga, poções, atributos) e liga os sistemas pelos
## sinais do Game. O cenário em si está na cena main.tscn.
## O personagem vem da tela de título (Game.session_stats) ou do save;
## sem nenhum dos dois, cria um Espadachim padrão.

var stats: PlayerStats
var inventory: Inventory

@onready var player: Player = $Player
@onready var coins_label: Label = $HUD/CoinsLabel
@onready var goal_label: Label = $HUD/GoalLabel

var _hp_bar: ProgressBar
var _mp_bar: ProgressBar
var _xp_bar: ProgressBar
var _level_label: Label
var _skill_label: Label
var _potion_label: Label
var _attrs_panel: PanelContainer
var _attrs_label: Label
var _death_label: Label
var _death_timer := 0.0


func _ready() -> void:
	if Game.session_stats != null:
		stats = Game.session_stats
		inventory = Game.session_inventory if Game.session_inventory != null else Inventory.new()
	else:
		stats = SaveManager.load_game()
		if stats == null:
			stats = PlayerStats.new()
		inventory = SaveManager.load_inventory()
	player.setup(stats, inventory)
	_build_hud()
	_update_hud()
	Game.coin_collected.connect(_on_coin_collected)
	Game.goal_reached.connect(_on_goal_reached)
	Game.enemy_defeated.connect(_on_enemy_defeated)
	Game.damage_dealt.connect(_on_damage_dealt)
	Game.player_died.connect(_on_player_died)
	Game.stats_changed.connect(_update_hud)
	Game.potion_used.connect(_on_potion_used)


func _build_hud() -> void:
	var hud: CanvasLayer = $HUD
	_hp_bar = _make_bar(hud, "HPBar", Vector2(16, 40), Vector2(220, 18), Color("#a33b2e"))
	_mp_bar = _make_bar(hud, "MPBar", Vector2(16, 62), Vector2(220, 14), Color("#2c4f7c"))
	_xp_bar = _make_bar(hud, "XPBar", Vector2(16, 80), Vector2(220, 10), Color("#d9a441"))
	_level_label = _make_label(hud, "LevelLabel", Vector2(246, 40), "Nv 1")
	_skill_label = _make_label(hud, "SkillLabel", Vector2(16, 98), "")
	_potion_label = _make_label(hud, "PotionLabel", Vector2(16, 122), "")
	_attrs_panel = PanelContainer.new()
	_attrs_panel.name = "AttrsPanel"
	_attrs_panel.position = Vector2(1040, 12)
	_attrs_panel.visible = false
	_attrs_label = Label.new()
	_attrs_label.add_theme_font_size_override("font_size", 15)
	_attrs_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	_attrs_panel.add_child(_attrs_label)
	hud.add_child(_attrs_panel)
	_death_label = _make_label(hud, "DeathLabel", Vector2(440, 320), "Você morreu! Renascendo...")
	_death_label.add_theme_font_size_override("font_size", 26)
	_death_label.visible = false
	(coins_label as Label).position = Vector2(16, 12)


func _make_bar(hud: CanvasLayer, bar_name: String, pos: Vector2, size: Vector2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.name = bar_name
	bar.position = pos
	bar.custom_minimum_size = size
	bar.size = size
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bar.add_theme_stylebox_override("background", bg)
	hud.add_child(bar)
	return bar


func _make_label(hud: CanvasLayer, label_name: String, pos: Vector2, text: String) -> Label:
	var label := Label.new()
	label.name = label_name
	label.position = pos
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 4)
	hud.add_child(label)
	return label


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_stats"):
		_attrs_panel.visible = not _attrs_panel.visible
		_update_hud()
	if _death_timer > 0.0:
		_death_timer -= delta
		if _death_timer <= 0.0:
			_death_label.visible = false
	# Recarga da habilidade na HUD (atualiza 1x por quadro, barato).
	var skill := player.skill_data()
	var cd := player.skill_cooldown_remaining()
	if skill.is_empty():
		_skill_label.text = ""
	elif cd > 0.0:
		_skill_label.text = "%s: %.1fs" % [skill.get("nome", "Habilidade"), cd]
	else:
		_skill_label.text = "%s [K] pronta (%d MP)" % [skill.get("nome", "Habilidade"), int(skill.get("custo_mp", 0))]


func _update_hud() -> void:
	_hp_bar.max_value = stats.hp_max()
	_hp_bar.value = stats.hp
	_mp_bar.max_value = stats.mp_max()
	_mp_bar.value = stats.mp
	_xp_bar.max_value = stats.xp_needed()
	_xp_bar.value = stats.xp
	_level_label.text = "Nv %d" % stats.level
	_potion_label.text = "Poções: %d [Q]" % inventory.potion_count()
	_attrs_label.text = "Atributos de %s (%s)\nFOR %d • AGI %d • VIT %d\nINT %d • DES %d • SOR %d\nOuro: %d • Pontos: %d" % [
		stats.char_name, stats.class_id,
		int(stats.attributes["FOR"]), int(stats.attributes["AGI"]), int(stats.attributes["VIT"]),
		int(stats.attributes["INT"]), int(stats.attributes["DES"]), int(stats.attributes["SOR"]),
		stats.gold, stats.stat_points,
	]


func _on_coin_collected(count: int) -> void:
	coins_label.text = "Moedas: %d" % count


func _on_goal_reached() -> void:
	goal_label.text = "Parabéns! Fim da demonstração."
	goal_label.visible = true
	SaveManager.save_game(stats, inventory)


func _on_enemy_defeated(xp: int, gold: int) -> void:
	var old_level := stats.level
	stats.gain_xp(xp)
	stats.gold += gold
	# 25% de chance de o monstro deixar uma poção de vida.
	if randf() < 0.25:
		inventory.add_potion()
		_potion_label.text = "Poções: %d [Q]" % inventory.potion_count()
	if stats.level > old_level:
		goal_label.text = "Subiu para o nível %d!" % stats.level
		goal_label.visible = true
	Game.stats_changed.emit()


func _on_damage_dealt(world_pos: Vector2, amount: int, is_crit: bool) -> void:
	var number := DamageNumber.new()
	number.name = "DamageNumber"
	number.setup(amount, is_crit)
	number.position = world_pos
	add_child(number)


func _on_player_died() -> void:
	_death_label.visible = true
	_death_timer = 2.0
	SaveManager.save_game(stats, inventory)


func _on_potion_used(count: int) -> void:
	_potion_label.text = "Poções: %d [Q]" % count
