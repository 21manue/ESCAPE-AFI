shader_type spatial;
render_mode unshaded;
uniform float gain=2.1;
uniform bool painted=true;
void fragment(){ALBEDO=(painted?COLOR.rgb:vec3(1.,.73,.42))*gain;}
