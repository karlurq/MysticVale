extends CanvasLayer

signal transitioned

func _ready():
	transition()

func transition():
	$AnimationPlayer.play("normal_to_fade")
	print("Fading to next scene...")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "normal_to_fade":
		print("singal received")
		emit_signal("transitioned")
		$AnimationPlayer.play("fade_to_normal")
