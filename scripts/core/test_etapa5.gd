extends SceneTree
## Teste da Etapa 5 (áudio procedural, conquistas, aprimoramento de
## equipamentos e novas receitas/itens). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_etapa5.gd
## Imprime PASS/FAIL e sai com código 0 (tudo ok) ou 1 (falha).
## Não carrega cenas: testa os sistemas novos isolados e a validação
## dos JSONs. As suítes anteriores continuam sendo a regressão.

var _frame := 0
var _phase := 0
var _failures := 0
var _started := false
var _audio: AudioManager
var _ach: Achievements
var _enh: Enhancement
var _stats: PlayerStats
var _inventory: Inventory
var _equipment: Equipment


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	pass


func _start() -> void:
	_audio = AudioManager.new()
	root.add_child(_audio)
	_ach = Achievements.new()
	root.add_child(_ach)
	_enh = Enhancement.new()
	_stats = PlayerStats.new()
	_stats.apply_class("espadachim", DataLoader.classes())
	_stats.gold = 1000
	_inventory = Inventory.new()
	_equipment = Equipment.new()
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
				_check("achievements.json valido",
					Achievements.validate_data(Achievements.load_data()))
				_check("items.json valido com novos itens",
					DataLoader.validate_items(DataLoader.items())
					and DataLoader.items()["itens"].has("espada_do_lobo")
					and DataLoader.items()["itens"].has("amuleto_do_rei_lobo")
					and DataLoader.items()["itens"].has("pedra_de_forja")
					and DataLoader.items()["loja"].has("pedra_de_forja"))
				_check("recipes.json valido com novas receitas",
					DataLoader.validate_recipes(DataLoader.recipes())
					and DataLoader.recipes()["receitas"].has("r_espada_lobo")
					and DataLoader.recipes()["receitas"].has("r_pedra_forja")
					and DataLoader.recipes()["receitas"].has("r_lamina_sombria"))
				_phase = 1
		1:
			if _frame >= 8:
				# Áudio: efeitos conhecidos, música por região, volume e mudo.
				_check("audio tem 5 efeitos conhecidos",
					AudioManager.SFX_IDS.size() == 5)
				var ok_sfx := true
				for sfx_id in AudioManager.SFX_IDS:
					if not _audio.play_sfx(sfx_id):
						ok_sfx = false
				_check("audio toca os 5 efeitos", ok_sfx)
				_check("audio rejeita efeito desconhecido",
					not _audio.play_sfx("inexistente"))
				_check("audio musica da vila comeca",
					_audio.set_music("vila") and _audio.current_music() == "vila")
				_check("audio musica da floresta troca a regiao",
					_audio.set_music("floresta") and _audio.current_music() == "floresta")
				_check("audio rejeita regiao desconhecida",
					not _audio.set_music("caverna"))
				_audio.stop_music()
				_check("audio parar musica zera a regiao",
					_audio.current_music() == "")
				_audio.set_volume(0.5)
				_check("audio volume 0.5 aplicado",
					is_equal_approx(_audio.volume, 0.5))
				_audio.set_muted(true)
				_check("audio mudo ligado", _audio.muted)
				_audio.set_muted(false)
				_check("audio mudo desligado", not _audio.muted)
				_phase = 2
		2:
			if _frame >= 11:
				# Conquistas: matar 10, moedas 50, chefe, nível 5, missões,
				# aprimorar e ouro 500. Recompensas e persistência.
				for i in 9:
					_ach.on_enemy_killed("slime_verde")
				_check("conquista nao desbloqueia com 9 mortes",
					not _ach.is_unlocked("a_cacador"))
				_ach.on_enemy_killed("slime_verde")
				_check("conquista cacador desbloqueia com 10 mortes",
					_ach.is_unlocked("a_cacador"))
				_check("conquista cacador tem recompensa",
					_ach.reward_for("a_cacador").get("xp", 0) == 30)
				_ach.on_coin_collected(49)
				_check("conquista colecionador nao desbloqueia com 49",
					not _ach.is_unlocked("a_colecionador"))
				_ach.on_coin_collected(50)
				_check("conquista colecionador desbloqueia com 50 moedas",
					_ach.is_unlocked("a_colecionador"))
				_ach.on_boss_defeated("rei_lobo")
				_check("conquista rei lobo desbloqueia com o chefe",
					_ach.is_unlocked("a_rei_lobo"))
				_check("tres conquistas pendentes de aviso",
					_ach.drain_newly_unlocked().size() == 3)
				_ach.on_boss_defeated("slime_verde")
				_check("chefe errado nao desbloqueia nada",
					_ach.drain_newly_unlocked().is_empty())
				_ach.on_level_changed(4)
				_check("conquista nivel 5 nao desbloqueia no nv 4",
					not _ach.is_unlocked("a_nivel_5"))
				_ach.on_level_changed(5)
				_check("conquista nivel 5 desbloqueia no nv 5",
					_ach.is_unlocked("a_nivel_5"))
				_ach.on_quest_completed(2)
				_check("conquista missoes nao desbloqueia com 2",
					not _ach.is_unlocked("a_mestre_missoes"))
				_ach.on_quest_completed(3)
				_check("conquista missoes desbloqueia com 3 concluidas",
					_ach.is_unlocked("a_mestre_missoes"))
				_ach.on_gold_changed(499)
				_check("conquista rico nao desbloqueia com 499 de ouro",
					not _ach.is_unlocked("a_rico"))
				_ach.on_gold_changed(500)
				_check("conquista rico desbloqueia com 500 de ouro",
					_ach.is_unlocked("a_rico"))
				_ach.on_enhanced()
				_check("conquista aprimorador desbloqueia ao aprimorar",
					_ach.is_unlocked("a_aprimorador"))
				_check("quatro conquistas pendentes desde o ultimo aviso",
					_ach.drain_newly_unlocked().size() == 4)
				_ach.on_enemy_killed("slime_verde")
				_ach.on_gold_changed(600)
				_check("conquista ja desbloqueada nao dispara de novo",
					_ach.drain_newly_unlocked().is_empty())
				var saved := _ach.to_dict()
				var loaded := Achievements.from_dict(saved)
				# 11 mortes: 10 para desbloquear + 1 no teste de
				# "não dispara de novo" acima.
				_check("save/load de conquistas preserva desbloqueios",
					loaded.is_unlocked("a_cacador")
					and loaded.is_unlocked("a_rei_lobo")
					and int(loaded.counters.get("mortes", 0)) == 11,
					"mortes=%s" % str(loaded.counters.get("mortes", "?")))
				_phase = 3
		3:
			if _frame >= 14:
				# Aprimoramento: custo, consumo, bônus, nível máximo.
				var items := DataLoader.items()
				_inventory.add_item("espada_ferro", 1)
				_inventory.add_item("pedra_de_forja", 10)
				var custo: Dictionary = _enh.cost_for("espada_ferro", items)
				_check("custo do nivel 1: 24 de ouro e 1 pedra",
					int(custo.get("ouro", 0)) == 24
					and int((custo.get("materiais", {}) as Dictionary).get("pedra_de_forja", 0)) == 1,
					"ouro=%s" % str(custo.get("ouro", "?")))
				_check("pode aprimorar com ouro e materiais",
					_enh.can_enhance("espada_ferro", _inventory, _stats.gold, items))
				_check("aprimorar consome ouro e materiais e sobe o nivel",
					_enh.enhance("espada_ferro", _inventory, _stats, items)
					and _enh.level("espada_ferro") == 1
					and _stats.gold == 976
					and _inventory.count("pedra_de_forja") == 9)
				var bonus: Dictionary = _enh.bonus_for("espada_ferro", items)
				_check("bonus do nivel 1: +1 FOR",
					int(bonus.get("FOR", 0)) == 1, "bonus=%s" % str(bonus))
				_stats.gold = 10000
				_inventory.add_item("pedra_de_forja", 50)
				for i in 4:
					_enh.enhance("espada_ferro", _inventory, _stats, items)
				_check("aprimoramento chega ao nivel 5",
					_enh.level("espada_ferro") == 5)
				_check("nivel maximo nao aprimora mais",
					not _enh.enhance("espada_ferro", _inventory, _stats, items)
					and _enh.cost_for("espada_ferro", items).is_empty())
				_check("bonus do nivel 5: +5 FOR",
					int(_enh.bonus_for("espada_ferro", items).get("FOR", 0)) == 5)
				_equipment.equip("espada_ferro", _inventory, items)
				var eq_bonus: Dictionary = _enh.bonus_for_equipment(_equipment, items)
				_check("bonus do equipamento equipado soma no total",
					int(eq_bonus.get("FOR", 0)) == 5, "bonus=%s" % str(eq_bonus))
				_check("item sem bonus nao ganha aprimoramento",
					_enh.bonus_for("pocao_vida", items).is_empty())
				_check("item inexistente nao tem custo",
					_enh.cost_for("inexistente", items).is_empty())
				_check("sem ouro nao aprimora",
					not _enh.can_enhance("espada_ferro", _inventory, 0, items))
				var saved_e := _enh.to_dict()
				var loaded_e := Enhancement.from_dict(saved_e)
				_check("save/load de aprimoramento preserva niveis",
					loaded_e.level("espada_ferro") == 5)
				_phase = 4
		4:
			if _frame >= 17:
				# Novas receitas funcionam com o crafting existente.
				_inventory.add_item("presa_de_lobo", 4)
				_inventory.add_item("madeira_antiga", 2)
				_inventory.add_item("pedra_de_forja", 1)
				_check("nova receita espada do lobo pode ser feita",
					Crafting.can_craft("r_espada_lobo", _inventory, DataLoader.recipes()))
				var result := Crafting.craft("r_espada_lobo", _inventory, DataLoader.recipes())
				_check("crafting da espada do lobo devolve o item",
					result == "espada_do_lobo", "resultado=%s" % result)
				_check("crafting consumiu os materiais",
					_inventory.count("presa_de_lobo") == 0
					and _inventory.count("espada_do_lobo") == 1)
				_inventory.add_item("madeira_antiga", 2)
				_inventory.add_item("gosma_de_slime", 2)
				_check("receita pedra de forja pode ser feita",
					Crafting.can_craft("r_pedra_forja", _inventory, DataLoader.recipes()))
				Crafting.craft("r_pedra_forja", _inventory, DataLoader.recipes())
				_check("receita pedra de forja cria 2 pedras",
					_inventory.count("pedra_de_forja") >= 2)
				_check("receita inexistente nao pode ser feita",
					not Crafting.can_craft("r_inexistente", _inventory, DataLoader.recipes()))
				_finish()
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes da etapa 5 passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)
