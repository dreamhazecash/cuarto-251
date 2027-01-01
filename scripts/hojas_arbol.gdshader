shader_type spatial;
// las pocas hojas que le quedan a los arboles: pura silueta, temblando con el viento
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 tono : source_color = vec3(0.01, 0.014, 0.022);
void vertex() {
	float q = fract(VERTEX.x * 3.7 + VERTEX.y * 5.3 + VERTEX.z * 4.1);
	vec3 o = MODEL_MATRIX[3].xyz;
	float t = TIME * (2.2 + q * 2.6) + q * 40.0 + o.x;
	float racha = 0.55 + 0.45 * sin(TIME * 0.8 + o.x * 0.35);
	// la punta se mueve, el rabito no
	VERTEX += vec3(sin(t), 0.5 * sin(t * 1.7), cos(t * 1.3)) * 0.030 * racha * UV.y;
}
void fragment() {
	ALBEDO = tono;
}
