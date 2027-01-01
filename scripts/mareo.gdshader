shader_type canvas_item;
// Lo que ve Luka cuando se marea: doble, borroso y con los parpados pesados.
uniform sampler2D pantalla : hint_screen_texture, repeat_disable, filter_linear;
uniform float mareo : hint_range(0, 1) = 0.0;
uniform float parpado : hint_range(0, 1) = 0.0;
void fragment() {
	vec2 doble = vec2(0.011 + 0.010 * sin(TIME * 1.3), 0.005 * cos(TIME * 0.9)) * mareo;
	float r = 0.0060 * mareo;
	vec3 c = vec3(0.0);
	for (int i = 0; i < 5; i++) {
		float a = 1.2566 * float(i) + 0.4;
		vec2 q = vec2(cos(a), sin(a) * 2.0) * r;
		c += texture(pantalla, SCREEN_UV + doble + q).rgb;
		c += texture(pantalla, SCREEN_UV - doble - q * 0.6).rgb;
	}
	c *= 0.1;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))), 0.45 * mareo);
	// la vista se le cierra por las orillas
	vec2 p = UV - 0.5;
	c *= 1.0 - mareo * 0.85 * smoothstep(0.62 - 0.30 * mareo, 0.72, length(p * vec2(1.15, 1.0)));
	// los parpados bajan y suben
	float x = p.x * 2.0;
	float abre = mix(0.80, -0.08, parpado) - 0.16 * x * x;
	c *= 1.0 - smoothstep(abre - 0.07, abre + 0.02, abs(p.y + 0.03)) * step(0.001, parpado);
	COLOR = vec4(c, 1.0);
}
