class_name Vacio
extends Parte
## El 246: el reloj, el encierro, el nino de la esquina, la mecedora y el acertijo.

## cuantos segundos espera, y que hora marca
const CAMPANADAS := [[25.0, 60.0], [15.0, 120.0], [5.0, 171.0]]
const CARATULA := Cuartos.RELOJ + Vector3(0.13, 1.88, 0)
const CALLADO := 1.0  # lo que se le ve, y ya
const LLORA := 4.06   # lo que se le oye. Lo dice herramientas/llanto_nino.py
## En los sollozos mas fuertes, la puerta de enfrente da el azote. Las demas van antes, una tras otra, desde el fondo de la casa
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
var _desatada := false   # la casa se esta azotando
var _paso := {}          # las puertas por donde va pasando
var _jalan := {}         # lo que mueve a cada cosa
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


## Se apaga la lampara y se ve poquisimo. En una esquina hay un nino sentado, callado. Lo ve un segundo y ya no esta.
## Entonces llora, 4 segundos, y con cada sollozo se azota toda la casa. La lampara prende y Luka ya puede salir a ver.
## Se calla de golpe y hay que correr. Esta vez el cuarto de Luka no abre.
func _en_la_esquina() -> void:
	var c := casa.cuartos
	juego.falla = true
	jugador.parpadeo = 0.0
	juego.tocar("clic", -4)
	juego.velo.set_shader_parameter("negro", 1.0)
	jugador.quieto = true  # puede voltear, pero no irse. Nada mas mientras ve al nino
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
	casa.puerta_ya("248", false)
	for k: String in casa.puertas:
		casa.puertas[k].mueve = true
		casa.ver_cuarto(k, true)
		if k != "248":  # esa nada mas se sacude: no deja pasar
			casa.puertas[k].nodo.get_meta("choque").set_deferred("disabled", true)
	var n := Nino.new()
	add_child(n)
	n.armar(casa)
	n.sienta(_esquina(), jugador.position)
	var d := Desatado.new()
	add_child(d)
	d.armar(casa)
	await juego.esperar(0.45)
	create_tween().tween_method(func(f: float) -> void: juego.velo.set_shader_parameter("negro", f), 1.0, PENUMBRA, 0.25)
	# aparece y no hace nada. En ese rato las puertas se abren solas, sin ruido
	_azota_todo(CALLADO + GOLPES[0] - OLA, d, true)
	var visto := 0.0
	var t := 0.0
	while visto < CALLADO and t < 4.0:
		await juego.cuadro()
		t += get_process_delta_time()
		if jugador.ve(n.position + Vector3(0, 0.3, 0), 0.62):
			if t > 0.2:  # ya se distingue
				visto += get_process_delta_time()
		elif visto < 0.8:
			# si volteo para otro lado, esta en la esquina de ese lado
			n.sienta(_esquina(), jugador.position)
	# ya no esta. Nada mas se oye
	juego.velo.set_shader_parameter("negro", 1.0)
	var s := juego._sonido3("llanto_nino", n.position + Vector3(0, 0.5, 0), -1, 3.5)
	n.queue_free()
	s.play()
	juego.tocar("desatado", -2.5)
	d.empieza()
	_desatada = true
	juego._ojos = 1.0  # que alcance a ver
	jugador.quieto = false
	jugador.linterna(true)
	controles.linterna_on = true
	t = 0.0
	var g := 0
	while t < LLORA:
		await juego.cuadro()
		t += get_process_delta_time()
		juego.velo.set_shader_parameter("negro", 1.0 - smoothstep(0.10, 0.25, t))
		# con cada azote la lampara casi se apaga, y regresa
		jugador.parpadeo = clampf(1.0 - 0.75 * d.fuerza(), 0.25, 1.0) if t > 0.12 else 0.0
		_no_estorben()
		if g < GOLPES.size() and t >= GOLPES[g] - OLA:
			_azota_todo(GOLPES[g + 1] - GOLPES[g] if g + 1 < GOLPES.size() else 0.0, d)
			g += 1
	# de golpe, nada
	juego.velo.set_shader_parameter("negro", 1.0)
	jugador.parpadeo = 0.0
	s.queue_free()
	d.acaba()
	jugador.susto = 0.0
	await juego.esperar(0.7)
	_no_estorben()  # a oscuras tambien camino
	for x: Tween in _jalan.values():
		x.kill()
	_jalan.clear()
	_desatada = false
	for k: String in casa.puertas:
		casa.puertas[k].mueve = false
		casa.puerta_ya(k, k == "246" or _paso.has(k))  # la de ese cuarto, y donde este parado, se quedan abiertas
	_paso.clear()
	juego.velo.set_shader_parameter("negro", 0.0)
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
		if k == "248":
			if not callado:
				_sacude_248(OLA * i / 5.0)
		else:
			_azota(casa.puertas[k].nodo, "rotation:y", deg_to_rad(Casa.PUERTAS[k][1]), deg_to_rad(Casa.PUERTAS[k][2]), OLA * i / 5.0, falta, callado, k)
	if not callado:
		_pega(d)
	_azota(casa.hoja_izq, "rotation:y", 0.0, deg_to_rad(-75), OLA * 0.25, falta, callado)
	_azota(casa.hoja_der, "rotation:y", 0.0, deg_to_rad(75), OLA * 0.40, falta, callado)
	var c := casa.cuartos
	for i in c.cajones.size():
		c.cajon_abierto[i] = false
		_azota(c.cajones[i], "position:x", 0.36, 0.70, OLA * randf(), falta, callado)
	for i in c.archivos.size():
		c.archivo_abierto[i] = false
		_azota(c.archivos[i], "position:z", -13.315, -12.915, OLA * i / 3.0, falta, callado)
	for g in c.gavetas:
		g.si = false
		_azota(g.nodo, g.eje, g.cerrada, g.abierta, OLA * randf(), falta, callado)


func _azota(n: Node3D, que: String, cerrado: float, abierto: float, espera: float, falta: float, callado: bool, k := "") -> void:
	if not callado:
		await juego.esperar(maxf(0.01, espera - 0.13))
		if _desatada and not _paso.has(k):
			_mueve(n, que, cerrado, 0.13, Tween.TRANS_CUBIC, Tween.EASE_IN)
		await juego.esperar(0.24)
	if falta > 0.0 and not _paso.has(k) and (_desatada or callado):
		_mueve(n, que, lerpf(cerrado, abierto, randf_range(0.7, 0.95)), falta - (0.25 if callado else 0.50), Tween.TRANS_SINE, Tween.EASE_IN_OUT)


func _mueve(n: Node3D, que: String, a: float, s: float, como: Tween.TransitionType, ease: Tween.EaseType) -> void:
	if _jalan.has(n) and _jalan[n].is_valid():
		_jalan[n].kill()
	_jalan[n] = create_tween().set_ease(ease).set_trans(como)
	_jalan[n].tween_property(n, que, a, s)


## Cuando pega la mas fuerte, brinca todo lo demas.
func _pega(d: Desatado) -> void:
	await juego.esperar(OLA - 0.01)
	if not _desatada:
		return
	if not _paso.has("246"):
		# de cerca no suena mas fuerte: ya esta todo lo demas
		var cerca := minf(0.0, linear_to_db(jugador.position.distance_to(casa.manija("246")) / 3.0))
		juego.tocar("azota_251", -11.5 + cerca, casa.manija("246"), 3.0, randf_range(0.80, 0.90))
	d.golpe()
	jugador.susto = 1.3
	create_tween().tween_property(jugador, "susto", 0.35, 0.6)


## La del cuarto de Luka no abre. Algo la jala desde adentro.
func _sacude_248(espera: float) -> void:
	await juego.esperar(maxf(0.01, espera))
	var n: Node3D = casa.puertas["248"].nodo
	var t := create_tween()
	for i in 7:
		t.tween_property(n, "rotation:y", deg_to_rad(90.0 - (3.4 - 0.4 * i) * (1 - i % 2)), 0.055)


## La puerta por donde va pasando se queda abierta, para que no le pegue.
func _no_estorben() -> void:
	for k: String in casa.puertas:
		if k == "248":
			continue
		var q: Array = Casa.PUERTAS[k]
		var hueco: Vector3 = q[0] + Basis(Vector3.UP, deg_to_rad(q[1])) * Vector3(0.49, 0, 0)
		hueco.y = jugador.position.y
		var lejos := jugador.position.distance_to(hueco)
		if lejos < 1.15 and not _paso.has(k):
			_paso[k] = true
			_mueve(casa.puertas[k].nodo, "rotation:y", deg_to_rad(q[2]), 0.22, Tween.TRANS_SINE, Tween.EASE_OUT)
		elif lejos > 1.6:
			_paso.erase(k)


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
	c.mecer(0.21)
	var s := juego._sonido3("mecedora", donde, -5, 3.5)
	s.stream.loop = true
	s.play()
	c.suena_silla = s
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
