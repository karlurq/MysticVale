extends CharacterBody2D

@export var damage := 20  
@export var max_health := 2  
@export var attack_cooldown := 1.5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_zone: Area2D = $DamageZone
@onready var hit_sfx = get_node_or_null("Hitsfx")
@onready var health_bar = get_node_or_null("EnemyHealthBar")

var current_health := max_health
var is_dead := false
var is_attacking := false
var can_attack := true
var player_in_range := false

func _ready():
	add_to_group("enemies")
	
	
	collision_layer = 64
	collision_mask = 1 + 2
	
	if damage_zone:
		damage_zone.monitoring = true
		damage_zone.monitorable = true
		damage_zone.collision_layer = 64
		damage_zone.collision_mask = 1 + 2
		damage_zone.position.x = 0  
		damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		damage_zone.area_entered.connect(_on_damage_zone_area_entered)
	
	play_animation("idle")

func _physics_process(_delta):
	if is_dead:
		return
	if player_in_range and can_attack and not is_attacking:
		attack_player()

func _on_damage_zone_body_entered(body: Node):
	if is_dead:
		return
	print("[Mimic] DamageZone entered by:", body.name, " Groups:", body.get_groups())
	
	
	if body.is_in_group("player_attack"):
		print("[Mimic] Detected player attack! Taking damage")
		take_damage(1)
	
	elif body.is_in_group("character") or body.is_in_group("player"):
		print("[Mimic] Player entered range")
		player_in_range = true
		
		if body.has_method("take_damage"):
			print("[Mimic] Dealing contact damage:", damage)
			body.take_damage(damage)

func _on_damage_zone_body_exited(body: Node):
	if body.is_in_group("character") or body.is_in_group("player"):
		player_in_range = false

func _on_damage_zone_area_entered(area: Area2D) -> void:
	if is_dead:
		return
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		take_damage(1)
		if not is_dead and not is_attacking:
			play_animation("idle")

func attack_player():
	is_attacking = true
	can_attack = false
	play_animation("attack")
	await sprite.animation_finished

	if not is_dead:
		var bodies = damage_zone.get_overlapping_bodies()
		for b in bodies:
			if b.is_in_group("character") and b.has_method("take_damage"): 
				b.take_damage(damage)

	is_attacking = false
	if not is_dead:
		play_animation("idle")

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func take_damage(amount: int):
	if is_dead:
		return
	current_health -= amount
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hit_sfx:
		hit_sfx.play()
	
	if sprite.sprite_frames.has_animation("hurt"):
		sprite.play("hurt")
	await sprite.animation_finished

	if current_health <= 0:
		die()
	else:
		play_animation("idle")


func on_player_attack() -> void:
	
	take_damage(1)

func die():
	is_dead = true
	play_animation("death")
	await sprite.animation_finished
	queue_free()

func play_animation(anim: String):
	if sprite.sprite_frames.has_animation(anim):
		if sprite.animation != anim:
			sprite.play(anim)
