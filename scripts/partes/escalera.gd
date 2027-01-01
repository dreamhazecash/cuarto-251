class_name Escalera
extends Parte
## El oso en su escalon y el techo que se abre.

const LA_V := 3  # el escalon donde va, contando desde cero

var _t_llama := 0.0


## Solo se queda en el de la V. En cualquier otro se cae y rueda hasta abajo.
func _sienta_oso(i: int) -> void:
	juego.evento = true
	var o := casa.oso
	jugador.lleva("")
	o.reparent(casa)
	o.position = Vector3(0.05, (i + 1) * 0.24, -12.92 - i * 0.3)
	o.rotation = Vector3.ZERO
	o.visible = true
	juego.tocar("papel_suena", -10)
	if i != LA_V:
		await juego.esperar(0.9)
		await _rueda_oso(i)
		juego.evento = false
		juego._ruido_en = juego._t_libre
		return
	juego.puede_cosas["oso_puesto"] = true
	if juego.puede_cosas.has("tele"):
		_abre_arriba()
		return
	# falta lo del radio y la tele: lo llama mas fuerte, hasta el pasillo
	await juego.esperar(1.6)
	juego.tocar("tabla", 5, Vector3(0, 2.6, -15.4), 6.0)
	await juego.esperar(1.2)
	if juego.sala._tele == 1:
		juego.sala._estatica_tele()
	elif not juego.radio_listo:
		juego.estatica.max_distance = 0.0
		juego.estatica.unit_size = 4.0
		juego.estatica.volume_db = 6.0
	juego.evento = false


func _rueda_oso(i: int) -> void:
	var o := casa.oso
	var t := create_tween()
	t.tween_property(o, "rotation:x", 0.55, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for j in range(i, -1, -1):
		var giro := 0.55 + (i - j + 1) * 1.45
		t.tween_property(o, "position:z", -12.92 - (j - 1) * 0.3 + (0.12 if j == 0 else 0.0), 0.21)
		t.parallel().tween_property(o, "position:y", j * 0.24 + 0.10, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(o, "rotation:x", giro, 0.21)
		t.tween_callback(func() -> void: juego.tocar("paso_luka%d" % (1 + j % 3), -4, o.global_position, 2.5, 0.72))
	t.tween_property(o, "rotation", Vector3(-PI / 2, 0.7, 0), 0.16)
	t.parallel().tween_property(o, "position", Vector3(0.14, 0.085, -12.42), 0.16)
	await t.finished
	juego.tocar("papel_suena", -12, o.global_position)


## Ya sento al oso y ya vio la tele, pero no estaba ahi: lo llama, y se abre cuando este viendo.
func _espera_arriba(dt: float) -> void:
	if not juego.puede_cosas.has("oso_puesto") or not juego.puede_cosas.has("tele") or juego.puede_cosas.has("arriba"):
		return
	if juego.evento or juego.huyendo or jugador.escondido or not jugador.activo or controles.nota or juego._t_libre - juego.sustos._susto_fue < 5.0:
		return
	juego.sustos._espera_sustos(15.0)
	if jugador.position.z < -9.8 and absf(jugador.position.x) < 1.0 and jugador.ve(Vector3(0, 1.3, -14.0), 0.85):
		_abre_arriba()
		return
	_t_llama -= dt
	if _t_llama <= 0.0:
		_t_llama = 11.0
		juego.tocar("tabla", 7, Vector3(0, 1.4, -14.0), 7.0)


func _abre_arriba() -> void:
	juego.evento = true
	juego.puede_cosas["arriba"] = true
	await juego.esperar(2.8)
	juego._miedo_meta = 0.7
	# alguien baja de donde no hay nada
	for i in 6:
		juego.tocar("paso_lejos%d" % (1 + i % 3), -4 + i, Vector3(0, 4.2, -17.0 + i * 0.35), 4.0)
		await juego.esperar(0.85)
	await juego.fundir(1.0, 0.06)  # un parpadeo de Luka
	juego.tocar("azota_final", 5, Vector3(0, 3.2, -15.7), 5.0)
	casa.abrir_techo()
	await juego.esperar(0.9)
	await juego.fundir(0.0, 0.5)
	await juego.esperar(3.0)
	juego.tocar("susurro", 3, Vector3(0, 3.4, -15.5), 4.0)
	await juego.esperar(3.5)
	jugador.activo = false
	controles.visibles = false
	juego.velo.set_shader_parameter("negro", 1.0)
	juego.etapa = "cierre"
	juego._miedo_meta = 0.0
	await juego.esperar(1.6)
	juego.tocar("golpe", -2)
	Bano._cae_espejo = true
	juego.titulo.text = "Cuarto 251"
	juego.pie.text = "Falta el piso de arriba.\nToca para jugar otra vez"
	juego.titulo.modulate.a = 1.0
	await juego.esperar(2.5)
	create_tween().tween_property(juego.pie, "modulate:a", 0.8, 1.0)
	juego.etapa = "fin"
	controles.jugando = false
