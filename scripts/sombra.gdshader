shader_type spatial;
// pura sombra, con un hilo de luz en la orilla. Lo que cuelga se mueve con el aire
render_mode unshaded, fog_disabled, shadows_disabled;
uniform vec3 orilla : source_color = vec3(0.30, 0.40, 0.58);
uniform float fuerza = 0.30;
uniform float cuelga = 99.0;  // desde esta altura para abajo se mueve
uniform float largo = 0.4;
uniform float aire = 0.0;
uniform vec3 niebla;          // color de la neblina del suelo; negro = no hay
uniform float piso = 0.0;
varying float alto;
uniform vec3 jala;            // lo que se queda atras al caminar
void vertex() {
	float k = pow(clamp((cuelga - VERTEX.y) / largo, 0.0, 1.0), 1.6) * step(cuelga, 50.0);
	float t = TIME * 1.9;
	vec3 v = vec3(sin(t + VERTEX.y * 7.0 + VERTEX.x * 9.0) + 0.5 * sin(t * 2.3 + VERTEX.z * 14.0), 0.25 * sin(t * 1.3 + VERTEX.x * 12.0), 0.8 * sin(t * 0.8 + VERTEX.y * 6.0));
	VERTEX += (v * aire + jala) * k;
	alto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - piso;
}
void fragment() {
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	ALBEDO = vec3(0.0012, 0.0013, 0.0018) + orilla * r * fuerza * (0.55 + 0.45 * n.y) + niebla * pow(1.0 - clamp((alto - 0.30) / 0.75, 0.0, 1.0), 2.4);
}
