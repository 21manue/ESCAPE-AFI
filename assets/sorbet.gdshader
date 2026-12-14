shader_type spatial;
render_mode cull_disabled;
uniform bool tripo=false;
uniform float hue=0.;
uniform float glow=0.;
uniform sampler2D original:source_color,repeat_disable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 g=texture(grain,p.xy+p.z*vec2(.73,.41)).rgb;
 vec3 c=tripo ? texture(original,UV).rgb : COLOR.rgb;
 if(hue!=0.){
  // Rotate the hue around the grey axis, keeping brightness.
  vec3 k=vec3(.57735);
  float a=hue*6.2831853;
  c=clamp(c*cos(a)+cross(k,c)*sin(a)+k*dot(k,c)*(1.-cos(a)),0.,1.);
 }
 ALBEDO=c*(.96+g.r*.08);
 ROUGHNESS=g.b+.055;
 SPECULAR=.46;
 NORMAL=normalize(NORMAL+vec3(g.rg-.5,0.)*.32);
 float f=1.-clamp(dot(VIEW,NORMAL),0.,1.);
 EMISSION=c*vec3(.095,.08,.11)+vec3(.139,.102,.164)*f*f*f*f;
 if(glow>0.)EMISSION+=c*glow*smoothstep(.78,.95,max(c.r,max(c.g,c.b)));
}
void light(){
 float nl=dot(NORMAL,LIGHT);
 float ramp=.20*smoothstep(-.06,.08,nl)+.62*max(0.,nl)+.18*smoothstep(.57,.74,nl);
 DIFFUSE_LIGHT+=ramp*LIGHT_COLOR*ATTENUATION/PI;
 float highlight=max(0.,dot(NORMAL,normalize(LIGHT+VIEW)));
 SPECULAR_LIGHT+=(.055*smoothstep(.94,.99,highlight)+.079*pow(highlight,32.))*LIGHT_COLOR*ATTENUATION;
}
