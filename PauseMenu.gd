# PauseMenu_final.gd
extends CanvasLayer

# Toggle this to false if you don't want the game paused while settings open
const PAUSE_ON_OPEN := true

var icon_btn
var panel
var resume_btn
var restart_btn
var quit_btn

func _ready() -> void:
	# Make sure UI keeps processing while paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 2

	icon_btn = get_node_or_null("IconButton")
	panel = get_node_or_null("Panel")

	if panel:
		resume_btn = panel.get_node_or_null("VBoxContainer/Resume")
		restart_btn = panel.get_node_or_null("VBoxContainer/Restart")
		quit_btn = panel.get_node_or_null("VBoxContainer/Quit")
		panel.visible = false

	# Configure icon button to not interfere with gameplay
	if icon_btn:
		icon_btn.focus_mode = Control.FOCUS_NONE
		icon_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		var cb_icon: Callable = Callable(self, "_on_icon_pressed")
		if not icon_btn.is_connected("pressed", cb_icon):
			icon_btn.connect("pressed", cb_icon)

	# Connect menu buttons (if present)
	if resume_btn:
		var cb_resume: Callable = Callable(self, "_on_resume_pressed")
		if not resume_btn.is_connected("pressed", cb_resume):
			resume_btn.connect("pressed", cb_resume)
	if restart_btn:
		var cb_restart: Callable = Callable(self, "_on_restart_pressed")
		if not restart_btn.is_connected("pressed", cb_restart):
			restart_btn.connect("pressed", cb_restart)
	if quit_btn:
		var cb_quit: Callable = Callable(self, "_on_quit_pressed")
		if not quit_btn.is_connected("pressed", cb_quit):
			quit_btn.connect("pressed", cb_quit)

	# Allow ESC (or custom pause action) to toggle overlay
	set_process_unhandled_input(true)


func _is_pause_pressed(event: InputEvent) -> bool:
	# ONLY use ESC key for pause to avoid conflicts with jump/other actions
	if event is InputEventKey:
		var key_event = event as InputEventKey
		return key_event.pressed and key_event.keycode == KEY_ESCAPE and not key_event.echo
	return false

func _unhandled_input(event) -> void:
	# Ignore mouse button events to prevent accidental triggering
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		return
	
	# Explicitly ignore SPACE key (used for jumping) to prevent conflicts
	if event is InputEventKey:
		var key_event = event as InputEventKey
		if key_event.keycode == KEY_SPACE or key_event.physical_keycode == KEY_SPACE:
			return
	
	if _is_pause_pressed(event):
		if not panel:
			return
		if panel.visible:
			_close_overlay()
		else:
			_open_overlay()
		# Mark event as handled to prevent further processing
		get_viewport().set_input_as_handled()


# --- icon toggles overlay ---
func _on_icon_pressed() -> void:
	if not panel:
		return
	if panel.visible:
		_close_overlay()
	else:
		_open_overlay()


func _open_overlay() -> void:
	panel.visible = true
	if PAUSE_ON_OPEN:
		get_tree().paused = true
	# optionally hide the icon when overlay is open:
	if icon_btn:
		icon_btn.visible = false
	if resume_btn:
		resume_btn.grab_focus()


func _close_overlay() -> void:
	panel.visible = false
	if PAUSE_ON_OPEN:
		get_tree().paused = false
	if icon_btn:
		icon_btn.visible = true
		icon_btn.grab_focus()


# --- menu button handlers ---
func _on_resume_pressed() -> void:
	_close_overlay()

func _on_restart_pressed() -> void:
	if PAUSE_ON_OPEN:
		get_tree().paused = false
	
	# Completely reset all coin progress (including checkpoints) when restarting
	if has_node("/root/CoinManager"):
		get_node("/root/CoinManager").reset_all_progress()
		print("[PauseMenu] All coin progress reset on restart")
	
	var cur: Node = get_tree().current_scene
	if cur and cur.scene_file_path != "":
		get_tree().change_scene_to_file(cur.scene_file_path)
	else:
		print("Restart failed: current scene has no file path.")

func _on_quit_pressed() -> void:
	if PAUSE_ON_OPEN:
		get_tree().paused = false
	
	# Completely reset all coin progress when quitting to main menu
	if has_node("/root/CoinManager"):
		get_node("/root/CoinManager").reset_all_progress()
		print("[PauseMenu] All coin progress reset on quit to main menu")
	
	var path: String = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		# Try alternative paths
		path = "res://MainMenu/Scenes/MainMenu.tscn"
		if not ResourceLoader.exists(path):
			path = "res://MainMenu.tscn"
			if not ResourceLoader.exists(path):
				push_error("MainMenu scene not found. Tried multiple paths.")
				return
	
	get_tree().change_scene_to_file(path)
