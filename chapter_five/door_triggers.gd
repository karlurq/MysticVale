extends Node

@onready var no_entry_zone: Area2D = $NoEntryZones
@onready var no_entry_label: Label = $NoEntry
@onready var locked_sfx = $LockedDoor

var player_in_range: bool = false

func _ready():
	no_entry_zone.body_entered.connect(_on_body_entered)
	no_entry_zone.body_exited.connect(_on_body_exited)
	no_entry_label.text = "Can't go in there."
	no_entry_label.visible = false

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("interact"):
		if locked_sfx:
			locked_sfx.play()
		_show_no_entry()

func _on_body_entered(body: Node):
	if body.is_in_group("character"):
		player_in_range = true

func _on_body_exited(body: Node):
	if body.is_in_group("character"):
		player_in_range = false
		no_entry_label.visible = false  

func _show_no_entry():
	no_entry_label.visible = true
	
	await get_tree().create_timer(2.0).timeout
	no_entry_label.visible = false
