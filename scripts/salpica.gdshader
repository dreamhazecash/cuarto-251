shader_type spatial;
// gotitas que brincan donde pega el agua
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 donde;
uniform vec2 regado = vec2(0.10, 0.16);
uniform float brinca = 0.9;
uniform float luz = 1.0;
uniform vec3 tono : source_color = vec3(0.30, 0.33, 0.36);
varying float a;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float dura = 0.20 + 0.14 * fract(o.z * 9.3);
	float k = TIME / dura + o.z * 7.0;
	float t = fract(k) * dura;
	float q = floor(k);
	vec2 r = vec2(fract(sin(q * 12.9 + o.x * 78.2) * 43758.5), fract(sin(q * 39.3 + o.y * 11.1) * 24634.6)) * 2.0 - 1.0;
	vec3 v = vec3(r.x * 0.55, brinca * (0.5 + 0.5 * fract(r.x * 5.0 + r.y * 3.0)), r.y * 0.55);
	vec3 p = donde + vec3(r.x * regado.x, 0.0, r.y * regado.y) + v * t + vec3(0.0, -4.9 * t * t, 0.0);
	a = 1.0 - t / dura;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0) + vec4(VERTEX.xy, 0.0, 0.0));
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = tono * luz * a * max(0.0, 1.0 - d * d);
}
