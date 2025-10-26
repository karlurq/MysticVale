extends CanvasLayer

@export var fade_delay := 0.5
@onready var label: Label = $Label

var target_scene_path: String
var loading: bool = false

func _ready():
	# Check if a scene path was passed via meta
	if get_tree().root.has_meta("next_scene_path"):
		var path = get_tree().root.get_meta("next_scene_path")
		get_tree().root.remove_meta("next_scene_path")
		start_loading(path)

func start_loading(path: String) -> void:
	if loading:
		return
	loading = true
	target_scene_path = path
	visible = true
	label.text = "Loading..."
	# Validate path first
	if not ResourceLoader.exists(target_scene_path):
		label.text = "Scene not found:\n" + target_scene_path
		if is_inside_tree():
			await get_tree().create_timer(1.0).timeout
		visible = false
		loading = false
		return
	load_scene_async()

func load_scene_async() -> void:
	var req_ok := ResourceLoader.load_threaded_request(target_scene_path)
	if req_ok != OK:
		# Fallback to blocking load
		var res = ResourceLoader.load(target_scene_path)
		if res:
			get_tree().change_scene_to_packed(res)
			visible = false
			loading = false
			return
		label.text = "Failed to load scene."
		if is_inside_tree():
			await get_tree().create_timer(1.0).timeout
		visible = false
		loading = false
		return
	monitor_loading_progress()

func monitor_loading_progress() -> void:
	while true:
		if not is_inside_tree():
			loading = false
			return
			
		var status = ResourceLoader.load_threaded_get_status(target_scene_path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var new_scene = ResourceLoader.load_threaded_get(target_scene_path)
			if new_scene:
				get_tree().change_scene_to_packed(new_scene)
			else:
				# Fallback if retrieval fails
				var res = ResourceLoader.load(target_scene_path)
				if res:
					get_tree().change_scene_to_packed(res)
				else:
					label.text = "Failed to load scene."
			break
		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			# Fallback to blocking load
			var res = ResourceLoader.load(target_scene_path)
			if res:
				get_tree().change_scene_to_packed(res)
			else:
				label.text = "Failed to load scene."
			break
		
		if is_inside_tree():
			await get_tree().create_timer(0.1).timeout  # small delay between checks
		else:
			break
	
	if is_inside_tree():
		await get_tree().create_timer(fade_delay).timeout
	visible = false
	loading = false
