shader_type spatial;
// hojas secas que se lleva el viento, casi al ras del suelo
render_mode unshaded, cull_disabled, shadows_disabled;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float q = fract(o.z * 7.31);
	float t = TIME * (1.1 + q * 1.3) + 0.5 * sin(TIME * 0.7 + q * 6.0);
	float g = t * (2.0 + 3.0 * q);
	VERTEX.yz = mat2(vec2(cos(g), sin(g)), vec2(-sin(g), cos(g))) * VERTEX.yz;
	float x0 = o.x - 54.0;
	VERTEX.x += mod(x0 + t, 12.0) - x0;
	VERTEX.y += 0.10 * abs(sin(t * 2.3 + q * 9.0)) + 0.5 * q * q * abs(sin(t * 0.8));
}
void fragment() {
	vec2 u = (UV - 0.5) * vec2(1.0, 2.0);
	if (length(u) > 0.5) discard;
	ALBEDO = vec3(0.042, 0.036, 0.030);
}
