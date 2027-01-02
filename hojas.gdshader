shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
global uniform vec4 guardian_focus;
global uniform vec4 solar_path;
uniform sampler2D leaves : repeat_disable, filter_linear_mipmap;
uniform bool shadow_mask=false;
uniform sampler2D gaps : repeat_enable, filter_linear_mipmap;
uniform float cutoff=120.;
varying float flutter;
varying float altitude;
varying vec3 world_pos;

void vertex(){
 vec3 anchor=MODEL_MATRIX[3].xyz;
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float phase=dot(anchor.xz,vec2(.52,.29))+.51*anchor.y;
 float gust=sin(TIME*.64-phase)+.43*sin(TIME*.97-.56*phase);
 float tips=length(UV-.5);
 flutter=sin(TIME*2.15+dot(p,vec3(1.7,1.,2.3)));
 altitude=clamp(.5+(p.y-anchor.y)*.52,0.,1.);
 vec3 sway=vec3(.024,.006,.013)*gust*(.64+altitude)+vec3(.012,.025,.016)*flutter*tips;
 world_pos=p+sway;
 VERTEX+=transpose(MODEL_NORMAL_MATRIX)*sway;
}
void fragment(){
 // Project common gaps through overlapping sprays along the light direction.
 if(shadow_mask){
  vec3 ray=solar_path.w>.5?solar_path.xyz:vec3(-.3869,.766,.5134);
  vec3 u=normalize(cross(ray,vec3(1.,0.,0.)));
  vec2 plane=vec2(dot(world_pos,u),dot(world_pos,cross(ray,u)));
  vec2 drift=.024*vec2(sin(TIME*1.13+plane.y),cos(TIME*.87+plane.x));
  float hole=texture(gaps,(plane+drift)*.32).r;
  if(hole>.61 || texture(leaves,UV).a<.58)discard;
 }
 vec3 sight=guardian_focus.xyz-CAMERA_POSITION_WORLD;
 vec3 offset_cam=world_pos-CAMERA_POSITION_WORLD;
 float t_cam=dot(offset_cam,sight)/max(.001,dot(sight,sight));
 if(!shadow_mask && guardian_focus.w>.5 && t_cam>0. && t_cam<.996){
  float radial=length(offset_cam-sight*t_cam);
  float mask=smoothstep(.45,1.22,radial/max(.36,t_cam));
  if(mask<1. && mask<fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))))+.001)discard;
 }
 float d=distance(world_pos,CAMERA_POSITION_WORLD);
 float closeup=1.-smoothstep(8.,29.,d);
 vec2 uv=UV+vec2(.003,.0015)*flutter*closeup;
 vec4 leaf=texture(leaves,uv);
 if(leaf.a<mix(.32,.54,closeup)){discard;}
 float glint=flutter*(leaf.g-.5)*closeup;
 float lit=clamp(.54*altitude+.79*leaf.r-.17+.19*glint,0.,1.);
 vec3 paint=COLOR.rgb*mix(vec3(.64,.42,.49),vec3(1.19,1.1,.94),lit);
 paint+=vec3(.23,.18,.052)*(smoothstep(.76,.97,lit)+leaf.b*.32*closeup);
 vec3 haze=vec3(.69,.76,.98);
 if(solar_path.w>.5){
  float day=smoothstep(-.19,.25,solar_path.y);
  float sunset=1.-smoothstep(.0,.32,abs(solar_path.y));
  paint*=mix(vec3(.25,.32,.54),vec3(1.),day)+sunset*vec3(.29,.06,.0);
  haze=mix(mix(vec3(.135,.15,.29),haze,day),vec3(.91,.42,.33),.7*sunset);
 }
 ALBEDO=mix(paint,haze,max(.68*smoothstep(9.,165.,d),smoothstep(.76*cutoff,cutoff,d)*.65));
 float sunlit=solar_path.w>.5?smoothstep(-.2,.3,solar_path.y):1.;
 float luminance=dot(ALBEDO,vec3(.2126,.7152,.0722));
 vec3 muted=mix(ALBEDO,vec3(luminance),0.49);
 ALBEDO=mix(muted,vec3(.45,.49,.59),.05+.13*sunlit);

}
void light(){
 DIFFUSE_LIGHT+=ALBEDO*mix(vec3(.62,.54,.67),vec3(1.),ATTENUATION);
}
