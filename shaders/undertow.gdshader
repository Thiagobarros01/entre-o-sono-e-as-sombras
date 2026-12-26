shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform float clock = 0.0;
uniform float level = 0.0;
uniform float disturbance = 0.0;
uniform float source_x = 0.0;
uniform vec4 deep_color : source_color = vec4(.018,.12,.145,1.0);
uniform vec4 foam_color : source_color = vec4(.20,.56,.48,1.0);
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	VERTEX.y += .045*sin(VERTEX.x*2.1 + clock*1.25) + .019*sin(VERTEX.x*5.4-clock*.8);
}

void fragment() {
	float ripple = sin(world_position.x*2.0 + clock*1.2)*.5 + sin(world_position.x*4.7-clock*.73)*.25;
	float crest = smoothstep(.51,.88,ripple + .26*sin(world_position.z*3.0+clock));
	float distance_to_step = length(vec2(world_position.x - source_x, world_position.z));
	float rings = pow(max(0.0, sin(distance_to_step * 15.0 - clock * 9.0)), 6.0);
	float wake = rings * exp(-distance_to_step * .67) * disturbance;
	vec3 water = mix(deep_color.rgb,foam_color.rgb,clamp(crest*.47 + wake * .68,0.0,1.0));
	float depth = clamp(.37 + .12*level + .14*ripple, .18, .78);
	ALBEDO = water;
	ROUGHNESS = .19;
	METALLIC = .28;
	ALPHA = depth;
}
