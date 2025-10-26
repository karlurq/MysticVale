extends Node2D

const CHAPTER_MENU_PATH: String = "res://MainMenu/chapter_menu/chapter_menu.tscn"

var chapter_menu_overlay: CanvasLayer = null

func _ready() -> void:
	# Automatically show the ChapterMenu overlay
	_show_chapter_menu_overlay()

func _show_chapter_menu_overlay() -> void:
	# Load and instantiate the ChapterMenu overlay
	var chapter_scene: PackedScene = load(CHAPTER_MENU_PATH)
	if chapter_scene:
		chapter_menu_overlay = chapter_scene.instantiate()
		
		# The chapter_menu is already a CanvasLayer, so just add it directly
		add_child(chapter_menu_overlay)
		
		# Connect the closed signal to go back to main menu
		if chapter_menu_overlay.has_signal("closed"):
			chapter_menu_overlay.closed.connect(_on_chapter_menu_closed)
		
		print("[Chapter] ChapterMenu overlay instantiated and added")
	else:
		push_warning("Failed to load Chapter Menu from: ", CHAPTER_MENU_PATH)

func _on_chapter_menu_closed() -> void:
	# When the overlay is closed, go back to main menu
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
	get_tree().change_scene_to_file(path)

func _on_back_pressed() -> void:
	print("[Chapter] Back button pressed! Returning to main menu...")
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
		print("[Chapter] Using fallback path: ", path)
	else:
		print("[Chapter] Using path: ", path)
	get_tree().change_scene_to_file(path)

