shader_type spatial;
render_mode cull_disabled;
// Vertex coloured foliage with a gentle wind sway that grows with height.
uniform float sway=.045;
void vertex(){
 vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
 float h=max(abs(VERTEX.y)-.23,0.);
 float t=TIME*1.15+o.x*.23+o.z*.19;
 VERTEX.x+=(sin(t)+.35*sin(t*2.7))*sway*h;
 VERTEX.z+=cos(t*.83)*sway*.6*h;
}
void fragment(){
 float glint=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 ALBEDO=COLOR.rgb*(.96+.04*NORMAL.y);
 EMISSION=glint*vec3(.069,.096,.043);
 ROUGHNESS=.78;
 SPECULAR=.25;
}
