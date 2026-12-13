shader_type spatial;
// بطاقة ضباب متحركة: مستطيل شفاف يتلاشى عند الحواف لملء الفراغ بين المنصات.
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled;

uniform vec4 tint : source_color = vec4(0.42, 0.62, 0.72, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.35;
uniform float drift_speed : hint_range(0.0, 1.0) = 0.05;
uniform float scale_uv : hint_range(0.2, 8.0) = 2.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	vec2 uv = UV * scale_uv;
	float t = TIME * drift_speed;
	float n = value_noise(uv + vec2(t, -t * 0.6));
	n += value_noise(uv * 2.1 - vec2(t * 1.7, t)) * 0.5;
	n /= 1.5;
	// تلاشٍ عند الحواف الأربعة.
	float edge_x = smoothstep(0.0, 0.22, UV.x) * (1.0 - smoothstep(0.78, 1.0, UV.x));
	float edge_y = smoothstep(0.0, 0.18, UV.y) * (1.0 - smoothstep(0.82, 1.0, UV.y));
	float mask = edge_x * edge_y;
	ALBEDO = tint.rgb;
	ALPHA = clamp(n * density * mask * 1.8, 0.0, 0.75);
}
