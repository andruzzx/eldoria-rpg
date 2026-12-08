class_name PlayerStats
extends Resource
## Dados de progressão do personagem (Etapa 1: estrutura + fórmulas).
## Os números-base vivem em data/attributes.json; as fórmulas aqui espelham o JSON.
## Na Etapa 2, este Resource passa a ser salvo/carregado pelo SaveManager
## e exibido na interface (barras de vida/mana, nível, experiência).

const BASE_HP := 50
const HP_PER_VIT := 10
const HP_PER_LEVEL := 5
const BASE_MP := 20
const MP_PER_INT := 8
const MP_PER_LEVEL := 2
const XP_BASE := 100
const XP_GROWTH := 1.5
const STAT_POINTS_PER_LEVEL := 5
const SKILL_POINTS_PER_LEVEL := 1

@export var char_name := "Herói de Aldoria"
@export var class_id := "espadachim"
@export var level := 1
@export var class_level := 1
@export var xp := 0
@export var stat_points := 0
@export var skill_points := 0
@export var attributes := {"FOR": 5, "AGI": 5, "VIT": 5, "INT": 5, "DES": 5, "SOR": 5}
@export var hp := 100
@export var mp := 60
@export var gold := 0


func hp_max() -> int:
	return BASE_HP + int(attributes["VIT"]) * HP_PER_VIT + (level - 1) * HP_PER_LEVEL


func mp_max() -> int:
	return BASE_MP + int(attributes["INT"]) * MP_PER_INT + (level - 1) * MP_PER_LEVEL


func xp_needed(next_level: int = -1) -> int:
	var lv := level if next_level < 0 else next_level
	return int(XP_BASE * pow(lv, XP_GROWTH))


func attack_power() -> int:
	return int(attributes["FOR"]) * 2 + level


func magic_power() -> int:
	return int(attributes["INT"]) * 2 + level


func crit_chance() -> float:
	return 5.0 + float(attributes["SOR"]) * 0.5 + float(attributes["DES"]) * 0.2


## Aplica uma classe ao personagem: atributos-base do data/classes.json,
## vida e mana cheias. Usado na criação de personagem (tela de título).
func apply_class(class_id: String, classes_data: Dictionary) -> void:
	var classes: Dictionary = classes_data.get("classes", {})
	if not classes.has(class_id):
		push_error("PlayerStats: classe desconhecida: %s" % class_id)
		return
	self.class_id = class_id
	var base: Dictionary = classes[class_id].get("atributos_base", {})
	for key in ["FOR", "AGI", "VIT", "INT", "DES", "SOR"]:
		if base.has(key):
			attributes[key] = int(base[key])
	hp = hp_max()
	mp = mp_max()


func gain_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		class_level += 1
		stat_points += STAT_POINTS_PER_LEVEL
		skill_points += SKILL_POINTS_PER_LEVEL
		hp = hp_max()
		mp = mp_max()


func to_dict() -> Dictionary:
	return {
		"save_version": Game.SAVE_VERSION,
		"name": char_name,
		"class_id": class_id,
		"level": level,
		"class_level": class_level,
		"xp": xp,
		"stat_points": stat_points,
		"skill_points": skill_points,
		"attributes": attributes.duplicate(),
		"hp": hp,
		"mp": mp,
		"gold": gold,
	}


static func from_dict(data: Dictionary) -> PlayerStats:
	var stats := PlayerStats.new()
	stats.char_name = str(data.get("name", "Herói de Aldoria"))
	stats.class_id = str(data.get("class_id", "espadachim"))
	stats.level = int(data.get("level", 1))
	stats.class_level = int(data.get("class_level", 1))
	stats.xp = int(data.get("xp", 0))
	stats.stat_points = int(data.get("stat_points", 0))
	stats.skill_points = int(data.get("skill_points", 0))
	var attrs: Dictionary = data.get("attributes", {})
	for key in ["FOR", "AGI", "VIT", "INT", "DES", "SOR"]:
		if attrs.has(key):
			stats.attributes[key] = int(attrs[key])
	stats.hp = int(data.get("hp", stats.hp_max()))
	stats.mp = int(data.get("mp", stats.mp_max()))
	stats.gold = int(data.get("gold", 0))
	return stats
