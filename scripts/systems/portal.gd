class_name Portal
extends Area2D
## Portal entre regiões (Etapa 3): ao entrar, troca de cena e posiciona
## o jogador no ponto de surgimento da região de destino
## (Game.next_spawn, lido pelo Main).

@export var target_scene := "res://scenes/forest.tscn"
@export var spawn_position := Vector2(120, 656)
@export var portal_name := "Floresta Antiga"


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var label := $Label as Label
	if label != null:
		label.text = "→ %s (entre)" % portal_name


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Game.next_spawn = spawn_position
		get_tree().change_scene_to_file(target_scene)
