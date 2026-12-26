shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment(){
 float u=UV.x-.5-(UV.y-.5)*.32;
 float a=1.-smoothstep(.17,.29,abs(u));
 float bands=.42+.58*smoothstep(.015,.06,abs(fract(u*5.)-.5));
 ALBEDO=vec3(.22,.49,.62);
 ALPHA=.105*a*bands*smoothstep(0.,.22,UV.y)*(1.-smoothstep(.32,1.,UV.y));
}