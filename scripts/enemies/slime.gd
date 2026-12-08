class_name Slime
extends Enemy
## Slime Verde: patrulha devagar de um lado para o outro.
## Dados em data/monsters.json (vida 20, XP 10, drops de gosma).


func _ready() -> void:
	setup_from_data("slime_verde", DataLoader.monsters())
	super._ready()
	$Sprite.texture = SpriteFactory.slime_texture()
