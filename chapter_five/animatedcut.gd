extends Node2D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var mus = $attackbgm


func _ready() -> void:
	anim.play()
	await get_tree().create_timer(0.6).timeout
	mus.play()
	
	await anim.animation_finished
	
