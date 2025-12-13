extends Node2D
# (or Control if your Main Menu root node is a Control)

const LOADING_SCENE_PATH: String = "res://loading-screen/loading_screen.tscn"
const INTRO_SCENE_PATH: String = "res://intro/intro.tscn"
const CH1_M1_PATH: String = "res://Chap1/Scenes/Ch1_M1.tscn"

var LoadingScreenScene: PackedScene = preload(LOADING_SCENE_PATH)

@onready var chapter_button: Button = $UI/VBoxContainer/Chapter_Button

var _chapters_unlocked: bool = false
var _chapters_locked_dialog: AcceptDialog = null
var _chapters_font_normal: Color
var _chapters_font_hover: Color
var _chapters_font_pressed: Color

func _ready() -> void:
	# Cache the original font colors so we can restore them when unlocked
	_chapters_font_normal = chapter_button.get_theme_color("font_color", "Button")
	_chapters_font_hover = chapter_button.get_theme_color("font_hover_color", "Button")
	_chapters_font_pressed = chapter_button.get_theme_color("font_pressed_color", "Button")
	
	# Load persistent state so we know if chapters should be unlocked
	if Engine.has_singleton("GameState"):
		# If GameState is a singleton via Project Settings -> AutoLoad
		var gs = GameState
		gs.load()
		_chapters_unlocked = gs.get_item_count("game_completed") > 0
	else:
		# Fallback: try to find a /root/GameState node if not registered as singleton
		var gs_node = get_tree().get_root().get_node_or_null("GameState")
		if gs_node and gs_node.has_method("load") and gs_node.has_method("get_item_count"):
			gs_node.load()
			_chapters_unlocked = gs_node.get_item_count("game_completed") > 0
	
	# Never disable the button; just gray out the text when locked
	chapter_button.disabled = false
	if _chapters_unlocked:
		# Restore original colors
		chapterButton_set_font_colors(_chapters_font_normal, _chapters_font_hover, _chapters_font_pressed)
	else:
		# Only gray out the text, not the whole button background
		var gray := Color(0.6, 0.6, 0.6, 1.0)
		chapterButton_set_font_colors(gray, gray, gray)
		chapter_button.modulate = Color(1, 1, 1, 1)

func chapterButton_set_font_colors(normal: Color, hover: Color, pressed: Color) -> void:
	chapter_button.add_theme_color_override("font_color", normal)
	chapter_button.add_theme_color_override("font_hover_color", hover)
	chapter_button.add_theme_color_override("font_pressed_color", pressed)

func _on_load_button_pressed() -> void:
	# Decide target: intro if present, otherwise Chapter 1
	var target_path: String = INTRO_SCENE_PATH if ResourceLoader.exists(INTRO_SCENE_PATH) else CH1_M1_PATH
	# Show loading screen, then load target
	var loader: Node = LoadingScreenScene.instantiate()
	get_tree().root.add_child(loader)
	if loader.has_method("start_loading"):
		loader.call("start_loading", target_path)
	else:
		# Fallback if loading script is missing
		get_tree().change_scene_to_file(target_path)



func _on_character_button_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/Character.tscn")


func _on_chapter_button_pressed() -> void:
	if not _chapters_unlocked:
		# Show a small reminder dialog instead of opening Chapters
		if _chapters_locked_dialog == null:
			_chapters_locked_dialog = AcceptDialog.new()
			_chapters_locked_dialog.title = "Chapters Locked"
			_chapters_locked_dialog.dialog_text = "You need to finish the game first to unlock Chapters."
			_chapters_locked_dialog.ok_button_text = "OK"
			# Dark semi-transparent background with a subtle border
			var box := StyleBoxFlat.new()
			box.bg_color = Color(0.05, 0.02, 0.07, 0.9) # deep purple, slightly transparent
			box.border_width_top = 2
			box.border_width_bottom = 2
			box.border_width_left = 2
			box.border_width_right = 2
			box.border_color = Color(0.9, 0.78, 0.5, 1.0) # warm gold border
			box.corner_radius_top_left = 4
			box.corner_radius_top_right = 4
			box.corner_radius_bottom_left = 4
			box.corner_radius_bottom_right = 4
			_chapters_locked_dialog.add_theme_stylebox_override("panel", box)
			# Light text to stand out on dark box
			var text_color := Color(0.96, 0.9, 0.78, 1.0)
			_chapters_locked_dialog.add_theme_color_override("font_color", text_color)
			_chapters_locked_dialog.add_theme_color_override("title_color", text_color)
			add_child(_chapters_locked_dialog)
		_chapters_locked_dialog.popup_centered()
		return
	
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/Chapter.tscn")


func _on_settings_button_pressed() -> void:
	# Change to the Settings.tscn scene (the SettingsMenu will overlay automatically)
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/Settings.tscn")


func _on_shop_pressed() -> void:
	# Quit the game
	print("🚪 Exiting game...")
	get_tree().quit()
