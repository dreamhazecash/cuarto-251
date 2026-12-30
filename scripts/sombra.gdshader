shader_type spatial;
// pura sombra, con un hilo de luz en la orilla
render_mode unshaded, fog_disabled, shadows_disabled;
uniform vec3 orilla : source_color = vec3(0.30, 0.40, 0.58);
uniform float fuerza = 0.30;
void fragment() {
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	ALBEDO = vec3(0.0012, 0.0013, 0.0018) + orilla * r * fuerza * (0.55 + 0.45 * n.y);
}
