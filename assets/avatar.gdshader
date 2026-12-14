shader_type spatial;
// Both sides: where rigid toy parts turn apart, the inside of the shell fills the joint.
render_mode cull_disabled;
// Chibi avatar skin: the Tripo texture, with the garment areas (mask R top, G bottom,
// B shoes) re-dyed in the colour of what the player has equipped. Alpha = how much.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D mask_tex : filter_linear_mipmap, repeat_disable;
uniform vec4 top_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 bottom_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 shoe_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float flash = 0.0;

vec3 dye(vec3 c, vec4 t) {
	float lum = dot(c, vec3(0.3, 0.55, 0.15));
	// Keep the folds and seams: shade the new colour by the old brightness.
	vec3 d = t.rgb * clamp(0.35 + lum * 1.35, 0.25, 1.3);
	return mix(c, d, t.a);
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	vec3 m = texture(mask_tex, UV).rgb;
	c = mix(c, dye(c, top_tint), m.r);
	c = mix(c, dye(c, bottom_tint), m.g);
	c = mix(c, dye(c, shoe_tint), m.b);
	ALBEDO = FRONT_FACING ? c : c * 0.55;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	EMISSION = vec3(1.0, 0.35, 0.3) * flash;
	ROUGHNESS = 0.7;
	SPECULAR = 0.35;
}
