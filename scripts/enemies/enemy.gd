class_name Enemy
extends CharacterBody2D
## Base de inimigos. Etapa 3: dados em data/monsters.json (via
## setup_from_data), tabela de drops sorteada na morte e sinais de
## morte (enemy_defeated, enemy_killed, item_dropped).
## Separar "o que o monstro é" (dados) de "como ele age" (este script)
## permite criar novos monstros só com dados em data/monsters.json.

@export var monster_id := "slime_verde"
@export var monster_name := "Monstro"
@export var hp_max := 20
@export var speed := 30.0
@export var damage := 5
@export var xp_reward := 10
@export var gold_reward := 3
@export var drop_table: Array = []

const CONTACT_COOLDOWN := 0.8

var hp: int
var _direction := 1
var _patrol_range := 60.0
var _origin_x := 0.0
var _contact_timer := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("enemy")
	hp = hp_max
	_origin_x = position.x
	_rng.randomize()


## Preenche os campos a partir de data/monsters.json. Chamado pelos
## monstros filhos antes do super._ready().
func setup_from_data(monster_id: String, monsters_data: Dictionary) -> void:
	var monstros: Dictionary = monsters_data.get("monstros", {})
	if not monstros.has(monster_id):
		push_error("Enemy: monstro desconhecido: %s" % monster_id)
		return
	self.monster_id = monster_id
	var data: Dictionary = monstros[monster_id]
	monster_name = str(data.get("nome", monster_id))
	hp_max = int(data.get("vida", 20))
	speed = float(data.get("velocidade", 30.0))
	damage = int(data.get("dano", 5))
	xp_reward = int(data.get("xp", 10))
	gold_reward = int(data.get("ouro", 3))
	drop_table = data.get("drops", [])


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
	_contact_timer -= delta
	if _contact_timer <= 0.0:
		for i in get_slide_collision_count():
			var collider := get_slide_collision(i).get_collider()
			if collider != null and (collider as Node).is_in_group("player"):
				_contact_timer = CONTACT_COOLDOWN
				(collider as Player).take_damage(damage)
				break


func take_damage(amount: int, is_crit: bool = false) -> void:
	hp -= amount
	Game.damage_dealt.emit(global_position + Vector2(0, -18), amount, is_crit)
	if hp <= 0:
		die()


func die() -> void:
	Game.enemy_killed.emit(monster_id)
	Game.enemy_defeated.emit(xp_reward, gold_reward)
	for item_id in Loot.roll_drops(drop_table, _rng):
		Game.item_dropped.emit(item_id)
	queue_free()
