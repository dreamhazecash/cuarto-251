class_name Exterior
extends Node3D
## La llegada: viento, tierra seca y la mansion como pura silueta. Solo se usa en el intro.

var casa: Casa
var ambiente: Environment
var hoja: Node3D
var luz_puerta: OmniLight3D
var _negro: StandardMaterial3D
var _rayo: DirectionalLight3D
var _vidrio: MeshInstance3D
var recibidor: Node3D
const NOCHE := Color(0.012, 0.016, 0.026)
const CIELO := Color(0.075, 0.092, 0.130)


func _ready() -> void:
	_negro = StandardMaterial3D.new()
	_negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_negro.albedo_color = NOCHE
	_negro.disable_fog = true
	_mansion()
	_porche()
	_camino()
	_hojas()
	_rayo = DirectionalLight3D.new()
	_rayo.light_color = Color(0.65, 0.76, 1.0)
	_rayo.light_energy = 0.30
	_rayo.rotation = Vector3(-0.7, 2.6, 0)
	add_child(_rayo)
	var luna := OmniLight3D.new()
	luna.light_color = Color(0.60, 0.72, 1.0)
	luna.light_energy = 1.7
	luna.omni_range = 12.0
	luna.position = Vector3(-1.9, 3.0, 3.6)
	add_child(luna)


func _malla(m: Mesh, pos: Vector3, mat: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation = giro
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _bloque(x: float, z: float, w: float, h: float, punta := 0.0) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(w, h, 3.0)
	_malla(b, Vector3(x, h * 0.5, z), _negro)
	if punta > 0.0:
		var p := PrismMesh.new()
		p.size = Vector3(w * 1.12, punta, 3.2)
		_malla(p, Vector3(x, h + punta * 0.5, z), _negro)


func _torre(x: float, z: float, r: float, h: float, punta: float) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 8
	_malla(c, Vector3(x, h * 0.5, z), _negro)
	var t := CylinderMesh.new()
	t.top_radius = 0.02
	t.bottom_radius = r * 1.25
	t.height = punta
	t.radial_segments = 8
	_malla(t, Vector3(x, h + punta * 0.5, z), _negro)


func _ventana(x: float, y: float, z: float, w: float, h: float, f: float) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.62, 0.34, 0.12) * f
	m.disable_fog = true
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	_malla(q, Vector3(x, y, z), m)
	var b := BoxMesh.new()
	b.size = Vector3(0.05, h, 0.02)
	_malla(b, Vector3(x, y, z + 0.02), _negro)
	b = BoxMesh.new()
	b.size = Vector3(w, 0.05, 0.02)
	_malla(b, Vector3(x, y + h * 0.1, z + 0.02), _negro)


func _mansion() -> void:
	# demasiados techos, demasiadas torres: una casa que nunca se termino
	# el centro va hueco: ahi esta el recibidor
	_bloque(-2.95, -3.6, 3.1, 5.2)
	_bloque(2.95, -3.6, 3.1, 5.2)
	var alto := BoxMesh.new()
	alto.size = Vector3(9.0, 1.8, 3.0)
	_malla(alto, Vector3(0, 4.3, -3.6), _negro)
	var techo := PrismMesh.new()
	techo.size = Vector3(10.1, 2.6, 3.2)
	_malla(techo, Vector3(0, 6.5, -3.6), _negro)
	_bloque(-5.5, -4.6, 5, 6.6, 2.4)
	_bloque(5.8, -4.4, 6, 5.8, 3.4)
	_bloque(-11, -5.5, 7, 4.6, 2.6)
	_bloque(12, -5.5, 8, 6.4, 2.2)
	_bloque(3.0, -5.5, 3.2, 8.4, 2.0)
	_bloque(-15.5, -6.5, 4, 6.4, 2.8)
	_bloque(17.5, -6.5, 5, 4.4, 2.8)
	_torre(-3.0, -5.2, 1.15, 9.2, 3.6)
	_torre(8.6, -5.0, 1.3, 8.0, 3.2)
	_torre(-8.8, -6.0, 0.9, 8.0, 3.0)
	_torre(14.6, -7.0, 1.0, 9.0, 3.4)
	for c: Array in [[-6.4, 9.6], [4.2, 9.0], [11.0, 9.6], [-12.6, 7.8]]:
		_bloque(c[0], -5.0, 0.55, c[1])
	_ventana(-5.6, 4.7, -3.05, 0.7, 1.2, 0.35)
	_ventana(6.6, 3.7, -2.85, 0.7, 1.2, 0.22)
	_ventana(3.0, 7.3, -3.95, 0.5, 0.9, 0.5)
	_ventana(-11.8, 3.0, -3.95, 0.7, 1.1, 0.16)
	_ventana(12.8, 4.7, -3.95, 0.7, 1.2, 0.26)
	# una puerta en el segundo piso que no lleva a nada
	_ventana(4.3, 4.3, -2.05, 0.75, 1.7, 0.10)


func _porche() -> void:
	var antes := casa._acum
	casa._acum = {}
	for i in 3:
		casa.caja("madera", Vector3(0, 0.075 + i * 0.15, 1.75 - i * 0.32), Vector3(2.6, 0.15, 0.34))
	casa.caja("piso", Vector3(0, 0.40, -0.35), Vector3(6.4, 0.10, 2.9))
	casa.caja("madera", Vector3(0, 3.35, -0.4), Vector3(6.6, 0.22, 3.0))
	for x: float in [-3.0, -1.35, 1.35, 3.0]:
		casa.caja("madera", Vector3(x, 1.85, 0.9), Vector3(0.16, 2.9, 0.16))
		casa.caja("madera", Vector3(x, 3.1, 0.9), Vector3(0.36, 0.16, 0.24))
	for x: float in [-2.2, 2.2]:
		casa.caja("madera", Vector3(x, 1.25, 0.9), Vector3(1.6, 0.07, 0.08))
		for k in 7:
			casa.caja("madera", Vector3(x - 0.66 + k * 0.22, 0.85, 0.9), Vector3(0.045, 0.8, 0.045))
	for s: float in [-1.0, 1.0]:
		casa.caja("madera", Vector3(s * 1.95, 1.9, -1.8), Vector3(2.85, 3.0, 0.16))
		casa.caja("madera", Vector3(s * 0.58, 1.55, -1.74), Vector3(0.14, 2.3, 0.2))
	casa.caja("madera", Vector3(0, 3.0, -1.8), Vector3(1.1, 0.75, 0.16))
	casa.caja("madera", Vector3(0, 2.66, -1.74), Vector3(1.4, 0.14, 0.22))
	casa._soltar(self)
	hoja = Node3D.new()
	add_child(hoja)
	hoja.position = Vector3(-0.49, 0.45, -1.84)
	casa._hoja("")
	casa._soltar(hoja)
	casa._acum = antes
	# la entrada: un recibidor a oscuras; solo una ventana al fondo
	antes = casa._acum
	casa._acum = {}
	casa.caja("piso", Vector3(0, 0.40, -5.0), Vector3(2.6, 0.10, 6.4))
	casa.caja("techo", Vector3(0, 3.3, -5.0), Vector3(2.6, 0.10, 6.4))
	for s: float in [-1.0, 1.0]:
		casa.caja("papel", Vector3(s * 1.25, 1.9, -5.0), Vector3(0.1, 3.0, 6.4))
		casa.caja("madera", Vector3(s * 1.21, 0.86, -5.0), Vector3(0.08, 0.84, 6.4))
	casa.caja("papel", Vector3(0, 1.9, -8.2), Vector3(2.6, 3.0, 0.1))
	for x: float in [-0.52, 0.0, 0.52]:
		casa.caja("madera", Vector3(x, 1.95, -8.08), Vector3(0.07, 1.7, 0.08))
	for y: float in [1.1, 1.9, 2.8]:
		casa.caja("madera", Vector3(0, y, -8.08), Vector3(1.12, 0.07, 0.08))
	recibidor = Node3D.new()
	add_child(recibidor)
	casa._soltar(recibidor)
	casa._acum = antes
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.10, 0.135, 0.19)
	m.disable_fog = true
	var q := QuadMesh.new()
	q.size = Vector2(1.04, 1.7)
	_vidrio = _malla(q, Vector3(0, 1.95, -8.12), m)
	luz_puerta = OmniLight3D.new()
	luz_puerta.light_color = Color(0.55, 0.70, 1.0)
	luz_puerta.light_energy = 0.7
	luz_puerta.omni_range = 6.5
	luz_puerta.position = Vector3(0, 2.0, -7.2)
	add_child(luz_puerta)


func _camino() -> void:
	var tierra := StandardMaterial3D.new()
	tierra.albedo_texture = load("res://arte/texturas/techo.png")
	tierra.normal_enabled = true
	tierra.normal_texture = load("res://arte/texturas/techo_n.png")
	tierra.normal_scale = 2.0
	tierra.albedo_color = Color(1.0, 0.86, 0.70)
	tierra.roughness = 0.96
	tierra.metallic_specular = 0.08
	tierra.uv1_scale = Vector3(16, 16, 1)
	var p := PlaneMesh.new()
	p.size = Vector2(60, 40)
	_malla(p, Vector3(0, 0, 8), tierra)
	var barra := BoxMesh.new()
	barra.size = Vector3(0.035, 1.25, 0.035)
	var riel := BoxMesh.new()
	riel.size = Vector3(0.04, 0.04, 9.0)
	var punta := CylinderMesh.new()
	punta.top_radius = 0.0
	punta.bottom_radius = 0.035
	punta.height = 0.14
	punta.radial_segments = 4
	for s: float in [-1.0, 1.0]:
		for y: float in [0.25, 1.05]:
			_malla(riel, Vector3(s * 1.75, y, 8.5), casa.mats["fierro"])
		for i in 24:
			if (i * 7 + int(s)) % 9 == 0:
				continue
			_malla(barra, Vector3(s * 1.75, 0.62, 4.2 + i * 0.38), casa.mats["fierro"], Vector3(0, 0, sin(i * 5.1) * 0.05))
			_malla(punta, Vector3(s * 1.75, 1.31, 4.2 + i * 0.38), casa.mats["fierro"])
	seed(251)
	_rama(Vector3(-4.6, 0, 6.5), Vector3(0.1, 1, 0).normalized(), 2.0, 0.15, 5)
	_rama(Vector3(5.0, 0, 4.0), Vector3(-0.15, 1, 0.1).normalized(), 2.3, 0.17, 5)
	_rama(Vector3(-7.5, 0, 1.5), Vector3(0.05, 1, 0).normalized(), 2.2, 0.16, 4)
	randomize()


func _rama(o: Vector3, d: Vector3, l: float, g: float, n: int) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = g
	c.top_radius = g * 0.62
	c.height = l * 1.04
	c.radial_segments = 5
	c.rings = 0
	var mi := _malla(c, o + d * l * 0.5, _negro)
	var lado := d.cross(Vector3(0.3, 0.1, 1)).normalized()
	mi.basis = Basis(lado, d, lado.cross(d))
	if n == 0:
		return
	for i in (3 if n > 3 else 2):
		var e := Vector3(randf_range(-1, 1), randf_range(-0.25, 0.7), randf_range(-0.7, 0.7))
		_rama(o + d * l, (d + e * 0.95).normalized(), l * randf_range(0.55, 0.8), g * 0.62, n - 1)


func _hojas() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.055)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = 110
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(randf_range(-6, 6), 0.04, randf_range(2.2, 12))))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/hojas.gdshader")
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-7, -1, 1), Vector3(14, 4, 13))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func empezar(e: Environment) -> void:
	ambiente = e
	e.background_color = CIELO
	e.fog_density = 0.03
	e.fog_sky_affect = 0.0  # para que se vea el relampago


func terminar() -> void:
	ambiente.background_color = Color(0.004, 0.005, 0.007)
	ambiente.fog_density = 0.085
	queue_free()


func relampago() -> void:
	for f: float in [1.0, 0.25, 0.8, 0.45, 0.2, 0.08, 0.0]:
		if not is_inside_tree():
			return
		ambiente.background_color = CIELO.lerp(Color(0.40, 0.48, 0.62), f)
		_rayo.light_energy = 0.30 + 1.3 * f
		_negro.albedo_color = NOCHE.lerp(Color(0.035, 0.045, 0.068), f)
		luz_puerta.light_energy = 0.7 + 1.6 * f
		_vidrio.material_override.albedo_color = Color(0.10, 0.135, 0.19).lerp(Color(0.5, 0.6, 0.78), f)
		await get_tree().create_timer(0.07, false).timeout


func abrir() -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(hoja, "rotation:y", deg_to_rad(84), 4.4)
