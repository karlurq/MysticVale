extends Area2D

@export var change_scene: PackedScene = preload("res://chapfive.tscn")
var entered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("character"):
		entered = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("character"):
		entered = false

func _physics_process(delta: float) -> void:
	if entered and Input.is_action_just_pressed("interact") and change_scene:
		get_tree().change_scene_to_packed(change_scene)
