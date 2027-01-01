shader_type spatial;
render_mode cull_disabled, specular_disabled;
void fragment(){
 vec3 n=normalize(NORMAL);
 float edge=abs(dot(n,VIEW));
 float ink=1.0-smoothstep(.10,.29,edge);
 float rim=smoothstep(.16,.33,edge)*(1.-smoothstep(.34,.52,edge))*max(0.,n.y-.4*n.x);
 ALBEDO=mix(COLOR.rgb,vec3(.055,.042,.12),ink*.88);
 EMISSION=vec3(.25,.18,.11)*rim;
 ROUGHNESS=.52;
}
