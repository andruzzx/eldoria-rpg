class_name PlayerStats
extends Resource
## Dados de progressão do personagem (Etapa 3: pontos de atributo e de
## habilidade, árvore de habilidades, bônus de equipamentos e passivas).
## Os números-base vivem em data/attributes.json; as fórmulas aqui espelham
## o JSON. Atributos efetivos = base + bônus de equipamento + bônus de
## habilidades passivas. Os bônus de equipamento são aplicados pelo Main
## (Equipment.bonus) e os de passivas são recalculados das habilidades
## desbloqueadas (recalc_passives).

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
const STAT_KEYS := ["FOR", "AGI", "VIT", "INT", "DES", "SOR"]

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
@export var unlocked_skills: Array[String] = []
@export var active_skill_id := ""
@export var equipment_bonus := {}
@export var passive_effects := {}
## Evolução de classe (Etapa 4): "" enquanto não evoluiu; depois, o id
## da classe avançada (ex.: "cavaleiro"). Os bônus da evolução vivem em
## evolution_bonus: {"atributos": {...}, "hp_pct": x, "mp_pct": y,
## "attack_pct": x, "crit": x}.
@export var evolution_id := ""
@export var evolution_bonus := {}


## Atributo efetivo: base + equipamento + passivas + evolução.
func effective_attr(key: String) -> int:
	var value := int(attributes.get(key, 0))
	value += int(equipment_bonus.get(key, 0))
	var attr_bonus: Dictionary = passive_effects.get("atributos", {})
	value += int(attr_bonus.get(key, 0))
	var evo_attrs: Dictionary = evolution_bonus.get("atributos", {})
	value += int(evo_attrs.get(key, 0))
	return value


func hp_max() -> int:
	var base := BASE_HP + effective_attr("VIT") * HP_PER_VIT + (level - 1) * HP_PER_LEVEL
	return int(base * (1.0 + float(passive_effects.get("hp_pct", 0.0)) + float(evolution_bonus.get("hp_pct", 0.0))))


func mp_max() -> int:
	var base := BASE_MP + effective_attr("INT") * MP_PER_INT + (level - 1) * MP_PER_LEVEL
	return int(base * (1.0 + float(passive_effects.get("mp_pct", 0.0)) + float(evolution_bonus.get("mp_pct", 0.0))))


func xp_needed(next_level: int = -1) -> int:
	var lv := level if next_level < 0 else next_level
	return int(XP_BASE * pow(lv, XP_GROWTH))


func attack_power() -> int:
	var base := effective_attr("FOR") * 2 + level
	return int(base * (1.0 + float(passive_effects.get("attack_pct", 0.0)) + float(evolution_bonus.get("attack_pct", 0.0))))


func magic_power() -> int:
	return effective_attr("INT") * 2 + level


func crit_chance() -> float:
	return 5.0 + float(effective_attr("SOR")) * 0.5 + float(effective_attr("DES")) * 0.2 + float(passive_effects.get("crit", 0.0)) + float(evolution_bonus.get("crit", 0.0))


## Aplica uma classe ao personagem: atributos-base do data/classes.json,
## vida e mana cheias, habilidade inicial desbloqueada e ativa.
## Usado na criação de personagem (tela de título).
func apply_class(class_id: String, classes_data: Dictionary) -> void:
	var classes: Dictionary = classes_data.get("classes", {})
	if not classes.has(class_id):
		push_error("PlayerStats: classe desconhecida: %s" % class_id)
		return
	self.class_id = class_id
	var base: Dictionary = classes[class_id].get("atributos_base", {})
	for key in STAT_KEYS:
		if base.has(key):
			attributes[key] = int(base[key])
	active_skill_id = Combat.skill_for_class(class_id)
	unlocked_skills = [active_skill_id]
	recalc_passives(DataLoader.skill_tree())
	hp = hp_max()
	mp = mp_max()


## Gasta 1 ponto de atributo em FOR/AGI/VIT/INT/DES/SOR. Sem pontos ou
## atributo inválido, retorna false. A vida/mana atuais não mudam.
func allocate_stat(attr: String) -> bool:
	if stat_points <= 0:
		return false
	if not STAT_KEYS.has(attr):
		return false
	attributes[attr] = int(attributes[attr]) + 1
	stat_points -= 1
	hp = mini(hp, hp_max())
	mp = mini(mp, mp_max())
	return true


## Desbloqueia uma habilidade da árvore (data/skill_tree.json).
## Exige: habilidade da classe, nível mínimo, pré-requisitos desbloqueados
## e 1 ponto de habilidade. Habilidade ativa desbloqueada vira a ativa.
func unlock_skill(skill_id: String, tree_data: Dictionary) -> bool:
	var skills: Dictionary = tree_data.get("skills", {})
	if not skills.has(skill_id):
		return false
	var skill: Dictionary = skills[skill_id]
	# Habilidades da classe base ou da classe evoluída.
	if str(skill.get("classe", "")) != class_id and str(skill.get("classe", "")) != evolution_id:
		return false
	if unlocked_skills.has(skill_id):
		return false
	if level < int(skill.get("nivel_min", 1)):
		return false
	for req in skill.get("prerequisitos", []):
		if not unlocked_skills.has(str(req)):
			return false
	if skill_points < int(skill.get("custo_pontos", 1)):
		return false
	skill_points -= int(skill.get("custo_pontos", 1))
	unlocked_skills.append(skill_id)
	recalc_passives(tree_data)
	if str(skill.get("tipo", "")).begins_with("ativa"):
		active_skill_id = skill_id
	return true


## Reconstrói os efeitos passivos a partir das habilidades desbloqueadas.
func recalc_passives(tree_data: Dictionary) -> void:
	passive_effects = {}
	var skills: Dictionary = tree_data.get("skills", {})
	for skill_id in unlocked_skills:
		if not skills.has(skill_id):
			continue
		var skill: Dictionary = skills[skill_id]
		if str(skill.get("tipo", "")) != "passiva":
			continue
		var effect: Dictionary = skill.get("efeito", {})
		for key in effect:
			if key == "atributos":
				var attrs: Dictionary = passive_effects.get("atributos", {})
				var bonus: Dictionary = effect["atributos"]
				for attr in bonus:
					attrs[attr] = int(attrs.get(attr, 0)) + int(bonus[attr])
				passive_effects["atributos"] = attrs
			elif key in ["hp_pct", "mp_pct", "attack_pct", "crit"]:
				passive_effects[key] = float(passive_effects.get(key, 0.0)) + float(effect[key])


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


## Evolui a classe (Etapa 4): exige nível 10, classe base certa e
## nenhuma evolução anterior. Aplica os bônus de atributos e de
## percentuais da evolução, registra evolution_id, desbloqueia de graça
## a habilidade assinatura (que vira a ativa quando for ativa) e enche
## vida/mana. Retorna false quando a evolução não é permitida.
func evolve_to(evo_id: String, classes_data: Dictionary, tree_data: Dictionary) -> bool:
	if not Evolution.can_evolve(level, class_id, evolution_id, evo_id, classes_data):
		return false
	var evo := Evolution.evolution_data(evo_id, classes_data)
	evolution_id = evo_id
	var bonus_attrs: Dictionary = evo.get("bonus_atributos", {})
	for key in bonus_attrs:
		if STAT_KEYS.has(key):
			attributes[key] = int(attributes.get(key, 0)) + int(bonus_attrs[key])
	evolution_bonus = (evo.get("bonus", {}) as Dictionary).duplicate()
	var signature := Evolution.signature_skill(evo_id, classes_data)
	if signature != "":
		var skills: Dictionary = tree_data.get("skills", {})
		if skills.has(signature) and not unlocked_skills.has(signature):
			unlocked_skills.append(signature)
			var skill: Dictionary = skills[signature]
			if str(skill.get("tipo", "")).begins_with("ativa"):
				active_skill_id = signature
	recalc_passives(tree_data)
	hp = hp_max()
	mp = mp_max()
	return true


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
		"unlocked_skills": unlocked_skills.duplicate(),
		"active_skill_id": active_skill_id,
		"evolution_id": evolution_id,
		"evolution_bonus": evolution_bonus.duplicate(),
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
	for key in STAT_KEYS:
		if attrs.has(key):
			stats.attributes[key] = int(attrs[key])
	stats.hp = int(data.get("hp", stats.hp_max()))
	stats.mp = int(data.get("mp", stats.mp_max()))
	stats.gold = int(data.get("gold", 0))
	var unlocked: Array[String] = []
	for s in data.get("unlocked_skills", []):
		unlocked.append(str(s))
	stats.unlocked_skills = unlocked
	stats.active_skill_id = str(data.get("active_skill_id", ""))
	if stats.active_skill_id == "":
		stats.active_skill_id = Combat.skill_for_class(stats.class_id)
	if stats.unlocked_skills.is_empty():
		stats.unlocked_skills = [stats.active_skill_id]
	stats.evolution_id = str(data.get("evolution_id", ""))
	var evo_bonus: Dictionary = data.get("evolution_bonus", {})
	stats.evolution_bonus = evo_bonus.duplicate()
	stats.recalc_passives(DataLoader.skill_tree())
	return stats
