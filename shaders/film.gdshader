shader_type canvas_item;
uniform sampler2D frame : hint_screen_texture, filter_linear;
uniform float fade=0.;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 c=texture(frame,uv).rgb;
 float grain=fract(sin(dot(FRAGCOORD.xy,vec2(12.9898,78.233))+floor(TIME*18.))*43758.545);
 float v=1.-smoothstep(.17,.79,length((uv-.5)*vec2(.92,1.1)))*.77;
 c=pow(c,vec3(1.12,1.07,1.06))*vec3(.96,1.,.99);
 COLOR=vec4((c*v+(grain-.5)*.019)*(1.-fade),1.);
}