extends Node3D
## Cuarto 251 - pedacito jugable. Aqui va el orden de lo que pasa.

var casa: Casa
var jugador: Jugador
var controles: Controles
var velo: ShaderMaterial
var titulo: Label
var pie: Label
var latido: AudioStreamPlayer
var estatica: AudioStreamPlayer3D

var evento := false      # algo esta pasando; no empieces otra cosa
var huyendo := false     # hay que esconderse
var falla := false       # la linterna no sirve
var radio_listo := false
var entradas := 0        # veces que ha entrado al cuarto vacio
var mecedora_fase := 0   # 0 vacio, 1 paso el susto, 2 leyo la nota
var puede_cosas := {}
var _dentro := ""
var _bolsa: Array = []
var _espejo_roto := false
var _agua: AudioStreamPlayer3D
var _origen := Vector3.ZERO
var _refugiado := false
var etapa := "titulo"
static var intro_vista := false  # al repetir la partida ya no sale
var _entorno: Environment
var lluvia: AudioStreamPlayer
var mama: Mama
var _t_latido := 0.0
var _miedo_meta := 0.12
var _lamp := 1.0
var _puerta_abierta := false
var _t_titulo: Tween
var _t_medir := 0.0
var _cuadros := 0


func _ready() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile"):
		get_viewport().scaling_3d_scale = 0.68
	_ambiente_visual()
	casa = Casa.new()
	add_child(casa)
	jugador = Jugador.new()
	jugador.casa = casa
	var capa := CanvasLayer.new()
	add_child(capa)
	_velo(capa)
	controles = Controles.new()
	capa.add_child(controles)
	jugador.controles = controles
	jugador.tiene_linterna = false
	jugador._saca = 0.0
	controles.hay_linterna = false
	add_child(jugador)
	jugador.position = Vector3(0, 0, 0.35)
	_letras(capa)
	controles.voltear.connect(jugador.mirar)
	controles.toco.connect(_toco)
	controles.cerrar_nota.connect(_cerrar_nota)
	controles.luz.connect(_boton_luz)
	controles.toque.connect(_toque)
	controles.reiniciar.connect(get_tree().reload_current_scene)
	latido = _sonido("latido", -20)
	estatica = _sonido3("estatica", Vector3(-5.4, 0.9, -7.5), -80, 0.9)
	estatica.max_distance = 5.5  # solo se oye al asomarse a ese cuarto
	estatica.stream.loop = true
	_titulo()


# ---------------------------------------------------------------- arranque

func _ambiente_visual() -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.004, 0.005, 0.007)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.36, 0.42, 0.52)
	e.ambient_light_energy = 0.16
	e.fog_enabled = true
	e.fog_light_color = Color(0.030, 0.030, 0.031)
	e.fog_density = 0.085
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.15
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)
	_entorno = e


func _velo(capa: CanvasLayer) -> void:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo = ShaderMaterial.new()
	velo.shader = load("res://scripts/velo.gdshader")
	r.material = velo
	capa.add_child(r)


func _letrero(capa: CanvasLayer, fuente: String, tam: int, arriba: float, abajo: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", load("res://arte/fuentes/" + fuente))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 8)
	l.anchor_right = 1.0
	l.anchor_top = arriba
	l.anchor_bottom = abajo
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.modulate.a = 0.0
	capa.add_child(l)
	return l


func _letras(capa: CanvasLayer) -> void:
	titulo = _letrero(capa, "ReenieBeanie.ttf", 170, 0.18, 0.62)
	pie = _letrero(capa, "PatrickHand-Regular.ttf", 30, 0.62, 0.86)


func _sonido(n: String, db: float, loop := false) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = load("res://arte/sonidos/%s.ogg" % n)
	a.volume_db = db
	if loop:
		a.stream.loop = true
	add_child(a)
	return a


func _sonido3(n: String, pos: Vector3, db: float, cerca := 3.0) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new()
	a.stream = load("res://arte/sonidos/%s.ogg" % n)
	a.volume_db = db
	a.unit_size = cerca
	a.max_db = 6.0
	a.panning_strength = 1.4
	add_child(a)
	a.position = pos
	return a


## Toca un sonido una vez y lo borra al terminar.
func tocar(n: String, db := 0.0, pos = null, cerca := 3.0) -> void:
	var a = _sonido(n, db) if pos == null else _sonido3(n, pos, db, cerca)
	a.finished.connect(a.queue_free)
	a.play()


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


## Un cuadro del juego; si hay pausa, espera.
func cuadro() -> void:
	await get_tree().process_frame
	while get_tree().paused:
		await get_tree().process_frame


func fundir(a: float, s: float) -> void:
	var t := create_tween()
	t.tween_property(velo, "shader_parameter/negro", a, s)
	await t.finished


func _titulo() -> void:
	velo.set_shader_parameter("negro", 1.0)
	titulo.text = "Cuarto 251"
	pie.text = "Ponte audífonos y apaga la luz.\nToca la pantalla para empezar"
	_t_titulo = create_tween()
	_t_titulo.tween_property(titulo, "modulate:a", 1.0, 1.2)
	_t_titulo.tween_property(pie, "modulate:a", 0.8, 0.8)


func _toque() -> void:
	if etapa == "titulo":
		etapa = "inicio"
		_jugar()
	elif etapa == "fin":
		etapa = "recarga"
		get_tree().reload_current_scene()


# ---------------------------------------------------------------- historia

func _jugar() -> void:
	_t_titulo.kill()
	tocar("clic", -6)
	if not intro_vista:
		await _intro()
		return
	var t := create_tween().set_parallel()
	t.tween_property(titulo, "modulate:a", 0.0, 1.0)
	t.tween_property(pie, "modulate:a", 0.0, 0.6)
	await esperar(1.6)
	tocar("luka_mama", -2)
	await esperar(1.2)
	await fundir(0.0, 2.6)
	controles.visibles = true
	jugador.activo = true
	etapa = "buscar_linterna"
	casa.numero_puerta(casa.puerta_251, "246")
	_prende_piso()


## La mama camina junto a Luka, un paso adelante.
func _junto(lado: float, frente: float) -> Vector3:
	var p := jugador.position + Vector3(lado, 0, -frente)
	if p.x > 30.0:
		p.y = 0.45 * smoothstep(2.0, 0.95, p.z)
	return p


## La llegada. De la mama solo se ve la sombra. Nadie trae luz.
func _intro() -> void:
	intro_vista = true
	etapa = "intro"
	create_tween().tween_property(titulo, "modulate:a", 0.0, 1.0)
	create_tween().tween_property(pie, "modulate:a", 0.0, 0.6)
	var afuera := Exterior.new()
	afuera.casa = casa
	add_child(afuera)
	afuera.position = Vector3(60, 0, 0)
	afuera.empezar(_entorno)
	lluvia = _sonido("lluvia", -40, true)
	lluvia.play()
	create_tween().tween_property(lluvia, "volume_db", -9.0, 2.0)
	jugador.guiado = true
	jugador.manos_juntas.visible = true
	jugador.miedo = 0.1
	jugador.position = Vector3(60.25, 0, 12.5)
	jugador.destino = jugador.position
	jugador.rumbo = 0.0
	mama = Mama.new()
	add_child(mama)
	mama.armar(casa)
	mama.agarre = jugador.manos_juntas
	mama.position = _junto(-0.50, 0.92)
	await esperar(1.0)
	tocar("motor", -5)
	await esperar(4.6)
	tocar("puertas_carro", -4)
	await esperar(1.9)
	tocar("mama_ven", 0)
	await esperar(1.6)
	# caminan de la mano hacia la casa
	controles.solo_mirar = true
	jugador._libre.y = 0.12
	fundir(0.0, 2.2)
	jugador.destino = Vector3(60.25, 0, 2.5)
	var t0 := 0.0
	var hecho := 0
	while jugador.position.z > -0.55:
		await cuadro()
		t0 += get_process_delta_time()
		var z := jugador.position.z
		mama.position = _junto(lerpf(-0.36, -0.50, smoothstep(1.0, 5.0, z)), 0.92)
		if hecho == 0 and t0 > 2.4:
			hecho = 1
			afuera.relampago()
		elif hecho == 1 and t0 > 3.1:
			hecho = 2
			tocar("trueno", -3)
		elif hecho == 2 and t0 > 4.7:
			hecho = 3
			tocar("mama_mano", -1)
		elif hecho == 3 and t0 > 6.6:
			hecho = 4
			tocar("rechinido", -5, Vector3(60, 1.5, -1.5), 8.0)
			afuera.abrir()
		elif hecho == 4 and z <= 2.0:
			hecho = 5
			afuera.relampago()
		if z <= 2.55:
			jugador.destino = Vector3(60.2, 0.45, 0.8)
		if z <= 0.85:
			jugador.destino = Vector3(60.15, 0.45, -0.6)
	jugador.destino = Vector3(60.12, 0.45, -1.3)
	fundir(1.0, 0.9)
	while velo.get_shader_parameter("negro") < 0.999:
		await cuadro()
		mama.position = _junto(-0.36, 0.92)
	# adentro
	afuera.terminar()
	lluvia.stream = load("res://arte/sonidos/lluvia_dentro.ogg")
	lluvia.stream.loop = true
	lluvia.volume_db = -12.0
	lluvia.play()
	mama.material.set_shader_parameter("orilla", Color(0.75, 0.48, 0.26))
	mama.material.set_shader_parameter("fuerza", 0.07)
	jugador._libre = Vector2.ZERO
	jugador.position = Vector3(0.45, 0, 0.45)
	jugador.destino = jugador.position
	mama.position = _junto(-0.42, 0.95)
	await esperar(0.7)
	tocar("mama_hola", 0)
	await fundir(0.0, 1.4)
	await esperar(0.9)
	tocar("portazo", 0, Vector3(0, 1.2, 1.4), 5.0)
	lluvia.stop()  # se cierra la puerta y se acaba todo ruido
	_miedo_meta = 0.4
	for f: float in [0.2, 1.0, 0.3, 0.8]:
		_lamp = f
		await esperar(0.08)
	_lamp = 1.0
	await esperar(1.6)
	jugador.paso_guiado = 0.8
	jugador.destino = Vector3(0.62, 0, -0.55)
	mama.ir(Vector3(-0.05, 0, -1.40), 1.5)
	await esperar(1.4)
	tocar("toquidos", 0, Vector3(-1.1, 1.2, -2.0), 4.0)
	await esperar(0.35)
	mama.ver(Vector3(-1.0, 0, -2.0), 0.9)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 0.72, 1.8)
	await esperar(1.7)
	tocar("rechinido", -2, Vector3(-0.9, 1.2, -2.0), 4.0)
	casa.brillo(0.02)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(casa.puerta_251, "rotation:y", deg_to_rad(8), 2.4)
	t.tween_method(casa.brillo, 0.02, 1.0, 2.2)
	await esperar(2.6)
	# lo suelta y entra
	tocar("mama_quieto", 1)
	await esperar(3.4)
	jugador.bajar_mano()
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(mama, "suelta", 1.0, 1.5)
	await esperar(1.3)
	for i in 5:
		get_tree().create_timer(i * 0.55, false).timeout.connect(tocar.bind("paso_luka%d" % (1 + i % 3), -4 - i * 2, Vector3(-0.4 - i * 0.4, 0.2, -1.8), 3.0))
	await mama.ir(Vector3(-0.92, 0, -1.93), 1.4)
	mama.ver(Vector3(-2.55, 0, -3.4), 0.9)
	mama.ir(Vector3(-1.95, 0, -2.82), 2.4)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 0.84, 2.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 50.0, 3.0)
	await esperar(3.1)
	# lo ultimo que ve: ella se detiene, de espaldas, en la luz
	tocar("rechinido", -4, Vector3(-0.9, 1.2, -2.0), 4.0)
	t = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(casa.puerta_251, "rotation:y", deg_to_rad(-38), 1.5)
	await t.finished
	t = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(casa.puerta_251, "rotation:y", -PI / 2, 0.22)
	await t.finished
	mama.queue_free()
	mama = null
	casa.brillo(0.0)
	tocar("portazo", 3, Vector3(-0.9, 1.2, -2.0), 5.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 68.0, 2.2)
	_lamp = 0.25
	_miedo_meta = 0.75
	await esperar(2.4)
	_lamp = 1.0
	tocar("luka_mama", 0)
	await esperar(0.6)
	jugador.guiado = false
	jugador.camara.rotation.x = jugador._libre.y
	controles.solo_mirar = false
	controles.visibles = true
	jugador.activo = true
	etapa = "puerta_251"


func _abrir_251() -> void:
	etapa = "pared"
	jugador.alcanzar(casa.manija("246"))
	tocar("manija", -6, casa.manija("246"))
	await esperar(0.25)
	tocar("rechinido", -2, Vector3(-0.9, 1.2, -2.0), 4.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(casa.puerta_251, "rotation:y", deg_to_rad(8), 1.3)
	await esperar(0.9)
	tocar("golpe", -7)
	await t.finished
	await esperar(1.3)
	_puerta_abierta = true
	_prende_piso()
	etapa = "buscar_linterna"


## Una linterna tirada se prende sola, mas adentro del pasillo.
func _prende_piso() -> void:
	tocar("clic", 0, casa.linterna_piso.global_position, 5.0)
	for f: float in [0.6, 0.0, 0.9, 0.2, 1.0]:
		casa.prende_piso(f)
		await esperar(0.09)


func _agarrar_linterna() -> void:
	jugador.alcanzar(casa.linterna_piso.global_position)
	etapa = "linterna"
	tocar("metal", -10)
	casa.prende_piso(0.0)
	casa.linterna_piso.visible = false
	jugador.tiene_linterna = true
	controles.hay_linterna = true
	await esperar(0.7)
	tocar("clic", -8)
	await esperar(0.8)
	_empezar_busqueda()


## La casa queda muda. En un cuarto hay un radio prendido, sin senal.
func _empezar_busqueda() -> void:
	etapa = "libre"
	_miedo_meta = 0.2
	casa.radio_prendido(0.30)
	estatica.volume_db = -4.0
	estatica.play()


func _process(dt: float) -> void:
	jugador.miedo = move_toward(jugador.miedo, _miedo_meta, dt * 0.35)
	velo.set_shader_parameter("orilla", 0.72 + 0.6 * jugador.miedo)
	if (huyendo or jugador.escondido) and jugador.miedo > 0.3:
		_t_latido -= dt
		if _t_latido <= 0.0:
			_t_latido = lerpf(1.15, 0.52, jugador.miedo)
			latido.volume_db = lerpf(-22, -5, jugador.miedo)
			latido.play()
	var ti := Time.get_ticks_msec() * 0.001
	var chis := 1.0 if sin(ti * 2.3) + sin(ti * 5.1) + sin(ti * 11.7) > -1.9 else 0.35
	casa.lampara_fuerza(_lamp * chis)
	_cuidar_velocidad(dt)
	_revisar()


## En celulares, si va lento baja un poco la nitidez para que no se trabe.
func _cuidar_velocidad(dt: float) -> void:
	if not (OS.has_feature("web") or OS.has_feature("mobile")) or not jugador.activo:
		return
	_t_medir += dt
	_cuadros += 1
	if _t_medir < 2.0:
		return
	var fps := _cuadros / _t_medir
	_t_medir = 0.0
	_cuadros = 0
	var v := get_viewport()
	if fps < 26.0 and v.scaling_3d_scale > 0.46:
		v.scaling_3d_scale -= 0.08


func _revisar() -> void:
	var p := jugador.position
	if _puerta_abierta and not jugador.ve(Vector3(-0.98, 1.1, -2.0), 0.35):
		# deja de verla y ya no es el 251
		_puerta_abierta = false
		casa.puerta_251.rotation.y = -PI / 2
		casa.numero_puerta(casa.puerta_251, "246")
	if etapa == "puerta_251" and p.z < -2.9:
		_puerta_abierta = true
		etapa = "buscar_linterna"
		_prende_piso()
	if etapa in ["titulo", "intro"]:
		return
	# las puertas solo estorban cuando ya no le pegan a Luka
	for k: String in casa.puertas:
		var d: Dictionary = casa.puertas[k]
		var f: CollisionShape3D = d.nodo.get_meta("choque")
		if f.disabled and not d.mueve:
			var q: Vector3 = d.nodo.to_local(p)
			if absf(q.z) > 0.27 or q.x > 1.25 or q.x < -0.28:
				f.set_deferred("disabled", false)
	# en que cuarto esta
	var antes := _dentro
	if absf(p.x) < 0.95:
		_dentro = ""
	elif p.x > 1.4 and p.z < -5.7 and p.z > -7.95:
		_dentro = "247"
	elif p.x < -1.45 and p.z > -4.9:
		_dentro = "246"
	elif p.x < -1.45 and p.z < -10.1:
		_dentro = "245"
	if _dentro != antes:
		if _dentro == "246":
			_entra_vacio()
		elif antes == "246":
			_sale_vacio()
		elif _dentro == "247":
			_entra_bano()
	for k: String in ["245", "246", "247"]:
		var d: Dictionary = casa.puertas[k]
		casa.ver_cuarto(k, d.abierta or d.mueve or _dentro == k)


# ---------------------------------------------------------------- tocar las cosas

## Todo lo que se puede tocar ahora: [nombre, punto, tamano en metros, que tan lejos alcanza]
func tocables() -> Array:
	var l := []
	if not jugador.activo or jugador.escondido:
		return l
	if etapa == "puerta_251":
		return [["251", casa.manija("246"), 0.10, 1.7]]
	if etapa in ["pared", "linterna"]:
		return l
	for k: String in casa.puertas:
		if not (k == "246" and _puerta_abierta):
			l.append(["puerta " + k, casa.manija(k), 0.09, 1.7])
	l.append(["entrada", Vector3(0.39, 1.03, 0.94), 0.09, 1.7])
	if etapa == "buscar_linterna":
		l.append(["linterna", casa.linterna_piso.global_position, 0.12, 1.75])
		return l
	var c := casa.cuartos
	if casa.antena.visible:
		l.append(["antena", casa.antena.to_global(Vector3(0, 0, -0.15)), 0.20, 1.9])
	if not radio_listo and not evento:
		l.append(["radio", casa.radio.global_position + Vector3(0, 0.16, 0), 0.22, 1.9])
	for h: Node3D in [casa.hoja_izq, casa.hoja_der]:
		l.append(["ropero", h.to_global(Vector3(0, 1.05, 0.33 if h == casa.hoja_izq else -0.33)), 0.34, 1.9])
	if c.oficina.visible:
		for i in 6:
			l.append(["cajon %d" % i, c.cajones[i].to_global(Vector3(0.03, 0, 0)), 0.11, 1.75])
		if c.llave.visible:
			l.append(["llave", c.llave.global_position, 0.09, 1.8])
	if c.chorro.visible:
		l.append(["agua", Vector3(4.96, 0.98, -7.78), 0.20, 2.0])
	if c.nota.visible:
		l.append(["nota", c.nota.get_child(0).global_position, 0.17, 1.8])
	if mecedora_fase == 2 and casa.oso.visible and jugador.en_mano != "oso" and not puede_cosas.has("arriba"):
		l.append(["oso", casa.oso.global_position + Vector3(0, 0.14, 0), 0.16, 2.0])
	if jugador.en_mano == "oso":
		l.append(["escalera", Vector3(0, 0.80, -13.40), 0.55, 2.4])
	return l


func _toco(donde: Vector2) -> void:
	var cam := jugador.camara
	var mejor := 1.0
	var que := ""
	var punto := Vector3.ZERO
	for t: Array in tocables():
		var p: Vector3 = t[1]
		var d := cam.global_position.distance_to(p)
		if d > t[3] or cam.is_position_behind(p):
			continue
		var r := cam.unproject_position(p).distance_to(cam.unproject_position(p + cam.global_basis.x * t[2]))
		var f: float = donde.distance_to(cam.unproject_position(p)) / clampf(r, 44.0, 190.0)
		if t[0] in ["llave", "antena", "nota"]:
			f *= 0.65  # lo de adentro gana sobre el cajon
		if f >= mejor:
			continue
		# que no haya una pared en medio
		var rayo := PhysicsRayQueryParameters3D.create(cam.global_position, p, 0xFFFFFFFF, [jugador.get_rid()])
		var pega := get_world_3d().direct_space_state.intersect_ray(rayo)
		if t[0] != "escalera" and not pega.is_empty() and pega.position.distance_to(p) > 0.45:
			continue
		mejor = f
		que = t[0]
		punto = p
	if que != "":
		usar(que, punto)


func usar(que: String, punto: Vector3) -> void:
	if que == "251":
		_abrir_251()
	elif que.begins_with("puerta "):
		_puerta(que.trim_prefix("puerta "))
	elif que.begins_with("cajon "):
		_cajon(int(que.trim_prefix("cajon ")))
	else:
		match que:
			"entrada":
				jugador.alcanzar(punto)
				tocar("cerrada", -4, punto)
			"linterna":
				_agarrar_linterna()
			"antena", "llave", "oso":
				_agarrar(que)
			"radio":
				if jugador.en_mano == "antena":
					_poner()
				else:
					_tocar_radio()
			"ropero":
				if huyendo:
					_esconderse()
				else:
					jugador.alcanzar(punto)
					tocar("puerta_ropero", -12, punto)
			"agua":
				jugador.alcanzar(punto)
				_cerrar_agua()
			"nota":
				_leer_nota()
			"escalera":
				_poner_oso()


func _puerta(k: String) -> void:
	var d: Dictionary = casa.puertas[k]
	if d.mueve:
		return
	var m := casa.manija(k)
	jugador.alcanzar(m)
	if k == "246" and not puede_cosas.has("246"):
		if jugador.en_mano != "llave":
			tocar("cerrada", -3, m)
			return
		puede_cosas["246"] = true
		jugador.lleva("")
		tocar("metal", -6, m)
		casa.quitar_pared()
		await esperar(0.6)
	if d.abierta:
		casa.mover_puerta(k, false, 0.9)
		await esperar(0.75)
		tocar("cierra", -6, m)
	else:
		tocar("manija", -5, m)
		await esperar(0.2)
		if k in ["246", "249", "245"]:
			tocar("rechinido", -7, m)  # solo algunas rechinan
		casa.mover_puerta(k, true, 1.3)


func _cajon(i: int) -> void:
	var c := casa.cuartos
	jugador.alcanzar(c.cajones[i].global_position)
	tocar("cajon", -6, c.cajones[i].global_position)
	c.mover_cajon(i)
	if i == 5 and not puede_cosas.has("llave"):
		# en el ultimo de hasta abajo
		puede_cosas["llave"] = true
		c.llave.reparent(c.cajones[5])
		c.llave.position = Vector3(-0.15, -0.070, 0.04)
		c.llave.visible = true


## Una sola cosa a la vez: si ya traia algo, lo deja en ese lugar.
func _agarrar(que: String) -> void:
	var nodos := {"antena": casa.antena, "llave": casa.cuartos.llave, "oso": casa.oso}
	var n: Node3D = nodos[que]
	var p := n.global_position
	await jugador.alcanzar(p)
	if not n.visible:
		return
	n.visible = false
	var traia := jugador.en_mano
	if traia != "":
		var v: Node3D = nodos[traia]
		v.reparent(n.get_parent())
		v.global_position = p + Vector3(0, 0.01, 0)
		v.visible = true
	jugador.lleva(que)
	tocar("metal", -12) if que != "oso" else tocar("papel_suena", -14)
	if que == "antena" and not puede_cosas.has("antena"):
		puede_cosas["antena"] = true
		await esperar(2.2)
		tocar("rechinido", -8, Vector3(-0.9, 1.0, -7.5))
		_miedo_meta = 0.28
		while jugador.position.x > 1.9 and jugador.ve(casa.silla.global_position, 0.3):
			await cuadro()
		if not evento:
			# mientras no ve, la casa cambia
			casa.silla.position = Vector3(-0.58, 0, -4.9)
			casa.silla.rotation.y = 0.35
			casa.cuadro_que_falta.visible = false
			_sombra_lejos()


func _boton_luz() -> void:
	if jugador.escondido or not jugador.activo or not jugador.tiene_linterna:
		return
	jugador.linterna(not jugador.linterna_on)
	controles.linterna_on = jugador.linterna_on
	tocar("clic", -8)


var _tocando := false


## Pista: mientras Luka toca el radio, la senal casi entra. Le falta algo.
func _tocar_radio() -> void:
	if _tocando:
		return
	_tocando = true
	jugador.alcanza_a = jugador.camara.to_local(casa.radio.global_position + Vector3(0, 0.1, 0)).limit_length(0.58)
	var t := create_tween()
	t.tween_property(jugador, "alcanza", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	await t.finished
	estatica.volume_db = -26.0
	casa.radio_prendido(0.8)
	tocar("radio_luka", 0, casa.radio.global_position + Vector3(0, 0.2, 0), 3.0)
	await esperar(1.5)
	create_tween().tween_property(jugador, "alcanza", 0.0, 0.5)
	estatica.volume_db = -4.0
	casa.radio_prendido(0.30)
	await esperar(0.8)
	_tocando = false


func _poner() -> void:
	evento = true
	radio_listo = true
	jugador.activo = false
	var t := create_tween()
	t.tween_property(jugador, "estira", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	await t.finished
	tocar("metal", -4, casa.radio.global_position)
	casa.antena_puesta.visible = true
	casa.tocon.visible = false
	jugador.lleva("")
	t = create_tween()
	t.tween_property(jugador, "estira", 0.0, 0.5)
	jugador.activo = true
	estatica.stop()
	tocar("psicofonia", 2, casa.radio.global_position + Vector3(0, 0.2, 0), 4.0)
	_miedo_meta = 0.45
	var luz := create_tween()
	luz.tween_method(casa.radio_prendido, 0.0, 1.0, 1.4)
	create_tween().tween_property(casa.radio.get_node("Aguja"), "position:x", 0.165, 8.0)
	await esperar(5.2)
	casa.pantalla_tele.emission_energy_multiplier = 0.35
	await esperar(0.12)
	casa.pantalla_tele.emission_energy_multiplier = 0.0
	await esperar(3.66)
	# se corta de golpe
	casa.radio_prendido(0.0)
	_silueta()


## Al fondo del pasillo, donde casi no llega la luz. Si te acercas, no hay nada.
func _sombra_lejos() -> void:
	casa.sombra.position = Vector3(0.22, 0, -11.9)
	casa.sombra.rotation = Vector3(0, PI, 0)
	casa.sombra_fuerza(0.85)
	var visto := 0.0
	while not evento and visto < 2.6 and jugador.position.z > -6.2:
		await cuadro()
		if jugador.position.x < 0.9 and jugador.ve(Vector3(0.2, 1.2, -11.9), 0.93):
			visto += get_process_delta_time()
	if not evento and visto > 0.2:
		for f: float in [0.5, 0.0]:
			jugador.parpadeo = f
			await esperar(0.08)
		casa.sombra_fuerza(0.0)
		await esperar(0.35)
		jugador.parpadeo = 1.0
	casa.sombra_fuerza(0.0)


## Alguien se asoma por la orilla de la puerta. Sin golpe de sonido: solo esta ahi.
func _silueta() -> void:
	await esperar(1.7)
	casa.mover_puerta("249", true, 2.2)  # si estaba cerrada, se abre sola
	tocar("rechinido", -4, Vector3(-1.0, 1.2, -7.5), 4.0)
	var limite := 9.0
	var orilla := Vector3(-0.96, 0, -7.04)
	casa.sombra_fuerza(0.96)
	while limite > 0.0 and jugador.position.x < -1.9:
		# siempre queda medio tapada por el marco, se vea de donde se vea
		var d := orilla - Vector3(jugador.position.x, 0, jugador.position.z)
		casa.sombra.position = orilla + d * (0.50 / maxf(d.x, 0.3)) + Vector3(0, 0, -0.13)
		casa.sombra.rotation = Vector3(0, atan2(d.x, d.z), 0.10)
		if jugador.ve(casa.sombra.position + Vector3(0, 1.3, 0), 0.90):
			break
		await cuadro()
		limite -= get_process_delta_time()
	if limite > 0.0 and jugador.position.x < -1.9:
		_miedo_meta = 0.8
		await esperar(1.5)
		for f: float in [0.0, 0.6, 0.0]:
			jugador.parpadeo = f
			await esperar(0.08)
		casa.sombra_fuerza(0.0)
		await esperar(0.7)
		# en su lugar quedo una silla, viendo hacia el cuarto
		casa.silla.position = Vector3(-0.42, 0, -7.35)
		casa.silla.rotation.y = -PI / 2
		jugador.parpadeo = 1.0
		_miedo_meta = 0.5
		await esperar(3.2)
	casa.sombra_fuerza(0.0)
	var espera := 12.0
	while espera > 0.0 and jugador.position.x < -1.3:
		await cuadro()
		espera -= get_process_delta_time()
	await esperar(0.9)
	_grito()


func _grito() -> void:
	_miedo_meta = 1.0
	_lamp = 0.0
	tocar("grito", 3, Vector3(0, 2.0, -14.0), 7.0)
	_miedo_meta = 1.0
	for f: float in [0.1, 0.9, 0.0, 0.6, 0.15, 1.0]:
		jugador.parpadeo = f
		await esperar(0.10)
	await esperar(2.2)
	_origen = Vector3(0, 0.3, -14.5)
	_persecucion()


## Alguien camina hacia Luka. Tiene 30 segundos para esconderse.
func _persecucion() -> void:
	evento = true
	huyendo = true
	_refugiado = false
	_miedo_meta = 1.0
	var n := 0
	while huyendo and n < 30:
		var k := n / 30.0
		var meta := Vector3(clampf(jugador.position.x, -0.6, 0.6), 0.3, jugador.position.z)
		tocar("paso_lejos%d" % (1 + n % 3), lerpf(-8, 3, k), _origen.lerp(meta, k * 0.72), 4.0)
		await esperar(1.0)
		n += 1
	if huyendo:
		_gano_el_miedo()


func _gano_el_miedo() -> void:
	jugador.activo = false
	tocar("golpe", 0)
	jugador.parpadeo = 0.0
	await fundir(1.0, 0.25)
	jugador.position = Vector3(2.9, 0, -3.3)
	jugador.rotation.y = PI / 2
	jugador.camara.rotation.x = 0.0
	_dentro = ""
	await esperar(3.0)
	jugador.parpadeo = 0.0 if falla else 1.0
	jugador.linterna(true)
	controles.linterna_on = true
	tocar("respira_luka", -8)
	await fundir(0.0, 2.0)
	jugador.activo = true
	await esperar(3.0)
	_persecucion()


func _esconderse() -> void:
	huyendo = false
	jugador.activo = false
	jugador.escondido = true
	controles.visibles = false
	tocar("puerta_ropero", -4)
	var dentro := Vector3(5.06, 0, -10.2)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.5)
	await esperar(0.35)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(jugador, "position", dentro, 1.0)
	t.tween_property(jugador.camara, "position", Vector3(0, 0.98, 0), 1.0)
	t.tween_property(jugador.camara, "rotation:x", 0.0, 1.0)
	await t.finished
	jugador.centro_escondite = jugador.rotation.y + angle_difference(jugador.rotation.y, PI / 2)
	t = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(jugador, "rotation:y", jugador.centro_escondite, 0.7)
	t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-4.5), 0.9)
	t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(4.5), 0.9)
	await t.finished
	jugador.linterna(false)
	tocar("clic", -8)
	controles.visibles = true
	jugador.activo = true
	tocar("respira_luka", -11)
	var primera := not puede_cosas.has("escondido")
	puede_cosas["escondido"] = true
	# una luz calida viene por el pasillo
	create_tween().tween_property(casa.luz_puerta, "light_energy", 1.5, 5.0)
	for i in 7:
		var k := i / 6.0
		var p := Vector3(0, 0.3, _origen.z).lerp(Vector3(0.8, 0.3, -10.2), minf(k * 1.4, 1.0))
		if k > 0.7:
			p = Vector3(0.8, 0.3, -10.2).lerp(Vector3(3.6, 0.3, -10.2), (k - 0.7) / 0.3)
		tocar("paso_lejos%d" % (1 + i % 3), lerpf(-3, 4, k), p, 3.5)
		if i == 3:
			tocar("respira_luka", -11)
			if not casa.puertas["250"].abierta:
				tocar("manija", 0, casa.manija("250"))
			casa.mover_puerta("250", true, 1.6)
		await esperar(1.05)
	# algo tapa la luz. No se ve que.
	tocar("rechinido", -10, Vector3(3.8, 0.2, -10.2))
	create_tween().tween_property(casa.luz_puerta, "light_energy", 0.0, 0.5)
	await esperar(1.0)
	tocar("respira_afuera", 2, Vector3(4.2, 1.5, -10.2), 2.0)
	await esperar(6.5)
	_miedo_meta = 0.35
	if primera:
		tocar("llanto", 0, Vector3(3.2, 1.2, -11.6), 3.0)
		await esperar(10.5)
		tocar("susurro", 3)
	else:
		tocar("lamento", -5, Vector3(0, 1.2, -4.0), 5.0)
		await esperar(9.0)
	await esperar(3.0)
	_calma()


## Ya paso. Luka sale del ropero.
func _calma() -> void:
	_miedo_meta = 0.15
	jugador.activo = false
	falla = false
	jugador.parpadeo = 1.0
	jugador.linterna(true)
	controles.linterna_on = true
	tocar("clic", -8)
	await esperar(0.5)
	tocar("puerta_ropero", -9)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-62), 0.9)
	t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.9)
	await esperar(0.5)
	t = create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(jugador, "position", Vector3(4.05, 0, -10.2), 1.1)
	await t.finished
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(18), 0.9)
	jugador.escondido = false
	jugador.activo = true
	if mecedora_fase == 1:
		casa.cuartos.mecer(false, false)
		casa.cuartos.nota.visible = true
	evento = false


# ---------------------------------------------------------------- bano (247)

## A veces no pasa nada. A veces si.
func _entra_bano() -> void:
	var c := casa.cuartos
	if evento:
		return
	if _bolsa.is_empty():
		_bolsa = ["nada", "sangre", "agua"] if _espejo_roto else ["nada", "sangre", "agua", "espejo"]
		_bolsa.shuffle()
	var que: String = _bolsa.pop_back()
	c.sangre.visible = que == "sangre"
	if que == "agua" or que == "espejo":
		await esperar(randf_range(3.0, 8.0))
		if evento or _dentro != "247":
			_bolsa.push_front(que)
			return
		if que == "agua":
			_abrir_agua()
		else:
			_espejo()


func _abrir_agua() -> void:
	var p := Vector3(4.96, 1.6, -7.5)
	tocar("tuberia", 0, p)
	await esperar(1.3)
	casa.cuartos.chorro.visible = true
	_miedo_meta = 0.5
	_agua = _sonido3("regadera", p, 0, 3.0)
	_agua.stream.loop = true
	_agua.play()
	await esperar(14.0)
	_cerrar_agua()


func _cerrar_agua() -> void:
	if not casa.cuartos.chorro.visible:
		return
	casa.cuartos.chorro.visible = false
	tocar("metal", -10, Vector3(4.96, 1.0, -7.8))
	_agua.queue_free()
	if not evento:
		_miedo_meta = 0.2


func _espejo() -> void:
	_espejo_roto = true
	evento = true
	await casa.cuartos.tirar_espejo()
	tocar("vidrio", 4, Vector3(2.95, 0.3, -7.2), 5.0)
	_miedo_meta = 0.8
	await esperar(2.6)
	tocar("lamento", 0, Vector3(2.95, 1.2, -9.4), 4.0)
	await esperar(12.0)
	_miedo_meta = 0.2
	evento = false


# ---------------------------------------------------------------- cuarto vacio (246)

func _entra_vacio() -> void:
	if mecedora_fase > 0 or evento:
		return
	entradas += 1
	if entradas >= 5:
		_mecedora()


## Al salir, algo cruje adentro. Cada vez mas fuerte.
func _sale_vacio() -> void:
	if mecedora_fase == 0 and not evento and entradas > 0:
		await esperar(1.1)
		tocar("mecedora_una", -16.0 + entradas * 3.5, Cuartos.SILLA + Vector3(0, 0.5, 0), 3.0)


func _mecedora() -> void:
	evento = true
	mecedora_fase = 1
	var c := casa.cuartos
	await esperar(0.9)
	for f: float in [0.4, 1.0, 0.1, 0.6, 0.0]:
		jugador.parpadeo = f
		await esperar(0.10)
	falla = true
	tocar("clic", -8)
	await esperar(1.1)
	c.mecer(true, true)
	_miedo_meta = 0.8
	var s := _sonido3("mecedora", Cuartos.SILLA + Vector3(0, 0.4, 0), 0, 3.0)
	s.stream.loop = true
	s.play()
	var visto := 0.0
	var limite := 14.0
	while visto < 4.0 and limite > 0.0 and _dentro == "246":
		await cuadro()
		limite -= get_process_delta_time()
		if jugador.ve(Cuartos.SILLA + Vector3(0, 0.9, 0), 0.8):
			visto += get_process_delta_time()
	# se detiene de golpe
	s.queue_free()
	c.mecer(false, true)
	await esperar(1.8)
	c.luz_ventana.light_energy = 0.0
	await esperar(0.25)
	c.figura.visible = false
	c.mecedora.visible = false
	await esperar(0.35)
	c.luz_ventana.light_energy = 0.55
	tocar("respira_afuera", 2, jugador.position + jugador.global_basis.z * 0.8 + Vector3(0, 1.3, 0), 2.0)
	await esperar(1.6)
	_origen = Cuartos.SILLA + Vector3(0, 0.3, 0)
	_persecucion()


const ACERTIJO := ["Somos doce hermanos", "y nunca llegamos arriba.", "Nos falta uno.", "Tiene ojos y no ve.", "Vive en una cama", "y no ha dormido jamás.", "Siéntalo con nosotros."]


func _leer_nota() -> void:
	await jugador.alcanzar(casa.cuartos.nota.global_position)
	tocar("papel_suena", -6)
	jugador.activo = false
	controles._vec = Vector2.ZERO
	controles.renglones = ACERTIJO
	controles.nota = load("res://arte/texturas/hoja.png")


func _cerrar_nota() -> void:
	controles.nota = null
	tocar("papel_suena", -10)
	jugador.activo = true
	mecedora_fase = 2


# ---------------------------------------------------------------- la escalera

func _poner_oso() -> void:
	evento = true
	puede_cosas["arriba"] = true
	jugador.lleva("")
	casa.oso.reparent(casa)
	casa.oso.position = Vector3(0, 0.72, -13.44)
	casa.oso.rotation = Vector3(0, 0, 0)
	casa.oso.visible = true
	tocar("papel_suena", -10)
	await esperar(2.8)
	_miedo_meta = 0.7
	# alguien baja de donde no hay nada
	for i in 6:
		tocar("paso_lejos%d" % (1 + i % 3), -4 + i, Vector3(0, 4.2, -17.0 + i * 0.35), 4.0)
		await esperar(0.85)
	for f: float in [0.3, 0.9, 0.0]:
		jugador.parpadeo = f
		await esperar(0.09)
	tocar("portazo", 2, Vector3(0, 3.2, -15.7), 5.0)
	casa.abrir_techo()
	await esperar(1.5)
	for f: float in [0.5, 0.1, 1.0]:
		jugador.parpadeo = f
		await esperar(0.09)
	await esperar(3.0)
	tocar("susurro", 3, Vector3(0, 3.4, -15.5), 4.0)
	await esperar(3.5)
	jugador.activo = false
	controles.visibles = false
	velo.set_shader_parameter("negro", 1.0)
	etapa = "cierre"
	_miedo_meta = 0.0
	await esperar(1.6)
	tocar("golpe", -2)
	titulo.text = "Cuarto 251"
	pie.text = "Falta el piso de arriba.\nToca para jugar otra vez"
	titulo.modulate.a = 1.0
	await esperar(2.5)
	create_tween().tween_property(pie, "modulate:a", 0.8, 1.0)
	etapa = "fin"
