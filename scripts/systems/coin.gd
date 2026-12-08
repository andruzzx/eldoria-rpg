class_name Coin
extends Area2D
## Moeda coletável de teste. Na Etapa 2, moedas viram "zeny",
## a moeda do jogo, e passam a cair de monstros e baús.

var collected := false


func _ready() -> void:
	$Sprite.texture = SpriteFactory.coin_texture()
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if collected:
		return
	if body.is_in_group("player"):
		collected = true
		Game.add_coin()
		queue_free()
