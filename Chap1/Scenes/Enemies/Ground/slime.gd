extends CharacterBody2D


@export var patrol_speed: float = 80.0
@export var chase_speed: float = 150.0
@export var patrol_step: float = 80.0
var patrol_direction: int = 1
var start_position: Vector2


@export var max_health: int = 2  
var current_health: int
var is_dead: bool = false


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = get_node_or_null("EnemyHealthBar")
@onready var hit_sfx = get_node_or_null("HitSFX")


@export var attack_range: float = 30.0
@export var attack_damage: int = 20  
var is_attacking: bool = false
@export var attack_cooldown: float = 1.0
var attack_timer: float = 0.0


var is_hit: bool = false
@export var hit_duration: float = 0.3
var hit_timer: float = 0.0

var hit_count: int = 0


@onready var detection_area: Area2D = $DetectionArea
@onready var hitbox_area: Area2D = $Hitbox
var player: Node = null
var player_detected: bool = false


func _ready():
	add_to_group("enemies")
	start_position = global_position
	current_health = max_health
	
	
	collision_layer = 64
	collision_mask = 1 + 2

	if sprite:
		sprite.visible = true
		if "idle" in sprite.sprite_frames.get_animation_names():
			sprite.play("idle")

	
	player = get_tree().get_first_node_in_group("player")
	if not player:
		player = get_tree().get_first_node_in_group("character")
	if not player:
		player = get_tree().get_root().get_node_or_null("Node2D/Mc")
	if not player:
		player = get_tree().get_root().get_node_or_null("Mc")
	if not player:
		print("Slime: Player node not found! Check player groups or scene structure.")

	
	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)

	if hitbox_area:
		print("[Slime] Hitbox monitoring:", hitbox_area.monitoring)
		print("[Slime] Hitbox collision_mask:", hitbox_area.collision_mask)
		
		hitbox_area.monitoring = true
		hitbox_area.monitorable = true
		hitbox_area.collision_layer = 64
		hitbox_area.collision_mask = 1 + 2
		
		hitbox_area.position.x = 0
		print("[Slime] Hitbox centered at position:", hitbox_area.position)
		hitbox_area.body_entered.connect(_on_hitbox_body_entered)
		hitbox_area.area_entered.connect(_on_hitbox_area_entered)

	
	if player and player.has_signal("knife_attack_started"):
		player.connect("knife_attack_started", Callable(self, "_on_player_knife_attack"))


func _physics_process(delta):
	if is_dead:
		return

	
	if is_hit:
		hit_timer -= delta
		if hit_timer <= 0:
			is_hit = false
			if not is_attacking and sprite and "idle" in sprite.sprite_frames.get_animation_names():
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0:
			is_attacking = false
			if not is_hit and sprite and "idle" in sprite.sprite_frames.get_animation_names():
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	
	if not is_on_floor():
		velocity.y += 980.0 * delta
	else:
		velocity.y = 0
	
	
	if player_detected and player and is_instance_valid(player):
		var distance_to_player: float = global_position.distance_to(player.global_position)
		if distance_to_player > attack_range:
			
			var direction: Vector2 = (player.global_position - global_position).normalized()
			velocity.x = direction.x * chase_speed
			if sprite and "walk" in sprite.sprite_frames.get_animation_names():
				sprite.play("walk")
			sprite.flip_h = direction.x < 0
		else:
			
			if not is_attacking:
				is_attacking = true
				attack_timer = attack_cooldown
				if sprite and "attack" in sprite.sprite_frames.get_animation_names():
					sprite.play("attack")
			velocity.x = 0
	else:
		patrol()

	
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

	move_and_slide()


func patrol():
	var distance_from_start: float = global_position.x - start_position.x
	if abs(distance_from_start) >= patrol_step:
		patrol_direction *= -1
		start_position = global_position

	velocity.x = patrol_direction * patrol_speed
	if sprite and "walk" in sprite.sprite_frames.get_animation_names():
		sprite.play("walk")


func take_damage(amount: int):
	if is_dead:
		return

	current_health -= amount
	print("Slime HP:", current_health)
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	is_hit = true
	hit_timer = hit_duration
	hit_count += 1
	if sprite and "hurt" in sprite.sprite_frames.get_animation_names():
		sprite.play("hurt")

	if hit_count >= 2 or current_health <= 0:
		die()


func die():
	is_dead = true
	velocity = Vector2.ZERO
	if sprite and "die" in sprite.sprite_frames.get_animation_names():
		sprite.play("die")
	$CollisionShape2D.disabled = true
	await get_tree().create_timer(0.5).timeout
	queue_free()


func _on_detection_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player = body
		player_detected = true

func _on_detection_area_body_exited(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player_detected = false
		if sprite and not is_hit and not is_attacking:
			if "idle" in sprite.sprite_frames.get_animation_names():
				sprite.play("idle")

func _on_hitbox_body_entered(body: Node) -> void:
	print("[Slime] Hitbox body_entered by:", body.name, " Groups:", body.get_groups())
	
	
	if body.is_in_group("player_attack"):
		print("[Slime] Detected player attack! Taking damage")
		take_damage(1)
	
	elif body.is_in_group("player") or body.is_in_group("character"):
		print("[Slime] Detected player contact! Dealing", attack_damage, "damage")
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
		else:
			print("[Slime] ERROR: Player doesn't have take_damage method!")

func _on_hitbox_area_entered(area: Area2D) -> void:
	print("[Slime] Hitbox area_entered by:", area.name, " Groups:", area.get_groups())
	
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		print("[Slime] Detected knife attack Area2D! Taking damage")
		take_damage(1)


func on_player_attack() -> void:
	take_damage(1)
