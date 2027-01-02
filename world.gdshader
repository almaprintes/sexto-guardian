shader_type spatial;
render_mode ambient_light_disabled,specular_disabled,cull_disabled;
global uniform vec4 guardian_focus;
global uniform vec4 contact_center;
global uniform vec4 solar_path;
uniform bool local_grass=false;
uniform float wind = 0.0;
uniform float cutoff = 1000.0;
uniform sampler2D detail_map : repeat_enable, filter_linear_mipmap;
uniform int finish=0;
uniform bool grain = false;
uniform bool cliff = false;
float fleck(vec2 uv){
 vec3 v=fract(uv.xyx*vec3(.1031,.1030,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float strata(vec2 uv){
 vec2 cell=floor(uv);
 vec2 f=fract(uv);
 f=f*f*(3.-2.*f);
 return mix(mix(fleck(cell),fleck(cell+vec2(1,0)),f.x),
            mix(fleck(cell+vec2(0,1)),fleck(cell+vec2(1,1)),f.x),f.y);
}
varying float local_height;
varying vec3 wp;
varying vec3 n;
void vertex(){
 local_height=VERTEX.y+.5;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float phase=TIME*1.74-wp.x*.82-wp.z*.47;
 if(local_grass){
  float range_to_player=distance(MODEL_MATRIX[3].xyz,guardian_focus.xyz);
  float fade=1.-smoothstep(cutoff*.62,cutoff,range_to_player);
  VERTEX.y=local_height*fade-.5;
  VERTEX.xz*=fade;
 }
 VERTEX.x+=wind*(sin(phase)+0.4*sin(2.6*phase))*max(0.,VERTEX.y+0.5);
}
void fragment(){
 vec3 sight=guardian_focus.xyz-CAMERA_POSITION_WORLD;
 vec3 offset_cam=wp-CAMERA_POSITION_WORLD;
 float t_cam=dot(offset_cam,sight)/max(.001,dot(sight,sight));
 if(guardian_focus.w>.5 && t_cam>0. && t_cam<.996 && finish==2){
  float radial=length(offset_cam-sight*t_cam);
  float mask=smoothstep(.45,1.22,radial/max(.36,t_cam));
  if(mask<1. && mask<fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))))+.001)discard;
 }
 float d=distance(wp,CAMERA_POSITION_WORLD);
 vec3 l=normalize(vec3(-0.65,0.82,-0.35));
 float a=dot(n,l);
 vec3 c=COLOR.rgb*(a>0.42?vec3(1.09,1.04,0.94):a>0.?vec3(0.94,0.91,0.95):vec3(0.67,0.69,0.84));
 if(cliff && d<24.){
  vec2 q=floor(vec2(wp.x+wp.z,wp.y)*90.)/90.;
  float chip=fleck(q*90.);
  float warp=strata(q*2.7)+.21*strata(q*10.);
  vec2 uv=vec2(q.x,q.y+.24*q.x+.31*warp);
  float band=strata(uv*vec2(2.4,8.));
  float grit=strata(uv*vec2(15.,31.));
  float seam=abs(band-.46+.12*(grit-.5));
  float split=(1.-smoothstep(.012,.049,seam))*smoothstep(.39,.66,grit);
  float value=.75+.21*warp+.17*band+.16*grit+.08*chip-.31*split;
  c*=mix(floor(value*16.)/16.,1.,smoothstep(6.,24.,d));
 }else if(grain){
  vec2 plane=wp.xz+wp.y*vec2(.37,.69);
  vec2 stone=abs(n.y)>.65?wp.xz:vec2(wp.x+wp.z,wp.y);
  vec2 coord=finish==2?UV*vec2(2.,.57):finish==3?stone*.62:plane*.25;
  float grain_base=texture(detail_map,coord).r-.5;
  vec3 micro=texture(detail_map,coord*3.71+vec2(.13,.41)).rgb-.5;
  float grain_fine=micro.r;
  float near_detail=1.-smoothstep(8.,40.,d);
  if(finish==1){
   float meadow=texture(detail_map,wp.xz*.052).r;
   float stroke=texture(detail_map,wp.xz*vec2(2.4,.74)+grain_base*.08).r;
   c*=mix(vec3(.69,.84,1.04),vec3(1.24,1.09,.77),smoothstep(.20,.79,meadow));
   c*=1.+grain_base*.42+near_detail*(grain_fine*.24+.19*(stroke-.5));
   c+=vec3(.11,.105,.022)*smoothstep(.64,.81,stroke)*near_detail;
   float wave=sin(TIME*1.74-wp.x*.82-wp.z*.47+grain_base*.65);
   float blades=texture(detail_map,wp.xz*vec2(1.7,.45)+stroke*.035+vec2(.018*wave,0.)).b;
   c*=1.+.046*wave*(.72+grain_base);
   c*=1.+near_detail*(.16*(blades-.5)+.09*micro.g);
  }else if(finish==2){
   // Cylindrical grain follows the lean of each branch.
   vec2 wood=vec2(UV.x*2.,UV.y*.37);
   float warp=texture(detail_map,wood).r-.5;
   vec2 furrow=vec2(wood.x+warp*.095,wood.y*.47);
   float ridge=texture(detail_map,furrow).r;
   float split=1.-smoothstep(.285,.42,ridge);
   float edge=smoothstep(.55,.79,ridge);
   c=mix(COLOR.rgb,vec3(.69,.46,.29),.18)*(.85+.28*max(a,0.));
   c*=1.+near_detail*(.39*edge-.44*split+.52*warp);
   float bark=texture(detail_map,coord*vec2(1.26,.66)+grain_fine*.023).g;
   c*=1.+near_detail*(.29*(bark-.5)-.12*(1.-smoothstep(.02,.07,abs(bark-.34))));
   c*=1.+.51*grain_base+.23*grain_fine;
   c*=1.-.24*(1.-smoothstep(.01,.08,abs(grain_base+.16)))*near_detail;
  }else if(finish==3){
   float vein=abs(grain_base+.08*grain_fine+.045*micro.g+.12);
   float pits=smoothstep(.18,.36,micro.g);
   c*=1.+near_detail*(.18*micro.b-.16*pits+.02);
   c*=1.+.36*grain_base+.24*grain_fine;
   c*=1.-.24*(1.-smoothstep(.004,.032,vein))*near_detail;
   if(COLOR.r>COLOR.g && COLOR.g>COLOR.b && n.y>.8){
    float bevel=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
    c*=.77+.23*smoothstep(.0,.061,bevel+grain_fine*.055);
    c=mix(c,vec3(.36,.43,.16),.52*smoothstep(.13,.34,grain_base)*(1.-smoothstep(.0,.18,bevel)));
   }
  }else{
   c*=1.+.41*grain_base+.29*grain_fine;
  }
 }
 // Fade from shaded roots to sunlit tips. One extra fleck per canopy pixel.
 if(wind>.2){
  c*=mix(vec3(.64,.74,.72),vec3(1.09,1.06,.94),smoothstep(.0,.85,local_height));
 }else if(wind>0.){
  float leaf=fleck(floor(wp.xz*15.)+floor(wp.y*17.));
  float light=smoothstep(.08,.93,local_height+.31*(leaf-.5));
  c*=mix(vec3(.83,.63,.74),vec3(1.08,1.06,.93),light);
  c+=vec3(.11,.095,.044)*smoothstep(.69,.91,leaf)*light;
 }
 vec3 offset=wp-contact_center.xyz;
 vec2 footprint=offset.xz/vec2(.51,.36);
 float contact=(1.0-smoothstep(.04,1.0,dot(footprint,footprint)))*(1.0-smoothstep(.10,.52,abs(offset.y)));
 c*=1.0-.54*contact*contact_center.w;
 float farfade=local_grass?0.:smoothstep(cutoff*.76,cutoff,d);
 if(solar_path.w>.5){
  vec3 sun=solar_path.xyz;
  float day=smoothstep(-.19,.25,sun.y);
  float dusk=1.-smoothstep(.0,.32,abs(sun.y));
  float light_side=max(0.,dot(n,sun));
  vec3 cool=vec3(.22,.29,.52)+vec3(.12,.19,.28)*max(0.,dot(n,-sun));
  vec3 warm=vec3(.82,.83,.94)+light_side*vec3(.33,.27,.12);
  c*=mix(cool,warm,day);
  c+=dusk*vec3(.65,.23,.06)*light_side*(.26+c);
  vec3 haze=mix(vec3(.135,.15,.29),vec3(.69,.76,.98),day);
  haze=mix(haze,vec3(.91,.42,.33),.7*dusk);
  ALBEDO=mix(c,haze,max(.76*smoothstep(7.,155.,d),farfade*.65));
  if(solar_path.y<.15 && abs(wp.x)<10. && (finish==1 || finish==3)){
   float row=clamp(round((wp.z+71.)/20.),0.,7.)*20.-71.;
   float dx=abs(wp.x-3.2*sin(-row*.105))-2.28;
   float glow=1.-smoothstep(.15,4.,length(vec2(dx,wp.z-row)));
   ALBEDO+=vec3(.62,.31,.076)*glow*glow*(1.-smoothstep(-.14,.15,solar_path.y));
  }
 }else{
 ALBEDO=mix(c,vec3(.69,.76,.98),max(0.62*smoothstep(9.,165.,d),farfade*.65));
 }
 float sunlit=solar_path.w>.5?smoothstep(-.2,.3,solar_path.y):1.;
 float luminance=dot(ALBEDO,vec3(.2126,.7152,.0722));
 vec3 muted=mix(ALBEDO,vec3(luminance),0.46);
 ALBEDO=mix(muted,vec3(.45,.49,.59),.05+.13*sunlit);
 if(finish==2){
  ALBEDO=mix(ALBEDO,c,.38*sunlit*(1.-smoothstep(12.,38.,d)));
  EMISSION=ALBEDO*vec3(.23,.245,.28)*(.32+.68*sunlit);
 }

}
// Retain the painted palette and tint only occluded fragments.
void light(){
 float strength=solar_path.w>.5?smoothstep(.02,.18,abs(solar_path.y)):1.;
 float daylight=solar_path.w>.5?smoothstep(.01,.28,solar_path.y):1.;
 if(finish==2){
  float facing=max(0.,dot(NORMAL,LIGHT));
  DIFFUSE_LIGHT+=vec3(.47,.45,.43)+ATTENUATION*(.22+.56*facing)*vec3(1.,.89,.70)*daylight;
 }else{
  vec3 shade=vec3(.50,.55,.72);
  if(finish==1 || wind>.2)shade=mix(shade,vec3(.62,.69,.79),daylight);
  DIFFUSE_LIGHT+=ALBEDO*mix(vec3(1.),shade,strength*(1.-ATTENUATION));
 }
}
