class_name Escondites
extends Parte
## Como se mete y como sale de cada escondite.

## dentro: donde queda Luka. ojos: altura. mira: hacia donde ve. fuera: por donde sale.
## puerta: la del cuarto. frente: donde se para quien lo busca.
const ESCONDITES := {
	"cama": {dentro = Vector3(3.80, 0, -3.22), ojos = 0.20, mira = PI / 2 + 0.06, abre = 0.5, fuera = Vector3(4.05, 0, -2.42), puerta = "248", z = -3.2, frente = Vector3(2.45, 0.3, -3.15)},
	"ropero": {dentro = Vector3(5.06, 0, -10.2), ojos = 0.98, mira = PI / 2, abre = 0.30, fuera = Vector3(4.05, 0, -10.2), puerta = "250", z = -10.2, frente = Vector3(3.7, 0.3, -10.2)},
	"tina": {dentro = Vector3(5.04, 0, -6.22), ojos = 0.80, mira = 0.86, abre = 0.6, fuera = Vector3(4.15, 0, -6.55), puerta = "247", z = -6.4, frente = Vector3(3.7, 0.3, -6.7)},
	"escritorio": {dentro = Vector3(-4.16, 0, -12.10), ojos = 0.50, mira = PI / 2, abre = 0.5, fuera = Vector3(-5.05, 0, -12.10), puerta = "245", z = -11.3, frente = Vector3(-3.2, 0.3, -11.9)},
}

var escondite := ""      # en cual esta metido
var _metido := false     # ya termino de esconderse
var _moviendo := false
var _t_aire := 0.0
var _t_empuja := 0.0


## Se puede esconder cuando quiera, haya peligro o no.
func _esconderse(k: String) -> void:
	if _moviendo or jugador.escondido:
		return
	_moviendo = true
	var e: Dictionary = ESCONDITES[k]
	escondite = k
	jugador.activo = false
	jugador.escondido = true
	if k == "ropero":
		juego.tocar("puerta_ropero", -4)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.5)
		await juego.esperar(0.35)
	elif k == "tina":
		if casa.cuartos.chorro.visible:
			juego.bano._cerrar_agua()  # si no, se empapa
		juego.tocar("papel_suena", -10)
	else:
		juego.tocar("paso_luka2", -14)
	if k == "escritorio" and jugador.position.x > e.dentro.x - 0.25:
		await _rodea([Vector3(minf(jugador.position.x, -3.35), 0, -10.84), Vector3(-5.10, 0, -10.84), Vector3(-5.10, 0, -11.85)])
	jugador.centro_escondite = jugador.rotation.y + angle_difference(jugador.rotation.y, e.mira)
	jugador.abre_escondite = e.abre
	# primero se agacha y luego se mete
	var tarda := clampf(Vector2(jugador.position.x - e.dentro.x, jugador.position.z - e.dentro.z).length() / 2.4, 0.9, 1.5)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(jugador.camara, "position", Vector3(0, e.ojos, 0), 0.7)
	t.tween_property(jugador.camara, "rotation:x", 0.0, 0.7)
	t.tween_property(jugador, "position", e.dentro, tarda).set_delay(0.3)
	t.tween_property(jugador, "rotation:y", jugador.centro_escondite, 0.9).set_delay(0.5)
	if k == "ropero":
		t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-4.5), 0.9).set_delay(0.9)
		t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(4.5), 0.9).set_delay(0.9)
	elif k == "tina":
		if juego.bano._cortina == 1:
			juego.bano._cortina = 0  # ya la movio el; otro dia sera
		t.tween_property(casa.cuartos.cortina, "scale:z", 1.42, 0.8).set_delay(0.6)
	await t.finished
	jugador.activo = true
	_metido = true
	_moviendo = false
	_t_aire = 0.4
	_t_empuja = 0.0


## Corre por estos puntos, volteando hacia donde va.
func _rodea(ruta: Array[Vector3]) -> void:
	var j := jugador
	for q in ruta:
		var d := q - j.position
		d.y = 0.0
		if d.length() < 0.25:
			continue
		var t := create_tween().set_parallel()
		var s := d.length() / 2.5
		t.tween_property(j, "position", q, s)
		t.tween_property(j, "rotation:y", j.rotation.y + angle_difference(j.rotation.y, atan2(-d.x, -d.z)), minf(s, 0.28))
		juego.tocar("paso_luka%d" % randi_range(1, 6), -17)
		await t.finished


func _salir() -> void:
	if _moviendo or not _metido:
		return
	_moviendo = true
	_metido = false
	jugador.activo = false
	var e: Dictionary = ESCONDITES[escondite]
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	var tarda := 0.0
	if escondite == "ropero":
		tarda = 0.5
		juego.tocar("puerta_ropero", -9)
		t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-62), 0.9)
		t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.9)
	elif escondite == "tina":
		tarda = 0.3
		juego.tocar("papel_suena", -10)
		t.tween_property(casa.cuartos.cortina, "scale:z", 1.0, 0.7)
	t.tween_property(jugador, "position", e.fuera, 0.9).set_delay(tarda)
	t.tween_property(jugador.camara, "position", Vector3(0, Jugador.OJOS, 0), 0.8).set_delay(tarda + 0.5)
	await t.finished
	if not _moviendo:
		return  # se desmayo mientras salia
	_afuera()
	jugador.activo = true


func _afuera() -> void:
	if escondite == "ropero":
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(18), 0.9)
	escondite = ""
	_metido = false
	_moviendo = false
	jugador.escondido = false
