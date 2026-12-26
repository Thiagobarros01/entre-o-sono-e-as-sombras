shader_type spatial;
render_mode unshaded, cull_disabled;

void fragment() {
	vec2 p = (UV - vec2(.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) discard;
	float a = atan(p.y, p.x);
	float twist = sin(a * 6.0 + r * 26.0 - TIME * 4.0);
	float corona = smoothstep(.56,.77,r) * (1.0 - smoothstep(.81,.99,r));
	float rim = exp(-abs(r-.73-.028*twist)*35.0);
	float streak = pow(.5+.5*sin(a*11.0-r*44.0+TIME*3.9),4.0);
	vec3 glow = mix(vec3(.23,.44,.92),vec3(1.0,.56,.24),.5+.5*sin(a-TIME*.7));
	ALBEDO = glow * (rim*1.7 + corona*(.10+streak*.7));
	EMISSION = ALBEDO * .72;
}
