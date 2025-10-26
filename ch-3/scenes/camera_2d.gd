extends Camera2D

var target_offset = Vector2.ZERO
var follow_speed = 5.0

func _process(delta: float) -> void:
	offset = offset.lerp(target_offset, follow_speed * delta)
