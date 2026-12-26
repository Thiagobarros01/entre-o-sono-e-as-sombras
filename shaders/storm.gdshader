shader_type spatial;
render_mode unshaded;
uniform sampler2D dirt : repeat_enable,filter_linear_mipmap;
uniform float flash=0.;
varying vec2 pane;
float hash(float i){return fract(sin(i*54.71)*839.13);}
void vertex(){pane=VERTEX.xy/vec2(3.33,4.11)+.5;}
void fragment(){
 vec2 uv=pane;
 float haze=texture(dirt,uv*1.2).r;
 vec2 edge=smoothstep(vec2(0.),vec2(.29),uv)*smoothstep(vec2(0.),vec2(.29),1.-uv);
 float cloud=texture(dirt,vec2(uv.x*.86+TIME*.013,uv.y*.39)).g;
 float sky=(.28+.95*edge.x*edge.y)*(.4+.62*uv.y)*(.38+.59*haze+.32*cloud);
 float drops=0.;
 for(int i=0;i<2;i++){
  float u=uv.x*(109.+63.*float(i))+uv.y*2.;
  float seed=hash(floor(u));
  float v=fract(uv.y*3.+TIME*(.17+seed*.69)+seed*9.);
  float x=fract(u)-.5+.09*sin(uv.y*53.+seed*6.);
  drops+=exp(-x*x*93.)*exp(-v*24.)*step(.32,seed);
 }
 ALBEDO=vec3(.24,.53,.66)*sky*(1.+flash*2.7)+drops*.86;
}