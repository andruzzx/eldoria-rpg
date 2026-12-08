class_name DamageNumber
extends Label
## Número de dano flutuante: sobe, some e se remove sozinho.
## Criado pelo Main quando o sinal Game.damage_dealt é emitido.

const RISE_SPEED := 40.0
const LIFETIME := 0.8

var _age := 0.0


func setup(amount: int, is_crit: bool) -> void:
	text = str(amount)
	add_theme_font_size_override("font_size", 22 if is_crit else 16)
	add_theme_color_override("font_color", Color("#ffd94a") if is_crit else Color("#ffffff"))
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	add_theme_constant_override("outline_size", 4)
	if is_crit:
		text = "%d!" % amount


func _process(delta: float) -> void:
	_age += delta
	position.y -= RISE_SPEED * delta
	modulate.a = clampf(1.0 - _age / LIFETIME, 0.0, 1.0)
	if _age >= LIFETIME:
		queue_free()
