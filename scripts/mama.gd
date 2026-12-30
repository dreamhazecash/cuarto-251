class_name Mama
extends Node3D
## La mama de Luka. Solo se ve su sombra. Camina hacia -Z.

signal pisa  # cada vez que un pie llega al suelo
var material: ShaderMaterial
var mano: Node3D           # su mano derecha
var _cuerpo: Node3D
var _brazo: Node3D
var _manga_a: MeshInstance3D
var _manga_b: MeshInstance3D
var _piernas: Array[Node3D] = []
var _fase := 0.0
var _vel := 0.0
var _antes := Vector3.ZERO
var _camina: Tween
var _sube := 0.0  # la mano, para tocar la puerta
var _pega := 0.0
var _donde := Vector3(0.17, 1.40, -0.30)  # hasta donde levanta la mano
var _gira := -PI / 2 + 0.30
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
	casa.modelo(mano, "mama_mano", material)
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
	_vel = lerpf(_vel, minf(v.length() / maxf(dt, 0.001), 2.1), minf(1.0, dt * 8.0))
	var pie := floori((_fase - PI / 2) / PI)
	_fase += _vel * dt * 4.6
	if floori((_fase - PI / 2) / PI) != pie and _vel > 0.35:
		pisa.emit()
	var k := clampf(_vel / 1.1, 0.0, 1.0)
	for i in 2:
		_piernas[i].rotation.x = sin(_fase + PI * i) * 0.40 * k
	_cuerpo.position = Vector3(sin(_fase) * 0.012 * k, absf(cos(_fase)) * 0.022 * k - 0.012 * k, 0)
	_cuerpo.rotation = Vector3(-0.03 * k, sin(_fase) * 0.05 * k, sin(_fase) * 0.018 * k)
	_brazo.rotation.x = sin(_fase) * 0.42 * k
	# la mano cuelga a su lado
	var t := Transform3D(Basis.from_euler(Vector3(PI / 2 + 0.12 - sin(_fase) * 0.35 * k, 0, 0)), Vector3(0.215, 0.60, -0.02 - sin(_fase) * 0.20 * k))
	if _sube > 0.0:
		t.origin = t.origin.lerp(_donde + Vector3(0, 0, -0.07 * _pega), _sube)
		t.basis = Basis.from_euler(Vector3(lerpf(PI / 2 + 0.12, _gira, _sube), 0, 0))
	mano.transform = t
	var h := _cuerpo.transform * HOMBRO
	var m := t * MUNECA
	var codo := (h + m) * 0.5
	var falta := sqrt(maxf(0.0, 0.27 * 0.27 - pow(h.distance_to(m) * 0.5, 2.0)))
	codo += Vector3(0.35, -0.55, 0.75).normalized() * falta
	_une(_manga_a, h, codo)
	_une(_manga_b, codo, m)


## Levanta la mano y toca.
func tocar_puerta() -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_sube", 1.0, 0.42)
	for i in 5:
		t.tween_property(self, "_pega", 1.0, 0.065)
		t.tween_property(self, "_pega", 0.0, 0.165)
	t.tween_interval(0.5)
	t.tween_property(self, "_sube", 0.0, 0.8)


## Agarra la manija y empuja. No toca.
func agarrar_manija() -> void:
	_donde = Vector3(0.17, 1.05, -0.36)
	_gira = 0.12
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_sube", 1.0, 0.65)
	t.tween_interval(0.75)
	t.tween_property(self, "_donde", Vector3(0.15, 1.02, -0.50), 0.8)
	t.tween_property(self, "_sube", 0.0, 1.0)


## Gira para ver hacia un punto.
func ver(p: Vector3, s := 0.8) -> void:
	var d := p - global_position
	var a := atan2(-d.x, -d.z)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, a), s)


func ir(p: Vector3, s: float) -> void:
	quieta()
	_camina = create_tween().set_trans(Tween.TRANS_SINE)
	_camina.tween_property(self, "global_position", p, s)
	await _camina.finished


## Deja de caminar. Hace falta antes de ponerla en otro lado.
func quieta() -> void:
	if _camina:
		_camina.kill()
