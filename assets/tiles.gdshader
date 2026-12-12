shader_type spatial;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 vec2 t=vec2(p.x+p.y,p.x-p.y)/1.65;
 vec2 d=abs(fract(t)-.5);
 float tile=mod(floor(t.x)+floor(t.y),2.);
 vec3 c=mix(vec3(.82,.719,.606),vec3(.943,.849,.714),tile);
 float e=max(d.x,d.y);
 float w=min(.045,fwidth(e));
 c=mix(c,vec3(.46,.395,.362),smoothstep(.49-w,.499+w,e));
 if(abs(p.x)>10.0 || abs(p.y)>10.0) c*=vec3(.59,.87,.94);
 if(abs(max(abs(p.x),abs(p.y))-9.85)<.065) c=vec3(.035,.48,.5);
 if(abs(max(abs(p.x),abs(p.y))-9.66)<.032) c=vec3(1.,.52,.083);
 if(length(p)<3.05) c*=vec3(.93,.715,.52);
 if(abs(length(p)-2.94)<.04) c=vec3(1.,.905,.774);
 ALBEDO=c;ROUGHNESS=.42;SPECULAR=.26;
}