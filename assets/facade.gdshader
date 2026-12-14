shader_type spatial;
// Cartoon curtain wall: bright sky reflection with soft clouds and the Tâmpa ridge,
// white mullions and a warm glow from the lit shops behind the glass.
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
 vec3 dir=normalize((INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz);
 vec2 grid=vec2(wp.x*.37,(wp.y+6.4)*.54);
 vec2 cell=floor(grid);
 float wave=sin(cell.x*12.53+cell.y*6.41);
 // Slightly different pane angles break up the reflection like real glazing.
 float y=dir.y+.012*wave;
 vec3 horizon=vec3(.64,.86,.96);
 vec3 zenith=vec3(.16,.47,.86);
 vec3 sky=mix(horizon,zenith,smoothstep(0.,.55,y));
 float cloud=sin(dir.x*6.+y*4.)+.45*cos(dir.x*13.+y*19.)+.2*sin(y*31.-dir.x*23.);
 sky=mix(sky,vec3(.97,.99,1.),smoothstep(.75,1.5,cloud)*.6*smoothstep(.04,.2,y));
 // Distant mountain ridge and the plaza below the horizon.
 float ridge=.05+.045*sin(dir.x*3.1+1.3)+.025*sin(dir.x*7.7);
 sky=mix(sky,vec3(.42,.62,.70),1.-smoothstep(ridge-.006,ridge+.006,y));
 sky=mix(sky,vec3(.63,.66,.62),1.-smoothstep(-.02,.01,y));
 float fres=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 // Lit interiors: some panes glow warmer, mostly on the lower part of each storey.
 float lit=fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.5453);
 float storey=fract((wp.y+6.4)/6.4);
 vec3 inside=vec3(1.,.83,.58)*(.22+.25*step(.55,lit))*(1.-smoothstep(.15,.75,storey));
 vec2 s=abs(fract(grid)-.5);
 float rim=smoothstep(.474,.49,max(s.x,s.y));
 vec3 glass=sky*(.86+.06*wave)+inside*(1.-fres);
 ALBEDO=mix(glass*.82,vec3(.90,.93,.95),rim);
 EMISSION=mix(inside*.55+sky*.12,vec3(0.),rim);
 ROUGHNESS=mix(.12,.45,rim); METALLIC=mix(.2,0.,rim); SPECULAR=.6;
}
