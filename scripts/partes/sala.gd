class_name Sala
extends Parte
## El 249: el radio, la tele y la senal.

const SIGNO := 1.0  # segundos que se ve el signo en la tele

var _tocando := false
var _t_aguja: Tween
var _tele := 0  # 0 falta, 1 pura estatica, 2 ya la vio
var _s_tele: AudioStreamPlayer3D
var _senal := false            # ya salio en la tele, y en el mueble de la llave


## Pista: mientras Luka toca el radio, la senal casi entra. Le falta algo.
func _tocar_radio() -> void:
	if _tocando:
		return
	_tocando = true
	var estaba := juego.estatica.volume_db
	juego.estatica.volume_db = -26.0
	casa.radio_prendido(0.8)
	juego.tocar("radio_luka", 0, casa.radio.global_position + Vector3(0, 0.2, 0), 3.0)
	for x: float in [0.172, 0.150, 0.168, 0.158, 0.165]:  # casi la agarra
		_aguja(x, 0.16)
		await juego.esperar(0.30)
	juego.estatica.volume_db = estaba
	casa.radio_prendido(0.30 if juego.puede_cosas.has("lampara") else 0.0)  # sin lampara todavia esta apagado
	_aguja(0.074, 0.45)  # y se le va
	await juego.esperar(0.8)
	_tocando = false


## La aguja del radio va de 0.056 a 0.194: lo que mide su cuadro.
func _aguja(x: float, s: float) -> void:
	if _t_aguja:
		_t_aguja.kill()
	_t_aguja = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_t_aguja.tween_property(casa.radio.get_node("Aguja"), "position:x", clampf(x, 0.062, 0.188), s)


## La esta viendo, de cerca. Ya empezada, basta con que no se vaya ni se voltee.
func _ve_tele(ya := false) -> bool:
	var donde := casa.tele_imagen.global_position
	return jugador.activo and not jugador.escondido and not controles.nota and jugador.position.distance_to(donde) < (3.0 if ya else 2.3) and jugador.ve(donde, 0.74 if ya else 0.80)


## La tele se prende sola, pura estatica, y no pasa de ahi hasta que la vea de cerca.
## Si se voltea a la mitad, no cuenta: vuelve la estatica.
func _prende_tele() -> void:
	_tele = 1
	var m: ShaderMaterial = casa.tele_imagen.material_override
	var donde := casa.tele_imagen.global_position
	_s_tele = juego._sonido3("estatica", donde, 2, 3.5)
	_s_tele.stream.loop = true
	_s_tele.play()
	juego._miedo_meta = 0.5
	while true:
		juego.tocar("clic", 0, donde)
		m.set_shader_parameter("nieve", 1.0)
		m.set_shader_parameter("cuadro", 0.0)
		casa.tele_imagen.visible = true
		_estatica_tele()
		juego.evento = false  # mientras no la vea, la casa sigue
		juego.sustos._espera_sustos(25.0)
		var visto := 0.0
		while visto < 0.6:
			await juego.cuadro()
			casa.foco_tele.light_energy = randf_range(0.65, 1.05)
			visto = visto + get_process_delta_time() if _ve_tele() and not juego.evento and not juego.huyendo else 0.0
		juego.evento = true
		if await _cinta(m):
			break
	await _tras_la_tele()


## La vista se le va acercando a la tele, para que todo se alcance a ver.
func _acerca(fov: float, s: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", fov, s)


func _estatica_tele() -> void:
	# si ya sento al oso, lo llama mas fuerte
	_s_tele.volume_db = 7.0 if juego.puede_cosas.has("oso_puesto") else 2.0
	_s_tele.max_distance = 0.0


## Ella sube la misma escalera que se va a abrir. Ya casi llega y se apaga. Dice si la vio toda.
func _cinta(m: ShaderMaterial) -> bool:
	create_tween().tween_method(func(f: float) -> void: m.set_shader_parameter("nieve", f), 1.0, 0.07, 0.7)
	create_tween().tween_property(_s_tele, "volume_db", -9.0, 0.7)
	_acerca(46.0, 2.0)
	var t := 0.0
	var no := 0.0
	while t < 6.7:
		await juego.cuadro()
		var dt := get_process_delta_time()
		t += dt
		casa.foco_tele.light_energy = randf_range(0.65, 1.05)
		m.set_shader_parameter("cuadro", float(mini(int(t / 0.21), 31)))
		if t > 6.1:
			m.set_shader_parameter("nieve", lerpf(0.07, 0.6, (t - 6.1) / 0.6))
		no = 0.0 if _ve_tele(true) else no + dt
		if no > 1.0:
			_acerca(68.0, 0.4)
			return false
	# antes de apagarse le ensena el signo un segundo, y ya. Si no lo vio, se repite; hasta que lo ve aparece la llave
	if not _senal:
		_s_tele.volume_db = -16.0
		t = 0.0
		var visto := 0.0
		while t < 0.4 + SIGNO:
			await juego.cuadro()
			var dt := get_process_delta_time()
			t += dt
			casa.foco_tele.light_energy = randf_range(0.55, 0.95)
			m.set_shader_parameter("marca", 1.0 if t > 0.4 else 0.0)
			m.set_shader_parameter("nieve", lerpf(0.6, 0.10, smoothstep(0.0, 0.4, t)))
			if t > 0.4 and _ve_tele(true):
				visto += dt
		if visto < SIGNO * 0.7:
			m.set_shader_parameter("marca", 0.0)
			_acerca(68.0, 0.4)
			return false
		_pon_senal()
	_s_tele.volume_db = -80.0
	juego.tocar("clic", 2, casa.tele_imagen.global_position)
	casa.tele_imagen.visible = false
	casa.foco_tele.light_energy = 0.0
	return true


## La misma senal queda en el mueble donde esta la llave. Si toco en el bano, ademas la tina tiene sangre.
func _pon_senal() -> void:
	if _senal:
		return
	_senal = true
	var c := casa.cuartos
	c.sortea_llave()
	c.senal.visible = true
	c.llave.visible = true
	if c.llave_en != "taza":
		if not juego.bano._bano_falta.has("sangre"):
			juego.bano._bano_falta.append("sangre")
		return
	c.sangre.visible = true
	if juego.bano._cortina == 1:
		juego.bano._cortina = 0
		c.cortina.scale.z = 1.0


## Ya tiene la llave: en cuanto se aleja y deja de verla, la marca ya no esta.
func _borra_senal() -> void:
	var s := casa.cuartos.senal
	while jugador.position.distance_to(s.global_position) < 2.6 or jugador.ve(s.global_position, 0.45):
		await juego.cuadro()
	s.visible = false


## Se queda todo callado y oscuro. La luz del pasillo se muere, y alguien viene.
func _tras_la_tele() -> void:
	_tele = 2
	juego.puede_cosas["tele"] = true
	_s_tele.queue_free()
	_acerca(68.0, 1.2)
	await juego.esperar(2.5)
	juego._lamp = 0.0
	for f: float in [0.1, 0.9, 0.0, 0.6, 0.15, 1.0]:
		jugador.parpadeo = f
		await juego.esperar(0.10)
	juego.peligro._peligro(Vector3(0, 0.3, -14.5))


## Hace un ruido para que voltee y espera a que vea hacia alla. Si no voltea, lo repite.
func _que_voltee(punto: Vector3, sonido: String, veces: int) -> void:
	for i in veces:
		juego.tocar(sonido, 2, punto)
		await juego.esperar(1.35)
		var falta := 2.4
		while falta > 0.0:
			if jugador.ve(punto, 0.72):
				return
			await juego.cuadro()
			falta -= get_process_delta_time()


## La puerta de ese cuarto se abre sola. No hay nadie.
func _puerta_sola() -> void:
	var p: Dictionary = casa.puertas["249"]
	var hoja := Vector3(-1.17, 1.1, -7.5)
	var paciencia := 5.0
	# mientras no la ve, ya estaba cerrada
	while p.abierta and paciencia > 0.0:
		if not jugador.ve(hoja, 0.40) and not p.mueve and jugador.position.x < -2.4:
			p.abierta = false
			p.nodo.rotation.y = deg_to_rad(Casa.PUERTAS["249"][1])
			juego.tocar("cierra2", 4, hoja, 4.0)
		await juego.cuadro()
		paciencia -= get_process_delta_time()
	await juego.esperar(2.6)
	var m := casa.manija("249")
	if p.abierta:
		# no dejo de verla: entonces se cierra enfrente de el
		juego.manos._rechina("249", false, "rechina_mucho", 2)
		await juego.esperar(2.5)
		juego.tocar("cierra2", 4, m, 4.0)
	else:
		# se oye la manija; espera a que voltee
		await _que_voltee(m, "manija_lenta", 3)
		juego.manos._rechina("249", true, "rechina_mucho", 2)
	casa.huellas_salen.visible = true
	juego._miedo_meta = 0.7
	var espera := 13.0
	while espera > 0.0 and jugador.position.x < -1.3:
		await juego.cuadro()
		espera -= get_process_delta_time()
	await juego.esperar(0.8)
	_prende_tele()
