shader_type spatial;
// Inverse rescale the rounded silhouette, keeping fillets circular on long beams.
uniform sampler2D coat:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform int profile=0;
uniform float span=2.2;
uniform float polish=0.0;
varying vec3 pos;
varying vec3 world_normal;
varying float base;
void vertex(){
 vec3 size=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 if(profile==1){
  float r=min(.125,.41*min(size.x,min(size.y,size.z)));
  VERTEX=sign(VERTEX)*(.5-(.5-abs(VERTEX))*(10.*r/max(size,vec3(.001))));
 }
 // MultiMesh instances have independent scales. Preserve the bevel normals in
 // their orthonormal frame rather than stretching them along the longest edge.
 mat3 basis=mat3(MODEL_MATRIX[0].xyz/size.x,MODEL_MATRIX[1].xyz/size.y,MODEL_MATRIX[2].xyz/size.z);
 world_normal=normalize(basis*NORMAL);
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 base=smoothstep(-.5,-.29,VERTEX.y);
}
void fragment(){
 vec3 axis=abs(world_normal);
 vec2 uv=axis.y>max(axis.z,axis.x)?pos.xz:(axis.x>axis.z?pos.zy:pos.xy);
 uv/=span;
 vec3 n=texture(grain,uv).rgb;
 vec3 col=texture(coat,uv).rgb*COLOR.rgb;
 ALBEDO=col*mix(vec3(.79,.76,.91),vec3(1.),base);
 ROUGHNESS=clamp(n.z+polish,.16,.9);
 SPECULAR=mix(.47,.16,smoothstep(.56,.8,ROUGHNESS));
 NORMAL=normalize(mat3(VIEW_MATRIX)*world_normal+vec3(n.xy-.5,0.)*.28);
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
 EMISSION=(vec3(.068,.056,.1)*rim+.018)*col;
}
