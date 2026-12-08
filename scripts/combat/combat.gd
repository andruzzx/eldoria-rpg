class_name Combat
extends RefCounted
## Regras puras de combate (sem nós de cena): dano, crítico, consulta de
## inimigos no espaço físico e dados de habilidades.
## Lógica separada da apresentação permite testar sem cena e, no futuro,
## rodar a mesma regra no servidor autoritativo.

## Dano final: base, ou base x2 quando é crítico.
## Sem variância aleatória: o acaso do combate é só o crítico.
static func roll_damage(base: int, crit_chance: float, rng: RandomNumberGenerator, force_crit := false) -> Dictionary:
	var is_crit := force_crit or (rng != null and rng.randf() * 100.0 < crit_chance)
	return {"damage": base * 2 if is_crit else base, "is_crit": is_crit}


## Poder mágico: INT*2 + nível.
static func magic_power(stats: PlayerStats) -> int:
	return int(stats.attributes["INT"]) * 2 + stats.level


## Habilidade ativa de cada classe (ver data/skills.json). Evoluções
## (Etapa 4) usam a habilidade assinatura da classe avançada.
static func skill_for_class(class_id: String) -> String:
	var map := {
		"espadachim": "golpe_poderoso",
		"mago": "bola_de_fogo",
		"arqueiro": "flecha_dupla",
		"gatuno": "golpe_furtivo",
		"cavaleiro": "carga_do_cavaleiro",
		"templario": "julgamento_sagrado",
		"mago_arcano": "chuva_arcana",
		"cacador": "flecha_perfurante",
		"assassino": "lamina_fantasma",
	}
	return str(map.get(class_id, "golpe_poderoso"))


## Dano da habilidade a partir do tipo e dos atributos do personagem.
## Tipos da Etapa 2 ("projetil", "projetil_duplo", "corpo_a_corpo") e da
## Etapa 3 ("ativa_projetil", "ativa_projetil_duplo", "ativa_corpo_a_corpo").
## "projetil": poder mágico (mago e mago_arcano) ou poder de ataque
## (arqueiro e caçador) x mult. O projétil duplo dispara 2 vezes esse dano.
static func skill_damage(stats: PlayerStats, skill: Dictionary) -> int:
	var mult := float(skill.get("multiplicador", 1.0))
	match str(skill.get("tipo", "corpo_a_corpo")):
		"projetil", "ativa_projetil":
			if str(skill.get("classe", "")) in ["mago", "mago_arcano"]:
				return int(magic_power(stats) * mult)
			return int(stats.attack_power() * mult)
		"projetil_duplo", "ativa_projetil_duplo":
			return int(stats.attack_power() * mult)
		_:
			return int(stats.attack_power() * mult)


## Inimigos (grupo "enemy") dentro de um retângulo à frente de uma posição.
## Usa consulta direta ao espaço físico: funciona em jogo e nos testes.
static func query_enemies(space_state: PhysicsDirectSpaceState2D, center: Vector2, size: Vector2, mask: int = 1) -> Array:
	var shape := RectangleShape2D.new()
	shape.size = size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, center)
	query.collision_mask = mask
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var results := space_state.intersect_shape(query)
	var enemies: Array = []
	for result in results:
		var body = result.get("collider")
		if body != null and (body as Node).is_in_group("enemy"):
			enemies.append(body)
	return enemies
