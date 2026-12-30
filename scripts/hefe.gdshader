shader_type canvas_item;
// Pinta una letra con sus capas. El mapa dice que tan atras queda cada punto.

uniform sampler2D mapa : filter_nearest, repeat_disable;
uniform vec3 colores[5];
uniform float hondo = 58.0;  // cuanto miden las capas
uniform int quita = 0;       // cuantas capas ya se fueron
uniform int fase = 0;        // al azotar, los colores corren

void fragment() {
	vec4 s = vec4(0.0);
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	int nb = 4 - quita;
	for (int i = 0; i < 9; i++) {
		vec2 uv = UV + dx * (float(i % 3) - 1.0) / 3.0 + dy * (float(i / 3) - 1.0) / 3.0;
		float v = floor(textureLod(mapa, uv, 0.0).r * 255.0 + 0.5);
		float k = v / 254.0 * 190.0;
		if (v < 0.5) {
			s += vec4(colores[quita], 1.0);
		} else if (v < 254.5 && nb > 0 && k <= hondo) {
			int b = int(clamp(k / hondo * float(nb), 0.0, float(nb) - 0.001));
			b = quita == 0 ? (b + fase) % 4 : min(b + quita, 3);
			s += vec4(colores[b + 1], 1.0);
		}
	}
	COLOR = s.a > 0.0 ? vec4(s.rgb / s.a, s.a / 9.0) : vec4(0.0);
}
