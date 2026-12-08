class_name Bat
extends Enemy
## Morcego das Minas Abandonadas e da Caverna dos Monstros: voa em
## patrulha, sem gravidade, com leve balanço vertical. O monstro exato
## vem do export monster_id (padrão: morcego_da_mina; na caverna, a
## cena usa morcego_da_caverna). Dados em data/enemies.json.


func _ready() -> void:
	_patrol_range = 90.0
	setup_from_data(monster_id, EnemyData.load_data())
	super._ready()
	$Sprite.texture = EnemySprites.bat_texture()


func _physics_process(delta: float) -> void:
	# Voo: sem gravidade, balanço vertical em seno, patrulha horizontal.
	velocity.y = sin(Time.get_ticks_msec() / 300.0 + position.x * 0.05) * 12.0
	velocity.x = speed * _direction
	if position.x > _origin_x + _patrol_range:
		_direction = -1
	elif position.x < _origin_x - _patrol_range:
		_direction = 1
	move_and_slide()
	_contact_timer -= delta
	if _contact_timer <= 0.0:
		for i in get_slide_collision_count():
			var collider := get_slide_collision(i).get_collider()
			if collider != null and (collider as Node).is_in_group("player"):
				_contact_timer = CONTACT_COOLDOWN
				(collider as Player).take_damage(damage)
				break
