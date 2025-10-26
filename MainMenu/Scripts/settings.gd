extends Node2D

const SETTINGS_MENU_PATH: String = "res://MainMenu/settings_menu/SettingsMenu.tscn"

@onready var volume_slider: HSlider = get_node_or_null("VBoxContainer/VolumeSlider")
@onready var fullscreen_checkbox: CheckBox = get_node_or_null("VBoxContainer/FullscreenCheckBox")

var settings_menu_overlay: Control = null

func _ready() -> void:
	# Load saved settings
	load_settings()
	
	# Connect signals
	if volume_slider:
		volume_slider.value_changed.connect(_on_volume_changed)
	if fullscreen_checkbox:
		fullscreen_checkbox.toggled.connect(_on_fullscreen_toggled)
	
	# Automatically show the SettingsMenu overlay
	_show_settings_overlay()

func load_settings() -> void:
	# Load volume setting
	var volume = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	if volume_slider:
		volume_slider.value = db_to_linear(volume)
	
	# Load fullscreen setting
	if fullscreen_checkbox:
		fullscreen_checkbox.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

func _on_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))

func _on_fullscreen_toggled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _show_settings_overlay() -> void:
	# Load and instantiate the SettingsMenu overlay
	var settings_scene: PackedScene = load(SETTINGS_MENU_PATH)
	if settings_scene:
		settings_menu_overlay = settings_scene.instantiate()
		
		# Create a CanvasLayer to ensure it's always on top
		var canvas_layer := CanvasLayer.new()
		canvas_layer.layer = 100  # High layer number to be on top
		add_child(canvas_layer)
		canvas_layer.add_child(settings_menu_overlay)
		
		# Connect the closed signal to go back to main menu
		if settings_menu_overlay.has_signal("closed"):
			settings_menu_overlay.closed.connect(_on_settings_menu_closed)
		
		print("[Settings] SettingsMenu overlay instantiated and added to CanvasLayer")
	else:
		push_warning("Failed to load Settings Menu from: ", SETTINGS_MENU_PATH)

func _on_settings_menu_closed() -> void:
	# When the overlay is closed, go back to main menu
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
	get_tree().change_scene_to_file(path)

func _on_back_pressed() -> void:
	print("[Settings] Back button pressed! Returning to main menu...")
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
		print("[Settings] Using fallback path: ", path)
	else:
		print("[Settings] Using path: ", path)
	get_tree().change_scene_to_file(path)
