shader_type spatial;
// Inverted hull outline for the object the player can pick up. Width is kept constant in
// world units however the mesh is scaled, and it pulses gently.
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(1.0, 0.92, 0.35, 1.0);
uniform float width = 0.022;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	VERTEX += NORMAL * width * (1.0 + 0.25 * sin(TIME * 6.0)) / max(s, 0.0001);
}
void fragment() {
	ALBEDO = tint.rgb;
}
