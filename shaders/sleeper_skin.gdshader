shader_type spatial;
render_mode specular_schlick_ggx;

uniform vec4 complexion : source_color = vec4(.58, .53, .47, 1.);
uniform float portrait = 1.0;
uniform float variation = 0.0;
uniform float blood_side = 1.0;
varying vec3 local_position;

float grain(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(grain(cell), grain(cell + vec3(1,0,0)), f.x),
			mix(grain(cell + vec3(0,1,0)), grain(cell + vec3(1,1,0)), f.x), f.y),
		mix(mix(grain(cell + vec3(0,0,1)), grain(cell + vec3(1,0,1)), f.x),
			mix(grain(cell + vec3(0,1,1)), grain(cell + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 p = local_position;
	vec3 seed = vec3(variation * 11.0, 1.0, 3.0);
	float mottling = noise(p * 5.0 + seed);
	float pores = noise(p * 63.0 + seed);
	float grit = noise(p * 22.0 + seed);
	float slope = abs(p.x);
	float front = smoothstep(.18, .52, p.z) * portrait;
	float eye_y = .17 - .33 * (slope - .30);
	float socket = exp(-pow((slope - .36) / .21, 2.0) - pow((p.y - eye_y) / .144, 2.0)) * front;
	float lid = exp(-pow((p.y - eye_y + .019 * cos((slope - .30) * 10.0)) / .018, 2.0)) * front;
	lid *= smoothstep(.15, .23, slope) * (1.0 - smoothstep(.48, .61, slope));
	float lip_y = -.43 - .85 * pow(p.x + .028, 2.0);
	float lips = exp(-pow((p.y - lip_y) / .055, 2.0) - pow(p.x / .34, 4.0)) * front;
	float seam = exp(-pow((p.y - lip_y) / .016, 2.0)) * lips;
	float streak_x = blood_side * (.45 + .082 * p.y + .044 * sin(p.y * 9.0));
	float width = .042 + .038 * mottling + .016 * sin(p.y * 19.0);
	float fluid = (1.0 - smoothstep(width * .36, width, abs(p.x - streak_x + (grit - .5) * .028)));
	fluid *= smoothstep(-.96, -.72, p.y) * (1.0 - smoothstep(.095, .14, p.y)) * front;
	vec3 base = complexion.rgb * (.56 + .46 * mottling + .12 * pores);
	base = mix(base, vec3(.15,.105,.10), socket * .65);
	base = mix(base, vec3(.075,.046,.043), lid * .78);
	base = mix(base, vec3(.19,.078,.075), lips * .62);
	base = mix(base, vec3(.041,.024,.022), seam * .79);
	base = mix(base, mix(vec3(.075,.009,.01), vec3(.31,.032,.027), grit), fluid * .92);
	ALBEDO = base;
	ROUGHNESS = mix(.89 - .14 * grit, .45, fluid);
	SPECULAR = mix(.33, .52, fluid);
}
