extends CanvasLayer

signal closed  # Signal to notify when chapter menu is closed

# NOTE : PLEASE CHANGE PackedScene TO WHATEVER OUR SCENE PACKS ARE! Easier that way!
@export var chapter1_scene: PackedScene
@export var chapter2_scene: PackedScene
@export var chapter3_scene: PackedScene
@export var chapter4_scene: PackedScene

@onready var overlay: ColorRect = $Overlay
@onready var chapter1_button: TextureButton = $ChapterButton1
@onready var chapter2_button: TextureButton = $ChapterButton2
@onready var chapter3_button: TextureButton = $ChapterButton3
@onready var chapter4_button: TextureButton = $ChapterButton4
@onready var back_button: TextureButton = $BackButton

# func _ready() -> void:
	# Start hidden
# visible = false
# overlay.visible = false
# overlay.modulate.a = 0.0

func _ready():
	print("Opening chapter menu!")
	visible = true
	overlay.visible = true

	var tween := get_tree().create_tween()
	tween.tween_property(overlay, "modulate:a", 0.5, 0.3)

# NOTE, you can activate this to see if the overlay, aka the colorrect i put will work.
# NOTE: that means deleting the _ready() function and activating the first ready function !
# func open_menu() -> void:
# print("Opening chapter menu!")
# visible = true
# overlay.visible = true

# var tween := get_tree().create_tween()
# tween.tween_property(overlay, "modulate:a", 0.5, 0.3) 

func close_menu() -> void:
	print("Closing chapter menu!")
	var tween := get_tree().create_tween()
	tween.tween_property(overlay, "modulate:a", 0.0, 0.3)
	await tween.finished
	overlay.visible = false
	visible = false

func _on_chapter_button_1_pressed() -> void:
	_change_to_chapter(chapter1_scene) # drag chapter one here !

func _on_chapter_button_2_pressed() -> void:
	_change_to_chapter(chapter2_scene)

func _on_chapter_button_3_pressed() -> void:
	_change_to_chapter(chapter3_scene)

func _on_chapter_button_4_pressed() -> void:
	_change_to_chapter(chapter4_scene)

func _on_back_button_pressed() -> void:
	print("[ChapterMenu] Back button pressed - returning to main menu")
	# Use call_deferred to ensure safe scene change
	call_deferred("_change_to_main_menu")

func _change_to_main_menu() -> void:
	# Safety check for scene tree
	var tree = get_tree()
	if not tree:
		push_error("[ChapterMenu] Cannot access scene tree!")
		return
	
	# Directly change scene to Main Menu
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
	
	print("[ChapterMenu] Changing to scene: ", path)
	tree.change_scene_to_file(path)

func _change_to_chapter(scene: PackedScene) -> void:
	if scene == null:
		push_warning("No scene assigned for this chapter!")
		return

	close_menu()
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_packed(scene) 
	print("Loaded chapter:", scene)

# please note that the PRINTS are for debugs ! Dont forget to check output to see if theyre working
