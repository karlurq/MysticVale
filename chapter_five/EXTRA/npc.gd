extends Node2D

@onready var interaction_area: Area2D = $Area2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dialogue_ui: CanvasLayer = $Dialogue
@onready var dialogue_panel: Panel = $Dialogue/Panel
@onready var dialogue_label: RichTextLabel = $Dialogue/RichTextLabel
@onready var click_sfx = $ClickSFX
@onready var breath_sfx = $Breathing

var player_in_range: bool = false
var dialogue_lines: Array = [
	"What are you doing here? You're not supposed to be here.",
	"Came to save the princess? Why would you do that? Do you even know what she had done?",
	"Do you even know what you're getting into? Do you know who you're saving?",
	"I suppose not. She's locked there for a reason.",
	"A little bit of advice, I would turn my back now if I were you. You coming here was foolish.",
	"A bit of rereading history would do you good, kid..."
]
var current_index: int = 0
var dialogue_active: bool = false

func _ready():
	dialogue_ui.visible = false
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	$Label.visible = false
	$Label.text = "Press [E] to interact."
	_update_mobile_interact(false)

func _process(_delta):
	if player_in_range and Input.is_action_just_pressed("interact") and not dialogue_active:
		if click_sfx:
			click_sfx.play()
		if breath_sfx:
			breath_sfx.play()
		_start_dialogue()
	elif dialogue_active and Input.is_action_just_pressed("interact"):
		if click_sfx:
			click_sfx.play()
		_next_line()

func _on_body_entered(body: Node):
	if body.is_in_group("character"):
		player_in_range = true
		$Label.visible = true
		_update_mobile_interact(true)

func _on_body_exited(body: Node):
	if body.is_in_group("character"):
		player_in_range = false
		$Label.visible = false
		_update_mobile_interact(false)

# Start dialogue
func _start_dialogue():
	dialogue_active = true
	current_index = 0
	dialogue_ui.visible = true
	_show_current_line()

# Advance dialogue
func _next_line():
	current_index += 1
	if current_index >= dialogue_lines.size():
		_end_dialogue()
	else:
		_show_current_line()

func _show_current_line():
	dialogue_label.clear()
	dialogue_label.text = dialogue_lines[current_index]

# End dialogue
func _end_dialogue():
	dialogue_active = false
	dialogue_ui.visible = false
	if breath_sfx:
		breath_sfx.stop()
	if not player_in_range:
		_update_mobile_interact(false)


func _update_mobile_interact(visible: bool) -> void:
	var mc = get_tree().get_first_node_in_group("mobile_controls")
	if mc and mc.has_method("set_interact_visible"):
		mc.set_interact_visible(visible)
