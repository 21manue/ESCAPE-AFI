shader_type spatial;
uniform vec3 tint : source_color;
uniform bool change;
void fragment(){
 vec3 c=COLOR.rgb;
 ALBEDO=change?mix(c,c.bgr*tint+vec3(.04,.21,.08),.86):mix(c,tint*(.67+.4*max(c.r,max(c.g,c.b))),.79);
 ROUGHNESS=.64;
}
