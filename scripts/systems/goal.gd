class_name Goal
extends Node2D
## Bandeira de fim da demonstração (Etapa 1). A Etapa 2 troca isto
## pela saída da dungeon / entrada da próxima região.


func _ready() -> void:
	$GoalArea.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Game.goal_reached.emit()
