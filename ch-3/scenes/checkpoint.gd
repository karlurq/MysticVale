extends Area2D

@export var is_active: bool = true
@onready var checkpoint_sfx = $CheckpointSFX
@onready var save_message_label = $SaveMessageCanvas/SaveMessageLabel
var player_in_range: CharacterBody2D = null

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	$Label.visible = false
	$Label.text = "Press [E] to save."
	
	
	if save_message_label:
		save_message_label.visible = false

func _process(_delta: float) -> void:
	if is_active and player_in_range and Input.is_action_just_pressed("interact"):
		if "respawn_position" in player_in_range:
			player_in_range.respawn_position = global_position
		elif player_in_range.has_method("set_checkpoint"):
			player_in_range.set_checkpoint(global_position)
		
		if checkpoint_sfx:
			checkpoint_sfx.play()
		
		
		$Label.visible = false
		
		
		_show_save_message()
		
		print("Checkpoint activated at", global_position)

func _show_save_message() -> void:
	if save_message_label:
		save_message_label.visible = true
		print("Showing Progress Saved message!")
		
		
		await get_tree().create_timer(2.0).timeout
		if save_message_label:
			save_message_label.visible = false

func _on_body_entered(body: Node2D) -> void:
	print("Entered checkpoint:", body.name)
	if is_active and body.is_in_group("character"):
		player_in_range = body
		$Label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null
		$Label.visible = false
