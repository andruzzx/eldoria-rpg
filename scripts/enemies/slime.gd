class_name Slime
extends Enemy
## Slime de teste: patrulha devagar de um lado para o outro.
## Sem ataque na Etapa 1 — serve para validar a estrutura de inimigos.


func _ready() -> void:
	monster_name = "Slime Verde"
	hp_max = 20
	speed = 30.0
	damage = 5
	xp_reward = 10
	gold_reward = 3
	super._ready()
	$Sprite.texture = SpriteFactory.slime_texture()
