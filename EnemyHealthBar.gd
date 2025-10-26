extends ProgressBar

# Enemy Health Bar - Automatically follows the enemy and updates

@export var offset_y: float = -40.0  # Distance above enemy (negative = above)
@export var show_on_damage_only: bool = false  # If true, only show when damaged
@export var hide_delay: float = 2.0  # Seconds before hiding after damage

var parent_enemy: Node = null
var hide_timer: float = 0.0

func _ready() -> void:
	# Get parent enemy
	parent_enemy = get_parent()
	
	# Setup health bar appearance
	show_percentage = false  # Hide percentage text
	
	# If show_on_damage_only is true, start hidden
	if show_on_damage_only:
		visible = false

func _process(delta: float) -> void:
	if not parent_enemy:
		return
	
	# Update health bar value
	if "current_health" in parent_enemy and "max_health" in parent_enemy:
		max_value = parent_enemy.max_health
		value = parent_enemy.current_health
		
		# Auto-hide logic
		if show_on_damage_only:
			if value < max_value:
				visible = true
				hide_timer = hide_delay
			
			if hide_timer > 0:
				hide_timer -= delta
				if hide_timer <= 0:
					visible = false

func show_health_bar() -> void:
	"""Call this when enemy takes damage to show the bar"""
	if show_on_damage_only:
		visible = true
		hide_timer = hide_delay
