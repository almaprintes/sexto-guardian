shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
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
 ALBEDO=color;
 ALPHA=1.0;
}
