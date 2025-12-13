extends Control

signal closed  # Signal to notify when settings menu is closed

@onready var volume_slider = $Panel/VBoxContainer/VolumeSlider
@onready var fullscreen_toggle = $Panel/VBoxContainer/FullscreenToggle
@onready var resolution_dropdown = $Panel/VBoxContainer/ResolutionDropdown
@onready var credits_button = $Panel/VBoxContainer/CreditsButton
@onready var back_button = $BackButton  # BackButton is a direct child of SettingsMenu
@onready var test_sound = get_node_or_null("Panel/VBoxContainer/TestSound")  # Optional AudioStreamPlayer node

const SAVE_PATH := "user://settings.cfg"

func _ready():
	# Add resolution options
	if resolution_dropdown:
		resolution_dropdown.add_item("1280x720")
		resolution_dropdown.add_item("1920x1080")
		resolution_dropdown.add_item("2560x1440")
		resolution_dropdown.add_item("3840x2160")

	load_settings()

	# Connect UI signals with null checks
	if volume_slider:
		volume_slider.value_changed.connect(_on_volume_changed)
	if fullscreen_toggle:
		fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	if resolution_dropdown:
		resolution_dropdown.item_selected.connect(_on_resolution_selected)
	if credits_button:
		credits_button.pressed.connect(_on_credits_button_pressed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	else:
		push_warning("[SettingsMenu] Back button not found at path: $Panel/VBoxContainer/BackButton")

# --- VOLUME ---
func _on_volume_changed(value):
	if volume_slider == null:
		return

	var db = linear_to_db(value / 100.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db)
	save_settings()

	# --- TEST SOUND ---
	if test_sound and not test_sound.playing:
		test_sound.play()

# --- FULLSCREEN ---
func _on_fullscreen_toggled(pressed):
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	save_settings()

# --- RESOLUTION ---
func _on_resolution_selected(index):
	var resolution = resolution_dropdown.get_item_text(index)
	var parts = resolution.split("x")
	if parts.size() == 2:
		var width = int(parts[0])
		var height = int(parts[1])
		DisplayServer.window_set_size(Vector2i(width, height))
	save_settings()

# --- SAVE SETTINGS ---
func save_settings():
	var config = ConfigFile.new()
	if fullscreen_toggle:
		config.set_value("Display", "fullscreen", fullscreen_toggle.button_pressed)
	if resolution_dropdown:
		config.set_value("Display", "resolution", resolution_dropdown.get_selected_id())
	if volume_slider:
		config.set_value("Audio", "volume", volume_slider.value)
	config.save(SAVE_PATH)

# --- LOAD SETTINGS ---
func load_settings():
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	if err != OK:
		return

	if volume_slider and config.has_section_key("Audio", "volume"):
		volume_slider.value = config.get_value("Audio", "volume", 50)
		_on_volume_changed(volume_slider.value)

	if fullscreen_toggle and config.has_section_key("Display", "fullscreen"):
		fullscreen_toggle.button_pressed = config.get_value("Display", "fullscreen", false)
		_on_fullscreen_toggled(fullscreen_toggle.button_pressed)

	if resolution_dropdown and config.has_section_key("Display", "resolution"):
		var res_index = config.get_value("Display", "resolution", 0)
		if res_index < resolution_dropdown.item_count:
			resolution_dropdown.select(res_index)
			_on_resolution_selected(res_index)

# --- BACK BUTTON ---
func _on_back_pressed():
	print("[SettingsMenu] Back button pressed - closing overlay")
	if has_signal("closed"):
		closed.emit()  # Emit signal to close the overlay
	# Don't queue_free here - let the parent handle cleanup
	# queue_free()


func _on_credits_button_pressed() -> void:
	print("[SettingsMenu] Credits button pressed - going to credits scene")
	call_deferred("_change_to_credits")


func _change_to_credits() -> void:
	var tree = get_tree()
	if not tree:
		push_error("[SettingsMenu] Cannot access scene tree for credits!")
		return
	
	var path = "res://chapter_five/ANOTHERWORLD/credits.tscn"
	if not ResourceLoader.exists(path):
		push_error("[SettingsMenu] Credits scene not found at: " + path)
		return
	
	print("[SettingsMenu] Changing to credits scene: ", path)
	tree.change_scene_to_file(path)

func _on_back_button_pressed() -> void:
	# This is called when the TextureButton is clicked
	print("[SettingsMenu] BackButton pressed - returning to main menu")
	
	# Use call_deferred to ensure safe scene change
	call_deferred("_change_to_main_menu")

func _change_to_main_menu() -> void:
	# Safety check for scene tree
	var tree = get_tree()
	if not tree:
		push_error("[SettingsMenu] Cannot access scene tree!")
		return
	
	# Directly change scene
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
	
	print("[SettingsMenu] Changing to scene: ", path)
	tree.change_scene_to_file(path)
