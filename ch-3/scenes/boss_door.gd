extends Area2D

@export_file("*.tscn") var target_scene_path: String = ""

func _ready():
	
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("character"):
		return

	if target_scene_path.is_empty():
		push_error("Target scene path is not set!")
		return

	
	await get_tree().process_frame
	await transition_to_scene(target_scene_path)



func transition_to_scene(scene_path: String) -> void:
	var tree := get_tree()
	if tree == null:
		push_error("SceneTree not available! Cannot change scene.")
		return

	var fade_layer := create_fade_overlay()
	var fade_rect: ColorRect = fade_layer.get_node("FadeRect")

	
	var tween := tree.create_tween()
	tween.tween_property(fade_rect, "color", Color(0, 0, 0, 1), 0.5)
	await tween.finished

	
	var new_scene := ResourceLoader.load(scene_path)
	if new_scene == null:
		push_error("Failed to load scene: " + scene_path)
		fade_layer.queue_free()
		return

	tree.change_scene_to_packed(new_scene)

	
	await tree.process_frame
	var fade_out_tween := tree.create_tween()
	fade_out_tween.tween_property(fade_rect, "color", Color(0, 0, 0, 0), 0.7)
	await fade_out_tween.finished

	fade_layer.queue_free()



func create_fade_overlay() -> CanvasLayer:
	var layer := CanvasLayer.new()

	var fade_rect := ColorRect.new()
	fade_rect.name = "FadeRect"
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.size = get_viewport().get_visible_rect().size
	layer.add_child(fade_rect)

	var label := Label.new()
	label.text = "Loading..."
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.anchor_left = 0.5
	label.anchor_top = 0.5
	label.anchor_right = 0.5
	label.anchor_bottom = 0.5
	label.position = fade_rect.size / 2
	layer.add_child(label)

	get_tree().root.add_child(layer)
	return layer
