extends Node2D
## Cena principal (Etapa 3): monta o HUD de RPG (vida, mana, XP, nível,
## habilidade com recarga, poções, atributos) e os painéis de progressão,
## loja e missões; liga os sistemas pelos sinais do Game. O cenário em si
## está na cena main.tscn (vila) ou forest.tscn (Floresta Antiga).
## O personagem vem da tela de título (Game.session_stats) ou do save;
## sem nenhum dos dois, cria um Espadachim padrão.

var stats: PlayerStats
var inventory: Inventory
var equipment: Equipment
var quests: Quests
var achievements: Achievements
var enhancement: Enhancement
var audio: AudioManager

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
var _notice_label: Label
var _notice_timer := 0.0
var _prog_ui: ProgressionUI
var _shop_ui: ShopUI
var _quest_ui: QuestUI


func _ready() -> void:
	if Game.session_stats != null:
		stats = Game.session_stats
		inventory = Game.session_inventory if Game.session_inventory != null else Inventory.new()
		equipment = Game.session_equipment if Game.session_equipment != null else Equipment.new()
		quests = Game.session_quests if Game.session_quests != null else Quests.new()
		achievements = Game.session_achievements if Game.session_achievements != null else Achievements.new()
		enhancement = Game.session_enhancement if Game.session_enhancement != null else Enhancement.new()
	else:
		stats = SaveManager.load_game()
		if stats == null:
			stats = PlayerStats.new()
		inventory = SaveManager.load_inventory()
		equipment = SaveManager.load_equipment()
		quests = SaveManager.load_quests()
		achievements = SaveManager.load_achievements()
		enhancement = SaveManager.load_enhancement()
	Game.session_achievements = achievements
	Game.session_enhancement = enhancement
	_apply_bonuses()
	# Áudio e conquistas (Etapa 5): música da região e aviso de conquista.
	audio = SaveManager.load_audio()
	audio.name = "AudioManager"
	add_child(audio)
	audio.set_music("vila" if scene_file_path.ends_with("main.tscn") else "floresta")
	achievements.unlocked.connect(_on_achievement_unlocked)
	# Troca de região por portal: surge no ponto de destino.
	if Game.next_spawn != Vector2.ZERO:
		player.position = Game.next_spawn
		player.spawn_point = Game.next_spawn
		Game.next_spawn = Vector2.ZERO
	player.setup(stats, inventory)
	_build_hud()
	_build_panels()
	_update_hud()
	Game.coin_collected.connect(_on_coin_collected)
	Game.goal_reached.connect(_on_goal_reached)
	Game.enemy_defeated.connect(_on_enemy_defeated)
	Game.enemy_killed.connect(_on_enemy_killed)
	Game.item_dropped.connect(_on_item_dropped)
	Game.boss_defeated.connect(_on_boss_defeated)
	Game.damage_dealt.connect(_on_damage_dealt)
	Game.player_died.connect(_on_player_died)
	Game.stats_changed.connect(_update_hud)
	Game.potion_used.connect(_on_potion_used)
	Game.shop_requested.connect(_on_shop_requested)


## Aplica os bônus de equipamento e recalcula as passivas.
func _apply_bonuses() -> void:
	stats.equipment_bonus = equipment.bonus(DataLoader.items())
	# Bônus extra do aprimoramento (Etapa 5) soma ao bônus de equipamento.
	var extra: Dictionary = enhancement.bonus_for_equipment(equipment, DataLoader.items())
	for attr in extra:
		stats.equipment_bonus[attr] = int(stats.equipment_bonus.get(attr, 0)) + int(extra[attr])
	stats.recalc_passives(DataLoader.skill_tree())
	stats.hp = mini(stats.hp, stats.hp_max())
	stats.mp = mini(stats.mp, stats.mp_max())


func _save() -> void:
	SaveManager.save_game(stats, inventory, equipment, quests, achievements, enhancement, audio)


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
	_notice_label = _make_label(hud, "NoticeLabel", Vector2(390, 280), "")
	_notice_label.add_theme_font_size_override("font_size", 20)
	_notice_label.visible = false
	(coins_label as Label).position = Vector2(16, 12)
	if DisplayServer.is_touchscreen_available():
		($HUD/HelpLabel as Label).text = "Botões na tela: ◀ ▶ mover • PULAR • ATK atacar • HAB habilidade • POÇÃO • FALAR"
	else:
		($HUD/HelpLabel as Label).text = "A/D mover • Espaço pular • E falar • J atacar • K habilidade • Q poção • C atributos • H progressão • L missões"
	var touch := TouchControls.new()
	touch.name = "TouchControls"
	hud.add_child(touch)


func _build_panels() -> void:
	var hud: CanvasLayer = $HUD
	_prog_ui = ProgressionUI.new()
	_prog_ui.name = "ProgressionPanel"
	hud.add_child(_prog_ui)
	_prog_ui.setup(stats, equipment, inventory, DataLoader.items(), DataLoader.skill_tree())
	_prog_ui.changed.connect(_on_panel_changed)
	_shop_ui = ShopUI.new()
	_shop_ui.name = "ShopPanel"
	hud.add_child(_shop_ui)
	_shop_ui.setup(stats, inventory, DataLoader.items(), DataLoader.recipes())
	_shop_ui.changed.connect(_on_panel_changed)
	_shop_ui.closed.connect(_on_panel_closed)
	_quest_ui = QuestUI.new()
	_quest_ui.name = "QuestPanel"
	hud.add_child(_quest_ui)
	_quest_ui.setup(quests, DataLoader.quests(), inventory)
	_quest_ui.changed.connect(_on_panel_changed)
	_quest_ui.closed.connect(_on_panel_closed)
	_quest_ui.complete_requested.connect(_on_quest_complete_requested)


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
	if Input.is_action_just_pressed("toggle_progression"):
		var prog_was_visible := _prog_ui.visible
		_close_panels()
		_prog_ui.visible = not prog_was_visible
		if _prog_ui.visible:
			_prog_ui.refresh()
	if Input.is_action_just_pressed("toggle_quests"):
		var quest_was_visible := _quest_ui.visible
		_close_panels()
		_quest_ui.visible = not quest_was_visible
		if _quest_ui.visible:
			_quest_ui.refresh()
	Game.ui_open = _shop_ui.visible or _prog_ui.visible or _quest_ui.visible
	if _death_timer > 0.0:
		_death_timer -= delta
		if _death_timer <= 0.0:
			_death_label.visible = false
	if _notice_timer > 0.0:
		_notice_timer -= delta
		if _notice_timer <= 0.0:
			_notice_label.visible = false
	# Recarga da habilidade na HUD (atualiza 1x por quadro, barato).
	var skill := player.skill_data()
	var cd := player.skill_cooldown_remaining()
	if skill.is_empty():
		_skill_label.text = ""
	elif cd > 0.0:
		_skill_label.text = "%s: %.1fs" % [skill.get("nome", "Habilidade"), cd]
	else:
		_skill_label.text = "%s [K] pronta (%d MP)" % [skill.get("nome", "Habilidade"), int(skill.get("custo_mp", 0))]


func _close_panels() -> void:
	_prog_ui.visible = false
	_shop_ui.visible = false
	_quest_ui.visible = false


func _show_notice(text: String) -> void:
	_notice_label.text = text
	_notice_label.visible = true
	_notice_timer = 2.5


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
		stats.effective_attr("FOR"), stats.effective_attr("AGI"), stats.effective_attr("VIT"),
		stats.effective_attr("INT"), stats.effective_attr("DES"), stats.effective_attr("SOR"),
		stats.gold, stats.stat_points,
	]


func _on_panel_changed() -> void:
	_apply_bonuses()
	achievements.on_gold_changed(stats.gold)
	_save()
	_update_hud()


func _on_panel_closed() -> void:
	Game.ui_open = false


func _on_coin_collected(count: int) -> void:
	coins_label.text = "Moedas: %d" % count
	audio.play_sfx("moeda")
	achievements.on_coin_collected(count)


func _on_goal_reached() -> void:
	goal_label.text = "Parabéns! Fim da demonstração."
	goal_label.visible = true
	_save()


func _on_enemy_defeated(xp: int, gold: int) -> void:
	var old_level := stats.level
	stats.gain_xp(xp)
	stats.gold += gold
	audio.play_sfx("morte_monstro")
	achievements.on_gold_changed(stats.gold)
	# 25% de chance de o monstro deixar uma poção de vida.
	if randf() < 0.25:
		inventory.add_potion()
		_potion_label.text = "Poções: %d [Q]" % inventory.potion_count()
	if stats.level > old_level:
		audio.play_sfx("subiu_nivel")
		achievements.on_level_changed(stats.level)
		goal_label.text = "Subiu para o nível %d!" % stats.level
		goal_label.visible = true
	Game.stats_changed.emit()


func _on_enemy_killed(monster_id: String) -> void:
	quests.on_enemy_killed(monster_id, DataLoader.quests())
	achievements.on_enemy_killed(monster_id)
	_check_quest_ready()
	_save()


func _on_item_dropped(item_id: String) -> void:
	inventory.add_item(item_id, 1)
	quests.refresh_collect(DataLoader.quests(), inventory)
	_check_quest_ready()
	var item_name := str(DataLoader.items().get("itens", {}).get(item_id, {}).get("nome", item_id))
	_show_notice("Ganhou: %s" % item_name)
	Game.stats_changed.emit()


func _on_boss_defeated(boss_id: String) -> void:
	quests.on_boss_defeated(boss_id, DataLoader.quests())
	achievements.on_boss_defeated(boss_id)
	_check_quest_ready()
	_show_notice("Chefe derrotado! A floresta está em paz.")
	_save()


func _check_quest_ready() -> void:
	var missoes: Dictionary = DataLoader.quests().get("missoes", {})
	for quest_id in missoes:
		if quests.status(quest_id) == Quests.STATUS_READY:
			_show_notice("Missão pronta: %s (aperte L)" % missoes[quest_id].get("nome", quest_id))


func _on_quest_complete_requested(quest_id: String) -> void:
	if quests.complete(quest_id, DataLoader.quests(), stats, inventory):
		Game.quest_completed.emit(quest_id)
		achievements.on_quest_completed(_done_quest_count())
		_show_notice("Missão concluída! Recompensa recebida.")
		_quest_ui.refresh()
		_save()
		_update_hud()


## Quantas missões já estão concluídas (para a conquista Herói de Aldoria).
func _done_quest_count() -> int:
	var count := 0
	var missoes: Dictionary = DataLoader.quests().get("missoes", {})
	for id in missoes:
		if quests.status(id) == Quests.STATUS_DONE:
			count += 1
	return count


## Conquista desbloqueada (Etapa 5): aviso na tela e recompensa em XP/ouro.
func _on_achievement_unlocked(achievement_id: String) -> void:
	var data: Dictionary = Achievements.load_data().get("conquistas", {}).get(achievement_id, {})
	var reward: Dictionary = achievements.reward_for(achievement_id)
	if int(reward.get("xp", 0)) > 0:
		stats.gain_xp(int(reward.get("xp", 0)))
	if int(reward.get("ouro", 0)) > 0:
		stats.gold += int(reward.get("ouro", 0))
	_show_notice("Conquista: %s" % str(data.get("nome", achievement_id)))
	_save()
	_update_hud()


func _on_damage_dealt(world_pos: Vector2, amount: int, is_crit: bool) -> void:
	var number := DamageNumber.new()
	number.name = "DamageNumber"
	number.setup(amount, is_crit)
	number.position = world_pos
	add_child(number)
	audio.play_sfx("ataque")


func _on_player_died() -> void:
	_death_label.visible = true
	_death_timer = 2.0
	audio.play_sfx("dano")
	_save()


func _on_potion_used(count: int) -> void:
	_potion_label.text = "Poções: %d [Q]" % count


func _on_shop_requested() -> void:
	_close_panels()
	_shop_ui.refresh()
	_shop_ui.visible = true
	Game.ui_open = true
