class_name SpriteFactory
extends RefCounted
## Gera texturas procedurais (placeholders) para a Etapa 1.
## A pixel art final será desenhada à mão e substituirá estas funções,
## sem mudar nenhuma cena ou script de gameplay.
## Todas as texturas usam pixels inteiros e filtro nearest (pixel art).


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), color)


## Cavaleiro de túnica branca e cruz vermelha, 16x24, 4 poses.
static func _knight_image(pose: String) -> Image:
	var img := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	# Elmo de aço com pluma vermelha.
	_rect(img, 5, 0, 6, 4, Color("#c0c0c8"))
	_rect(img, 4, 4, 8, 1, Color("#808088"))
	_rect(img, 7, 0, 2, 1, Color("#c0392b"))
	# Rosto.
	_rect(img, 6, 5, 4, 3, Color("#e8b88a"))
	_rect(img, 6, 6, 1, 1, Color("#202020"))
	_rect(img, 9, 6, 1, 1, Color("#202020"))
	# Braços e espada na mão direita.
	_rect(img, 4, 8, 1, 6, Color("#f2f2f2"))
	_rect(img, 11, 8, 1, 6, Color("#f2f2f2"))
	_rect(img, 12, 3, 1, 7, Color("#d8d8e0"))
	_rect(img, 11, 10, 3, 1, Color("#6b4a2f"))
	# Túnica branca com cruz vermelha no peito.
	_rect(img, 5, 8, 6, 8, Color("#f2f2f2"))
	_rect(img, 5, 8, 1, 8, Color("#c8c8c8"))
	_rect(img, 7, 9, 2, 5, Color("#c0392b"))
	_rect(img, 6, 10, 4, 2, Color("#c0392b"))
	# Cinto.
	_rect(img, 5, 15, 6, 1, Color("#6b4a2f"))
	# Pernas conforme a pose.
	match pose:
		"run_a":
			_rect(img, 5, 16, 2, 5, Color("#3a2f28"))
			_rect(img, 4, 21, 3, 2, Color("#3a2f28"))
			_rect(img, 9, 16, 2, 4, Color("#3a2f28"))
			_rect(img, 9, 20, 3, 2, Color("#3a2f28"))
		"run_b":
			_rect(img, 9, 16, 2, 5, Color("#3a2f28"))
			_rect(img, 9, 21, 3, 2, Color("#3a2f28"))
			_rect(img, 5, 16, 2, 4, Color("#3a2f28"))
			_rect(img, 3, 20, 3, 2, Color("#3a2f28"))
		"jump":
			_rect(img, 6, 16, 2, 3, Color("#3a2f28"))
			_rect(img, 5, 19, 3, 2, Color("#3a2f28"))
			_rect(img, 8, 16, 2, 3, Color("#3a2f28"))
			_rect(img, 8, 19, 3, 2, Color("#3a2f28"))
		"attack":
			# Espada estendida para a frente, corpo inclinado no golpe.
			_rect(img, 12, 8, 3, 1, Color("#d8d8e0"))
			_rect(img, 11, 7, 1, 3, Color("#6b4a2f"))
			_rect(img, 6, 16, 2, 6, Color("#3a2f28"))
			_rect(img, 8, 16, 2, 6, Color("#3a2f28"))
			_rect(img, 6, 22, 2, 1, Color("#202020"))
			_rect(img, 8, 22, 2, 1, Color("#202020"))
		_:
			_rect(img, 6, 16, 2, 6, Color("#3a2f28"))
			_rect(img, 8, 16, 2, 6, Color("#3a2f28"))
			_rect(img, 6, 22, 2, 1, Color("#202020"))
			_rect(img, 8, 22, 2, 1, Color("#202020"))
	return img


static func knight_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.add_animation("run")
	frames.add_animation("jump")
	frames.add_animation("attack")
	frames.set_animation_speed("idle", 2.0)
	frames.set_animation_speed("run", 8.0)
	frames.set_animation_speed("jump", 1.0)
	frames.set_animation_speed("attack", 6.0)
	frames.set_animation_loop("idle", true)
	frames.set_animation_loop("run", true)
	frames.set_animation_loop("jump", false)
	frames.set_animation_loop("attack", false)
	frames.add_frame("idle", ImageTexture.create_from_image(_knight_image("idle")))
	frames.add_frame("run", ImageTexture.create_from_image(_knight_image("run_a")))
	frames.add_frame("run", ImageTexture.create_from_image(_knight_image("run_b")))
	frames.add_frame("jump", ImageTexture.create_from_image(_knight_image("jump")))
	frames.add_frame("attack", ImageTexture.create_from_image(_knight_image("attack")))
	return frames


## Slime verde, 16x12.
static func slime_texture() -> ImageTexture:
	var img := Image.create(16, 12, false, Image.FORMAT_RGBA8)
	var green := Color("#58b368")
	_rect(img, 4, 0, 8, 2, green)
	_rect(img, 2, 2, 12, 6, green)
	_rect(img, 1, 8, 14, 3, green)
	_rect(img, 3, 11, 10, 1, Color("#2f7a3d"))
	_rect(img, 4, 3, 2, 3, Color("#ffffff"))
	_rect(img, 10, 3, 2, 3, Color("#ffffff"))
	_rect(img, 4, 4, 1, 2, Color("#202020"))
	_rect(img, 10, 4, 1, 2, Color("#202020"))
	return ImageTexture.create_from_image(img)


## Aldeão de túnica verde e chapéu, 16x24.
static func villager_texture() -> ImageTexture:
	var img := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	_rect(img, 4, 0, 8, 3, Color("#6b4a2f"))
	_rect(img, 3, 3, 10, 1, Color("#6b4a2f"))
	_rect(img, 6, 4, 4, 4, Color("#e8b88a"))
	_rect(img, 6, 5, 1, 1, Color("#202020"))
	_rect(img, 9, 5, 1, 1, Color("#202020"))
	_rect(img, 5, 8, 6, 8, Color("#4a7a3d"))
	_rect(img, 4, 8, 1, 6, Color("#4a7a3d"))
	_rect(img, 11, 8, 1, 6, Color("#4a7a3d"))
	_rect(img, 5, 15, 6, 1, Color("#3a2f28"))
	_rect(img, 6, 16, 2, 7, Color("#3a2f28"))
	_rect(img, 8, 16, 2, 7, Color("#3a2f28"))
	return ImageTexture.create_from_image(img)


## Moeda dourada, 12x12.
static func coin_texture() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	var gold := Color("#f2c14e")
	var light := Color("#f7d774")
	for y in range(12):
		for x in range(12):
			var dx := x - 5.5
			var dy := y - 5.5
			var d := dx * dx + dy * dy
			if d <= 30.0:
				img.set_pixel(x, y, light if d <= 12.0 else gold)
	return ImageTexture.create_from_image(img)


## Bola de fogo, 12x12: núcleo amarelo, meio laranja, borda vermelha.
static func fireball_texture() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	for y in range(12):
		for x in range(12):
			var dx := x - 5.5
			var dy := y - 5.5
			var d := dx * dx + dy * dy
			if d <= 30.0:
				if d <= 6.0:
					img.set_pixel(x, y, Color("#ffe066"))
				elif d <= 16.0:
					img.set_pixel(x, y, Color("#f4842a"))
				else:
					img.set_pixel(x, y, Color("#c0392b"))
	return ImageTexture.create_from_image(img)


## Flecha, 14x4: ponta, haste e penas.
static func arrow_texture() -> ImageTexture:
	var img := Image.create(14, 4, false, Image.FORMAT_RGBA8)
	_rect(img, 11, 1, 3, 2, Color("#c0c0c8"))
	_rect(img, 3, 1, 8, 2, Color("#8a5a2b"))
	_rect(img, 0, 0, 3, 1, Color("#f2f2f2"))
	_rect(img, 0, 3, 3, 1, Color("#f2f2f2"))
	return ImageTexture.create_from_image(img)
