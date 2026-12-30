class_name Nino
extends Node3D
## Otro nino. Solo se ve su sombra, corriendo. Nunca se queda quieto ni se le ve la cara.

const CADERA := 0.565
var _t := 0.0
var _cuerpo: Node3D
var _muslos: Array[Node3D] = []
var _piernas: Array[Node3D] = []
var _brazos: Array[Node3D] = []


func armar(casa: Casa) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/sombra.gdshader")
	m.set_shader_parameter("fuerza", 0.0)
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	casa.modelo(_cuerpo, "nino_cuerpo", m)
	for s: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(s * 0.118, 0.305, 0)
		_cuerpo.add_child(b)
		casa.modelo(b, "nino_brazo", m)
		_brazos.append(b)
		var u := Node3D.new()
		u.position = Vector3(s * 0.052, 0, 0)
		_cuerpo.add_child(u)
		casa.modelo(u, "nino_muslo", m)
		_muslos.append(u)
		var p := Node3D.new()
		p.position.y = -0.255
		u.add_child(p)
		casa.modelo(p, "nino_pierna", m)
		_piernas.append(p)
	_posa()


func _posa() -> void:
	var f := _t * TAU * 3.1
	_cuerpo.position.y = CADERA - 0.03 + 0.035 * absf(sin(f))
	_cuerpo.rotation.x = -0.24
	for i in 2:
		var a := f + PI * i
		_muslos[i].rotation.x = 0.35 + 0.80 * sin(a)
		_piernas[i].rotation.x = -0.25 - 1.15 * maxf(0.0, cos(a))
		_brazos[i].rotation.x = 0.15 - 0.95 * sin(a)


## Corre por estos puntos y desaparece al llegar.
func correr(puntos: Array, vel: float) -> void:
	position = puntos[0]
	for i in range(1, puntos.size()):
		var q: Vector3 = puntos[i]
		while position.distance_to(q) > 0.03:
			var dt := get_process_delta_time()
			var d := q - position
			rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 14.0) if i > 1 else 1.0)
			position = position.move_toward(q, vel * dt)
			_t += dt
			_posa()
			await get_tree().process_frame
			while get_tree().paused:
				await get_tree().process_frame
	queue_free()
