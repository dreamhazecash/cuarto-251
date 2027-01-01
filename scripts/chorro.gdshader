shader_type spatial;
// agua que sale de una boquilla y cae. Cada gota trae en su lugar: x,y = de que agujerito sale; z = cuando
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 boca;             // el centro de la boquilla
uniform vec3 rumbo = vec3(0.0, -1.0, 0.0);
uniform float ancho = 0.045;
uniform float abre = 0.5;
uniform float fuerza = 2.6;    // metros por segundo al salir
uniform float suelo = 0.10;
uniform float grueso = 0.0035;
uniform float largo = 0.030;   // segundos que deja de rastro
uniform float luz = 1.0;
uniform vec3 tono : source_color = vec3(0.34, 0.37, 0.40);
varying float brilla;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;  // la casa esta en el cero
	vec3 a = normalize(cross(rumbo, vec3(1.0, 0.0, 0.0)));
	vec3 b = cross(rumbo, a);
	vec3 p = boca + (a * o.x + b * o.y) * ancho;
	vec3 v = rumbo * fuerza + (a * o.x + b * o.y) * abre + vec3(fract(o.z * 37.1) - 0.5, 0.0, fract(o.z * 71.7) - 0.5) * 0.14;
	float cae = (v.y + sqrt(v.y * v.y + 19.6 * max(0.01, p.y - suelo))) / 9.8;
	float t = fract(TIME / cae + o.z) * cae;
	vec3 q = p + v * t + vec3(0.0, -4.9 * t * t, 0.0);
	vec3 w = v + vec3(0.0, -9.8 * t, 0.0);
	vec3 lado = normalize(cross(w, CAMERA_POSITION_WORLD - q)) * grueso;
	float atras = max(-t, -largo);
	vec3 x = q + lado * VERTEX.x * 2.0 + w * (VERTEX.y + 0.5) * atras;
	x.y = max(x.y, suelo);
	brilla = 0.55 + 0.45 * fract(o.z * 13.7);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(x, 1.0);
}
void fragment() {
	ALBEDO = tono * brilla * luz * (1.0 - pow(abs(UV.x - 0.5) * 2.0, 2.0)) * smoothstep(0.0, 0.25, 1.0 - UV.y);
}
