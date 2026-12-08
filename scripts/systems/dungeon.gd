class_name Dungeon
extends Node
## Dungeon da Caverna dos Monstros (Etapa 4): controla o estado da
## dungeon — entrada, chefe e conclusão. O nó vive na cena da caverna
## (scenes/cave.tscn) com um rótulo filho "DungeonLabel". Quando o
## chefe guardiao_da_caverna morre, a dungeon é marcada como concluída
## e o sinal dungeon_cleared é emitido.

signal dungeon_cleared(dungeon_id: String)

@export var dungeon_id := "caverna_profunda"
@export var boss_id := "guardiao_da_caverna"

var entered := false
var cleared := false


func _ready() -> void:
	Game.boss_defeated.connect(_on_boss_defeated)
	_update_label()


## O jogador entrou na dungeon (chamado pelo Main da caverna ou pelo
## portal; por padrão a caverna já conta como entrada ao carregar).
func enter() -> void:
	entered = true
	_update_label()


func _on_boss_defeated(defeated_id: String) -> void:
	if defeated_id == boss_id and not cleared:
		cleared = true
		_update_label()
		dungeon_cleared.emit(dungeon_id)


func _update_label() -> void:
	var label := get_node_or_null("DungeonLabel") as Label
	if label == null:
		return
	if cleared:
		label.text = "Dungeon concluída! O Guardião da Caverna caiu."
	elif entered:
		label.text = "Dungeon: Caverna Profunda — derrote o Guardião da Caverna!"
	else:
		label.text = "Dungeon: Caverna Profunda"
