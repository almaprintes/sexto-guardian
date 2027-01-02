shader_type spatial;
render_mode cull_disabled;
uniform sampler2D paint : source_color, filter_linear_mipmap, repeat_disable;
uniform int surface_kind=0;
varying vec3 local_p;
void vertex(){local_p=VERTEX;}
void fragment(){
 vec3 n=normalize(NORMAL);
 float facing=abs(dot(n,VIEW));
 float grazing=1.0-smoothstep(0.02,0.22,facing);
 float rim=pow(1.0-facing,3.0)*max(0.0,n.y-0.42*n.x);
 vec3 tint=texture(paint,UV).rgb;
 ROUGHNESS=0.84;
 SPECULAR=0.18;
 EMISSION=vec3(0.0);
 if(surface_kind==1){
  grazing*=0.12;
  ROUGHNESS=0.64;
  SPECULAR=0.26;
  EMISSION=tint*vec3(0.10,0.063,0.048);
 }else if(surface_kind==2){
  ROUGHNESS=0.43;
  SPECULAR=0.35;
  rim*=1.6;
 }else{
  vec2 weave=local_p.xy+local_p.z*vec2(0.62,0.41);
  float mask=1.0-smoothstep(0.001,0.005,length(fwidth(weave)));
  tint*=1.0+mask*0.044*sin(weave.x*1170.0)*sin(weave.y*1090.0);
 }
 ALBEDO=mix(tint,tint*vec3(0.26,0.22,0.39),grazing);
 EMISSION+=vec3(0.17,0.112,0.068)*rim;
}
