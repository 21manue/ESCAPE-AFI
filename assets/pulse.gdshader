shader_type spatial;
render_mode unshaded;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 float phase=sin(p.y*8.-TIME*.54+sin(atan(p.z,p.x)*6.)*.42);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
 vec3 c=mix(vec3(.015,.052,.56),vec3(.025,.183,.98),.5+.5*phase);
 c=mix(c,vec3(.75,.019,.96),1.-smoothstep(-.44,-.15,p.y));
 ALBEDO=c+vec3(.21,.32,.6)*edge+.047*step(.925,sin(p.y*236.-TIME*2.));
}