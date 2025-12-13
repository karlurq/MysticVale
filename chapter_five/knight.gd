extends CharacterBody2D

@export var move_speed := 100
@export var patrol_distance := 100
@export var damage := 20  
@export var max_health := 2  
@export var attack_cooldown := 1.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_zone: Area2D = $DamageZone
@onready var death_sfx = $DeathSFX
@onready var attack_sfx = $AttackSFX
@onready var hurt_sfx = $HurtSFX
@onready var hit_sfx = get_node_or_null("Hitsfx")
@onready var health_bar = get_node_or_null("EnemyHealthBar")

const GRAVITY := 500.0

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
		damage_zone.collision_mask = 1 + 2 + 4
		damage_zone.position.x = 0  
		damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		damage_zone.area_entered.connect(_on_damage_zone_area_entered)
	else:
		push_error("DamageZone not found in the scene tree!")

	play_animation("idle")

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	velocity.y += GRAVITY * delta
	
	
	if player_in_range and damage_zone:
		var bodies = damage_zone.get_overlapping_bodies()
		for b in bodies:
			if b.is_in_group("character") or b.is_in_group("player"):
				
				if b.global_position.x < global_position.x:
					sprite.flip_h = false  
					direction = -1
				else:
					sprite.flip_h = true   
					direction = 1
				break

	if not is_attacking and not is_hurt:
		if player_in_range and can_attack:
			attack_player()
		else:
			if direction == 1 and global_position.x >= right_bound:
				direction = -1
			elif direction == -1 and global_position.x <= left_bound:
				direction = 1
			sprite.flip_h = direction > 0
			velocity.x = direction * move_speed
			if abs(velocity.x) > 0.1:
				play_animation("walk")
			else:
				play_animation("idle")
	else:
		velocity.x = 0
	move_and_slide()
	
	
func _on_damage_zone_body_entered(body: Node) -> void:
	if is_dead:
		return
	print("[Knight Ch5] DamageZone entered by:", body.name if body else "null", " Groups:", body.get_groups() if body else [])
	print("[Knight Ch5] Body class:", body.get_class() if body else "null")
	print("[Knight Ch5] Body parent:", body.get_parent().name if body and body.get_parent() else "no parent")
	
	
	if body.is_in_group("player_attack"):
		print("[Knight Ch5] ✓ Detected player attack hitbox! Taking damage")
		take_damage(1)
		return
	
	
	if body.get_parent() and (body.get_parent().is_in_group("player") or body.get_parent().is_in_group("character")):
		if body.name == "KnifeHitbox" or body.is_in_group("player_attack"):
			print("[Knight Ch5] ✓ Detected KnifeHitbox via parent check! Taking damage")
			take_damage(1)
			return
	
	
	if body.is_in_group("character") or body.is_in_group("player"):
		print("[Knight Ch5] Player body entered range")
		player_in_range = true
		
		if body.has_method("take_damage"):
			print("[Knight Ch5] Dealing contact damage to player:", damage)
			body.take_damage(damage)

func _on_damage_zone_body_exited(body: Node) -> void:
	if body.is_in_group("character") or body.is_in_group("player"):
		player_in_range = false
		if not is_dead and not is_attacking and not is_hurt:
			play_animation("idle")

func _on_damage_zone_area_entered(area: Area2D) -> void:
	if is_dead:
		return
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		take_damage(1)

func attack_player() -> void:
	is_attacking = true
	can_attack = false
	play_animation("attack")
	
	if attack_sfx:
		await get_tree().create_timer(0.76).timeout
		attack_sfx.play()

	await sprite.animation_finished

	if not is_dead and player_in_range:
		var bodies = damage_zone.get_overlapping_bodies()
		for b in bodies:
			if b.is_in_group("character") and b.has_method("take_damage"):
				b.take_damage(damage)

	is_attacking = false

	if not player_in_range and not is_dead and not is_hurt:
		play_animation("idle")

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func take_damage(amount: int) -> void:
	if is_dead:
		return
	current_health -= amount
	print("Enemy took damage:", amount, "Remaining health:", current_health)
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	is_hurt = true
	hurt_sfx.play()
	if sprite.sprite_frames.has_animation("hurt"):
		sprite.play("hurt")
	await sprite.animation_finished
	is_hurt = false
	if current_health <= 0:
		if sprite.sprite_frames.has_animation("death"):
			sprite.play("death")
		die()


func on_player_attack() -> void:
	
	take_damage(1)
		
func die() -> void:
	is_dead = true
	
	if death_sfx:
		death_sfx.play()
		
	play_animation("death")
	await sprite.animation_finished
	queue_free()

func play_animation(anim_name: String) -> void:
	if not sprite or not sprite.sprite_frames:
		return
	if sprite.sprite_frames.has_animation(anim_name) and sprite.animation != anim_name:
		sprite.play(anim_name)
