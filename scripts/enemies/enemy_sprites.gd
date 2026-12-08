class_name EnemySprites
extends RefCounted
## Texturas procedurais (placeholders) dos monstros da Etapa 4.
## Mesmo padrão do SpriteFactory (pixels inteiros, filtro nearest):
## a pixel art final substituirá estas funções sem mudar cenas ou
## gameplay. Fica neste arquivo para não tocar no SpriteFactory
## compartilhado com a Etapa 5.


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), color)


## Morcego, 18x12: corpo roxo escuro com asas abertas.
static func bat_texture() -> ImageTexture:
	var img := Image.create(18, 12, false, Image.FORMAT_RGBA8)
	var body := Color("#5a3a6e")
	var wing := Color("#3a2a4e")
	_rect(img, 0, 2, 6, 2, wing)  # asa esquerda
	_rect(img, 12, 2, 6, 2, wing)  # asa direita
	_rect(img, 1, 4, 3, 3, wing)
	_rect(img, 14, 4, 3, 3, wing)
	_rect(img, 7, 4, 4, 5, body)  # corpo
	_rect(img, 7, 2, 4, 3, body)  # cabeça
	_rect(img, 7, 1, 1, 1, body)  # orelhas
	_rect(img, 10, 1, 1, 1, body)
	_rect(img, 8, 3, 1, 1, Color("#ff5a5a"))  # olhos
	_rect(img, 10, 3, 1, 1, Color("#ff5a5a"))
	_rect(img, 8, 9, 1, 2, body)  # patinhas
	_rect(img, 10, 9, 1, 2, body)
	return ImageTexture.create_from_image(img)


## Esqueleto, 14x22: crânio branco, costelas e pernas de ossos.
static func skeleton_texture() -> ImageTexture:
	var img := Image.create(14, 22, false, Image.FORMAT_RGBA8)
	var bone := Color("#e8e4d8")
	var dark := Color("#202020")
	_rect(img, 4, 0, 6, 6, bone)  # crânio
	_rect(img, 5, 2, 2, 2, dark)  # olhos
	_rect(img, 8, 2, 2, 2, dark)
	_rect(img, 6, 5, 2, 1, dark)  # dentes
	_rect(img, 5, 6, 4, 6, bone)  # costelas
	_rect(img, 5, 8, 4, 1, dark)
	_rect(img, 5, 10, 4, 1, dark)
	_rect(img, 3, 7, 1, 5, bone)  # braços
	_rect(img, 10, 7, 1, 5, bone)
	_rect(img, 5, 12, 2, 8, bone)  # pernas
	_rect(img, 8, 12, 2, 8, bone)
	_rect(img, 4, 20, 3, 1, bone)  # pés
	_rect(img, 8, 20, 3, 1, bone)
	return ImageTexture.create_from_image(img)


## Golem de pedra, 20x24: corpo cinza de rochas empilhadas.
static func golem_texture() -> ImageTexture:
	var img := Image.create(20, 24, false, Image.FORMAT_RGBA8)
	var rock := Color("#7a7d84")
	var dark := Color("#4a4d54")
	_rect(img, 7, 0, 6, 5, rock)  # cabeça
	_rect(img, 8, 2, 1, 1, Color("#ffb347"))  # olhos de brasa
	_rect(img, 11, 2, 1, 1, Color("#ffb347"))
	_rect(img, 4, 5, 12, 9, rock)  # tronco
	_rect(img, 4, 5, 12, 2, dark)
	_rect(img, 1, 6, 3, 8, dark)  # braços
	_rect(img, 16, 6, 3, 8, dark)
	_rect(img, 6, 14, 3, 8, rock)  # pernas
	_rect(img, 11, 14, 3, 8, rock)
	_rect(img, 5, 22, 5, 1, dark)  # pés
	_rect(img, 10, 22, 5, 1, dark)
	return ImageTexture.create_from_image(img)


## Aranha venenosa, 16x12: corpo roxo com patas e presas.
static func spider_texture() -> ImageTexture:
	var img := Image.create(16, 12, false, Image.FORMAT_RGBA8)
	var body := Color("#4a2a5e")
	var leg := Color("#2e1a3e")
	_rect(img, 0, 2, 4, 1, leg)  # patas
	_rect(img, 0, 6, 4, 1, leg)
	_rect(img, 12, 2, 4, 1, leg)
	_rect(img, 12, 6, 4, 1, leg)
	_rect(img, 2, 9, 3, 1, leg)
	_rect(img, 11, 9, 3, 1, leg)
	_rect(img, 5, 4, 6, 5, body)  # corpo
	_rect(img, 6, 2, 4, 3, body)  # cabeça
	_rect(img, 6, 3, 1, 1, Color("#ff5a5a"))  # olhos
	_rect(img, 9, 3, 1, 1, Color("#ff5a5a"))
	_rect(img, 7, 5, 2, 1, Color("#7aff8a"))  # marca verde
	return ImageTexture.create_from_image(img)


## Guardião da Caverna, 24x28: golem colossal com coroa de cristal.
static func guardian_texture() -> ImageTexture:
	var img := Image.create(24, 28, false, Image.FORMAT_RGBA8)
	var rock := Color("#5a5d66")
	var dark := Color("#33363d")
	var crystal := Color("#7ad9ff")
	_rect(img, 8, 0, 8, 3, crystal)  # coroa de cristal
	_rect(img, 10, 3, 4, 2, crystal)
	_rect(img, 8, 5, 8, 6, rock)  # cabeça
	_rect(img, 9, 7, 2, 1, Color("#ffb347"))  # olhos de brasa
	_rect(img, 13, 7, 2, 1, Color("#ffb347"))
	_rect(img, 5, 11, 14, 10, rock)  # tronco
	_rect(img, 5, 11, 14, 2, dark)
	_rect(img, 10, 13, 4, 4, crystal)  # núcleo no peito
	_rect(img, 1, 12, 4, 10, dark)  # braços
	_rect(img, 19, 12, 4, 10, dark)
	_rect(img, 7, 21, 4, 6, rock)  # pernas
	_rect(img, 13, 21, 4, 6, rock)
	_rect(img, 6, 27, 6, 1, dark)  # pés
	_rect(img, 12, 27, 6, 1, dark)
	return ImageTexture.create_from_image(img)


## Cidadão, 16x24: túnica colorida, para os NPCs da Cidade Principal.
static func citizen_texture(tunic: Color = Color("#3a6e8a")) -> ImageTexture:
	var img := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	_rect(img, 5, 0, 6, 3, Color("#6b4a2f"))  # cabelo
	_rect(img, 5, 3, 6, 5, Color("#e8b88a"))  # rosto
	_rect(img, 6, 5, 1, 1, Color("#202020"))
	_rect(img, 9, 5, 1, 1, Color("#202020"))
	_rect(img, 5, 8, 6, 8, tunic)  # túnica
	_rect(img, 4, 8, 1, 6, tunic)
	_rect(img, 11, 8, 1, 6, tunic)
	_rect(img, 5, 15, 6, 1, Color("#f2c14e"))  # cinto
	_rect(img, 6, 16, 2, 7, Color("#3a2f28"))  # pernas
	_rect(img, 8, 16, 2, 7, Color("#3a2f28"))
	return ImageTexture.create_from_image(img)
