extends Area2D
# Debug-friendly CheckpointArea.gd
# Attach to the Checkpoint Area2D (must have CollisionShape2D child).
# This script will create a visible debug marker/label at runtime if none are present.

@export var is_active: bool = true
@export var feedback_duration: float = 1.0
@export var persist_to_disk: bool = false
@export var debug: bool = true
@export var player_group: String = "player"

var player_in_range: Node = null
var _just_saved: bool = false

@onready var _label: Label = null
@onready var _save_message_label: Label = null
@onready var _save_message_canvas: CanvasLayer = null
@onready var _debug_canvas: CanvasLayer = null
@onready var _debug_marker: Control = null


func _ready() -> void:
	# ensure Area2D monitors bodies
	monitoring = true
	set_process(true)
	# Ensure this Area2D can see the player body on layer 4
	# Put checkpoints on their own layer (8) and detect player (4)
	collision_layer = 8
	collision_mask = 4

	# get Label child if present
	if has_node("Label"):
		_label = $Label

	# connect signals
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))

	# Basic sanity checks and warnings
	if not has_node("CollisionShape2D"):
		push_warning("Checkpoint: missing CollisionShape2D child — Area2D won't detect bodies.")
	elif not ($CollisionShape2D.shape):
		push_warning("Checkpoint: CollisionShape2D has no Shape assigned — assign a shape (Rectangle/Circle).")

	# Create save message label
	_create_save_message_label()

	# If there is no Label, create a small HUD indicator so you can see the checkpoint
	_create_debug_visuals_if_needed()

	# hide label initially (if present)
	if _label:
		_label.visible = false
		_label.text = "Press [E] to save."

	if debug:
		print("Checkpoint ready. Node:", name, "pos:", global_position, "persist_to_disk:", persist_to_disk)
		if _debug_marker:
			print("Debug marker present (visible).")
		else:
			print("No debug marker created.")


# ========== Signals ==========
func _on_body_entered(body: Node) -> void:
	if not body:
		return
	if debug:
		print("body_entered:", body.name)
	if not is_active:
		return
	
	# Check if body is a player (try multiple groups)
	var is_player: bool = body.is_in_group("player") or body.is_in_group("character")
	if not is_player:
		if debug:
			print("Entered not a player, groups:", body.get_groups())
		return

	player_in_range = body
	_just_saved = false
	if debug:
		print("Checkpoint: player entered at", global_position, "player:", body.name)

	# show label/UI or debug marker
	if _label:
		_label.visible = true
		_label.text = "Press [E] to save."
	if _debug_marker:
		_debug_marker.visible = true
	_update_mobile_interact(true)


func _on_body_exited(body: Node) -> void:
	if not body:
		return
	if body == player_in_range:
		if debug:
			print("Checkpoint: player exited")
		player_in_range = null
		_just_saved = false
		if _label:
			_label.visible = false
		if _debug_marker:
			_debug_marker.visible = false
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
	
	# Only respond to the dedicated 'interact' action so Jump (ui_accept) does not trigger saving.
	if Input.is_action_just_pressed("interact"):
		if debug:
			print("Checkpoint: interact pressed while player in range -> saving")
		if _just_saved:
			if debug:
				print("Checkpoint: saved recently; ignoring")
			return
		_save_for_player(player_in_range)


# ========== Saving logic ==========
func _save_for_player(p: Node) -> void:
	if not p:
		return
	var cp_pos: Vector2 = global_position

	# Try different player APIs in order of preference
	var saved: bool = false
	
	# Method 1: set_checkpoint method (preferred)
	if p.has_method("set_checkpoint"):
		p.set_checkpoint(cp_pos)
		saved = true
		if debug:
			print("Checkpoint: called set_checkpoint ->", cp_pos)
	
	# Method 2: last_checkpoint_position property
	elif p.has_method("get") and p.has_method("set"):
		if p.get("last_checkpoint_position") != null:
			p.set("last_checkpoint_position", cp_pos)
			saved = true
			if debug:
				print("Checkpoint: wrote last_checkpoint_position ->", cp_pos)
	
	# Method 3: respawn_position property
	elif p.get("respawn_position") != null:
		p.set("respawn_position", cp_pos)
		saved = true
		if debug:
			print("Checkpoint: wrote respawn_position ->", cp_pos)
	
	# Method 4: Try to set last_checkpoint_position directly
	else:
		p.set("last_checkpoint_position", cp_pos)
		saved = true
		if debug:
			print("Checkpoint: dynamically created last_checkpoint_position ->", cp_pos)
	
	if not saved:
		push_warning("Checkpoint: Could not save checkpoint for player: " + str(p.name))

	# feedback
	_just_saved = true
	
	# Save coin state at checkpoint - SIMPLE VERSION
	var coins_saved = 0
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		coins_saved = coin_manager.total_coins
		
		# Save coins AND which coins were collected
		print("=== CHECKPOINT: About to save", coins_saved, "coins ===")
		print("=== CHECKPOINT: Scene key:", coin_manager.current_scene_key, "===")
		
		# Call save function
		coin_manager.save_checkpoint_coins_simple(coins_saved)
		
		print("=== CHECKPOINT: Save complete! ===")
	else:
		push_warning("Checkpoint: CoinManager not found")
	
	# Hide the "Press E" prompt immediately
	if _label:
		_label.visible = false
	if _debug_marker:
		_debug_marker.visible = false
	_update_mobile_interact(false)
	
	# Show "Progress Saved!" message
	print("=== CHECKPOINT: About to show Progress Saved message ===")
	_show_save_message()

	# persist if requested
	if persist_to_disk:
		_save_to_disk(cp_pos)


# ========== Feedback helpers ==========
func _hide_label_later() -> void:
	if not is_inside_tree():
		return
	var tree = get_tree()
	if tree:
		await tree.create_timer(feedback_duration).timeout
		if _label:
			_label.visible = false
		_just_saved = false


func _flash_marker() -> void:
	if not _debug_marker or not is_inside_tree():
		return
	var orig_vis := _debug_marker.visible
	_debug_marker.visible = false
	var tree = get_tree()
	if tree:
		await tree.create_timer(feedback_duration).timeout
		_debug_marker.visible = orig_vis
		_just_saved = false


func _create_save_message_label() -> void:
	# Create a CanvasLayer so the message is always visible on screen
	_save_message_canvas = CanvasLayer.new()
	_save_message_canvas.name = "SaveMessageCanvas"
	_save_message_canvas.layer = 100  # On top of everything
	add_child(_save_message_canvas)
	
	# Create a label that will show "Progress Saved!" in the center of screen
	_save_message_label = Label.new()
	_save_message_label.name = "SaveMessageLabel"
	_save_message_label.text = "Progress Saved!"
	
	# We'll update this text dynamically to show coins saved
	
	# Style the label - VERY large, bright gold, with thick outline
	_save_message_label.add_theme_font_size_override("font_size", 48)
	_save_message_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.0))  # Bright gold
	_save_message_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	_save_message_label.add_theme_constant_override("outline_size", 8)
	
	# Center the text alignment
	_save_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# Use simple positioning - center of screen (assumes 1280x720 viewport)
	# Get viewport size
	var viewport_size = Vector2(1280, 720)  # Default from project settings
	_save_message_label.position = Vector2(viewport_size.x / 2 - 300, viewport_size.y / 3 - 30)
	_save_message_label.size = Vector2(600, 60)
	
	# Make it initially hidden
	_save_message_label.visible = false
	_save_message_label.z_index = 1000
	
	_save_message_canvas.add_child(_save_message_label)
	
	print("=== Checkpoint: Save message label CREATED ===")
	print("Label text: ", _save_message_label.text)
	print("Label position: ", _save_message_label.position)
	print("Label size: ", _save_message_label.size)
	print("Canvas layer: ", _save_message_canvas.layer)


func _show_save_message() -> void:
	print("_show_save_message called!")
	print("_save_message_label exists: ", _save_message_label != null)
	print("_save_message_canvas exists: ", _save_message_canvas != null)
	
	if not _save_message_label:
		print("ERROR: Save message label not found!")
		return
	
	# Check if we're in the tree
	if not is_inside_tree():
		print("ERROR: Checkpoint not in tree, cannot show message")
		return
	
	# Update message to show coin count
	var coins_saved = 0
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		coins_saved = coin_manager.total_coins
	
	_save_message_label.text = "Progress Saved!\n%d Coins Secured" % coins_saved
	
	print("Making message visible NOW!")
	_save_message_label.visible = true
	_save_message_label.modulate = Color(1, 1, 1, 1)  # Ensure fully opaque
	
	print("Message should be visible! Text: ", _save_message_label.text)
	print("Message position: ", _save_message_label.position)
	print("Message size: ", _save_message_label.size)
	print("Canvas layer: ", _save_message_canvas.layer)
	
	# Hide after duration - check tree exists first
	var tree = get_tree()
	if tree:
		await tree.create_timer(feedback_duration + 1.0).timeout
		if _save_message_label and is_instance_valid(_save_message_label):
			_save_message_label.visible = false
			_just_saved = false
			print("Message hidden after timer")
	else:
		print("ERROR: Tree not available for timer")


func _show_hud_message(text: String) -> void:
	# This function is no longer used - we show the message directly in CanvasLayer
	pass


# ========== Persistence ==========
func _save_to_disk(pos: Vector2) -> void:
	var f: FileAccess = FileAccess.open("user://checkpoint.save", FileAccess.ModeFlags.WRITE)
	if not f:
		push_warning("Checkpoint: cannot open user://checkpoint.save for writing")
		return
	var data := {"x": pos.x, "y": pos.y}
	var json: JSON = JSON.new()
	f.store_string(json.stringify(data))
	f.close()
	if debug:
		print("Checkpoint: persisted to disk ->", data)


# ========== Debug visual creation ==========
func _create_debug_visuals_if_needed() -> void:
	# If there is a Label child already, we won't create a debug HUD; but create a world marker if no label.
	if _label:
		# leave label to user; ensure it's on
		_label.visible = false
		return

	# create a CanvasLayer for HUD marker so we can always see it
	_debug_canvas = CanvasLayer.new()
	_debug_canvas.name = "CheckpointDebugCanvas_%s" % name
	_debug_canvas.layer = 10  # Make sure it's on top
	add_child(_debug_canvas)

	# create a small Control box centered above checkpoint for debug visibility
	var box := ColorRect.new()
	box.name = "CheckpointDebugMarker"
	box.rect_min_size = Vector2(120, 28)
	# anchors: use full-control anchors to allow rect_min_size to work as intended
	box.anchor_left = 0.0
	box.anchor_top = 0.0
	box.anchor_right = 0.0
	box.anchor_bottom = 0.0
	# Position: put near top-left so you can always see it while debugging
	box.rect_position = Vector2(10, 10)
	box.color = Color(0, 0.6, 0, 0.9)
	_debug_canvas.add_child(box)

	# add text label inside the box
	var lbl := Label.new()
	lbl.name = "DebugLabel"
	lbl.text = "Checkpoint"
	# Godot 4 properties for alignment
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.rect_min_size = box.rect_min_size
	box.add_child(lbl)

	_debug_marker = box
	_debug_marker.visible = false

	if debug:
		print("Checkpoint: created runtime debug HUD marker named '%s' (toggle visible when player enters)." % box.name)


func _update_mobile_interact(visible: bool) -> void:
	var tree := get_tree()
	if not tree:
		return
	
	# Prefer node in the 'mobile_controls' group.
	var mc = tree.get_first_node_in_group("mobile_controls")
	
	# Fallback: search by name if group not set but MobileControls exists in the scene.
	if not mc:
		mc = tree.get_root().find_child("MobileControls", true, false)
		if mc and not mc.is_in_group("mobile_controls"):
			mc.add_to_group("mobile_controls")
	
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
