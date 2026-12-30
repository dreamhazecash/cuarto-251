shader_type canvas_item;
// Orillas oscuras, grano de pelicula y fundido a negro.
uniform float negro : hint_range(0, 1) = 1.0;
uniform float orilla : hint_range(0, 2) = 0.8;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 q = UV - 0.5;
	float v = smoothstep(0.30, 0.86, length(q * vec2(1.12, 1.0))) * orilla;
	float g = azar(floor(FRAGCOORD.xy / 2.0) + floor(mod(TIME, 10.0) * 18.0) * 7.13);
	float a = clamp(max(v, negro), 0.0, 1.0);
	float grano = (g - 0.5) * 0.075 * (1.0 - a);
	COLOR = vec4(vec3(max(grano, 0.0) * 6.0), max(a, abs(grano)));
	COLOR.rgb *= 1.0 - a;
}
