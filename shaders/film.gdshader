shader_type canvas_item;
uniform sampler2D frame : hint_screen_texture, filter_linear;
uniform float fade=0.;
uniform float fear=0.;
uniform float bars=.036;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 c=texture(frame,uv).rgb;
 float grain=fract(sin(dot(FRAGCOORD.xy,vec2(12.9898,78.233))+floor(TIME*18.))*43758.545);
 float r=length((uv-.5)*vec2(.93,1.12));
 float v=1.-smoothstep(.19,.81,r)*(.69+.19*fear);
 float l=dot(c,vec3(.2126,.7152,.0722));
 c=mix(c,vec3(l),.09+.2*fear);
 c=pow(max(c,vec3(0.)),vec3(1.115,1.063,1.05));
 c+=vec3(.005,.012,.016)*(1.-l);
 c*=mix(vec3(.91,1.02,1.025),vec3(1.05,.996,.932),smoothstep(.17,.74,l));
 c+=vec3(.062,.006,0.)*fear*smoothstep(.29,.87,r);
 float mask=smoothstep(bars,bars+.002,min(uv.y,1.-uv.y));
 COLOR=vec4((c*v+(grain-.5)*.019)*(1.-fade)*mask,1.);
}