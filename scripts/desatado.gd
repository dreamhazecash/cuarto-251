class_name Desatado
extends Node
## Lo que se suelta en la casa los 4 segundos que llora el nino: cuadros, marcos, sillas, la tapa
## del deposito, el ropero, la ventana, el reloj. Todo se sacude, cada vez mas, y al final queda como estaba.
## Suena con una sola mezcla: herramientas/desatado.py

var _casa: Casa
var _cosas := []  # [nodo, como estaba, de que manera, su propio ritmo]
var _t := 0.0
var _golpe := 0.0
var _hora := 171.0


func armar(casa: Casa) -> void:
	_casa = casa
	var c := casa.cuartos
	for n in casa.cuadros:
		_suma(n, "cuadro")
	for n: Node3D in [casa.silla, casa.silla_250, c.silla_oficina, casa.radio, c.tapa_tanque]:
		_suma(n, "salta")
	for n: Node3D in [casa.marco_246, c.ventana]:
		_suma(n, "vibra")
	_suma(casa.hoja_izq, "")  # se azota con las puertas
	_suma(casa.hoja_der, "")
	_suma(c.cortina, "cortina")
	_suma(c.reloj, "reloj")
	set_process(false)


func empieza() -> void:
	set_process(true)


func _suma(n: Node3D, como: String) -> void:
	if n:
		_cosas.append([n, n.transform, como, randf_range(0.8, 1.25)])


## Que tan recio fue el ultimo azote, de 1 a 0.
func fuerza() -> float:
	return _golpe


func golpe() -> void:
	_golpe = 1.0


func _process(dt: float) -> void:
	_t += dt
	_golpe = move_toward(_golpe, 0.0, dt * 1.3)
	var f := clampf(0.80 + 0.05 * _t, 0.0, 1.0) * (0.50 + 0.50 * _golpe)  # con cada azote brinca todo, y se va calmando
	for x: Array in _cosas:
		var n: Node3D = x[0]
		var t: float = _t * x[3] * 0.55  # lento, que pese
		var a := (sin(t * 27.0) + sin(t * 41.0 + 1.0)) * 0.5 * f
		var b := absf(sin(t * 19.0)) * f
		match x[2]:
			"cuadro":  # cuelga de su clavo y pega contra la pared
				n.transform = x[1] * Transform3D(Basis(Vector3.BACK, a * 0.62) * Basis(Vector3.RIGHT, -b * 0.24), Vector3(0, 0.33, 0)) * Transform3D(Basis(), Vector3(0, -0.33, 0))
			"salta":
				n.transform = x[1] * Transform3D(Basis(Vector3.BACK, a * 0.20) * Basis(Vector3.RIGHT, (b - 0.5 * f) * 0.22), Vector3(a * 0.05, b * 0.12, 0))
			"vibra":
				n.transform = Transform3D(Basis(), Vector3(a * 0.018, b * 0.016, (b - 0.5 * f) * 0.030)) * x[1]
			"cortina":
				n.transform = x[1] * Transform3D(Basis(Vector3.RIGHT, a * 0.10), Vector3.ZERO)
			"reloj":  # se ladea, da golpes contra la pared y las manecillas no paran
				_hora += dt * 900.0 * f
				_casa.cuartos.reloj.poner(_hora)
				n.transform = x[1] * Transform3D(Basis(Vector3.BACK, a * 0.085) * Basis(Vector3.RIGHT, b * 0.035), Vector3(a * 0.020, b * 0.020, b * 0.020))
	_casa.lampara.visible = sin(_t * 17.0) + sin(_t * 29.0) > -0.5


func acaba() -> void:
	set_process(false)
	for x: Array in _cosas:
		x[0].transform = x[1]
	_casa.lampara.visible = true
	_casa.cuartos.reloj.poner(180.0)
	queue_free()
