# OptionsPanel.gd
extends Control

# Slider nodes (adjust node paths)
@onready var master_slider = $Master
@onready var music_slider  = $Music
@onready var sfx_slider    = $SFX

func _ready():
	# initialize slider ranges and current values
	# Convert dB <-> slider (we'll map slider 0..1 to -80..0 dB)
	if master_slider:
		master_slider.min_value = 0.0
		master_slider.max_value = 1.0
		master_slider.value = db_to_slider(get_bus_db("Master"))
		master_slider.value_changed.connect(on_master_volume_changed)
	
	if music_slider:
		music_slider.min_value = 0.0
		music_slider.max_value = 1.0
		music_slider.value = db_to_slider(get_bus_db("Music"))
		music_slider.value_changed.connect(on_music_volume_changed)
	
	if sfx_slider:
		sfx_slider.min_value = 0.0
		sfx_slider.max_value = 1.0
		sfx_slider.value = db_to_slider(get_bus_db("SFX"))
		sfx_slider.value_changed.connect(on_sfx_volume_changed)

func on_master_volume_changed(value):
	set_bus_db("Master", slider_to_db(value))

func on_music_volume_changed(value):
	set_bus_db("Music", slider_to_db(value))

func on_sfx_volume_changed(value):
	set_bus_db("SFX", slider_to_db(value))

# Helpers ------------------------------------------------
func slider_to_db(slider_val: float) -> float:
	# map 0..1 -> -80 .. 0 dB (silence to full)
	return lerp(-80.0, 0.0, clamp(slider_val, 0.0, 1.0))

func db_to_slider(db: float) -> float:
	# inverse of above
	return inverse_lerp(-80.0, 0.0, db)

func inverse_lerp(a: float, b: float, v: float) -> float:
	if b - a == 0:
		return 0.0
	return (v - a) / (b - a)

# Bus access: Godot 4 API
func set_bus_db(bus_name: String, db: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)

func get_bus_db(bus_name: String) -> float:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		return AudioServer.get_bus_volume_db(idx)
	return 0.0
