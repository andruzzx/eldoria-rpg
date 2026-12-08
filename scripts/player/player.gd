class_name Player
extends CharacterBody2D
## Personagem jogável: movimento lateral, pulo com altura variável,
## gravidade, colisões e câmera que segue o personagem.
## (Etapa 1 — fundação. Combate e habilidades chegam na Etapa 2.)

const SPEED := 220.0
const ACCELERATION := 1800.0
const FRICTION := 2200.0
const JUMP_VELOCITY := -430.0
const JUMP_CUT := 0.45  # soltar o botão no meio do pulo corta a subida
const COYOTE_TIME := 0.10  # pular logo após sair da plataforma ainda vale
const JUMP_BUFFER := 0.10  # apertar pulo um pouco antes de pousar ainda vale
const FALL_LIMIT_Y := 800.0  # caiu no buraco: volta ao ponto de spawn

var spawn_point := Vector2.ZERO
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var facing := 1

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var camera: Camera2D = $Camera


func _ready() -> void:
	add_to_group("player")
	spawn_point = position
	sprite.sprite_frames = SpriteFactory.knight_frames()
	sprite.play("idle")
	camera.position = Vector2(0, -40)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = Game.LEVEL_WIDTH
	camera.limit_bottom = Game.LEVEL_HEIGHT
	camera.make_current()


func _physics_process(delta: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	if not is_on_floor():
		velocity.y += gravity * delta
		coyote_timer -= delta
	else:
		coyote_timer = COYOTE_TIME

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer -= delta

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	move_and_slide()
	_update_animation()

	if position.y > FALL_LIMIT_Y:
		_respawn()


func _update_animation() -> void:
	if not is_on_floor():
		sprite.play("jump")
	elif absf(velocity.x) > 10.0:
		sprite.play("run")
	else:
		sprite.play("idle")
	sprite.flip_h = facing < 0


func _respawn() -> void:
	position = spawn_point
	velocity = Vector2.ZERO
	Game.player_fell.emit()
