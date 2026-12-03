shader_type spatial;
// Actual vertex-color-controlled emissive grout, rendered as one batch.
// Godot Compatibility / mobile WebGL, without post-processing dependencies.
render_mode unshaded, cull_disabled;
void fragment() {
    vec3 cyan_violet = COLOR.rgb;
    ALBEDO = cyan_violet * 0.72;
    EMISSION = cyan_violet * 0.55;
}
