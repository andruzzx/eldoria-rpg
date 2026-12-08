extends Node
## Autoload central: constantes do mundo, barramento de sinais e estado da sessão.
## Manter a lógica separada da apresentação facilita o multiplayer futuro:
## os sistemas falam com o Game por sinais, nunca acessando nós de cena diretamente.

signal coin_collected(count: int)
signal goal_reached
signal player_fell

const LEVEL_WIDTH := 2560
const LEVEL_HEIGHT := 720
const SAVE_VERSION := 1

var coins := 0


func add_coin() -> void:
	coins += 1
	coin_collected.emit(coins)


func reset_run() -> void:
	coins = 0
