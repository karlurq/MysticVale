extends ProgressBar

@export var max_health: int = 100
@export var current_health: int = 100

func _ready() -> void:
	max_value = max_health
	value = current_health
	show_percentage = false

func set_health(current_hp: int, max_hp: int = -1) -> void:
	current_health = current_hp
	if max_hp > 0:
		max_health = max_hp
		max_value = max_health
	value = current_health

func set_max_health(max_hp: int) -> void:
	max_health = max_hp
	max_value = max_health

func take_damage(amount: int) -> void:
	current_health = max(0, current_health - amount)
	value = current_health

func heal(amount: int) -> void:
	current_health = min(max_health, current_health + amount)
	value = current_health
