extends CharacterBody2D

@export var max_health: int = 300
var current_health: int = max_health
@export var damage: int = 25  # You were missing the 'damage' variable for the projectile

@export var move_speed: float = 100
@export var gravity_value: float = 100.0
@export var detection_range: float = 600.0
@export var attack_cooldown: float = 2.0
@export var patrol_distance: float = 300.0
@export var projectile_scene: PackedScene = load("res://ANOTHERWORLD/projectilefire.tscn")

@onready var attack_sfx = $AttackSFX
@onready var hurt_sfx = $HurtSFX
@onready var death_sfx = $DeathSFX

@onready var attack_timer: Timer = $AttackTimer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: CharacterBody2D = null
var is_dead := false
var is_attacking := false
var is_hurt := false

var start_position := Vector2.ZERO
var moving_right := true

func _ready():
	start_position = global_position
	current_health = max_health
	
	if attack_timer:
		attack_timer.wait_time = attack_cooldown
		attack_timer.timeout.connect(_on_cooldown_timeout)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += gravity_value * delta

	if not player:
		var players = get_tree().get_nodes_in_group("character")
		if players.size() > 0:
			player = players[0]

	if not is_attacking and not is_hurt:
		if player and global_position.distance_to(player.global_position) <= detection_range:
			var direction = (player.global_position - global_position).normalized()
			velocity.x = direction.x * move_speed
		else:
			if moving_right:
				velocity.x = move_speed
				if global_position.x >= start_position.x + patrol_distance:
					moving_right = false
			else:
				velocity.x = -move_speed
				if global_position.x <= start_position.x - patrol_distance:
					moving_right = true

	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

	move_and_slide()

	# Attack logic
	if player and not is_attacking and attack_timer and attack_timer.is_stopped():
		var distance = global_position.distance_to(player.global_position)
		if distance <= detection_range:
			attack_timer.start()

	# Animations
	if not is_attacking and not is_hurt:
		if velocity.x != 0:
			sprite.play("walk")
		else:
			sprite.play("idle")
	elif is_hurt:
		sprite.play("hurt")

func _on_cooldown_timeout() -> void:
	if is_dead or not player:
		return

	is_attacking = true

	if attack_sfx:
		attack_sfx.play()
	sprite.play("attack")

	await get_tree().create_timer(0.5).timeout
	shoot_at(player.global_position)

	await sprite.animation_finished
	is_attacking = false

func shoot_at(target_pos: Vector2) -> void:
	var projectile = projectile_scene.instantiate()
	projectile.spawnPos = global_position
	projectile.rota = (target_pos - global_position).angle()
	projectile.damage = damage
	projectile.owner = self  # Avoid hitting the boss itself
	get_tree().current_scene.add_child(projectile)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	
	current_health -= amount
	is_hurt = true

	if hurt_sfx:
		hurt_sfx.play()
	sprite.play("hurt")
	await sprite.animation_finished
	is_hurt = false
	
	if current_health <= 0:
		die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	if death_sfx:
		death_sfx.play()
	sprite.play("death")
