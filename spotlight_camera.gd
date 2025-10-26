extends Node2D

## Spotlight Camera - Creates a fog of war effect with the player in focus

@export var spotlight_radius: float = 200.0  # Radius of light around player
@export var darkness_opacity: float = 0.7  # How dark the surroundings are (0-1)
@export var spotlight_softness: float = 50.0  # Softness of the spotlight edge
@export var use_gradient: bool = true  # Smooth gradient vs hard edge

@onready var darkness_overlay: ColorRect = null
@onready var spotlight_shader: ColorRect = null

func _ready() -> void:
    # Create darkness overlay
    _create_spotlight_effect()

func _create_spotlight_effect() -> void:
    """Create the spotlight shader effect"""
    
    # Create a CanvasLayer to ensure it's always on top
    var canvas_layer = CanvasLayer.new()
    canvas_layer.name = "SpotlightLayer"
    canvas_layer.layer = 100  # High layer to be on top
    add_child(canvas_layer)
    
    # Create a ColorRect that covers the entire screen
    spotlight_shader = ColorRect.new()
    spotlight_shader.name = "SpotlightShader"
    spotlight_shader.set_anchors_preset(Control.PRESET_FULL_RECT)
    spotlight_shader.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas_layer.add_child(spotlight_shader)
    
    # Create the shader material
    var shader_code = """
shader_type canvas_item;

uniform vec2 player_position = vec2(0.5, 0.5);
uniform float spotlight_radius = 200.0;
uniform float darkness_opacity = 0.7;
uniform float spotlight_softness = 50.0;
uniform vec2 screen_size = vec2(1920.0, 1080.0);

void fragment() {
    // Get screen position
    vec2 screen_pos = FRAGCOORD.xy;
    
    // Calculate distance from player
    float dist = distance(screen_pos, player_position);
    
    // Create smooth spotlight falloff
    float spotlight = smoothstep(spotlight_radius + spotlight_softness, spotlight_radius, dist);
    
    // Apply darkness with spotlight
    float darkness = darkness_opacity * (1.0 - spotlight);
    COLOR = vec4(0.0, 0.0, 0.0, darkness);
}
"""
    
    var shader = Shader.new()
    shader.code = shader_code
    
    var material = ShaderMaterial.new()
    material.shader = shader
    spotlight_shader.material = material
    
    print("[Spotlight Camera] Fog of war effect created")

func _process(_delta: float) -> void:
    if not spotlight_shader or not spotlight_shader.material:
        return
    
    # Get player position in screen coordinates
    var player = get_parent()
    if not player:
        return
    
    var camera = get_viewport().get_camera_2d()
    if not camera:
        return
    
    # Get player's global position
    var player_global_pos = player.global_position
    
    # Convert to screen space
    var screen_pos = camera.get_screen_center_position() - player_global_pos
    var viewport_size = get_viewport().get_visible_rect().size
    var center = viewport_size / 2.0
    var player_screen_pos = center - screen_pos
    
    # Update shader uniforms
    var material = spotlight_shader.material as ShaderMaterial
    if material:
        material.set_shader_parameter("player_position", player_screen_pos)
        material.set_shader_parameter("spotlight_radius", spotlight_radius)
        material.set_shader_parameter("darkness_opacity", darkness_opacity)
        material.set_shader_parameter("spotlight_softness", spotlight_softness)
        material.set_shader_parameter("screen_size", viewport_size)

