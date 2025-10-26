
extends CharacterBody2D

@export var patrol_speed: float = 80.0
@export var chase_speed: float = 140.0
@export var patrol_distance: float = 120.0
var patrol_direction: int = 1
var start_position: Vector2


@export var max_health: int = 2
@export var max_hits: int = 2
var health: int
var is_dead: bool = false
var hit_count: int = 0


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


@export var attack_range: float = 32.0
@export var attack_damage: int = 20
var is_attacking: bool = false
@export var attack_cooldown: float = 1.0
var attack_timer: float = 0.0


var is_hit: bool = false
@export var hit_duration: float = 0.25
var hit_timer: float = 0.0


@onready var detection_area: Area2D = $DetectionArea
@onready var hitbox_area: Area2D = $Hitbox
var player: Node = null
var player_detected: bool = false


func _ready():
	add_to_group("enemies")
	start_position = global_position
	health = max_health
	
	
	collision_layer = 64
	collision_mask = 1 + 2

	
	if sprite and "idle" in sprite.sprite_frames.get_animation_names():
		sprite.play("idle")

	
	if detection_area:
		detection_area.monitoring = true
		detection_area.monitorable = true
		detection_area.collision_layer = 64
		detection_area.collision_mask = 1 + 2
		if not detection_area.body_entered.is_connected(_on_detection_area_body_entered):
			detection_area.body_entered.connect(_on_detection_area_body_entered)
		if not detection_area.body_exited.is_connected(_on_detection_area_body_exited):
			detection_area.body_exited.connect(_on_detection_area_body_exited)

	if hitbox_area:
		hitbox_area.monitoring = true
		hitbox_area.monitorable = true
		hitbox_area.collision_layer = 64
		hitbox_area.collision_mask = 1 + 2
		if not hitbox_area.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox_area.body_entered.connect(_on_hitbox_body_entered)
		if not hitbox_area.area_entered.is_connected(_on_hitbox_area_entered):
			hitbox_area.area_entered.connect(_on_hitbox_area_entered)


func _physics_process(delta):
	if is_dead:
		return

	
	if is_hit:
		hit_timer -= delta
		if hit_timer <= 0.0:
			is_hit = false
			if not is_attacking and sprite and "idle" in sprite.sprite_frames.get_animation_names():
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	
	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0.0:
			is_attacking = false
			if not is_hit and sprite and "idle" in sprite.sprite_frames.get_animation_names():
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	
	if player_detected and player:
		
		var horizontal_dist = abs(player.global_position.x - global_position.x)
		if horizontal_dist > attack_range:
			
			var direction_x = sign(player.global_position.x - global_position.x)
			velocity.x = direction_x * chase_speed
			if sprite and "walk" in sprite.sprite_frames.get_animation_names():
				sprite.play("walk")
			if sprite:
				sprite.flip_h = direction_x < 0
		else:
			
			is_attacking = true
			attack_timer = attack_cooldown
			velocity.x = 0
			if sprite and "attack" in sprite.sprite_frames.get_animation_names():
				sprite.play("attack")
			
			if player and player.has_method("take_damage"):
				player.take_damage(attack_damage)
	else:
		_patrol()

	
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

	move_and_slide()


func _patrol():
	var dist_from_start = global_position.x - start_position.x
	if abs(dist_from_start) >= patrol_distance:
		patrol_direction *= -1

	velocity.x = patrol_direction * patrol_speed
	if sprite and "walk" in sprite.sprite_frames.get_animation_names():
		sprite.play("walk")


func take_damage(amount: int):
	if is_dead:
		return

	health -= amount
	is_hit = true
	hit_timer = hit_duration
	hit_count += 1
	if sprite and "hit" in sprite.sprite_frames.get_animation_names():
		sprite.play("hit")

	
	if hit_count >= max_hits or health <= 0:
		_die()


func _die():
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	$CollisionShape2D.disabled = true

	
	if sprite and "death" in sprite.sprite_frames.get_animation_names():
		sprite.play("death")
		
		var anim_name = "death"
		var frame_count = sprite.sprite_frames.get_frame_count(anim_name)
		var fps = sprite.sprite_frames.get_animation_speed(anim_name)
		var duration = 0.5
		if fps > 0:
			duration = frame_count / fps
		
		await get_tree().create_timer(duration).timeout
	else:
		await get_tree().create_timer(0.4).timeout

	queue_free()

func _on_detection_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player = body
		player_detected = true

func _on_detection_area_body_exited(body: Node) -> void:
	if body == player:
		player = null
		player_detected = false
		if sprite and not is_hit and not is_attacking and "idle" in sprite.sprite_frames.get_animation_names():
			sprite.play("idle")

func _on_hitbox_body_entered(body: Node) -> void:
	if body.is_in_group("player_attack"):
		take_damage(1)
		return
	
	if body.get_parent() and (body.get_parent().is_in_group("player") or body.get_parent().is_in_group("character")):
		if body.name == "KnifeHitbox" or body.is_in_group("player_attack"):
			take_damage(1)
			return
	
	if body.name == "KnifeHitbox":
		take_damage(1)
		return

func _on_hitbox_area_entered(area: Area2D) -> void:
	if is_dead:
		return

	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		take_damage(1)
