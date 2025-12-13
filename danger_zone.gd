extends Area2D

# Danger Zone - kills player when they enter (INSTANT DEATH)
@export var instant_death: bool = true
@export var damage_amount: int = 9999  # Massive damage to ensure death
@export var debug: bool = true

var bodies_in_zone: Array[Node] = []

func _ready() -> void:
	# Add to danger zones group for easy detection
	add_to_group("danger_zones")
	
	# Connect signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Ensure the area is monitoring
	monitoring = true
	monitorable = true
	
	# Set collision layers for proper detection
	# Layer 8 for danger zones, Mask 4 to detect player body (now on layer 4)
	collision_layer = 8
	collision_mask = 4
	
	if debug:
		print("[DangerZone] Ready at: ", global_position)
		print("[DangerZone] Collision - Layer:", collision_layer, "Mask:", collision_mask)

func _physics_process(delta: float) -> void:
	# Continuously monitor all bodies in the zone
	# This ensures we catch players even if they move fast
	for i in range(bodies_in_zone.size() - 1, -1, -1):
		var body = bodies_in_zone[i]
		
		# Remove invalid bodies
		if not is_instance_valid(body):
			bodies_in_zone.remove_at(i)
			continue
		
		# Try to kill any living player in the zone
		if not is_player_dead(body):
			_attempt_kill(body)


func _on_body_entered(body: Node) -> void:
	if debug:
		print("[DangerZone] Body entered: ", body.name if body else "null", " | Groups: ", body.get_groups() if body else [])
	
	if not is_instance_valid(body):
		return
	
	# Check if the body is a player
	var is_player: bool = body.is_in_group("player") or body.is_in_group("character")
	if not is_player:
		if debug:
			print("[DangerZone] Not a player, ignoring")
		return
	
	# Add to tracking array if not already there
	if body not in bodies_in_zone:
		bodies_in_zone.append(body)
		if debug:
			print("[DangerZone] Added player to tracking. Total in zone:", bodies_in_zone.size())
	
	# Try to kill immediately
	_attempt_kill(body)

func _on_body_exited(body: Node) -> void:
	# Remove from tracking
	if body in bodies_in_zone:
		bodies_in_zone.erase(body)
		if debug:
			print("[DangerZone] Player exited. Remaining in zone:", bodies_in_zone.size())
	
	if debug:
		print("[DangerZone] Body exited: ", body.name if body else "null")

func is_player_dead(body: Node) -> bool:
	return ("is_dead" in body and body.is_dead)

func remove_body_from_tracking(body: Node) -> void:
	"""Remove a body from tracking (called when player dies/respawns)"""
	if body in bodies_in_zone:
		bodies_in_zone.erase(body)
		if debug:
			print("[DangerZone] Removed body from tracking: ", body.name if body else "null")

func _attempt_kill(body: Node) -> void:
	if not is_instance_valid(body):
		return
	
	# Check if player is already dead or dying
	if is_player_dead(body):
		if debug:
			print("[DangerZone] Player already dead/dying, skipping")
		return
	
	# Check if player has the _is_dying flag set (prevents overlapping death sequences)
	if "_is_dying" in body and body._is_dying:
		if debug:
			print("[DangerZone] Player is already in death sequence, skipping")
		return
	
	if debug:
		print("[DangerZone] ⚠️ INSTANT DEATH - KILLING PLAYER: ", body.name)
		print("[DangerZone] Player state - is_dead:", body.get("is_dead"), " invincible:", body.get("invincible"), " _is_dying:", body.get("_is_dying"))
	
	# Kill the player immediately
	if body.has_method("die"):
		if debug:
			print("[DangerZone] ✓ Calling die() method")
		body.die()
	elif body.has_method("take_damage"):
		if debug:
			print("[DangerZone] ✓ Calling take_damage() with ", damage_amount)
		body.take_damage(damage_amount)
	else:
		if debug:
			print("[DangerZone] ✗ ERROR: No die() or take_damage() method found!")
		# Last resort - try to set health to 0
		if "health" in body:
			body.health = 0
		if "current_health" in body:
			body.current_health = 0
		if "current_hits" in body:
			body.current_hits = 0
		push_warning("Danger Zone: Could not kill player - no die() or take_damage() method found")
