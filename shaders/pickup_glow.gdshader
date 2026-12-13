shader_type spatial;
// توهج العناصر القابلة للالتقاط (نوى/أدوات): إضافة لونية نبضية بلا إضاءة.
render_mode blend_add, depth_draw_never, cull_back, unshaded, fog_disabled;

uniform vec4 glow_color : source_color = vec4(0.98, 0.72, 0.25, 1.0);
uniform float energy : hint_range(0.0, 6.0) = 2.2;
uniform float pulse_speed : hint_range(0.0, 8.0) = 2.4;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.35;
uniform float fresnel_power : hint_range(0.5, 6.0) = 2.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, fresnel_power);
	float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amount;
	ALBEDO = glow_color.rgb * energy * pulse;
	ALPHA = clamp(0.35 + rim * 0.9 + 0.25 * pulse, 0.0, 1.0);
}
