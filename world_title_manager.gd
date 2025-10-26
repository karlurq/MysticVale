extends Node

# Call this function from your world's _ready() to show the title
static func show_world_title(world_node: Node, title: String):
	var world_title_scene = preload("res://WorldTitle.tscn")
	var world_title = world_title_scene.instantiate()
	world_title.set_world_name(title)
	world_node.add_child(world_title)

