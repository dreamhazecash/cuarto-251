shader_type spatial;
// La tele vieja: cuadros de una cinta gris, con estatica encima.
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D cinta : source_color, filter_linear;
uniform float cuadro = 0.0;     // en que cuadro de la cinta va
uniform vec2 rejilla = vec2(8.0, 4.0);
uniform float prende : hint_range(0, 1) = 1.0;
uniform sampler2D senal : filter_linear;
uniform float marca : hint_range(0, 1) = 0.0;  // cuanto se ve la senal
uniform float nieve : hint_range(0, 1) = 0.3;  // 1: pura estatica
float az(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	c *= 1.0 + 0.055 * dot(c, c);
	vec2 u = c * 0.5 + 0.5;
	float t = floor(TIME * 24.0);
	float raya = floor(u.y * 120.0);
	float salto = smoothstep(0.93, 1.0, az(vec2(floor(u.y * 9.0), t))) * (0.05 + 0.25 * nieve);
	vec2 v = vec2(u.x + salto + (az(vec2(raya, t)) - 0.5) * 0.012, u.y);
	float n = floor(cuadro);
	vec2 o = vec2(mod(n, rejilla.x), floor(n / rejilla.x));
	float g = texture(cinta, (o + clamp(v, vec2(0.01), vec2(0.99))) / rejilla).r;
	vec2 s = (v - 0.5) * vec2(1.26, 1.05) + 0.5;
	g = mix(g, texture(senal, clamp(s, 0.0, 1.0)).a * 1.15 + 0.03, marca);
	float e = az(floor(u * vec2(150.0, 120.0)) + t * 1.7);
	float banda = smoothstep(0.10, 0.0, abs(fract(u.y + TIME * 0.11) - 0.5)) * 0.10;
	float k = mix(g, e * 0.62, nieve) + (e - 0.5) * 0.14 + banda;
	k *= 0.80 + 0.20 * sin(u.y * 62.0 * 6.2832);
	k *= smoothstep(1.06, 0.72, max(abs(c.x), abs(c.y)));
	k *= step(max(abs(c.x), abs(c.y)), 1.02);
	ALBEDO = vec3(0.80, 0.94, 1.0) * max(k, 0.0) * prende * 0.95;
}
