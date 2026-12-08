class_name Mushroom
extends Enemy
## Cogumelo Venenoso da Floresta Antiga: lento, mas resistente.
## Dados em data/monsters.json.


func _ready() -> void:
	setup_from_data("cogumelo_venenoso", DataLoader.monsters())
	super._ready()
	$Sprite.texture = SpriteFactory.mushroom_texture()
