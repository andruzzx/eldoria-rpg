class_name NPC
extends Node2D
## NPC parado de exemplo. Fale com E quando o jogador estiver perto.
## Na Etapa 2, NPCs ganham loja, missões e diálogos ramificados.

@export var npc_name := "Aldeão Bram"
@export var dialogue: Array[String] = [
	"Bem-vindo a Aldoria, viajante!",
	"A floresta ao leste está cheia de slimes. Cuidado!",
	"O comerciante Fenn vende armas e poções perto da casa.",
	"Preciso de ajuda com os slimes da plantação. Aperte L para ver as missões!",
	"Um lobo gigante tomou a clareira da Floresta Antiga. Só os fortes voltam de lá.",
]

var _player_near := false
var _line := 0

@onready var label: Label = $DialogueLabel


func _ready() -> void:
	$Sprite.texture = SpriteFactory.villager_texture()
	$TalkArea.body_entered.connect(_on_body_entered)
	$TalkArea.body_exited.connect(_on_body_exited)
	label.visible = false


func _process(_delta: float) -> void:
	if Game.ui_open:
		return
	if _player_near and Input.is_action_just_pressed("interact"):
		_line = (_line + 1) % dialogue.size()
		label.text = "%s: %s" % [npc_name, dialogue[_line]]
		label.visible = true
	elif not _player_near:
		label.visible = false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		label.text = "%s: %s (pressione E)" % [npc_name, dialogue[0]]
		label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
