extends Area2D

@onready var local_music: AudioStreamPlayer = $CaveBGM
@export var fade_duration: float = 1.5
@export var target_volume: float = -20.4  

func _ready():
	if not local_music:
		push_error("AudioStreamPlayer not found! Check your node path.")
		return
		
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	local_music.volume_db = -80  
	local_music.stop()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("character") and local_music:
		if not local_music.playing:
			local_music.play()
		var tween := create_tween()
		tween.tween_property(local_music, "volume_db", target_volume, fade_duration)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("character") and local_music:
		var tween := create_tween()
		tween.tween_property(local_music, "volume_db", -80, fade_duration)
		tween.tween_callback(Callable(local_music, "stop"))
