extends Node2D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var music = $outro

func _ready() -> void:
	anim.play("outro_scene")
	music.play()
	
	await anim.animation_finished
	await fade_out_music(2.0)
	
	# Check if still in tree before changing scene
	if not is_inside_tree():
		return
	
	print("📺 Outro finished, transitioning to credits...")
	# Transition to credits scene
	get_tree().change_scene_to_file("res://chapter_five/ANOTHERWORLD/credits.tscn")

func fade_out_music(duration: float = 2.0) -> void:
	if not is_inside_tree():
		return
	
	var tween := get_tree().create_tween()
	tween.tween_property(music, "volume_db", -80, duration)  # fade to silence
	await tween.finished
	
	if music and is_instance_valid(music):
		music.stop()
