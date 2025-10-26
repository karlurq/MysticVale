extends Node2D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var music: AudioStreamPlayer = $CreditsMusic
@onready var credits_label: RichTextLabel = $CanvasLayer/CreditsLabel
@onready var skip_label: Label = $CanvasLayer/SkipLabel

var can_skip: bool = false

func _ready() -> void:
	# Start the credits animation
	anim.play("credits_scroll")
	music.play()
	
	# Allow skipping after 3 seconds
	await get_tree().create_timer(3.0).timeout
	can_skip = true
	skip_label.visible = true
	
	# Wait for animation to finish
	await anim.animation_finished
	await fade_out_music(2.0)
	
	# Check if still in tree before changing scene
	if not is_inside_tree():
		return
	
	print("🎬 Credits finished, returning to main menu...")
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/MainMenu.tscn")

func _input(event: InputEvent) -> void:
	# Allow player to skip credits with any key press or mouse click
	if can_skip and (event is InputEventKey or event is InputEventMouseButton):
		if event.is_pressed():
			skip_credits()

func skip_credits() -> void:
	can_skip = false
	print("⏭️ Skipping credits...")
	
	# Stop animation and music
	if anim:
		anim.stop()
	
	# Fade out and go to main menu
	await fade_out_music(1.0)
	
	if not is_inside_tree():
		return
	
	get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/MainMenu.tscn")

func fade_out_music(duration: float = 2.0) -> void:
	if not is_inside_tree():
		return
	
	var tween := get_tree().create_tween()
	tween.tween_property(music, "volume_db", -80, duration)
	await tween.finished
	
	if music and is_instance_valid(music):
		music.stop()

