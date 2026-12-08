class_name BossWolf
extends Enemy
## Rei Lobo: mini-chefe da Floresta Antiga. Grande, forte e com muita
## vida. Ao morrer, emite boss_defeated (missão "O Rei Lobo da floresta")
## e deixa a Espada do Guarda. Dados em data/monsters.json.


func _ready() -> void:
	_patrol_range = 120.0
	setup_from_data("rei_lobo", DataLoader.monsters())
	super._ready()
	$Sprite.texture = SpriteFactory.boss_wolf_texture()
	scale = Vector2(1.6, 1.6)


func die() -> void:
	Game.boss_defeated.emit("rei_lobo")
	super.die()
