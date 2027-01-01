class_name Manitas
extends Node3D
## La mano de mama agarrando la de Luka, en el camino a la casa. De el no se ve nada mas.
## El centro de este nodo es donde se juntan las dos manos.

var mama: Mama
var jugador: Jugador
var _ella: MeshInstance3D
var _puno: MeshInstance3D
var _el: MeshInstance3D
var _manga: MeshInstance3D
var _luz: OmniLight3D
var _suelta := 0.0   # 0 agarradas, 1 cada quien la suya
var _baja := 0.0     # la de el, cuando ya la solto
var _t := 0.0
const DONDE := Vector3(-0.340, 0.790, -0.550)  # desde los pies de Luka
const GIRO := Vector3(0.243, -1.097, -0.004)  # asi el brazo de el sale derecho, desde atras, y el de ella cuelga
const MUNECA := Vector3(0.0090, 0.0547, -0.0383)
const BRAZO := Vector3(0.019, 0.999, -0.028)  # hacia donde sigue el brazo de ella
const HOMBRO := Vector3(-0.14, 0.86, 0.0)  # el de Luka
const CAPA := 8      # la lucecita de las manos no alumbra nada mas


func armar(m: Mama, j: Jugador) -> void:
	mama = m
	jugador = j
	var t: Node3D = load("res://arte/modelos/manitas.glb").instantiate()
	add_child(t)
	_ella = t.get_node("mama")
	_puno = t.get_node("puno_mama")
	_el = t.get_node("luka")
	_manga = t.get_node("manga_luka")
	_ella.material_override = _piel(Color(0.70, 0.62, 0.58), 1.0)
	_el.material_override = _piel(Color(0.72, 0.53, 0.42), 0.55)
	_puno.material_override = _tela(Color(0.050, 0.050, 0.060))
	_manga.material_override = _tela(Color(0.24, 0.17, 0.17))
	for x: MeshInstance3D in [_ella, _puno, _el, _manga]:
		x.layers = CAPA
		x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# un poco de luna, nada mas para ellas
	_luz = OmniLight3D.new()
	_luz.light_color = Color(0.62, 0.73, 1.0)
	_luz.light_energy = 0.155
	_luz.omni_range = 1.1
	_luz.light_cull_mask = CAPA
	add_child(_luz)
	mama.agarra = self
	process_priority = -1  # primero las manos; luego mama estira el brazo hasta ellas
	_process(0.0)


func _piel(c: Color, relieve: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/piel.png")
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.normal_enabled = true
	m.normal_texture = load("res://arte/texturas/piel_n.png")
	m.normal_scale = relieve
	m.roughness_texture = load("res://arte/texturas/piel_r.png")
	m.roughness = 1.0
	m.metallic_specular = 0.45
	return m


func _tela(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = mama.casa.mats["cobija"].duplicate()
	m.albedo_color = c
	m.roughness = 0.95
	m.uv1_triplanar = false
	m.uv1_scale = Vector3(4, 4, 1)
	return m


func _process(dt: float) -> void:
	_t += dt
	var f := mama._fase
	var k := clampf(mama._vel / 1.1, 0.0, 1.0)
	var p := jugador.position + Vector3(0, 0.5 * (mama.position.y - jugador.position.y), 0)
	# se mecen tantito con el paso de los dos
	global_position = p + DONDE + Vector3(sin(f) * 0.006, -absf(cos(f)) * 0.014 + sin(_t * 1.3) * 0.002, -sin(f) * 0.030) * Vector3(k, lerpf(1.0, k, 0.9), k)
	global_basis = Basis.from_euler(Vector3(sin(f) * 0.06 * k, 0, sin(f + 0.8) * 0.03 * k)) * Basis.from_euler(GIRO)
	_luz.global_position = global_position + Vector3(-0.05, 0.44, 0.26)
	# cada mano, entre agarrada y suelta
	var junto := Transform3D.IDENTITY
	if _suelta > 0.0:
		var suya := mama.global_transform * mama.cuelga
		var b := (mama.global_basis.orthonormalized() * Basis.from_euler(Vector3(0.15, -PI / 2, 0))).orthonormalized()
		var meta := global_transform.affine_inverse() * Transform3D(b, suya - b * MUNECA)
		junto = junto.interpolate_with(meta, _suelta)
	_ella.transform = junto
	# la hace tantito para atras, y luego el brazo se le cae desde el hombro
	var h := jugador.position + HOMBRO
	var b_ := Basis(Vector3.RIGHT, -1.25 * _baja)
	var baja := Transform3D(b_, h - b_ * h + Vector3(0.01, -0.01, 0.05) * minf(1.0, _suelta * 2.0))
	var cae := global_transform.affine_inverse() * baja * global_transform
	_el.transform = cae
	_manga.transform = cae
	for x: MeshInstance3D in [_ella, _el]:
		x.set_blend_shape_value(0, smoothstep(0.0, 0.55, _suelta))


## El puno va con la manga de ella, no con la mano. Lo llama ella cuando ya acomodo su brazo.
func puno() -> void:
	var g := _ella.global_basis.orthonormalized()
	var q := Basis(Quaternion((g * BRAZO).normalized(), (mama.codo() - muneca()).normalized())) * g
	_puno.global_transform = Transform3D(q, muneca() - q * MUNECA)


## Donde le queda la muneca a ella.
func muneca() -> Vector3:
	return _ella.global_transform * MUNECA


## Ella le suelta la mano. El la deja estirada un momento.
func soltar() -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_suelta", 1.0, 0.95)
	t.parallel().tween_property(_luz, "light_energy", 0.0, 1.5)
	t.parallel().tween_property(self, "_baja", 1.0, 0.9).set_delay(0.75).set_ease(Tween.EASE_IN)
	await t.finished
	mama.agarra = null
	mama.mano.visible = true
	queue_free()
