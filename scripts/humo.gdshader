shader_type spatial;
// sombra sin orilla clara: se deshace hacia el piso
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_always, blend_mix;
uniform float fuerza = 1.0;
uniform float piso = 0.05;  // desde que altura se empieza a ver
varying float alto;
void vertex() { alto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	float d = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = vec3(0.002, 0.002, 0.003);
	ALPHA = fuerza * smoothstep(0.02, 0.62, d) * smoothstep(piso, piso + 0.90, alto);
}
