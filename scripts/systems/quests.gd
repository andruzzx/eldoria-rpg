class_name Quests
extends RefCounted
## Missões (Etapa 3): estados disponível → ativa → pronta → concluída.
## Objetivos: matar monstros, coletar itens ou derrotar um chefe.
## Dados em data/quests.json. Sem nós de cena.

const STATUS_AVAILABLE := "disponivel"
const STATUS_ACTIVE := "ativa"
const STATUS_READY := "pronta"
const STATUS_DONE := "concluida"

var states := {}


func status(quest_id: String) -> String:
	var state: Dictionary = states.get(quest_id, {})
	return str(state.get("status", STATUS_AVAILABLE))


func progress(quest_id: String) -> int:
	var state: Dictionary = states.get(quest_id, {})
	return int(state.get("progresso", 0))


func target(quest_id: String, quests_data: Dictionary) -> int:
	var quest: Dictionary = quests_data.get("missoes", {}).get(quest_id, {})
	var obj: Dictionary = quest.get("objetivo", {})
	return int(obj.get("quantidade", 0))


## Aceita uma missão disponível. Falha se já foi aceita ou concluída.
func accept(quest_id: String, quests_data: Dictionary) -> bool:
	var missoes: Dictionary = quests_data.get("missoes", {})
	if not missoes.has(quest_id):
		return false
	if status(quest_id) != STATUS_AVAILABLE:
		return false
	states[quest_id] = {"status": STATUS_ACTIVE, "progresso": 0}
	_refresh_ready(quest_id, quests_data, null)
	return true


## Conta uma morte de monstro para as missões ativas do tipo "matar".
func on_enemy_killed(monster_id: String, quests_data: Dictionary) -> void:
	for quest_id in states:
		var state: Dictionary = states[quest_id]
		if str(state.get("status", "")) != STATUS_ACTIVE:
			continue
		var quest: Dictionary = quests_data.get("missoes", {}).get(quest_id, {})
		var obj: Dictionary = quest.get("objetivo", {})
		if str(obj.get("tipo", "")) == "matar" and str(obj.get("alvo", "")) == monster_id:
			_add_progress(quest_id, 1, quests_data)


## Conta a derrota de um chefe para as missões do tipo "chefe".
func on_boss_defeated(boss_id: String, quests_data: Dictionary) -> void:
	for quest_id in states:
		var state: Dictionary = states[quest_id]
		if str(state.get("status", "")) != STATUS_ACTIVE:
			continue
		var quest: Dictionary = quests_data.get("missoes", {}).get(quest_id, {})
		var obj: Dictionary = quest.get("objetivo", {})
		if str(obj.get("tipo", "")) == "chefe" and str(obj.get("alvo", "")) == boss_id:
			_add_progress(quest_id, 1, quests_data)


## Atualiza o progresso de coleta a partir do inventário (chamado quando
## o inventário muda: drops, compras, crafting).
func refresh_collect(quests_data: Dictionary, inventory: Inventory) -> void:
	if inventory == null:
		return
	for quest_id in states:
		var state: Dictionary = states[quest_id]
		if str(state.get("status", "")) != STATUS_ACTIVE:
			continue
		var quest: Dictionary = quests_data.get("missoes", {}).get(quest_id, {})
		var obj: Dictionary = quest.get("objetivo", {})
		if str(obj.get("tipo", "")) == "coletar":
			state["progresso"] = mini(inventory.count(str(obj.get("alvo", ""))), target(quest_id, quests_data))
			_refresh_ready(quest_id, quests_data, inventory)


## Missão pronta quando o progresso atingiu a meta.
func can_complete(quest_id: String, quests_data: Dictionary) -> bool:
	return status(quest_id) == STATUS_READY


## Conclui a missão e aplica a recompensa (XP, ouro e itens).
## Para missões de coleta, consome os itens coletados.
func complete(quest_id: String, quests_data: Dictionary, stats: PlayerStats, inventory: Inventory) -> bool:
	if not can_complete(quest_id, quests_data):
		return false
	var quest: Dictionary = quests_data.get("missoes", {}).get(quest_id, {})
	var reward: Dictionary = quest.get("recompensa", {})
	var obj: Dictionary = quest.get("objetivo", {})
	if str(obj.get("tipo", "")) == "coletar":
		inventory.remove_item(str(obj.get("alvo", "")), int(obj.get("quantidade", 0)))
	stats.gain_xp(int(reward.get("xp", 0)))
	stats.gold += int(reward.get("ouro", 0))
	var reward_items: Dictionary = reward.get("itens", {})
	for item_id in reward_items:
		inventory.add_item(str(item_id), int(reward_items[item_id]))
	states[quest_id] = {"status": STATUS_DONE, "progresso": target(quest_id, quests_data)}
	return true


func _add_progress(quest_id: String, amount: int, quests_data: Dictionary) -> void:
	var state: Dictionary = states[quest_id]
	state["progresso"] = mini(int(state.get("progresso", 0)) + amount, target(quest_id, quests_data))
	_refresh_ready(quest_id, quests_data, null)


func _refresh_ready(quest_id: String, quests_data: Dictionary, _inventory: Inventory) -> void:
	var state: Dictionary = states[quest_id]
	if str(state.get("status", "")) != STATUS_ACTIVE:
		return
	if int(state.get("progresso", 0)) >= target(quest_id, quests_data):
		state["status"] = STATUS_READY


func to_dict() -> Dictionary:
	return {"states": states.duplicate(true)}


static func from_dict(data: Dictionary) -> Quests:
	var q := Quests.new()
	var saved: Dictionary = data.get("states", {})
	q.states = saved.duplicate(true)
	return q
