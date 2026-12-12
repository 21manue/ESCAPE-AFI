shader_type spatial;
uniform vec3 tint : source_color;
uniform bool change;
void fragment(){
 vec3 c=COLOR.rgb;
 ALBEDO=change?mix(c,c.bgr*tint+vec3(.04,.21,.08),.86):mix(c,tint,.62);
 ROUGHNESS=.64;
}
