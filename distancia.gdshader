shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus_m = 4.35;
uniform float radius = 1.65;
void vertex() {
 POSITION=vec4(VERTEX.xy,1.0,1.0);
}
void fragment() {
 float depth=texture(scene_depth,SCREEN_UV).r;
 float ndc=depth;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ndc=depth*2.0-1.0;
#endif
 vec4 eye=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,ndc,1.0);
 float meters=-eye.z/eye.w;
 float blur=smoothstep(7.0,57.0,meters-focus_m);
 vec3 color=texture(scene_color,SCREEN_UV).rgb;
 if(blur>0.015){
  vec2 step_uv=radius*blur*clamp(VIEWPORT_SIZE.y/720.0,0.65,1.6)/VIEWPORT_SIZE;
  vec2 a=vec2(0.92,0.38)*step_uv;
  vec2 b=vec2(-0.38,0.92)*step_uv;
  vec3 taps=texture(scene_color,SCREEN_UV+a).rgb+texture(scene_color,SCREEN_UV-a).rgb;
  taps+=texture(scene_color,SCREEN_UV+b).rgb+texture(scene_color,SCREEN_UV-b).rgb;
  color=mix(color,taps*0.25,0.78);
 }
 ALBEDO=color;
 ALPHA=1.0;
}
