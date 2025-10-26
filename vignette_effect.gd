extends CanvasLayer

## Vignette Effect - Darkens edges of screen, keeps center (player) bright

@export var vignette_intensity: float = 0.6  # How dark the edges are (0-1)
@export var vignette_radius: float = 0.5  # Size of bright area (0-1)
@export var vignette_softness: float = 0.5  # Softness of edge falloff (0-1)
@export var vignette_color: Color = Color.BLACK  # Color of vignette

func _ready() -> void:
    layer = 100  # High layer to be on top
    _create_vignette()

func _create_vignette() -> void:
    """Create a vignette overlay using a shader"""
    
    # Create a ColorRect that covers the screen
    var vignette_rect = ColorRect.new()
    vignette_rect.name = "VignetteRect"
    vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(vignette_rect)
    
    # Create vignette shader
    var shader_code = """
shader_type canvas_item;

uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.6;
uniform float vignette_radius : hint_range(0.0, 1.0) = 0.5;
uniform float vignette_softness : hint_range(0.0, 1.0) = 0.5;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
    // Get normalized UV coordinates (0-1)
    vec2 uv = UV;
    
    // Center the coordinates (-0.5 to 0.5)
    vec2 center_uv = uv - vec2(0.5);
    
    // Calculate distance from center
    float dist = length(center_uv);
    
    // Create vignette effect with smooth falloff
    float vignette = smoothstep(vignette_radius, vignette_radius + vignette_softness, dist);
    
    // Apply vignette
    float alpha = vignette * vignette_intensity;
    COLOR = vec4(vignette_color.rgb, alpha);
}
"""
    
    var shader = Shader.new()
    shader.code = shader_code
    
    var material = ShaderMaterial.new()
    material.shader = shader
    
    # Set initial shader parameters
    material.set_shader_parameter("vignette_intensity", vignette_intensity)
    material.set_shader_parameter("vignette_radius", vignette_radius)
    material.set_shader_parameter("vignette_softness", vignette_softness)
    material.set_shader_parameter("vignette_color", vignette_color)
    
    vignette_rect.material = material
    
    print("[Vignette] Effect created - Intensity:", vignette_intensity, "Radius:", vignette_radius)

# Update vignette parameters in real-time
func set_intensity(value: float) -> void:
    vignette_intensity = clamp(value, 0.0, 1.0)
    _update_shader_params()

func set_radius(value: float) -> void:
    vignette_radius = clamp(value, 0.0, 1.0)
    _update_shader_params()

func set_softness(value: float) -> void:
    vignette_softness = clamp(value, 0.0, 1.0)
    _update_shader_params()

func _update_shader_params() -> void:
    var rect = get_node_or_null("VignetteRect")
    if rect and rect.material:
        var mat = rect.material as ShaderMaterial
        if mat:
            mat.set_shader_parameter("vignette_intensity", vignette_intensity)
            mat.set_shader_parameter("vignette_radius", vignette_radius)
            mat.set_shader_parameter("vignette_softness", vignette_softness)
            mat.set_shader_parameter("vignette_color", vignette_color)

