shader_type spatial;
// Cheap, soft radial blob on the actual walking surface. No collision.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform float strength = 0.34;

void fragment() {
    vec2 delta = (UV - vec2(0.5)) * 2.0;
    float radius = length(delta);
    float softness = 1.0 - smoothstep(0.20, 0.98, radius);
    ALBEDO = vec3(0.012, 0.02, 0.05);
    ALPHA = softness * strength;
}
