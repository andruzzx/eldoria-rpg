extends SceneTree
## Teste de fundação (Etapa 1). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_foundation.gd
## Imprime PASS/FAIL por verificação e sai com código 0 (tudo ok) ou 1 (falha).
## Não é um teste do jogo rodando: valida fórmulas, dados JSON, save/load
## e geração de sprites. O teste da cena (andar/pular/coletar) é feito
## rodando a cena principal com --quit-after (ver docs/CHANGELOG.md).

var _failures := 0


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	# 1. Fórmulas de progressão (PlayerStats).
	var stats := PlayerStats.new()
	_check("hp_max nivel 1 (VIT 5) = 100", stats.hp_max() == 100, str(stats.hp_max()))
	_check("mp_max nivel 1 (INT 5) = 60", stats.mp_max() == 60, str(stats.mp_max()))
	_check("xp_needed(1) = 100", stats.xp_needed(1) == 100, str(stats.xp_needed(1)))
	_check("xp_needed(2) = 282", stats.xp_needed(2) == 282, str(stats.xp_needed(2)))
	_check("attack_power = FOR*2 + nivel = 11", stats.attack_power() == 11, str(stats.attack_power()))
	_check("crit_chance = 5 + 2.5 + 1 = 8.5", is_equal_approx(stats.crit_chance(), 8.5), str(stats.crit_chance()))

	# 2. Ganho de XP e subida de nível.
	stats.gain_xp(100)
	_check("subiu para nivel 2 com 100 XP", stats.level == 2 and stats.xp == 0)
	_check("ganhou 5 pontos de atributo", stats.stat_points == 5)
	_check("ganhou 1 ponto de habilidade", stats.skill_points == 1)
	stats.gain_xp(1000)
	_check("subiu vários níveis com 1000 XP", stats.level >= 4, "nivel=%d" % stats.level)

	# 3. Dados JSON.
	var attrs := DataLoader.attributes()
	_check("attributes.json válido", DataLoader.validate_attributes(attrs))
	_check("attributes.json tem 6 atributos", attrs.get("atributos", {}).size() == 6)
	var classes := DataLoader.classes()
	_check("classes.json válido", DataLoader.validate_classes(classes))
	_check("classes.json tem 4 classes", classes.get("classes", {}).size() == 4)
	_check("espadachim evolui para Cavaleiro/Templário",
		classes["classes"]["espadachim"]["evolucoes_futuras"].has("Cavaleiro"))

	# 4. Save/load (ida e volta).
	var stats2 := PlayerStats.new()
	stats2.char_name = "Teste"
	stats2.level = 3
	stats2.xp = 50
	stats2.attributes["FOR"] = 9
	stats2.gold = 123
	var err := SaveManager.save_game(stats2)
	_check("save_game retornou OK", err == OK, str(err))
	_check("arquivo de save existe", SaveManager.has_save())
	var loaded := SaveManager.load_game()
	_check("load_game devolveu PlayerStats", loaded != null)
	if loaded != null:
		_check("save/load preserva nível", loaded.level == 3)
		_check("save/load preserva XP", loaded.xp == 50)
		_check("save/load preserva FOR", int(loaded.attributes["FOR"]) == 9)
		_check("save/load preserva ouro", loaded.gold == 123)
	SaveManager.delete_save()
	_check("delete_save remove o arquivo", not SaveManager.has_save())

	# 5. Sprites procedurais.
	var frames := SpriteFactory.knight_frames()
	_check("cavaleiro tem animação idle", frames.has_animation("idle"))
	_check("cavaleiro tem animação run", frames.has_animation("run"))
	_check("cavaleiro tem animação jump", frames.has_animation("jump"))
	_check("run tem 2 quadros", frames.get_frame_count("run") == 2)
	_check("slime tem textura", SpriteFactory.slime_texture() != null)
	_check("aldeão tem textura", SpriteFactory.villager_texture() != null)
	_check("moeda tem textura", SpriteFactory.coin_texture() != null)

	# 6. Ações de entrada configuradas.
	_check("ação move_left existe", InputMap.has_action("move_left"))
	_check("ação move_right existe", InputMap.has_action("move_right"))
	_check("ação jump existe", InputMap.has_action("jump"))
	_check("ação interact existe", InputMap.has_action("interact"))

	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)
