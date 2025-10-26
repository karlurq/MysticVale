extends Panel

@onready var text_label: RichTextLabel = $RichTextLabel

var lines: Array = []
var current_index: int = 0
var active: bool = false

# Show dialogue lines
func start_dialogue(dialogue_lines: Array):
	lines = dialogue_lines
	current_index = 0
	active = true
	visible = true
	_show_current_line()

func next_line():
	if not active:
		return

	current_index += 1
	if current_index >= lines.size():
		_end_dialogue()
	else:
		_show_current_line()

func _show_current_line():
	text_label.clear()
	text_label.append_bbcode(lines[current_index])

func _end_dialogue():
	active = false
	visible = false
	lines = []
	current_index = 0
