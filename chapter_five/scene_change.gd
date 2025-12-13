extends Area2D

@export var change_scene: PackedScene
@export_file("*.tscn") var scene_path: String = "res://chapter_five/ANOTHERWORLD/dungeonprincess.tscn"
var entered := false

func _ready() -> void:
	# Ensure signals are connected if not done in editor
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("character"):
		entered = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("character"):
		entered = false

func _physics_process(delta: float) -> void:
	if entered and Input.is_action_just_pressed("interact"):
		# When using this portal from the final dungeon princess area, consider the
		# game finished and unlock Chapters in the main menu.
		if Engine.has_singleton("GameState"):
			var gs = GameState
			gs.add_item("game_completed", 1)
		else:
			var gs_node = get_tree().get_root().get_node_or_null("GameState")
			if gs_node and gs_node.has_method("add_item"):
				gs_node.add_item("game_completed", 1)
		
		if change_scene:
			get_tree().change_scene_to_packed(change_scene)
		elif scene_path != "" and ResourceLoader.exists(scene_path):
			get_tree().change_scene_to_file(scene_path)
		else:
			push_error("scene_change: No valid scene to load!")
