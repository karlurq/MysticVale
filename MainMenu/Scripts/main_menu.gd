extends Node2D
# (or Control if your Main Menu root node is a Control)

const LOADING_SCENE_PATH: String = "res://loading-screen/loading_screen.tscn"
const INTRO_SCENE_PATH: String = "res://intro/intro.tscn"
const CH1_M1_PATH: String = "res://Chap1/Scenes/Ch1_M1.tscn"

var LoadingScreenScene: PackedScene = preload(LOADING_SCENE_PATH)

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
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/Chapter.tscn")


func _on_settings_button_pressed() -> void:
	# Change to the Settings.tscn scene (the SettingsMenu will overlay automatically)
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/Settings.tscn")


func _on_shop_pressed() -> void:
	# Quit the game
	print("🚪 Exiting game...")
	get_tree().quit()
