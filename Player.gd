extends CharacterBody2D

# --------------------
# Signals
# --------------------
signal health_changed(current_health: int, max_health: int)
signal stamina_changed(current_stamina: int, max_stamina: int)
signal knife_attack_started

# --------------------
# Movement tuning (Hollow Knight / Dead Cells style)
# --------------------
@export var speed: float = 300.0
@export var max_air_speed: float = 250.0  # Better air control
@export var gravity: float = 2400.0  # Higher gravity for snappier feel
@export var max_fall_speed: float = 1600.0  # Faster terminal velocity

# Variable Jump Height System
@export var min_jump_velocity: float = -550.0  # Minimum jump (tap)
@export var max_jump_velocity: float = -1100.0  # Maximum jump (hold) - much higher
@export var jump_hold_time: float = 0.3  # Time to reach max jump
@export var jump_cut_multiplier: float = 3.5  # Much faster fall when releasing jump
@export var fast_fall_gravity_multiplier: float = 1.5  # Extra gravity when falling

@export var coyote_time: float = 0.1  # Slightly more forgiving
@export var jump_buffer_time: float = 0.12  # More responsive input buffering

# Internal jump tracking
var _is_jumping: bool = false
var _jump_hold_timer: float = 0.0

# --------------------
# Attack
# --------------------
@export var attack_duration: float = 0.4
@export var attack_action_name: String = "ui_attack"
@export var attack_anim_name: String = "knife_attack"
@export var attack_damage: int = 1  # Number of hits to deal (enemies die in 1-2 hits)

# --------------------
# Dash (Shift Key System)
# --------------------
@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.2
@export var dash_stamina_cost: int = 20  # Stamina cost per dash
var is_dashing: bool = false
var dash_timer: float = 0.0
var _dash_cooldown: float = 0.0  # Prevent spam

# --------------------
# Health & Stamina (5-Hit System)
# --------------------
@export var max_hits: int = 5  # Maximum hits before death
@export var max_stamina_uses: int = 5  # Maximum stamina uses
var current_hits: int = 5  # Current hits remaining (5 = full health)
var current_stamina_uses: int = 5  # Current stamina uses remaining

# Internal health/stamina for HUD (mapped to percentage)
var health: int = 100  # Will be: 100, 80, 60, 40, 20, 0
var max_health: int = 100
var stamina: int = 100  # Will be: 100, 80, 60, 40, 20, 0
var max_stamina: int = 100

@export var stamina_regen_rate: float = 1.0  # How fast stamina regenerates (uses per second)
@export var stamina_regen_delay: float = 2.0  # Delay before stamina starts regenerating
var _stamina_regen_timer: float = 0.0
var _stamina_regen_accumulator: float = 0.0

# --------------------
# Runtime
# --------------------
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var knife_hitbox: Area2D = get_node_or_null("KnifeHitbox")
@onready var slash_effect: AnimatedSprite2D = get_node_or_null("SlashEffect")
var _current_anim: String = ""
var is_attacking: bool = false
var attack_timer: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _hit_instances_this_attack: Dictionary = {}

# --------------------
# Mobile touch input
# --------------------
var _touch_left: bool = false
var _touch_right: bool = false
var _touch_jump: bool = false
var _touch_attack: bool = false
var _touch_dash: bool = false

# --------------------
# Damage feature
# --------------------
var invincible: bool = false
@export var invincibility_time: float = 0.3
var is_dead: bool = false
var _is_dying: bool = false  # Track if death sequence is in progress
var _invincibility_timer: Timer = null  # Track invincibility timer to cancel it

# --------------------
# Checkpoint
# --------------------
var last_checkpoint_position: Vector2 = Vector2.ZERO
var fall_death_threshold: float = 1000.0  # Kill player if they fall this far below starting position
@export var enable_fall_death: bool = false  # If true, use fall-death; otherwise rely on danger zones

# --------------------
# Camera
# --------------------
@onready var cam: Camera2D = get_node_or_null("Camera2D")

# --------------------
# Audio
# --------------------
@onready var death_sfx: AudioStreamPlayer2D = get_node_or_null("DeathSFX")
@onready var hurt_sfx: AudioStreamPlayer2D = get_node_or_null("HurtSFX")
@onready var jump_sfx: AudioStreamPlayer2D = get_node_or_null("JumpSFX")
@onready var dash_sfx: AudioStreamPlayer2D = get_node_or_null("DashSFX")
@onready var knife_sfx: AudioStreamPlayer2D = get_node_or_null("KnifeSFX")

# --------------------
# Ready
# --------------------
func _ready() -> void:
	# Add to player group for easy detection
	add_to_group("player")
	add_to_group("character")
	
	# Initialize 5-hit system
	current_hits = max_hits
	current_stamina_uses = max_stamina_uses
	_update_health_display()
	_update_stamina_display()
	
	if not sprite:
		for c in get_children():
			if c is AnimatedSprite2D:
				sprite = c
				break

	if not sprite:
		push_error("[MC] NO AnimatedSprite2D found as child.")
		return

	# DON'T save initial checkpoint position here. It will be set by the SpawnPoint
	# (initial spawn) and by checkpoint Areas when the player saves.

	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

	if cam:
		cam.make_current()
	
	# Hide slash effect initially
	if slash_effect:
		slash_effect.visible = false
	
	# Set up collision layers - CRITICAL for combat!
	# Player body lives on both layer 1 and 4 so older Areas that expect the
	# player on layer 1 still detect it, and new systems can use layer 4.
	# We do NOT include enemy layer 64 in the mask, so the player cannot
	# physically push enemies (their bodies are on 64).
	collision_layer = 1 + 4      # Player exists on layers 1 and 4
	collision_mask = 1 + 64      # Collide physically with terrain (1) and enemies (64)
	print("[Player] Collision setup - Layer:", collision_layer, "Mask:", collision_mask)

	if knife_hitbox:
		knife_hitbox.monitoring = true  # Enable monitoring
		knife_hitbox.monitorable = true
		knife_hitbox.collision_layer = 2  # Attack hitbox on layer 2
		knife_hitbox.collision_mask = 64  # Detect enemies on layer 64
		knife_hitbox.add_to_group("player_attack")
		knife_hitbox.body_entered.connect(_on_knife_hit)
		print("[Player] Knife hitbox setup - Layer:", knife_hitbox.collision_layer, "Mask:", knife_hitbox.collision_mask)
	
	# Connect to danger zone if it exists in the scene
	call_deferred("_connect_to_danger_zones")

# --------------------
# Health & Damage
# --------------------
func take_damage(amount: int = 1) -> void:
	print("[Player] take_damage called! | is_dead:", is_dead, " | invincible:", invincible, " | hits remaining:", current_hits)
	if is_dead or invincible or _is_dying:
		print("[Player] Damage blocked (dead, dying, or invincible)")
		return
	
	# Take one hit (ignore amount parameter, always 1 hit)
	current_hits = max(current_hits - 1, 0)
	print("[Player] Took 1 hit! Hits remaining:", current_hits, "/", max_hits)
	
	# Update health display based on hits remaining
	_update_health_display()
	
	# Play hurt animation
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
		sprite.play("hurt")
		print("[Player] Playing hurt animation")
	
	# Play hurt sound
	if current_hits > 0 and hurt_sfx:
		hurt_sfx.play()
	
	# Die if out of hits
	if current_hits <= 0:
		die()
	else:
		# Become invincible temporarily
		invincible = true
		
		# Cancel any existing invincibility timer
		if _invincibility_timer and is_instance_valid(_invincibility_timer):
			_invincibility_timer.stop()
			_invincibility_timer.queue_free()
		
		# Create a new invincibility timer
		_invincibility_timer = Timer.new()
		add_child(_invincibility_timer)
		_invincibility_timer.wait_time = invincibility_time
		_invincibility_timer.one_shot = true
		_invincibility_timer.timeout.connect(func():
			if not is_dead and not _is_dying:
				invincible = false
				print("[Player] Invincibility ended (from damage)")
			# Clean up timer
			if _invincibility_timer and is_instance_valid(_invincibility_timer):
				_invincibility_timer.queue_free()
				_invincibility_timer = null
		)
		_invincibility_timer.start()
		
		# Wait for hurt animation to finish if it exists
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
			await sprite.animation_finished
		
		# Return to idle/walk animation
		if not is_dead and not _is_dying:
			if not is_on_floor():
				sprite.play("jump")
			elif abs(velocity.x) > 0.1:
				sprite.play("walk")
			else:
				sprite.play("idle")

func recover_health(hits_to_recover: int = 1) -> void:
	current_hits = min(current_hits + hits_to_recover, max_hits)
	_update_health_display()

func _update_health_display() -> void:
	# Map hits to percentage: 5 hits = 100%, 4 hits = 80%, 3 hits = 60%, etc.
	var health_percent: float = (float(current_hits) / float(max_hits)) * 100.0
	health = int(health_percent)
	print("[Player] >>> EMITTING health_changed: health =", health, "/ max_health =", max_health, "| current_hits =", current_hits, "/", max_hits)
	health_changed.emit(health, max_health)
	print("[Player] <<< Signal emitted successfully")

func _update_stamina_display() -> void:
	# Map stamina uses to percentage: 5 uses = 100%, 4 uses = 80%, etc.
	var stamina_percent: float = (float(current_stamina_uses) / float(max_stamina_uses)) * 100.0
	stamina = int(stamina_percent)
	stamina_changed.emit(stamina, max_stamina)
	print("[Player] Stamina display updated:", current_stamina_uses, "uses =", stamina, "%")

# --------------------
# Die with checkpoint respawn
# --------------------
func die() -> void:
	# Prevent overlapping death sequences
	if _is_dying:
		print("Die() blocked - already dying")
		return
	
	if is_dead:
		print("Die() blocked - already dead")
		return
	
	# Check if we're still in the tree
	if not is_inside_tree():
		push_error("Player.die() called but player is not in tree!")
		return
	
	# Mark as dying to prevent overlapping sequences
	_is_dying = true
	is_dead = true
	
	# Cancel any existing invincibility timer from take_damage
	if _invincibility_timer and is_instance_valid(_invincibility_timer):
		_invincibility_timer.stop()
		_invincibility_timer.queue_free()
		_invincibility_timer = null
	
	# Now set invincible for death sequence
	invincible = true
	print("Player died. Playing death animation...")
	
	# Stop movement
	velocity = Vector2.ZERO
	set_physics_process(false)  # Disable physics while dying
	set_process_input(false)  # Disable input while dying
	
	# Play death sound
	if death_sfx:
		death_sfx.play()
	
	# Play death animation with safety check
	var has_death_anim: bool = sprite and is_instance_valid(sprite) and sprite.sprite_frames and sprite.sprite_frames.has_animation("death")
	
	if has_death_anim:
		sprite.play("death")
		print("Playing death animation...")
	
	# Always use a timer instead of animation_finished to avoid signal issues
	if is_inside_tree() and get_tree():
		var tree = get_tree()
		if tree:
			await tree.create_timer(1.0).timeout
	else:
		# If no tree, can't await - just continue
		print("Warning: No scene tree available during death!")
	
	print("Death animation finished. Respawning...")
	
	# Safety check before continuing
	if not is_inside_tree():
		push_error("Player removed from tree during death animation!")
		return
	
	# Disable collisions temporarily
	for child in get_children():
		if child is CollisionShape2D and is_instance_valid(child):
			child.disabled = true
	
	# Remove player from any danger zone tracking
	var danger_zones = get_tree().get_nodes_in_group("danger_zones")
	for zone in danger_zones:
		if zone.has_method("remove_body_from_tracking"):
			zone.remove_body_from_tracking(self)
		elif "bodies_in_zone" in zone and self in zone.bodies_in_zone:
			zone.bodies_in_zone.erase(self)
	
	# Reset health and hits
	current_hits = max_hits
	current_stamina_uses = max_stamina_uses
	_update_health_display()
	_update_stamina_display()
	
	# Reset coins - restore all collected coins in the scene
	print("[Player] Resetting coins for respawn...")
	_reset_coins_on_respawn()
	
	# Move player to last checkpoint
	global_position = last_checkpoint_position
	
	# Play idle animation BEFORE re-enabling collisions
	if sprite and is_instance_valid(sprite) and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
	
	# Reset state flags BEFORE re-enabling collisions
	is_dead = false
	set_physics_process(true)
	set_process_input(true)
	
	# Cancel any existing invincibility timer
	if _invincibility_timer and is_instance_valid(_invincibility_timer):
		_invincibility_timer.stop()
		_invincibility_timer.queue_free()
		_invincibility_timer = null
	
	# Wait one frame to ensure position update is processed
	await get_tree().process_frame
	
	# Re-enable collisions
	for child in get_children():
		if child is CollisionShape2D and is_instance_valid(child):
			child.disabled = false
	
	# Wait another frame to ensure collision state is updated
	await get_tree().process_frame
	
	# NOW clear the dying flag - this prevents immediate re-death
	_is_dying = false
	invincible = false  # NO invincibility after respawn
	
	print("Respawned at checkpoint! Ready to play.")

# --------------------
# Damage detection
# --------------------
# Player's hitbox detecting enemy contact
func _on_hitbox_body_entered(body: Node) -> void:
	print("[Player Hitbox] Body entered:", body.name if body else "null", " Groups:", body.get_groups() if body else [])
	
	# Check if it's an enemy
	if body and (body.is_in_group("enemies") or body.is_in_group("Enemies") or body.is_in_group("enemy")):
		print("[Player Hitbox] Enemy detected! Type:", body.get_class())
		# Enemies deal contact damage - let the enemy's script handle it through their DamageZone
		# This is just for detection, actual damage comes from enemy's DamageZone
	else:
		print("[Player Hitbox] Non-enemy body detected, ignoring")

# Player's knife attacking enemies
func _on_knife_hit(body: Node) -> void:
	print("[Player] Knife hit detected! Body:", body.name if body else "null", " | Attacking:", is_attacking)
	
	# Only register hits during an active attack
	if not is_attacking or body == null:
		print("[Player] Knife hit rejected - not attacking or body is null")
		return
	
	# IMPORTANT: Don't hit yourself!
	if body == self or body.is_ancestor_of(self) or is_ancestor_of(body):
		print("[Player] Knife hit rejected - hitting self")
		return
	
	print("[Player] Body groups:", body.get_groups())
	
	# Walk up the tree to find the enemy holder if a child hitbox was struck
	var candidate: Node = body
	while candidate and not candidate.has_method("take_damage") and not candidate.has_method("on_player_attack") and not candidate.is_in_group("enemies") and not candidate.is_in_group("enemy"):
		candidate = candidate.get_parent()
	
	if candidate == null:
		print("[Player] No valid enemy candidate found")
		return
	
	print("[Player] Found enemy candidate:", candidate.name, " Groups:", candidate.get_groups())
	
	# IMPORTANT: Don't hit yourself even if walking up the tree!
	if candidate == self:
		return
	
	# Don't hit other players or friendly NPCs (player/character groups)
	if candidate.is_in_group("player") or candidate.is_in_group("character"):
		return
	
	# De-duplicate hits per swing
	var iid: int = candidate.get_instance_id()
	if _hit_instances_this_attack.has(iid):
		return
	_hit_instances_this_attack[iid] = true
	
	# Prefer direct damage API
	if candidate.has_method("take_damage"):
		print("[Player] ✅ Calling take_damage on:", candidate.name, " | Damage:", attack_damage)
		candidate.take_damage(attack_damage)
		return
	# Fallback reaction method
	if candidate.has_method("on_player_attack"):
		print("[Player] ✅ Calling on_player_attack on:", candidate.name)
		candidate.on_player_attack()
	else:
		print("[Player] ❌ Enemy has no damage methods:", candidate.name)

# --------------------
# Dash system
# --------------------
func _perform_dash(dash_left: bool) -> void:
	"""Perform a dash in the specified direction"""
	# Consume one stamina use
	current_stamina_uses = max(current_stamina_uses - 1, 0)
	_update_stamina_display()
	_stamina_regen_timer = stamina_regen_delay  # Reset regen timer
	
	# Start dash
	is_dashing = true
	dash_timer = dash_duration
	_dash_cooldown = 0.3  # Cooldown to prevent spam
	
	# Set direction
	if sprite:
		sprite.flip_h = dash_left
		if sprite.sprite_frames.has_animation("dash_front"):
			sprite.play("dash_front")
	
	# Play sound
	if dash_sfx:
		dash_sfx.play()
	
	print("[Dash] Stamina: ", stamina, "/", max_stamina)

# --------------------
# Checkpoint system
# --------------------
func set_checkpoint(new_position: Vector2) -> void:
	# Store a respawn position slightly above the checkpoint Area2D center so the
	# player doesn't respawn embedded in the ground or walls.
	last_checkpoint_position = new_position + Vector2(0, -12)
	print("Checkpoint set at: ", last_checkpoint_position, " (raw:", new_position, ")")
	
	# SAVE COINS AT CHECKPOINT - ABSOLUTELY CRITICAL
	print(">>> ATTEMPTING TO SAVE COINS <<<")
	
	var coin_manager = get_node_or_null("/root/CoinManager")
	if coin_manager == null:
		print(">>> ERROR: CoinManager NOT FOUND! <<<")
		return
	
	print(">>> CoinManager found! <<<")
	var current_coins = coin_manager.total_coins
	print(">>> Current coins:", current_coins, "<<<")
	print(">>> Calling save function... <<<")
	
	coin_manager.save_checkpoint_coins_simple(current_coins)
	
	print(">>> CHECKPOINT COINS SAVED! <<<")

# --------------------
# Coin reset on respawn
# --------------------
func _reset_coins_on_respawn() -> void:
	"""Reset coins when player respawns - restore all collected coins"""
	print("[Player] === STARTING COIN RESET ON RESPAWN ===")
	
	# Reset coin manager's count FIRST (before restoring coins)
	if has_node("/root/CoinManager"):
		var coin_manager = get_node("/root/CoinManager")
		print("[Player] Calling reset_current_scene_coins()...")
		coin_manager.reset_current_scene_coins()
		print("[Player] CoinManager reports total_coins:", coin_manager.total_coins)
	else:
		push_warning("[Player] CoinManager not found")
		return
	
	# Find all coins in the scene (including hidden ones)
	var all_coins = get_tree().get_nodes_in_group("coins")
	var restored_count = 0
	
	print("[Player] Found", all_coins.size(), "coins in scene to check for restoration")
	
	for coin in all_coins:
		if coin.has_method("restore"):
			coin.restore()
			restored_count += 1
	
	print("[Player] Restored", restored_count, "coins")
	print("[Player] === COIN RESET COMPLETE ===")

# --------------------
# Danger Zone Detection
# --------------------
func _connect_to_danger_zones() -> void:
	# Find all danger zones in the scene
	var danger_zones: Array[Node] = get_tree().get_nodes_in_group("danger_zones")
	for zone in danger_zones:
		if zone.has_signal("body_entered"):
			zone.body_entered.connect(_on_danger_zone_entered)

func _on_danger_zone_entered(body: Node) -> void:
	if body == self:
		print("Player entered danger zone - dying!")
		die()

# --------------------
# Physics Process
# --------------------
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	# Check for fall death (optional)
	# Removed per user request

	# -------- Attack --------
	if Input.is_action_just_pressed(attack_action_name) and not is_attacking and not is_dashing:
		is_attacking = true
		attack_timer = attack_duration
		_hit_instances_this_attack.clear()
		if sprite and sprite.sprite_frames.has_animation(attack_anim_name):
			sprite.play(attack_anim_name)
		if knife_sfx:
			knife_sfx.play()
		
		# Position knife hitbox based on facing direction
		if knife_hitbox and sprite:
			var hitbox_collision = knife_hitbox.get_node_or_null("CollisionShape2D")
			if hitbox_collision:
				if sprite.flip_h:  # Facing left
					hitbox_collision.position.x = -abs(hitbox_collision.position.x)
				else:  # Facing right
					hitbox_collision.position.x = abs(hitbox_collision.position.x)
		
		# Show and play slash effect
		if slash_effect:
			slash_effect.visible = true
			slash_effect.flip_h = sprite.flip_h if sprite else false
			# Play the slash animation (use whatever animation exists in the sprite frames)
			if slash_effect.sprite_frames:
				if slash_effect.sprite_frames.has_animation("default"):
					slash_effect.play("default")
				elif slash_effect.sprite_frames.has_animation("slash"):
					slash_effect.play("slash")
			# Hide slash effect after animation
			var slash_timer: SceneTreeTimer = get_tree().create_timer(attack_duration)
			slash_timer.timeout.connect(func():
				if slash_effect:
					slash_effect.visible = false
			)
		
		if knife_hitbox:
			knife_hitbox.monitoring = true
			var timer: SceneTreeTimer = get_tree().create_timer(attack_duration * 0.5)
			timer.timeout.connect(func():
				if knife_hitbox:
					knife_hitbox.monitoring = false
			)
		# Emit signal so enemies can react
		knife_attack_started.emit()

	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0.0:
			is_attacking = false
			# Attack just finished: immediately pick a normal movement animation
			if sprite:
				var want_after_attack := "idle"
				if not is_on_floor():
					want_after_attack = "jump" if velocity.y < 0 else "fall"
				elif abs(velocity.x) > 10:
					want_after_attack = "run"
				if sprite.sprite_frames and sprite.sprite_frames.has_animation(want_after_attack):
					_current_anim = want_after_attack
					sprite.play(_current_anim)

	# -------- Coyote & Jump Buffer --------
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = max(_coyote_timer - delta, 0.0)

	if Input.is_action_just_pressed("ui_accept"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = max(_jump_buffer_timer - delta, 0.0)

	# -------- Stamina Regeneration (Use-based system) --------
	if _stamina_regen_timer > 0.0:
		_stamina_regen_timer -= delta
	else:
		# Regenerate stamina uses slowly
		if current_stamina_uses < max_stamina_uses:
			_stamina_regen_accumulator += delta * stamina_regen_rate
			if _stamina_regen_accumulator >= 1.0:
				current_stamina_uses = min(current_stamina_uses + 1, max_stamina_uses)
				_stamina_regen_accumulator = 0.0
				_update_stamina_display()
	
	# -------- Dash Cooldown --------
	if _dash_cooldown > 0.0:
		_dash_cooldown -= delta
	
	# -------- Dash (Shift key or 'dash' action) --------
	if (Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("dash")) and not is_attacking and not is_dashing and current_stamina_uses > 0 and _dash_cooldown <= 0.0:
		# Get current movement direction
		var input_dir: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		
		# Dash in facing direction if no input, otherwise in input direction
		var dash_left: bool = false
		if input_dir != 0:
			dash_left = input_dir < 0
		else:
			# Dash in facing direction
			dash_left = sprite.flip_h if sprite else false
		
		_perform_dash(dash_left)

	if is_dashing:
		dash_timer -= delta
		velocity.x = (1 if not sprite.flip_h else -1) * dash_speed
		velocity.y = 0
		move_and_slide()
		if dash_timer <= 0.0:
			is_dashing = false
			# Dash just finished: immediately pick a normal movement animation
			if sprite:
				var want_after_dash := "idle"
				if not is_on_floor():
					want_after_dash = "jump" if velocity.y < 0 else "fall"
				elif abs(velocity.x) > 10:
					want_after_dash = "run"
				if sprite.sprite_frames and sprite.sprite_frames.has_animation(want_after_dash):
					_current_anim = want_after_dash
					sprite.play(_current_anim)
		return  # skip normal movement while dashing

	# -------- Horizontal movement --------
	var input_dir: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if not is_attacking and not is_dashing:
		velocity.x = input_dir * speed

	# -------- Variable Jump Height System --------
	# Start jump
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		# Start with minimum jump velocity
		velocity.y = min_jump_velocity
		_is_jumping = true
		_jump_hold_timer = 0.0
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		if jump_sfx:
			jump_sfx.play()
	
	# Continue jump - add velocity while holding button
	if _is_jumping and Input.is_action_pressed("ui_accept") and velocity.y < 0.0:
		_jump_hold_timer += delta
		
		# Calculate jump strength based on hold time (0.0 to 1.0)
		var hold_strength: float = min(_jump_hold_timer / jump_hold_time, 1.0)
		
		# Interpolate between min and max jump velocity
		var target_velocity: float = lerp(min_jump_velocity, max_jump_velocity, hold_strength)
		
		# Apply additional upward force (only while rising and holding)
		if _jump_hold_timer < jump_hold_time:
			var boost: float = (max_jump_velocity - min_jump_velocity) * (delta / jump_hold_time)
			velocity.y += boost
			# Clamp to max jump velocity
			velocity.y = max(velocity.y, max_jump_velocity)
	else:
		# Released jump button or started falling
		_is_jumping = false
		_jump_hold_timer = 0.0

	# -------- Gravity (Hollow Knight/Dead Cells style) --------
	if velocity.y < 0.0 and not Input.is_action_pressed("ui_accept"):
		# Jump cut: fall faster when releasing jump button
		velocity.y += gravity * jump_cut_multiplier * delta
		_is_jumping = false  # Cancel jump boost
	elif velocity.y > 0.0:
		# Apply extra gravity when falling for snappier feel
		velocity.y += gravity * fast_fall_gravity_multiplier * delta
	else:
		# Normal gravity at peak of jump
		velocity.y += gravity * delta

	# Cap fall speed
	if velocity.y > max_fall_speed:
		velocity.y = max_fall_speed

	move_and_slide()

	# -------- Animation --------
	if not is_attacking and not is_dashing:
		var want_anim := "idle"
		if not is_on_floor():
			want_anim = "jump" if velocity.y < 0 else "fall"
		elif abs(velocity.x) > 10:
			want_anim = "run"

		if sprite and sprite.sprite_frames.has_animation(want_anim) and want_anim != _current_anim:
			_current_anim = want_anim
			sprite.play(_current_anim)

	# -------- Flip Sprite --------
	if sprite:
		if velocity.x < -10:
			sprite.flip_h = true
		elif velocity.x > 10:
			sprite.flip_h = false
		
		# Flip knife hitbox position to match sprite direction
		if knife_hitbox:
			var hitbox_collision = knife_hitbox.get_node_or_null("CollisionShape2D")
			if hitbox_collision:
				if sprite.flip_h:  # Facing left
					hitbox_collision.position.x = -abs(hitbox_collision.position.x)
				else:  # Facing right
					hitbox_collision.position.x = abs(hitbox_collision.position.x)
