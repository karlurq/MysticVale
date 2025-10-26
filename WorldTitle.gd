extends CanvasLayer

## The title text to display when entering this world
@export var world_name: String = "World Name"

## Duration in seconds for the fade in animation
@export var fade_in_duration: float = 0.5

## Duration in seconds the title stays visible
@export var display_duration: float = 2.0

## Duration in seconds for the fade out animation
@export var fade_out_duration: float = 1.0

@onready var title_label = $Control/PanelContainer/MarginContainer/Label
@onready var animation_player = $AnimationPlayer

func _ready():
	# Hide initially
	$Control.modulate.a = 0
	
	# Set the world name
	title_label.text = world_name
	
	# Update animation timing if needed
	_update_animation_timing()
	
	# Play the animation
	animation_player.play("show_title")

func _update_animation_timing():
	# Get the animation
	var animation = animation_player.get_animation("show_title")
	if animation:
		# Update total animation length
		var total_duration = fade_in_duration + display_duration + fade_out_duration
		animation.length = total_duration
		
		# Update keyframe positions
		var track_idx = 0  # The modulate track
		animation.track_remove_key(track_idx, 0)
		animation.track_remove_key(track_idx, 1)
		animation.track_remove_key(track_idx, 2)
		animation.track_remove_key(track_idx, 3)
		
		animation.track_insert_key(track_idx, 0.0, Color(1, 1, 1, 0))
		animation.track_insert_key(track_idx, fade_in_duration, Color(1, 1, 1, 1))
		animation.track_insert_key(track_idx, fade_in_duration + display_duration, Color(1, 1, 1, 1))
		animation.track_insert_key(track_idx, total_duration, Color(1, 1, 1, 0))

func set_world_name(name: String):
	world_name = name
	if title_label:
		title_label.text = name
