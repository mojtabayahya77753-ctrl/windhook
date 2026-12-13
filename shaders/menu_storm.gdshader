shader_type canvas_item;
// خلفية القائمة: عاصفة هادئة بطبقات ضباب ونجوم.

uniform vec4 base_color : source_color = vec4(0.03, 0.06, 0.10, 1.0);
uniform vec4 storm_color : source_color = vec4(0.22, 0.55, 0.72, 1.0);
uniform vec4 accent_color : source_color = vec4(0.98, 0.72, 0.25, 1.0);
uniform float speed = 0.12;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * speed;
	float band = 0.0;
	for (int i = 0; i < 4; i++) {
		float fi = float(i);
		float y = uv.y + sin(uv.x * 3.0 + fi * 1.7 + t * (1.0 + fi * 0.3)) * 0.06;
		band += smoothstep(0.025, 0.0, abs(y - 0.32 - fi * 0.12)) * 0.22;
	}
	float haze = 0.5 + 0.5 * sin(uv.x * 8.0 - t * 2.0 + sin(uv.y * 5.0 + t));
	vec3 col = base_color.rgb;
	col = mix(col, storm_color.rgb, clamp(band * 0.6 + haze * 0.08, 0.0, 1.0));
	float glow = smoothstep(0.8, 0.0, distance(uv, vec2(0.52, 0.42)));
	col += storm_color.rgb * glow * 0.16;
	float dust = step(0.9975, hash(floor(uv * 240.0) + floor(t)));
	col += vec3(dust) * 0.55;
	float vig = smoothstep(1.0, 0.3, distance(uv, vec2(0.5)));
	col *= mix(0.6, 1.0, vig);
	col += accent_color.rgb * smoothstep(0.45, 1.0, uv.y) * 0.05;
	COLOR = vec4(col, 1.0);
}
