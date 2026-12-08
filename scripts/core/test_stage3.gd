extends SceneTree
## Teste da Etapa 3 (progressão, equipamentos, economia, missões,
## Floresta Antiga e chefe). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_stage3.gd
## Carrega main.tscn com um Espadachim e testa pontos de atributo,
## árvore de habilidades, equipamentos, loja, crafting, missões, drops,
## a cena da floresta e o save/load com os novos dados.
## Imprime PASS/FAIL e sai com código 0 (tudo ok) ou 1 (falha).

var _main: Node
var _player: CharacterBody2D
var _stats: PlayerStats
var _inventory: Inventory
var _equipment: Equipment
var _quests: Quests
var _frame := 0
var _phase := 0
var _failures := 0
var _started := false


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	pass


func _start() -> void:
	var game = root.get_node("Game")
	_stats = PlayerStats.new()
	_stats.apply_class("espadachim", DataLoader.classes())
	game.session_stats = _stats
	game.session_inventory = Inventory.new()
	game.session_equipment = Equipment.new()
	game.session_quests = Quests.new()
	_inventory = game.session_inventory
	_equipment = game.session_equipment
	_quests = game.session_quests
	var scene: PackedScene = load("res://scenes/main.tscn")
	_main = scene.instantiate()
	root.add_child(_main)
	_player = _main.get_node("Player")
	_started = true
	_frame = 0


func _process(_delta: float) -> bool:
	_frame += 1
	if not _started:
		if _frame >= 2:
			_start()
		return false
	if _frame > 900:
		print("FAIL: tempo limite de quadros atingido na fase %d" % _phase)
		_failures += 1
		_finish()
		return true
	match _phase:
		0:
			if _frame >= 5:
				_check("JSONs novos validos",
					DataLoader.validate_skill_tree(DataLoader.skill_tree())
					and DataLoader.validate_items(DataLoader.items())
					and DataLoader.validate_monsters(DataLoader.monsters())
					and DataLoader.validate_quests(DataLoader.quests())
					and DataLoader.validate_recipes(DataLoader.recipes()))
				_check("vila tem portal para a floresta",
					_main.get_node_or_null("PortalForest") != null)
				_check("portal da vila aponta para a floresta",
					_main.get_node("PortalForest").get("target_scene") == "res://scenes/forest.tscn")
				_check("vila tem comerciante",
					_main.get_node_or_null("Merchant") != null)
				_check("painel de progressao existe e comeca escondido",
					_main.get_node_or_null("HUD/ProgressionPanel") != null
					and not (_main.get_node("HUD/ProgressionPanel") as PanelContainer).visible)
				_check("painel da loja existe e comeca escondido",
					_main.get_node_or_null("HUD/ShopPanel") != null
					and not (_main.get_node("HUD/ShopPanel") as PanelContainer).visible)
				_check("painel de missoes existe e comeca escondido",
					_main.get_node_or_null("HUD/QuestPanel") != null
					and not (_main.get_node("HUD/QuestPanel") as PanelContainer).visible)
				_phase = 1
		1:
			if _frame >= 8:
				# Pontos de atributo: sobe para o nível 2 (100 XP).
				_stats.gain_xp(100)
				_check("subiu para o nivel 2", _stats.level == 2, "nv=%d" % _stats.level)
				_check("nivel 2 deu 5 pontos de atributo", _stats.stat_points == 5)
				_check("nivel 2 deu 1 ponto de habilidade", _stats.skill_points == 1)
				var ok := _stats.allocate_stat("FOR")
				_check("distribuir ponto em FOR funciona", ok)
				_check("FOR foi de 8 para 9", int(_stats.attributes["FOR"]) == 9)
				_check("ataque subiu para 20 (FOR 9, nv 2)", _stats.attack_power() == 20, "atk=%d" % _stats.attack_power())
				_check("pontos de atributo cairam para 4", _stats.stat_points == 4)
				_check("atributo invalido nao gasta ponto", not _stats.allocate_stat("XXX"))
				var pobre := PlayerStats.new()
				_check("sem pontos, distribuir falha", not pobre.allocate_stat("FOR"))
				_phase = 2
		2:
			if _frame >= 11:
				# Árvore de habilidades.
				var tree := DataLoader.skill_tree()
				_check("habilidade inicial e golpe poderoso",
					_stats.active_skill_id == "golpe_poderoso")
				_check("golpe firme exige nv 3 (falha no nv 2)",
					not _stats.unlock_skill("golpe_firme", tree))
				var mago := PlayerStats.new()
				mago.apply_class("mago", DataLoader.classes())
				_check("mago nao desbloqueia habilidade de espadachim",
					not mago.unlock_skill("golpe_poderoso", tree))
				var ok := _stats.unlock_skill("postura_defensiva", tree)
				_check("postura defensiva desbloqueada", ok)
				_check("postura defensiva deu +15% de vida (155)",
					_stats.hp_max() == 155, "hp_max=%d" % _stats.hp_max())
				_check("desbloquear de novo falha",
					not _stats.unlock_skill("postura_defensiva", tree))
				_stats.gain_xp(300)
				_check("subiu para o nivel 3", _stats.level == 3, "nv=%d" % _stats.level)
				var ok2 := _stats.unlock_skill("golpe_firme", tree)
				_check("golpe firme desbloqueado no nv 3", ok2)
				_check("golpe firme virou a habilidade ativa",
					_stats.active_skill_id == "golpe_firme")
				var skills: Dictionary = tree.get("skills", {})
				_check("golpe firme causa 52 (21 x 2.5)",
					Combat.skill_damage(_stats, skills["golpe_firme"]) == 52,
					"dano=%d" % Combat.skill_damage(_stats, skills["golpe_firme"]))
				_phase = 3
		3:
			if _frame >= 14:
				# Equipamentos.
				var items := DataLoader.items()
				_inventory.add_item("espada_ferro", 1)
				_inventory.add_item("tunica_de_couro", 1)
				_check("equipar item que nao existe falha",
					not _equipment.equip("espada_inexistente", _inventory, items))
				_check("equipar pocao falha (nao e equipamento)",
					not _equipment.equip("pocao_vida", _inventory, items))
				var ok := _equipment.equip("espada_ferro", _inventory, items)
				_check("espada de ferro equipada", ok)
				_main._apply_bonuses()
				_check("espada de ferro deu +4 FOR (ataque 29)",
					_stats.attack_power() == 29, "atk=%d" % _stats.attack_power())
				_check("espada saiu do inventario ao equipar",
					_inventory.count("espada_ferro") == 0)
				var ok2 := _equipment.equip("tunica_de_couro", _inventory, items)
				_check("tunica de couro equipada", ok2)
				_main._apply_bonuses()
				_check("tunica deu +2 VIT (vida max 184: 160 x 1.15)",
					_stats.hp_max() == 184, "hp_max=%d" % _stats.hp_max())
				var ok3 := _equipment.unequip("arma", _inventory)
				_check("desequipar devolve a espada ao inventario", ok3)
				_main._apply_bonuses()
				_check("ataque voltou para 21 sem a espada",
					_stats.attack_power() == 21, "atk=%d" % _stats.attack_power())
				_check("desequipar espaco vazio falha",
					not _equipment.unequip("arma", _inventory))
				_phase = 4
		4:
			if _frame >= 17:
				# Loja: compra e venda.
				var items := DataLoader.items()
				_stats.gold = 200
				var ok := Shop.buy("espada_ferro", _stats, _inventory, items)
				_check("compra da espada de ferro funcionou", ok)
				_check("compra tirou 120 de ouro (ficou 80)", _stats.gold == 80, "ouro=%d" % _stats.gold)
				_check("compra entregou a espada (agora sao 2)", _inventory.count("espada_ferro") == 2)
				_check("comprar sem ouro falha",
					not Shop.buy("espada_do_guarda", _stats, _inventory, items))
				var ok2 := Shop.sell("espada_ferro", _stats, _inventory, items)
				_check("venda da espada funcionou", ok2)
				_check("venda devolveu 60 de ouro (ficou 140)", _stats.gold == 140, "ouro=%d" % _stats.gold)
				_check("vender item que nao tem falha",
					not Shop.sell("espada_do_guarda", _stats, _inventory, items))
				_phase = 5
		5:
			if _frame >= 20:
				# Crafting.
				var recipes := DataLoader.recipes()
				_check("criar sem materiais falha",
					Crafting.craft("r_pocao_vida", _inventory, recipes) == "")
				_inventory.add_item("gosma_de_slime", 2)
				_inventory.add_item("cogumelo_brilhante", 1)
				var potions_before := _inventory.potion_count()
				var made := Crafting.craft("r_pocao_vida", _inventory, recipes)
				_check("crafting criou pocao de vida", made == "pocao_vida")
				_check("crafting deu +2 pocoes",
					_inventory.potion_count() == potions_before + 2,
					"pocoes=%d" % _inventory.potion_count())
				_check("crafting consumiu as gosmas",
					_inventory.count("gosma_de_slime") == 0)
				_check("crafting consumiu o cogumelo",
					_inventory.count("cogumelo_brilhante") == 0)
				_phase = 6
		6:
			if _frame >= 23:
				# Missões: matar slimes.
				var quests_data := DataLoader.quests()
				_check("aceitar missao dos slimes funciona",
					_quests.accept("q_slimes", quests_data))
				_check("aceitar de novo falha",
					not _quests.accept("q_slimes", quests_data))
				_quests.on_enemy_killed("slime_verde", quests_data)
				_quests.on_enemy_killed("slime_verde", quests_data)
				_check("2 de 3 slimes nao conclui",
					_quests.status("q_slimes") == Quests.STATUS_ACTIVE)
				_quests.on_enemy_killed("lobo_cinzento", quests_data)
				_check("lobo nao conta para a missao dos slimes",
					_quests.progress("q_slimes") == 2)
				_quests.on_enemy_killed("slime_verde", quests_data)
				_check("3 slimes deixam a missao pronta",
					_quests.status("q_slimes") == Quests.STATUS_READY)
				var xp_before := _stats.xp
				var gold_before := _stats.gold
				var ok := _quests.complete("q_slimes", quests_data, _stats, _inventory)
				_check("concluir missao funciona", ok)
				_check("missao concluida deu 50 de XP", _stats.xp == xp_before + 50, "xp=%d" % _stats.xp)
				_check("missao concluida deu 20 de ouro", _stats.gold == gold_before + 20, "ouro=%d" % _stats.gold)
				_check("missao ficou concluida",
					_quests.status("q_slimes") == Quests.STATUS_DONE)
				_phase = 7
		7:
			if _frame >= 26:
				# Missões: coletar e chefe.
				var quests_data := DataLoader.quests()
				_check("aceitar missao das gosmas funciona",
					_quests.accept("q_gosmas", quests_data))
				_inventory.add_item("gosma_de_slime", 3)
				_quests.refresh_collect(quests_data, _inventory)
				_check("3 gosmas deixam a missao pronta",
					_quests.status("q_gosmas") == Quests.STATUS_READY)
				var potions_before := _inventory.potion_count()
				var ok := _quests.complete("q_gosmas", quests_data, _stats, _inventory)
				_check("concluir missao das gosmas funciona", ok)
				_check("missao consumiu as 3 gosmas",
					_inventory.count("gosma_de_slime") == 0)
				_check("recompensa deu +1 pocao",
					_inventory.potion_count() == potions_before + 1)
				_check("aceitar missao do rei lobo funciona",
					_quests.accept("q_rei_lobo", quests_data))
				_quests.on_boss_defeated("rei_lobo", quests_data)
				_check("derrotar o rei lobo deixa a missao pronta",
					_quests.status("q_rei_lobo") == Quests.STATUS_READY)
				_phase = 8
		8:
			if _frame >= 29:
				# Drops (loot determinístico).
				var rng := RandomNumberGenerator.new()
				rng.seed = 42
				var drops := Loot.roll_drops([{"item": "a", "chance": 1.0}, {"item": "b", "chance": 0.0}], rng)
				_check("chance 1.0 sempre entrega o item", drops.has("a"))
				_check("chance 0.0 nunca entrega o item", not drops.has("b"))
				var slime_table: Array = DataLoader.monsters()["monstros"]["slime_verde"]["drops"]
				var drops2 := Loot.roll_drops(slime_table, rng)
				var valid := true
				for d in drops2:
					if d != "gosma_de_slime" and d != "espada_ferro":
						valid = false
				_check("drops do slime so trazem itens validos", valid)
				_phase = 9
		9:
			if _frame >= 32:
				# Cena da Floresta Antiga (só inspeciona, sem entrar).
				var forest_scene: PackedScene = load("res://scenes/forest.tscn")
				var forest = forest_scene.instantiate()
				_check("floresta tem o chefe Rei Lobo",
					forest.get_node_or_null("BossWolf") != null)
				_check("floresta tem 3 lobos",
					forest.get_node_or_null("Wolf1") != null
					and forest.get_node_or_null("Wolf2") != null
					and forest.get_node_or_null("Wolf3") != null)
				_check("floresta tem 2 cogumelos",
					forest.get_node_or_null("Mushroom1") != null
					and forest.get_node_or_null("Mushroom2") != null)
				var portal = forest.get_node("PortalBack")
				_check("portal da floresta volta para a vila",
					portal.get("target_scene") == "res://scenes/main.tscn")
				_check("portal da floresta surge no fim da vila",
					portal.get("spawn_position") == Vector2(2400, 656))
				forest.queue_free()
				_phase = 10
		10:
			if _frame >= 35:
				# Save/load com equipamentos, missões e habilidades.
				_inventory.add_item("espada_ferro", 1)
				_equipment.equip("espada_ferro", _inventory, DataLoader.items())
				_main._apply_bonuses()
				var err := SaveManager.save_game(_stats, _inventory, _equipment, _quests)
				_check("save da etapa 3 retornou OK", err == OK)
				var loaded := SaveManager.load_game()
				_check("load devolveu PlayerStats", loaded != null)
				if loaded != null:
					_check("save/load preserva nivel 3", loaded.level == 3, "nv=%d" % loaded.level)
					_check("save/load preserva golpe firme desbloqueado",
						loaded.unlocked_skills.has("golpe_firme"))
					_check("save/load preserva habilidade ativa golpe firme",
						loaded.active_skill_id == "golpe_firme")
					_check("save/load preserva ouro",
						loaded.gold == _stats.gold, "ouro=%d" % loaded.gold)
				var eq := SaveManager.load_equipment()
				_check("save/load preserva espada equipada",
					eq.equipped("arma") == "espada_ferro", "arma=%s" % eq.equipped("arma"))
				var q := SaveManager.load_quests()
				_check("save/load preserva missao dos slimes concluida",
					q.status("q_slimes") == Quests.STATUS_DONE)
				_check("save/load preserva missao do rei lobo pronta",
					q.status("q_rei_lobo") == Quests.STATUS_READY)
				var inv := SaveManager.load_inventory()
				_check("save/load preserva pocoes",
					inv.potion_count() == _inventory.potion_count(),
					"pocoes=%d" % inv.potion_count())
				SaveManager.delete_save()
				_phase = 11
		11:
			if _frame >= 38:
				# Painéis: abrir/fechar sem erro.
				var game = root.get_node("Game")
				game.shop_requested.emit()
				_check("pedido de loja abriu o painel",
					(_main.get_node("HUD/ShopPanel") as PanelContainer).visible)
				_main._shop_ui._on_close()
				_check("fechar a loja escondeu o painel",
					not (_main.get_node("HUD/ShopPanel") as PanelContainer).visible)
				_main._prog_ui.refresh()
				_main._shop_ui.refresh()
				_main._quest_ui.refresh()
				_check("painéis atualizam sem erro", true)
				_finish()
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes da etapa 3 passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)
