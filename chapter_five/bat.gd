extends CharacterBody2D

@export var damage := 20  
@export var max_health := 2  
@export var move_speed := 120
@export var attack_cooldown := 1.2
@export var min_hover_distance := 40.0  

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_zone: Area2D = $DamageZone
@onready var attack_sfx: AudioStreamPlayer2D = $AttackSFX
@onready var death_sfx: AudioStreamPlayer2D = $DeathSFX
@onready var hit_sfx = get_node_or_null("Hitsfx")
@onready var health_bar = get_node_or_null("EnemyHealthBar")

var current_health := max_health
var is_dead := false
var is_attacking := false
var is_hurt := false
var player_in_range := false
var can_attack := true
var player_ref: Node = null  

func _ready():
	add_to_group("enemies")  
	
	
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
		push_error("DamageZone not found!")

	play_animation("sleep")

func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	
	
	if player_ref and is_instance_valid(player_ref) and player_in_range and not is_attacking and not is_hurt:
		var distance_to_player: float = global_position.distance_to(player_ref.global_position)
		
		if distance_to_player < min_hover_distance * 0.7:
			
			var away_dir: Vector2 = (global_position - player_ref.global_position).normalized()
			velocity = away_dir * move_speed * 0.5
			move_and_slide()
		elif distance_to_player > min_hover_distance * 1.3:
			
			var toward_dir: Vector2 = (player_ref.global_position - global_position).normalized()
			velocity = toward_dir * move_speed * 0.5
			move_and_slide()
		else:
			
			velocity = Vector2.ZERO

	if player_in_range and not is_attacking and can_attack:
		attack_player()
	elif not player_in_range and not is_attacking and not is_hurt:
		play_animation("idle_fly")


func _on_damage_zone_body_entered(body: Node) -> void:
	
	if body.is_in_group("player_attack"):
		take_damage(1)  
		return
	
	
	if body.is_in_group("character") or body.is_in_group("player"):
		player_ref = body  
		player_in_range = true
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("wake_up"):
			play_animation("wake_up")
			await sprite.animation_finished

func _on_damage_zone_body_exited(body: Node) -> void:
	if body.is_in_group("character") or body.is_in_group("player"):
		player_ref = null  
		player_in_range = false

func _on_damage_zone_area_entered(area: Area2D) -> void:
	if is_dead:
		return
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		take_damage(1)
		velocity = Vector2.ZERO  
		if not is_dead and not is_attacking and not is_hurt:
			play_animation("idle_fly")


func on_player_attack() -> void:
	take_damage(1)

func attack_player() -> void:
	is_attacking = true
	can_attack = false
	play_animation("attack")

	if attack_sfx:
		await get_tree().create_timer(0.3).timeout
		attack_sfx.play()

	await sprite.animation_finished

	if not is_dead:
		var bodies = damage_zone.get_overlapping_bodies()
		for b in bodies:
			if b.is_in_group("character") and b.has_method("take_damage"):
				b.take_damage(damage)

	is_attacking = false
	if not player_in_range and not is_dead:
		play_animation("idle_fly")

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func take_damage(amount: int) -> void:
	if is_dead:
		return
	current_health -= amount
	print("[Bat] Took damage:", amount, " | Health:", current_health, "/", max_health)
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	is_hurt = true
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
		play_animation("hurt")
		await sprite.animation_finished
	else:
		
		await get_tree().create_timer(0.2).timeout
	
	is_hurt = false

	if current_health <= 0:
		die()
	else:
		if not player_in_range:
			play_animation("sleep")
		else:
			play_animation("idle_fly")

func die() -> void:
	if is_dead:
		return
	is_dead = true
	print("[Bat] Dying!")
	
	if death_sfx:
		death_sfx.play()
	
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("die"):
		play_animation("die")
		await sprite.animation_finished
	else:
		
		await get_tree().create_timer(0.3).timeout
	
	queue_free()

func play_animation(anim_name: String) -> void:
	if not sprite or not sprite.sprite_frames:
		return
	if sprite.sprite_frames.has_animation(anim_name) and sprite.animation != anim_name:
		sprite.play(anim_name)
