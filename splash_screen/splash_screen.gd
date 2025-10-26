extends Control

# Splash Screen - Shows before main menu
# Press any key or wait for timer to skip to main menu

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var logo: TextureRect = $Logo
@onready var press_any_key: Label = $PressAnyKeyLabel

var can_skip: bool = false
var transitioning: bool = false

func _ready() -> void:
	# Start with logo invisible
	logo.modulate.a = 0.0
	press_any_key.modulate.a = 0.0
	
	# Wait a brief moment, then start
	await get_tree().create_timer(0.5).timeout
	can_skip = true
	
	# Fade in logo and wait for it to finish
	await fade_in_logo()
	
	# Show "Press Any Key" text
	fade_in_text()
	
	# Auto skip after 5 seconds
	await get_tree().create_timer(5.0).timeout
	if not transitioning:
		go_to_main_menu()

func _input(event: InputEvent) -> void:
	# Skip on any key press or mouse click
	if can_skip and not transitioning:
		if event is InputEventKey and event.is_pressed():
			go_to_main_menu()
		elif event is InputEventMouseButton and event.is_pressed():
			go_to_main_menu()

func fade_in_logo():
	# Fade in the logo
	var tween = get_tree().create_tween()
	tween.tween_property(logo, "modulate:a", 1.0, 1.5)
	await tween.finished

func fade_in_text() -> void:
	# Fade in the "Press Any Key" text
	var tween = get_tree().create_tween()
	tween.tween_property(press_any_key, "modulate:a", 1.0, 1.0)
	# Make it blink
	tween.tween_property(press_any_key, "modulate:a", 0.3, 0.5)
	tween.tween_property(press_any_key, "modulate:a", 1.0, 0.5)
	tween.set_loops()

func go_to_main_menu() -> void:
	if transitioning:
		return
	
	transitioning = true
	
	# Fade out everything
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(logo, "modulate:a", 0.0, 0.5)
	tween.tween_property(press_any_key, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	
	# Change to main menu
	# Make sure this path matches your main menu scene
	if ResourceLoader.exists("res://MainMenu/Scenes/Options/MainMenu.tscn"):
		get_tree().change_scene_to_file("res://MainMenu/Scenes/Options/MainMenu.tscn")
	else:
		push_error("Main menu scene not found!")

