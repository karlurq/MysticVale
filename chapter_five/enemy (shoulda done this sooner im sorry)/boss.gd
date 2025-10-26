extends CharacterBody2D


@export var max_health := 300
@export var damage := 1  
@export var move_speed := 160.0  
@export var attack_range := 150.0  
@export var detection_range := 800.0  
@export var attack_cooldown := 1.8  
@export var chase_aggressiveness := 1.5

# Dungeon boundaries to keep boss inside
@export var min_x_boundary := 100.0
@export var max_x_boundary := 1900.0
@export var min_y_boundary := 200.0
@export var max_y_boundary := 750.0  


@export var enable_floating := true
@export var float_amplitude := 30.0  
@export var float_speed := 2.5 
@export var strafe_enabled := true  
@export var strafe_distance := 120.0  
@export var circle_movement := true  
@export var circle_radius := 100.0  
@export var circle_speed := 0.8  


@export var phase_2_hp_threshold := 60  
@export var phase_3_hp_threshold := 30  


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_zone: Area2D = $DamageZone
@onready var hitbox: Area2D = $Hitbox
@onready var death_sfx: AudioStreamPlayer2D = $DeathSFX
@onready var attack_sfx: AudioStreamPlayer2D = $AttackSFX
@onready var hurt_sfx: AudioStreamPlayer2D = $HurtSFX
@onready var health_bar = get_node_or_null("EnemyHealthBar")

const GRAVITY := 980.0


var current_health: int
var current_phase := 1
var is_dead := false
var is_attacking := false
var is_hurt := false
var player_in_range := false
var player_detected := false
var can_attack := true
var player_ref: Node = null
var battle_started := false


var direction := 1
var start_position: Vector2
var float_time := 0.0
var base_y_position := 0.0
var strafe_direction := 1
var strafe_time := 0.0
var circle_angle := 0.0
var orbit_center: Vector2
var random_drift := Vector2.ZERO
var drift_change_timer := 0.0

func _ready():
	
	await get_tree().process_frame
	
	add_to_group("enemies")
	add_to_group("boss")
	current_health = max_health
	start_position = global_position
	base_y_position = global_position.y
	orbit_center = global_position
	circle_angle = randf() * TAU  
	
	
	collision_layer = 64
	collision_mask = 1 + 2 + 16  # Layer 1 (platforms), Layer 2 (player), Layer 5 (walls)
	
	
	if damage_zone and is_instance_valid(damage_zone):
		damage_zone.monitoring = true
		damage_zone.monitorable = true
		damage_zone.collision_layer = 64
		damage_zone.collision_mask = 1 + 2 + 16  # Layer 1 (platforms), Layer 2 (player), Layer 5 (walls)
		if not damage_zone.body_entered.is_connected(_on_damage_zone_body_entered):
			damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		if not damage_zone.body_exited.is_connected(_on_damage_zone_body_exited):
			damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		if not damage_zone.area_entered.is_connected(_on_damage_zone_area_entered):
			damage_zone.area_entered.connect(_on_damage_zone_area_entered)
		print("[Boss] DamageZone configured - radius 171")
	
	
	if hitbox and is_instance_valid(hitbox):
		hitbox.monitoring = true
		hitbox.monitorable = true
		hitbox.collision_layer = 64
		hitbox.collision_mask = 2  
		if not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox.body_entered.connect(_on_hitbox_body_entered)
		if not hitbox.area_entered.is_connected(_on_hitbox_area_entered):
			hitbox.area_entered.connect(_on_hitbox_area_entered)
		print("[Boss] Hitbox configured - detects player attacks")
	
	play_animation("idle")
	print("[Boss] ⚔️ CHAPTER 5 BOSS READY! HP:", current_health, "/", max_health, "| Phase:", current_phase)

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	
	float_time += delta * float_speed
	strafe_time += delta
	circle_angle += delta * circle_speed
	drift_change_timer += delta
	
	
	if drift_change_timer > 1.5:
		random_drift = Vector2(randf_range(-1, 1), randf_range(-0.5, 0.5)).normalized() * 40.0
		drift_change_timer = 0.0
	
	
	if enable_floating:
		
		if not is_on_floor():
			velocity.y += GRAVITY * 0.2 * delta
		else:
			velocity.y = 0
		
		
		var float_offset = sin(float_time) * float_amplitude
		var float_wobble = cos(float_time * 1.5) * (float_amplitude * 0.3)  
		var desired_y = base_y_position + float_offset + float_wobble
		# Clamp the floating position to stay within boundaries
		global_position.y = clamp(desired_y, min_y_boundary, max_y_boundary)
	else:
		
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		else:
			velocity.y = 0
	
	
	if player_detected and player_ref and is_instance_valid(player_ref):
		if player_ref.global_position.x < global_position.x:
			# Player is to the left, boss should face left
			sprite.flip_h = false
			direction = -1
		else:
			# Player is to the right, boss should face right
			sprite.flip_h = true
			direction = 1
	
	
	if not is_attacking and not is_hurt:
		
		if player_ref and is_instance_valid(player_ref):
			var distance = global_position.distance_to(player_ref.global_position)
			var distance_x = abs(player_ref.global_position.x - global_position.x)
			var distance_y = player_ref.global_position.y - global_position.y
			
			
			if distance > detection_range * 2.5:
				print("[Boss] ❌ Player too far (", round(distance), " units), resetting...")
				player_detected = false
				player_ref = null
				return
			
			
			if abs(velocity.x) < 5.0 and distance > attack_range:
				print("[Boss] ⚠️ Low velocity detected, forcing re-engagement!")
			
			
			orbit_center = player_ref.global_position
			
			
			var speed_multiplier = get_phase_speed_multiplier()
			var chase_speed = move_speed * speed_multiplier * chase_aggressiveness
			
			
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ✅ CHASING | Dist:", round(distance), "/", detection_range, "| Vel:", round(velocity.x), "| Pos:", round(global_position.x))
			
			
			if distance <= attack_range and can_attack:
				
				if circle_movement:
					var circle_offset_x = cos(circle_angle) * 30.0
					velocity.x = direction * chase_speed * 0.4 + circle_offset_x
				else:
					velocity.x = direction * chase_speed * 0.4  
				print("[Boss] In attack range! Attacking...")
				attack_player()
			
			elif distance <= detection_range:
				
				var to_player_vec = (player_ref.global_position - global_position).normalized()
				
				
				if distance > attack_range * 2.0:
					
					velocity.x = to_player_vec.x * chase_speed * 1.3  
					
					
					if enable_floating and abs(distance_y) > 30:
						base_y_position += sign(distance_y) * 70.0 * delta * speed_multiplier
				elif distance > attack_range * 1.2:
					
					var circle_offset = Vector2(cos(circle_angle), sin(circle_angle) * 0.3) * circle_radius * 0.15
					velocity.x = (to_player_vec.x * chase_speed) + circle_offset.x
					
					
					if enable_floating and abs(distance_y) > 25:
						base_y_position += sign(distance_y) * 60.0 * delta * speed_multiplier
				else:
					
					
					velocity.x = to_player_vec.x * chase_speed * 1.2  
					
					
					if enable_floating and abs(distance_y) > 20:
						base_y_position += sign(distance_y) * 65.0 * delta * speed_multiplier
				
				if not is_attacking:
					play_animation("idle")  
			else:
				
				velocity.x = direction * move_speed * 0.5
				if not is_attacking:
					play_animation("idle")
		else:
			
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ⭕ IDLE | No player detected, floating in circles...")
			
			if enable_floating:
				if circle_movement:
					
					orbit_center = start_position
					var circle_x = cos(circle_angle) * circle_radius
					var circle_y = sin(circle_angle) * circle_radius * 0.6
					
					
					var target_x = orbit_center.x + circle_x
					var target_base_y = start_position.y + circle_y
					
					velocity.x = (target_x - global_position.x) * 2.0  
					base_y_position = lerp(base_y_position, target_base_y, delta * 2.0)
				else:
					
					velocity.x = sin(float_time * 0.5) * 30.0 + random_drift.x
					base_y_position += random_drift.y * delta
			else:
				velocity.x = 0
			play_animation("idle")
	else:
		
		if Engine.get_process_frames() % 90 == 0:
			print("[Boss] 🔄 ATTACKING/HURT | is_attacking:", is_attacking, "| is_hurt:", is_hurt, "| has_player:", player_ref != null)
		
		if player_ref and is_instance_valid(player_ref):
			var distance = global_position.distance_to(player_ref.global_position)
			var to_player_vec = (player_ref.global_position - global_position).normalized()
			
			
			if is_attacking:
				if distance > attack_range * 1.2:
					
					velocity.x = to_player_vec.x * move_speed * 0.5
					if Engine.get_process_frames() % 90 == 0:
						print("[Boss] 🏃 Following during attack (escaping)")
				else:
					
					if circle_movement:
						var circle_offset_x = cos(circle_angle * 2.0) * 25.0
						velocity.x = to_player_vec.x * move_speed * 0.3 + circle_offset_x
					else:
						velocity.x = to_player_vec.x * move_speed * 0.3
			else:
				
				velocity.x = to_player_vec.x * move_speed * 0.15
		else:
			velocity.x = 0
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ⚠️ No player ref during attack/hurt state!")
	
	# Clamp position to keep boss inside dungeon boundaries BEFORE moving
	global_position.x = clamp(global_position.x, min_x_boundary, max_x_boundary)
	global_position.y = clamp(global_position.y, min_y_boundary, max_y_boundary)
	base_y_position = clamp(base_y_position, min_y_boundary, max_y_boundary)
	
	# Also prevent velocity from pushing boss out of bounds
	var next_x = global_position.x + velocity.x * get_physics_process_delta_time()
	if next_x < min_x_boundary or next_x > max_x_boundary:
		velocity.x = 0
	
	var next_y = global_position.y + velocity.y * get_physics_process_delta_time()
	if next_y < min_y_boundary or next_y > max_y_boundary:
		velocity.y = 0
	
	move_and_slide()
	
	# Force clamp position AFTER move_and_slide() to handle any physics collisions
	# that might have pushed the boss outside boundaries
	global_position.x = clamp(global_position.x, min_x_boundary, max_x_boundary)
	global_position.y = clamp(global_position.y, min_y_boundary, max_y_boundary)




func _on_damage_zone_body_entered(body: Node) -> void:
	if is_dead:
		return
	
	
	if body.is_in_group("character") or body.is_in_group("player"):
		print("[Boss] 👁️ PLAYER DETECTED! Starting chase!")
		player_in_range = true
		player_detected = true
		player_ref = body

func _on_damage_zone_body_exited(body: Node) -> void:
	if body.is_in_group("character") or body.is_in_group("player"):
		player_in_range = false
		
		print("[Boss] Player left DamageZone, but still tracking...")

func _on_damage_zone_area_entered(area: Node) -> void:
	if is_dead:
		return
	
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		print("[Boss] Hit by player attack area!")
		take_damage(1)


func _on_hitbox_body_entered(body: Node) -> void:
	if is_dead:
		return
	
	print("[Boss Hitbox] Body entered:", body.name if body else "null")
	
	
	if body.is_in_group("player_attack"):
		print("[Boss] ⚔️ Hit by player attack!")
		take_damage(1)

func _on_hitbox_area_entered(area: Node) -> void:
	if is_dead:
		return
	
	print("[Boss Hitbox] Area entered:", area.name if area else "null")
	
	
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		print("[Boss] ⚔️ Hit by player knife!")
		take_damage(1)


func on_player_attack() -> void:
	take_damage(1)

func attack_player() -> void:
	if is_attacking or not can_attack or is_dead:
		return
	
	is_attacking = true
	can_attack = false
	
	print("[Boss] 🗡️ ATTACKING! Phase:", current_phase, "| Player distance:", round(global_position.distance_to(player_ref.global_position)) if player_ref else "NO PLAYER")
	
	
	var attack_anim = "attack"
	
	
	if sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation(attack_anim):
			sprite.play(attack_anim)
		elif sprite.sprite_frames.has_animation("Attack"):
			sprite.play("Attack")
		else:
			print("[Boss] WARNING: No attack animation found!")
	
	
	if attack_sfx:
		attack_sfx.play()
	
	
	await get_tree().create_timer(0.3).timeout
	
	
	if not is_inside_tree() or is_dead:
		is_attacking = false
		can_attack = true
		return
	
	
	if player_ref and is_instance_valid(player_ref):
		var distance = global_position.distance_to(player_ref.global_position)
		if distance <= attack_range * 1.3:  
			if player_ref.has_method("take_damage"):
				player_ref.take_damage(damage)
				print("[Boss] 💥 Dealt", damage, "hit(s) to player!")
		else:
			print("[Boss] ❌ Missed! Player distance:", round(distance))
	
	
	await get_tree().create_timer(0.3).timeout
	
	
	if not is_inside_tree() or is_dead:
		is_attacking = false
		can_attack = true
		return
	
	is_attacking = false
	print("[Boss] ✅ Attack finished, resuming chase!")
	
	if not is_dead and not is_hurt:
		play_animation("idle")
	
	
	var cooldown = (attack_cooldown * 0.8) / get_phase_speed_multiplier()
	await get_tree().create_timer(cooldown).timeout
	
	if not is_dead and is_inside_tree():
		can_attack = true
		print("[Boss] ⚔️ Ready to attack again! Resuming pursuit...")

func take_damage(amount: int) -> void:
	if is_dead or is_hurt:
		return
	
	current_health -= amount
	print("[Boss] ⚔️ Took", amount, "damage! HP:", current_health, "/", max_health, "| Player ref:", player_ref != null)
	
	
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	
	if hurt_sfx:
		hurt_sfx.play()
	
	
	if sprite and is_instance_valid(sprite):
		sprite.modulate = Color(1.2, 0.4, 0.4)  
		await get_tree().create_timer(0.08).timeout
		if sprite and is_instance_valid(sprite):
			sprite.modulate = Color(1, 1, 1)  
	
	
	if not is_inside_tree():
		return
	
	
	var health_percent = (float(current_health) / float(max_health)) * 100.0
	
	if current_phase == 1 and health_percent <= phase_2_hp_threshold:
		enter_phase_2()
	elif current_phase == 2 and health_percent <= phase_3_hp_threshold:
		enter_phase_3()
	
	
	if current_health <= 0:
		die()
	elif not is_attacking:
		
		is_hurt = true
		await get_tree().create_timer(0.15).timeout
		
		
		if is_inside_tree():
			is_hurt = false
			print("[Boss] ✅ Hurt state cleared, resuming chase!")
			if not is_dead and not is_attacking:
				play_animation("idle")

func die() -> void:
	if is_dead:
		return
	
	is_dead = true
	velocity = Vector2.ZERO
	is_attacking = false
	is_hurt = false
	can_attack = false
	
	print("[Boss] 💀 BOSS DEFEATED! 💀")
	
	
	if death_sfx:
		death_sfx.play()
	
	
	if sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation("death"):
			sprite.play("death")
			print("[Boss] Playing death animation")
		elif sprite.sprite_frames.has_animation("Death"):
			sprite.play("Death")
	
	
	await get_tree().create_timer(2.0).timeout
	
	print("[Boss] Removing boss from scene...")
	queue_free()



func enter_phase_2() -> void:
	if current_phase >= 2:
		return
	
	current_phase = 2
	print("[Boss] ⚔️⚔️ ENTERING PHASE 2! BOSS ENRAGED! ⚔️⚔️")
	
	
	move_speed = 200.0  
	attack_cooldown = 1.5
	attack_range = 170.0  
	chase_aggressiveness = 1.8  
	float_speed = 3.0  
	float_amplitude = 35.0  
	circle_speed = 1.2  
	circle_radius = 120.0  
	detection_range = 1000.0  
	
	
	if sprite:
		for i in range(3):
			sprite.modulate = Color(1.5, 0.5, 0.5)
			await get_tree().create_timer(0.15).timeout
			sprite.modulate = Color(1, 1, 1)
			await get_tree().create_timer(0.15).timeout

func enter_phase_3() -> void:
	if current_phase >= 3:
		return
	
	current_phase = 3
	print("[Boss] 💀💀💀 ENTERING PHASE 3! BOSS IS ENRAGED! 💀💀💀")
	
	
	move_speed = 250.0  
	attack_cooldown = 1.2
	attack_range = 200.0  
	damage = 1  
	chase_aggressiveness = 2.2  
	float_speed = 4.5  
	float_amplitude = 40.0  
	strafe_distance = 150.0  
	circle_speed = 1.8  
	circle_radius = 140.0  
	detection_range = 1200.0  
	
	
	if sprite:
		for i in range(5):
			sprite.modulate = Color(2, 0.3, 0.3)
			await get_tree().create_timer(0.1).timeout
			sprite.modulate = Color(1, 1, 1)
			await get_tree().create_timer(0.1).timeout

func get_phase_speed_multiplier() -> float:
	match current_phase:
		1: return 1.0
		2: return 1.3
		3: return 1.6
		_: return 1.0


func play_animation(anim_name: String) -> void:
	if not sprite or not sprite.sprite_frames:
		return
	
	
	if sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)
	elif sprite.sprite_frames.has_animation(anim_name.capitalize()):
		if sprite.animation != anim_name.capitalize():
			sprite.play(anim_name.capitalize())
	elif sprite.sprite_frames.has_animation(anim_name.to_lower()):
		if sprite.animation != anim_name.to_lower():
			sprite.play(anim_name.to_lower())
