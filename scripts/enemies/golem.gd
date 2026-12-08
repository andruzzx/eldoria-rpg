class_name Golem
extends Enemy
## Golem de Pedra das Minas Abandonadas: lento, resistente e com dano
## alto. Dados em data/enemies.json.


func _ready() -> void:
	_patrol_range = 60.0
	setup_from_data("golem_de_pedra", EnemyData.load_data())
	super._ready()
	$Sprite.texture = EnemySprites.golem_texture()
