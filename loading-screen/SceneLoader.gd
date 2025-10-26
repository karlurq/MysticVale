extends Node

var loading_screen: CanvasLayer

func _ready() -> void:
	# Load the loading screen once and reuse it
	loading_screen = load("res://UI/LoadingScreen.tscn").instantiate()
	get_tree().root.add_child(loading_screen)
	loading_screen.visible = false

func change_scene_with_loading(scene_path: String) -> void:
	loading_screen.start_loading(scene_path)
