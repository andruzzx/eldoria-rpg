class_name Skeleton
extends Enemy
## Esqueleto das Minas Abandonadas e da Caverna dos Monstros: patrulha
## no chão. O monstro exato vem do export monster_id (padrão:
## esqueleto_mineiro; na caverna, a cena usa esqueleto_guerreiro).
## Dados em data/enemies.json.


func _ready() -> void:
	_patrol_range = 80.0
	setup_from_data(monster_id, EnemyData.load_data())
	super._ready()
	$Sprite.texture = EnemySprites.skeleton_texture()
