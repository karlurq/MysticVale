extends CharacterBody2D


@export var pursue_speed: float = 160.0
@export var flee_speed: float = 300.0
@export var flee_time: float = 1.5
@export var debug_print: bool = true
@export var player_layer_index: int = 1
@export var min_distance_to_player: float = 40.0  
@export var contact_damage: int = 20  
@export var contact_damage_cooldown: float = 1.0  

@export var one_shot_death: bool = false  
@export var max_hits_before_death: int = 2

@export var hit_animation_fallback_time: float = 0.25
@export var death_animation_fallback_time: float = 0.35
@export var flee_nudge_distance: float = 12.0

const DEATH_ANIM_NAMES: Array = ["death", "die", "dead"]


var _saved_collision_layer: int = 0
var _saved_collision_mask: int = 0
var _saved_detection_mask: int = 0
var _saved_detection_monitoring: bool = false
var _saved_hitbox_mask: int = 0
var _saved_hitbox_monitoring: bool = false


@onready var detection: Area2D = $Detection
@onready var hitbox: Area2D = $Hitbox
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var flee_timer: Timer = $FleeTimer
@onready var health_bar = get_node_or_null("EnemyHealthBar")
@onready var hit_sfx = get_node_or_null("HitSFX")


var max_health: int = 2
var current_health: int = 2


enum State { IDLE, ATTACK, HIT, FLEE, DYING }
var state: State = State.IDLE
var target: Node = null
var velocity_vec: Vector2 = Vector2.ZERO
var last_flee_dir: Vector2 = Vector2.LEFT


var overlapping_players: Array = []


var hit_count: int = 0


var contact_damage_timer: float = 0.0


func _print_debug(msg: String) -> void:
	if debug_print:
		print("[Bat] ", msg)

func _layer_mask_from_index(idx: int) -> int:
	return 1 << (max(1, idx) - 1)


func _ready() -> void:
	
	add_to_group("enemies")
	
	
	collision_layer = 64
	collision_mask = 1
	
	var player_mask := _layer_mask_from_index(player_layer_index)

	
	_saved_collision_layer = collision_layer
	_saved_collision_mask = collision_mask
	if detection:
		_saved_detection_mask = detection.collision_mask
		_saved_detection_monitoring = detection.monitoring
		detection.monitoring = true
		detection.monitorable = true
		detection.collision_layer = 64
		detection.collision_mask = 1 + 2 + 4
		detection.body_entered.connect(_on_detection_body_entered)
		detection.body_exited.connect(_on_detection_body_exited)
	if hitbox:
		_saved_hitbox_mask = hitbox.collision_mask
		_saved_hitbox_monitoring = hitbox.monitoring
		hitbox.monitoring = true
		hitbox.monitorable = true
		hitbox.collision_layer = 64
		hitbox.collision_mask = 1 + 2 + 4  
		hitbox.body_entered.connect(_on_hitbox_body_entered)
		hitbox.body_exited.connect(_on_hitbox_body_exited)
		hitbox.area_entered.connect(_on_hitbox_area_entered)  
		_print_debug("Hitbox setup - Layer: 64, Mask: 3, Monitoring: true")
	if sprite:
		sprite.animation_finished.connect(_on_sprite_animation_finished)
	if flee_timer:
		flee_timer.wait_time = flee_time
		flee_timer.one_shot = true
		flee_timer.timeout.connect(_on_flee_timer_timeout)
	if sprite:
		sprite.play("idle")

func _is_player_candidate(body: Node) -> bool:
	if body == null:
		return false
	if body.is_in_group("player") or body.is_in_group("character"):
		return true
	return false

func _is_death_animation_name(name: String) -> bool:
	for a in DEATH_ANIM_NAMES:
		if name == a or name.begins_with(a):
			return true
	return false


func _on_detection_body_entered(body: Node) -> void:
	_print_debug("detection.body_entered -> " + str(body))
	if _is_player_candidate(body) and state != State.FLEE and state != State.DYING:
		target = body
		state = State.ATTACK
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("fly"):
			sprite.play("fly")
		_print_debug("Player detected -> chasing")

func _on_detection_body_exited(body: Node) -> void:
	if body == target:
		target = null
		state = State.IDLE
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")


func _on_hitbox_body_entered(body: Node) -> void:
	_print_debug("Hitbox entered by: " + body.name + " Groups: " + str(body.get_groups()))
	
	
	if body.is_in_group("player_attack"):
		_print_debug("Detected player attack! Taking damage")
		_register_hit()
		return
	
	
	if body.get_parent() and (body.get_parent().is_in_group("player") or body.get_parent().is_in_group("character")):
		if body.name == "KnifeHitbox" or body.is_in_group("player_attack"):
			_print_debug("Detected KnifeHitbox via parent check! Taking damage")
			_register_hit()
			return
	
	
	if _is_player_candidate(body):
		_print_debug("Detected player contact")
		if not overlapping_players.has(body):
			overlapping_players.append(body)

func _on_hitbox_body_exited(body: Node) -> void:
	if overlapping_players.has(body):
		overlapping_players.erase(body)


func _on_hitbox_area_entered(area: Area2D) -> void:
	_print_debug("Hitbox area_entered: " + area.name + " Groups: " + str(area.get_groups()))
	
	
	if area.is_in_group("player_attack"):
		_print_debug("Detected player attack Area2D! Taking damage")
		_register_hit()
		return
	
	
	if area.name == "KnifeHitbox":
		_print_debug("Detected KnifeHitbox by name! Taking damage")
		_register_hit()
		return


func _on_player_attack() -> void:
	if state in [State.HIT, State.DYING]:
		return
	_register_hit()


func on_player_attack() -> void:
	_register_hit()

func take_damage(amount: int) -> void:
	_register_hit()

func _register_hit() -> void:
	if state in [State.HIT, State.DYING]:
		return
	hit_count += 1
	current_health = max_health - hit_count
	_print_debug("Bat hit! Count: " + str(hit_count) + " HP: " + str(current_health))
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	state = State.HIT
	velocity_vec = Vector2.ZERO
	
	
	if target and is_instance_valid(target):
		last_flee_dir = (global_position - target.global_position).normalized()
	else:
		last_flee_dir = Vector2.LEFT  
	
	
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hit"):
		sprite.play("hit")
		call_deferred("_start_hit_fallback_timer")
	else:
		
		if hit_count >= max_hits_before_death:
			_start_death()
		else:
			start_flee(last_flee_dir)


func _start_hit_fallback_timer() -> void:
	await get_tree().create_timer(hit_animation_fallback_time).timeout
	if hit_count >= max_hits_before_death:
		_start_death()
	elif state == State.HIT:
		start_flee(last_flee_dir)

func _start_death() -> void:
	state = State.DYING
	_disable_all_interactions()
	_print_debug("Bat dying!")
	
	
	var has_death_anim := false
	if sprite and sprite.sprite_frames:
		for a in DEATH_ANIM_NAMES:
			if sprite.sprite_frames.has_animation(a):
				sprite.play(a)
				has_death_anim = true
				break
	
	
	if has_death_anim:
		call_deferred("_start_death_fallback_timer")
	else:
		
		await get_tree().create_timer(0.2).timeout
		queue_free()

func _start_death_fallback_timer() -> void:
	await get_tree().create_timer(death_animation_fallback_time).timeout
	if state == State.DYING:
		queue_free()


func _on_sprite_animation_finished(anim_name: String) -> void:
	if state == State.DYING and _is_death_animation_name(anim_name):
		queue_free()
		return
	if anim_name.begins_with("hit") and state == State.HIT:
		if hit_count >= max_hits_before_death:
			_start_death()
		else:
			start_flee(last_flee_dir)
	elif anim_name == "out" and state != State.DYING:
		state = State.IDLE
		if sprite and sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")


func _disable_all_interactions() -> void:
	_saved_collision_layer = collision_layer
	collision_layer = 0
	_saved_collision_mask = collision_mask
	collision_mask = 0
	if detection:
		_saved_detection_mask = detection.collision_mask
		_saved_detection_monitoring = detection.monitoring
		detection.monitoring = false
		detection.collision_mask = 0
	if hitbox:
		_saved_hitbox_mask = hitbox.collision_mask
		_saved_hitbox_monitoring = hitbox.monitoring
		hitbox.monitoring = false
		hitbox.collision_mask = 0


func start_flee(direction: Vector2) -> void:
	state = State.FLEE
	if direction != Vector2.ZERO and flee_nudge_distance > 0.0:
		global_position += direction.normalized() * flee_nudge_distance
	velocity_vec = direction.normalized() * flee_speed
	call_deferred("_disable_collisions_for_flee")
	if sprite and sprite.sprite_frames.has_animation("fly"):
		sprite.play("fly")
	if flee_timer:
		flee_timer.start()

func _disable_collisions_for_flee() -> void:
	_saved_collision_layer = collision_layer
	collision_layer = 0
	_saved_collision_mask = collision_mask
	collision_mask = 0
	if detection:
		_saved_detection_mask = detection.collision_mask
		_saved_detection_monitoring = detection.monitoring
		detection.monitoring = false
		detection.collision_mask = 0
	if hitbox:
		_saved_hitbox_mask = hitbox.collision_mask
		_saved_hitbox_monitoring = hitbox.monitoring
		hitbox.monitoring = false
		hitbox.collision_mask = 0

func _on_flee_timer_timeout() -> void:
	if detection:
		detection.collision_mask = _saved_detection_mask
		detection.monitoring = _saved_detection_monitoring
	if hitbox:
		hitbox.collision_mask = _saved_hitbox_mask
		hitbox.monitoring = _saved_hitbox_monitoring
	collision_layer = _saved_collision_layer
	collision_mask = _saved_collision_mask
	state = State.IDLE
	if sprite and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")


func _physics_process(delta: float) -> void:
	# Update contact damage cooldown
	if contact_damage_timer > 0:
		contact_damage_timer -= delta
	
	match state:
		State.IDLE:
			velocity_vec = Vector2.ZERO
		State.ATTACK:
			if target and is_instance_valid(target) and target.is_inside_tree():
				var dir: Vector2 = (target.global_position - global_position)
				var distance: float = dir.length()
				
				
				if distance > min_distance_to_player:
					velocity_vec = dir.normalized() * pursue_speed
				elif distance < min_distance_to_player * 0.7:
					
					velocity_vec = -dir.normalized() * pursue_speed * 0.5
				else:
					
					var perpendicular := Vector2(-dir.y, dir.x).normalized()
					velocity_vec = perpendicular * pursue_speed * 0.3
				
				
				if distance < min_distance_to_player and contact_damage_timer <= 0:
					if target.has_method("take_damage"):
						target.take_damage(contact_damage)
						contact_damage_timer = contact_damage_cooldown
						_print_debug("Dealt contact damage to player!")
				
				if sprite:
					sprite.flip_h = dir.x < 0
			else:
				velocity_vec = Vector2.ZERO
		State.HIT:
			velocity_vec = Vector2.ZERO
		State.FLEE:
			pass
		State.DYING:
			velocity_vec = Vector2.ZERO

	velocity = velocity_vec
	move_and_slide()
