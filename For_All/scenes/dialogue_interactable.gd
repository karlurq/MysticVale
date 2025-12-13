extends CharacterBody2D

@export var speaker_name: String = "NPC"
@export var dialogue_lines: Array[String] = []
@export var face_player: bool = false  # Enable this to make NPC face the player
@export var play_dialogue_animation: bool = false  # Enable to play dialogue animation during conversation
@export var dialogue_animation: String = "dialogue"  # Animation to play during dialogue
@export var idle_animation: String = "default"  # Animation to return to after dialogue

# Dialogue box settings
@export var dialogue_background: Texture2D = null  # Optional background PNG image
@export var min_dialogue_width: float = 400.0
@export var max_dialogue_width: float = 900.0
@export var dialogue_padding: float = 80.0  # Padding around text (left/right)
@export var dialogue_padding_vertical: float = 40.0  # Padding top/bottom

# Font settings
@export var dialogue_font: Font = null  # Optional custom font
@export var dialogue_font_size: int = 25  # Font size
@export var dialogue_font_color: Color = Color.WHITE  # Text color
@export var dialogue_outline_size: int = 0  # Outline thickness (0 = no outline)
@export var dialogue_outline_color: Color = Color.BLACK  # Outline color

var player_in_range: bool = false
var dialogue_active: bool = false
var current_index: int = 0
var player_ref: Node = null

@onready var interaction_area: Area2D = $Area2D
@onready var prompt_label: Label = $Label
@onready var dialogue_ui: CanvasLayer = $Dialogue
@onready var dialogue_panel: Panel = $Dialogue/Panel
@onready var dialogue_label: RichTextLabel = $Dialogue/Panel/RichTextLabel
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var greet_audio: AudioStreamPlayer2D = $Greet if has_node("Greet") else null
@onready var dialogue_bg_texture: TextureRect = null  # Will be created if background is set

func _ready() -> void:
	print("[NPC_DEBUG] ========== ", name, " READY ==========")
	print("[NPC_DEBUG] Position:", global_position)
	
	if prompt_label:
		prompt_label.text = "Press [E] to interact"
		prompt_label.visible = false
		print("[NPC_DEBUG] Prompt label found and hidden")
	else:
		print("[NPC_DEBUG] WARNING: No prompt label!")
	
	if dialogue_ui:
		dialogue_ui.visible = false
		_setup_dialogue_background()
		_setup_dialogue_font()
		_update_mobile_interact(false)
	
	if interaction_area:
		print("[NPC_DEBUG] Area2D found")
		# Ensure Area2D collision detection is enabled
		interaction_area.collision_layer = 0  # Don't emit collision
		interaction_area.collision_mask = 2  # Detect player on layer 2
		interaction_area.monitoring = true
		interaction_area.monitorable = false
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)
		print("[NPC_DEBUG] Area2D configured - mask:", interaction_area.collision_mask, " monitoring:", interaction_area.monitoring)
		
		# Ensure CollisionShape2D is enabled
		var collision_shape = interaction_area.get_node_or_null("CollisionShape2D")
		if collision_shape:
			print("[NPC_DEBUG] CollisionShape2D found - disabled:", collision_shape.disabled, " shape:", collision_shape.shape)
			if collision_shape.disabled:
				collision_shape.disabled = false
				print("[NPC_DEBUG] Enabled CollisionShape2D")
		else:
			print("[NPC_DEBUG] ERROR: No CollisionShape2D in Area2D!")
	else:
		print("[NPC_DEBUG] ERROR: No Area2D found!")
	
	print("[NPC_DEBUG] =====================================")

func _setup_dialogue_background() -> void:
	# If a background texture is provided, create a TextureRect for it
	if dialogue_background and dialogue_panel:
		# Check if TextureRect already exists
		if dialogue_panel.has_node("DialogueBG"):
			dialogue_bg_texture = dialogue_panel.get_node("DialogueBG")
		else:
			# Create new TextureRect
			dialogue_bg_texture = TextureRect.new()
			dialogue_bg_texture.name = "DialogueBG"
			dialogue_bg_texture.texture = dialogue_background
			dialogue_bg_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			dialogue_bg_texture.stretch_mode = TextureRect.STRETCH_SCALE
			dialogue_bg_texture.z_index = -1  # Behind text
			dialogue_panel.add_child(dialogue_bg_texture)
			dialogue_panel.move_child(dialogue_bg_texture, 0)  # Move to back
		
		# Hide the default Panel style if using custom background
		if dialogue_panel.get_theme_stylebox("panel"):
			var empty_style := StyleBoxEmpty.new()
			dialogue_panel.add_theme_stylebox_override("panel", empty_style)

func _setup_dialogue_font() -> void:
	if not dialogue_label:
		return
	
	# Enable text wrapping for proper content sizing
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.fit_content = true
	dialogue_label.scroll_active = false
	dialogue_label.clip_contents = false
	
	# Set initial size constraints with horizontal padding
	var text_width = max_dialogue_width - (dialogue_padding * 2)
	dialogue_label.custom_minimum_size = Vector2(text_width, 0)
	
	# Apply custom font if provided
	if dialogue_font:
		dialogue_label.add_theme_font_override("normal_font", dialogue_font)
	
	# Apply font size
	if dialogue_font_size > 0:
		dialogue_label.add_theme_font_size_override("normal_font_size", dialogue_font_size)
	
	# Apply font color
	dialogue_label.add_theme_color_override("default_color", dialogue_font_color)
	
	# Apply outline if size > 0
	if dialogue_outline_size > 0:
		dialogue_label.add_theme_constant_override("outline_size", dialogue_outline_size)
		dialogue_label.add_theme_color_override("font_outline_color", dialogue_outline_color)

func _process(_delta: float) -> void:
	# MANUAL DISTANCE CHECK - Fallback if Area2D signals fail
	var players = get_tree().get_nodes_in_group("player")
	
	# Debug when E is pressed
	if Input.is_action_just_pressed("interact"):
		print("[NPC_DEBUG] ", name, " - E pressed! players found:", players.size(), " player_in_range:", player_in_range, " dialogue_active:", dialogue_active)
		if players.size() > 0:
			var player = players[0]
			var distance = global_position.distance_to(player.global_position)
			print("[NPC_DEBUG] ", name, " - Distance to player:", distance)
	
	if players.size() > 0:
		var player = players[0]
		var distance = global_position.distance_to(player.global_position)
		
		# Use larger radius for manual check (150 pixels)
		if distance < 150:
			if not player_in_range:
				player_in_range = true
				player_ref = player
				if prompt_label:
					prompt_label.visible = true
				_update_mobile_interact(true)
				print("[NPC_DEBUG] ", name, " - Player entered range! Distance:", distance)
		else:
			if player_in_range:
				player_in_range = false
				player_ref = null
				if prompt_label:
					prompt_label.visible = false
				_update_mobile_interact(false)
				print("[NPC_DEBUG] ", name, " - Player left range. Distance:", distance)
	
	# Face the player if enabled and player is in range
	if face_player and player_in_range and player_ref and sprite:
		_face_toward_player()
	
	# Handle interaction input (E key)
	if player_in_range and Input.is_action_just_pressed("interact"):
		if not dialogue_active:
			print("[NPC_DEBUG] ", name, " - Starting dialogue")
			_start_dialogue()
		else:
			print("[NPC_DEBUG] ", name, " - Advancing dialogue")
			_advance_dialogue()

func _face_toward_player() -> void:
	if not player_ref or not sprite:
		return
	
	var direction_to_player: float = (player_ref.global_position - global_position).x
	
	# Flip sprite based on player position
	if direction_to_player < 0:
		sprite.flip_h = true  # Face left
	elif direction_to_player > 0:
		sprite.flip_h = false  # Face right

func _on_body_entered(body: Node) -> void:
	print("[NPC_DEBUG] ", name, " - Body entered Area2D: ", body.name, " Groups:", body.get_groups())
	if body.is_in_group("player") or body.is_in_group("character"):
		player_in_range = true
		player_ref = body  # Store reference to player
		if prompt_label:
			prompt_label.visible = true
		print("[NPC_DEBUG] ", name, " - Player detected via Area2D!")

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player_in_range = false
		player_ref = null  # Clear reference when player leaves
		if prompt_label:
			prompt_label.visible = false

func _start_dialogue() -> void:
	dialogue_active = true
	current_index = 0
	if dialogue_ui:
		dialogue_ui.visible = true
	
	# Play greeting audio if available
	if greet_audio and greet_audio.stream:
		greet_audio.play()
	
	# Play dialogue animation if enabled
	if play_dialogue_animation and sprite and sprite.sprite_frames.has_animation(dialogue_animation):
		sprite.play(dialogue_animation)
	
	_show_current_line()

func _advance_dialogue() -> void:
	current_index += 1
	if current_index >= dialogue_lines.size():
		_end_dialogue()
		return
	_show_current_line()

func _show_current_line() -> void:
	if not dialogue_label:
		return
	var line: String = dialogue_lines[current_index] if current_index < dialogue_lines.size() else ""
	dialogue_label.text = speaker_name + ":\n" + line
	
	# Auto-resize dialogue box based on text length
	_resize_dialogue_box()

func _resize_dialogue_box() -> void:
	if not dialogue_label or not dialogue_panel:
		return
	
	# Use call_deferred to ensure proper sizing after text update
	call_deferred("_do_resize")

func _do_resize() -> void:
	if not dialogue_label or not dialogue_panel:
		return
	
	# Set the box width
	var box_width: float = max_dialogue_width
	
	# Temporarily set label size to calculate wrapped text height
	dialogue_label.custom_minimum_size = Vector2(box_width - dialogue_padding * 2, 0)
	dialogue_label.size = Vector2(box_width - dialogue_padding * 2, 0)
	
	# Force update the label
	dialogue_label.reset_size()
	
	# Get the size of the text content after wrapping
	var content_height: float = dialogue_label.get_content_height()
	
	# Add vertical padding to the height (with a minimum height)
	var box_height: float = max(content_height + dialogue_padding_vertical * 2, 140.0)
	
	# Resize the panel (centered on screen)
	dialogue_panel.offset_left = -box_width / 2
	dialogue_panel.offset_right = box_width / 2
	dialogue_panel.offset_top = 100.0  # Fixed position below center
	dialogue_panel.offset_bottom = 100.0 + box_height
	
	# Set panel custom minimum size
	dialogue_panel.custom_minimum_size = Vector2(box_width, box_height)
	
	# Resize the background texture if it exists
	if dialogue_bg_texture:
		dialogue_bg_texture.size = Vector2(box_width, box_height)
		dialogue_bg_texture.position = Vector2(0, 0)
	
	# Update text label positioning with separate horizontal and vertical padding
	dialogue_label.offset_left = dialogue_padding
	dialogue_label.offset_top = dialogue_padding_vertical
	dialogue_label.offset_right = -dialogue_padding
	dialogue_label.offset_bottom = -dialogue_padding_vertical

func _end_dialogue() -> void:
	dialogue_active = false
	if dialogue_ui:
		dialogue_ui.visible = false
	
	# Return to idle animation
	if sprite and sprite.sprite_frames.has_animation(idle_animation):
		sprite.play(idle_animation)
	
	# After dialogue ends, keep interact button state based on whether player is still in range
	if not player_in_range:
		_update_mobile_interact(false)


func _update_mobile_interact(visible: bool) -> void:
	var mc = get_tree().get_first_node_in_group("mobile_controls")
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
