class_name Sustos
extends Parte
## Cuando toca un susto y cual: toquidos, tormenta, lo que cruza el pasillo. Y la ayuda si se atora.

const CALMA_INICIO := 75.0
const SIN_NADA := 165.0   # nunca pasa mas tiempo que este sin que se oiga o se vea algo
const ENTE_TARDE := 125.0 # desde aqui, lo que cruza el pasillo va primero
const AYUDA := 360.0

# un solo reloj para todos los sustos: si pasa uno, los demas esperan
var _susto_en := CALMA_INICIO  # antes de esta hora no pasa nada
var _suelto_en := 0.0    # los que no dependen de donde este esperan un poco mas
var _algo_en := 0.0      # cuando paso lo ultimo, aunque fuera chico
var _susto_fue := -99.0  # cuando fue el ultimo susto
var _sueltos: Array = [] # toquido, busca
var _buscas := 0         # cuantas veces mas lo van a buscar, ademas de las de la historia
var _sustos := 0         # cuantos van
var _otro_cuarto := true # ya fue a otro cuarto desde el ultimo
var _cuarto_susto := ""
var _t_llave := 0.0      # cuanto lleva buscando la llave
var _toca_llave := 120.0
var _t_nota := 0.0       # cuanto lleva sin resolver el acertijo
var _ayuda_en := AYUDA
var _jalones := 0
var _t_rayo := 12.0
var _ente := 0           # 0 falta, 1 ya trono la tabla, 2 ya paso
var _ente_turno := 0     # cuantos sustos tienen que pasar antes
var _ente_viendo := 0.0
var _t_ente := 0.0


## Paso uno. Los demas esperan, cada vez un rato distinto, y a que Luka vaya a otro cuarto.
func _paso_susto(fuerte: bool) -> void:
	_sustos += 1
	_susto_fue = juego._t_libre
	_espera_sustos(randf_range(120.0, 150.0) if fuerte else randf_range(60.0, 90.0))
	_otro_cuarto = false
	_cuarto_susto = _donde()


## Algo paso: nada de sustos en estos segundos.
func _espera_sustos(s: float) -> void:
	_algo_en = juego._t_libre
	_susto_en = maxf(_susto_en, juego._t_libre + s)
	_suelto_en = minf(_susto_en + randf_range(5.0, 40.0), juego._t_libre + SIN_NADA)


func _puede_susto() -> bool:
	return juego.etapa == "libre" and not juego.evento and not juego.huyendo and (_otro_cuarto or juego._t_libre - _algo_en > 100.0) and juego._t_libre >= _susto_en


## En que cuarto anda. Vacio si es el pasillo.
func _donde() -> String:
	var p := jugador.position
	if p.x > 1.4:
		return "248" if p.z > -4.8 else ("247" if p.z > -8.0 else "250")
	if p.x < -1.45:
		return "246" if p.z > -4.9 else ("249" if p.z > -10.1 else "245")
	return ""


func _reloj_sustos(dt: float) -> void:
	var d := _donde()
	if d != "" and d != _cuarto_susto:
		_otro_cuarto = true
	juego.bano._revisa_bano(dt)
	_espera_ente(dt)
	if not (_puede_susto() and _callado() and (d != "246" or juego.vacio.mecedora_fase == 2)):
		return
	if _ente == 2 and _buscas > 0:
		# despues de lo del pasillo, toca esconderse
		_buscas -= 1
		_sorpresa()
	elif juego._t_libre > _suelto_en:
		# lo del pasillo va primero; si ya paso mucho rato, mientras tanto tocan una puerta
		var falta_ente := _ente == 1 or (_ente == 0 and (_sustos >= _ente_turno or juego._t_libre > ENTE_TARDE))
		if falta_ente and juego._t_libre - _algo_en < SIN_NADA:
			return
		if _sueltos.is_empty():
			_sueltos = ["toquido", "busca"]
		if falta_ente or _sueltos.pop_front() == "toquido":
			_paso_susto(false)
			_toquido()
		else:
			_sorpresa()


## Nadie se queda atorado: si tarda mucho con el acertijo, la casa lo llama.
func _ayuda(dt: float) -> void:
	if juego.vacio.mecedora_fase != 2 or juego.puede_cosas.has("oso_puesto"):
		return
	if jugador.en_mano == "oso" and not juego.puede_cosas.has("trae_oso"):
		juego.puede_cosas["trae_oso"] = true
		_ayuda_en = maxf(_ayuda_en, _t_nota + 90.0)
	_t_nota += dt
	if _t_nota < _ayuda_en or not _callado():
		return
	_ayuda_en = _t_nota + 75.0
	juego._ruido_en = juego._t_libre
	if jugador.en_mano == "oso":
		juego.tocar("tabla", 6, Vector3(0, 0.8, -13.4), 7.0)
	else:
		juego.tocar("cama_truena", 6, Vector3(3.7, 0.5, -3.2), 7.0)


## Ya vio la tele y no encuentra la llave: a los 2 minutos tocan desde ese cuarto. No le dice el lugar, nada mas para donde.
func _ayuda_llave(dt: float) -> void:
	var c := casa.cuartos
	if not juego.sala._senal or not c.llave.visible:
		return
	_t_llave += dt
	if _t_llave < _toca_llave or not _callado():
		return
	_toca_llave = _t_llave + 75.0
	juego._ruido_en = juego._t_libre
	var p := c.senal.global_position
	juego.tocar(["toca1", "toca2", "toca3"].pick_random(), 4, Vector3(p.x, 1.1, p.z), 7.0)


## Una sola vez por partida. Primero truena una tabla al fondo del pasillo, para que voltee,
## y no cruza hasta que Luka este viendo y alumbrando hacia alla.
func _espera_ente(dt: float) -> void:
	if _ente == 2:
		return
	var tarde := juego._t_libre > ENTE_TARDE and juego.etapa == "libre" and not juego.evento and not juego.huyendo and juego._t_libre - _susto_fue > 40.0
	var callado := _callado() if _ente == 0 else not juego.evento and jugador.activo and not jugador.escondido and not controles.nota
	if not (_ente == 1 or tarde or (_sustos >= _ente_turno and _puede_susto())) or not callado:
		_ente_viendo = 0.0
		return
	var p := jugador.position
	var en_cuarto := _donde() in ["246", "247", "248"]
	for k: String in ["245", "250"]:
		# esas dos ya estaban abiertas
		var d: Dictionary = casa.puertas[k]
		if not d.abierta and not d.mueve:
			if en_cuarto or (p.z > -8.0 and not jugador.ve(casa.manija(k), 0.45)):
				casa.puerta_ya(k, true)
			return
		if d.mueve:
			return
	var ahi := juego.peligro._luz_prendida() and absf(p.x) < 0.9 and p.z > -7.4 and p.z < -1.9
	if _ente == 0:
		if ahi:
			_ente = 1
			_t_ente = 0.0
			_ente_viendo = 0.0
			juego.tocar("tabla", 7, Vector3(0.3, 0.1, -11.0), 6.0)
		return
	if _t_ente < 5.0 and _t_ente + dt >= 5.0:
		juego.tocar("tabla", 9, Vector3(-0.3, 0.1, -10.6), 6.0, 0.9)
	_t_ente += dt
	if _t_ente > 14.0:
		# no volteo: lo vuelve a intentar mas al rato
		_ente = 0
		juego._ruido_en = juego._t_libre
		return
	_ente_viendo = _ente_viendo + dt if ahi and jugador.ve(Vector3(0, 0.9, -10.8), 0.93) else 0.0
	if _ente_viendo > 0.35 and _t_ente > 1.0:
		_cruza_ente()


func _cruza_ente() -> void:
	_ente = 2
	juego.evento = true
	juego._ruido_en = juego._t_libre
	var e := Ente.new()
	add_child(e)
	juego.tocar("paso_lejos2", 2, Vector3(0, 0.2, -10.8), 5.0)
	await e.cruza(Vector3(-1.75, 0, -11.35), Vector3(1.95, 0, -10.15), 0.55)
	casa.tira_silla()
	await juego.esperar(0.5)
	juego.tocar("silla_cae", 2, casa.silla_250.global_position, 7.0)
	jugador.susto = 0.6
	create_tween().tween_property(jugador, "susto", 0.0, 1.2)
	juego._miedo_meta = 0.6
	await juego.esperar(3.5)
	# silencio. La puerta se queda abierta
	juego._miedo_meta = 0.2
	juego.evento = false
	_paso_susto(true)


## Nadie esta haciendo ruido ni pasa nada.
func _callado() -> bool:
	return not juego.evento and jugador.activo and not jugador.escondido and not controles.nota and juego._t_libre - juego._ruido_en > 9.0


## Alguien toca una puerta. No es peligro: la lampara no falla. Si abre, no hay nadie.
func _toquido() -> void:
	var c := jugador.camara.global_position
	var mejor := ""
	var cerca := 99.0
	for k: String in casa.puertas:
		var m := casa.manija(k)
		var d := c.distance_to(m)
		if not casa.puertas[k].abierta and d > 1.8 and d < cerca and not jugador.ve(m, 0.45):
			mejor = k
			cerca = d
	juego._ruido_en = juego._t_libre
	juego.tocar(["toca1", "toca2", "toca3"].pick_random(), 1, casa.manija(mejor) if mejor != "" else Vector3(0, 1.1, 1.0), 4.0)


## La jala y se mueve, pero algo la detiene del otro lado.
func _puerta_entrada(punto: Vector3) -> void:
	_jalones += 1
	var fuerte := mini(_jalones, 3)
	juego.tocar(["cerrada4", "cerrada_sacude", "cerrada_fuerte"][fuerte - 1], 1, punto)
	juego.manos._sacude(casa.entrada, 0.0, [1, 5, 2][fuerte - 1])


## Muy lejos relampaguea, sin lluvia. Su luz se mete por debajo de la puerta.
func _tormenta(dt: float) -> void:
	_t_rayo -= dt
	if _t_rayo > 0.0:
		return
	var viendo := jugador.position.z > -5.5 and absf(jugador.position.x) < 1.0 and jugador.ve(Vector3(0, 0.1, 0.9), 0.80)
	_t_rayo = randf_range(6.0, 11.0) if viendo else randf_range(14.0, 30.0)
	for f: float in [1.0, 0.25, 0.8, 0.4, 0.15, 0.0]:
		casa.rendija.set_shader_parameter("fuerza", f)
		await juego.esperar(0.07)
	if viendo:
		await juego.esperar(1.6)
		juego.tocar("trueno", -24)


## Sin avisar: la lampara falla y se oyen pasos.
func _sorpresa() -> void:
	juego.evento = true
	for f: float in [0.4, 1.0, 0.1, 0.8, 0.0, 0.5]:
		jugador.parpadeo = f
		await juego.esperar(0.11)
	jugador.parpadeo = 1.0
	# empieza del lado contrario del pasillo
	juego.peligro._peligro(Vector3(0, 0.3, -14.5 if jugador.position.z > -7.5 else -0.2))
