shader_type spatial;
render_mode cull_disabled;
// Vertex coloured foliage with a gentle wind sway that grows with height.
uniform float sway=.045;
void vertex(){
 vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
 float h=max(VERTEX.y-.35,0.);
 float t=TIME*1.15+o.x*.23+o.z*.19;
 VERTEX.x+=(sin(t)+.35*sin(t*2.7))*sway*h;
 VERTEX.z+=cos(t*.83)*sway*.6*h;
}
void fragment(){
 ALBEDO=COLOR.rgb;
 ROUGHNESS=.78;
 SPECULAR=.25;
}
