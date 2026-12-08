class_name TouchControls
extends Control
## Botões de toque na tela (celular / web mobile): esquerda, direita,
## pular, atacar, habilidade, poção e interagir. Cada botão aciona a
## mesma ação de Input do teclado (Input.action_press/release), então
## nada da lógica do jogo precisa mudar para o toque funcionar.
## Os botões aparecem só quando o aparelho tem tela de toque; no PC
## ficam escondidos. Em testes, use force_show() para exibi-los.

const HOLD_ACTIONS := ["move_left", "move_right"]

var _buttons: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	visible = DisplayServer.is_touchscreen_available()


## Mostra os botões mesmo sem tela de toque (usado nos testes).
func force_show() -> void:
	visible = true


## Devolve o botão ligado à ação (null se não existir). Usado nos testes.
func button_for(action: String) -> Button:
	return _buttons.get(action, null)


## Todas as ações que têm botão na tela.
func actions() -> Array:
	return _buttons.keys()


func _build() -> void:
	# Canto inferior esquerdo: movimento.
	_add_button("move_left", "◀", Vector2(24, 600), Vector2(96, 96))
	_add_button("move_right", "▶", Vector2(136, 600), Vector2(96, 96))
	# Canto inferior direito: ações (pulo maior, para o polegar).
	_add_button("jump", "PULAR", Vector2(1136, 576), Vector2(120, 120))
	_add_button("attack", "ATK", Vector2(1024, 600), Vector2(96, 96))
	_add_button("skill", "HAB", Vector2(1024, 488), Vector2(96, 96))
	_add_button("use_potion", "POÇÃO", Vector2(912, 600), Vector2(96, 96))
	_add_button("interact", "FALAR", Vector2(912, 488), Vector2(96, 96))


func _add_button(action: String, label: String, pos: Vector2, size: Vector2) -> void:
	var button := Button.new()
	button.name = "Touch_" + action
	button.text = label
	button.position = pos
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0.45)
	normal.set_corner_radius_all(14)
	normal.border_color = Color(1, 1, 1, 0.6)
	normal.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.85, 0.62, 0.25, 0.75)
	button.add_theme_stylebox_override("pressed", pressed)
	# Segurar o botão mantém a ação pressionada (movimento); soltar libera.
	# Para pulo/ataque/habilidade, o jogo lê just_pressed/just_released.
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	add_child(button)
	_buttons[action] = button
