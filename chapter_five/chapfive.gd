extends Node2D

@export var bgm_player_path: NodePath 
@export var fade_duration: float = 2.0 

var bgm_player: AudioStreamPlayer

func _ready():
	if bgm_player_path != NodePath():
		bgm_player = get_node(bgm_player_path)
	
	
	if has_node("character"):
		var body = $character
		if body.has_signal("body_entered"):
			body.body_entered.connect(_on_body_entered)




func _on_body_entered(body: Node) -> void:
	var is_player: bool = body.is_in_group("player") or body.is_in_group("character")
	if is_player and bgm_player:
		fade_out_bgm()


func fade_out_bgm() -> void:
	var tween := create_tween()
	var _start_volume := bgm_player.volume_db
	var end_volume := -80.0  
	
	tween.tween_property(bgm_player, "volume_db", end_volume, fade_duration)
	tween.tween_callback(Callable(self, "_stop_bgm"))
	

func _stop_bgm():
	if bgm_player:
		bgm_player.stop()


func _on_stop_zone_body_entered(body: Node2D) -> void:
	pass 
