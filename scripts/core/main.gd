extends Node2D
## Cena principal de teste (Etapa 1): monta o HUD e reage aos sinais do Game.
## O cenário em si (chão, plataformas, casa, NPC, moedas) está na cena main.tscn.

@onready var coins_label: Label = $HUD/CoinsLabel
@onready var goal_label: Label = $HUD/GoalLabel


func _ready() -> void:
	Game.coin_collected.connect(_on_coin_collected)
	Game.goal_reached.connect(_on_goal_reached)


func _on_coin_collected(count: int) -> void:
	coins_label.text = "Moedas: %d" % count


func _on_goal_reached() -> void:
	goal_label.visible = true
