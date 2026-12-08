class_name Wolf
extends Enemy
## Lobo Cinzento da Floresta Antiga: rápido, patrulha um trecho maior
## e causa mais dano que o slime. Dados em data/monsters.json.


func _ready() -> void:
	_patrol_range = 100.0
	setup_from_data("lobo_cinzento", DataLoader.monsters())
	super._ready()
	$Sprite.texture = SpriteFactory.wolf_texture()
