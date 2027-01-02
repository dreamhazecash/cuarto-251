class_name Bano
extends Parte
## El 247: la cortina, la sangre, el agua y el espejo.

const CORTINA := Vector3(4.56, 1.2, -6.8)
const TINA := Vector3(4.96, 0.47, -6.8)
const REGADERA := Vector3(4.96, 1.6, -7.5)
const LLAVE_TINA := Vector3(4.96, 0.98, -7.78)
const LLAVE_LAVABO := Vector3(2.95, 1.00, -7.74)
const SE_CALLA := 20.0    # si la deja abierta y se va, a los cuantos segundos se cierra

var _agua: AudioStreamPlayer3D
var _agua_abre: AudioStreamPlayer3D
var _agua_lavabo: AudioStreamPlayer3D
var _lavabo_abre: AudioStreamPlayer3D
var _gira := false       # las llaves se estan moviendo
var _gira_lavabo := false
var _cortina := 0        # 0 abierta, 1 cerrada, 2 ya paso
var _vio_abierta := false
var _vio_cerrada := false
var _bano := ""          # lo que va a encontrar en el bano: "", cortina, sangre, agua, espejo, ya
var _bano_falta: Array = ["agua"]  # lo que sigue, en orden. Lo que no vio, se queda aqui
var _t_bano := 0.0       # cuanto lleva adentro
var _t_visto := 0.0
var _azote := false      # la puerta del bano lo espera
var _atorada := false
static var _cae_espejo := true  # una partida si y otra no, hasta que pase de nivel
var _t_jadeo := 0.0
var _sangre_hoy := false  # la tina tiene sangre, y ahi no se puede esconder


## La primera vez la regadera se abre sola. Despues, una cosa distinta en cada visita hasta que se acaben.
## Solo no pasa nada si acaba de haber un susto. Lo que no alcanzo a ver no cuenta: se queda para la otra.
func _revisa_bano(dt: float) -> void:
	var c := casa.cuartos
	var adentro := juego._dentro == "247"
	var p := jugador.position
	var lejos := p.distance_to(Vector3(1.0, 0, -6.4))
	if _sangre_hoy:
		if not adentro and lejos > 3.2 and not juego.evento and not _ve_tina():
			_sangre_hoy = false
			c.sangre.visible = false
		return
	if juego.sala._senal and c.llave_en == "taza":
		# lo de la llave va solo. Cuando ya la tiene y se va, el bano queda como si nada
		if not c.llave.visible and not adentro and lejos > 3.2 and not juego.evento and not _ve_tina() and not jugador.ve(c.senal.global_position, 0.45):
			juego.sala._senal = false
			c.senal.visible = false
			c.sangre.visible = false
		return
	if adentro:
		_t_bano += dt
		if _cortina == 0 and jugador.ve(CORTINA, 0.6):
			_vio_abierta = true
		if _bano in ["cortina", "sangre"]:
			_t_visto = _t_visto + dt if juego.peligro._luz_prendida() and jugador.ve(CORTINA if _bano == "cortina" else TINA, 0.72) else 0.0
			if _t_visto > 0.4:
				_vio_cerrada = _vio_cerrada or _bano == "cortina"
				_ya_vio_bano()
				juego.sustos._paso_susto(false)
		elif _bano == "agua" and _t_bano > 2.5 and _puede_bano():
			_abrir_agua()
		elif _bano == "espejo" and _t_bano > 2.5 and _puede_bano():
			_espera_espejo(dt)
	else:
		_t_bano = 0.0
		_t_visto = 0.0
		if (_bano == "ya" or (lejos > 5.0 and _bano in ["cortina", "sangre"])) and not _ve_tina():
			# lo que no vio vuelve a estar como antes, y ya sera otro dia
			if _bano == "cortina":
				_cortina = 0
				c.cortina.scale.z = 1.0
			c.sangre.visible = false
			_bano = ""
	if _bano != "" or lejos > (9.0 if adentro else 3.2) or _azote or _bano_falta.is_empty() or not _puede_bano():
		return
	for que: String in _bano_falta:
		# la cortina y la sangre se ponen cuando no esta viendo
		if que in ["cortina", "sangre"] and (adentro or _ve_tina() or _cortina == 1 or (que == "cortina" and not _vio_abierta)):
			continue
		_bano = que
		if que == "sangre":
			c.sangre.visible = true
		elif que == "cortina":
			_cierra_cortina()
		return


func _puede_bano() -> bool:
	return juego.etapa == "libre" and not juego.evento and not juego.huyendo and not jugador.escondido and not casa.cuartos.chorro.visible and juego._t_libre - juego.sustos._susto_fue > 45.0


func _ya_vio_bano() -> void:
	_bano_falta.erase(_bano)
	_bano = "ya"


## Alcanza a ver la tina, desde adentro o por la puerta abierta.
func _ve_tina() -> bool:
	if not casa.cuartos.bano.visible:
		return false
	var o := jugador.camara.global_position
	for q: Vector3 in [CORTINA, TINA, CORTINA + Vector3(0, 0, 0.8), CORTINA - Vector3(0, 0, 0.8)]:
		if not jugador.ve(q, 0.45):
			continue
		if o.x > 1.2:
			if juego._dentro == "247":
				return true
			continue
		var z := lerpf(o.z, q.z, (1.17 - o.x) / (q.x - o.x))
		if z < -5.85 and z > -6.98:
			return true
	return false


func _cierra_cortina() -> void:
	_cortina = 1
	casa.cuartos.cortina.scale.z = Cuartos.CORTINA_CERRADA


## Mientras mas se acerca, mas miedo.
func _cerca_cortina(dt: float) -> void:
	if _azote and not juego.evento and juego._dentro == "247":
		var p: Dictionary = casa.puertas["247"]
		if p.abierta and not p.mueve and jugador.position.x < 2.75 and jugador.position.x > 2.2 and jugador.ve(Vector3(1.17, 1.1, -6.42), 0.6):
			_azota_bano()
		return
	if _cortina != 1 or juego.evento:
		return
	var antes := juego._tension
	if juego._dentro == "247":
		juego._tension = clampf(1.0 - (absf(jugador.position.x - 4.56) - 0.75) / 2.2, 0.0, 1.0)
	else:
		juego._tension = 0.0
	if juego._tension > 0.0:
		juego._miedo_meta = 0.25 + 0.70 * juego._tension
		juego.sustos._espera_sustos(30.0)
		_t_jadeo -= dt
		if juego._tension > 0.3 and _t_jadeo <= 0.0:
			_t_jadeo = 3.55
			juego.tocar("respira_rapido", lerpf(-24.0, -7.0, juego._tension))
	elif antes > 0.0:
		juego._miedo_meta = 0.2


## Se abre despacito... y no hay nada.
func _abre_cortina() -> void:
	juego.evento = true
	_cortina = 2
	juego._tension = 1.0
	juego._miedo_meta = 1.0
	jugador.quieto = true
	create_tween().tween_property(jugador, "susto", 1.0, 1.2)
	juego.tocar("respira_rapido", -5)
	await juego.esperar(2.2)
	juego.tocar("cortina", 2, Vector3(4.56, 1.9, -6.8))
	var t := create_tween()
	for k: float in [2.30, 2.24, 2.02, 1.96, 1.70, 1.62, 1.34, 1.28, 1.0]:
		t.tween_property(casa.cuartos.cortina, "scale:z", k, randf_range(0.42, 0.58)).set_trans(Tween.TRANS_SINE)
	await juego.esperar(1.35)
	juego.tocar("respira_rapido", -5)
	await t.finished
	# silencio
	juego._tension = 0.0
	create_tween().tween_property(jugador, "susto", 0.0, 1.0)
	await juego.esperar(1.5)
	juego.tocar("suspiro", -3)
	juego._miedo_meta = 0.12
	jugador.quieto = false
	await juego.esperar(3.0)
	juego.evento = false
	juego.sustos._paso_susto(true)
	_azote = true  # el portazo es el remate de este mismo susto


## Justo cuando ya se iba.
func _azota_bano() -> void:
	_azote = false
	_atorada = true
	juego.sustos._paso_susto(true)
	juego._ruido_en = juego._t_libre
	juego.tocar("azota_bano", 8, Vector3(1.17, 1.2, -6.42), 5.0)
	casa.mover_puerta("247", false, 0.13)
	await juego.esperar(0.12)
	jugador.susto = 1.0
	create_tween().tween_property(jugador, "susto", 0.0, 0.8)
	juego._miedo_meta = 0.8
	await juego.esperar(5.0)
	if not juego.evento:
		juego._miedo_meta = 0.12


## Se abre sola: las llaves giran y nadie las toca. Corre hasta que el la cierre.
## Si se va sin verla, no cuenta. Si ya la vio y se va lejos, al rato se calla.
func _abrir_agua() -> void:
	_bano = "abre"
	juego.sustos._espera_sustos(20.0)
	juego.tocar("tuberia", 0, REGADERA)
	await juego.esperar(0.8)
	if casa.cuartos.chorro.visible or _gira:
		_bano = "agua"  # la acaba de abrir el; sera otro dia
		return
	_gira = true
	casa.cuartos.gira_llaves(casa.cuartos.llaves_tina, true)
	juego.tocar("regadera_llave", 0, LLAVE_TINA)  # chilla la llave
	await juego.esperar(0.62)
	_gira = false
	_sale_agua()
	juego._miedo_meta = 0.5
	var visto := 0.0
	var lejos := 0.0
	while casa.cuartos.chorro.visible:
		await juego.cuadro()
		var dt := get_process_delta_time()
		if juego._dentro == "247" and juego.peligro._luz_prendida() and jugador.ve(REGADERA - Vector3(0, 0.4, 0), 0.66):
			visto += dt
		lejos = lejos + dt if _se_fue_del_bano() else 0.0
		if lejos > (SE_CALLA if visto > 0.5 else 1.0) or _se_acabo():
			break
	if visto > 0.5 or not casa.cuartos.chorro.visible:
		_bano = "agua"
		_ya_vio_bano()
		juego.sustos._paso_susto(false)
	else:
		_bano = "ya"
	_cerrar_agua()


func _se_fue_del_bano() -> bool:
	return juego._dentro != "247" and jugador.position.distance_to(Vector3(1.0, 0, -6.4)) > 3.0


## En el final no se oye nada de la casa.
func _se_acabo() -> bool:
	return juego.etapa in ["cierre", "fin", "recarga"]


func _sale_agua() -> void:
	casa.cuartos.chorro.visible = true
	juego._ruido_en = juego._t_libre
	# primero el golpe del chorro, y ya luego el agua corriendo
	_agua_abre = _golpe_agua("regadera_abre", REGADERA, -1.0)
	_agua = _suena_agua("regadera", REGADERA, -1.0, 1.3)


func _golpe_agua(n: String, donde: Vector3, db: float) -> AudioStreamPlayer3D:
	var a := juego._sonido3(n, donde, db)
	a.finished.connect(a.queue_free)
	a.play()
	return a


## El agua no empieza ni se acaba de golpe.
func _suena_agua(n: String, donde: Vector3, db: float, entra := 0.0) -> AudioStreamPlayer3D:
	var a := juego._sonido3(n, donde, -60.0, 3.0)
	a.stream.loop = true
	a.play(randf() * 3.0)
	a.create_tween().tween_method(func(k: float) -> void: a.volume_db = db + linear_to_db(maxf(0.001, sin(k * PI / 2))), 0.0, 1.0, 0.25 + entra).set_delay(entra)
	return a


func _calla_agua(a: AudioStreamPlayer3D) -> void:
	var t := a.create_tween()
	t.tween_property(a, "volume_db", -40.0, 0.45).set_ease(Tween.EASE_IN)
	t.tween_callback(a.queue_free)


func _cerrar_agua() -> void:
	if not casa.cuartos.chorro.visible:
		return
	casa.cuartos.chorro.visible = false
	casa.cuartos.gira_llaves(casa.cuartos.llaves_tina, false, 0.4)
	if not _se_acabo():
		juego.tocar("llave_agua", -4, LLAVE_TINA)
		juego.tocar("regadera_cierra", -1, REGADERA)  # escurre
	_calla_agua(_agua)
	if is_instance_valid(_agua_abre):
		_calla_agua(_agua_abre)
	if not juego.evento:
		juego._miedo_meta = 0.2


## Luka abre o cierra la regadera.
func _llave_regadera() -> void:
	if _gira:
		return
	if casa.cuartos.chorro.visible:
		_cerrar_agua()
		return
	_gira = true
	casa.cuartos.gira_llaves(casa.cuartos.llaves_tina, true)
	juego.tocar("regadera_llave", 0, LLAVE_TINA)
	await juego.esperar(0.62)
	_gira = false
	_sale_agua()
	var lejos := 0.0
	while casa.cuartos.chorro.visible and lejos < SE_CALLA and not _se_acabo():
		await juego.cuadro()
		lejos = lejos + get_process_delta_time() if _se_fue_del_bano() else 0.0
	_cerrar_agua()


## Y la del lavabo.
func _llave_lavabo() -> void:
	var c := casa.cuartos
	if _gira_lavabo:
		return
	_gira_lavabo = true
	juego.tocar("llave_agua", -6, LLAVE_LAVABO, 3.0, 1.12)
	if c.chorrito.visible:
		_cerrar_lavabo()
		await juego.esperar(0.4)
		_gira_lavabo = false
		return
	c.gira_llaves(c.llaves_lavabo, true, 0.45)
	await juego.esperar(0.4)
	_gira_lavabo = false
	c.chorrito.visible = true
	_lavabo_abre = _golpe_agua("lavabo_abre", LLAVE_LAVABO, -7.0)
	_agua_lavabo = _suena_agua("lavabo", LLAVE_LAVABO, -7.0, 0.4)
	var lejos := 0.0
	while c.chorrito.visible and lejos < SE_CALLA and not _se_acabo():
		await juego.cuadro()
		lejos = lejos + get_process_delta_time() if _se_fue_del_bano() else 0.0
	if c.chorrito.visible:
		_cerrar_lavabo()


func _cerrar_lavabo() -> void:
	casa.cuartos.gira_llaves(casa.cuartos.llaves_lavabo, false, 0.4)
	casa.cuartos.chorrito.visible = false
	if not _se_acabo():
		juego.tocar("lavabo_cierra", -7, LLAVE_LAVABO)
	_calla_agua(_agua_lavabo)
	if is_instance_valid(_lavabo_abre):
		_calla_agua(_lavabo_abre)


## Se cae hasta que este viendo hacia el espejo. Si no voltea, truena tantito.
func _espera_espejo(dt: float) -> void:
	var e := casa.cuartos.espejo.global_position
	var bien := juego.peligro._luz_prendida() and jugador.camara.global_position.distance_to(e) < 3.6 and jugador.ve(e, 0.74)
	_t_visto = _t_visto + dt if bien else 0.0
	if _t_visto > 0.35:
		_ya_vio_bano()
		_espejo()
		return
	if _t_bano > 6.0 and juego._t_libre - juego._ruido_en > 6.0:
		juego._ruido_en = juego._t_libre
		juego.tocar("cerrada1", -9, e, 2.5, 1.5)


func _espejo() -> void:
	juego.evento = true
	await casa.cuartos.tirar_espejo()
	juego.tocar("vidrio", 4, Vector3(2.95, 0.3, -7.2), 5.0)
	juego._miedo_meta = 0.8
	await juego.esperar(2.6)
	juego.tocar("lamento", 0, Vector3(2.95, 1.2, -9.4), 4.0)
	await juego.esperar(12.0)
	juego._miedo_meta = 0.2
	juego.evento = false
	juego.sustos._paso_susto(true)
