class_name SaveManager
extends RefCounted
## Salvamento persistente em JSON (user://savegame.json), com controle de versão.
## A Etapa 2 conecta isto à tela de título e ao salvamento automático.
## Saves de versão diferente geram aviso, mas ainda tentam carregar.

const SAVE_PATH := "user://savegame.json"


static func save_game(stats: PlayerStats, inventory: Inventory = null) -> Error:
	var data := stats.to_dict()
	if inventory != null:
		data["inventory"] = inventory.to_dict()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	return OK


## Carrega o inventário do mesmo arquivo de save (ou o inicial, sem save).
static func load_inventory() -> Inventory:
	if not FileAccess.file_exists(SAVE_PATH):
		return Inventory.new()
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return Inventory.new()
	var parsed = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return Inventory.new()
	return Inventory.from_dict(parsed.get("inventory", {}))


static func load_game() -> PlayerStats:
	if not FileAccess.file_exists(SAVE_PATH):
		return null
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("SaveManager: não foi possível abrir o save.")
		return null
	var parsed = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		push_error("SaveManager: save corrompido (JSON inválido).")
		return null
	var version := int(parsed.get("save_version", 0))
	if version != Game.SAVE_VERSION:
		push_warning(
			"SaveManager: versão do save (%d) diferente da atual (%d). Tentando carregar mesmo assim."
			% [version, Game.SAVE_VERSION]
		)
	return PlayerStats.from_dict(parsed)


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
