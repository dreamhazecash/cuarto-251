shader_type spatial;
// El brillito de un fierro cuando le pasa la luz. Siempre da la cara.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
uniform float fuerza : hint_range(0, 1) = 0.0;
uniform float tam = 1.0;   // de lejos crece tantito, para que se alcance a ver
void vertex() {
	VERTEX *= tam;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX[3].z += 0.03;   // tantito hacia el, para que el mismo objeto no lo tape
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float a = 0.30;
	c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c;
	float r = length(c);
	float punto = exp(-r * r * 90.0);
	float halo = exp(-r * r * 9.0) * 0.16;
	float picos = exp(-abs(c.y) * 46.0) * exp(-abs(c.x) * 4.2) + exp(-abs(c.x) * 46.0) * exp(-abs(c.y) * 6.5) * 0.7;
	float k = (punto * 1.3 + halo + picos * 0.9 * fuerza) * fuerza * smoothstep(1.0, 0.6, r);
	ALBEDO = vec3(1.0, 0.90, 0.68) * k;
}
