extends CharacterBody2D


@export var patrol_speed: float = 100.0
@export var chase_speed: float = 180.0
@export var patrol_distance: float = 200.0
var patrol_direction: int = 1
var start_position: Vector2


@export var max_health: int = 2  
var current_health: int
var is_dead: bool = false


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = get_node_or_null("EnemyHealthBar")
@onready var hit_sfx = get_node_or_null("HitSFX")


@export var attack_range: float = 40.0
@export var attack_damage: int = 20  
var is_attacking: bool = false
@export var attack_cooldown: float = 1.0
var attack_timer: float = 0.0


var is_hit: bool = false
@export var hit_duration: float = 0.3
var hit_timer: float = 0.0


var hit_count: int = 0


var is_reacting: bool = false
@export var react_duration: float = 0.5
var react_timer: float = 0.0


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
	
	
	player = get_tree().get_first_node_in_group("player")
	if not player:
		player = get_tree().get_first_node_in_group("character")
	if not player:
		player = get_tree().get_root().get_node_or_null("Node2D/Mc")
	if not player:
		player = get_tree().get_root().get_node_or_null("Mc")
	if not player:
		print("Skeleton: Player node not found! Check player groups or scene structure.")

	if sprite:
		sprite.play("idle")

	
	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)

	if hitbox_area:
		print("[Skeleton Chap1] Hitbox monitoring:", hitbox_area.monitoring)
		print("[Skeleton Chap1] Hitbox collision_mask:", hitbox_area.collision_mask)
		print("[Skeleton Chap1] Hitbox collision_layer:", hitbox_area.collision_layer)
		print("[Skeleton Chap1] Hitbox initial position:", hitbox_area.position)
		
		hitbox_area.monitoring = true
		hitbox_area.monitorable = true
		hitbox_area.collision_layer = 64
		hitbox_area.collision_mask = 1 + 2
		
		hitbox_area.position.x = 0
		print("[Skeleton Chap1] Hitbox centered at position:", hitbox_area.position)
		hitbox_area.body_entered.connect(_on_hitbox_body_entered)

	
	if player and player.has_signal("knife_attack_started"):
		player.connect("knife_attack_started", Callable(self, "_on_player_knife_attack"))


func _physics_process(delta):
	if is_dead:
		return

	
	if is_hit:
		hit_timer -= delta
		if hit_timer <= 0:
			is_hit = false
			if not is_attacking:
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	if is_reacting:
		react_timer -= delta
		if react_timer <= 0:
			is_reacting = false
			if not is_attacking and not is_hit:
				sprite.play("idle")
		velocity.x = 0
		move_and_slide()
		return

	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0:
			is_attacking = false
			if not is_hit:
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
			if sprite:
				sprite.play("walk")
			sprite.flip_h = direction.x < 0
		else:
			
			if not is_attacking:
				is_attacking = true
				attack_timer = attack_cooldown
				if sprite:
					sprite.play("attack")
			velocity.x = 0
	else:
		patrol()

	
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

	move_and_slide()


func patrol():
	var distance_from_start: float = global_position.x - start_position.x
	if abs(distance_from_start) >= patrol_distance:
		patrol_direction *= -1

	velocity.x = patrol_direction * patrol_speed
	if sprite:
		sprite.play("walk")


func take_damage(amount: int):
	if is_dead:
		return

	current_health -= amount
	print("Skeleton HP:", current_health)
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	is_hit = true
	hit_timer = hit_duration
	hit_count += 1
	if sprite:
		sprite.play("hit")

	
	if hit_count >= 2 or current_health <= 0:
		die()


func die():
	is_dead = true
	velocity = Vector2.ZERO
	if sprite:
		sprite.play("death")
	$CollisionShape2D.disabled = true
	
	await get_tree().create_timer(0.5).timeout
	queue_free()


func _on_detection_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player = body
		player_detected = true
		is_reacting = true
		react_timer = react_duration
		if sprite:
			sprite.play("react")

func _on_detection_area_body_exited(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		player_detected = false
		if sprite and not is_hit and not is_attacking:
			sprite.play("idle")

func _on_hitbox_body_entered(body: Node) -> void:
	print("[Skeleton] Hitbox entered by:", body.name, " Groups:", body.get_groups())
	
	
	if body.is_in_group("player_attack"):
		print("[Skeleton] ✓ Detected player attack! Taking damage")
		take_damage(1)
		return
	
	
	if body.get_parent() and (body.get_parent().is_in_group("player") or body.get_parent().is_in_group("character")):
		if body.name == "KnifeHitbox" or body.is_in_group("player_attack"):
			print("[Skeleton] ✓ Detected KnifeHitbox via parent check! Taking damage")
			take_damage(1)
			return
	
	
	if body.is_in_group("player") or body.is_in_group("character"):
		print("[Skeleton] Detected player contact! Dealing", attack_damage, "damage")
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
		else:
			print("[Skeleton] ERROR: Player doesn't have take_damage method!")


func on_player_attack() -> void:
	take_damage(1)
