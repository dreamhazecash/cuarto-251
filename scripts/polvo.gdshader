shader_type spatial;
// Anos de polvo encima de las paredes. Lo unico limpio es donde estuvo el reloj.
render_mode blend_mix, depth_draw_never, cull_back, specular_disabled;

uniform sampler2D nubes : repeat_enable, filter_linear_mipmap;
uniform float reloj_z = -4.35;

varying vec3 lugar;
varying vec3 cara;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

float caja(vec2 p, vec2 c, vec2 t) {
	vec2 q = abs(p - c) - t;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
}

void fragment() {
	bool plano = cara.y > 0.5;
	float x = abs(cara.x) > 0.5 ? lugar.z : lugar.x;
	vec2 uv = plano ? lugar.xz : vec2(x, -lugar.y);
	vec3 n = texture(nubes, uv / 2.3).rgb;
	vec3 f = texture(nubes, uv / 0.61 + 0.37).rgb;
	float a = plano ? 0.93 : 0.60 + 0.34 * (n.r - 0.5) + 0.16 * (f.g - 0.5);
	if (!plano) {
		a += 0.16 * smoothstep(0.55, 0.0, lugar.y);                      // abajo se junta mas
		a -= 0.55 * smoothstep(0.62, 0.86, n.b) * smoothstep(0.3, 1.2, lugar.y); // por donde escurrio
	}
	vec3 c = vec3(0.40, 0.375, 0.335) * (0.90 + 0.22 * (f.g - 0.5) + 0.20 * (n.r - 0.5));
	if (cara.x > 0.5 || (plano && lugar.x < -5.6)) {
		// la forma del reloj: base, cuerpo y cabeza redonda
		vec2 p = vec2(lugar.z - reloj_z, lugar.y);
		float d = min(caja(p, vec2(0.0, 0.29), vec2(0.285, 0.31)), caja(p, vec2(0.0, 1.10), vec2(0.225, 0.70)));
		d = min(d, caja(p, vec2(0.0, 1.94), vec2(0.285, 0.21)));
		d = min(d, max(length(p - vec2(0.0, 2.08)) - 0.295, 2.08 - p.y));
		d += 0.018 * (f.r - 0.5);
		a = min(a + 0.14 * smoothstep(0.12, 0.0, d), 0.96);              // el polvo se junto en la orilla
		a *= smoothstep(-0.012, 0.022, d);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
	ALPHA = clamp(a, 0.0, 0.96);
}
