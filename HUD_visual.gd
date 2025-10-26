extends CanvasLayer

# Visual HUD with nodes you can arrange in the editor

@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var coin_icon: AnimatedSprite2D = $CoinIcon
@onready var coin_label: Label = $CoinLabel
@onready var quest_label: Label = $QuestLabel
@onready var message_label: Label = null

@export var coin_icon_texture: Texture2D  # Drag your coin sprite here in the inspector

var _message_timer: float = 0.0
var _message_duration: float = 2.0

# Quest texts for each chapter/world
var quest_texts: Dictionary = {
	"ch1m1": "Quest: Collect all coins to open the portal.\nDefeat enemies and find your way out.",
	"ch1m2": "Quest: Collect all coins to open the portal.\nClear the path ahead and escape.",
	"ch4m1": "Quest: Collect all coins to open the portal.\nSurvive the beach and its dangers.",
	"ch4m2": "Quest: Escape the dungeon depths.\nCollect all coins to unlock the way forward.",
	"dungeonprincess": "Quest: Defeat the boss and all the enemies.\nThis is your final battle.",
	"chapfive": "Quest: Escape the otherworld dungeon.\nCollect every coin to break free from this place.",
	"map_boss": "Quest: Collect all coins to open the portal.\nDefeat enemies and find your way out.",
	"town": "Quest: Look for the townspeople and find the Guide.\nShe may hold the answers you seek.",
	"chapter1": "Quest: Escape the dungeon and find the light.\nCollect coins to unlock your path to freedom.",
	"chapter2": "Quest: Journey through the forest realm.\nGather coins to open the ancient gate ahead.",
	"chapter3": "Quest: Seek the Guide in the mysterious lands.\nCollect coins to reveal the way forward.",
	"chapter4": "Quest: Brave the frozen peaks and dark caverns.\nGather coins to unlock the mountain passage.",
	"chapter5": "Quest: Face the final trial in the otherworld.\nCollect every coin to break the seal.",
	"default": "Quest: Collect every coin hidden across the land.\nOnly then will the ancient portal open once more."
}

func _ready() -> void:
	print("[HUD] Initializing...")
	
	# Add to hud group for easy discovery
	add_to_group("hud")
	
	# Update quest text based on current chapter
	_update_quest_text()
	
	# Create message label if it doesn't exist
	_create_message_label()
	
	# Style health bar (red)
	var health_fill = StyleBoxFlat.new()
	health_fill.bg_color = Color(0.8, 0.2, 0.2)  # Red
	health_fill.set_content_margin_all(0)
	health_bar.add_theme_stylebox_override("fill", health_fill)
	
	var health_bg = StyleBoxFlat.new()
	health_bg.bg_color = Color(0.2, 0.2, 0.2)  # Dark gray
	health_bg.set_content_margin_all(0)
	health_bg.border_width_left = 1
	health_bg.border_width_right = 1
	health_bg.border_width_top = 1
	health_bg.border_width_bottom = 1
	health_bg.border_color = Color(0.0, 0.0, 0.0)  # Black border
	health_bar.add_theme_stylebox_override("background", health_bg)
	
	# Style stamina bar (blue)
	var stamina_fill = StyleBoxFlat.new()
	stamina_fill.bg_color = Color(0.2, 0.6, 0.9)  # Blue
	stamina_fill.set_content_margin_all(0)
	stamina_bar.add_theme_stylebox_override("fill", stamina_fill)
	
	var stamina_bg = StyleBoxFlat.new()
	stamina_bg.bg_color = Color(0.2, 0.2, 0.2)  # Dark gray
	stamina_bg.set_content_margin_all(0)
	stamina_bg.border_width_left = 1
	stamina_bg.border_width_right = 1
	stamina_bg.border_width_top = 1
	stamina_bg.border_width_bottom = 1
	stamina_bg.border_color = Color(0.0, 0.0, 0.0)  # Black border
	stamina_bar.add_theme_stylebox_override("background", stamina_bg)
	
	# Style coin label (gold color)
	coin_label.add_theme_font_size_override("font_size", 16)
	coin_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.0))
	
	# Setup coin animation
	if coin_icon_texture:
		var sprite_frames = SpriteFrames.new()
		sprite_frames.add_animation("spin")
		
		# Create 4 frames from the coin sprite sheet (16x16 each)
		for i in range(4):
			var atlas = AtlasTexture.new()
			atlas.atlas = coin_icon_texture
			atlas.region = Rect2(i * 16, 0, 16, 16)
			sprite_frames.add_frame("spin", atlas)
		
		sprite_frames.set_animation_speed("spin", 8.0)
		sprite_frames.set_animation_loop("spin", true)
		
		coin_icon.sprite_frames = sprite_frames
		coin_icon.play("spin")
	
	# Connect to player and coin manager
	call_deferred("_connect_to_player")
	call_deferred("_connect_to_coin_manager")
	
	print("[HUD] Ready!")

func _connect_to_player() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		print("[HUD] Found player, connecting signals")
		if player.has_signal("health_changed"):
			player.health_changed.connect(_on_health_changed)
		if player.has_signal("stamina_changed"):
			player.stamina_changed.connect(_on_stamina_changed)
		
		# Get initial values
		if "current_hits" in player and "max_hits" in player:
			health_bar.max_value = player.max_hits
			health_bar.value = player.current_hits
		if "current_stamina_uses" in player and "max_stamina_uses" in player:
			stamina_bar.max_value = player.max_stamina_uses
			stamina_bar.value = player.current_stamina_uses
	else:
		push_warning("[HUD] Player not found, retrying...")
		await get_tree().create_timer(0.5).timeout
		_connect_to_player()

func _connect_to_coin_manager() -> void:
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		print("[HUD] Found CoinManager")
		coin_manager.coins_changed.connect(_on_coins_changed)
		coin_manager.scene_coins_changed.connect(_on_scene_coins_changed)
		# Get initial value
		_update_coin_display()
	else:
		print("[HUD] CoinManager not found")

func _on_health_changed(current_health: int, max_health: int) -> void:
	# Convert percentage to hits (5-hit system)
	var current_hits = current_health / 20
	var max_hits = max_health / 20
	
	health_bar.max_value = max_hits
	health_bar.value = current_hits
	print("[HUD] Health bar: ", current_hits, "/", max_hits)

func _on_stamina_changed(current_stamina: int, max_stamina: int) -> void:
	# Convert percentage to uses (5-use system)
	var current_uses = current_stamina / 20
	var max_uses = max_stamina / 20
	
	stamina_bar.max_value = max_uses
	stamina_bar.value = current_uses
	print("[HUD] Stamina bar: ", current_uses, "/", max_uses)

func _on_coins_changed(new_amount: int) -> void:
	# Update display when total coins change
	_update_coin_display()

func _on_scene_coins_changed(scene_name: String, collected: int, total: int) -> void:
	# Update display when scene-specific coins change
	_update_coin_display()

func _update_coin_display() -> void:
	if not has_node("/root/CoinManager"):
		coin_label.text = "0"
		return
	
	var coin_manager = get_node("/root/CoinManager")
	var scene_key = coin_manager.current_scene_key
	
	if scene_key == "":
		# No scene detected, show total coins only
		coin_label.text = "%d" % coin_manager.get_coins()
		return
	
	# Get scene-specific progress
	var progress = coin_manager.get_scene_coin_progress(scene_key)
	var collected = progress["collected"]
	var total = progress["total"]
	
	if total == 0:
		# Scene has no coins, show total coins collected overall
		coin_label.text = "%d" % coin_manager.get_coins()
	else:
		# Scene has coins, show progress format: collected/total
		coin_label.text = "%d/%d" % [collected, total]

func _create_message_label() -> void:
	# Create a centered message label for temporary messages
	message_label = Label.new()
	message_label.name = "MessageLabel"
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 32)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))  # Gold color
	message_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	message_label.add_theme_constant_override("outline_size", 6)
	
	# Position it in the center of the screen for maximum visibility
	message_label.anchor_left = 0.0
	message_label.anchor_right = 1.0
	message_label.anchor_top = 0.3
	message_label.anchor_bottom = 0.3
	message_label.offset_left = 0
	message_label.offset_right = 0
	message_label.offset_top = -30
	message_label.offset_bottom = 30
	
	# Make sure it's on top of everything
	message_label.z_index = 100
	message_label.visible = false
	add_child(message_label)
	
	print("[HUD] Message label created successfully")

func show_message(text: String, duration: float = 2.0) -> void:
	print("[HUD] show_message called with: ", text, " for ", duration, " seconds")
	
	if not message_label:
		print("[HUD] ERROR: message_label is null!")
		return
	
	message_label.text = text
	message_label.visible = true
	_message_duration = duration
	_message_timer = duration
	
	print("[HUD] Message displayed: ", text)

func _process(delta: float) -> void:
	if _message_timer > 0:
		_message_timer -= delta
		if _message_timer <= 0 and message_label:
			message_label.visible = false

func _detect_chapter() -> String:
	# Get the current scene path and determine which chapter it belongs to
	var current_scene = get_tree().current_scene
	if not current_scene:
		return "default"
	
	var scene_path = current_scene.scene_file_path.to_lower()
	
	# Check for specific scene names first (most specific to least specific)
	if "dungeonprincess" in scene_path:
		return "dungeonprincess"
	elif "map_boss" in scene_path:
		return "map_boss"
	elif "ch1_m1" in scene_path or "ch1m1" in scene_path:
		return "ch1m1"
	elif "ch1_m2" in scene_path or "ch1m2" in scene_path:
		return "ch1m2"
	elif "ch4m1" in scene_path or "ch4_m1" in scene_path:
		return "ch4m1"
	elif "ch4m2" in scene_path or "ch4_m2" in scene_path:
		return "ch4m2"
	elif "chapfive" in scene_path or "chapter_five" in scene_path:
		return "chapfive"
	elif "map_town" in scene_path or "town" in scene_path:
		return "town"
	
	# Check which chapter folder the scene is in (general fallback)
	if "chap1" in scene_path or "ch1" in scene_path:
		return "chapter1"
	elif "ch-2" in scene_path or "ch2" in scene_path or "chapter_two" in scene_path or "chaptertwo" in scene_path:
		return "chapter2"
	elif "ch-3" in scene_path or "ch3" in scene_path or "chapter_three" in scene_path or "chapterthree" in scene_path:
		return "chapter3"
	elif "ch-4" in scene_path or "ch4" in scene_path or "chapter_four" in scene_path or "chapterfour" in scene_path:
		return "chapter4"
	elif "ch5" in scene_path or "chapterfive" in scene_path:
		return "chapter5"
	else:
		return "default"

func _update_quest_text() -> void:
	if not quest_label:
		print("[HUD] Quest label not found!")
		return
	
	var chapter = _detect_chapter()
	var quest_text = quest_texts.get(chapter, quest_texts["default"])
	quest_label.text = quest_text
	
	print("[HUD] Quest text updated for: ", chapter)
