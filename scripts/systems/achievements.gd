class_name Achievements
extends Node
## Conquistas (Etapa 5): desbloqueio por eventos do jogo, com notificação
## (sinal `unlocked`) e recompensa em XP/ouro. Dados em
## data/achievements.json. O Main conecta o sinal e mostra o aviso na tela;
## as recompensas são aplicadas por quem chama `reward_for(id)`.
## Sem nós de cena obrigatórios: pode ser testado sem abrir o jogo.

signal unlocked(achievement_id: String)

var unlocked_ids: Array[String] = []
var counters := {"mortes": 0, "moedas": 0, "missoes": 0}

## Desbloqueios desde a última chamada de `drain_newly_unlocked()`.
var _pending: Array[String] = []


func on_enemy_killed(_monster_id: String) -> void:
	counters["mortes"] = int(counters.get("mortes", 0)) + 1
	_check_type("matar", int(counters["mortes"]))


func on_coin_collected(total: int) -> void:
	counters["moedas"] = total
	_check_type("moedas", total)


func on_boss_defeated(boss_id: String) -> void:
	var data := load_data()
	var list: Dictionary = data.get("conquistas", {})
	for ach_id in list:
		var ach: Dictionary = list[ach_id]
		if str(ach.get("tipo", "")) == "chefe" and str(ach.get("alvo", boss_id)) == boss_id:
			_unlock(ach_id)


func on_level_changed(level: int) -> void:
	_check_type("nivel", level)


func on_quest_completed(done_count: int) -> void:
	counters["missoes"] = done_count
	_check_type("missoes", done_count)


func on_enhanced() -> void:
	_check_type("aprimorar", 1)


func on_gold_changed(gold: int) -> void:
	_check_type("ouro", gold)


func is_unlocked(achievement_id: String) -> bool:
	return unlocked_ids.has(achievement_id)


## Recompensa da conquista (XP e ouro), ou {} se não existir.
func reward_for(achievement_id: String) -> Dictionary:
	var data := load_data()
	var ach: Dictionary = data.get("conquistas", {}).get(achievement_id, {})
	return ach.get("recompensa", {})


## Desbloqueios novos desde a última leitura (o Main usa para o aviso).
func drain_newly_unlocked() -> Array[String]:
	var result := _pending.duplicate()
	_pending.clear()
	return result


func _check_type(type: String, value: int) -> void:
	var data := load_data()
	var list: Dictionary = data.get("conquistas", {})
	for ach_id in list:
		var ach: Dictionary = list[ach_id]
		if str(ach.get("tipo", "")) != type:
			continue
		if int(ach.get("quantidade", 1)) <= value:
			_unlock(ach_id)


func _unlock(achievement_id: String) -> void:
	if unlocked_ids.has(achievement_id):
		return
	unlocked_ids.append(achievement_id)
	_pending.append(achievement_id)
	unlocked.emit(achievement_id)


static func load_data() -> Dictionary:
	return DataLoader.load_json("res://data/achievements.json")


static func validate_data(data: Dictionary) -> bool:
	if not data.has("conquistas"):
		return false
	var list: Dictionary = data["conquistas"]
	for key in ["a_cacador", "a_colecionador", "a_rei_lobo", "a_nivel_5",
			"a_mestre_missoes", "a_aprimorador", "a_rico"]:
		if not list.has(key):
			return false
		var ach: Dictionary = list[key]
		for field in ["nome", "descricao", "tipo", "recompensa"]:
			if not ach.has(field):
				return false
		if str(ach.get("tipo", "")) in ["matar", "moedas", "nivel", "missoes", "ouro"]:
			if not ach.has("quantidade"):
				return false
	return true


func to_dict() -> Dictionary:
	return {"unlocked": unlocked_ids.duplicate(), "counters": counters.duplicate()}


static func from_dict(data: Dictionary) -> Achievements:
	var a := Achievements.new()
	var saved: Array = data.get("unlocked", [])
	a.unlocked_ids = []
	for ach_id in saved:
		a.unlocked_ids.append(str(ach_id))
	var saved_counters: Dictionary = data.get("counters", {})
	a.counters = {"mortes": 0, "moedas": 0, "missoes": 0}
	for key in saved_counters:
		a.counters[str(key)] = int(saved_counters[key])
	return a
