extends Node2D

@export var outro_scene_path: String = "res://chapter_five/ANOTHERWORLD/outro.tscn"
@export var loading_scene_path: String = "res://loading-screen/loading_screen.tscn"
@onready var zone: Area2D = $LockedZone
@onready var label: Label = $Label
@onready var door_sfx: AudioStreamPlayer2D = $lockeddoor
var player_in_range: bool = false
var locked: bool = true
var showing_feedback: bool = false

func _ready():
	zone.body_entered.connect(_on_zone_body_entered)
	zone.body_exited.connect(_on_zone_body_exited)
	label.visible = false

func _process(_delta):
	
	if locked and get_tree().get_nodes_in_group("enemy").is_empty():
		locked = false
		label.visible = false
		print("Exit unlocked! All enemies defeated!")

	
	if player_in_range and not showing_feedback:
		if locked:
			label.text = "[E] Locked - Defeat all enemies!"
			label.visible = true
		else:
			label.text = "[E] Open Door"
			label.visible = true
	elif not player_in_range and not showing_feedback:
		label.visible = false

	
	if player_in_range and Input.is_action_just_pressed("interact"):
		if locked:
			_show_feedback("❌ Defeat all enemies first!")
			if door_sfx:
				door_sfx.play()
		else:
			_show_feedback("Opening door...")
			if is_inside_tree():
				await get_tree().create_timer(0.5).timeout
			
			
			if not is_inside_tree():
				return
			
			print("🚪 Transitioning: Loading Screen → Outro → Main Menu")
			
			
			get_tree().root.set_meta("next_scene_path", outro_scene_path)
			
			
			get_tree().change_scene_to_file(loading_scene_path)

func _on_zone_body_entered(body):
	if body.is_in_group("character"):
		player_in_range = true
		print("🚪 Player near door")

func _on_zone_body_exited(body):
	if body.is_in_group("character"):
		player_in_range = false
		if not showing_feedback:
			label.visible = false
		print("🚪 Player left door area")

func _show_feedback(text: String):
	showing_feedback = true
	label.text = text
	label.visible = true
	
	
	if is_inside_tree():
		await get_tree().create_timer(1.5).timeout
	
	
	if not is_inside_tree():
		return
	
	showing_feedback = false
	label.visible = false
