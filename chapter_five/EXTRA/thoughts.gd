extends Node2D

@onready var interaction_area: Area2D = $Area2D
@onready var dialogue_ui: CanvasLayer = $Dialogue
@onready var dialogue_panel: Panel = $Dialogue/Panel
@onready var dialogue_label: RichTextLabel = $Dialogue/RichTextLabel

@export var typing_speed: float = 0.03

var player_in_range: bool = false
var dialogue_lines: Array = [
	"You thought back to the dying man. You're glad you can't save him.",
	"His words echoed through your mind; is the Princess who you really think she is?",
	"You shook your head. You've come this far, don't stop now."
]
var current_index: int = 0
var dialogue_active: bool = false
var typing: bool = false
var type_task

func _ready():
	dialogue_ui.visible = false
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	#$Label.visible = false
	#$Label.text = "Press [E] to interact."
	_update_mobile_interact(false)

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("interact") and not dialogue_active:
		_start_dialogue()
	elif dialogue_active and Input.is_action_just_pressed("interact"):
		_next_line()

func _on_body_entered(body: Node):
	if body.is_in_group("character"):
		player_in_range = true
		#$Label.visible = true
		_update_mobile_interact(true)

func _on_body_exited(body: Node):
	if body.is_in_group("character"):
		player_in_range = false
		#$Label.visible = false
		_update_mobile_interact(false)

# Start dialogue
func _start_dialogue():
	dialogue_active = true
	current_index = 0
	dialogue_ui.visible = true
	_show_current_line()

# next
func _next_line():
	current_index += 1
	if current_index >= dialogue_lines.size():
		_end_dialogue()
	else:
		_show_current_line()

func _show_current_line():
	dialogue_label.clear()
	dialogue_label.text = dialogue_lines[current_index]

func _type_line(line: String) -> void:
	typing = true
	dialogue_label.text = ""
	for i in line.length():
		dialogue_label.text += line[i]
		await get_tree().create_timer(typing_speed).timeout
	typing = false

func _finish_typing():
	# Instantly show full line
	if current_index < dialogue_lines.size():
		dialogue_label.text = dialogue_lines[current_index]
	typing = false

# End dialogue
func _end_dialogue():
	dialogue_active = false
	dialogue_ui.visible = false
	if not player_in_range:
		_update_mobile_interact(false)


func _update_mobile_interact(visible: bool) -> void:
	var mc = get_tree().get_first_node_in_group("mobile_controls")
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
