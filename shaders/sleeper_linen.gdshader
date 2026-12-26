shader_type spatial;
render_mode cull_disabled;

uniform vec4 dye : source_color = vec4(.28,.29,.27,1.);
uniform float stain_offset = 0.0;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 p = local_position;
	float warp = sin(p.x * 225.0 + sin(p.y * 38.0)) * sin(p.y * 238.0);
	float grime = sin(p.x * 8.0 + p.y * 12.0) * sin(p.z * 18.0 - p.y * 8.0);
	float blot = 1.0 - smoothstep(.73, 1.22,
		length(vec2((p.x - stain_offset) * 1.8, (p.y - 1.61) * 1.45)) + .12 * grime);
	float trails = 1.0 - smoothstep(.028, .074,
		abs(p.x - stain_offset - .17 + .054 * sin(p.y * 15.0)));
	trails *= smoothstep(.41, .77, p.y) * (1.0 - smoothstep(1.42, 1.68, p.y));
	float blood = max(blot * .91, trails * .66);
	vec3 fabric = dye.rgb * (.81 + .13 * grime + .14 * warp);
	ALBEDO = mix(fabric, vec3(.16,.024,.023) * (.83 + .22 * grime + .12 * warp), blood);
	ROUGHNESS = .98 - .20 * blood;
}
