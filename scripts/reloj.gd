class_name Reloj
extends Node3D
## Reloj de pie. Mira hacia +Z. Las horas van en minutos desde las 12.

var minutos := 0.0
var anda := true
var _hora: Node3D
var _minuto: Node3D
var _pendulo: Node3D
var _t := 0.0


func armar(casa: Casa) -> void:
	var cuerpo := casa._aparte("CajaReloj", Vector3.ZERO, 0.0, func() -> void:
		casa.caja("madera", Vector3(0, 0.05, 0), Vector3(0.58, 0.10, 0.34))
		casa.caja("madera", Vector3(0, 0.30, 0), Vector3(0.52, 0.42, 0.30))
		casa.caja("madera", Vector3(0, 0.30, 0.155), Vector3(0.38, 0.28, 0.015))
		casa.caja("madera", Vector3(0, 0.535, 0), Vector3(0.57, 0.05, 0.33))
		for s: float in [-1.0, 1.0]:
			casa.caja("madera", Vector3(s * 0.165, 1.03, 0), Vector3(0.07, 0.95, 0.25))
			casa.caja("madera", Vector3(s * 0.24, 1.87, 0.10), Vector3(0.045, 0.60, 0.10))
			casa.caja("madera", Vector3(s * 0.17, 2.255, 0.02), Vector3(0.24, 0.10, 0.26))
		casa.caja("negro", Vector3(0, 1.03, -0.09), Vector3(0.30, 0.95, 0.04))
		casa.caja("madera", Vector3(0, 0.60, 0), Vector3(0.40, 0.09, 0.25))
		casa.caja("madera", Vector3(0, 1.47, 0), Vector3(0.40, 0.09, 0.25))
		casa.caja("madera", Vector3(0, 1.535, 0), Vector3(0.57, 0.06, 0.33))
		casa.caja("madera", Vector3(0, 1.87, -0.02), Vector3(0.52, 0.62, 0.26))
		casa.caja("madera", Vector3(0, 2.195, 0), Vector3(0.60, 0.05, 0.35))
		casa.caja("laton", Vector3(0, 2.36, 0.02), Vector3(0.05, 0.11, 0.05)))
	cuerpo.reparent(self, false)
	casa.cilindro(self, "laton", Vector3(0, 1.88, 0.115), 0.222, 0.222, 0.02, Vector3(PI / 2, 0, 0))
	var q := QuadMesh.new()
	q.size = Vector2(0.415, 0.415)
	var cara := MeshInstance3D.new()
	cara.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/caratula.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	m.roughness = 0.7
	# apenas un brillo, para que la hora se alcance a leer a oscuras
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = 0.045
	cara.material_override = m
	cara.position = Vector3(0, 1.88, 0.127)
	add_child(cara)
	for s: float in [-1.0, 1.0]:  # esquinas, para que la caratula se vea redonda
		for t: float in [-1.0, 1.0]:
			casa.cilindro(self, "laton", Vector3(s * 0.185, 1.88 + t * 0.185, 0.128), 0.034, 0.034, 0.008, Vector3(PI / 2, 0, 0))
	_hora = _manecilla(casa, 0.105, 0.019, 0.133)
	_minuto = _manecilla(casa, 0.165, 0.011, 0.138)
	casa.cilindro(self, "laton", Vector3(0, 1.88, 0.140), 0.012, 0.012, 0.008, Vector3(PI / 2, 0, 0))
	_pendulo = Node3D.new()
	_pendulo.position = Vector3(0, 1.40, 0.02)
	add_child(_pendulo)
	casa.cilindro(_pendulo, "laton", Vector3(0, -0.28, 0), 0.006, 0.006, 0.56)
	casa.cilindro(_pendulo, "laton", Vector3(0, -0.58, 0), 0.085, 0.085, 0.018, Vector3(PI / 2, 0, 0))
	poner(0)


func _manecilla(casa: Casa, largo: float, ancho: float, z: float) -> Node3D:
	var n := casa._aparte("Manecilla", Vector3(0, 1.88, z), 0.0, func() -> void:
		casa.caja("negro", Vector3(0, largo * 0.5 - 0.02, 0), Vector3(ancho, largo + 0.03, 0.003)))
	n.reparent(self, false)
	return n


func poner(m: float) -> void:
	minutos = m
	_minuto.rotation.z = -TAU * fposmod(m, 60.0) / 60.0
	_hora.rotation.z = -TAU * fposmod(m, 720.0) / 720.0


## De las 2:51 a las 3:00, pero dando toda la vuelta. Cada vez mas rapido.
func correr(s: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(poner, 171.0, 180.0 + 720.0, s)
	await t.finished
	poner(180.0)


func _process(dt: float) -> void:
	if anda:
		_t += dt
	_pendulo.rotation.z = lerpf(_pendulo.rotation.z, 0.075 * sin(_t * PI) if anda else 0.0, minf(1.0, dt * 6.0))
