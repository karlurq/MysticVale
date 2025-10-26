extends Area2D

@export var weapon_name: String = "sword"
@export var weapon_damage_value: int = 25  
@onready var pickup_sound = $AudioStreamPlayer2D

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node2D):
	if body.is_in_group("character"):
		
		if "unlocked_weapons" in body and not body.unlocked_weapons.has(weapon_name):
			body.unlocked_weapons.append(weapon_name)
			print("Unlocked new weapon:", weapon_name)

		
		if "weapon_damage" in body:
			body.weapon_damage[weapon_name] = weapon_damage_value
			print("%s damage set to %d" % [weapon_name, weapon_damage_value])

		
		if body.has_method("equip_weapon"):
			body.equip_weapon(weapon_name)

		
		if pickup_sound:
			var temp_sound = pickup_sound.duplicate()
			get_tree().current_scene.add_child(temp_sound)
			temp_sound.play()
			temp_sound.finished.connect(temp_sound.queue_free)

		queue_free()
