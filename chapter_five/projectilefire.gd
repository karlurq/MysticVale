extends CharacterBody2D

@export var SPEED: float = 300
@export var MAX_DISTANCE: float = 1000  # maximum distance projectile can travel
var spawnPos: Vector2
var rota: float
var damage: int = 30
var projectile_owner: Node = null  # Changed from 'owner' to avoid conflict with built-in property

func _ready() -> void:
	global_position = spawnPos
	global_rotation = rota
	# Fix: Godot 4 signal connection - CollisionShape2D doesn't have body_entered
	# Need to add Area2D for detection or use move_and_collide

func _physics_process(delta: float) -> void:
	var direction: Vector2 = Vector2(cos(rota), sin(rota))
	velocity = direction * SPEED
	var collision: KinematicCollision2D = move_and_collide(velocity * delta)
	
	if collision:
		_on_collision(collision.get_collider())
	
	# Check distance traveled
	if global_position.distance_to(spawnPos) >= MAX_DISTANCE:
		queue_free()

func _on_collision(body: Node) -> void:
	if body == projectile_owner:
		return  # Ignore hitting the boss itself
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
