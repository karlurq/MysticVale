extends Node

# Singleton to manage coin collection across all scenes
# Add this to Project Settings -> Autoload as "CoinManager"

signal coins_changed(new_amount: int)
signal scene_coins_changed(scene_name: String, collected: int, total: int)
signal scene_completed(scene_name: String)

var total_coins: int = 0

# Track coins per scene
var scene_coin_data: Dictionary = {
	"ch1m1": {"total": 0, "collected": 0},
	"ch1m2": {"total": 0, "collected": 0},
	"maptown": {"total": 0, "collected": 0},
	"mapboss": {"total": 0, "collected": 0},
	"ch4m1": {"total": 0, "collected": 0},
	"ch4m2": {"total": 0, "collected": 0},
	"chapfive": {"total": 0, "collected": 0}
}

var current_scene_key: String = ""

# Track which specific coins were collected at last checkpoint
var checkpoint_collected_coins: Dictionary = {}  # scene_key -> Array of coin IDs
var checkpoint_collected_positions: Dictionary = {}  # scene_key -> Array of coin positions (backup)
var checkpoint_total_coins: Dictionary = {}  # scene_key -> total coin count at checkpoint

func _ready():
	print("[CoinManager] Ready! Starting coins:", total_coins)
	# Connect to scene changes to track current scene
	get_tree().tree_changed.connect(_on_tree_changed)
	_detect_current_scene()

func _on_tree_changed() -> void:
	_detect_current_scene()

func _detect_current_scene() -> void:
	var tree = get_tree()
	if not tree or not tree.current_scene:
		return
	
	var scene_path: String = tree.current_scene.scene_file_path
	var old_scene: String = current_scene_key
	
	# Map scene paths to keys
	if "Ch1_M1" in scene_path:
		current_scene_key = "ch1m1"
	elif "Ch1_M2" in scene_path:
		current_scene_key = "ch1m2"
	elif "Map_Town" in scene_path:
		current_scene_key = "maptown"
	elif "Map_Boss" in scene_path:
		current_scene_key = "mapboss"
	elif "ch4m1" in scene_path:
		current_scene_key = "ch4m1"
	elif "ch4m2" in scene_path:
		current_scene_key = "ch4m2"
	elif "chapfive" in scene_path:
		current_scene_key = "chapfive"
	else:
		current_scene_key = ""
	
	if current_scene_key != "" and old_scene != current_scene_key:
		print("[CoinManager] Scene changed to:", current_scene_key)
		# Count coins in the new scene
		call_deferred("_count_coins_in_scene")

func _count_coins_in_scene() -> void:
	if current_scene_key == "":
		return
	
	var tree = get_tree()
	if not tree:
		return
	
	# Count all coin instances in the current scene
	var coins = tree.get_nodes_in_group("coins")
	var total = coins.size()
	
	if scene_coin_data.has(current_scene_key):
		# Only update total if it's higher (in case we're reloading the scene)
		if total > scene_coin_data[current_scene_key]["total"]:
			scene_coin_data[current_scene_key]["total"] = total
		print("[CoinManager] Scene", current_scene_key, "has", scene_coin_data[current_scene_key]["total"], "coins, collected:", scene_coin_data[current_scene_key]["collected"])

func add_coins(amount: int) -> void:
	total_coins += amount
	print("[CoinManager] Added", amount, "coins. Total:", total_coins)
	coins_changed.emit(total_coins)
	
	# Track scene-specific collection
	if current_scene_key != "" and scene_coin_data.has(current_scene_key):
		scene_coin_data[current_scene_key]["collected"] += amount
		var collected = scene_coin_data[current_scene_key]["collected"]
		var total = scene_coin_data[current_scene_key]["total"]
		print("[CoinManager] Scene", current_scene_key, "progress:", collected, "/", total)
		scene_coins_changed.emit(current_scene_key, collected, total)
		
		# Check if scene is completed
		if collected >= total and total > 0:
			print("[CoinManager] ✓ Scene", current_scene_key, "completed! All coins collected!")
			scene_completed.emit(current_scene_key)

func remove_coins(amount: int) -> bool:
	if total_coins >= amount:
		total_coins -= amount
		print("[CoinManager] Removed", amount, "coins. Total:", total_coins)
		coins_changed.emit(total_coins)
		return true
	return false

func get_coins() -> int:
	return total_coins

func is_scene_completed(scene_key: String) -> bool:
	"""Check if all coins in a specific scene have been collected"""
	if not scene_coin_data.has(scene_key):
		return true  # Unknown scene = no coins required
	
	var data = scene_coin_data[scene_key]
	if data["total"] == 0:
		return true  # No coins in scene
	
	return data["collected"] >= data["total"]

func get_scene_coin_progress(scene_key: String) -> Dictionary:
	"""Get coin collection progress for a scene"""
	if scene_coin_data.has(scene_key):
		return scene_coin_data[scene_key].duplicate()
	return {"total": 0, "collected": 0}

func reset_coins() -> void:
	total_coins = 0
	coins_changed.emit(total_coins)
	print("[CoinManager] Coins reset to 0")

func reset_all_progress() -> void:
	"""Completely reset all coin progress (for restart button)"""
	total_coins = 0
	coins_changed.emit(total_coins)
	
	# Clear all scene progress
	for key in scene_coin_data.keys():
		scene_coin_data[key]["collected"] = 0
		scene_coin_data[key]["total"] = 0
	
	# Clear all checkpoint data
	checkpoint_collected_coins.clear()
	checkpoint_collected_positions.clear()
	checkpoint_total_coins.clear()
	
	print("[CoinManager] All progress reset (coins, scenes, checkpoints)")

func reset_scene_progress() -> void:
	"""Reset all scene coin progress"""
	for key in scene_coin_data.keys():
		scene_coin_data[key]["collected"] = 0
		scene_coin_data[key]["total"] = 0
	print("[CoinManager] Scene progress reset")

func save_checkpoint_coins_simple(coin_count: int) -> void:
	"""Simple version - just save the coin count"""
	if current_scene_key == "":
		print("[CoinManager] ERROR: Cannot save, no scene key!")
		return
	
	checkpoint_total_coins[current_scene_key] = coin_count
	print("[CoinManager] ✓✓✓ SAVED", coin_count, "coins for scene:", current_scene_key)
	print("[CoinManager] ✓✓✓ Checkpoint dict now contains:", checkpoint_total_coins)
	
	# Also save which coins were collected
	save_checkpoint_state()

func save_checkpoint_state() -> void:
	"""Save which coins have been collected at checkpoint (these stay collected on respawn)"""
	print("[CoinManager] === SAVING CHECKPOINT ===")
	print("[CoinManager] Current scene key:", current_scene_key)
	print("[CoinManager] Current total_coins:", total_coins)
	
	if current_scene_key == "":
		print("[CoinManager] ERROR: No scene key, cannot save checkpoint!")
		return
	
	# Find all currently collected (hidden) coins in the scene
	var tree = get_tree()
	if not tree:
		print("[CoinManager] ERROR: No scene tree!")
		return
	
	var all_coins = tree.get_nodes_in_group("coins")
	var collected_ids = []
	var collected_positions = []
	
	print("[CoinManager] Found", all_coins.size(), "total coins in scene")
	
	for coin in all_coins:
		if coin.has_method("is_collected") and coin.is_collected():
			var coin_id = coin.get_instance_id()
			var coin_pos = coin.global_position
			collected_ids.append(coin_id)
			collected_positions.append(coin_pos)
			print("[CoinManager]   - Collected coin at position:", coin_pos)
	
	checkpoint_collected_coins[current_scene_key] = collected_ids
	checkpoint_collected_positions[current_scene_key] = collected_positions
	checkpoint_total_coins[current_scene_key] = total_coins
	
	print("[CoinManager] ✓ Checkpoint saved for scene:", current_scene_key)
	print("[CoinManager] ✓ Saved", collected_ids.size(), "collected coins (by ID)")
	print("[CoinManager] ✓ Saved", collected_positions.size(), "collected coins (by position)")
	print("[CoinManager] ✓ Saved total coin count:", total_coins)
	print("[CoinManager] ✓ checkpoint_total_coins dict:", checkpoint_total_coins)
	print("[CoinManager] === CHECKPOINT SAVE COMPLETE ===")

func get_checkpoint_collected_coins() -> Array:
	"""Get the list of coin IDs that were collected at the last checkpoint"""
	if current_scene_key != "" and checkpoint_collected_coins.has(current_scene_key):
		return checkpoint_collected_coins[current_scene_key]
	return []

func get_checkpoint_collected_positions() -> Array:
	"""Get the list of coin positions that were collected at the last checkpoint"""
	if current_scene_key != "" and checkpoint_collected_positions.has(current_scene_key):
		return checkpoint_collected_positions[current_scene_key]
	return []

func reset_current_scene_coins() -> void:
	"""Reset only coins collected AFTER the last checkpoint (for respawn)"""
	if current_scene_key == "":
		print("[CoinManager] ERROR: No current scene key, cannot reset")
		return
	
	print("[CoinManager] === RESETTING COINS ON RESPAWN ===")
	print("[CoinManager] Current scene:", current_scene_key)
	print("[CoinManager] Checkpoint data exists:", checkpoint_total_coins.has(current_scene_key))
	
	# Get how many coins were collected at checkpoint
	var checkpoint_ids = get_checkpoint_collected_coins()
	var checkpoint_count = checkpoint_ids.size()
	
	print("[CoinManager] Checkpoint had", checkpoint_count, "coins collected")
	
	# Reset the scene collected count to checkpoint level
	if scene_coin_data.has(current_scene_key):
		scene_coin_data[current_scene_key]["collected"] = checkpoint_count
		print("[CoinManager] Reset scene collected count to:", checkpoint_count)
	
	# Reset total coins to what it was at checkpoint
	if checkpoint_total_coins.has(current_scene_key):
		var checkpoint_value = checkpoint_total_coins[current_scene_key]
		total_coins = checkpoint_value
		coins_changed.emit(total_coins)
		print("[CoinManager] ✓ Reset total coins to checkpoint value:", total_coins)
	else:
		# No checkpoint saved yet, reset to 0
		total_coins = 0
		coins_changed.emit(total_coins)
		print("[CoinManager] ⚠ No checkpoint found, reset total coins to 0")
	
	print("[CoinManager] === RESET COMPLETE - Total coins now:", total_coins, " ===")

func set_coins(amount: int) -> void:
	total_coins = amount
	coins_changed.emit(total_coins)
	print("[CoinManager] Coins set to:", total_coins)
