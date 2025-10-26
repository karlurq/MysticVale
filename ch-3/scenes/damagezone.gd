extends Area2D

@export var damage_amount: int = 20
@onready var damage_timer = get_node("DamageTimer")


var player_in_zone: Node2D = null

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("character") and body.has_method("take_damage"):
		print("Player entered damage zone")
		player_in_zone = body
		damage_timer.start()

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_zone:
		print("Player exited damage zone")
		player_in_zone = null
		damage_timer.stop()

func _on_damage_timer_timeout() -> void:
	if player_in_zone and player_in_zone.has_method("take_damage"):
		print("Damaging:", player_in_zone.name)
		player_in_zone.take_damage(damage_amount)
