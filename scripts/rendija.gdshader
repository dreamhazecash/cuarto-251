shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled, cull_disabled, fog_disabled;
// Luz de relampago que se mete por debajo de la puerta.
uniform float fuerza = 0.0;
void fragment() {
	float d = 1.0 - UV.y;
	float l = pow(d, 2.2) * smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	ALBEDO = vec3(0.42, 0.55, 0.85) * l * fuerza;
}
