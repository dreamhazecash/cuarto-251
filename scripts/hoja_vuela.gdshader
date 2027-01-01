shader_type spatial;
// hoja seca, de cerca: con su nervio y mas clara cuando le pega la luna
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 tono : source_color = vec3(0.24, 0.15, 0.08);
void fragment() {
	vec2 u = vec2(UV.x - 0.5, UV.y);
	float nervio = smoothstep(0.035, 0.0, abs(u.x)) + 0.5 * smoothstep(0.05, 0.0, abs(fract(u.y * 6.0 - abs(u.x) * 3.2) - 0.5) * 0.55);
	float l = 0.30 + 0.70 * pow(abs(dot(NORMAL, normalize((VIEW_MATRIX * vec4(-0.3, 0.9, 0.25, 0.0)).xyz))), 1.4);
	ALBEDO = tono * l * (1.0 - 0.35 * min(1.0, nervio));
}
