shader_type canvas_item;
// Todo negro menos el circulo de una lampara.
uniform float fuerza = 0.0;
uniform vec2 centro = vec2(0.5);
uniform float ancho = 2.0;
void fragment() {
	vec2 q = (UV - centro) * vec2(ancho * 0.62, 1.0);
	float l = 1.0 - smoothstep(0.24, 0.92, length(q));
	COLOR = vec4(0.0, 0.0, 0.0, 1.0 - l * fuerza * 0.92);
}
