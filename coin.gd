extends Area2D

@export var coin_value: int = 1
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collect_sfx: AudioStreamPlayer2D = null

var collected := false

func _ready():
	add_to_group("coins")
	
	# Set up collision layers
	collision_layer = 8  # Coins on layer 8
	# Detect player body on layer 4 (player was moved off layer 1 for enemy collisions)
	collision_mask = 4
	
	# Connect to player detection
	body_entered.connect(_on_body_entered)
	
	# Play animation
	if sprite:
		sprite.play("default")
	
	# Check for collect sound
	if has_node("CollectSFX"):
		collect_sfx = $CollectSFX

func _on_body_entered(body: Node) -> void:
	if collected:
		return
	
	print("[Coin] Body entered:", body.name, " Groups:", body.get_groups())
	
	# Check if player collected the coin
	if body.is_in_group("player") or body.is_in_group("character"):
		print("[Coin] Player detected! Collecting...")
		collect()
	else:
		print("[Coin] Not a player, ignoring")

func collect() -> void:
	if collected:
		print("[Coin] Already collected, ignoring")
		return
	
	collected = true
	print("[Coin] ✓ Collected! Value:", coin_value)
	
	# Add to global coin counter
	print("[Coin] Looking for CoinManager...")
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		print("[Coin] ✓ CoinManager found! Adding", coin_value, "coins")
		coin_manager.add_coins(coin_value)
		print("[Coin] Total coins now:", coin_manager.get_coins())
	else:
		push_warning("[Coin] ✗ CoinManager not found! Did you add it as an Autoload?")
	
	# Hide sprite and disable collision (but DON'T destroy the node)
	if sprite:
		sprite.visible = false
	monitoring = false
	monitorable = false
	
	# Play collect sound (if exists, it will play in the background)
	if collect_sfx:
		collect_sfx.play()
	
	# Store in hidden state - DON'T call queue_free()
	# This allows the coin to be restored on respawn
	print("[Coin] Hidden (not destroyed) - can be restored on respawn")

func is_collected() -> bool:
	"""Check if this coin is currently collected"""
	return collected

func restore() -> void:
	"""Restore the coin to its original state (called on player respawn)"""
	# Check if this coin was collected at the last checkpoint
	# If so, it should stay collected
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		
		# Try matching by instance ID first
		var checkpoint_coins = coin_manager.get_checkpoint_collected_coins()
		var my_id = get_instance_id()
		
		if my_id in checkpoint_coins:
			print("[Coin] This coin (ID:", my_id, ") was collected at checkpoint - staying collected")
			return  # Don't restore this coin
		
		# Fallback: Try matching by position (more reliable across scene reloads)
		var checkpoint_positions = coin_manager.get_checkpoint_collected_positions()
		var my_pos = global_position
		
		for pos in checkpoint_positions:
			# Check if positions are very close (within 5 pixels)
			if my_pos.distance_to(pos) < 5.0:
				print("[Coin] This coin at position", my_pos, "was collected at checkpoint - staying collected")
				return  # Don't restore this coin
	
	print("[Coin] Restoring coin at position:", global_position)
	collected = false
	
	# Show sprite and enable collision
	if sprite:
		sprite.visible = true
	monitoring = true
	monitorable = true
	
	# Restart animation
	if sprite:
		sprite.play("default")
	
	print("[Coin] ✓ Coin restored!")

