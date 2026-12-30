shader_type spatial;
// algo sin forma: nunca se queda quieto y no se alcanza a saber que es
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_always, blend_mix;
uniform float fuerza = 1.0;
void vertex() {
	vec3 p = VERTEX;
	float t = TIME;
	float k = clamp(p.y * 0.5 + 0.5, 0.0, 1.0);
	float n = 0.30 * sin(p.y * 2.7 + t * 0.9 + p.z * 1.9) + 0.20 * sin(p.z * 4.3 - t * 1.3 + p.x * 2.1) + 0.13 * sin(p.x * 6.1 + p.y * 5.3 + t * 2.1);
	p *= 1.0 + n * (0.45 + 0.55 * k);
	p.xz *= mix(1.45, 0.62 + 0.20 * sin(t * 0.6), k);   // un monton que se escurre por el piso
	p.z += (0.55 * sin(t * 0.52) + 0.18 * sin(t * 1.7)) * k * k;
	p.y *= 1.0 + 0.22 * sin(t * 0.43 + 1.0);
	VERTEX = p;
}
void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = fuerza * smoothstep(0.0, 0.50, clamp(dot(NORMAL, VIEW), 0.0, 1.0));
}
