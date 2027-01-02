class_name Manos
extends Parte
## Lo que se puede tocar, agarrar, abrir y poner.

## manija, su tono, cuanto rechina y que tan fuerte
const SUENA := {
	"246": ["manija2", 0.94, "rechina_251", 0.0],
	"249": ["manija1", 1.0, "rechina_mucho", -1.0],
	"247": ["manija2", 1.07, "rechina_menos", -4.0],
	"245": ["manija1", 0.94, "rechina_poco1", -6.0],
	"248": ["manija2", 1.0, "rechina_poco2", -6.0],
	"250": ["manija1", 1.06, "rechina_poco3", -6.0],
}

var _lugar := {}         # donde estaba cada cosa antes de que la agarrara
var _en_bolsa := false   # la llave: se la guarda y le quedan libres las manos
var _dijo_mama := false
var _t_asco := 0.0
var _jalones_246 := 0
var _sin_tapa := false
var _tapa_mueve := false
var _taza_mueve := false


## La puerta se mueve tantito, pero no abre.
func _sacude(p: Node3D, cerrada: float, veces := 2) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	for i in veces:
		t.tween_property(p, "rotation:y", cerrada + deg_to_rad(1.5 - 0.3 * i), 0.08)
		t.tween_property(p, "rotation:y", cerrada, 0.08)


## Todo lo que se puede tocar ahora: [nombre, punto, tamano en metros, que tan lejos alcanza]
func tocables() -> Array:
	var l := []
	if not jugador.activo or jugador.escondido or jugador.quieto or juego.vacio._desatada:
		return l
	if juego.etapa in ["corre", "linterna"]:
		return l
	var con_luz := jugador.luz.visible  # lo que se agarra, a oscuras no se ve
	_escondites(l)
	for k: String in casa.puertas:
		l.append(["puerta " + k, casa.manija(k), 0.09, 1.7])
	if juego.huyendo:
		return l  # si hay que correr, lo demas no estorba
	l.append(["entrada", Vector3(0.39, 1.03, 0.94), 0.09, 1.7])
	var c := casa.cuartos
	if c.oficina.visible:
		for i in 6:
			l.append(["cajon %d" % i, c.cajones[i].to_global(Vector3(0.05, 0.01, 0)), 0.20, 2.2])
		for i in 4:
			l.append(["archivo %d" % i, c.archivos[i].to_global(Vector3(0, 0.02, 0.04)), 0.20, 2.2])
	if c.bano.visible:
		_taza(l, con_luz)
		l.append(["lavabo", Bano.LLAVE_LAVABO, 0.20, 1.8])
		l.append(["lavabo", Bano.LLAVE_LAVABO - Vector3(0, 0.14, -0.12), 0.18, 1.8])
		if juego.bano._cortina != 1:
			l.append(["agua", Bano.LLAVE_TINA, 0.20, 2.0])
	for i in c.gavetas.size():
		l.append(["gaveta %d" % i, c.gavetas[i].nodo.to_global(Vector3(0.05, 0, 0)), 0.20, 2.2])
	if juego.etapa == "buscar_linterna" and c.linterna_a_la_vista():
		l.append(["linterna", c.linterna.global_position, 0.14, 2.1])
	if c.llave.visible and con_luz and c.llave_a_la_vista():
		l.append(["llave", c.llave.global_position, 0.13, 2.1])
	if casa.antena.visible and con_luz:
		l.append(["antena", casa.antena.to_global(Vector3(0, 0, -0.15)), 0.24, 2.4])
	if not juego.radio_listo and not juego.evento:
		l.append(["radio", casa.radio.global_position + Vector3(0, 0.16, 0), 0.22, 1.9])
	if c.nota.visible and con_luz:
		l.append(["nota", c.nota.get_child(0).global_position, 0.17, 1.8])
	# el oso siempre esta ahi, pero no lo deja agarrar hasta que lee el acertijo
	if juego.vacio.mecedora_fase == 2 and casa.oso.visible and jugador.en_mano != "oso" and not juego.evento and not juego.puede_cosas.has("oso_puesto"):
		l.append(["oso", casa.oso.global_position + Vector3(0, 0.14, 0), 0.16, 2.0])
	if jugador.en_mano == "oso" and not juego.evento:
		for i in 12:
			for x: float in [-0.66, -0.22, 0.22, 0.66]:
				l.append(["escalon %d" % i, Vector3(x, i * 0.24 + 0.17, -12.80 - i * 0.3), 0.17, 2.5])
	return l


## La taza del bano: el deposito, la tapa y el asiento, cada uno por su lado. A veces la llave esta en el deposito.
func _taza(l: Array, con_luz: bool) -> void:
	var c := casa.cuartos
	var t := Cuartos.BISAGRA
	if _tapa_mueve or _taza_mueve:
		return
	if _sin_tapa and c.llave.visible and c.llave_en == "taza" and con_luz:
		l.append(["llave", c.llave.global_position, 0.11, 1.8])
	else:
		l.append(["tapa", Cuartos.TAPA + Vector3(0, 0.03, 0.05), 0.20, 1.8])
	if not c.tapa_arriba:
		l.append(["tapa", Cuartos.TAPA + Vector3(0, -0.14, 0.10), 0.20, 1.8])
	# con la del deposito encima no se levanta nada: primero la regresa
	var abajo := "tapa" if _sin_tapa else ("asiento" if c.tapa_arriba else "tapa_taza")
	l.append([abajo, t + Vector3(0, 0.02, 0.21), 0.21, 1.8])
	l.append([abajo, t + Vector3(0, -0.19, 0.30), 0.18, 1.8])
	if c.tapa_arriba and not _sin_tapa:
		l.append(["asiento" if c.asiento_arriba else "tapa_taza", t + Vector3(0, 0.25, 0.02), 0.18, 1.8])


## Los muebles donde cabe. Cuenta tocarlos de cualquier parte, y si hay que correr, desde mas lejos.
func _escondites(l: Array) -> void:
	var lejos := 3.1 if juego.huyendo else 2.4
	var c := casa.cuartos
	# a la cama se mete tocando el piso de abajo. Arriba estan el oso y lo demas
	var j := jugador.position
	l.append(["esconde cama", Vector3(clampf(j.x, 3.42, 5.2), 0.15, clampf(j.z, -3.85, -2.85)), 0.30, lejos])
	for h: Node3D in [casa.hoja_izq, casa.hoja_der]:
		for y: float in [0.45, 1.08, 1.70]:
			l.append(["esconde ropero", h.to_global(Vector3(0, y, 0.36 if h == casa.hoja_izq else -0.36)), 0.36, lejos])
	for y: float in [0.60, 1.40]:
		l.append(["esconde ropero", Vector3(4.66, y, -10.2), 0.40, lejos])
	if c.bano.visible and juego.bano._cortina == 1 and not juego.evento:
		for z: float in [-7.3, -6.8, -6.3]:
			l.append(["cortina", Vector3(4.52, 1.15, z), 0.42, 1.9])
	elif c.bano.visible:
		# con sangre no se mete
		var tina := "sangre" if c.sangre.visible else "esconde tina"
		for z: float in [-7.35, -6.85, -6.35]:
			l.append([tina, Vector3(4.60, 0.42, z), 0.32, lejos])
		for y: float in [0.85, 1.35]:
			l.append([tina, Vector3(4.56, y, -6.10), 0.34, lejos])
	if c.oficina.visible:
		# del lado del hueco. Del otro lado le da la vuelta
		var q := Cuartos.ESCRITORIO
		if jugador.position.x < q.x - 0.25:
			l.append(["esconde escritorio", q + Vector3(-0.30, 0.34, 0), 0.30, lejos])
			if juego.huyendo:
				for z: float in [-0.57, 0.0, 0.57]:
					l.append(["esconde escritorio", q + Vector3(-0.38, 0.62, z), 0.34, lejos])
		else:
			for z: float in [-0.55, 0.0, 0.55]:
				l.append(["esconde escritorio", q + Vector3(0.38, 0.45, z), 0.32, lejos])
			l.append(["esconde escritorio", q + Vector3(0, 0.45, 0.88), 0.34, lejos])


func _toco(donde: Vector2) -> void:
	if juego.escondites._metido:
		juego.escondites._salir()
		return
	var cam := jugador.camara
	var mejor := 1.0
	var que := ""
	var punto := Vector3.ZERO
	for t: Array in tocables():
		var p: Vector3 = t[1]
		var d := cam.global_position.distance_to(p)
		var abajo: bool = t[0] == "esconde cama"
		if d > t[3] or (cam.is_position_behind(p) and not abajo):
			continue
		var r := cam.unproject_position(p).distance_to(cam.unproject_position(p + cam.global_basis.x * t[2]))
		var f: float = donde.distance_to(cam.unproject_position(p)) / (clampf(r * 1.5, 76.0, 340.0) if juego.huyendo else clampf(r, 56.0, 260.0))
		if abajo:
			f = _bajo_la_cama(donde)
		elif t[0] in ["llave", "antena", "nota", "linterna"]:
			f *= 0.65  # lo de adentro gana sobre el cajon
		elif t[0] == "escalon %d" % Escalera.LA_V:
			f *= 0.72  # la V: por si el dedo cae en la orilla
		if f >= mejor:
			continue
		# que no haya una pared en medio
		var rayo := PhysicsRayQueryParameters3D.create(cam.global_position, p, 0xFFFFFFFF, [jugador.get_rid()])
		var pega := get_world_3d().direct_space_state.intersect_ray(rayo)
		if not t[0].begins_with("escalon ") and not pega.is_empty() and pega.position.distance_to(p) > 0.45:
			continue
		mejor = f
		que = t[0]
		punto = p
	if que != "":
		usar(que, punto)


## Si el dedo cayo en el piso de abajo de la cama. 0.3: justo ahi. 1 o mas: no.
func _bajo_la_cama(donde: Vector2) -> float:
	var o := jugador.camara.project_ray_origin(donde)
	var n := jugador.camara.project_ray_normal(donde)
	if n.y >= 0.0:
		return 9.0
	# donde pega en el piso, y a que altura pasa por la orilla de la cama
	var q := o - n * (o.y / n.y)
	var fuera := Vector2(maxf(maxf(3.36 - q.x, q.x - 5.36), 0.0), maxf(maxf(-3.90 - q.z, q.z + 2.80), 0.0)).length()
	var f := 0.3 + fuera / (0.60 if juego.huyendo else 0.30)
	if fuera == 0.0:
		# por donde entra: la orilla de la cama tapa lo demas
		var entra := 0.0
		if o.z > -2.80:
			entra = maxf(entra, (-2.80 - o.z) / n.z)
		elif o.z < -3.90:
			entra = maxf(entra, (-3.90 - o.z) / n.z)
		if o.x < 3.36:
			entra = maxf(entra, (3.36 - o.x) / n.x)
		f = 0.3 + maxf(0.0, o.y + n.y * entra - 0.38) / (0.24 if juego.huyendo else 0.15)
	return f


func usar(que: String, punto: Vector3) -> void:
	if que.begins_with("puerta "):
		_puerta(que.trim_prefix("puerta "))
	elif que.begins_with("esconde "):
		juego.escondites._esconderse(que.trim_prefix("esconde "))
	elif que.begins_with("cajon "):
		_cajon(int(que.trim_prefix("cajon ")))
	elif que.begins_with("archivo "):
		_archivo(int(que.trim_prefix("archivo ")))
	elif que.begins_with("gaveta "):
		_gaveta(int(que.trim_prefix("gaveta ")))
	elif que.begins_with("escalon "):
		juego.escalera._sienta_oso(int(que.trim_prefix("escalon ")))
	else:
		match que:
			"sangre":
				if not jugador.escondido and _t_asco <= 0.0:
					_t_asco = 2.0
					juego.tocar("respira_luka", -3)
					jugador.susto = 0.35
					create_tween().tween_property(jugador, "susto", 0.0, 0.6)
			"entrada":
				juego.sustos._puerta_entrada(punto)
			"linterna":
				juego.llegada._agarrar_linterna()
			"antena", "oso":
				_agarrar(que)
			"tapa":
				_mueve_tapa()
			"tapa_taza", "asiento":
				_mueve_taza(que)
			"llave":
				_guarda_llave()
			"radio":
				if jugador.en_mano == "antena":
					_poner()
				else:
					juego.sala._tocar_radio()
			"agua":
				juego.bano._llave_regadera()
			"lavabo":
				juego.bano._llave_lavabo()
			"cortina":
				juego.bano._abre_cortina()
			"nota":
				juego.vacio._leer_nota()


## La puerta se mueve al paso de su rechinido.
func _rechina(k: String, abrir: bool, sonido: String, db: float) -> void:
	juego.tocar(sonido, db, casa.manija(k), 3.0, Ritmo.R[sonido][2])
	casa.mover_puerta(k, abrir, 0.0, sonido)


func _puerta(k: String) -> void:
	var d: Dictionary = casa.puertas[k]
	if d.mueve:
		return
	var m := casa.manija(k)
	var u: Array = SUENA[k]
	if k == "248" and juego.vacio._sin_cama:
		juego.tocar("cerrada%d" % randi_range(1, 4), 0, m)
		_sacude(d.nodo, PI / 2)
		return
	if k == "246" and juego.vacio._encerrado:
		juego.tocar("cerrada%d" % randi_range(1, 4), 0, m)
		_sacude(d.nodo, -PI / 2)
		return
	if k == "246" and not juego.puede_cosas.has("246"):
		if not _en_bolsa:
			_jalones_246 += 1
			juego.tocar("cerrada%d" % (1 + _jalones_246 % 4), 0, m)
			_sacude(d.nodo, -PI / 2, 1)
			if not _dijo_mama:
				_dijo_mama = true
				await juego.esperar(1.4)
				juego.tocar("luka_mama", 0)
			return
		juego.puede_cosas["246"] = true
		_en_bolsa = false
		juego.tocar("metal", -6, m)
		await juego.esperar(0.6)
	if k == "247" and not d.abierta and (juego.bano._azote or juego.bano._atorada):
		if juego.bano._azote or not juego.puede_cosas.has("jalo_247"):
			# parece cerrada, pero no
			juego.bano._azote = false
			juego.bano._atorada = true
			juego.puede_cosas["jalo_247"] = true
			juego.tocar("cerrada3", 2, m)
			_sacude(d.nodo, PI / 2)
			return
		juego.bano._atorada = false
	if d.abierta:
		# la cierra el: normal, bajito
		casa.mover_puerta(k, false, 0.9)
		if k in ["246", "249", "247"]:
			juego.tocar("rechina_cierra", -9 if k != "247" else -15, m)
		await juego.esperar(0.78)
		juego.tocar("cierra1" if k in ["246", "249", "245"] else "cierra2", -8, m, 3.0, u[1])
	else:
		juego.tocar(u[0], -1, m, 3.0, u[1])
		await juego.esperar(0.36)
		_rechina(k, true, u[2], u[3])


func _cajon(i: int) -> void:
	var c := casa.cuartos
	juego.tocar("cajon", -6, c.cajones[i].global_position)
	c.mover_cajon(i)


func _gaveta(i: int) -> void:
	var c := casa.cuartos
	juego.tocar("cajon", -6, c.gavetas[i].nodo.global_position, 3.0, 1.08 if i == 0 else 0.94)
	c.mover_gaveta(i)


func _archivo(i: int) -> void:
	var c := casa.cuartos
	juego.tocar("cajon", -4, c.archivos[i].global_position, 3.0, 0.86)
	c.mover_archivo(i)


## El deposito de la taza: adentro, en el agua, esta la llave.
func _mueve_tapa() -> void:
	_tapa_mueve = true
	_sin_tapa = not _sin_tapa
	juego.puede_cosas["tapa"] = true
	juego._ruido_en = juego._t_libre
	juego.tocar("tapa", 0, Cuartos.TAPA)
	casa.cuartos.mueve_tapa(_sin_tapa)
	await juego.esperar(1.0)
	_tapa_mueve = false


## Levanta o baja nada mas esa pieza.
func _mueve_taza(cual: String) -> void:
	var c := casa.cuartos
	_taza_mueve = true
	juego._ruido_en = juego._t_libre
	var s := c.mueve_taza(cual)
	var arriba := c.tapa_arriba if cual == "tapa_taza" else c.asiento_arriba
	await juego.esperar(s - 0.02)
	juego.tocar("taza_sube" if arriba else "taza_baja", -6 if arriba else -1, Cuartos.BISAGRA, 3.0, 1.0 if cual == "tapa_taza" else 0.88)
	await juego.esperar(0.16)
	_taza_mueve = false


## La llave no se carga: va a la bolsa del pantalon.
func _guarda_llave() -> void:
	casa.cuartos.llave.visible = false
	_en_bolsa = true
	juego.puede_cosas["llave"] = true
	juego.tocar("metal", -9, null, 3.0, 1.25)
	controles.guarda("llave")
	await juego.esperar(0.45)
	juego.tocar("papel_suena", -17, null, 3.0, 0.72)
	await juego.esperar(0.12)
	juego.tocar("metal", -19, null, 3.0, 1.45)
	var en_bano := casa.cuartos.llave_en == "taza"
	if en_bano:
		juego.bano._bano_falta.erase("sangre")
	else:
		juego.sala._borra_senal()
	var toca := Bano._cae_espejo
	Bano._cae_espejo = not Bano._cae_espejo
	if not toca:
		return
	if not en_bano:
		juego.bano._bano_falta.append("espejo")
	elif juego.evento or juego.huyendo:
		juego.bano._bano_falta.push_front("espejo")
	else:
		juego.bano._espejo()


## Una sola cosa a la vez: si ya traia algo, lo deja en ese lugar.
func _agarrar(que: String) -> void:
	var nodos := {"antena": casa.antena, "oso": casa.oso}
	var n: Node3D = nodos[que]
	var p := n.global_position
	if not _lugar.has(que):
		_lugar[que] = [n.get_parent(), n.transform]
	n.visible = false
	var traia := jugador.en_mano
	if traia != "":
		var v: Node3D = nodos[traia]
		v.reparent(n.get_parent())
		v.global_position = p + Vector3(0, 0.01, 0)
		v.visible = true
	jugador.lleva(que)
	juego.tocar("metal", -12) if que != "oso" else juego.tocar("papel_suena", -14)
	if que == "antena" and not juego.puede_cosas.has("antena"):
		juego.puede_cosas["antena"] = true
		await juego.esperar(2.2)
		juego.tocar("rechina_poco1", 2, Vector3(-0.9, 1.0, -7.5))
		juego.sustos._espera_sustos(45.0)
		juego._miedo_meta = 0.28
		while jugador.position.x > 1.9 and jugador.ve(casa.silla.global_position, 0.3):
			await juego.cuadro()
		if not juego.evento:
			# mientras no ve, la casa cambia
			casa.silla.position = Vector3(-0.58, 0, -4.9)
			casa.silla.rotation.y = 0.35
			casa.cuadro_que_falta.visible = false


func _boton_luz() -> void:
	if not jugador.activo or not jugador.tiene_linterna:
		return
	if juego.falla:
		juego.tocar("clic", -8)  # no prende
		return
	jugador.linterna(not jugador.linterna_on)
	controles.linterna_on = jugador.linterna_on
	juego.tocar("clic", -8)


func _poner() -> void:
	juego.evento = true
	juego.radio_listo = true
	juego.tocar("metal", -4, casa.radio.global_position)
	casa.antena_puesta.visible = true
	casa.tocon.visible = false
	jugador.lleva("")
	juego.estatica.stop()
	# primero busca la senal
	var donde := casa.radio.global_position + Vector3(0, 0.2, 0)
	juego._miedo_meta = 0.35
	juego.tocar("radio_busca", 2, donde, 4.0)
	var va := 0.10
	for i in 41:
		casa.radio_prendido(randf_range(0.12, 0.55))
		# brinca de un lado a otro; al final ya nada mas anda cerca
		if i % 3 == 0:
			var lejos := lerpf(0.060, 0.016, i / 40.0)
			va = lerpf(0.125, 0.165, i / 40.0) + lejos * (1.0 if i % 2 == 0 else -1.0) * randf_range(0.6, 1.0)
			juego.sala._aguja(va, 0.26)
		else:
			juego.sala._aguja(va + randf_range(-0.007, 0.007), 0.12)
		await juego.esperar(0.30)
	# y encima de los ultimos tronidos entra la voz
	juego.tocar("radio_mama", 2, casa.radio.global_position + Vector3(0, 0.2, 0), 4.0)
	juego._miedo_meta = 0.45
	var luz := create_tween()
	luz.tween_method(casa.radio_prendido, 0.0, 1.0, 1.4)
	juego.sala._aguja(0.165, 0.5)
	await juego.esperar(8.4)
	casa.pantalla_tele.emission_energy_multiplier = 0.35
	await juego.esperar(0.12)
	casa.pantalla_tele.emission_energy_multiplier = 0.0
	await juego.esperar(3.76)
	# se corta de golpe, a media palabra
	juego.tocar("clic", 0, casa.radio.global_position)
	casa.radio_prendido(0.0)
	juego.sala._puerta_sola()
