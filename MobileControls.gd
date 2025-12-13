extends CanvasLayer

@onready var interact_button: TouchScreenButton = $"Root/InteractButton"

func _ready() -> void:
	# Only show on phones/tablets; hide on PC
	visible = OS.has_feature("mobile")
	if interact_button:
		interact_button.visible = false


# Called by interactable objects (NPCs, portals, checkpoints, shops, etc.)
# to show/hide the dedicated mobile Interact button when the player is in range.
func set_interact_visible(visible: bool) -> void:
	if not interact_button:
		return
	interact_button.visible = visible
