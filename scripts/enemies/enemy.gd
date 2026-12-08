class_name Enemy
extends CharacterBody2D
## Base de inimigos. A Etapa 2 adiciona dano ao jogador, morte com
## recompensa (XP e itens) e comportamento de ataque.
## Separar "o que o monstro é" (dados) de "como ele age" (este script)
## permite criar novos monstros só com dados em data/monsters.json.

@export var monster_name := "Monstro"
@export var hp_max := 20
@export var speed := 30.0
@export var damage := 5
@export var xp_reward := 10

var hp: int
var _direction := 1
var _patrol_range := 60.0
var _origin_x := 0.0


func _ready() -> void:
	hp = hp_max
	_origin_x = position.x


func _physics_process(delta: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = speed * _direction
	if position.x > _origin_x + _patrol_range:
		_direction = -1
	elif position.x < _origin_x - _patrol_range:
		_direction = 1
	move_and_slide()


func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		die()


func die() -> void:
	queue_free()
