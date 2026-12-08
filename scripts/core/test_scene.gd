extends SceneTree
## Teste da cena principal (Etapa 1). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_scene.gd
## Carrega main.tscn, simula entrada (andar, pular), teleporta o jogador
## para validar coleta de moeda, queda no buraco (respawn) e fim da demo.
## Imprime PASS/FAIL e sai com código 0 (tudo ok) ou 1 (falha).
## Usa o _process do MainLoop (não o sinal process_frame) e tem um limite
## rígido de quadros para nunca travar.

var _main: Node
var _player: CharacterBody2D
var _frame := 0
var _phase := 0
var _failures := 0
var _start_x := 0.0
var _jumped := false
var _started := false


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	# O carregamento da cena acontece no primeiro _process, não no _init:
	# os scripts da cena referenciam o autoload Game, que só existe depois
	# que o SceneTree termina de inicializar.
	pass


func _start() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	_main = scene.instantiate()
	root.add_child(_main)
	_player = _main.get_node("Player")
	_start_x = _player.position.x
	_started = true
	_frame = 0


func _process(_delta: float) -> bool:
	# MainLoop._process: retornar false continua o loop; true encerra.
	_frame += 1
	if not _started:
		if _frame >= 2:
			_start()
		return false
	if _frame > 600:
		print("FAIL: tempo limite de quadros atingido na fase %d" % _phase)
		_failures += 1
		_finish()
		return true
	match _phase:
		0:
			if _frame >= 5:
				_check("jogador existe e está no chão", _player.is_on_floor())
				_check("câmera do jogador é a atual",
					root.get_camera_2d() == _player.get_node("Camera"))
				_check("11 moedas na cena", _count_coins() == 11, "moedas=%d" % _count_coins())
				_check("2 slimes na cena", _count_slimes() == 2, "slimes=%d" % _count_slimes())
				_check("HUD começa em Moedas: 0",
					(_main.get_node("HUD/CoinsLabel") as Label).text == "Moedas: 0")
				Input.action_press("move_right")
				_phase = 1
		1:
			if _frame >= 65:
				_check("jogador andou para a direita",
					_player.position.x > _start_x + 50.0, "x=%s" % _player.position.x)
				_check("animação de corrida ativa",
					(_player.get_node("Sprite") as AnimatedSprite2D).animation == "run")
				Input.action_release("move_right")
				Input.action_press("jump")
				_phase = 2
		2:
			if not _player.is_on_floor():
				_jumped = true
			if _frame >= 75:
				Input.action_release("jump")
				_check("pulo tirou o jogador do chão", _jumped)
				# Teleporta sobre a moeda 2 para validar a coleta.
				_player.position = Vector2(450, 470)
				_player.velocity = Vector2.ZERO
				_phase = 3
		3:
			if _frame >= 95:
				var coins: int = root.get_node("Game").coins
				_check("moeda coletada (Game.coins == 1)", coins == 1, "coins=%d" % coins)
				_check("HUD atualizou para Moedas: 1",
					(_main.get_node("HUD/CoinsLabel") as Label).text == "Moedas: 1")
				# Teleporta sobre o buraco (x 1500-1620) para validar o respawn.
				_player.position = Vector2(1550, 500)
				_player.velocity = Vector2.ZERO
				_phase = 4
		4:
			if _frame >= 220:
				_check("caiu no buraco e voltou ao spawn",
					_player.position.distance_to(_player.spawn_point) < 5.0,
					"pos=%s" % _player.position)
				# Teleporta para a bandeira do fim (agora em 2400).
				_player.position = Vector2(2380, 600)
				_player.velocity = Vector2.ZERO
				_phase = 5
		5:
			if _frame >= 240:
				_check("chegar na bandeira mostra a mensagem de fim",
					(_main.get_node("HUD/GoalLabel") as Label).visible)
				_finish()
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes de cena passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)


func _count_coins() -> int:
	var n := 0
	for node in _main.get_children():
		# Comparação por nome (não por tipo): referenciar a classe Coin aqui
		# faria o script dela compilar antes do autoload Game existir.
		if String(node.name).begins_with("Coin"):
			n += 1
	return n


func _count_slimes() -> int:
	var n := 0
	for node in _main.get_children():
		if String(node.name).begins_with("Slime"):
			n += 1
	return n
