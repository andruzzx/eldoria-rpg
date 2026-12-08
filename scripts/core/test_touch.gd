extends SceneTree
## Teste dos controles de toque (versão web / celular). Roda sem janela:
##   godot --headless --path . -s res://scripts/core/test_touch.gd
## Verifica que TouchControls cria os 7 botões ligados às ações do jogo,
## que eles ficam escondidos sem tela de toque, que force_show() exibe,
## que segurar/soltar aciona as ações de Input e que a cena principal
## monta os controles no HUD. Imprime PASS/FAIL e sai com 0 ou 1.

var _frame := 0
var _phase := 0
var _failures := 0
var _touch: TouchControls
var _main: Node


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("PASS: %s" % name)
	else:
		_failures += 1
		print("FAIL: %s %s" % [name, detail])


func _init() -> void:
	pass


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame > 600:
		print("FAIL: tempo limite de quadros atingido na fase %d" % _phase)
		_failures += 1
		_finish()
		return true
	match _phase:
		0:
			if _frame >= 2:
				_touch = TouchControls.new()
				root.add_child(_touch)
				var expected := ["move_left", "move_right", "jump", "attack", "skill", "use_potion", "interact"]
				_check("7 botoes de toque criados", _touch.actions().size() == 7, str(_touch.actions()))
				for action in expected:
					var b := _touch.button_for(action)
					_check("botao existe: " + action, b != null)
				_check("rotulo do pulo", _touch.button_for("jump").text == "PULAR")
				_check("rotulo do ataque", _touch.button_for("attack").text == "ATK")
				_check("rotulo da habilidade", _touch.button_for("skill").text == "HAB")
				_check("rotulo da pocao", _touch.button_for("use_potion").text == "POÇÃO")
				_check("rotulo de interagir", _touch.button_for("interact").text == "FALAR")
				_check("escondido sem tela de toque (headless)", not _touch.visible)
				_touch.force_show()
				_check("force_show exibe os botoes", _touch.visible)
				_phase = 1
		1:
			# Segurar "mover para a direita" aciona a ação; soltar libera.
			var right := _touch.button_for("move_right")
			right.emit_signal("button_down")
			_check("segurar direita aciona move_right", Input.is_action_pressed("move_right"))
			right.emit_signal("button_up")
			_check("soltar direita libera move_right", not Input.is_action_pressed("move_right"))
			var left := _touch.button_for("move_left")
			left.emit_signal("button_down")
			_check("segurar esquerda aciona move_left", Input.is_action_pressed("move_left"))
			left.emit_signal("button_up")
			_check("soltar esquerda libera move_left", not Input.is_action_pressed("move_left"))
			# Toque no pulo: just_pressed ao apertar, just_released ao soltar.
			var jump := _touch.button_for("jump")
			jump.emit_signal("button_down")
			_check("tocar pulo aciona jump", Input.is_action_just_pressed("jump"))
			jump.emit_signal("button_up")
			_check("soltar pulo libera jump", Input.is_action_just_released("jump"))
			var attack := _touch.button_for("attack")
			attack.emit_signal("button_down")
			_check("tocar ataque aciona attack", Input.is_action_just_pressed("attack"))
			attack.emit_signal("button_up")
			var skill := _touch.button_for("skill")
			skill.emit_signal("button_down")
			_check("tocar habilidade aciona skill", Input.is_action_just_pressed("skill"))
			skill.emit_signal("button_up")
			var potion := _touch.button_for("use_potion")
			potion.emit_signal("button_down")
			_check("tocar pocao aciona use_potion", Input.is_action_just_pressed("use_potion"))
			potion.emit_signal("button_up")
			var talk := _touch.button_for("interact")
			talk.emit_signal("button_down")
			_check("tocar falar aciona interact", Input.is_action_just_pressed("interact"))
			talk.emit_signal("button_up")
			# Limpa o estado das ações antes da fase da cena.
			for action in _touch.actions():
				Input.action_release(action)
			_phase = 2
		2:
			var scene: PackedScene = load("res://scenes/main.tscn")
			_main = scene.instantiate()
			root.add_child(_main)
			_phase = 3
		3:
			if _frame >= 5:
				var hud_touch := _main.get_node_or_null("HUD/TouchControls")
				_check("cena principal monta TouchControls no HUD", hud_touch != null)
				if hud_touch != null:
					_check("TouchControls da cena tem 7 botoes", hud_touch.actions().size() == 7)
					_check("TouchControls da cena escondido sem toque", not hud_touch.visible)
				_finish()
				return true
	return false


func _finish() -> void:
	print("---")
	if _failures == 0:
		print("RESULTADO: todos os testes de toque passaram.")
	else:
		print("RESULTADO: %d falha(s)." % _failures)
	quit(1 if _failures > 0 else 0)
