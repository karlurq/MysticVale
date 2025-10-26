extends AudioStreamPlayer

## BGM Manager - Handles background music with fade-in and looping

@export var fade_in_duration: float = 2.0  
@export var target_volume_db: float = 0.0  
@export var start_volume_db: float = -80.0  

var is_fading: bool = false

func _ready() -> void:
	
	volume_db = start_volume_db
	
	
	if stream:
		
		play()
		
		
		fade_in()
	else:
		push_warning("[BGM Manager] No audio stream assigned to BGM player!")

func fade_in() -> void:
	"""Fade in the BGM from silent to target volume"""
	if is_fading:
		return
	
	is_fading = true
	
	
	var tween := create_tween()
	tween.tween_property(self, "volume_db", target_volume_db, fade_in_duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	
	await tween.finished
	is_fading = false
	print("[BGM Manager] Fade-in complete. Volume:", volume_db)

func fade_out(duration: float = 1.5) -> void:
	"""Fade out the BGM (useful when changing scenes)"""
	if is_fading:
		return
	
	is_fading = true
	
	var tween := create_tween()
	tween.tween_property(self, "volume_db", start_volume_db, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	await tween.finished
	stop()
	is_fading = false
	print("[BGM Manager] Fade-out complete. BGM stopped.")

func stop_bgm() -> void:
	"""Stop the BGM immediately"""
	stop()
	volume_db = start_volume_db

func restart_bgm() -> void:
	"""Restart the BGM with fade-in"""
	stop()
	volume_db = start_volume_db
	play()
	fade_in()
