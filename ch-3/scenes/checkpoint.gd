extends Area2D

@export var is_active: bool = true
@onready var checkpoint_sfx = $CheckpointSFX
@onready var save_message_label = $SaveMessageCanvas/SaveMessageLabel
var player_in_range: CharacterBody2D = null

func _ready() -> void:
	# Ensure this Area2D can see the player body on layer 4
	# Put checkpoints on their own layer (8) and detect player (4)
	collision_layer = 8
	collision_mask = 4
	
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	$Label.visible = false
	$Label.text = "Press [E] to save."
	
	
	if save_message_label:
		save_message_label.visible = false
	
	# Ensure mobile interact button starts hidden
	_update_mobile_interact(false)

func _process(_delta: float) -> void:
	if is_active and player_in_range and Input.is_action_just_pressed("interact"):
		if "respawn_position" in player_in_range:
			player_in_range.respawn_position = global_position
		elif player_in_range.has_method("set_checkpoint"):
			player_in_range.set_checkpoint(global_position)
		
		if checkpoint_sfx:
			checkpoint_sfx.play()
		
		$Label.visible = false
		_update_mobile_interact(false)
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
		_update_mobile_interact(true)

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null
		$Label.visible = false
		_update_mobile_interact(false)


func _update_mobile_interact(visible: bool) -> void:
	var tree := get_tree()
	if not tree:
		return
	
	# Prefer node in the 'mobile_controls' group.
	var mc = tree.get_first_node_in_group("mobile_controls")
	
	# Fallback: search by name if group not set but MobileControls exists in the scene.
	if not mc:
		mc = tree.get_root().find_child("MobileControls", true, false)
		if mc and not mc.is_in_group("mobile_controls"):
			mc.add_to_group("mobile_controls")
	
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
