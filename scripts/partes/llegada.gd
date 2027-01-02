class_name Llegada
extends Parte
## La historia de mama, el camino a la casa y el despertar en el 251.


## Cuando ya vio el inicio, o todo empieza de nuevo: parado frente a la puerta por la que ella entro.
func _despierta_251() -> void:
	juego.etapa = "inicio"
	jugador.position = Vector3(0.20, 0, -2.0)
	jugador.rotation.y = PI / 2
	juego._miedo_meta = 0.4
	await juego.esperar(1.6)
	await juego.fundir(0.0, 2.6)
	await juego.esperar(0.5)
	juego.tocar("luka_mami", -1)
	controles.jugando = true
	_suelta()


## Los pasos de ella caen cuando su pie toca el suelo.
func _paso_mama() -> void:
	if juego.mama == null or juego.mama.global_position.x < 30.0:
		return
	var p := juego.mama.global_position
	var a := juego._sonido3("tierra%d" % randi_range(1, 6) if p.z > 2.0 else "paso_luka%d" % randi_range(1, 6), p, -10.0 if p.z > 2.0 else -17.0, 3.0)
	a.pitch_scale = randf_range(0.86, 0.93)
	a.finished.connect(a.queue_free)
	a.play()


## La mama camina adelante de Luka.
func _junto(lado: float, frente: float) -> Vector3:
	var p := jugador.position + Vector3(lado, 0, -frente)
	if p.x > 30.0:
		p.y = 0.45 * smoothstep(2.0, 0.95, p.z)
	return p


## La llegada. De la mama solo se ve la sombra. Nadie trae luz.
func _intro() -> void:
	Juego.intro_vista = true
	juego.etapa = "intro"
	controles.jugando = true
	create_tween().tween_property(juego.titulo, "modulate:a", 0.0, 1.0)
	create_tween().tween_property(juego.pie, "modulate:a", 0.0, 0.6)
	var afuera := Exterior.new()
	afuera.casa = casa
	add_child(afuera)
	afuera.position = Vector3(60, 0, 0)
	afuera.empezar(juego._entorno)
	jugador.guiado = true
	jugador.miedo = 0.1
	jugador.suelo = "tierra"
	jugador.position = Vector3(60.25, 0, 12.5)
	jugador.destino = jugador.position
	jugador.rumbo = 0.0
	juego.mama = Mama.new()
	add_child(juego.mama)
	juego.mama.armar(casa)
	juego.mama.position = _junto(-0.62, 0.74)
	juego.mama.pisa.connect(_paso_mama)
	afuera.mama = juego.mama
	afuera.jugador = jugador
	# va de la mano de ella
	var manitas := Manitas.new()
	add_child(manitas)
	manitas.armar(juego.mama, jugador)
	afuera._tono(Exterior.CIELO)
	# negro. Lo ultimo que le dijo, y luego nada
	await juego.esperar(0.6)
	juego.tocar("no_me_sueltes", 1)
	await juego.esperar(10.3)
	juego.viento = juego._sonido("viento", -45, true)
	juego.viento.play()
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).tween_property(juego.viento, "volume_db", -2.0, 4.5)
	await juego.esperar(2.2)
	# lo primero que ve es su mano. Luego levanta la vista: ella lo lleva hacia la casa
	controles.solo_mirar = true
	jugador._libre = Vector2(0.20, -0.28)
	juego.fundir(0.0, 3.0)
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(jugador, "_libre", Vector2(0.0, 0.035), 2.6).set_delay(3.0)
	jugador.paso_guiado = 1.10
	jugador.destino = Vector3(60.25, 0, 2.5)
	var t0 := 0.0
	var hecho := false
	while jugador.position.z > 0.86:
		await juego.cuadro()
		t0 += get_process_delta_time()
		var z := jugador.position.z
		juego.mama.position = _junto(-0.62, 0.74)
		if not hecho and t0 > 6.4:
			hecho = true
			afuera.relampago()  # muy lejos, sin ruido
		if z <= 2.55:
			jugador.destino = Vector3(60.32, 0.45, 0.8)
	jugador.destino = jugador.position
	# le suelta la mano y se adelanta; se hace a un lado, que se vea la puerta
	await juego.esperar(0.5)
	manitas.soltar()
	await juego.esperar(0.35)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2(0, 0.12), 1.2)
	await juego.mama.ir(Vector3(59.64, 0.45, -1.28), 1.7)
	await juego.esperar(0.3)
	# ella toca. Nadie contesta
	create_tween().tween_property(juego.viento, "volume_db", -9.0, 2.5)
	juego.mama.tocar_puerta()
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 0.10, 2.0)
	await juego.esperar(0.45)
	juego.tocar("toca1", 3, Vector3(60, 1.6, -1.8), 5.0)
	await juego.esperar(4.2)
	# se abre sola, despacio. No hay nadie
	juego.tocar("puerta_casa", 3, Vector3(59.6, 1.5, -1.8), 5.0)
	afuera.abrir()
	await juego.esperar(4.9)
	jugador.paso_guiado = 0.95
	juego.mama.ir(Vector3(59.95, 0.45, -3.3), 2.6)
	# lo negro se la traga
	create_tween().tween_method(func(f: float) -> void: juego.mama.pinta("fuerza", f), 0.07, 0.0, 1.6)
	await juego.esperar(0.9)
	jugador.destino = Vector3(60.12, 0.45, -1.3)
	await juego.esperar(0.8)
	await juego.fundir(1.0, 0.9)
	jugador.suelo = ""
	# adentro
	afuera.terminar()
	juego.viento.stream = load("res://arte/sonidos/viento_dentro.ogg")
	juego.viento.stream.loop = true
	juego.viento.volume_db = -10.0
	juego.viento.play()
	juego.mama.pinta("orilla", Color(0.75, 0.48, 0.26))
	juego.mama.pinta("fuerza", 0.07)
	juego.mama.pinta("niebla", Vector3.ZERO)
	controles.solo_mirar = false  # aqui adentro todo es pelicula
	jugador._libre = Vector2(0, 0.10)
	jugador.position = Vector3(0.45, 0, 0.45)
	jugador.destino = jugador.position
	juego.mama.quieta()
	juego.mama.position = _junto(-0.40, 1.20)
	juego._lamp = 0.0
	await juego.esperar(1.2)
	juego.fundir(0.0, 1.0)
	# aparecen poco a poco, con apenas luz
	var sube := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	sube.tween_property(juego, "_lamp", 0.45, 4.5)
	await sube.finished
	await juego.esperar(0.6)
	# se cierra sola. No se azota, pero se oye bien claro
	juego.tocar("cierra1", 5, Vector3(0, 1.2, 1.4), 5.0)
	juego.viento.stop()  # y se acaba todo ruido
	juego._miedo_meta = 0.4
	for f: float in [0.2, 1.0, 0.3, 0.8]:
		juego._lamp = f
		await juego.esperar(0.08)
	juego._lamp = 1.0
	await juego.esperar(1.6)
	jugador.paso_guiado = 0.8
	# va atras de ella y se queda a su espalda, viendola para arriba
	jugador.destino = Vector3(0.68, 0, -1.25)
	juego.mama.ir(Vector3(-0.50, 0, -1.44), 2.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 1.27, 2.3)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2(0, 0.17), 2.3)
	await juego.esperar(1.2)
	juego.mama.ver(Vector3(-1.4, 0, -1.44), 0.9)
	await juego.esperar(1.1)
	# agarra la manija y abre. No toca, no dice nada
	juego.mama.agarrar_manija()
	await juego.esperar(0.55)
	juego.tocar("manija2", 3, casa.manija("246"), 4.0, 0.94)
	await juego.esperar(0.42)
	juego.tocar("rechina_251", 2, Vector3(-0.9, 1.2, -2.0), 4.0)
	var c := casa.cuartos
	c.aquella_noche(true)
	casa.puerta_251.get_meta("choque").disabled = true
	Ritmo.mueve(casa.puerta_251, deg_to_rad(8), "rechina_251")
	create_tween().set_trans(Tween.TRANS_SINE).tween_method(casa.brillo, 0.0, 1.0, 3.0)
	# entra a ver algo
	await juego.esperar(3.0)
	for i in 8:
		get_tree().create_timer(i * 0.36, false).timeout.connect(juego.tocar.bind("paso_luka%d" % (1 + i % 6), -6 - i, Vector3(-0.4 - i * 0.6, 0.2, -2.0 - i * 0.3), 3.0))
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 1.12, 1.8)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2(0, 0.045), 2.4)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 40.0, 3.6)
	await juego.mama.ir(Vector3(-0.95, 0, -1.98), 0.75)
	var frente := Cuartos.RELOJ + Vector3(0.68, 0, 0.0)
	juego.mama.ver(frente, 0.35)
	var va := juego.mama.create_tween()
	va.tween_property(juego.mama, "global_position", frente, 2.3)
	await va.finished
	# se para frente al reloj y se le queda viendo
	juego.mama.ver(Cuartos.RELOJ, 0.5)
	await juego.esperar(1.3)
	# el va tras ella
	jugador.paso_guiado = 1.9
	jugador.destino = Vector3(-0.02, 0, -1.62)  # hasta aqui no le pega la puerta
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", PI / 2 - 0.10, 0.5)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 68.0, 0.32)
	await juego.esperar(0.30)
	# y la puerta se le cierra de golpe. Sin rechinar
	juego.etapa = "corre"
	controles.solo_mirar = false
	juego._miedo_meta = 0.7
	var hoja := Vector3(-0.9, 1.2, -2.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2.ZERO, 0.25)
	var t := create_tween()
	t.tween_property(casa.puerta_251, "rotation:y", -PI / 2, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	# se azota en su cara
	juego.tocar("azota_251", 3, hoja, 5.0)
	jugador.susto = 1.0
	juego.mama.queue_free()
	juego.mama = null
	casa.brillo(0.0)
	c.aquella_noche(false)
	juego._lamp = 0.35
	create_tween().tween_property(jugador, "susto", 0.0, 0.7)
	await juego.esperar(0.12)
	jugador.destino = Vector3(-0.28, 0, -2.0)
	while jugador.position.distance_to(jugador.destino) > 0.02:
		await juego.cuadro()
	# la jala y no abre
	await juego.esperar(0.35)
	await _jala_251("cerrada_fuerte", 3, 0.75)
	await juego.esperar(0.35)
	juego.tocar("luka_mama_que", 1)     # ¿mama?
	await juego.esperar(1.75)
	await _jala_251("cerrada_sacude", 5, 1.0)
	juego.tocar("luka_mama_grita", 4)   # ¡MAMA!
	juego._lamp = 0.15
	await juego.esperar(0.25)
	juego._lamp = 1.0
	await juego.esperar(2.6)
	juego.manos._dijo_mama = true
	_suelta()


## Jala la puerta con todo. Se sacude, pero no abre.
func _jala_251(sonido: String, veces: int, fuerza: float) -> void:
	juego.tocar(sonido, 3, casa.manija("246"), 3.0)
	juego.manos._sacude(casa.puerta_251, -PI / 2, veces)
	for i in veces:
		jugador.susto = fuerza * (1.0 - 0.12 * i)
		create_tween().tween_property(jugador, "susto", 0.0, 0.16)
		await juego.esperar(0.19)
	await juego.esperar(0.25)


## Ahora si: empieza el juego. Ninguna puerta tiene seguro, menos esa.
func _suelta() -> void:
	jugador.guiado = false
	jugador.camara.rotation.x = jugador._libre.y
	controles.solo_mirar = false
	controles.visibles = true
	jugador.activo = true
	juego._miedo_meta = 0.45
	juego.etapa = "buscar_linterna"


func _agarrar_linterna() -> void:
	juego.etapa = "linterna"
	juego.tocar("metal", -10)
	casa.cuartos.linterna.visible = false
	await juego.esperar(0.5)
	jugador.tiene_linterna = true
	controles.hay_linterna = true
	jugador.linterna(true)
	controles.linterna_on = true
	juego.tocar("clic", -8)
	await juego.esperar(0.8)
	if juego.puede_cosas.has("lampara"):
		# se la habian quitado: todo sigue como iba
		juego.etapa = "libre"
		juego._ruido_en = juego._t_libre
		return
	juego.puede_cosas["lampara"] = true
	_empezar_busqueda()


## La casa queda muda. En un cuarto hay un radio prendido, sin senal.
func _empezar_busqueda() -> void:
	juego.etapa = "libre"
	if not juego.huyendo:
		juego._miedo_meta = 0.2
	if not juego.radio_listo:
		casa.radio_prendido(0.30)
		juego.estatica.volume_db = -4.0
		juego.estatica.play()
	# lo que puede pasar en cualquier lado, en otro orden cada partida
	juego.sustos._sueltos = ["toquido"]
	juego.sustos._buscas = 1 if randf() < 0.5 else 2
	juego.sustos._susto_en = juego._t_libre + Sustos.CALMA_INICIO
	juego.sustos._suelto_en = juego.sustos._susto_en + randf_range(5.0, 25.0)
	juego.sustos._algo_en = juego._t_libre
	# al bano: primero la regadera, y luego una cosa distinta cada vez
	# la sangre sale con el signo, y el espejo con la llave
	var luego := ["cortina"]
	if juego.bano._bano_falta.has("espejo"):
		luego.append("espejo")
	luego.shuffle()
	juego.bano._bano_falta = ["agua"] + luego
