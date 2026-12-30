shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled, cull_disabled, fog_disabled;
// Luz de relampago que se mete por debajo de la puerta. A veces la tapan dos pies.
uniform float fuerza = 0.0;
uniform float pies = 0.0;
void fragment() {
	float d = 1.0 - UV.y;
	float l = pow(d, 2.2) * smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	float ab = 0.055 + UV.y * 0.03;
	float p = min(smoothstep(ab - 0.02, ab, abs(UV.x - 0.41)), smoothstep(ab - 0.02, ab, abs(UV.x - 0.60)));
	ALBEDO = vec3(0.42, 0.55, 0.85) * l * fuerza * mix(1.0, p, pies);
}
