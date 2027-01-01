shader_type spatial;
// Bancos de neblina que se arrastran. Se quitan solos cuando ya los traes en la cara.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D nubes : repeat_enable, filter_linear_mipmap;
uniform vec3 tono : source_color = vec3(0.3);
uniform float fuerza = 0.5;
uniform bool piso = false;
uniform float corre = 0.02;

varying vec3 lugar;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = piso ? lugar.xz : vec2(lugar.x, lugar.y * 1.9 + lugar.z * 3.7);
	float a = texture(nubes, p / 13.0 + vec2(TIME * corre, TIME * 0.004)).r;
	float b = texture(nubes, p / 5.7 - vec2(TIME * corre * 0.7, 0.31)).r;
	float n = smoothstep(0.30, 0.78, a * 0.62 + b * 0.38);
	float lejos = -VERTEX.z;
	float al = n * fuerza * smoothstep(0.7, 3.2, lejos);
	if (piso) {
		vec2 o = min(UV, 1.0 - UV);
		al *= smoothstep(0.0, 0.12, min(o.x, o.y));
	} else {
		al *= smoothstep(0.0, 0.9, lugar.y) * smoothstep(5.2, 1.2, lugar.y) * smoothstep(0.0, 0.10, min(UV.x, 1.0 - UV.x));
	}
	ALBEDO = tono;
	ALPHA = al;
}
