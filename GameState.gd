# GameState.gd
# Simple persistent game state: currency + simple inventory (id -> count)
# Register as an AutoLoad (Project -> Project Settings -> AutoLoad) with name "GameState"

extends Node

const SAVE_FILE: String = "user://save_game.json"

# --- data ---
var currency: int = 0
var inventory: Dictionary = {}  # maps String -> int

# --- signals ---
signal currency_changed(new_value: int)
signal inventory_changed(item_id: String, new_count: int)


# --- basic API ---
func add_currency(amount: int) -> void:
	if amount == 0:
		return
	currency = max(0, currency + amount)
	emit_signal("currency_changed", currency)
	save()


func set_currency(value: int) -> void:
	currency = max(0, value)
	emit_signal("currency_changed", currency)
	save()


func spend_currency(amount: int) -> bool:
	if amount <= 0:
		return true
	if currency >= amount:
		currency -= amount
		emit_signal("currency_changed", currency)
		save()
		return true
	return false


func add_item(item_id: String, count: int = 1) -> void:
	if count <= 0:
		return
	var old_count: int = int(inventory.get(item_id, 0))
	var new_count: int = old_count + count
	inventory[item_id] = new_count
	emit_signal("inventory_changed", item_id, new_count)
	save()


func remove_item(item_id: String, count: int = 1) -> bool:
	var have: int = int(inventory.get(item_id, 0))
	if have <= 0:
		return false
	var take: int = min(have, count)
	have -= take
	if have > 0:
		inventory[item_id] = have
	else:
		inventory.erase(item_id)
	emit_signal("inventory_changed", item_id, have)
	save()
	return true


func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


# --- save / load ---
func save() -> void:
	var data: Dictionary = {
		"currency": currency,
		"inventory": inventory
	}
	# Use JSON.stringify to convert to text (Godot 4)
	var json: JSON = JSON.new()
	var json_text: String = json.stringify(data)
	var file: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file:
		file.store_string(json_text)
		file.close()
	else:
		push_error("GameState.save(): Unable to open file for writing: " + SAVE_FILE)


func load() -> void:
	if not FileAccess.file_exists(SAVE_FILE):
		# nothing to load, keep defaults
		return

	var file: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.READ)
	if not file:
		push_error("GameState.load(): Unable to open save file: " + SAVE_FILE)
		return

	var raw: String = file.get_as_text()
	file.close()

	var json: JSON = JSON.new()
	var parsed: Error = json.parse_string(raw)
	# JSON.parse_string returns a JSONParseResult-like structure; check error then use .result
	if parsed == OK and typeof(json.data) == TYPE_DICTIONARY:
		var d: Dictionary = json.data as Dictionary
		currency = int(d.get("currency", 0))

		# Safely extract inventory as a Dictionary
		var inv_variant: Variant = d.get("inventory", {})
		if typeof(inv_variant) == TYPE_DICTIONARY:
			inventory = (inv_variant as Dictionary).duplicate()
		else:
			inventory = {}

		# emit signals so UI updates after load
		emit_signal("currency_changed", currency)
		for item_id in inventory.keys():
			emit_signal("inventory_changed", item_id, int(inventory[item_id]))
	else:
		push_error("GameState.load(): Failed to parse save file or invalid format.")
