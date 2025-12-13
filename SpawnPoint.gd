extends Node2D

@export var player_scene: PackedScene
@export_file("*.tscn") var default_player_path: String = "res://Player.tscn"
@export var drop_height: float = 120.0
@export var drop_time: float = 0.6
@export var ease: float = 1.4
@export var player_scale: float = 1.0
@export var fade_in_enabled: bool = false
@export var fade_in_duration: float = 3.0
@export var fade_in_color: Color = Color(0, 0, 0, 1)
@export var spawn_move_enabled: bool = false
@export var spawn_move_distance: float = 36.0
@export var spawn_move_time: float = 0.15

var player: Node = null
var _end_pos: Vector2

func _ready() -> void:
	print("[SpawnPoint] Ready at ", global_position)
	if player_scene == null:
		# Try to load from explicit path
		if default_player_path != "" and ResourceLoader.exists(default_player_path):
			player_scene = load(default_player_path)
			print("[SpawnPoint] Loaded player from path: ", default_player_path)
		else:
			push_error("SpawnPoint: No player_scene set and path not found: " + default_player_path)
			return
	# Prevent duplicates if a player already exists in the scene
	var existing_player := get_tree().get_first_node_in_group("player")
	if existing_player:
		print("[SpawnPoint] Player already present; skipping spawn")
		return
	_spawn_player_with_drop()

func _spawn_player_with_drop() -> void:
	player = player_scene.instantiate()
	if player == null:
		push_error("SpawnPoint: Failed to instantiate player")
		return
	var start_pos: Vector2 = global_position - Vector2(0, drop_height)
	_end_pos = global_position
	(player as Node2D).global_position = start_pos
	# Apply desired scale (uniform)
	if player is Node2D:
		(player as Node2D).scale = Vector2(player_scale, player_scale)
	# Ensure visible and draw above backgrounds
	if player is CanvasItem:
		(player as CanvasItem).visible = true
		(player as CanvasItem).z_index = 1000
		(player as CanvasItem).modulate.a = 1.0
	# Always add to scene root using deferred to avoid parent-busy error
	var target_parent: Node = get_tree().current_scene
	if target_parent == null:
		push_error("SpawnPoint: No valid scene root to add player to")
		return
	target_parent.call_deferred("add_child", player)
	# Continue setup after the player is inside the tree
	call_deferred("_post_add_setup")

func _post_add_setup() -> void:
	if player == null or not is_instance_valid(player):
		return
	# Force player's camera current if present (after added to tree)
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.enabled = true
	# Disable control during drop if supported
	if player.has_method("set_physics_process"):
		player.set_physics_process(false)
	if player.has_method("set_process_input"):
		player.set_process_input(false)
	# If drop_time <= 0, place immediately then fade/enable
	if drop_time <= 0.0:
		(player as Node2D).global_position = _end_pos
		_fade_then_enable()
		print("[SpawnPoint] Instant spawn (no tween)")
		return
	# Tween drop-in
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(player, "global_position", _end_pos, drop_time)
	tween.finished.connect(_on_drop_finished)
	# Safety fallback: re-enable after drop_time + small buffer (if fades disabled)
	get_tree().create_timer(max(0.1, drop_time + 0.1)).timeout.connect(func():
		if player and is_instance_valid(player) and not fade_in_enabled:
			_enable_player_control()
			print("[SpawnPoint] Safety re-enable after drop")
	)

func _on_drop_finished() -> void:
	_fade_then_enable()
	print("[SpawnPoint] Drop finished")

func _fade_then_enable() -> void:
	if not fade_in_enabled:
		_spawn_move_then_enable()
		return
	var root := get_tree().root
	var layer := CanvasLayer.new()
	layer.layer = 10000
	root.add_child(layer)
	var fade := ColorRect.new()
	fade.color = fade_in_color
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade)
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 0.0, max(0.0, fade_in_duration))
	tween.finished.connect(func():
		if layer and is_instance_valid(layer):
			layer.queue_free()
		_spawn_move_then_enable()
	)

func _spawn_move_then_enable() -> void:
	if player == null or not is_instance_valid(player) or not spawn_move_enabled or spawn_move_time <= 0.0 or spawn_move_distance == 0.0:
		# No spawn move tween; set initial checkpoint directly at end position
		if player and player.has_method("set_checkpoint"):
			player.set_checkpoint(_end_pos)
		_enable_player_control()
		return
	var dir: float = 1.0
	var sprite: AnimatedSprite2D = player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite and sprite.sprite_frames:
		var anim := "dash_front" if sprite.sprite_frames.has_animation("dash_front") else ("run" if sprite.sprite_frames.has_animation("run") else "idle")
		sprite.play(anim)
		if sprite.flip_h:
			dir = -1.0
	var target: Vector2 = (player as Node2D).global_position + Vector2(spawn_move_distance * dir, 0)
	var t := create_tween()
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_OUT)
	t.tween_property(player, "global_position", target, spawn_move_time)
	t.finished.connect(func():
		# After the spawn move, set the initial checkpoint at the final spawn position
		if player and player.has_method("set_checkpoint"):
			player.set_checkpoint(_end_pos)
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")
		_enable_player_control()
	)

func _enable_player_control() -> void:
	if player and is_instance_valid(player):
		if player.has_method("set_physics_process"):
			player.set_physics_process(true)
		if player.has_method("set_process_input"):
			player.set_process_input(true)
