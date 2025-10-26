extends Area2D

@export var fade_duration: float = 2.0
@export var target_volume: float = -33.645

var bgm_player: AudioStreamPlayer

func _ready():
	# get the AudioStreamPlayer (relative path to this Area2D)
	bgm_player = get_node("../BGM")

	# connect Area2D signal
	self.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("character") and bgm_player:
		fade_out_bgm()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("character") and bgm_player:
		fade_in_bgm()


func fade_out_bgm() -> void:
	if not bgm_player:
		return
	var tween := create_tween()
	var end_volume := -80.0  # silent
	tween.tween_property(bgm_player, "volume_db", end_volume, fade_duration)
	tween.tween_callback(Callable(self, "_stop_bgm"))

func fade_in_bgm() -> void:
	if not bgm_player:
		return
	# Start the BGM again if it was stopped
	if not bgm_player.playing:
		bgm_player.play()
	
	var tween := create_tween()
	tween.tween_property(bgm_player, "volume_db", target_volume, fade_duration)

func _stop_bgm() -> void:
	if bgm_player:
		bgm_player.stop()
