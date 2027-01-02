shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
global uniform vec4 solar_path;
uniform sampler2D canopy : repeat_disable,filter_linear;
uniform sampler2D gaps : repeat_enable,filter_linear_mipmap;
uniform bool rays=false;
uniform float focus_m = 4.35;
uniform float range_m = 24.0;
uniform float radius = 3.9;
void vertex() {
 POSITION=vec4(VERTEX.xy,1.0,1.0);
}
void fragment() {
 float depth=texture(scene_depth,SCREEN_UV).r;
 float ndc=mix(CLIP_SPACE_FAR,1.0,depth);
 vec4 eye=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,ndc,1.0);
 float meters=-eye.z/eye.w;
 float blur=smoothstep(2.5,range_m,meters-focus_m);
 vec3 color=texture(scene_color,SCREEN_UV).rgb;
 if(blur>0.02){
  vec2 step_uv=radius*sqrt(blur)*clamp(VIEWPORT_SIZE.y/720.0,0.65,1.6)/VIEWPORT_SIZE;
  vec2 a=vec2(0.93,0.36)*step_uv;
  vec2 b=vec2(-0.36,0.93)*step_uv;
  vec2 c=(a+b)*0.34;
  vec2 d=(a-b)*0.34;
  vec3 outer_ring=texture(scene_color,SCREEN_UV+a).rgb+texture(scene_color,SCREEN_UV-a).rgb;
  outer_ring+=texture(scene_color,SCREEN_UV+b).rgb+texture(scene_color,SCREEN_UV-b).rgb;
  vec3 inner_ring=texture(scene_color,SCREEN_UV+c).rgb+texture(scene_color,SCREEN_UV-c).rgb;
  inner_ring+=texture(scene_color,SCREEN_UV+d).rgb+texture(scene_color,SCREEN_UV-d).rgb;
  color=mix(color,inner_ring*0.15+outer_ring*0.10,smoothstep(.02,.4,blur)*.9);
 }
 // Integrate light in the air only up to the nearest opaque surface.
 vec3 sun=solar_path.w>.5?solar_path.xyz:vec3(-.3869,.766,.5134);
 if(rays && sun.y>.12){
  vec3 ray=normalize(mat3(INV_VIEW_MATRIX)*eye.xyz);
  vec3 u=normalize(cross(sun,vec3(1.,0.,0.)));
  vec3 v=cross(sun,u);
  float limit=min(17.,abs(meters)*length(eye.xyz)/max(.001,abs(eye.z)));
  float step_m=limit/12.;
  float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
  float mist=0.;
  for(int i=0;i<12;i++){
   vec3 p=CAMERA_POSITION_WORLD+ray*(float(i)+jitter)*step_m;
   vec2 lookup=p.xz+sun.xz*max(0.,5.-p.y)/sun.y;
   vec2 tree=textureLod(canopy,lookup/200.+.5,0.).rg;
   float below=tree.g*20.-5.-p.y;
   if(tree.r>.03 && below>0.){
    vec2 plane=vec2(dot(p,u),dot(p,v));
    vec2 drift=.024*vec2(sin(TIME*1.13+plane.y),cos(TIME*.87+plane.x));
    float hole=textureLod(gaps,(plane+drift)*.32,.7).r;
    mist+=tree.r*smoothstep(0.,.85,below)*smoothstep(.535,.695,hole);
   }
  }
  float forward=pow(max(0.,dot(ray,sun)),3.);
  float strength=mist*step_m*(.094+.11*forward)*smoothstep(.12,.37,sun.y);
  color+=vec3(1.,.817,.48)*(1.-color*.67)*min(.40,strength);
 }
 ALBEDO=color;
 ALPHA=1.0;
}
