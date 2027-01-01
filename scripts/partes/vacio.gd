class_name Vacio
extends Parte
## El 246: el reloj, el encierro, el nino de la esquina, la mecedora y el acertijo.

## cuantos segundos espera, y que hora marca
const CAMPANADAS := [[25.0, 60.0], [15.0, 120.0], [5.0, 171.0]]
const CARATULA := Cuartos.RELOJ + Vector3(0.13, 1.88, 0)
const CALLADO := 1.3  # lo que se le ve antes de que llore
## En que segundo cae cada sollozo. Lo dice herramientas/llanto_nino.py
const SOLLOZOS := [0.34, 1.02, 1.48, 2.20, 2.78, 3.35, 3.93]
## En los mas fuertes, la puerta de enfrente da el azote. Las demas van antes, una tras otra, desde el fondo de la casa
const GOLPES := [0.38, 1.50, 2.78, 3.95]
const OLA := 0.38
const FILA := ["245", "250", "249", "247", "248", "246"]
const PENUMBRA := 0.50
## las esquinas del 246. En la del reloj, a un lado o al otro
const ESQUINAS := [Vector3(-4.85, 0, -4.55), Vector3(-5.45, 0, -3.45), Vector3(-5.40, 0, -0.45), Vector3(-1.60, 0, -4.50), Vector3(-1.60, 0, -0.45)]
const ACERTIJO := ["|Somos doce hermanos", "|y nunca llegamos arriba.", "|Nos hace falta uno.",
	"II|Lo miras a los ojos,", "|pero no te ve.", "I|Es el único que no llora.", "V|Siéntalo con nosotros."]

var entradas := 0        # veces que ha entrado al cuarto vacio
var mecedora_fase := 0   # 0 vacio, 1 paso el susto, 2 leyo la nota
var _horas := 0  # 0: no ha salido el reloj. 1: ya esta. 4: ya dio las tres campanadas
var _t_reloj := 0.0
var _encerrado := false
var n_en := Vector3.ZERO
var _sin_cama := false    # el 248 no abre mientras lo buscan


## La primera vez solo esta la marca en el polvo. Al salir, el reloj regresa y empieza la cuenta.
func _entra_vacio() -> void:
	if mecedora_fase == 0 and entradas == 0 and jugador.tiene_linterna:
		entradas = 1


## Sale por completo y, en cuanto deja de verlo, aparece el reloj.
func _sale_vacio() -> void:
	if mecedora_fase > 0 or entradas != 1 or _horas > 0:
		return
	while jugador.ve(Cuartos.RELOJ + Vector3(0, 1.4, 0), 0.45) and casa.puertas["246"].abierta:
		await juego.cuadro()
		if juego._dentro == "246":
			return  # no alcanzo a perderlo de vista
	if _horas > 0:
		return
	_horas = 1
	casa.cuartos.hora(0.0)
	for q: Array in CAMPANADAS:
		var falta: float = q[0]
		while falta > 0.0:
			await juego.cuadro()
			if not juego.evento and not juego.huyendo:  # si esta pasando otra cosa, la cuenta espera
				falta -= get_process_delta_time()
		juego._ruido_en = juego._t_libre
		juego.sustos._espera_sustos(30.0)
		casa.cuartos.reloj.poner(q[1])
		juego.tocar("campana", 4, Cuartos.RELOJ + Vector3(0, 1.8, 0), 9.0)
	entradas = 4
	_horas = 4


## Ya dio las tres. Lo demas no empieza hasta que este adentro viendo el reloj.
func _espera_reloj(dt: float) -> void:
	if mecedora_fase > 0 or _horas != 4:
		return
	var bien := juego._dentro == "246" and jugador.position.x < -1.7 and not juego.evento and not juego.huyendo and jugador.activo and not controles.nota and jugador.ve(CARATULA, 0.80)
	_t_reloj = _t_reloj + dt if bien else 0.0
	if _t_reloj > 0.5:
		_t_reloj = 0.0
		_reloj_loco()


## La puerta se azota detras de el, y ya no abre hasta que pase todo.
func _encierra() -> void:
	_encerrado = true
	var d: Dictionary = casa.puertas["246"]
	while d.mueve:
		await juego.cuadro()
	if d.abierta:
		casa.mover_puerta("246", false, 0.13)
		await juego.esperar(0.11)
		juego.tocar("azota_251", 3, Vector3(-1.17, 1.2, -2.0), 3.5)
		jugador.susto = 0.9
		create_tween().tween_property(jugador, "susto", 0.0, 0.9)
	else:
		juego.tocar("cerrada3", 2, casa.manija("246"))
		juego.manos._sacude(d.nodo, -PI / 2)


## Se queda encerrado. Las manecillas se vuelven locas y, en ese momento, se apaga la lampara.
func _reloj_loco() -> void:
	juego.evento = true
	mecedora_fase = 1
	_horas = 5
	var c := casa.cuartos
	var arriba := Cuartos.RELOJ + Vector3(0, 1.8, 0)
	c.callar_reloj()
	_encierra()
	await juego.esperar(1.7)
	var s := juego._sonido3("tictac_rapido", arriba, 1, 4.0)
	s.stream.loop = true
	s.play()
	# suena para que voltee. No giran hasta que las este viendo
	var visto := 0.0
	while visto < 0.35:
		await juego.cuadro()
		visto = visto + get_process_delta_time() if jugador.ve(CARATULA, 0.80) else 0.0
	s.pitch_scale = 1.3
	s.volume_db = 4.0
	juego._miedo_meta = 0.6
	var m := 171.0
	var t := 0.0
	while t < 1.7:
		await juego.cuadro()
		var dt := get_process_delta_time()
		t += dt
		m += 1500.0 * pow(t / 1.7, 2.0) * dt
		c.reloj.poner(m)
	s.queue_free()
	_en_la_esquina()


## Se apaga la lampara y se ve poquisimo. En una esquina hay un nino sentado, callado. Luego llora 4 segundos, y con cada sollozo se azota toda la casa.
## Se calla de golpe, la puerta se queda abierta y hay que correr. Esta vez el cuarto de Luka no abre.
func _en_la_esquina() -> void:
	var c := casa.cuartos
	juego.falla = true
	jugador.parpadeo = 0.0
	juego.tocar("clic", -4)
	juego.velo.set_shader_parameter("negro", 1.0)
	jugador.quieto = true  # puede voltear, pero no irse
	c.reloj.poner(180.0)
	_sin_cama = true
	if not c.sangre.visible and randf() < 0.5:
		juego.bano._sangre_hoy = true
		c.sangre.visible = true
		if juego.bano._cortina == 1:
			juego.bano._cortina = 0
			c.cortina.scale.z = 1.0
			juego.bano._bano = ""
	juego._miedo_meta = 0.8
	for k: String in casa.puertas:
		casa.puertas[k].mueve = true
		casa.puertas[k].nodo.get_meta("choque").set_deferred("disabled", true)
	var n := Nino.new()
	add_child(n)
	n.armar(casa)
	n.sienta(_esquina(), jugador.position)
	await juego.esperar(0.45)
	create_tween().tween_method(func(f: float) -> void: juego.velo.set_shader_parameter("negro", f), 1.0, PENUMBRA, 0.35)
	# aparece y no hace nada. En ese rato las puertas se abren solas, sin ruido
	var t := 0.0
	var visto := 0.0
	var s: AudioStreamPlayer3D
	var d: Desatado
	var i := -1
	var g := 0
	while i < SOLLOZOS.size():
		await juego.cuadro()
		var dt := get_process_delta_time()
		t += dt
		if i < 0:
			if t < 0.35 + CALLADO:
				if t - dt < 0.75 and t >= 0.75:
					d = Desatado.new()
					add_child(d)
					d.armar(casa)
					_azota_todo(0.35 + CALLADO - 0.75 + GOLPES[0] - OLA, d, true)
			else:
				# llora, y en los sollozos mas fuertes se azota todo
				i = 0
				t = 0.0
				s = juego._sonido3("llanto_nino", n.position + Vector3(0, 0.5, 0), -1, 3.5)
				s.play()
				juego.tocar("desatado", -2.5)
				d.empieza()
		else:
			if g < GOLPES.size() and t >= GOLPES[g] - OLA:
				_azota_todo(GOLPES[g + 1] - GOLPES[g] if g + 1 < GOLPES.size() else 0.0, d)
				g += 1
			if t >= SOLLOZOS[i]:
				n.solloza()
				i += 1
		if jugador.ve(n.position + Vector3(0, 0.3, 0), 0.62):
			visto += dt
		elif visto < 0.8:
			# si volteo para otro lado, esta en la esquina de ese lado
			n.sienta(_esquina(), jugador.position)
			if s:
				s.position = n.position + Vector3(0, 0.5, 0)
	await juego.esperar(0.13)
	# de golpe, nada
	juego.velo.set_shader_parameter("negro", 1.0)
	s.queue_free()
	n.queue_free()
	d.acaba()
	jugador.susto = 0.0
	await juego.esperar(1.0)
	for k: String in casa.puertas:
		casa.puertas[k].mueve = false
		casa.puerta_ya(k, k == "246")  # la de este cuarto se queda abierta
	juego.velo.set_shader_parameter("negro", 0.0)
	jugador.quieto = false
	juego.falla = false
	for f: float in [0.15, 0.8, 0.0, 0.5, 1.0]:
		jugador.parpadeo = f
		await juego.esperar(0.08)
	_encerrado = false
	juego.peligro._peligro(n_en, 26 if c.sangre.visible else 20)


## Una pasada: se azotan una tras otra, se abren despacio, se quedan quietas un momento, y otra vez.
## falta es lo que tarda en llegar la que sigue.
func _azota_todo(falta: float, d: Desatado, callado := false) -> void:
	for i in FILA.size():
		var k: String = FILA[i]
		_azota(casa.puertas[k].nodo, "rotation:y", deg_to_rad(Casa.PUERTAS[k][1]), deg_to_rad(Casa.PUERTAS[k][2]), OLA * i / 5.0, falta, callado, d if k == "246" else null)
	_azota(casa.hoja_izq, "rotation:y", 0.0, deg_to_rad(-75), OLA * 0.25, falta, callado)
	_azota(casa.hoja_der, "rotation:y", 0.0, deg_to_rad(75), OLA * 0.40, falta, callado)
	var c := casa.cuartos
	for i in c.cajones.size():
		c.cajon_abierto[i] = false
		_azota(c.cajones[i], "position:x", 0.36, 0.70, OLA * randf(), falta, callado)
	for i in c.archivos.size():
		c.archivo_abierto[i] = false
		_azota(c.archivos[i], "position:z", -13.315, -12.915, OLA * i / 3.0, falta, callado)


func _azota(n: Node3D, que: String, cerrado: float, abierto: float, espera: float, falta: float, callado: bool, d: Desatado = null) -> void:
	if not callado:
		await juego.esperar(maxf(0.01, espera - 0.13))
		create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).tween_property(n, que, cerrado, 0.13)
		await juego.esperar(0.12)
		if d:  # la que tiene enfrente
			juego.tocar("azota_251", -10, casa.manija("246"), 3.0, randf_range(0.80, 0.90))
			d.golpe()
			jugador.susto = 2.0
			create_tween().tween_property(jugador, "susto", 0.55, 0.7)
		await juego.esperar(0.12)
	if falta > 0.0:
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(n, que, lerpf(cerrado, abierto, randf_range(0.5, 0.8)), falta - (0.25 if callado else 0.50))


## La esquina que le queda mas enfrente.
func _esquina() -> Vector3:
	var mejor := -9.0
	for e: Vector3 in ESQUINAS:
		var d := e - jugador.position
		d.y = 0.0
		var v := d.normalized().dot(-jugador.global_basis.z) - (1.0 if d.length() < 2.1 else 0.0)
		if v > mejor:
			mejor = v
			n_en = e
	return n_en


## Cuando regresa al 246 hay una mecedora que no estaba, meciendose sola.
## En cuanto se sale y deja de verla todo cambia: se queda quieta, y ahora si con el acertijo.
func _silla_sola() -> void:
	var c := casa.cuartos
	var donde := Cuartos.SILLA + Vector3(0, 0.6, 0)
	c.poner_silla()
	c.mecer(0.13)
	var s := juego._sonido3("mecedora", donde, 1, 3.5)
	s.stream.loop = true
	s.play()
	var visto := 0.0
	while visto < 1.0 or juego._dentro == "246" or (jugador.ve(donde, 0.45) and casa.puertas["246"].abierta and jugador.position.distance_to(donde) < 6.0):
		await juego.cuadro()
		if juego._dentro == "246" and jugador.ve(donde, 0.80):
			visto += get_process_delta_time()
	s.queue_free()
	c.mecer(0.0, 0.01)
	c.nota.visible = true
	# para que regrese: se dejo de oir. Si no regresa, truena una vez
	var t := 0.0
	while mecedora_fase == 1:
		await juego.cuadro()
		if juego._dentro != "246" and not juego.evento and not juego.huyendo:
			t += get_process_delta_time()
		if t > 40.0:
			t = 0.0
			juego._ruido_en = juego._t_libre
			juego.tocar("mecedora_una", 6, donde, 6.0)


func _leer_nota() -> void:
	juego.tocar("papel_suena", -6)
	jugador.activo = false
	controles._vec = Vector2.ZERO
	controles.renglones = ACERTIJO
	controles.nota = load("res://arte/texturas/hoja.png")
	if not juego.puede_cosas.has("toca_nota"):
		juego.puede_cosas["toca_nota"] = true
		await juego.esperar(3.0)
		if controles.nota:
			juego._ruido_en = juego._t_libre
			juego.sustos._espera_sustos(75.0)
			juego.tocar("toca2", 2, casa.manija("246"), 3.5)  # atras de el


func _cerrar_nota() -> void:
	controles.nota = null
	juego.tocar("papel_suena", -10)
	jugador.activo = true
	mecedora_fase = 2
