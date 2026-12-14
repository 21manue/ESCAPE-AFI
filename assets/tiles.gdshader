shader_type spatial;
uniform sampler2D aggregate:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D relief:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 t=pos.xz/1.58;
 vec3 a=texture(aggregate,t).rgb;
 vec3 n=texture(relief,t).rgb;
 float alt=mod(floor(t.x)+floor(t.y),2.);
 vec3 c=mix(vec3(.97,.86,.6),vec3(1.,.92,.7),alt);
 float band=abs(pos.x);
 if(band>10.9&&band<13.9) c=mix(vec3(.93,.76,.47),vec3(.98,.86,.6),alt);
 if(abs(band-10.95)<.042||abs(band-13.84)<.042)c=vec3(1.,.51,.135);
 ALBEDO=a*c*.72;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(n.x-.5,0.,n.y-.5)*.24);
 ROUGHNESS=clamp(n.b,.22,.28);
 METALLIC=.125;
 SPECULAR=.79;
}
