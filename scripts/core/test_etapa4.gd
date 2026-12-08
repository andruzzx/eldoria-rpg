extends SceneTree
## Teste da Etapa 4 (evoluções de classe, Minas Abandonadas, Caverna
## dos Monstros com dungeon e chefe, Cidade Principal). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_etapa4.gd
## Imprime PASS/FAIL e sai com código 0 (tudo ok) ou 1 (falha).
## Segue o padrão dos testes anteriores: carrega main.tscn com um
## Espadachim, testa em fases por quadros. Não referencia a classe
## Portal estaticamente (armadilha do harness headless documentada em
## docs/ARCHITECTURE.md): portais são lidos por get() dinâmico.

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
var _last_killed := ""
var _last_boss := ""


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	pass


func _on_enemy_killed(monster_id: String) -> void:
	_last_killed = monster_id


func _on_boss_defeated(boss_id: String) -> void:
	_last_boss = boss_id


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
	game.enemy_killed.connect(_on_enemy_killed)
	game.boss_defeated.connect(_on_boss_defeated)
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
				# Dados novos válidos.
				var classes := DataLoader.classes()
				_check("classes.json tem 5 evolucoes",
					(classes.get("evolucoes", {}) as Dictionary).size() == 5)
				_check("espadachim pode virar cavaleiro ou templario",
					Evolution.available_evolutions("espadachim", classes) == ["cavaleiro", "templario"])
				_check("mago pode virar mago arcano",
					Evolution.available_evolutions("mago", classes) == ["mago_arcano"])
				_check("arqueiro pode virar cacador",
					Evolution.available_evolutions("arqueiro", classes) == ["cacador"])
				_check("gatuno pode virar assassino",
					Evolution.available_evolutions("gatuno", classes) == ["assassino"])
				var tree := DataLoader.skill_tree()
				var skills: Dictionary = tree.get("skills", {})
				_check("arvore tem 22 habilidades (12 antigas + 10 novas)",
					skills.size() == 22, "n=%d" % skills.size())
				_check("carga do cavaleiro existe (3x, nv 10)",
					skills.has("carga_do_cavaleiro")
					and float(skills["carga_do_cavaleiro"].get("multiplicador", 0.0)) == 3.0
					and int(skills["carga_do_cavaleiro"].get("nivel_min", 0)) == 10)
				_check("chuva arcana existe (2.5x, projetil)",
					skills.has("chuva_arcana")
					and float(skills["chuva_arcana"].get("multiplicador", 0.0)) == 2.5
					and str(skills["chuva_arcana"].get("tipo", "")) == "ativa_projetil")
				_check("dados dos monstros da etapa 4 validos",
					EnemyData.validate(EnemyData.load_data()))
				var loot: Dictionary = DataLoader.load_json("res://data/loot_etapa4.json")
				_check("loot da etapa 4 tem 9 itens",
					(loot.get("itens", {}) as Dictionary).size() == 9)
				_check("armadura do guardiao e lendaria",
					str((loot["itens"] as Dictionary)["armadura_do_guardiao"].get("raridade", "")) == "lendario")
				_phase = 1
		1:
			if _frame >= 8:
				# Portões da evolução: nível, classe base e id válido.
				var classes := DataLoader.classes()
				var tree := DataLoader.skill_tree()
				_check("nv 9 nao pode evoluir",
					not Evolution.can_evolve(9, "espadachim", "", "cavaleiro", classes))
				_check("nv 10 pode evoluir para cavaleiro",
					Evolution.can_evolve(10, "espadachim", "", "cavaleiro", classes))
				_check("mago nao pode virar cavaleiro",
					not Evolution.can_evolve(10, "mago", "", "cavaleiro", classes))
				_check("evolucao inexistente nao pode",
					not Evolution.can_evolve(10, "espadachim", "", "paladino", classes))
				_check("ja evoluido nao pode evoluir de novo",
					not Evolution.can_evolve(10, "espadachim", "cavaleiro", "templario", classes))
				_check("evolve_to no nv 1 falha",
					not _stats.evolve_to("cavaleiro", classes, tree))
				_check("evolucao nao mudou a classe no nv 1",
					_stats.evolution_id == "")
				_phase = 2
		2:
			if _frame >= 11:
				# Espadachim nv 10 → Cavaleiro.
				var classes := DataLoader.classes()
				var tree := DataLoader.skill_tree()
				_stats.level = 10
				_stats.hp = _stats.hp_max()
				var ok := _stats.evolve_to("cavaleiro", classes, tree)
				_check("evolucao para cavaleiro funcionou", ok)
				_check("evolution_id ficou cavaleiro", _stats.evolution_id == "cavaleiro")
				_check("cavaleiro deu +3 FOR (8 para 11)", _stats.effective_attr("FOR") == 11)
				_check("cavaleiro deu +3 VIT (8 para 11)", _stats.effective_attr("VIT") == 11)
				_check("cavaleiro tem vida max 225 (205 x 1.10)",
					_stats.hp_max() == 225, "hp_max=%d" % _stats.hp_max())
				_check("vida encheu ao evoluir", _stats.hp == 225)
				_check("carga do cavaleiro desbloqueada",
					_stats.unlocked_skills.has("carga_do_cavaleiro"))
				_check("carga do cavaleiro virou a habilidade ativa",
					_stats.active_skill_id == "carga_do_cavaleiro")
				_check("ataque do cavaleiro e 32 (FOR 11, nv 10)",
					_stats.attack_power() == 32, "atk=%d" % _stats.attack_power())
				var skills: Dictionary = tree.get("skills", {})
				_check("carga do cavaleiro causa 96 (32 x 3)",
					Combat.skill_damage(_stats, skills["carga_do_cavaleiro"]) == 96,
					"dano=%d" % Combat.skill_damage(_stats, skills["carga_do_cavaleiro"]))
				_check("evoluir de novo falha",
					not _stats.evolve_to("templario", classes, tree))
				_phase = 3
		3:
			if _frame >= 14:
				# Templário, Mago Arcano, Caçador e Assassino.
				var classes := DataLoader.classes()
				var tree := DataLoader.skill_tree()
				var templario := PlayerStats.new()
				templario.apply_class("espadachim", classes)
				templario.level = 10
				_check("templario evolui", templario.evolve_to("templario", classes, tree))
				_check("templario tem INT 5 (3 + 2)", templario.effective_attr("INT") == 5)
				_check("templario tem vida max 214 (195 x 1.10)",
					templario.hp_max() == 214, "hp_max=%d" % templario.hp_max())
				_check("templario tem mana max 85 (78 x 1.10)",
					templario.mp_max() == 85, "mp_max=%d" % templario.mp_max())
				_check("julgamento sagrado virou a ativa",
					templario.active_skill_id == "julgamento_sagrado")
				var skills: Dictionary = tree.get("skills", {})
				_check("julgamento sagrado causa 90 (30 x 3)",
					Combat.skill_damage(templario, skills["julgamento_sagrado"]) == 90)
				var mago := PlayerStats.new()
				mago.apply_class("mago", classes)
				mago.level = 10
				_check("mago arcano evolui", mago.evolve_to("mago_arcano", classes, tree))
				_check("mago arcano tem INT 13 (9 + 4)", mago.effective_attr("INT") == 13)
				_check("mago arcano tem mana max 170 (142 x 1.20)",
					mago.mp_max() == 170, "mp_max=%d" % mago.mp_max())
				_check("chuva arcana virou a ativa",
					mago.active_skill_id == "chuva_arcana")
				var arqueiro := PlayerStats.new()
				arqueiro.apply_class("arqueiro", classes)
				arqueiro.level = 10
				_check("cacador evolui", arqueiro.evolve_to("cacador", classes, tree))
				_check("cacador tem critico 19.9 (5 + 2.5 + 2.4 + 10)",
					absf(arqueiro.crit_chance() - 19.9) < 0.01, "crit=%.1f" % arqueiro.crit_chance())
				_check("flecha perfurante causa 77 (22 x 3.5)",
					Combat.skill_damage(arqueiro, skills["flecha_perfurante"]) == 77)
				var gatuno := PlayerStats.new()
				gatuno.apply_class("gatuno", classes)
				gatuno.level = 10
				_check("assassino evolui", gatuno.evolve_to("assassino", classes, tree))
				_check("assassino tem critico 26.8 (5 + 5 + 1.8 + 15)",
					absf(gatuno.crit_chance() - 26.8) < 0.01, "crit=%.1f" % gatuno.crit_chance())
				_check("lamina fantasma causa 60 (20 x 3)",
					Combat.skill_damage(gatuno, skills["lamina_fantasma"]) == 60)
				_phase = 4
		4:
			if _frame >= 17:
				# Habilidades evoluídas desbloqueáveis com pontos (nv 11).
				var tree := DataLoader.skill_tree()
				_stats.level = 11
				_stats.skill_points = 1
				var ok := _stats.unlock_skill("escudo_divino", tree)
				_check("escudo divino desbloqueado no nv 11", ok)
				_check("escudo divino deu +10% de vida (252 = 210 x 1.20)",
					_stats.hp_max() == 252, "hp_max=%d" % _stats.hp_max())
				var mago := PlayerStats.new()
				mago.apply_class("mago", DataLoader.classes())
				_check("sem evoluir, chuva arcana nao desbloqueia",
					not mago.unlock_skill("chuva_arcana", tree))
				_phase = 5
		5:
			if _frame >= 20:
				# Save/load preserva a evolução.
				var err := SaveManager.save_game(_stats, _inventory, _equipment, _quests)
				_check("save com evolucao retornou OK", err == OK)
				var loaded := SaveManager.load_game()
				_check("load devolveu PlayerStats", loaded != null)
				if loaded != null:
					_check("save/load preserva evolution_id cavaleiro",
						loaded.evolution_id == "cavaleiro")
					_check("save/load preserva bonus de evolucao (hp_pct 0.10)",
						absf(float(loaded.evolution_bonus.get("hp_pct", 0.0)) - 0.10) < 0.001)
					_check("save/load preserva carga do cavaleiro ativa",
						loaded.active_skill_id == "carga_do_cavaleiro")
					_check("save/load preserva vida max 252 com escudo divino",
						loaded.hp_max() == 252, "hp_max=%d" % loaded.hp_max())
				SaveManager.delete_save()
				_phase = 6
		6:
			if _frame >= 23:
				# Monstros novos instanciados na cena (com _ready).
				var bat_scene: PackedScene = load("res://scenes/bat.tscn")
				var bat = bat_scene.instantiate()
				bat.name = "TestBat"
				root.add_child(bat)
				var golem_scene: PackedScene = load("res://scenes/golem.tscn")
				var golem = golem_scene.instantiate()
				golem.name = "TestGolem"
				root.add_child(golem)
				var boss_scene: PackedScene = load("res://scenes/cave_boss.tscn")
				var boss = boss_scene.instantiate()
				boss.name = "TestBoss"
				root.add_child(boss)
				_frame = 23
				_phase = 7
		7:
			if _frame >= 26:
				var bat = root.get_node("TestBat")
				_check("morcego da mina tem vida 30",
					bat.get("hp_max") == 30, "hp=%s" % str(bat.get("hp_max")))
				_check("morcego da mina tem dano 7",
					bat.get("damage") == 7)
				_check("morcego da mina da 25 de XP",
					bat.get("xp_reward") == 25)
				var golem = root.get_node("TestGolem")
				_check("golem tem vida 80 e dano 12",
					golem.get("hp_max") == 80 and golem.get("damage") == 12)
				var boss = root.get_node("TestBoss")
				_check("guardiao da caverna tem vida 400",
					boss.get("hp_max") == 400, "hp=%s" % str(boss.get("hp_max")))
				_check("guardiao da caverna tem dano 18",
					boss.get("damage") == 18)
				_check("guardiao da caverna tem escala 1.8",
					(boss as Node2D).scale == Vector2(1.8, 1.8))
				_last_killed = ""
				_last_boss = ""
				bat.call("take_damage", 999)
				_check("morcego morto emitiu enemy_killed",
					_last_killed == "morcego_da_mina", "id=%s" % _last_killed)
				_check("morcego morto foi marcado para sumir",
					(bat as Node).is_queued_for_deletion())
				boss.call("take_damage", 999)
				_check("chefe morto emitiu boss_defeated",
					_last_boss == "guardiao_da_caverna", "id=%s" % _last_boss)
				_check("chefe morto foi marcado para sumir",
					(boss as Node).is_queued_for_deletion())
				golem.queue_free()
				_phase = 8
		8:
			if _frame >= 29:
				# Cenas das regiões novas (só inspeciona, sem entrar).
				var mines_scene: PackedScene = load("res://scenes/mines.tscn")
				var mines = mines_scene.instantiate()
				_check("minas tem 2 morcegos", mines.get_node_or_null("Bat1") != null and mines.get_node_or_null("Bat2") != null)
				_check("minas tem 2 esqueletos", mines.get_node_or_null("Skeleton1") != null and mines.get_node_or_null("Skeleton2") != null)
				_check("minas tem 1 golem", mines.get_node_or_null("Golem1") != null)
				_check("minas tem o mineiro Duro",
					mines.get_node_or_null("Miner") != null
					and str(mines.get_node("Miner").get("npc_name")) == "Mineiro Duro")
				_check("portal das minas volta para a vila",
					mines.get_node("PortalBack").get("target_scene") == "res://scenes/main.tscn")
				_check("portal das minas surge em 1650 na vila",
					mines.get_node("PortalBack").get("spawn_position") == Vector2(1650, 656))
				_check("portal das minas leva para a cidade",
					mines.get_node("PortalCity").get("target_scene") == "res://scenes/city.tscn")
				_check("minas tem 6 moedas",
					mines.get_node_or_null("Coin6") != null)
				mines.queue_free()
				var cave_scene: PackedScene = load("res://scenes/cave.tscn")
				var cave = cave_scene.instantiate()
				_check("caverna tem 2 morcegos da caverna",
					cave.get_node_or_null("Bat1") != null
					and str(cave.get_node("Bat1").get("monster_id")) == "morcego_da_caverna")
				_check("caverna tem 2 aranhas", cave.get_node_or_null("Spider1") != null and cave.get_node_or_null("Spider2") != null)
				_check("caverna tem 2 esqueletos guerreiros",
					cave.get_node_or_null("Skeleton1") != null
					and str(cave.get_node("Skeleton1").get("monster_id")) == "esqueleto_guerreiro")
				_check("caverna tem o chefe Guardiao",
					cave.get_node_or_null("CaveBoss") != null)
				_check("caverna tem o no da dungeon",
					cave.get_node_or_null("Dungeon") != null
					and str(cave.get_node("Dungeon").get("dungeon_id")) == "caverna_profunda")
				_check("portal da caverna volta para a floresta",
					cave.get_node("PortalBack").get("target_scene") == "res://scenes/forest.tscn")
				cave.queue_free()
				var city_scene: PackedScene = load("res://scenes/city.tscn")
				var city = city_scene.instantiate()
				_check("cidade tem a guarda Lena",
					city.get_node_or_null("Guard") != null
					and str(city.get_node("Guard").get("npc_name")) == "Guarda Lena")
				_check("cidade tem a cidada Mira",
					city.get_node_or_null("Citizen") != null
					and str(city.get_node("Citizen").get("npc_name")) == "Cidadã Mira")
				_check("cidade tem a comerciante Yara",
					city.get_node_or_null("MerchantCity") != null
					and str(city.get_node("MerchantCity").get("npc_name")) == "Comerciante Yara")
				_check("portal da cidade volta para as minas",
					city.get_node("PortalBack").get("target_scene") == "res://scenes/mines.tscn")
				_check("cidade nao tem monstros",
					city.get_node_or_null("Bat1") == null
					and city.get_node_or_null("Skeleton1") == null
					and city.get_node_or_null("CaveBoss") == null)
				city.queue_free()
				_phase = 9
		9:
			if _frame >= 32:
				# Dungeon: estado inicial, chefe errado não conclui, chefe
				# certo conclui e emite o sinal.
				var dungeon_script = load("res://scripts/systems/dungeon.gd")
				var dungeon = dungeon_script.new()
				dungeon.name = "TestDungeon"
				var dungeon_label := Label.new()
				dungeon_label.name = "DungeonLabel"
				dungeon.add_child(dungeon_label)
				root.add_child(dungeon)
				_frame = 32
				_phase = 10
		10:
			if _frame >= 35:
				var dungeon = root.get_node("TestDungeon")
				_check("dungeon comeca nao concluida",
					dungeon.get("cleared") == false)
				_check("dungeon comeca sem entrada registrada",
					dungeon.get("entered") == false)
				dungeon.call("enter")
				_check("enter marca a dungeon como entrada",
					dungeon.get("entered") == true)
				var game = root.get_node("Game")
				game.boss_defeated.emit("rei_lobo")
				_check("chefe errado nao conclui a dungeon",
					dungeon.get("cleared") == false)
				game.boss_defeated.emit("guardiao_da_caverna")
				_check("guardiao derrotado conclui a dungeon",
					dungeon.get("cleared") == true)
				_check("rotulo da dungeon mostra conclusao",
					str(dungeon.get_node("DungeonLabel").get("text")).begins_with("Dungeon concluída"))
				dungeon.queue_free()
				_finish()
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes da etapa 4 passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)
