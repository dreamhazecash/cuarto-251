shader_type spatial;
// algo enorme y sin forma. Nunca se le ve donde empieza ni donde acaba
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, blend_mix;
uniform float fuerza = 1.0;
uniform float rumbo = 1.0;   // hacia donde va, en z
varying vec2 q;
void vertex() {
	vec3 p = VERTEX;
	float k = clamp(p.y / 3.6 + 0.5, 0.0, 1.0);
	q = vec2(p.z, p.y);
	p.z += rumbo * (0.20 * k * k - 0.06 * (1.0 - k));   // encorvado hacia adelante; lo de abajo se queda atras
	p.y *= 1.0 + 0.012 * sin(TIME * 0.9);   // apenas respira
	VERTEX = p;
}
void fragment() {
	// los costados disparejos y borrosos: sin punta, sin bolas, sin picos
	float n = 0.050 * sin(q.y * 2.6 + sign(q.x) * 1.4 + TIME * 0.25) + 0.026 * sin(q.y * 6.1 - TIME * 0.4 + 2.0);
	float a = 1.0 - smoothstep(0.30, 0.47, abs(q.x) + n);
	ALBEDO = vec3(0.0);
	ALPHA = fuerza * a;
}
