extends Node2D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var continue_button: Button = $CanvasLayer/ContinueButton
@onready var menu_button: Button = $CanvasLayer/MenuButton
@onready var music: AudioStreamPlayer = $Music

# NOTE : PLEASE do not forget the changing of scenes aka the getree thing.
# if it doesnt work, either change the .change_scene_to_packed to .change_scene_to_file
# OR .change_scene_to_file to .change_scene_to_packed
# DO NOT FORGET to drag the tcsn inside the () ! and make sure it has double quotes!!


func _ready() -> void:
	continue_button.visible = false
	menu_button.visible = false

	for node in get_tree().get_nodes_in_group("menu_objects"):
		node.visible = false
	for node in get_tree().get_nodes_in_group("continue_objects"):
		node.visible = false

	anim.play("RESET")
	music.play()


func _input(event: InputEvent) -> void:
	# Allow skipping the entire intro with any key, mouse click, or touch
	if event.is_pressed():
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
			skip_intro()

func _on_animation_player_animation_finished(anim_name: String) -> void:
	if anim_name == "RESET":
		continue_button.visible = true
		menu_button.visible = true

func _on_continue_button_pressed() -> void:
	print("Continue pressed")
	continue_button.visible = false
	menu_button.visible = false

	for node in get_tree().get_nodes_in_group("intro_objects"):
		node.visible = false
	for node in get_tree().get_nodes_in_group("continue_objects"):
		node.visible = true

	anim.play("NEXT_CUTSCENE")
	print("Playing NEXT_CUTSCENE on:", anim)

	await anim.animation_finished
	await fade_out_music(2.0)
	# After cutscene, go to Chapter 1 Map 1
	if ResourceLoader.exists("res://Chap1/Scenes/Ch1_M1.tscn"):
		get_tree().change_scene_to_file("res://Chap1/Scenes/Ch1_M1.tscn")
	else:
		push_error("Intro: target scene not found: res://Chap1/Scenes/Ch1_M1.tscn")

func _on_menu_button_pressed() -> void:
	print("Menu pressed")
	continue_button.visible = false
	menu_button.visible = false

	# Hide intro visuals, show menu visuals
	for node in get_tree().get_nodes_in_group("intro_objects"):
		node.visible = false
	for node in get_tree().get_nodes_in_group("menu_objects"):
		node.visible = true

	anim.play("MENU_CUTSCENE")
	print("Playing MENU_CUTSCENE on:", anim)

	await anim.animation_finished
	await fade_out_music(2.0)
	# Return to Main Menu
	if ResourceLoader.exists("res://MainMenu/Scenes/Options/MainMenu.tscn"):
		get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/MainMenu.tscn")
	else:
		push_error("Intro: main menu scene not found: res://MainMenu/Scenes/Options/MainMenu.tscn")

func fade_out_music(duration: float = 2.0) -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(music, "volume_db", -80, duration)  # fade to silence
	await tween.finished
	music.stop()

func skip_intro() -> void:
	# Immediately fade out music and go straight to Chapter 1
	print("Intro: skipping to Chapter 1...")
	await fade_out_music(1.0)
	if not is_inside_tree():
		return
	if ResourceLoader.exists("res://Chap1/Scenes/Ch1_M1.tscn"):
		get_tree().change_scene_to_file("res://Chap1/Scenes/Ch1_M1.tscn")
	else:
		push_error("Intro: target scene not found when skipping: res://Chap1/Scenes/Ch1_M1.tscn")
