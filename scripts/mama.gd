class_name Mama
extends Node3D
## La mama de Luka. Solo se ve su sombra. Camina hacia -Z.

signal pisa  # cada vez que un pie llega al suelo
var material: ShaderMaterial
var mano: Node3D           # su mano derecha
var agarra: Manitas        # mientras trae a Luka de la mano
var cuelga := Vector3.ZERO  # donde le queda la muneca si no trae a nadie
var casa: Casa
var _cuerpo: Node3D
var _mano2: Node3D
var _mats: Array[ShaderMaterial] = []
var _mangas: Array[MeshInstance3D] = []
var _codos: Array[MeshInstance3D] = []
var _piernas: Array[Node3D] = []
var _rodillas: Array[Node3D] = []
var _fase := 0.0
var _vel := 0.0
var _antes := Vector3.ZERO
var _jala := Vector3.ZERO
var _camina: Tween
var _sube := 0.0  # la mano, para tocar la puerta
var _pega := 0.0
var _donde := Vector3(0.17, 1.40, -0.30)  # hasta donde levanta la mano
var _gira := -PI / 2 + 0.30
const ALTO := 1.60
const HOMBRO := Vector3(0.143, 1.320, 0.005)
const MUNECA := Vector3(-0.011, -0.045, -0.140)
const MUSLO := 0.43
const PANTORRILLA := 0.466


## La orilla y la fuerza cambian en todas sus partes a la vez.
func pinta(que: String, v: Variant) -> void:
	for m in _mats:
		m.set_shader_parameter(que, v)


func _sombra(cuelga := 99.0, largo := 0.4, aire := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/sombra.gdshader")
	m.set_shader_parameter("cuelga", cuelga)
	m.set_shader_parameter("largo", largo)
	m.set_shader_parameter("aire", aire)
	_mats.append(m)
	return m


func armar(c: Casa) -> void:
	casa = c
	scale = Vector3.ONE * ALTO / 1.685  # 1.60 con todo y pelo
	material = _sombra()
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	casa.modelo(_cuerpo, "mama_cuerpo", _sombra(1.0, 0.6, 0.010))
	casa.modelo(_cuerpo, "mama_pelo", _sombra(1.56, 0.40, 0.020))
	for s: float in [-1.0, 1.0]:
		var n := Node3D.new()
		n.position = Vector3(s * 0.060, 0.89, 0.01)
		add_child(n)
		casa.modelo(n, "mama_muslo", material)
		_piernas.append(n)
		var r := Node3D.new()
		r.position.y = -MUSLO
		n.add_child(r)
		casa.modelo(r, "mama_bota", material)
		_rodillas.append(r)
	mano = Node3D.new()
	add_child(mano)
	casa.modelo(mano, "mama_mano", material)
	_mano2 = Node3D.new()
	add_child(_mano2)
	casa.modelo(_mano2, "mama_mano", material).scale.x = -1.0
	for i in 2:
		_mangas.append(_tubo(0.0385, 0.038))
		_mangas.append(_tubo(0.038, 0.041))
		_codos.append(_bola(0.038))
		_codos.append(_bola(0.0385))
	_antes = global_position


func _tubo(a: float, b: float) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = b
	c.bottom_radius = a
	c.height = 1.0
	c.radial_segments = 16
	var m := MeshInstance3D.new()
	m.mesh = c
	m.material_override = material
	add_child(m)
	return m


func _bola(r: float) -> MeshInstance3D:
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2.0
	b.radial_segments = 16
	b.rings = 8
	var m := MeshInstance3D.new()
	m.mesh = b
	m.material_override = material
	add_child(m)
	return m


func _une(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var y := b - a
	var x := y.cross(Vector3(0.1, 0.2, 1.0)).normalized()
	m.transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) * 0.5)


func _brazo(i: int, h: Vector3, m: Vector3, lado: float, abre := 0.12) -> void:
	var codo := (h + m) * 0.5
	var falta := sqrt(maxf(0.0, 0.262 * 0.262 - pow(h.distance_to(m) * 0.5, 2.0)))
	codo += Vector3(abre * lado, -0.55, 0.75).normalized() * falta
	_une(_mangas[i * 2], h, codo)
	_une(_mangas[i * 2 + 1], codo, m)
	_codos[i * 2].position = codo
	_codos[i * 2 + 1].position = h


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
	# el muslo va y viene; la rodilla se dobla solo cuando el pie va en el aire
	var bajo := 0.0
	for i in 2:
		var f := _fase + PI * i
		var vuelo := fposmod(f + PI / 2, TAU) / PI
		var dobla := 0.06 + (0.95 * pow(sin(PI * pow(vuelo, 0.72)), 1.5) if vuelo < 1.0 else 0.10 * sin(PI * (vuelo - 1.0)))
		var a := sin(f) * 0.36 * k + 0.05 * k
		_piernas[i].rotation.x = a
		_rodillas[i].rotation.x = -dobla * k
		bajo = maxf(bajo, MUSLO * cos(a) + PANTORRILLA * cos(a - dobla * k))
	for n in _piernas:
		n.position.y = bajo
	_cuerpo.position = Vector3(sin(_fase) * 0.014 * k, bajo - 0.896, 0)
	_cuerpo.rotation = Vector3(-0.035 * k, sin(_fase) * 0.07 * k, sin(_fase) * 0.022 * k)
	# el abrigo y el pelo se quedan un poco atras
	_jala = _jala.lerp(Vector3(sin(_fase - 0.6) * 0.022, 0.0, 0.045) * k, minf(1.0, dt * 4.0))
	for i in range(1, 3):
		_mats[i].set_shader_parameter("jala", _jala)
	# las manos cuelgan a los lados
	var t := Transform3D(Basis.from_euler(Vector3(PI / 2 + 0.12 - sin(_fase) * 0.35 * k, 0, 0)), Vector3(0.205, 0.655, -0.02 - sin(_fase) * 0.17 * k))
	var cae := _cuerpo.position.y * 0.9  # al pisar baja todo el cuerpo, tambien las manos
	t.origin.y += cae
	if _sube > 0.0:
		t.origin = t.origin.lerp(_donde + Vector3(0, 0, -0.07 * _pega), _sube)
		t.basis = Basis.from_euler(Vector3(lerpf(PI / 2 + 0.12, _gira, _sube), 0, 0))
	mano.transform = t
	var j := k * (1.0 if agarra == null else 0.6)  # si lo lleva de la mano va despacito
	_mano2.transform = Transform3D(Basis.from_euler(Vector3(PI / 2 + 0.12 + sin(_fase) * 0.35 * j, 0, 0)), Vector3(-0.205, 0.655 + cae, -0.02 + sin(_fase) * 0.17 * j))
	cuelga = t * MUNECA
	mano.visible = agarra == null
	_brazo(0, _cuerpo.transform * HOMBRO, cuelga if agarra == null else to_local(agarra.muneca()), 1.0, lerpf(0.12, 0.35, _sube))
	_brazo(1, _cuerpo.transform * (HOMBRO * Vector3(-1, 1, 1)), _mano2.transform * (MUNECA * Vector3(-1, 1, 1)), -1.0)
	if agarra != null:
		agarra.puno()


## El codo derecho.
func codo() -> Vector3:
	return _codos[0].global_position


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
