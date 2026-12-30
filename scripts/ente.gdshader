shader_type spatial;
// una mancha encorvada que va dejando su rastro. Sin cara, sin brazos, sin piernas
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, blend_mix;
void fragment() {
	float y = 1.0 - UV.y;           // 0 piso, 1 arriba
	float x = UV.x;                 // va hacia la derecha
	float c = 0.62 + 0.17 * y * y;  // arriba se va hacia adelante
	float w = 0.150 * smoothstep(1.02, 0.74, y) * (0.72 + 0.28 * smoothstep(0.0, 0.45, y));
	w *= 1.0 + 0.14 * sin(y * 13.0 + 1.0) + 0.09 * sin(y * 29.0);
	float cuerpo = 1.0 - smoothstep(w * 0.55, w * 1.30 + 0.015, abs(x - c));
	// lo que deja atras, en hilachos
	float h = 0.55 + 0.25 * sin(y * 41.0 + 2.0) + 0.20 * sin(y * 17.0);
	float cola = smoothstep(c - 0.60 * h, c, x) * (1.0 - step(c, x)) * smoothstep(1.0, 0.80, y);
	float a = max(cuerpo, cola * 0.85 * h) * smoothstep(0.0, 0.16, y);
	ALBEDO = vec3(0.0);
	ALPHA = clamp(a, 0.0, 1.0) * 0.97;
}
