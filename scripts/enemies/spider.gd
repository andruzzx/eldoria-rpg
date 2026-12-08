class_name Spider
extends Enemy
## Aranha Venenosa da Caverna dos Monstros: rápida no chão, com dano
## médio. Dados em data/enemies.json.


func _ready() -> void:
	_patrol_range = 70.0
	setup_from_data("aranha_venenosa", EnemyData.load_data())
	super._ready()
	$Sprite.texture = EnemySprites.spider_texture()
