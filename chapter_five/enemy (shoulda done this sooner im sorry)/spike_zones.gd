extends Area2D

@export var damage_amount: int = 5
@export var damage_interval: float = 1.0  # seconds between each hit

@onready var damage_timer: Timer = $DamageTimer

var player_in_zone: Node2D = null


func _ready() -> void:
	# connect the signals (if not connected in the editor)
	self.body_entered.connect(_on_body_entered)
	self.body_exited.connect(_on_body_exited)
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	damage_timer.wait_time = damage_interval
	damage_timer.one_shot = true  # ensure it waits before next hit


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("character") and body.has_method("take_damage"):
		player_in_zone = body
		_deal_damage()  # deal immediate damage when touching spikes


func _on_body_exited(body: Node2D) -> void:
	if body == player_in_zone:
		player_in_zone = null
		damage_timer.stop()


func _on_damage_timer_timeout() -> void:
	# timer finished; if still in zone, deal damage again
	if player_in_zone and player_in_zone.has_method("take_damage"):
		_deal_damage()


func _deal_damage() -> void:
	if player_in_zone:
		player_in_zone.take_damage(damage_amount)
		damage_timer.start()  # start cooldown
