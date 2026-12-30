class_name Mama
extends Node3D
## La mama de Luka. Solo se ve su sombra. Camina hacia -Z.

var material: ShaderMaterial
var mano: Node3D           # su mano derecha, la que agarra Luka
var agarre: Node3D         # donde esta la mano de Luka
var suelta := 0.0          # 0 = agarrada, 1 = la mano cuelga
var _cuerpo: Node3D
var _brazo: Node3D
var _manga_a: MeshInstance3D
var _manga_b: MeshInstance3D
var _piernas: Array[Node3D] = []
var _fase := 0.0
var _vel := 0.0
var _antes := Vector3.ZERO
const HOMBRO := Vector3(0.172, 1.305, 0.005)
const MUNECA := Vector3(-0.011, -0.045, -0.140)


func armar(casa: Casa) -> void:
	material = ShaderMaterial.new()
	material.shader = load("res://scripts/sombra.gdshader")
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	casa.modelo(_cuerpo, "mama_cuerpo", material)
	_brazo = Node3D.new()
	_brazo.position = Vector3(-0.172, 1.305, 0.005)
	_cuerpo.add_child(_brazo)
	casa.modelo(_brazo, "mama_brazo", material)
	for s: float in [-1.0, 1.0]:
		var n := Node3D.new()
		n.position = Vector3(s * 0.075, 0.888, 0.01)
		add_child(n)
		casa.modelo(n, "mama_pierna", material)
		_piernas.append(n)
	mano = Node3D.new()
	add_child(mano)
	var piel := StandardMaterial3D.new()
	piel.albedo_color = Color(0.34, 0.24, 0.19)
	piel.vertex_color_use_as_albedo = true
	piel.roughness = 0.7
	piel.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	casa.modelo(mano, "mama_mano", piel).layers = 2
	_manga_a = _tubo(0.047, 0.043)
	_manga_b = _tubo(0.043, 0.036)
	_antes = global_position


func _tubo(a: float, b: float) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = b
	c.bottom_radius = a
	c.height = 1.0
	c.radial_segments = 14
	var m := MeshInstance3D.new()
	m.mesh = c
	m.material_override = material
	add_child(m)
	return m


func _une(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var y := b - a
	var x := y.cross(Vector3(0.1, 0.2, 1.0)).normalized()
	m.transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) * 0.5)


func _process(dt: float) -> void:
	var v := (global_position - _antes)
	_antes = global_position
	v.y = 0.0
	_vel = lerpf(_vel, minf(v.length() / maxf(dt, 0.001), 1.6), minf(1.0, dt * 8.0))
	_fase += _vel * dt * 4.6
	var k := clampf(_vel / 1.1, 0.0, 1.0)
	for i in 2:
		_piernas[i].rotation.x = sin(_fase + PI * i) * 0.40 * k
	_cuerpo.position = Vector3(sin(_fase) * 0.012 * k, absf(cos(_fase)) * 0.022 * k - 0.012 * k, 0)
	_cuerpo.rotation = Vector3(-0.03 * k, sin(_fase) * 0.05 * k, sin(_fase) * 0.018 * k)
	_brazo.rotation.x = sin(_fase) * 0.42 * k
	# la mano: agarrada de Luka, o colgando a su lado
	var cuelga := Transform3D(Basis.from_euler(Vector3(PI / 2 + 0.12 - sin(_fase) * 0.35 * k, 0, 0)), Vector3(0.215, 0.60, -0.02 - sin(_fase) * 0.20 * k))
	var t := cuelga
	if agarre and suelta < 1.0:
		t = (global_transform.affine_inverse() * agarre.global_transform).orthonormalized().interpolate_with(cuelga, suelta)
	mano.transform = t
	var h := _cuerpo.transform * HOMBRO
	var m := t * MUNECA
	var codo := (h + m) * 0.5
	var falta := sqrt(maxf(0.0, 0.27 * 0.27 - pow(h.distance_to(m) * 0.5, 2.0)))
	codo += Vector3(0.35, -0.55, 0.75).normalized() * falta
	_une(_manga_a, h, codo)
	_une(_manga_b, codo, m)


## Gira para ver hacia un punto.
func ver(p: Vector3, s := 0.8) -> void:
	var d := p - global_position
	var a := atan2(-d.x, -d.z)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, a), s)


func ir(p: Vector3, s: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "global_position", p, s)
	await t.finished
