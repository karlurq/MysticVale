extends Area2D

# Portal - Teleports player to another scene/map
# Press E to enter the portal

@export var target_scene: String = ""  # Path to the target scene (e.g., "res://Chap1/Scenes/Ch1_M2.tscn")
@export var target_scene_packed: PackedScene
@export var is_active: bool = true
@export var debug: bool = true
@export var player_group: String = "player"
@export var fade_duration: float = 0.5
@export var portal_unlock_condition: String = ""  # Optional: requires specific item/condition
@export var require_all_coins: bool = true  # Require all coins in scene to be collected

# Visual feedback
@export var portal_color: Color = Color(0.3, 0.6, 1.0, 0.8)  # Blue glow
@export var show_prompt: bool = true
@export var portal_label_text: String = "Next Level"  # Label displayed above portal

const LOADING_SCENE_PATH := "res://loading-screen/loading_screen.tscn"
var LoadingScreenScene: PackedScene = preload(LOADING_SCENE_PATH)

var player_in_range: Node = null
var _is_transitioning: bool = false

@onready var _label: Label = null
@onready var _portal_label: Label = null  # Persistent label above portal
@onready var _sprite: AnimatedSprite2D = null
@onready var _particles: GPUParticles2D = null

func _ready() -> void:
	# Add to portal group
	add_to_group("portals")
	
	# Ensure Area2D monitors bodies
	monitoring = true
	set_process(true)
	
	# Get Label child if present (for "Press E" prompt)
	if has_node("Label"):
		_label = $Label
		if _label:
			_label.visible = false
			_label.text = "Press [E] to enter"
	
	# Get or create PortalLabel (persistent label above portal)
	if has_node("PortalLabel"):
		_portal_label = $PortalLabel
	else:
		# Create the label if it doesn't exist
		_portal_label = Label.new()
		_portal_label.name = "PortalLabel"
		add_child(_portal_label)
		_portal_label.position = Vector2(-50, -80)  # Position above portal
		_portal_label.z_index = 100
		_portal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_portal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		
		# Style the label
		_portal_label.add_theme_color_override("font_color", Color(1, 1, 0.8, 1))  # Light yellow
		_portal_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))  # Black outline
		_portal_label.add_theme_constant_override("outline_size", 2)
	
	# Set portal label text
	if _portal_label:
		_portal_label.text = portal_label_text
		_portal_label.visible = true
	
	# Get AnimatedSprite2D child if present
	if has_node("AnimatedSprite2D"):
		_sprite = $AnimatedSprite2D
		if _sprite and _sprite.sprite_frames.has_animation("idle"):
			_sprite.play("idle")
	
	# Get GPUParticles2D child if present
	if has_node("GPUParticles2D"):
		_particles = $GPUParticles2D
	
	# Connect signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Validate target (non-fatal)
	if not _has_valid_target():
		if debug:
			push_warning("Portal: No target scene set. Set 'target_scene_packed' or 'target_scene' in the Inspector.")
		# Keep portal, but disable until set
		is_active = false
	
	# Basic sanity checks
	if not has_node("CollisionShape2D"):
		push_warning("Portal: missing CollisionShape2D child — Area2D won't detect bodies.")
	
	if debug:
		print("Portal ready at: ", global_position, " -> Target: ", _debug_target_text())

# ========== Signals ==========
func _on_body_entered(body: Node) -> void:
	if not body:
		return
	
	if debug:
		print("Portal: body_entered ->", body.name)
	
	if not is_active:
		return
	
	# Check if body is a player
	var is_player: bool = body.is_in_group("player") or body.is_in_group("character")
	if not is_player:
		if debug:
			print("Portal: Not a player, groups:", body.get_groups())
		return
	
	player_in_range = body
	
	if debug:
		print("Portal: Player entered range at", global_position)
	
	# Show prompt
	if _label and show_prompt:
		_label.visible = true
		_label.text = "Press [E] to enter"
	_update_mobile_interact(true)

func _on_body_exited(body: Node) -> void:
	if not body:
		return
	
	if body == player_in_range:
		if debug:
			print("Portal: Player exited range")
		player_in_range = null
		
		# Hide prompt
		if _label:
			_label.visible = false
		_update_mobile_interact(false)

# ========== Input loop ==========
func _process(_delta: float) -> void:
	if not is_active:
		return
	
	if not player_in_range:
		return
	
	# Check if player is still valid
	if not is_instance_valid(player_in_range):
		player_in_range = null
		return
	
	# Check for interact key press
	if Input.is_action_just_pressed("interact") and not _is_transitioning:
		_enter_portal()

# ========== Portal activation ==========
func _enter_portal() -> void:
	if not _has_valid_target():
		push_warning("Portal: Cannot enter - no valid target set")
		return
	
	# Check if all coins are collected (if required)
	if require_all_coins:
		if not _check_all_coins_collected():
			if _label:
				var progress = _get_coin_progress()
				_label.text = "Collect all coins! (" + str(progress["collected"]) + "/" + str(progress["total"]) + ")"
			if debug:
				print("Portal: Locked - not all coins collected")
			return
	
	# Check unlock condition if specified
	if not portal_unlock_condition.is_empty():
		if not _check_unlock_condition():
			if _label:
				_label.text = "Locked!"
			if debug:
				print("Portal: Locked - condition not met:", portal_unlock_condition)
			return
	
	if debug:
		print("Portal: Entering portal -> ", _debug_target_text())
	
	_is_transitioning = true
	
	# Hide prompt
	if _label:
		_label.visible = false
	_update_mobile_interact(false)
	
	# Play portal entry animation/effect
	_play_portal_effect()
	
	# Determine target path for loader if available
	var path: String = ""
	if target_scene != "" and ResourceLoader.exists(target_scene):
		path = target_scene
	elif target_scene_packed != null and String(target_scene_packed.resource_path) != "":
		path = String(target_scene_packed.resource_path)
	
	if path != "" and ResourceLoader.exists(path):
		# Use the project's loading screen
		var loader: Node = LoadingScreenScene.instantiate()
		get_tree().root.add_child(loader)
		if loader.has_method("start_loading"):
			loader.call("start_loading", path)
		else:
			# Fallback if loading script is missing
			get_tree().change_scene_to_file(path)
		return
	
	# Fallbacks when no path available (e.g. embedded PackedScene without resource_path)
	if target_scene_packed != null:
		get_tree().change_scene_to_packed(target_scene_packed)
		return
	if target_scene != "":
		get_tree().change_scene_to_file(target_scene)
		return

func _check_all_coins_collected() -> bool:
	"""Check if all coins in the current scene have been collected"""
	if not has_node("/root/CoinManager"):
		push_warning("Portal: CoinManager not found! Add it as an Autoload.")
		return true  # Allow portal if no CoinManager
	
	var coin_manager: Node = get_node("/root/CoinManager")
	if not coin_manager.has_method("is_scene_completed"):
		push_warning("Portal: CoinManager doesn't have is_scene_completed method")
		return true
	
	# Get current scene key
	var scene_key = coin_manager.current_scene_key
	if scene_key == "":
		return true  # Unknown scene, allow portal
	
	return coin_manager.is_scene_completed(scene_key)

func _get_coin_progress() -> Dictionary:
	"""Get coin collection progress for current scene"""
	if not has_node("/root/CoinManager"):
		return {"collected": 0, "total": 0}
	
	var coin_manager: Node = get_node("/root/CoinManager")
	if not coin_manager.has_method("get_scene_coin_progress"):
		return {"collected": 0, "total": 0}
	
	var scene_key = coin_manager.current_scene_key
	if scene_key == "":
		return {"collected": 0, "total": 0}
	
	return coin_manager.get_scene_coin_progress(scene_key)

func _check_unlock_condition() -> bool:
	# Check if player has required item/condition
	# This can be extended to check GameState inventory or flags
	
	# Check if GameState exists (AutoLoad)
	if has_node("/root/GameState"):
		var game_state: Node = get_node("/root/GameState")
		if game_state.has_method("get_item_count"):
			return game_state.get_item_count(portal_unlock_condition) > 0
	
	# If GameState not available, portal is unlocked by default
	return true

func _play_portal_effect() -> void:
	# Play portal animation/particles
	if _sprite and _sprite.sprite_frames.has_animation("activate"):
		_sprite.play("activate")
	
	if _particles:
		_particles.emitting = true

# Helpers
func _has_valid_target() -> bool:
	if target_scene_packed != null:
		return true
	if target_scene != "" and ResourceLoader.exists(target_scene):
		return true
	return false

func _debug_target_text() -> String:
	if target_scene_packed != null:
		var rp := String(target_scene_packed.resource_path)
		return rp if rp != "" else "[PackedScene]"
	return target_scene


func _update_mobile_interact(visible: bool) -> void:
	var mc = get_tree().get_first_node_in_group("mobile_controls")
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
