class_name Projectile
extends Area2D
## Projétil de habilidade (Bola de Fogo do Mago, Flecha do Arqueiro).
## Voa em linha reta, some ao atingir um inimigo ou o cenário.
## Criado por código pelo Player (sem cena .tscn própria).

const SPEED := 420.0
const LIFETIME := 2.0

var direction := 1
var damage := 10
var _age := 0.0
var _sprite: Sprite2D


func setup(dir: int, dmg: int, kind: String) -> void:
	direction = dir
	damage = dmg
	if kind == "flecha":
		_sprite.texture = SpriteFactory.arrow_texture()
	else:
		_sprite.texture = SpriteFactory.fireball_texture()
	_sprite.flip_h = direction < 0


func _ready() -> void:
	add_to_group("projectile")
	collision_layer = 8
	collision_mask = 1
	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	position.x += SPEED * direction * delta
	if _age >= LIFETIME:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		return
	if body.is_in_group("enemy"):
		(body as Enemy).take_damage(damage)
	queue_free()
