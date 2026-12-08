class_name Merchant
extends Node2D
## Comerciante Fenn, da vila de Aldoria. Fale com E quando o jogador
## estiver perto para abrir a loja (compra, venda e crafting).
## A interface da loja vive em shop_ui.gd e é aberta pelo Main.

@export var npc_name := "Comerciante Fenn"

var _player_near := false

@onready var label: Label = $DialogueLabel


func _ready() -> void:
	$Sprite.texture = SpriteFactory.merchant_texture()
	$TalkArea.body_entered.connect(_on_body_entered)
	$TalkArea.body_exited.connect(_on_body_exited)
	label.visible = false


func _process(_delta: float) -> void:
	if Game.ui_open:
		return
	if _player_near and Input.is_action_just_pressed("interact"):
		Game.shop_requested.emit()
	elif not _player_near:
		label.visible = false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		label.text = "%s: Armas, armaduras e poções! (pressione E)" % npc_name
		label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
