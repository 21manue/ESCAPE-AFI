shader_type spatial;
uniform sampler2D water:filter_linear_mipmap,repeat_enable;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=world.xz*.19;
 vec2 v=texture(water,uv+TIME*.024).rg+texture(water,uv.yx-TIME*.031).gr-1.;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(v.x,0.,v.y)*2.65);
 ALBEDO=vec3(.028,.48,.54)+.075*sin(world.z*9.+v.x*23.+TIME*2.);
 METALLIC=.41;ROUGHNESS=.09;SPECULAR=.85;
}