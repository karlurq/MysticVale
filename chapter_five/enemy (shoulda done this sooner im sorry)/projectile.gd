extends Area2D

@export var SPEED: float = 300
@export var MAX_DISTANCE: float = 1000
var spawnPos: Vector2
var rota: float
var damage: int = 25
var projectile_owner: Node = null

func _ready():
	global_position = spawnPos
	global_rotation = rota
	connect("body_entered", Callable(self, "_on_body_entered"))

func _physics_process(delta: float) -> void:
	var velocity = Vector2(cos(rota), sin(rota)) * SPEED
	position += velocity * delta

	if global_position.distance_to(spawnPos) >= MAX_DISTANCE:
		queue_free()

func _on_body_entered(body):
	if body == projectile_owner:
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
