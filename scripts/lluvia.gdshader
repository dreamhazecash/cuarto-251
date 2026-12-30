shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float alto = 7.0;
uniform float base = 0.0;
uniform float rapidez = 8.5;
uniform vec3 tono : source_color = vec3(0.42, 0.46, 0.52);
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float y = base + mod(o.y - base - TIME * rapidez * (1.0 + fract(o.x * 7.3) * 0.24), alto);
	VERTEX.y += y - o.y;
}
void fragment() {
	ALBEDO = tono * (1.0 - abs(UV.y - 0.5) * 2.0);
}
