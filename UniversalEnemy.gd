extends CharacterBody2D

# ==========================================
# UNIVERSAL ENEMY SCRIPT
# ==========================================
# This script works with any enemy that needs to:
# - Detect and attack the player
# - Take 1-3 hits before dying
# - Play hit and death animations
# - Patrol or chase the player
# ==========================================

# --------------------
# Movement & Combat
# --------------------
@export_group("Movement")
@export var move_speed: float = 100.0
@export var chase_speed: float = 150.0
@export var patrol_distance: float = 100.0
@export var enable_chase: bool = false  ## If true, enemy will chase player when detected
@export var detection_range: float = 300.0  ## How far enemy can detect player (for chase)
@export var attack_range: float = 80.0  ## How close player needs to be for enemy to attack

@export_group("Combat")
@export var damage: int = 20  ## Damage dealt to player
@export var max_health: int = 2  ## Health (1-3 for most enemies)
@export var attack_cooldown: float = 1.0  ## Time between attacks

@export_group("Behavior")
@export var enable_patrol: bool = true  ## If false, enemy will stay idle until player is in range
@export var enable_gravity: bool = true  ## Enable gravity for ground enemies
@export var enable_flying: bool = false  ## Enable for flying enemies (disables gravity)
@export var flying_hover_height: float = 0.0  ## For flying enemies, vertical offset from spawn point
@export var flying_float_speed: float = 20.0  ## How fast flying enemies bob up/down
@export var invert_sprite_direction: bool = false  ## If sprite faces wrong way, check this to flip it

@export_group("Node References (Optional - Auto-detect if empty)")
@export var sprite_node_name: String = ""  ## Leave empty to auto-detect AnimatedSprite2D
@export var damage_zone_node_name: String = "DamageZone"  ## Name of the Area2D for detection

# --------------------
# Internal Variables
# --------------------
const GRAVITY: float = 500.0

var sprite: AnimatedSprite2D = null
var damage_zone: Area2D = null
var death_sfx: AudioStreamPlayer2D = null
var attack_sfx: AudioStreamPlayer2D = null
var hurt_sfx: AudioStreamPlayer2D = null
var hit_sfx: AudioStreamPlayer2D = null
var health_bar: Node = null

var current_health: int = 0
var start_position: Vector2 = Vector2.ZERO
var direction: int = 1
var is_dead: bool = false
var is_attacking: bool = false
var is_hurt: bool = false
var player_in_range: bool = false
var can_attack: bool = true
var player_ref: Node = null

var left_bound: float = 0.0
var right_bound: float = 0.0
var flying_timer: float = 0.0  ## For flying enemies' bobbing motion

# --------------------
# Initialization
# --------------------
func _ready() -> void:
	# Add to enemies group
	add_to_group("enemies")
	
	# Initialize health
	current_health = max_health
	
	# Store spawn position
	start_position = global_position
	left_bound = start_position.x - patrol_distance
	right_bound = start_position.x + patrol_distance
	
	# Set up collision layers - Enemy on layer 64
	collision_layer = 64
	collision_mask = 1 + 2  # Detect layer 1 (terrain/player) + layer 2 (player attacks)
	
	# Auto-detect or find sprite
	_setup_sprite()
	
	# Setup damage zone
	_setup_damage_zone()
	
	# Setup audio nodes
	death_sfx = get_node_or_null("DeathSFX")
	attack_sfx = get_node_or_null("AttackSFX")
	hurt_sfx = get_node_or_null("HurtSFX")
	hit_sfx = get_node_or_null("HitSFX")
	
	# Setup health bar
	health_bar = get_node_or_null("EnemyHealthBar")
	
	# Start with appropriate animation
	if enable_patrol or enable_flying:
		play_animation("walk")
	else:
		play_animation("idle")
	
	print("[UniversalEnemy] ", name, " initialized with ", max_health, " HP")

func _setup_sprite() -> void:
	"""Find and setup the sprite node"""
	if sprite_node_name != "":
		sprite = get_node_or_null(sprite_node_name)
	
	# Auto-detect if not found
	if not sprite:
		# Try common names first
		for node_name in ["AnimatedSprite2D", "Sprite", name]:
			sprite = get_node_or_null(node_name)
			if sprite:
				break
		
		# If still not found, search children
		if not sprite:
			for child in get_children():
				if child is AnimatedSprite2D:
					sprite = child
					break
	
	if not sprite:
		push_warning("[UniversalEnemy] No AnimatedSprite2D found for ", name)

func _setup_damage_zone() -> void:
	"""Find and setup the damage zone"""
	damage_zone = get_node_or_null(damage_zone_node_name)
	
	if damage_zone:
		damage_zone.monitoring = true
		damage_zone.monitorable = true
		damage_zone.collision_layer = 64
		damage_zone.collision_mask = 1 + 2  # Detect player (1) and player attacks (2)
		
		# Center the damage zone
		damage_zone.position.x = 0
		
		# Connect signals
		if not damage_zone.body_entered.is_connected(_on_damage_zone_body_entered):
			damage_zone.body_entered.connect(_on_damage_zone_body_entered)
		if not damage_zone.body_exited.is_connected(_on_damage_zone_body_exited):
			damage_zone.body_exited.connect(_on_damage_zone_body_exited)
		
		print("[UniversalEnemy] DamageZone setup complete for ", name)
	else:
		push_warning("[UniversalEnemy] DamageZone not found for ", name)

# --------------------
# Physics Process
# --------------------
func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	# Apply gravity (unless flying)
	if enable_gravity and not enable_flying:
		velocity.y += GRAVITY * delta
	
	# Handle flying enemy hovering
	if enable_flying:
		_handle_flying_movement(delta)
	
	# Combat and movement logic
	if not is_attacking and not is_hurt:
		# Check for player in range
		_check_for_player()
		
		if player_ref and not is_dead:
			var distance_to_player = global_position.distance_to(player_ref.global_position)
			
			# Face the player
			_face_player(player_ref)
			
			# Attack if in range
			if distance_to_player <= attack_range and can_attack:
				start_attack()
			# Chase if enabled and in detection range
			elif enable_chase and distance_to_player <= detection_range and not enable_flying:
				velocity.x = direction * chase_speed
				play_animation("walk")
			# Otherwise patrol or idle
			else:
				if enable_patrol and not enable_flying:
					_patrol()
				elif not enable_flying:
					velocity.x = 0
					play_animation("idle")
		else:
			# No player detected, patrol or idle
			if enable_patrol and not enable_flying:
				_patrol()
			elif not enable_flying:
				velocity.x = 0
				play_animation("idle")
	else:
		# Stop moving during attack or hurt
		if not enable_flying:
			velocity.x = 0
	
	# Apply movement
	move_and_slide()

# --------------------
# Movement Behaviors
# --------------------
func _patrol() -> void:
	"""Basic patrol movement between bounds"""
	if direction == 1 and global_position.x >= right_bound:
		direction = -1
	elif direction == -1 and global_position.x <= left_bound:
		direction = 1
	
	if sprite:
		# Apply sprite flipping based on direction and invert setting
		if invert_sprite_direction:
			sprite.flip_h = direction < 0  # Inverted: left = false, right = true
		else:
			sprite.flip_h = direction > 0  # Normal: left = false, right = true
	
	velocity.x = direction * move_speed
	
	if abs(velocity.x) > 0.1:
		play_animation("walk")
	else:
		play_animation("idle")

func _handle_flying_movement(delta: float) -> void:
	"""Handle flying enemy movement"""
	flying_timer += delta
	
	# Smooth bobbing motion
	var target_y = start_position.y + flying_hover_height + sin(flying_timer * flying_float_speed) * 20.0
	velocity.y = (target_y - global_position.y) * 2.0
	
	# Horizontal patrol for flying enemies
	if enable_patrol:
		if direction == 1 and global_position.x >= right_bound:
			direction = -1
		elif direction == -1 and global_position.x <= left_bound:
			direction = 1
		
		velocity.x = direction * move_speed
		
		if sprite:
			# Apply sprite flipping based on direction and invert setting
			if invert_sprite_direction:
				sprite.flip_h = direction < 0
			else:
				sprite.flip_h = direction > 0

func _check_for_player() -> void:
	"""Check if player is in damage zone"""
	if not damage_zone:
		return
	
	player_ref = null
	var bodies = damage_zone.get_overlapping_bodies()
	for body in bodies:
		if _is_player(body):
			player_ref = body
			player_in_range = true
			break
	
	if not player_ref:
		player_in_range = false

func _face_player(player: Node) -> void:
	"""Make the enemy face toward the player"""
	if not sprite or not player:
		return
	
	# Determine direction to player
	if player.global_position.x < global_position.x:
		direction = -1  # Player is to the left
	else:
		direction = 1  # Player is to the right
	
	# Apply sprite flipping based on direction and invert setting
	if invert_sprite_direction:
		sprite.flip_h = direction < 0  # Inverted
	else:
		sprite.flip_h = direction > 0  # Normal

func _is_player(body: Node) -> bool:
	"""Check if a node is the player"""
	if not body:
		return false
	return body.is_in_group("character") or body.is_in_group("player")

# --------------------
# Combat
# --------------------
func _on_damage_zone_body_entered(body: Node) -> void:
	if is_dead or not body:
		return
	
	# Detect player's attack hitbox (take damage from player)
	if body.is_in_group("player_attack"):
		take_damage(1)
		return
	
	# Check parent for player attack (for nested hitboxes)
	if body.get_parent():
		var parent = body.get_parent()
		if (parent.is_in_group("player") or parent.is_in_group("character")) and \
		   (body.name == "KnifeHitbox" or body.is_in_group("player_attack")):
			take_damage(1)
			return
	
	# Detect player entering range (for contact damage)
	if _is_player(body):
		player_in_range = true
		# Deal contact damage immediately
		if body.has_method("take_damage"):
			body.take_damage(damage)

func _on_damage_zone_body_exited(body: Node) -> void:
	if _is_player(body):
		player_in_range = false
		player_ref = null
		if not is_dead and not is_attacking and not is_hurt:
			if enable_patrol or enable_flying:
				play_animation("walk")
			else:
				play_animation("idle")

func start_attack() -> void:
	"""Begin attack sequence"""
	if is_dead or is_attacking:
		return
	
	is_attacking = true
	can_attack = false
	play_animation("attack")
	
	if attack_sfx:
		attack_sfx.play()
	
	# Damage player during attack
	if damage_zone and player_in_range:
		for body in damage_zone.get_overlapping_bodies():
			if _is_player(body) and body.has_method("take_damage"):
				body.take_damage(damage)
	
	# Reset attack cooldown
	var cd_timer = Timer.new()
	cd_timer.one_shot = true
	cd_timer.wait_time = attack_cooldown
	add_child(cd_timer)
	cd_timer.timeout.connect(func():
		is_attacking = false
		can_attack = true
		if not player_in_range and not is_dead:
			if enable_patrol or enable_flying:
				play_animation("walk")
			else:
				play_animation("idle")
		cd_timer.queue_free()
	)
	cd_timer.start()

# --------------------
# Damage & Death
# --------------------
func take_damage(amount: int) -> void:
	"""Enemy takes damage"""
	if is_dead:
		return
	
	current_health -= amount
	print("[UniversalEnemy] ", name, " took ", amount, " damage. HP: ", current_health, "/", max_health)
	
	# Update health bar
	if health_bar and health_bar.has_method("show_health_bar"):
		health_bar.show_health_bar()
	
	# Play hit sound
	if hit_sfx:
		hit_sfx.play()
	
	# Play hurt animation and sound
	is_hurt = true
	if hurt_sfx:
		hurt_sfx.play()
	
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
		play_animation("hurt")
	
	# Create hurt recovery timer
	var hurt_timer = Timer.new()
	hurt_timer.one_shot = true
	hurt_timer.wait_time = 0.5
	add_child(hurt_timer)
	hurt_timer.timeout.connect(func():
		is_hurt = false
		if not is_dead:
			if enable_patrol or enable_flying:
				play_animation("walk")
			else:
				play_animation("idle")
		hurt_timer.queue_free()
	)
	hurt_timer.start()
	
	# Die if health depleted
	if current_health <= 0:
		die()

# Alternative damage method for compatibility
func on_player_attack() -> void:
	take_damage(1)

func die() -> void:
	"""Enemy death sequence"""
	if is_dead:
		return
	
	is_dead = true
	velocity = Vector2.ZERO
	is_attacking = false
	is_hurt = false
	player_in_range = false
	can_attack = false
	player_ref = null
	
	# Stop all active timers
	for child in get_children():
		if child is Timer:
			child.stop()
			child.queue_free()
	
	# Play death sound and animation
	if death_sfx:
		death_sfx.play()
	
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("death"):
		sprite.play("death")
	
	# Remove enemy after death animation
	var death_anim_length = 1.5  # Adjust if needed
	var death_timer = Timer.new()
	death_timer.one_shot = true
	death_timer.wait_time = death_anim_length
	add_child(death_timer)
	death_timer.timeout.connect(func():
		queue_free()
		death_timer.queue_free()
	)
	death_timer.start()

# --------------------
# Animation Helper
# --------------------
func play_animation(anim_name: String) -> void:
	"""Safely play animation if it exists"""
	if not sprite or not sprite.sprite_frames:
		return
	
	if sprite.sprite_frames.has_animation(anim_name) and sprite.animation != anim_name:
		sprite.play(anim_name)

