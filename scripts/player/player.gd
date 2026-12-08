class_name Player
extends CharacterBody2D
## Personagem jogável: movimento lateral, pulo com altura variável,
## gravidade, colisões, câmera que segue o personagem e combate em tempo
## real (Etapa 2: ataque básico, habilidades de classe, poções, morte
## com respawn). O Main injeta PlayerStats e Inventory via setup().

const SPEED := 220.0
const ACCELERATION := 1800.0
const FRICTION := 2200.0
const JUMP_VELOCITY := -430.0
const JUMP_CUT := 0.45  # soltar o botão no meio do pulo corta a subida
const COYOTE_TIME := 0.10  # pular logo após sair da plataforma ainda vale
const JUMP_BUFFER := 0.10  # apertar pulo um pouco antes de pousar ainda vale
const FALL_LIMIT_Y := 800.0  # caiu no buraco: volta ao ponto de spawn
const ATTACK_COOLDOWN := 0.45
const ATTACK_RANGE := Vector2(52, 30)
const ATTACK_REACH := 30.0
const INVULN_TIME := 0.6  # sem dano por 0,6 s após ser atingido
const MP_REGEN_PER_SECOND := 2.0

var stats: PlayerStats
var inventory: Inventory
var spawn_point := Vector2.ZERO
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var facing := 1

var _attack_timer := 0.0
var _skill_timer := 0.0
var _invuln_timer := 0.0
var _attack_anim_timer := 0.0
var _mp_fraction := 0.0
var _rng := RandomNumberGenerator.new()

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var camera: Camera2D = $Camera


func _ready() -> void:
	add_to_group("player")
	spawn_point = position
	if stats == null:
		stats = PlayerStats.new()
	if inventory == null:
		inventory = Inventory.new()
	_rng.randomize()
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


## Injeta os dados do personagem (chamado pelo Main antes do jogo começar).
func setup(p_stats: PlayerStats, p_inventory: Inventory) -> void:
	stats = p_stats
	inventory = p_inventory


func skill_id() -> String:
	if stats.active_skill_id != "":
		return stats.active_skill_id
	return Combat.skill_for_class(stats.class_id)


func skill_data() -> Dictionary:
	var skills: Dictionary = DataLoader.skill_tree().get("skills", {})
	return skills.get(skill_id(), {})


func skill_cooldown_remaining() -> float:
	return maxf(_skill_timer, 0.0)


func can_use_skill() -> bool:
	var skill := skill_data()
	if skill.is_empty():
		return false
	return _skill_timer <= 0.0 and stats.mp >= int(skill.get("custo_mp", 0))


func _physics_process(delta: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	# Painel aberto (loja, missões, progressão): o herói fica parado.
	if Game.ui_open:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		_update_animation()
		return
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

	_attack_timer -= delta
	_skill_timer -= delta
	_invuln_timer -= delta
	_attack_anim_timer -= delta
	if _invuln_timer > 0.0:
		# Pisca enquanto invulnerável.
		sprite.modulate.a = 0.4 if int(_invuln_timer * 10.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	# Regeneração lenta de mana (acumula frações até virar 1 ponto).
	if stats.mp < stats.mp_max():
		_mp_fraction += MP_REGEN_PER_SECOND * delta
		var whole := int(_mp_fraction)
		if whole > 0:
			stats.mp = mini(stats.mp + whole, stats.mp_max())
			_mp_fraction -= float(whole)
			Game.stats_changed.emit()
	else:
		_mp_fraction = 0.0

	if Input.is_action_just_pressed("attack"):
		attack()
	if Input.is_action_just_pressed("skill"):
		use_skill()
	if Input.is_action_just_pressed("use_potion"):
		use_potion()

	if position.y > FALL_LIMIT_Y:
		_respawn()


func _update_animation() -> void:
	if _attack_anim_timer > 0.0:
		sprite.play("attack")
	elif not is_on_floor():
		sprite.play("jump")
	elif absf(velocity.x) > 10.0:
		sprite.play("run")
	else:
		sprite.play("idle")
	sprite.flip_h = facing < 0


## Ataque básico: golpe corpo a corpo à frente, com chance de crítico.
func attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = ATTACK_COOLDOWN
	_attack_anim_timer = 0.25
	var center := global_position + Vector2(facing * ATTACK_REACH, -10)
	var space_state := get_world_2d().direct_space_state
	var enemies := Combat.query_enemies(space_state, center, ATTACK_RANGE)
	for enemy in enemies:
		var result := Combat.roll_damage(stats.attack_power(), stats.crit_chance(), _rng)
		(enemy as Enemy).take_damage(int(result["damage"]), bool(result["is_crit"]))


## Habilidade ativa da classe (ver data/skills.json). Retorna false sem
## mana, em recarga ou sem habilidade definida.
func use_skill() -> bool:
	if not can_use_skill():
		return false
	var skill := skill_data()
	stats.mp -= int(skill.get("custo_mp", 0))
	_skill_timer = float(skill.get("recarga", 1.0))
	var damage := Combat.skill_damage(stats, skill)
	var kind := str(skill.get("tipo", "corpo_a_corpo"))
	match kind:
		"projetil", "ativa_projetil":
			_spawn_projectile(damage, "bola_de_fogo" if str(skill.get("classe", "")) in ["mago", "mago_arcano"] else "flecha")
		"projetil_duplo", "ativa_projetil_duplo":
			_spawn_projectile(damage, "flecha", Vector2(0, -8))
			_spawn_projectile(damage, "flecha", Vector2(0, 8))
		_:
			# Corpo a corpo: mesmo alcance do ataque básico.
			var center := global_position + Vector2(facing * ATTACK_REACH, -10)
			var space_state := get_world_2d().direct_space_state
			var enemies := Combat.query_enemies(space_state, center, ATTACK_RANGE)
			var crit_bonus := float(skill.get("crit_bonus", 0))
			for enemy in enemies:
				var result := Combat.roll_damage(damage, stats.crit_chance() + crit_bonus, _rng)
				(enemy as Enemy).take_damage(int(result["damage"]), bool(result["is_crit"]))
	_attack_anim_timer = 0.25
	Game.skill_used.emit(skill_id())
	Game.stats_changed.emit()
	return true


func _spawn_projectile(damage: int, kind: String, offset := Vector2.ZERO) -> void:
	var proj := Projectile.new()
	get_parent().add_child(proj)
	proj.position = global_position + Vector2(facing * 20, -10) + offset
	proj.setup(facing, damage, kind)


## Cura com poção (tecla Q). Retorna false sem poção ou com vida cheia.
func use_potion() -> bool:
	if inventory.use_potion(stats):
		Game.potion_used.emit(inventory.potion_count())
		Game.stats_changed.emit()
		return true
	return false


## Recebe dano de inimigos. Com invulnerabilidade breve e morte com respawn.
func take_damage(amount: int) -> void:
	if _invuln_timer > 0.0:
		return
	stats.hp -= amount
	_invuln_timer = INVULN_TIME
	Game.player_hurt.emit(stats.hp, stats.hp_max())
	Game.stats_changed.emit()
	if stats.hp <= 0:
		_die()


func _die() -> void:
	Game.player_died.emit()
	stats.hp = stats.hp_max()
	stats.mp = stats.mp_max()
	position = spawn_point
	velocity = Vector2.ZERO
	_invuln_timer = 1.5
	Game.stats_changed.emit()


func _respawn() -> void:
	position = spawn_point
	velocity = Vector2.ZERO
	Game.player_fell.emit()
