shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float fuerza = 0.0;
void fragment() {
	float d = length((UV - vec2(0.5, 0.46)) * vec2(1.25, 1.0));
	float g = exp(-d * d * 9.0);
	ALBEDO = (vec3(0.78, 0.52, 0.28) * (1.0 - d * 0.5) + vec3(0.5, 0.45, 0.36) * g) * fuerza;
}
