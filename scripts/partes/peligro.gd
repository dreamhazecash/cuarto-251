class_name Peligro
extends Parte
## Cuando lo buscan: la ronda, si lo atrapan, el desmayo y la calma.

const PARA_ESCONDERSE := 15  # segundos. Si no le da tiempo, se desmaya
const RESTO := 0.20

var _origen := Vector3.ZERO
var _fase := ""          # del peligro: "", lejos, cerca, quejidos
var _atrapado := 0
var _mareo_meta := 0.0
var _parpado := 0.0
var _escondida := false  # le acaban de quitar la lampara
var _quejas: Array = []
var _arrastre: AudioStreamPlayer3D
var _lamp_antes := 1.0
var _t_lamp: Tween


func _luz_prendida() -> bool:
	return jugador.linterna_on and jugador.tiene_linterna and not juego.falla


## Lo que anda cerca se come la luz. No vuelve a prender hasta que se va.
func _muere_lampara() -> void:
	if juego.falla:
		return
	juego.falla = true
	if jugador.linterna_on:
		for f: float in [0.7, 0.35, 0.8, 0.2, 0.5, 0.12, 0.25, 0.05]:
			jugador.parpadeo = f
			await juego.esperar(randf_range(0.09, 0.22))
		juego.tocar("clic", -14)
	jugador.parpadeo = 0.0


## Alguien camina hacia Luka. Tiene unos segundos para esconderse. Solo pasa una vez cada peligro.
func _peligro(origen: Vector3, segundos := PARA_ESCONDERSE) -> void:
	juego.evento = true
	if casa.cuartos.sangre.visible and segundos == PARA_ESCONDERSE:
		segundos += 4  # por si primero fue al bano, y ahi no se puede
	_origen = origen
	juego.huyendo = true
	controles.apuro = true
	juego._miedo_meta = 1.0
	var n := 0
	var salvo := false
	while (n < segundos or juego.escondites._metido) and not salvo:
		if juego.escondites._metido:
			var r: String = await _ronda(clampf(n / float(segundos), 0.0, 0.6))
			if r == "salvo":
				salvo = true
			elif r == "cerca":
				break
			n = mini(n + 4, segundos - 8)
			continue
		var k := float(n) / segundos
		_mareo_meta = 0.7 * smoothstep(segundos - 6.0, segundos, n + 1.0)
		var meta := Vector3(clampf(jugador.position.x, -0.6, 0.6), 0.3, jugador.position.z)
		juego.tocar("paso_lejos%d" % (1 + n % 3), lerpf(-8, -2, k), _origen.lerp(meta, k * 0.72), 4.0)
		if n % 7 == 5 and not juego.falla:
			jugador.parpadeo = 0.25
			await juego.esperar(0.12)
			if not juego.falla:
				jugador.parpadeo = 1.0
		await juego.esperar(1.0)
		n += 1
		while juego.escondites._moviendo:
			await juego.cuadro()
	_fase = ""
	if salvo:
		_mareo_meta = 0.0
	else:
		await _lo_atrapan()
	juego.huyendo = false
	controles.apuro = false
	if not Juego.ciclo:
		_calma()


## Espera, pero se fija si Luka sale.
func _aguanta(s: float) -> bool:
	while s > 0.0:
		await juego.cuadro()
		s -= get_process_delta_time()
		if not juego.escondites._metido:
			return false
	return true


func _paso(i: int, db: float, p: Vector3) -> bool:
	juego.tocar("paso_lejos%d" % (1 + i % 3), db, p, 3.5)
	return await _aguanta(1.0)


## Ya esta escondido. Regresa "salvo", "lejos" (salio antes de tiempo) o "cerca" (lo encontraron).
func _ronda(avance: float) -> String:
	var e: Dictionary = Escondites.ESCONDITES[juego.escondites.escondite]
	var lado := signf(e.dentro.x)
	var pasillo := Vector3(0, 0.3, e.z)
	var umbral := Vector3(lado * 0.8, 0.3, e.z)
	_fase = "lejos"
	_muere_lampara()
	if _t_lamp and _t_lamp.is_running():
		_t_lamp.kill()  # todavia no terminaba de prender
	else:
		_lamp_antes = juego._lamp
	_t_lamp = create_tween().set_parallel()
	_t_lamp.tween_property(juego, "_lamp", 0.0, 2.5)
	if juego.escondites.escondite == "cama":
		# todo se apaga, menos una pizca. No se prende nada despues
		casa.resto.visible = true
		_t_lamp.tween_property(casa.resto, "light_energy", RESTO, 2.5)
	var ini := _origen.lerp(pasillo, avance)
	for i in 4:
		if juego.escondites.escondite == "cama" and i >= 2:
			# los pasos se detienen
			if not await _aguanta(1.1):
				return _se_fue("lejos")
		elif not await _paso(i, lerpf(-6, 0, i / 3.0), ini.lerp(pasillo, i / 3.0)):
			return _se_fue("lejos")
	_fase = "cerca"
	var primera := not juego.puede_cosas.has("escondido")
	juego.puede_cosas["escondido"] = true
	if juego.escondites.escondite == "cama":
		# desde abajo de la cama, a oscuras, algo sin forma cruza el pasillo arrastrandose
		if not casa.puertas["248"].abierta:
			juego.tocar("manija_lenta", 2, casa.manija("248"))
			if not await _aguanta(1.3):
				return _se_fue("cerca")
			juego.manos._rechina("248", true, "rechina_mucho", 1)
			if not await _aguanta(3.2):
				return _se_fue("cerca")
		var de: float = e.z + (2.2 if _origen.z > e.z else -2.2)
		var a: float = e.z * 2.0 - de
		_arrastre = juego._sonido3("arrastra", Vector3(0, 0.3, 0), 4, 3.5)
		_arrastre.finished.connect(_arrastre.queue_free)
		_arrastre.reparent(casa.sombra, false)
		_arrastre.play()
		casa.cruza_pasillo(de, a, 8.6)
		if not await _aguanta(7.0):
			return _se_fue("cerca")
		if not await _aguanta(2.6):
			return _se_fue("lejos")
	elif not primera and randf() < 0.45:
		# a veces sigue de largo
		var fin := Vector3(0, 0.3, -0.5 if _origen.z < e.z else -14.0)
		for i in 5:
			if not await _paso(i, lerpf(1, -14, i / 4.0), pasillo.lerp(fin, i / 4.0)):
				return _se_fue("cerca" if i < 2 else "lejos")
	else:
		if not casa.puertas[e.puerta].abierta:
			juego.tocar("manija_lenta", 2, casa.manija(e.puerta))
			if not await _aguanta(1.3):
				return _se_fue("cerca")
			juego.manos._rechina(e.puerta, true, Manos.SUENA[e.puerta][2], Manos.SUENA[e.puerta][3] + 4.0)
			if not await _aguanta(0.9):
				return _se_fue("cerca")
		for i in 3:
			if not await _paso(i, 2.0 + i, umbral.lerp(e.frente, i / 2.0)):
				return _se_fue("cerca")
		# se para enfrente. No se ve nada: solo se oye respirar
		juego.tocar("tabla", -4, e.frente)
		if not await _aguanta(1.6):
			return _se_fue("cerca")
		juego.tocar("respira_afuera", 2, e.frente + Vector3(lado * 0.5, 1.0, 0), 2.0)
		if not await _aguanta(6.0):
			return _se_fue("cerca")
		for i in 4:
			if not await _paso(i, lerpf(0, -14, i / 3.0), umbral.lerp(_origen, i / 3.0)):
				return _se_fue("cerca" if i < 1 else "lejos")
	# quejidos que se van apagando, hasta que no se oye nada
	_fase = "quejidos"
	if _quejas.size() < 3:
		_quejas = ["quejido1", "quejido2", "quejido3", "quejido4", "llanto", "lamento"]
		_quejas.shuffle()
	for i in 3:
		juego._miedo_meta = [0.62, 0.42, 0.22][i]
		var p := Vector3(-lado * 1.5, 1.2, e.z + [-2.0, 3.0, -5.0][i])
		p.z = clampf(p.z, -14.0, -0.5)
		juego.tocar(_quejas.pop_back(), [-1.0, -8.0, -16.0][i], p, 4.0)
		if not await _aguanta([6.0, 5.5, 6.5][i]):
			return _se_fue("salvo")
	juego._miedo_meta = 0.1
	await _aguanta(2.0)
	return _se_fue("salvo")


func _se_fue(como: String) -> String:
	casa.sombra_fuerza(0.0)
	if _t_lamp and _t_lamp.is_running():
		_t_lamp.kill()
	_t_lamp = create_tween().set_parallel()
	_t_lamp.tween_property(juego, "_lamp", _lamp_antes, 2.0)
	_t_lamp.tween_property(casa.resto, "light_energy", 0.0, 2.0)
	_t_lamp.chain().tween_property(casa.resto, "visible", false, 0.0)
	if como != "salvo" and is_instance_valid(_arrastre):
		_arrastre.stop()
		_arrastre.queue_free()
	return como


## No se escondio a tiempo, o salio antes. Corren hacia el y se detienen justo detras.
func _lo_atrapan() -> void:
	while juego.escondites._moviendo:
		await juego.cuadro()
	_atrapado += 1
	jugador.activo = false
	controles._vec = Vector2.ZERO
	await _se_desmaya()
	juego.velo.set_shader_parameter("negro", 1.0)
	jugador.caida = 0.0
	jugador.mareo = 0.0
	_mareo_meta = 0.0
	_parpado = 0.0
	juego._miedo_meta = 0.4
	await juego.esperar(3.4)
	if _atrapado >= 3:
		# otra vez desde el principio
		Juego.ciclo = true
		get_tree().reload_current_scene()
		return
	juego.falla = false
	jugador.parpadeo = 1.0
	if jugador.tiene_linterna and not juego.puede_cosas.has("llave"):
		_le_quitan_la_lampara()
	if _atrapado == 1:
		await _despierta_cama()
	else:
		await _despierta_ropero()


## Si todavia no ha encontrado la llave, se la esconden en otro cuarto. A buscarla otra vez.
func _le_quitan_la_lampara() -> void:
	var c := casa.cuartos
	jugador.tiene_linterna = false
	jugador._saca = 0.0
	controles.hay_linterna = false
	c.cierra_cajones()
	# la segunda vez despierta en el 250: ahi no puede estar
	c._sortea_linterna("250" if _atrapado == 2 else "")
	c.linterna.visible = true
	juego.etapa = "buscar_linterna"
	_escondida = true


## Ya despierto, se oye a lo lejos como cierran el cajon donde la dejaron.
func _cierran_el_cajon() -> void:
	if not _escondida:
		return
	_escondida = false
	await juego.esperar(1.5)
	juego.tocar("cajon", 2, casa.cuartos.linterna.global_position, 9.0, 0.90)


## Se le doblan las rodillas y cae de lado. Alcanza a oir que algo llega junto a el.
func _se_desmaya() -> void:
	var j := jugador
	_mareo_meta = 1.0
	juego._miedo_meta = 0.55
	juego.tocar("respira_luka", -5)
	var t := create_tween()
	t.tween_property(j, "caida", 0.42, 0.8).set_trans(Tween.TRANS_SINE)
	t.tween_property(j, "caida", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	juego.tocar("cierra2", -3, null, 3.0, 0.55)
	juego.tocar("tabla", -9, null, 3.0, 0.8)
	j.susto = 0.9
	create_tween().tween_property(j, "susto", 0.0, 0.5)
	await juego.esperar(0.5)
	await _parpadea(1.0, 0.5)
	await juego.esperar(0.35)
	_muere_lampara()
	_parpadea(0.42, 0.9)
	var atras := j.global_basis.z
	for i in 4:
		juego.tocar("paso_lejos%d" % (1 + i % 3), -3.0 + i * 1.5, j.position + atras * (3.6 - i * 0.9) + Vector3(0, 0.2, 0), 1.3)
		await juego.esperar(0.75)
	await _parpadea(1.0, 0.6)
	await juego.esperar(0.4)
	juego.tocar("respira_afuera", -1, j.position + atras * 0.4 + Vector3(0, 0.5, 0), 0.6)
	await _parpadea(0.62, 0.8)
	await _parpadea(1.0, 1.4)
	await juego.esperar(0.5)


func _parpadea(cuanto: float, tarda: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_parpado", cuanto, tarda)
	await t.finished


## Alguien lo acosto y lo tapo.
func _despierta_cama() -> void:
	var j := jugador
	j.escondido = true
	j.position = Vector3(4.98, 0, -3.35)
	j.centro_escondite = PI / 2
	j.abre_escondite = 0.5
	j.rotation.y = PI / 2
	j.camara.rotation.x = 0.06
	j.camara.position = Vector3(0, 0.95, 0)
	j.linterna(false)
	controles.linterna_on = false
	casa.bulto.visible = true
	casa.mover_puerta("248", false, 0.1)
	juego._dentro = ""
	await juego.fundir(0.0, 3.0)
	juego.tocar("suspiro", -4)
	_cierran_el_cajon()
	j.activo = true
	await juego.esperar(4.0)
	j.activo = false
	juego.tocar("papel_suena", -8)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(casa.bulto, "scale:y", 0.10, 0.9)
	t.tween_property(j, "position", Vector3(4.05, 0, -2.42), 1.5).set_delay(0.3)
	t.tween_property(j.camara, "position", Vector3(0, Jugador.OJOS, 0), 1.3).set_delay(0.3)
	await t.finished
	casa.bulto.visible = false
	casa.bulto.scale.y = 0.25
	j.escondido = false
	if j.tiene_linterna:
		j.linterna(true)
		controles.linterna_on = true
		juego.tocar("clic", -8)
	j.activo = true


## Encerrado a oscuras, y sin lo que traia: eso regreso a su lugar.
func _despierta_ropero() -> void:
	var j := jugador
	var e: Dictionary = Escondites.ESCONDITES["ropero"]
	var traia := j.en_mano
	if traia != "":
		var n: Node3D = {"antena": casa.antena, "oso": casa.oso}[traia]
		n.reparent(juego.manos._lugar[traia][0], false)
		n.transform = juego.manos._lugar[traia][1]
		n.visible = true
		j.lleva("")
	j.escondido = true
	juego.escondites.escondite = "ropero"
	j.position = e.dentro
	j.centro_escondite = e.mira
	j.abre_escondite = e.abre
	j.rotation.y = e.mira
	j.camara.rotation.x = 0.0
	j.camara.position = Vector3(0, e.ojos, 0)
	casa.hoja_izq.rotation.y = deg_to_rad(-4.5)
	casa.hoja_der.rotation.y = deg_to_rad(4.5)
	j.linterna(false)
	controles.linterna_on = false
	casa.mover_puerta("250", false, 0.1)
	juego._dentro = ""
	await juego.fundir(0.0, 2.5)
	juego.tocar("respira_luka", -6)
	_cierran_el_cajon()
	juego.escondites._metido = true
	juego.escondites._t_empuja = 0.0
	j.activo = true


## Ya paso. Si estaba escondido, sale cuando quiera.
func _calma() -> void:
	juego._miedo_meta = 0.12
	juego.falla = false
	jugador.parpadeo = 1.0
	juego.vacio._sin_cama = false
	if juego.vacio.mecedora_fase == 1 and not casa.cuartos.mecedora.visible:
		juego.vacio._silla_sola()
	juego.evento = false
	juego._ruido_en = juego._t_libre
	juego.sustos._paso_susto(true)
