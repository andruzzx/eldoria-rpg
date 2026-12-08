extends SceneTree
## Teste de combate e classes (Etapa 2). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_combat.gd
## Carrega main.tscn com um Espadachim, testa ataque, morte de slime com
## XP/ouro, dano por contato, poção, habilidade de classe, morte do jogador
## com respawn, save/load com classe e inventário, e a tela de título.
## Imprime PASS/FAIL e sai com código 0 (tudo ok) ou 1 (falha).
## Usa o _process do MainLoop e tem um limite rígido de quadros.

var _main: Node
var _player: CharacterBody2D
var _stats: PlayerStats
var _inventory: Inventory
var _frame := 0
var _phase := 0
var _failures := 0
var _started := false
var _test_slime: CharacterBody2D
var _contact_slime: CharacterBody2D
var _potions_after_use := 2
var _expected_damage := 0


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	pass


func _start() -> void:
	# Sessão de Espadachim para a cena principal.
	# O autoload Game é acessado pelo nó (o identificador Game não existe
	# na compilação isolada do -s; ver docs/CHANGELOG.md).
	var game = root.get_node("Game")
	_stats = PlayerStats.new()
	_stats.apply_class("espadachim", DataLoader.classes())
	game.session_stats = _stats
	game.session_inventory = Inventory.new()
	_inventory = game.session_inventory
	var scene: PackedScene = load("res://scenes/main.tscn")
	_main = scene.instantiate()
	root.add_child(_main)
	_player = _main.get_node("Player")
	# RNG determinístico no jogador para prever crítico no teste.
	_player._rng.seed = 7
	var probe := RandomNumberGenerator.new()
	probe.seed = 7
	var will_crit := probe.randf() * 100.0 < _stats.crit_chance()
	_expected_damage = _stats.attack_power() * 2 if will_crit else _stats.attack_power()
	_started = true
	_frame = 0


func _process(_delta: float) -> bool:
	_frame += 1
	if not _started:
		if _frame >= 2:
			_start()
		return false
	if _frame > 600:
		print("FAIL: tempo limite de quadros atingido na fase %d" % _phase)
		_failures += 1
		_finish()
		return true
	match _phase:
		0:
			if _frame >= 5:
				_check("HUD tem barra de vida",
					_main.get_node_or_null("HUD/HPBar") != null)
				var hp_bar = _main.get_node("HUD/HPBar") as ProgressBar
				_check("barra de vida mostra máx 130 (VIT 8)",
					hp_bar.max_value == 130.0, "max=%s" % hp_bar.max_value)
				_check("HUD mostra nível 1",
					(_main.get_node("HUD/LevelLabel") as Label).text == "Nv 1")
				_check("habilidade do espadachim é Golpe Poderoso",
					_player.skill_id() == "golpe_poderoso")
				_check("painel de atributos começa escondido",
					not (_main.get_node("HUD/AttrsPanel") as PanelContainer).visible)
				_check("poções começam em 3",
					(_main.get_node("HUD/PotionLabel") as Label).text == "Poções: 3 [Q]")
				_phase = 1
		1:
			if _frame >= 8:
				# Slime de teste com vida alta, na frente do jogador.
				_test_slime = load("res://scenes/slime.tscn").instantiate()
				_main.add_child(_test_slime)
				_test_slime.hp_max = 100
				_test_slime.hp = 100
				_test_slime.position = Vector2(340, 640)
				_player.position = Vector2(300, 640)
				_player.velocity = Vector2.ZERO
				_player.facing = 1
				_phase = 2
		2:
			if _frame >= 14:
				_player.attack()
				_phase = 3
		3:
			if _frame >= 20:
				_check("ataque tirou vida do slime (dano esperado %d)" % _expected_damage,
					_test_slime.hp == 100 - _expected_damage, "hp=%d" % _test_slime.hp)
				_check("número de dano apareceu na cena",
					_count_damage_numbers() >= 1, "n=%d" % _count_damage_numbers())
				_phase = 4
		4:
			if _frame >= 23:
				_test_slime.take_damage(999)
				_phase = 5
		5:
			if _frame >= 29:
				_check("slime morreu e foi removido",
					not is_instance_valid(_test_slime))
				_check("matar slime deu 10 de XP", _stats.xp == 10, "xp=%d" % _stats.xp)
				_check("matar slime deu 3 de ouro", _stats.gold == 3, "ouro=%d" % _stats.gold)
				_phase = 6
		6:
			if _frame >= 32:
				# Slime encostado no jogador para testar dano por contato.
				_contact_slime = load("res://scenes/slime.tscn").instantiate()
				_main.add_child(_contact_slime)
				_contact_slime.position = Vector2(310, 640)
				_phase = 7
		7:
			if _frame >= 60:
				_check("contato com slime tirou vida do jogador",
					_stats.hp < _stats.hp_max(), "hp=%d/%d" % [_stats.hp, _stats.hp_max()])
				_contact_slime.queue_free()
				_phase = 8
		8:
			if _frame >= 63:
				var potions_before := _inventory.potion_count()
				var used: bool = _player.use_potion()
				_potions_after_use = potions_before - 1
				_check("poção foi usada", used)
				_check("poção curou até a vida cheia",
					_stats.hp == _stats.hp_max(), "hp=%d" % _stats.hp)
				_check("poções caíram de 3 para 2",
					_inventory.potion_count() == potions_before - 1,
					"poções=%d" % _inventory.potion_count())
				_phase = 9
		9:
			if _frame >= 66:
				# Lógica de classes (sem cena).
				var mago := PlayerStats.new()
				mago.apply_class("mago", DataLoader.classes())
				_check("mago tem INT 9", int(mago.attributes["INT"]) == 9)
				_check("mago tem vida máx 90 (VIT 4)", mago.hp_max() == 90)
				_check("mago tem mana máx 92 (INT 9)", mago.mp_max() == 92)
				_check("habilidade do mago é Bola de Fogo",
					Combat.skill_for_class("mago") == "bola_de_fogo")
				var skills: Dictionary = DataLoader.skills().get("skills", {})
				_check("skills.json válido", DataLoader.validate_skills(DataLoader.skills()))
				_check("bola de fogo causa 38 de dano (INT 9)",
					Combat.skill_damage(mago, skills["bola_de_fogo"]) == 38)
				var arqueiro := PlayerStats.new()
				arqueiro.apply_class("arqueiro", DataLoader.classes())
				_check("flecha dupla causa 11 por flecha (FOR 5)",
					Combat.skill_damage(arqueiro, skills["flecha_dupla"]) == 11)
				var gatuno := PlayerStats.new()
				gatuno.apply_class("gatuno", DataLoader.classes())
				_check("golpe furtivo causa 22 (FOR 5 x2)",
					Combat.skill_damage(gatuno, skills["golpe_furtivo"]) == 22)
				_phase = 10
		10:
			if _frame >= 69:
				# Habilidade em cena: vira Mago e lança a Bola de Fogo.
				_stats.apply_class("mago", DataLoader.classes())
				var mp_before := _stats.mp
				var ok: bool = _player.use_skill()
				_check("habilidade foi usada", ok)
				_check("habilidade custou 12 de MP",
					_stats.mp == mp_before - 12, "mp=%d" % _stats.mp)
				_check("habilidade entrou em recarga",
					_player.skill_cooldown_remaining() > 0.0)
				_check("projétil da bola de fogo existe na cena",
					get_nodes_in_group("projectile").size() >= 1)
				var ok2: bool = _player.use_skill()
				_check("habilidade em recarga não pode ser usada de novo", not ok2)
				_check("segunda tentativa não gastou MP",
					_stats.mp == mp_before - 12, "mp=%d" % _stats.mp)
				_phase = 11
		11:
			if _frame >= 75:
				_player._invuln_timer = 0.0
				_player.take_damage(9999)
				_check("morte restaurou a vida cheia",
					_stats.hp == _stats.hp_max(), "hp=%d" % _stats.hp)
				_check("morte voltou o jogador ao spawn",
					_player.position.distance_to(_player.spawn_point) < 5.0,
					"pos=%s" % _player.position)
				_check("morte mostrou o aviso na tela",
					(_main.get_node("HUD/DeathLabel") as Label).visible)
				_phase = 12
		12:
			if _frame >= 78:
				var err := SaveManager.save_game(_stats, _inventory)
				_check("save com classe e inventário retornou OK", err == OK)
				var loaded := SaveManager.load_game()
				_check("load devolveu PlayerStats", loaded != null)
				if loaded != null:
					_check("save/load preserva a classe mago",
						loaded.class_id == "mago", "classe=%s" % loaded.class_id)
					_check("save/load preserva INT 9",
						int(loaded.attributes["INT"]) == 9)
					_check("save/load preserva XP 10", loaded.xp == 10, "xp=%d" % loaded.xp)
					_check("save/load preserva ouro 3", loaded.gold == 3, "ouro=%d" % loaded.gold)
				var inv := SaveManager.load_inventory()
				_check("save/load preserva %d pocoes" % _potions_after_use,
					inv.potion_count() == _potions_after_use, "poções=%d" % inv.potion_count())
				SaveManager.delete_save()
				_phase = 13
		13:
			if _frame >= 81:
				var title_scene: PackedScene = load("res://scenes/title.tscn")
				var title = title_scene.instantiate()
				root.add_child(title)
				var buttons := _find_buttons(title)
				var class_buttons := 0
				var has_new_game := false
				for b in buttons:
					if (b as Button).toggle_mode:
						class_buttons += 1
					if (b as Button).text == "Novo Jogo":
						has_new_game = true
				_check("tela de título tem 4 botões de classe",
					class_buttons == 4, "n=%d" % class_buttons)
				_check("tela de título tem botão Novo Jogo", has_new_game)
				_finish()
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes de combate passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)


func _count_damage_numbers() -> int:
	var n := 0
	for node in _main.get_children():
		if String(node.name).begins_with("DamageNumber"):
			n += 1
	return n


func _find_buttons(node: Node) -> Array:
	var found: Array = []
	if node is Button:
		found.append(node)
	for child in node.get_children():
		found.append_array(_find_buttons(child))
	return found
