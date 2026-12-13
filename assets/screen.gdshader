shader_type spatial;
render_mode unshaded;
// Animated advertising display: drifting colour bands, a bouncing product disc and a ticker.
uniform vec3 c1:source_color=vec3(.3,.7,1.);
uniform vec3 c2:source_color=vec3(1.,.5,.7);
uniform float seed=0.;
void fragment(){
 vec2 uv=UV;
 float t=TIME*.35+seed;
 vec3 c=mix(c1,c2,.5+.5*sin(uv.x*2.6+uv.y*1.7+t*1.6));
 vec2 dp=vec2(.5+.28*sin(t*1.3),.45+.12*cos(t*2.1));
 float d=length((uv-dp)*vec2(1.8,1.));
 c=mix(c,vec3(1.,.97,.88),smoothstep(.2,.185,d));
 c=mix(c,c1*.6,smoothstep(.13,.12,d)*.6);
 float bar=step(.86,uv.y);
 c=mix(c,vec3(.12,.12,.16),bar);
 c=mix(c,vec3(1.,.85,.3),bar*step(.5,fract(uv.x*7.-t*2.))*.6);
 float glint=smoothstep(.04,0.,abs(fract(uv.x-uv.y*.4-t*.5)-.5))*.25;
 ALBEDO=(c+glint)*.82;
}
