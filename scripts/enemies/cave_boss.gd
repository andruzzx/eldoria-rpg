class_name CaveBoss
extends Enemy
## Guardião da Caverna: chefe da dungeon da Caverna dos Monstros.
## Colossal, com muita vida e dano alto. Ao morrer, emite
## boss_defeated (a Dungeon da caverna marca a dungeon como concluída).
## Dados em data/enemies.json.


func _ready() -> void:
	_patrol_range = 100.0
	setup_from_data("guardiao_da_caverna", EnemyData.load_data())
	super._ready()
	$Sprite.texture = EnemySprites.guardian_texture()
	scale = Vector2(1.8, 1.8)


func die() -> void:
	Game.boss_defeated.emit("guardiao_da_caverna")
	super.die()
