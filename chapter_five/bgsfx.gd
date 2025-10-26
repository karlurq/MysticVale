extends Area2D

@onready var audio = $mechamoan

func _ready():
	print("AudioZone ready. Audio node:", audio)


func _on_body_entered(body: Node2D) -> void:
	print("Entered:", body.name)
	if body.is_in_group("character"):
		print("Playing mechamoan")
		audio.play()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("character"):
		print("Stopping mechamoan")
		audio.stop()


func _on_stop_zone_body_entered(body: Node2D) -> void:
	pass 
