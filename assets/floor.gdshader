shader_type spatial;
// Procedural stylised floors in world space: 0 planks, 1 tiles, 2 checker, 3 concrete,
// 4 grass, 5 pavers, 6 deck, 7 asphalt.
uniform sampler2D coat:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform int pattern=0;
uniform vec3 a:source_color=vec3(.8);
uniform vec3 b:source_color=vec3(.7);
uniform vec3 joint:source_color=vec3(.5);
uniform float scale=1.0;
uniform float rough=.62;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vnoise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float seam(vec2 q,float k){vec2 d=abs(fract(q)-.5);vec2 w=fwidth(q)*k;
 return max(smoothstep(.5-w.x-.012,.5,d.x),smoothstep(.5-w.y-.012,.5,d.y));}
void fragment(){
 vec2 p=world.xz/scale;
 vec3 c=a;
 float r=rough;
 if(pattern==0||pattern==6){
  float rows=pattern==6?2.2:4.5;
  float row=floor(p.y*rows);
  vec2 q=vec2(p.x*(pattern==6?.38:.7)+hash(vec2(row,3.1))*5.,p.y*rows);
  float id=hash(vec2(floor(q.x),row));
  c=mix(a,b,id);
  c*=.93+.12*vnoise(vec2(p.x*9.,p.y*rows*2.));
  vec2 d=abs(fract(q)-.5);vec2 w=fwidth(q);
  float e=max(smoothstep(.5-w.y*1.5-.03,.5,d.y),smoothstep(.5-w.x*1.2-.006,.5,d.x));
  c=mix(c,joint,e*.85);
 }else if(pattern==1){
  float id=hash(floor(p));
  c=mix(a,b,step(.5,id))*(.96+.06*vnoise(p*3.));
  c=mix(c,joint,seam(p,1.2)*.9);
 }else if(pattern==2){
  vec2 q=p*1.4;
  c=mix(a,b,mod(floor(q.x)+floor(q.y),2.));
  c=mix(c,joint,seam(q,1.)*.5);
 }else if(pattern==3){
  float n=vnoise(p*2.3)*.6+vnoise(p*11.)*.4;
  c=mix(a,b,n);c*=.97+.06*hash(floor(p*40.));
  c=mix(c,joint,seam(p*.33,1.)*.5);
 }else if(pattern==4){
  float n=vnoise(p*.35)*.55+vnoise(p*1.7)*.3+vnoise(p*7.)*.15;
  c=mix(a,b,n);
  float s=hash(floor(p*9.));
  c*=mix(.92,1.08,step(.86,s)*vnoise(p*30.));
  r=.86;
 }else if(pattern==5){
  float row=floor(p.y*2.6);
  vec2 q=vec2(p.x*1.3+mod(row,2.)*.5,p.y*2.6);
  float id=hash(floor(q)+row*7.);
  c=mix(a,b,id)*(.95+.07*vnoise(p*5.));
  c=mix(c,joint,seam(q,1.3)*.8);
 }else if(pattern==7){
  float n=vnoise(p*6.)*.5+hash(floor(p*60.))*.5;
  c=mix(a,b,n);
  r=.9;
 }
 vec2 uv=p/((pattern==4)?3.2:1.);
 vec3 n=texture(grain,uv).rgb;
 vec3 tex=texture(coat,uv).rgb;
 ALBEDO=pattern==4?mix(c,tex,.81):c*tex;
 ROUGHNESS=pattern<3||pattern==6?n.z:r;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(n.x-.5,0.,n.y-.5)*.42);
 SPECULAR=.44;
}
