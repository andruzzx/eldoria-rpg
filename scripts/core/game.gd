extends Node
## Autoload central: constantes do mundo, barramento de sinais e estado da sessão.
## Manter a lógica separada da apresentação facilita o multiplayer futuro:
## os sistemas falam com o Game por sinais, nunca acessando nós de cena diretamente.

signal coin_collected(count: int)
signal goal_reached
signal player_fell
signal enemy_defeated(xp: int, gold: int)
signal player_died
signal player_hurt(hp: int, hp_max: int)
signal damage_dealt(world_pos: Vector2, amount: int, is_crit: bool)
signal stats_changed
signal potion_used(count: int)
signal skill_used(skill_id: String)

const LEVEL_WIDTH := 2560
const LEVEL_HEIGHT := 720
const SAVE_VERSION := 1

var coins := 0
## Estado da sessão, preenchido pela tela de título (ou pelo carregamento
## de save). Nulo quando o jogo abre direto na cena principal (testes,
## --quit-after): o Main cria um personagem padrão nesse caso.
var session_stats: PlayerStats = null
var session_inventory: Inventory = null


func add_coin() -> void:
	coins += 1
	coin_collected.emit(coins)


func reset_run() -> void:
	coins = 0
