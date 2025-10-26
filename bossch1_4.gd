extends CharacterBody2D

## Chapter 1 Boss - Fully Functional Boss Fight Script

# Stats
@export var max_health := 150
@export var damage := 1  # Damage in hits (player has 5 hits total)
@export var move_speed := 160.0  # Increased for more aggressive chase
@export var attack_range := 150.0  # Larger attack range for more aggressive attacks
@export var detection_range := 800.0  # Much larger detection range
@export var attack_cooldown := 1.8  # Faster cooldown for more aggression
@export var chase_aggressiveness := 1.5  # Multiplier for chase behavior

# Floating/Hovering
@export var enable_floating := true
@export var float_amplitude := 30.0  # How much to bob up/down
@export var float_speed := 2.5  # Speed of bobbing
@export var strafe_enabled := true  # Move side-to-side while approaching
@export var strafe_distance := 120.0  # How far to strafe
@export var circle_movement := true  # Orbital floating pattern
@export var circle_radius := 100.0  # Radius of circular movement
@export var circle_speed := 0.8  # Speed of circular motion

# Boss Phases
@export var phase_2_hp_threshold := 60  # Enters phase 2 at 60% HP
@export var phase_3_hp_threshold := 30  # Enters phase 3 at 30% HP

# References
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_zone: Area2D = $DamageZone
@onready var hitbox: Area2D = $Hitbox
@onready var battle_music_trigger: Area2D = $Area2D
@onready var battle_music: AudioStreamPlayer = $Area2D/AudioStreamPlayer

const GRAVITY := 980.0

# State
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

# Music management
var paused_bgm_players: Array[AudioStreamPlayer] = []
var paused_bgm_volumes: Array[float] = []

# Movement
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
	add_to_group("enemies")
	add_to_group("boss")
	current_health = max_health
	start_position = global_position
	base_y_position = global_position.y
	orbit_center = global_position
	circle_angle = randf() * TAU  # Random starting angle
	
	# Set collision layers - Boss on layer 64
	collision_layer = 64
	collision_mask = 1 + 2  # Detect player body + player attack
	
	# Setup damage zone (large detection area)
	if damage_zone:
		damage_zone.monitoring = true
		damage_zone.monitorable = true
		damage_zone.collision_layer = 64
		damage_zone.collision_mask = 1 + 2
		damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		damage_zone.area_entered.connect(_on_damage_zone_area_entered)
		print("[Boss] DamageZone configured - radius 400")
	
	# Setup hitbox (body collision for taking damage from player)
	if hitbox:
		hitbox.monitoring = true
		hitbox.monitorable = true
		hitbox.collision_layer = 64
		hitbox.collision_mask = 2  # Only detect player attacks (layer 2)
		hitbox.body_entered.connect(_on_hitbox_body_entered)
		hitbox.area_entered.connect(_on_hitbox_area_entered)
		print("[Boss] Hitbox configured - detects player attacks")
	
	# Setup battle music trigger (Area2D)
	if battle_music_trigger:
		battle_music_trigger.monitoring = true
		battle_music_trigger.collision_mask = 1  # Detect player only
		battle_music_trigger.body_entered.connect(_on_battle_music_trigger_entered)
		battle_music_trigger.body_exited.connect(_on_battle_music_trigger_exited)
		print("[Boss] Battle music trigger configured - radius 731")
	
	# Setup battle music
	if battle_music:
		battle_music.volume_db = 0
		battle_music.bus = "Master"
		print("[Boss] Battle music ready!")
	
	play_animation("idle")
	print("[Boss] ⚔️ BOSS READY! HP:", current_health, "/", max_health, "| Phase:", current_phase)

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	# Update floating time
	float_time += delta * float_speed
	strafe_time += delta
	circle_angle += delta * circle_speed
	drift_change_timer += delta
	
	# Update random drift direction periodically
	if drift_change_timer > 1.5:
		random_drift = Vector2(randf_range(-1, 1), randf_range(-0.5, 0.5)).normalized() * 40.0
		drift_change_timer = 0.0
	
	# Apply gravity (reduced if floating)
	if enable_floating:
		# Very light gravity for floating effect
		if not is_on_floor():
			velocity.y += GRAVITY * 0.2 * delta
		else:
			velocity.y = 0
		
		# Apply floating bob up/down with more pronounced motion
		var float_offset = sin(float_time) * float_amplitude
		var float_wobble = cos(float_time * 1.5) * (float_amplitude * 0.3)  # Secondary wobble
		global_position.y = base_y_position + float_offset + float_wobble
	else:
		# Normal gravity
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		else:
			velocity.y = 0
	
	# Face the player when detected
	if player_detected and player_ref and is_instance_valid(player_ref):
		if player_ref.global_position.x < global_position.x:
			# Player is to the LEFT, face LEFT
			sprite.flip_h = true
			direction = -1
		else:
			# Player is to the RIGHT, face RIGHT
			sprite.flip_h = false
			direction = 1
	
	# AI Behavior - AGGRESSIVE ACTIVE CHASE
	if not is_attacking and not is_hurt:
		# Check player reference for chasing
		if player_ref and is_instance_valid(player_ref):
			var distance = global_position.distance_to(player_ref.global_position)
			var distance_x = abs(player_ref.global_position.x - global_position.x)
			var distance_y = player_ref.global_position.y - global_position.y
			
			# Reset player_ref only if EXTREMELY far away
			if distance > detection_range * 2.5:
				print("[Boss] ❌ Player too far (", round(distance), " units), resetting...")
				player_detected = false
				player_ref = null
				return
			
			# Force re-engagement if boss seems stuck
			if abs(velocity.x) < 5.0 and distance > attack_range:
				print("[Boss] ⚠️ Low velocity detected, forcing re-engagement!")
			
			# Update orbit center to player position when chasing
			orbit_center = player_ref.global_position
			
			# Calculate chase parameters
			var speed_multiplier = get_phase_speed_multiplier()
			var chase_speed = move_speed * speed_multiplier * chase_aggressiveness
			
			# Debug output every 90 frames (about every 1.5 seconds)
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ✅ CHASING | Dist:", round(distance), "/", detection_range, "| Vel:", round(velocity.x), "| Pos:", round(global_position.x))
			
			# If close enough to attack
			if distance <= attack_range and can_attack:
				# Circle around player while preparing attack
				if circle_movement:
					var circle_offset_x = cos(circle_angle) * 30.0
					velocity.x = direction * chase_speed * 0.4 + circle_offset_x
				else:
					velocity.x = direction * chase_speed * 0.4  # Slow approach but still moving
				print("[Boss] In attack range! Attacking...")
				attack_player()
			# ACTIVE AGGRESSIVE CHASE - Always chase if player detected and within range
			elif distance <= detection_range:
				# Calculate direction to player for more accurate following
				var to_player_vec = (player_ref.global_position - global_position).normalized()
				
				# DIRECT AGGRESSIVE PURSUIT - continuously follow player
				if distance > attack_range * 2.0:
					# Far away - VERY direct chase
					velocity.x = to_player_vec.x * chase_speed * 1.3  # Extra speed boost
					
					# Aggressively match player height
					if enable_floating and abs(distance_y) > 30:
						base_y_position += sign(distance_y) * 70.0 * delta * speed_multiplier
				elif distance > attack_range * 1.2:
					# Medium range - Follow with slight orbital movement
					var circle_offset = Vector2(cos(circle_angle), sin(circle_angle) * 0.3) * circle_radius * 0.15
					velocity.x = (to_player_vec.x * chase_speed) + circle_offset.x
					
					# Actively adjust height to player
					if enable_floating and abs(distance_y) > 25:
						base_y_position += sign(distance_y) * 60.0 * delta * speed_multiplier
				else:
					# Close range but just outside attack range - FOLLOW CLOSELY
					# Use direct vector to player for precise following
					velocity.x = to_player_vec.x * chase_speed * 1.2  # Fast close-in
					
					# Very quick height adjustment to stay at player level
					if enable_floating and abs(distance_y) > 20:
						base_y_position += sign(distance_y) * 65.0 * delta * speed_multiplier
				
				if not is_attacking:
					play_animation("idle")  # Use idle as movement animation
			else:
				# Player out of range - still try to find them
				velocity.x = direction * move_speed * 0.5
				if not is_attacking:
					play_animation("idle")
		else:
			# No player detected - Active idle floating in circular patterns
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ⭕ IDLE | No player detected, floating in circles...")
			
			if enable_floating:
				if circle_movement:
					# Float in circles around starting position
					orbit_center = start_position
					var circle_x = cos(circle_angle) * circle_radius
					var circle_y = sin(circle_angle) * circle_radius * 0.6
					
					# Move toward the circle position
					var target_x = orbit_center.x + circle_x
					var target_base_y = start_position.y + circle_y
					
					velocity.x = (target_x - global_position.x) * 2.0  # Smooth movement
					base_y_position = lerp(base_y_position, target_base_y, delta * 2.0)
				else:
					# Drift around randomly
					velocity.x = sin(float_time * 0.5) * 30.0 + random_drift.x
					base_y_position += random_drift.y * delta
			else:
				velocity.x = 0
			play_animation("idle")
	else:
		# When attacking or hurt, ACTIVELY FOLLOW the player
		if Engine.get_process_frames() % 90 == 0:
			print("[Boss] 🔄 ATTACKING/HURT | is_attacking:", is_attacking, "| is_hurt:", is_hurt, "| has_player:", player_ref != null)
		
		if player_ref and is_instance_valid(player_ref):
			var distance = global_position.distance_to(player_ref.global_position)
			var to_player_vec = (player_ref.global_position - global_position).normalized()
			
			# Continue following during attack - don't let player escape!
			if is_attacking:
				if distance > attack_range * 1.2:
					# Player is escaping - follow more aggressively
					velocity.x = to_player_vec.x * move_speed * 0.5
					if Engine.get_process_frames() % 90 == 0:
						print("[Boss] 🏃 Following during attack (escaping)")
				else:
					# Stay close and circle
					if circle_movement:
						var circle_offset_x = cos(circle_angle * 2.0) * 25.0
						velocity.x = to_player_vec.x * move_speed * 0.3 + circle_offset_x
					else:
						velocity.x = to_player_vec.x * move_speed * 0.3
			else:
				# When hurt, still drift toward player
				velocity.x = to_player_vec.x * move_speed * 0.15
		else:
			velocity.x = 0
			if Engine.get_process_frames() % 90 == 0:
				print("[Boss] ⚠️ No player ref during attack/hurt state!")
	
	move_and_slide()

# ===== COMBAT SYSTEM =====

# DamageZone detects the player entering range
func _on_damage_zone_body_entered(body: Node) -> void:
	if is_dead:
		return
	
	# Detect player entering range
	if body.is_in_group("character") or body.is_in_group("player"):
		print("[Boss] 👁️ PLAYER DETECTED! Starting chase!")
		player_in_range = true
		player_detected = true
		player_ref = body

func _on_damage_zone_body_exited(body: Node) -> void:
	if body.is_in_group("character") or body.is_in_group("player"):
		player_in_range = false
		# DON'T reset player_ref here - keep chasing!
		# Boss will keep tracking player as long as they're in detection range
		print("[Boss] Player left DamageZone, but still tracking...")

func _on_damage_zone_area_entered(area: Node) -> void:
	if is_dead:
		return
	
	# Detect player's attack area/hitbox
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		print("[Boss] Hit by player attack area!")
		take_damage(1)

# Hitbox detects player attacks
func _on_hitbox_body_entered(body: Node) -> void:
	if is_dead:
		return
	
	print("[Boss Hitbox] Body entered:", body.name if body else "null")
	
	# Check if this is the player's attack hitbox
	if body.is_in_group("player_attack"):
		print("[Boss] ⚔️ Hit by player attack!")
		take_damage(1)

func _on_hitbox_area_entered(area: Node) -> void:
	if is_dead:
		return
	
	print("[Boss Hitbox] Area entered:", area.name if area else "null")
	
	# Detect player's knife hitbox
	if area.is_in_group("player_attack") or area.name == "KnifeHitbox":
		print("[Boss] ⚔️ Hit by player knife!")
		take_damage(1)

# Compatibility function for direct damage calls
func on_player_attack() -> void:
	take_damage(1)

func attack_player() -> void:
	if is_attacking or not can_attack or is_dead:
		return
	
	is_attacking = true
	can_attack = false
	
	print("[Boss] 🗡️ ATTACKING! Phase:", current_phase, "| Player distance:", round(global_position.distance_to(player_ref.global_position)) if player_ref else "NO PLAYER")
	
	# Use special skill attacks based on phase
	var attack_anim = "Attack"
	
	# In phase 2 and 3, occasionally use special skills
	if current_phase >= 2 and randf() < 0.3:
		attack_anim = "Skill1"
		print("[Boss] Using SKILL1 attack!")
	elif current_phase == 3 and randf() < 0.2:
		# Can add summon attack in phase 3
		attack_anim = "Summon"
		print("[Boss] Using SUMMON attack!")
	
	# Play attack animation
	if sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation(attack_anim):
			sprite.play(attack_anim)
		elif sprite.sprite_frames.has_animation("Attack"):
			sprite.play("Attack")
		else:
			print("[Boss] WARNING: No attack animation found!")
	
	# Wait for attack to hit (mid-animation) - SHORTER for more responsive
	await get_tree().create_timer(0.3).timeout
	
	# Check if still alive and in tree before continuing
	if not is_inside_tree() or is_dead:
		is_attacking = false
		can_attack = true
		return
	
	# Deal damage if player still in range
	if player_ref and is_instance_valid(player_ref):
		var distance = global_position.distance_to(player_ref.global_position)
		if distance <= attack_range * 1.3:  # Larger hitbox during attack
			if player_ref.has_method("take_damage"):
				player_ref.take_damage(damage)
				print("[Boss] 💥 Dealt", damage, "hit(s) to player!")
		else:
			print("[Boss] ❌ Missed! Player distance:", round(distance))
	
	# Wait for animation to finish - SHORTER
	await get_tree().create_timer(0.3).timeout
	
	# Check again before resetting state
	if not is_inside_tree() or is_dead:
		is_attacking = false
		can_attack = true
		return
	
	is_attacking = false
	print("[Boss] ✅ Attack finished, resuming chase!")
	
	if not is_dead and not is_hurt:
		play_animation("idle")
	
	# Attack cooldown (faster in higher phases) - REDUCED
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
	
	# Flash sprite to indicate damage - QUICK flash
	if sprite and is_instance_valid(sprite):
		sprite.modulate = Color(1.2, 0.4, 0.4)  # Red tint
		await get_tree().create_timer(0.08).timeout
		if sprite and is_instance_valid(sprite):
			sprite.modulate = Color(1, 1, 1)  # Back to normal
	
	# Check if still in tree
	if not is_inside_tree():
		return
	
	# Check for phase transitions BEFORE death
	var health_percent = (float(current_health) / float(max_health)) * 100.0
	
	if current_phase == 1 and health_percent <= phase_2_hp_threshold:
		enter_phase_2()
	elif current_phase == 2 and health_percent <= phase_3_hp_threshold:
		enter_phase_3()
	
	# Check for death
	if current_health <= 0:
		die()
	elif not is_attacking:
		# Very brief hurt reaction - SHORTER for more aggression
		is_hurt = true
		await get_tree().create_timer(0.15).timeout
		
		# Check again before resetting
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
	
	# Play death animation
	if sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation("Death"):
			sprite.play("Death")
			print("[Boss] Playing Death animation")
		elif sprite.sprite_frames.has_animation("death"):
			sprite.play("death")
	
	# Stop battle music and resume background music (await to ensure it completes)
	await stop_battle_music()
	
	# Wait for death animation
	await get_tree().create_timer(2.0).timeout
	
	print("[Boss] Removing boss from scene...")
	queue_free()

# ===== PHASE SYSTEM =====

func enter_phase_2() -> void:
	if current_phase >= 2:
		return
	
	current_phase = 2
	print("[Boss] ⚔️⚔️ ENTERING PHASE 2! BOSS ENRAGED! ⚔️⚔️")
	
	# Boss gets MUCH faster and more aggressive
	move_speed = 200.0  # Much faster chase
	attack_cooldown = 1.8
	attack_range = 170.0  # Larger attack range
	chase_aggressiveness = 1.8  # More aggressive chase
	float_speed = 3.0  # Faster bobbing
	float_amplitude = 35.0  # More pronounced floating
	circle_speed = 1.2  # Faster orbiting
	circle_radius = 120.0  # Wider circles
	detection_range = 1000.0  # Detect from very far
	
	# Visual effect - flash red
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
	
	# Boss becomes EXTREMELY fast and relentless
	move_speed = 250.0  # VERY fast chase - relentless
	attack_cooldown = 1.2
	attack_range = 200.0  # Very large attack range
	damage = 1  # Still 1 hit, but attacks more frequently
	chase_aggressiveness = 2.2  # EXTREMELY aggressive chase
	float_speed = 4.5  # VERY fast bobbing - frantic movement
	float_amplitude = 40.0  # Large floating motion
	strafe_distance = 150.0  # More aggressive strafing
	circle_speed = 1.8  # Very fast orbiting - chaotic
	circle_radius = 140.0  # Very wide circles
	detection_range = 1200.0  # Detect from extremely far
	
	# Visual effect - flash dark red multiple times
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

# ===== BATTLE MUSIC SYSTEM =====

func _on_battle_music_trigger_entered(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		print("[Boss] 🎵 Player entered battle arena! Starting epic music...")
		await start_battle_music()

func _on_battle_music_trigger_exited(body: Node) -> void:
	if body.is_in_group("player") or body.is_in_group("character"):
		print("[Boss] 🎵 Player left battle arena.")
		# Don't stop music immediately, let it play until boss is defeated
		# stop_battle_music()

func start_battle_music() -> void:
	if battle_music and not battle_music.playing and not is_dead:
		# First pause all background music (await to ensure it completes)
		await pause_background_music()
		
		# Then start battle music
		battle_music.play()
		battle_started = true
		print("[Boss] 🎵 Battle music started!")

func stop_battle_music() -> void:
	print("[Boss] 🎵 Stopping battle music and resuming BGM...")
	
	if battle_music and battle_music.playing:
		# Fade out music smoothly
		var tween = create_tween()
		tween.tween_property(battle_music, "volume_db", -80, 1.5)
		await tween.finished
		if battle_music and is_instance_valid(battle_music):
			battle_music.stop()
			battle_music.volume_db = 0
		print("[Boss] 🎵 Battle music stopped")
	
	# Resume background music after battle
	await resume_background_music()
	print("[Boss] 🎵 BGM resume complete!")

func pause_background_music() -> void:
	"""Find and pause all background music AudioStreamPlayers in the scene"""
	paused_bgm_players.clear()
	paused_bgm_volumes.clear()
	
	# Find all AudioStreamPlayer nodes in the scene
	var all_audio_players = get_tree().get_nodes_in_group("bgm")
	
	# Also search for common AudioStreamPlayer nodes by traversing the tree
	var root = get_tree().current_scene
	if root:
		var audio_players = _find_audio_stream_players(root)
		
		for player in audio_players:
			# Skip our own battle music player
			if player == battle_music:
				continue
			
			# Only pause if it's currently playing
			if player.playing:
				print("[Boss] 🎵 Pausing background music:", player.name)
				paused_bgm_players.append(player)
				paused_bgm_volumes.append(player.volume_db)
				
				# Fade out smoothly
				var tween = create_tween()
				tween.tween_property(player, "volume_db", -80, 0.5)
				await tween.finished
				
				if player and is_instance_valid(player):
					player.stream_paused = true

func resume_background_music() -> void:
	"""Resume all previously paused background music - restart from beginning"""
	print("[Boss] 🎵 Resuming BGM... Found", paused_bgm_players.size(), "paused players")
	
	if paused_bgm_players.size() == 0:
		print("[Boss] ⚠️ No paused BGM players found!")
		return
	
	for i in range(paused_bgm_players.size()):
		var player = paused_bgm_players[i]
		if player and is_instance_valid(player):
			print("[Boss] 🎵 Restarting background music from beginning:", player.name)
			
			# Stop and reset the music
			player.stream_paused = false
			player.stop()
			
			# Get original volume
			var original_volume = paused_bgm_volumes[i]
			print("[Boss] 🎵 Original volume:", original_volume, "db")
			
			# Start from -80db (silent) for fade-in effect
			player.volume_db = -80
			
			# Play from the beginning
			player.play()
			print("[Boss] 🎵 BGM playing, fading in...")
			
			# Fade back in smoothly to original volume
			var tween = create_tween()
			tween.tween_property(player, "volume_db", original_volume, 2.0)
			await tween.finished
			print("[Boss] 🎵 BGM fade-in complete!")
	
	paused_bgm_players.clear()
	paused_bgm_volumes.clear()

func _find_audio_stream_players(node: Node) -> Array[AudioStreamPlayer]:
	"""Recursively find all AudioStreamPlayer nodes in the tree"""
	var players: Array[AudioStreamPlayer] = []
	
	if node is AudioStreamPlayer:
		players.append(node)
	
	for child in node.get_children():
		players.append_array(_find_audio_stream_players(child))
	
	return players

# ===== ANIMATION =====

func play_animation(anim_name: String) -> void:
	if not sprite or not sprite.sprite_frames:
		return
	
	# Try to play the animation (handle both capitalized and lowercase)
	if sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)
	elif sprite.sprite_frames.has_animation(anim_name.capitalize()):
		if sprite.animation != anim_name.capitalize():
			sprite.play(anim_name.capitalize())
	elif sprite.sprite_frames.has_animation(anim_name.to_lower()):
		if sprite.animation != anim_name.to_lower():
			sprite.play(anim_name.to_lower())
