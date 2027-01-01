shader_type spatial;
// agua corriendo en el fondo: se mueve y le brincan reflejos
render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform vec3 pega;            // donde cae el chorro, en el mismo plano
uniform vec2 medida;
void fragment() {
	vec2 p = (UV - 0.5) * medida;
	vec2 d = p - pega.xz;
	float r = length(d);
	float o = sin(r * 190.0 - TIME * 26.0) * exp(-r * 7.0) + 0.45 * sin(p.x * 60.0 + TIME * 9.0) * sin(p.y * 47.0 - TIME * 7.0);
	vec2 g = (d / (r + 0.01)) * cos(r * 190.0 - TIME * 26.0) * exp(-r * 7.0) + 0.45 * vec2(cos(p.x * 60.0 + TIME * 9.0), cos(p.y * 47.0 - TIME * 7.0));
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(g.x, 0.0, g.y, 0.0)).xyz * 0.16);
	ALBEDO = vec3(0.16, 0.15, 0.13) + 0.05 * o;
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
	vec2 e = abs(UV - 0.5) * 2.0;
	ALPHA = 0.34 * (1.0 - smoothstep(0.72, 1.0, length(pow(e, vec2(3.0)))));
}
