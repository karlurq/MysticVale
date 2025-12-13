extends CharacterBody2D

@export var move_speed := 100
@export var chase_speed := 150
@export var patrol_distance := 100
@export var detection_range := 300.0
@export var attack_range := 80.0
@export var damage := 20  
@export var max_health := 2  
@export var attack_cooldown := 1.0

@onready var sprite: AnimatedSprite2D = $Ghost
@onready var damage_zone: Area2D = $DamageZone
@onready var edge_ray: RayCast2D = get_node_or_null("EdgeRay")
@onready var death_sfx = $DeathSFX
@onready var attack_sfx = $AttackSFX
@onready var hurt_sfx = $HurtSFX
@onready var hit_sfx = get_node_or_null("Hitsfx")
@onready var health_bar = get_node_or_null("EnemyHealthBar")

const GRAVITY := 500.0  # UNUSED for ghost; kept only for reference

var current_health := max_health
var start_position: Vector2
var direction := 1
var is_dead := false
var is_attacking := false
var is_hurt := false
var player_in_range := false
var can_attack := true

var left_bound: float
var right_bound: float

func _ready():
	add_to_group("enemies")  
	start_position = global_position
	left_bound = start_position.x - patrol_distance
	right_bound = start_position.x + patrol_distance
	
	
	collision_layer = 64
	collision_mask = 1

	if damage_zone:
		damage_zone.monitoring = true
		damage_zone.monitorable = true
		damage_zone.collision_layer = 64
		# Detect terrain (1), other enemies/areas (2), and the player body on layer 4
		damage_zone.collision_mask = 1 + 2 + 4
		damage_zone.position.x = 0  
		damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		damage_zone.area_entered.connect(_on_damage_zone_area_entered)

	play_animation("walk")
	print("Ghost HP:", current_health)

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	# Ghost is a floating enemy: keep vertical velocity at 0 so it never falls.
	velocity.y = 0

	
	var player_ref = null
	if damage_zone:
		var bodies = damage_zone.get_overlapping_bodies()
		for b in bodies:
			if b.is_in_group("character") or b.is_in_group("player"):
				player_ref = b
				player_in_range = true
				break
	
	# Update edge ray to always point in the current movement direction and detect missing floor
	if edge_ray and is_on_floor():
		edge_ray.position.x = direction * 20.0
		edge_ray.force_raycast_update()
		if not edge_ray.is_colliding():
			# About to walk off a ledge; turn around instead of falling
			direction *= -1
			velocity.x = 0

	if not is_attacking and not is_hurt:
		if player_ref:
			var distance_to_player = global_position.distance_to(player_ref.global_position)
			
			
			if player_ref.global_position.x < global_position.x:
				sprite.flip_h = false  
				direction = -1
			else:
				sprite.flip_h = true   
				direction = 1
			
			
			if distance_to_player <= attack_range and can_attack:
				start_attack()
			
			elif distance_to_player <= detection_range:
				velocity.x = direction * chase_speed
				play_animation("walk")
			else:
				_patrol()
		else:
			player_in_range = false
			_patrol()
	else:
		velocity.x = 0

	move_and_slide()


func _patrol():
	if direction == 1 and global_position.x >= right_bound:
		direction = -1
	elif direction == -1 and global_position.x <= left_bound:
		direction = 1

	if sprite:
		sprite.flip_h = direction > 0

	velocity.x = direction * move_speed

	if abs(velocity.x) > 0.1:
		play_animation("walk")
	else:
		play_animation("idle")

func _on_damage_zone_body_entered(body: Node) -> void:
	if is_dead:
		return
	print("[Ghost] DamageZone entered by:", body.name, " Groups:", body.get_groups())
	
	
	if body.is_in_group("player_attack"):
		print("[Ghost] Detected player attack! Taking damage")
		take_damage(1)
	
	elif body.is_in_group("character") or body.is_in_group("player"):
		print("[Ghost] Player entered range")
		player_in_range = true
		
		if body.has_method("take_damage"):
			print("[Ghost] Dealing contact damage:", damage)
			body.take_damage(damage)

func _on_damage_zone_body_exited(body: Node) -> void:
	if body.is_in_group("character") or body.is_in_group("player"):
		player_in_range = false
		if not is_dead and not is_attacking and not is_hurt:
			play_animation("walk")

func _on_damage_zone_area_entered(area: Area2D) -> void:
	if is_dead:
		return
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		take_damage(1)


func on_player_attack() -> void:
	take_damage(1)


func start_attack():
	if is_dead or is_attacking:
		return

	is_attacking = true
	can_attack = false
	play_animation("attack")

	if attack_sfx:
		attack_sfx.play()

	
	if damage_zone:
		for b in damage_zone.get_overlapping_bodies():
			if b.is_in_group("character") and b.has_method("take_damage"):
				b.take_damage(damage)
				

	
	var cd_timer = Timer.new()
	cd_timer.one_shot = true
	cd_timer.wait_time = attack_cooldown
	add_child(cd_timer)
	cd_timer.timeout.connect(func():
		is_attacking = false
		can_attack = true
		if not player_in_range:
			play_animation("walk")
		cd_timer.queue_free()
	)
	cd_timer.start()


func take_damage(amount: int) -> void:
	if is_dead:
		return

	current_health -= amount
	print("Ghost HP:", current_health) 
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()

	is_hurt = true
	if hurt_sfx:
		hurt_sfx.play()
	if sprite and sprite.sprite_frames.has_animation("hurt"):
		play_animation("hurt")

	var hurt_timer = Timer.new()
	hurt_timer.one_shot = true
	hurt_timer.wait_time = 0.5
	add_child(hurt_timer)
	hurt_timer.timeout.connect(func():
		is_hurt = false
		hurt_timer.queue_free()
	)
	hurt_timer.start()

	if current_health <= 0:
		die()


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	is_attacking = false
	is_hurt = false
	player_in_range = false
	can_attack = false

	
	for child in get_children():
		if child is Timer:
			child.stop()
			child.queue_free()

	
	if death_sfx:
		death_sfx.play()
	if sprite and sprite.sprite_frames.has_animation("death"):
		sprite.play("death")

	
	var death_anim_length = 1.5 
	var death_timer = Timer.new()
	death_timer.one_shot = true
	death_timer.wait_time = death_anim_length
	add_child(death_timer)
	death_timer.timeout.connect(func():
		queue_free()
		death_timer.queue_free()
	)
	death_timer.start()


func play_animation(anim_name: String) -> void:
	if sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation(anim_name) and sprite.animation != anim_name:
			sprite.play(anim_name)
