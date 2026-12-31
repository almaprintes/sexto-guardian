shader_type spatial;
render_mode unshaded,cull_disabled;
global uniform vec4 contact_center;
uniform float wind = 0.0;
uniform float cutoff = 1000.0;
uniform bool grain = false;
varying vec3 wp;
varying vec3 n;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float phase=TIME*2.1+wp.x*0.7+wp.z*0.54;
 VERTEX.x+=wind*(sin(phase)+0.4*sin(2.6*phase))*max(0.,VERTEX.y+0.5);
}
void fragment(){
 float d=distance(wp,CAMERA_POSITION_WORLD);
 vec3 l=normalize(vec3(-0.65,0.82,-0.35));
 float a=dot(n,l);
 vec3 c=COLOR.rgb*(a>0.42?vec3(1.09,1.04,0.94):a>0.?vec3(0.94,0.91,0.95):vec3(0.67,0.69,0.84));
 if(grain){
  vec3 p=floor(wp*8.);
  float noise=fract(sin(dot(mod(p,vec3(119.)),vec3(12.9898,78.233,33.23)))*4375.5);
  c*=0.91+floor(noise*4.)*0.055;
 }
 vec3 offset=wp-contact_center.xyz;
 vec2 footprint=offset.xz/vec2(.51,.36);
 float contact=(1.0-smoothstep(.04,1.0,dot(footprint,footprint)))*(1.0-smoothstep(.10,.52,abs(offset.y)));
 c*=1.0-.54*contact*contact_center.w;
 float farfade=smoothstep(cutoff*.76,cutoff,d);
 ALBEDO=mix(c,vec3(.69,.76,.98),max(0.62*smoothstep(9.,165.,d),farfade*.65));
}
