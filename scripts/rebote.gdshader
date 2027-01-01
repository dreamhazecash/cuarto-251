shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// La poquita luz que rebota debajo de la cama: apenas se ven las tablas.
uniform sampler2D piso : source_color, repeat_enable, filter_linear_mipmap;
uniform float fuerza = 0.0;
varying vec3 lugar;
void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 o = min(UV, 1.0 - UV);
	float d = smoothstep(0.0, 0.22, o.x) * smoothstep(0.0, 0.22, o.y);
	ALBEDO = texture(piso, lugar.xz / 1.6).rgb * vec3(1.0, 0.86, 0.66) * d * fuerza;
}
