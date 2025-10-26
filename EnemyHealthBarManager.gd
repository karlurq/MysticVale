extends Node

# Automatically adds health bars to all enemies in the scene
# Add this as an AutoLoad in Project Settings

const HEALTH_BAR_SCENE = preload("res://EnemyHealthBar.tscn")

@export var auto_add_to_enemies: bool = true
@export var default_offset_y: float = -40.0
@export var show_on_damage_only: bool = true

func _ready() -> void:
	# Wait for the scene to be fully loaded
	await get_tree().process_frame
	
	if auto_add_to_enemies:
		add_health_bars_to_all_enemies()

func add_health_bars_to_all_enemies() -> void:
	"""Adds health bars to all nodes in the 'enemies' group"""
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	for enemy in enemies:
		add_health_bar_to_enemy(enemy)

func add_health_bar_to_enemy(enemy: Node) -> void:
	"""Adds a health bar to a specific enemy if it doesn't have one"""
	if not enemy:
		return
	
	# Check if enemy already has a health bar
	if enemy.has_node("EnemyHealthBar"):
		return
	
	# Check if enemy has health variables
	if not "current_health" in enemy or not "max_health" in enemy:
		push_warning("Enemy %s doesn't have health variables, skipping health bar" % enemy.name)
		return
	
	# Create health bar instance
	var health_bar = HEALTH_BAR_SCENE.instantiate()
	health_bar.name = "EnemyHealthBar"
	health_bar.offset_y = default_offset_y
	health_bar.show_on_damage_only = show_on_damage_only
	
	# Add as child of enemy
	enemy.add_child(health_bar)
	
	print("[HealthBarManager] Added health bar to: %s" % enemy.name)

