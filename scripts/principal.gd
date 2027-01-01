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
var _agua: AudioStreamPlayer3D
var _origen := Vector3.ZERO
var escondite := ""      # en cual esta metido
var _metido := false     # ya termino de esconderse
var _moviendo := false
var _capa: CanvasLayer
var _fase := ""          # del peligro: "", lejos, cerca, quejidos
var _t_libre := 0.0
var _ruido_en := -99.0   # cuando sono lo ultimo fuerte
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
var _t_nota := 0.0       # cuanto lleva sin resolver el acertijo
var _ayuda_en := AYUDA
var _jalones := 0
var _t_rayo := 12.0
var _t_aire := 0.0
var _t_empuja := 0.0
var etapa := "titulo"
static var hefe_visto := false   # el logo sale una vez, al abrir el juego
static var intro_vista := false  # al repetir la partida ya no sale
static var ciclo := false        # lo atraparon tres veces: todo empieza de nuevo
static var idioma := "es"        # por ahora solo cambia el letrero
var _idiomas := {}
var _atrapado := 0
var _lugar := {}         # donde estaba cada cosa antes de que la agarrara
var _en_bolsa := false   # la llave: se la guarda y le quedan libres las manos
var _dijo_mama := false
var _ente := 0           # 0 falta, 1 ya trono la tabla, 2 ya paso
var _ente_turno := 0     # cuantos sustos tienen que pasar antes
var _ente_viendo := 0.0
var _t_ente := 0.0
var _cortina := 0        # 0 abierta, 1 cerrada, 2 ya paso
var _vio_abierta := false
var _vio_cerrada := false
var _bano := ""          # lo que va a encontrar en el bano: "", cortina, sangre, agua, espejo, ya
var _bano_falta: Array = ["agua"]  # lo que sigue, en orden. Lo que no vio, se queda aqui
var _t_bano := 0.0       # cuanto lleva adentro
var _t_visto := 0.0
var _tension := 0.0
var _azote := false      # la puerta del bano lo espera
var _atorada := false
var _entorno: Environment
var viento: AudioStreamPlayer
var mama: Mama
var _t_latido := 0.0
var _miedo_meta := 0.12
var _lamp := 1.0
var _era_251 := true
var _t_titulo: Tween
var _menu: Instrucciones
var _ojos := 0.0
var _vista: ColorRect      # lo que ve cuando se marea
var _mareo_meta := 0.0
var _parpado := 0.0
var _t_medir := 0.0
var _cuadros := 0


const CALMA_INICIO := 75.0
const SIN_NADA := 165.0   # nunca pasa mas tiempo que este sin que se oiga o se vea algo
const ENTE_TARDE := 125.0 # desde aqui, lo que cruza el pasillo va primero
const AYUDA := 360.0
const PARA_ESCONDERSE := 15  # segundos. Si no le da tiempo, se desmaya
const CORTINA := Vector3(4.56, 1.2, -6.8)
const TINA := Vector3(4.96, 0.47, -6.8)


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
	_capa = capa
	_vista = ColorRect.new()
	_vista.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista.material = ShaderMaterial.new()
	_vista.material.shader = load("res://scripts/mareo.gdshader")
	_vista.visible = false
	capa.add_child(_vista)
	_velo(capa)
	controles = Controles.new()
	capa.add_child(controles)
	jugador.controles = controles
	jugador.tiene_linterna = false
	jugador._saca = 0.0
	_ente_turno = randi() % 2
	controles.hay_linterna = false
	add_child(jugador)
	jugador.position = Vector3(0, 0, 0.35)
	_letras(capa)
	controles.voltear.connect(jugador.mirar)
	controles.toco.connect(_toco)
	controles.cerrar_nota.connect(_cerrar_nota)
	controles.luz.connect(_boton_luz)
	controles.toque.connect(_toque)
	controles.consejos.connect(func() -> void: _consejos(false))
	controles.reiniciar.connect(get_tree().reload_current_scene)
	latido = _sonido("latido", -20)
	estatica = _sonido3("estatica", Vector3(-5.4, 0.9, -7.5), -80, 0.9)
	estatica.max_distance = 5.5  # solo se oye al asomarse a ese cuarto
	estatica.stream.loop = true
	if ciclo:
		ciclo = false
		velo.set_shader_parameter("negro", 1.0)
		_despierta_251()
	elif hefe_visto:
		_titulo()
	else:
		_hefe()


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
	pie = _letrero(capa, "PatrickHand-Regular.ttf", 30, 0.60, 0.82)
	for d: Array in [["es", "Español", 0.30, 0.49], ["en", "English", 0.51, 0.70]]:
		var l := _letrero(capa, "ReenieBeanie.ttf", 50, 0.85, 0.98)
		l.text = d[1]
		l.anchor_left = d[2]
		l.anchor_right = d[3]
		_idiomas[d[0]] = l


## Por ahora es de adorno: se prende el que tocas, como con una lampara que falla.
func _elige_idioma(k: String) -> void:
	idioma = k
	tocar("clic", -8)
	for i: String in _idiomas:
		var l: Label = _idiomas[i]
		var si := i == k
		l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.58) if si else Color(0.88, 0.84, 0.74))
		var t := create_tween()
		if si:
			for f: float in [0.25, 0.9, 0.15, 0.6, 1.0]:
				t.tween_property(l, "modulate:a", f, 0.07)
		else:
			t.tween_property(l, "modulate:a", 0.20, 0.25)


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
func tocar(n: String, db := 0.0, pos = null, cerca := 3.0, tono := 1.0) -> void:
	var a = _sonido(n, db) if pos == null else _sonido3(n, pos, db, cerca)
	a.pitch_scale = tono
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


## El logo. Sale solo, en cuanto abre el juego. Si el celular esta parado, espera a que lo volteen.
## En la pagina, si nadie ha tocado sale callado. Si lo tocan, empieza otra vez, ya con sonido.
func _hefe() -> void:
	hefe_visto = true
	velo.set_shader_parameter("negro", 1.0)
	etapa = "hefe"
	while controles.esta_parado() or not _pagina("listo"):
		await get_tree().process_frame
	_mudo = not _pagina("suena()")
	await _pon_logo()
	if _otra_vez:
		var t := 0.0
		while not _pagina("suena()") and t < 1.5:
			await get_tree().process_frame
			t += get_process_delta_time()
		await _pon_logo()
	etapa = "titulo"
	_titulo()


func _pon_logo() -> void:
	_logo = Hefe.new()
	_capa.add_child(_logo)
	await _logo.termino
	_logo.queue_free()
	_logo = null


## Le pregunta algo a la pagina. En la app no hay pagina: todo esta listo.
func _pagina(que: String) -> bool:
	return not OS.has_feature("web") or bool(JavaScriptBridge.eval("!window.cuarto || window.cuarto." + que, true))


var _logo: Hefe
var _mudo := false
var _otra_vez := false


func _titulo() -> void:
	velo.set_shader_parameter("negro", 1.0)
	_menu = _consejos(true)
	_capa.move_child(_menu, titulo.get_index())
	_acomoda(true)
	titulo.text = "Cuarto 251"
	pie.text = "Ponte audífonos y apaga la luz. Toca la pantalla para empezar"
	_t_titulo = create_tween()
	_t_titulo.tween_property(titulo, "modulate:a", 1.0, 1.2)
	_t_titulo.tween_property(pie, "modulate:a", 0.8, 0.8)
	for i: String in _idiomas:
		_idiomas[i].add_theme_color_override("font_color", Color(1.0, 0.86, 0.58) if i == idioma else Color(0.88, 0.84, 0.74))
		_t_titulo.parallel().tween_property(_idiomas[i], "modulate:a", 1.0 if i == idioma else 0.20, 0.8)


func _toque(donde: Vector2) -> void:
	if etapa == "titulo":
		for i: String in _idiomas:
			if _idiomas[i].get_global_rect().grow(14).has_point(donde):
				_t_titulo.kill()
				titulo.modulate.a = 1.0
				pie.modulate.a = 0.8
				_elige_idioma(i)
				return
		etapa = "inicio"
		_jugar()
	elif etapa == "hefe" and _logo:
		_logo.saltar(_mudo)
		_otra_vez = _otra_vez or _mudo
		_mudo = false
	elif etapa == "fin":
		etapa = "recarga"
		get_tree().reload_current_scene()


# ---------------------------------------------------------------- historia

func _consejos(en_menu: bool) -> Instrucciones:
	var i := Instrucciones.new()
	i.menu = en_menu
	_capa.add_child(i)
	return i


## En el menu el titulo va arriba, para que quepan las instrucciones. Al final va en medio.
func _acomoda(en_menu: bool) -> void:
	titulo.add_theme_font_size_override("font_size", 128 if en_menu else 170)
	titulo.anchor_top = 0.01 if en_menu else 0.18
	titulo.anchor_bottom = 0.22 if en_menu else 0.62
	pie.add_theme_font_size_override("font_size", 29 if en_menu else 30)
	pie.anchor_top = 0.75 if en_menu else 0.60
	pie.anchor_bottom = 0.84 if en_menu else 0.82


func _jugar() -> void:
	_t_titulo.kill()
	tocar("clic", -6)
	for l: Label in _idiomas.values():
		l.visible = false
	if not intro_vista:
		titulo.modulate.a = 0.0
		pie.modulate.a = 0.0
		await _menu.empieza()
		_acomoda(false)
		await _intro()
		return
	var t := create_tween().set_parallel()
	t.tween_property(titulo, "modulate:a", 0.0, 1.0)
	t.tween_property(pie, "modulate:a", 0.0, 0.6)
	t.tween_property(_menu, "modulate:a", 0.0, 0.8)
	await esperar(1.0)
	_menu.queue_free()
	_acomoda(false)
	_despierta_251()


## Cuando ya vio el inicio, o todo empieza de nuevo: parado frente a la puerta por la que ella entro.
func _despierta_251() -> void:
	etapa = "inicio"
	jugador.position = Vector3(0.20, 0, -2.0)
	jugador.rotation.y = PI / 2
	_miedo_meta = 0.4
	await esperar(1.6)
	await fundir(0.0, 2.6)
	await esperar(0.5)
	tocar("luka_mami", -1)
	controles.jugando = true
	_suelta()


## Los pasos de ella caen cuando su pie toca el suelo.
func _paso_mama() -> void:
	if mama == null or mama.global_position.x < 30.0:
		return
	var p := mama.global_position
	var a := _sonido3("tierra%d" % randi_range(1, 6) if p.z > 2.0 else "paso_luka%d" % randi_range(1, 3), p, -1.0 if p.z > 2.0 else -7.0, 3.0)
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
	intro_vista = true
	etapa = "intro"
	controles.jugando = true
	create_tween().tween_property(titulo, "modulate:a", 0.0, 1.0)
	create_tween().tween_property(pie, "modulate:a", 0.0, 0.6)
	var afuera := Exterior.new()
	afuera.casa = casa
	add_child(afuera)
	afuera.position = Vector3(60, 0, 0)
	afuera.empezar(_entorno)
	jugador.guiado = true
	jugador.miedo = 0.1
	jugador.suelo = "tierra"
	jugador.position = Vector3(60.25, 0, 12.5)
	jugador.destino = jugador.position
	jugador.rumbo = 0.0
	mama = Mama.new()
	add_child(mama)
	mama.armar(casa)
	mama.position = _junto(-0.66, 1.55)
	mama.pisa.connect(_paso_mama)
	afuera.mama = mama
	afuera._tono(Exterior.CIELO)
	# negro. Lo ultimo que le dijo, y luego nada
	await esperar(0.6)
	tocar("te_amo", 1)
	await esperar(8.0)
	await esperar(1.3)
	viento = _sonido("viento", -45, true)
	viento.play()
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).tween_property(viento, "volume_db", -2.0, 4.5)
	await esperar(2.2)
	# el camina atras de ella hacia la casa
	controles.solo_mirar = true
	jugador._libre.y = 0.12
	fundir(0.0, 3.0)
	jugador.paso_guiado = 1.10
	jugador.destino = Vector3(60.25, 0, 2.5)
	var t0 := 0.0
	var hecho := false
	while jugador.position.z > 0.86:
		await cuadro()
		t0 += get_process_delta_time()
		var z := jugador.position.z
		# al llegar se hace a un lado: que se vea la puerta
		mama.position = _junto(-0.66, 1.55)
		if not hecho and t0 > 3.4:
			hecho = true
			afuera.relampago()  # muy lejos, sin ruido
		if z <= 2.55:
			jugador.destino = Vector3(60.32, 0.45, 0.8)
	jugador.destino = jugador.position
	# ella toca. Nadie contesta
	await esperar(0.9)
	create_tween().tween_property(viento, "volume_db", -9.0, 2.5)
	mama.tocar_puerta()
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 0.10, 2.0)
	await esperar(0.45)
	tocar("toca1", 3, Vector3(60, 1.6, -1.8), 5.0)
	await esperar(4.2)
	# se abre sola, despacio. No hay nadie
	tocar("puerta_casa", 3, Vector3(59.6, 1.5, -1.8), 5.0)
	afuera.abrir()
	await esperar(4.9)
	jugador.paso_guiado = 0.95
	mama.ir(Vector3(59.95, 0.45, -3.3), 2.6)
	# lo negro se la traga
	create_tween().tween_method(func(f: float) -> void: mama.pinta("fuerza", f), 0.07, 0.0, 1.6)
	await esperar(0.9)
	jugador.destino = Vector3(60.12, 0.45, -1.3)
	await esperar(0.8)
	await fundir(1.0, 0.9)
	jugador.suelo = ""
	# adentro
	afuera.terminar()
	viento.stream = load("res://arte/sonidos/viento_dentro.ogg")
	viento.stream.loop = true
	viento.volume_db = -10.0
	viento.play()
	mama.pinta("orilla", Color(0.75, 0.48, 0.26))
	mama.pinta("fuerza", 0.07)
	mama.pinta("niebla", Vector3.ZERO)
	controles.solo_mirar = false  # aqui adentro todo es pelicula
	jugador._libre = Vector2(0, 0.10)
	jugador.position = Vector3(0.45, 0, 0.45)
	jugador.destino = jugador.position
	mama.quieta()
	mama.position = _junto(-0.40, 1.20)
	_lamp = 0.0
	await esperar(1.2)
	fundir(0.0, 1.0)
	# aparecen poco a poco, con apenas luz
	var sube := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	sube.tween_property(self, "_lamp", 0.45, 4.5)
	await sube.finished
	await esperar(0.6)
	# se cierra sola. No se azota, pero se oye bien claro
	tocar("cierra1", 5, Vector3(0, 1.2, 1.4), 5.0)
	viento.stop()  # y se acaba todo ruido
	_miedo_meta = 0.4
	for f: float in [0.2, 1.0, 0.3, 0.8]:
		_lamp = f
		await esperar(0.08)
	_lamp = 1.0
	await esperar(1.6)
	jugador.paso_guiado = 0.8
	# va atras de ella y se queda a su espalda, viendola para arriba
	jugador.destino = Vector3(0.68, 0, -1.25)
	mama.ir(Vector3(-0.50, 0, -1.44), 2.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 1.27, 2.3)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2(0, 0.17), 2.3)
	await esperar(1.2)
	mama.ver(Vector3(-1.4, 0, -1.44), 0.9)
	await esperar(1.1)
	# agarra la manija y abre. No toca, no dice nada
	mama.agarrar_manija()
	await esperar(0.55)
	tocar("manija2", 3, casa.manija("246"), 4.0, 0.94)
	await esperar(0.42)
	tocar("rechina_251", 2, Vector3(-0.9, 1.2, -2.0), 4.0)
	var c := casa.cuartos
	c.aquella_noche(true)
	casa.puerta_251.get_meta("choque").disabled = true
	Ritmo.mueve(casa.puerta_251, deg_to_rad(8), "rechina_251")
	create_tween().set_trans(Tween.TRANS_SINE).tween_method(casa.brillo, 0.0, 1.0, 3.0)
	# entra a ver algo
	await esperar(3.0)
	for i in 8:
		get_tree().create_timer(i * 0.36, false).timeout.connect(tocar.bind("paso_luka%d" % (1 + i % 3), -3 - i, Vector3(-0.4 - i * 0.6, 0.2, -2.0 - i * 0.3), 3.0))
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", 1.12, 1.8)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2(0, 0.02), 2.4)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 58.0, 2.6)
	await mama.ir(Vector3(-0.95, 0, -1.98), 0.75)
	var frente := Cuartos.RELOJ + Vector3(0.68, 0, 0.0)
	mama.ver(frente, 0.35)
	var va := mama.create_tween()
	va.tween_property(mama, "global_position", frente, 2.3)
	await va.finished
	mama.ver(Cuartos.RELOJ, 0.5)
	# se para en seco, viendo el reloj. Y la puerta se empieza a cerrar sola
	await esperar(1.3)
	etapa = "corre"
	controles.solo_mirar = false
	var hoja := Vector3(-0.9, 1.2, -2.0)
	tocar("rechina_cierra_251", 4, hoja, 4.0)
	var t := create_tween()
	t.tween_property(casa.puerta_251, "rotation:y", deg_to_rad(-38), 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(casa.puerta_251, "rotation:y", -PI / 2, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await esperar(0.42)
	# la ve cerrarse y corre
	_miedo_meta = 0.7
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "_libre", Vector2.ZERO, 0.25)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador, "rumbo", PI / 2, 0.55)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", 68.0, 0.5)
	jugador.paso_guiado = 2.3
	jugador.destino = Vector3(-0.02, 0, -1.62)  # hasta aqui no le pega la puerta
	await t.finished
	# se azota en su cara
	tocar("azota_251", 6, hoja, 5.0)
	jugador.susto = 1.0
	mama.queue_free()
	mama = null
	casa.brillo(0.0)
	c.aquella_noche(false)
	_lamp = 0.35
	create_tween().tween_property(jugador, "susto", 0.0, 0.7)
	await esperar(0.12)
	jugador.destino = Vector3(-0.28, 0, -2.0)
	while jugador.position.distance_to(jugador.destino) > 0.02:
		await cuadro()
	# la jala y no abre
	await esperar(0.35)
	await _jala_251("cerrada_fuerte", 3, 0.75)
	await esperar(0.35)
	tocar("luka_mama_que", 1)     # ¿mama?
	await esperar(1.75)
	await _jala_251("cerrada_sacude", 5, 1.0)
	tocar("luka_mama_grita", 4)   # ¡MAMA!
	_lamp = 0.15
	await esperar(0.25)
	_lamp = 1.0
	await esperar(2.6)
	_dijo_mama = true
	_suelta()


## Jala la puerta con todo. Se sacude, pero no abre.
func _jala_251(sonido: String, veces: int, fuerza: float) -> void:
	tocar(sonido, 3, casa.manija("246"), 3.0)
	_sacude(casa.puerta_251, -PI / 2, veces)
	for i in veces:
		jugador.susto = fuerza * (1.0 - 0.12 * i)
		create_tween().tween_property(jugador, "susto", 0.0, 0.16)
		await esperar(0.19)
	await esperar(0.25)


## Ahora si: empieza el juego. Ninguna puerta tiene seguro, menos esa.
func _suelta() -> void:
	jugador.guiado = false
	jugador.camara.rotation.x = jugador._libre.y
	controles.solo_mirar = false
	controles.visibles = true
	jugador.activo = true
	_miedo_meta = 0.45
	etapa = "buscar_linterna"


## La puerta se mueve tantito, pero no abre.
func _sacude(p: Node3D, cerrada: float, veces := 2) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	for i in veces:
		t.tween_property(p, "rotation:y", cerrada + deg_to_rad(1.5 - 0.3 * i), 0.08)
		t.tween_property(p, "rotation:y", cerrada, 0.08)


func _agarrar_linterna() -> void:
	etapa = "linterna"
	tocar("metal", -10)
	casa.cuartos.linterna.visible = false
	await esperar(0.5)
	jugador.tiene_linterna = true
	controles.hay_linterna = true
	tocar("clic", -8)
	await esperar(0.8)
	_empezar_busqueda()


## La casa queda muda. En un cuarto hay un radio prendido, sin senal.
func _empezar_busqueda() -> void:
	etapa = "libre"
	if not huyendo:
		_miedo_meta = 0.2
	if not radio_listo:
		casa.radio_prendido(0.30)
		estatica.volume_db = -4.0
		estatica.play()
	# lo que puede pasar en cualquier lado, en otro orden cada partida
	_sueltos = ["toquido"]
	_buscas = 1 if randf() < 0.5 else 2
	_susto_en = _t_libre + CALMA_INICIO
	_suelto_en = _susto_en + randf_range(5.0, 25.0)
	_algo_en = _t_libre
	# al bano: primero la regadera, y luego una cosa distinta cada vez
	# la sangre y el espejo van con la llave
	var luego := ["cortina"]
	if not casa.cuartos.llave.visible and not _senal:
		luego.append("sangre")
	if _bano_falta.has("espejo"):
		luego.append("espejo")
	luego.shuffle()
	_bano_falta = ["agua"] + luego


# ---------------------------------------------------------------- el reloj de los sustos

## Paso uno. Los demas esperan, cada vez un rato distinto, y a que Luka vaya a otro cuarto.
func _paso_susto(fuerte: bool) -> void:
	_sustos += 1
	_susto_fue = _t_libre
	_espera_sustos(randf_range(120.0, 150.0) if fuerte else randf_range(60.0, 90.0))
	_otro_cuarto = false
	_cuarto_susto = _donde()


## Algo paso: nada de sustos en estos segundos.
func _espera_sustos(s: float) -> void:
	_algo_en = _t_libre
	_susto_en = maxf(_susto_en, _t_libre + s)
	_suelto_en = minf(_susto_en + randf_range(5.0, 40.0), _t_libre + SIN_NADA)


func _puede_susto() -> bool:
	return etapa == "libre" and not evento and not huyendo and (_otro_cuarto or _t_libre - _algo_en > 100.0) and _t_libre >= _susto_en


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
	_revisa_bano(dt)
	_espera_ente(dt)
	if not (_puede_susto() and _callado() and (d != "246" or mecedora_fase == 2)):
		return
	if _ente == 2 and _buscas > 0:
		# despues de lo del pasillo, toca esconderse
		_buscas -= 1
		_sorpresa()
	elif _t_libre > _suelto_en:
		# lo del pasillo va primero; si ya paso mucho rato, mientras tanto tocan una puerta
		var falta_ente := _ente == 1 or (_ente == 0 and (_sustos >= _ente_turno or _t_libre > ENTE_TARDE))
		if falta_ente and _t_libre - _algo_en < SIN_NADA:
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
	if mecedora_fase != 2 or puede_cosas.has("oso_puesto"):
		return
	if jugador.en_mano == "oso" and not puede_cosas.has("trae_oso"):
		puede_cosas["trae_oso"] = true
		_ayuda_en = maxf(_ayuda_en, _t_nota + 90.0)
	_t_nota += dt
	if _t_nota < _ayuda_en or not _callado():
		return
	_ayuda_en = _t_nota + 75.0
	_ruido_en = _t_libre
	if jugador.en_mano == "oso":
		tocar("tabla", 6, Vector3(0, 0.8, -13.4), 7.0)
	else:
		tocar("cama_truena", 6, Vector3(3.7, 0.5, -3.2), 7.0)


func _process(dt: float) -> void:
	jugador.miedo = move_toward(jugador.miedo, _miedo_meta, dt * 0.35)
	velo.set_shader_parameter("orilla", 0.72 + 0.6 * jugador.miedo)
	jugador.mareo = move_toward(jugador.mareo, 0.0 if jugador.escondido else _mareo_meta, dt * 0.6)
	_vista.visible = jugador.mareo > 0.0 or _parpado > 0.0
	if _vista.visible:
		_vista.material.set_shader_parameter("mareo", jugador.mareo)
		_vista.material.set_shader_parameter("parpado", _parpado)
	if (huyendo or jugador.escondido or _tension > 0.0) and jugador.miedo > 0.3:
		_t_latido -= dt
		if _t_latido <= 0.0:
			_t_latido = lerpf(1.15, 0.52 - 0.14 * _tension, jugador.miedo)
			latido.volume_db = lerpf(-22, -6.5, jugador.miedo)
			latido.play()
		_t_aire -= dt
		if _t_aire <= 0.0 and _metido:
			_t_aire = lerpf(5.5, 3.6, jugador.miedo)
			tocar("respira_luka", lerpf(-24, -9, jugador.miedo))
	if etapa == "libre":
		_t_libre += dt
		_tormenta(dt)
		_reloj_sustos(dt)
		_cerca_cortina(dt)
		_espera_reloj(dt)
		_ayuda(dt)
		_espera_arriba(dt)
	if _metido and not controles.nota:
		# empujar la palanca tambien sirve para salir
		_t_empuja = _t_empuja + dt if controles.mover().length() > 0.6 else 0.0
		if _t_empuja > 0.7:
			_salir()
	var ti := Time.get_ticks_msec() * 0.001
	var chis := 1.0 if sin(ti * 2.3) + sin(ti * 5.1) + sin(ti * 11.7) > -1.9 else 0.35
	casa.lampara_fuerza(_lamp * chis)
	for l in casa.numeros:
		l.visible = jugador.luz.visible
	_brillos()
	# sin lampara, los ojos se le van acostumbrando a lo oscuro
	var meta := 1.0 if etapa == "buscar_linterna" else 0.0
	if _ojos != meta:
		_ojos = move_toward(_ojos, meta, dt * 0.22)
		_entorno.ambient_light_energy = lerpf(0.16, 0.65, _ojos)
	var c := jugador.camara.global_transform
	var hacia := Vector3(4.35, 0.1, -3.35) - c.origin
	var rebota := smoothstep(5.0, 2.5, hacia.length()) * smoothstep(0.55, 0.85, hacia.normalized().dot(-c.basis.z))
	casa.rebote.set_shader_parameter("fuerza", 0.0 if not jugador.luz.visible else 0.085 * rebota * jugador.luz.light_energy / 7.0)
	_cuidar_velocidad(dt)
	_revisar()


## Lo que se puede agarrar nada mas se ve con la lampara. Lo de metal, ademas, brilla al pasarle la luz.
func _brillos() -> void:
	var luz := jugador.luz.visible
	var t := Time.get_ticks_msec() * 0.001
	for n: Node3D in casa.brillitos:
		if not n.is_visible_in_tree():
			continue
		# ya sentado en la escalera, el oso se queda
		var ve := luz or (n == casa.oso and (evento or puede_cosas.has("oso_puesto")))
		for h: Node3D in n.get_children():
			h.visible = ve
		var toca := luz and _se_agarra(n)
		for b: Array in casa.brillitos[n]:
			var m: MeshInstance3D = b[0]
			m.visible = toca
			if not toca:
				continue
			var d := m.global_position - jugador.camara.global_position
			var le_da := smoothstep(0.84, 0.96, d.normalized().dot(-jugador.luz.global_basis.z)) * smoothstep(7.0, 4.0, d.length())
			var barre := pow(absf(sin(jugador.rotation.y * 11.0 + jugador.position.x * 5.0 + jugador.position.z * 4.0)), 5.0)
			var solo := pow(maxf(0.0, sin(t * 2.4)), 10.0)
			m.material_override.set_shader_parameter("tam", b[1] * clampf(d.length() / 1.5, 1.0, 2.3))
			m.material_override.set_shader_parameter("fuerza", le_da * jugador.parpadeo * clampf(0.16 + 0.55 * barre + 0.84 * solo, 0.0, 1.0))


## La llave no brilla mientras este tapada.
func _se_agarra(n: Node3D) -> bool:
	return n != casa.cuartos.llave or (_sin_tapa and not _tapa_mueve)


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
	if _era_251 and etapa not in ["hefe", "titulo", "intro", "inicio", "corre"] and not jugador.ve(Vector3(-0.98, 1.1, -2.0), 0.35):
		# deja de verla y ya no es el 251
		_era_251 = false
		casa.numero_puerta(casa.puerta_251, "246")
	if etapa in ["hefe", "titulo", "intro", "corre"]:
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
	for k: String in ["245", "246", "247"]:
		var d: Dictionary = casa.puertas[k]
		casa.ver_cuarto(k, d.abierta or d.mueve or _dentro == k)


# ---------------------------------------------------------------- tocar las cosas

## Todo lo que se puede tocar ahora: [nombre, punto, tamano en metros, que tan lejos alcanza]
func tocables() -> Array:
	var l := []
	if not jugador.activo or jugador.escondido or jugador.quieto:
		return l
	if etapa in ["corre", "linterna"]:
		return l
	var con_luz := jugador.luz.visible  # lo que se agarra, a oscuras no se ve
	_escondites(l)
	for k: String in casa.puertas:
		l.append(["puerta " + k, casa.manija(k), 0.09, 1.7])
	if huyendo:
		return l  # si hay que correr, lo demas no estorba
	l.append(["entrada", Vector3(0.39, 1.03, 0.94), 0.09, 1.7])
	var c := casa.cuartos
	if c.oficina.visible:
		for i in 6:
			l.append(["cajon %d" % i, c.cajones[i].to_global(Vector3(0.05, 0.01, 0)), 0.20, 2.2])
		for i in 4:
			l.append(["archivo %d" % i, c.archivos[i].to_global(Vector3(0, 0.02, 0.04)), 0.20, 2.2])
	# la llave esta en el deposito. Si toca la taza, en cualquier parte, quita la tapa; si la toca otra vez, la pone
	if c.bano.visible and not _tapa_mueve:
		if _sin_tapa and c.llave.visible and con_luz:
			l.append(["llave", c.llave.global_position, 0.11, 1.8])
		else:
			l.append(["tapa", Cuartos.TAPA + Vector3(0, 0.03, 0.05), 0.20, 1.8])
		l.append(["tapa", Cuartos.TAPA + Vector3(0, -0.14, 0.10), 0.20, 1.8])
		l.append(["tapa", Cuartos.TAPA + Vector3(0, -0.33, 0.36), 0.22, 1.8])
		l.append(["tapa", Cuartos.TAPA + Vector3(0, -0.56, 0.42), 0.18, 1.8])
	if etapa == "buscar_linterna" and c.oficina.visible and c.archivo_abierto[1]:
		l.append(["linterna", c.linterna.global_position, 0.14, 2.1])
	if casa.antena.visible and con_luz:
		l.append(["antena", casa.antena.to_global(Vector3(0, 0, -0.15)), 0.24, 2.4])
	if not radio_listo and not evento:
		l.append(["radio", casa.radio.global_position + Vector3(0, 0.16, 0), 0.22, 1.9])
	if c.chorro.visible:
		l.append(["agua", Vector3(4.96, 0.98, -7.78), 0.20, 2.0])
	if c.nota.visible and con_luz:
		l.append(["nota", c.nota.get_child(0).global_position, 0.17, 1.8])
	if con_luz and mecedora_fase == 2 and casa.oso.visible and jugador.en_mano != "oso" and not evento and not puede_cosas.has("oso_puesto"):
		l.append(["oso", casa.oso.global_position + Vector3(0, 0.14, 0), 0.16, 2.0])
	if jugador.en_mano == "oso" and not evento:
		for i in 12:
			for x: float in [-0.66, -0.22, 0.22, 0.66]:
				l.append(["escalon %d" % i, Vector3(x, i * 0.24 + 0.17, -12.80 - i * 0.3), 0.17, 2.5])
	return l


## Los muebles donde cabe. Cuenta tocarlos de cualquier parte, y si hay que correr, desde mas lejos.
func _escondites(l: Array) -> void:
	var lejos := 3.1 if huyendo else 2.4
	var c := casa.cuartos
	for x: float in [3.62, 4.20, 4.78]:
		l.append(["esconde cama", Vector3(x, 0.24, -2.86), 0.34, lejos])
		l.append(["esconde cama", Vector3(x, 0.66, -3.05), 0.30, lejos])
	l.append(["esconde cama", Vector3(3.36, 0.45, -3.35), 0.40, lejos])
	for h: Node3D in [casa.hoja_izq, casa.hoja_der]:
		for y: float in [0.45, 1.08, 1.70]:
			l.append(["esconde ropero", h.to_global(Vector3(0, y, 0.36 if h == casa.hoja_izq else -0.36)), 0.36, lejos])
	for y: float in [0.60, 1.40]:
		l.append(["esconde ropero", Vector3(4.66, y, -10.2), 0.40, lejos])
	if c.bano.visible and _cortina == 1 and not evento:
		for z: float in [-7.3, -6.8, -6.3]:
			l.append(["cortina", Vector3(4.52, 1.15, z), 0.42, 1.9])
	elif c.bano.visible:
		for z: float in [-7.35, -6.85, -6.35]:
			l.append(["esconde tina", Vector3(4.60, 0.42, z), 0.32, lejos])
		for y: float in [0.85, 1.35]:
			l.append(["esconde tina", Vector3(4.56, y, -6.10), 0.34, lejos])
	if c.oficina.visible:
		# del lado del hueco. Del otro lado le da la vuelta
		var q := Cuartos.ESCRITORIO
		if jugador.position.x < q.x - 0.25:
			l.append(["esconde escritorio", q + Vector3(-0.30, 0.34, 0), 0.30, lejos])
			if huyendo:
				for z: float in [-0.57, 0.0, 0.57]:
					l.append(["esconde escritorio", q + Vector3(-0.38, 0.62, z), 0.34, lejos])
		else:
			for z: float in [-0.55, 0.0, 0.55]:
				l.append(["esconde escritorio", q + Vector3(0.38, 0.45, z), 0.32, lejos])
			l.append(["esconde escritorio", q + Vector3(0, 0.45, 0.88), 0.34, lejos])


func _toco(donde: Vector2) -> void:
	if _metido:
		_salir()
		return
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
		var f: float = donde.distance_to(cam.unproject_position(p)) / (clampf(r * 1.5, 76.0, 340.0) if huyendo else clampf(r, 56.0, 260.0))
		if t[0] in ["llave", "antena", "nota", "linterna"]:
			f *= 0.65  # lo de adentro gana sobre el cajon
		elif t[0] == "escalon 3":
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


func usar(que: String, punto: Vector3) -> void:
	if que.begins_with("puerta "):
		_puerta(que.trim_prefix("puerta "))
	elif que.begins_with("esconde "):
		_esconderse(que.trim_prefix("esconde "))
	elif que.begins_with("cajon "):
		_cajon(int(que.trim_prefix("cajon ")))
	elif que.begins_with("archivo "):
		_archivo(int(que.trim_prefix("archivo ")))
	elif que.begins_with("escalon "):
		_sienta_oso(int(que.trim_prefix("escalon ")))
	else:
		match que:
			"entrada":
				_puerta_entrada(punto)
			"linterna":
				_agarrar_linterna()
			"antena", "oso":
				_agarrar(que)
			"tapa":
				_mueve_tapa()
			"llave":
				_guarda_llave()
			"radio":
				if jugador.en_mano == "antena":
					_poner()
				else:
					_tocar_radio()
			"agua":
				_cerrar_agua()
			"cortina":
				_abre_cortina()
			"nota":
				_leer_nota()


var _jalones_246 := 0
## manija, su tono, cuanto rechina y que tan fuerte
const SUENA := {
	"246": ["manija2", 0.94, "rechina_251", 0.0],
	"249": ["manija1", 1.0, "rechina_mucho", -1.0],
	"247": ["manija2", 1.07, "rechina_menos", -4.0],
	"245": ["manija1", 0.94, "rechina_poco1", -6.0],
	"248": ["manija2", 1.0, "rechina_poco2", -6.0],
	"250": ["manija1", 1.06, "rechina_poco3", -6.0],
}


## La puerta se mueve al paso de su rechinido.
func _rechina(k: String, abrir: bool, sonido: String, db: float) -> void:
	tocar(sonido, db, casa.manija(k), 3.0, Ritmo.R[sonido][2])
	casa.mover_puerta(k, abrir, 0.0, sonido)


func _puerta(k: String) -> void:
	var d: Dictionary = casa.puertas[k]
	if d.mueve:
		return
	var m := casa.manija(k)
	var u: Array = SUENA[k]
	if k == "246" and _encerrado:
		tocar("cerrada%d" % randi_range(1, 4), 0, m)
		_sacude(d.nodo, -PI / 2)
		return
	if k == "246" and not puede_cosas.has("246"):
		if not _en_bolsa:
			_jalones_246 += 1
			tocar("cerrada%d" % (1 + _jalones_246 % 4), 0, m)
			_sacude(d.nodo, -PI / 2, 1)
			if not _dijo_mama:
				_dijo_mama = true
				await esperar(1.4)
				tocar("luka_mama", 0)
			return
		puede_cosas["246"] = true
		_en_bolsa = false
		tocar("metal", -6, m)
		await esperar(0.6)
	if k == "247" and not d.abierta and (_azote or _atorada):
		if _azote or not puede_cosas.has("jalo_247"):
			# parece cerrada, pero no
			_azote = false
			_atorada = true
			puede_cosas["jalo_247"] = true
			tocar("cerrada3", 2, m)
			_sacude(d.nodo, PI / 2)
			return
		_atorada = false
	if d.abierta:
		# la cierra el: normal, bajito
		casa.mover_puerta(k, false, 0.9)
		if k in ["246", "249", "247"]:
			tocar("rechina_cierra", -9 if k != "247" else -15, m)
		await esperar(0.78)
		tocar("cierra1" if k in ["246", "249", "245"] else "cierra2", -8, m, 3.0, u[1])
	else:
		tocar(u[0], -1, m, 3.0, u[1])
		await esperar(0.36)
		_rechina(k, true, u[2], u[3])


func _cajon(i: int) -> void:
	var c := casa.cuartos
	tocar("cajon", -6, c.cajones[i].global_position)
	c.mover_cajon(i)


func _archivo(i: int) -> void:
	var c := casa.cuartos
	tocar("cajon", -4, c.archivos[i].global_position, 3.0, 0.86)
	c.mover_archivo(i)


var _sin_tapa := false
var _tapa_mueve := false


## El deposito de la taza: adentro, en el agua, esta la llave.
func _mueve_tapa() -> void:
	_tapa_mueve = true
	_sin_tapa = not _sin_tapa
	puede_cosas["tapa"] = true
	_ruido_en = _t_libre
	tocar("tapa", 0, Cuartos.TAPA)
	casa.cuartos.mueve_tapa(_sin_tapa)
	await esperar(1.0)
	_tapa_mueve = false


## La llave no se carga: va a la bolsa del pantalon.
func _guarda_llave() -> void:
	casa.cuartos.llave.visible = false
	_en_bolsa = true
	tocar("metal", -9, null, 3.0, 1.25)
	controles.guarda("llave")
	await esperar(0.45)
	tocar("papel_suena", -17, null, 3.0, 0.72)
	await esperar(0.12)
	tocar("metal", -19, null, 3.0, 1.45)
	_bano_falta.erase("sangre")
	if not _senal and etapa == "libre":
		_bano_falta.append("sangre")  # la encontro solo: la sangre la vera otro dia
	var toca := _cae_espejo
	_cae_espejo = not _cae_espejo
	if not toca:
		return
	if evento or huyendo:
		_bano_falta.push_front("espejo")
	else:
		_espejo()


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
	tocar("metal", -12) if que != "oso" else tocar("papel_suena", -14)
	if que == "antena" and not puede_cosas.has("antena"):
		puede_cosas["antena"] = true
		await esperar(2.2)
		tocar("rechina_poco1", 2, Vector3(-0.9, 1.0, -7.5))
		_espera_sustos(45.0)
		_miedo_meta = 0.28
		while jugador.position.x > 1.9 and jugador.ve(casa.silla.global_position, 0.3):
			await cuadro()
		if not evento:
			# mientras no ve, la casa cambia
			casa.silla.position = Vector3(-0.58, 0, -4.9)
			casa.silla.rotation.y = 0.35
			casa.cuadro_que_falta.visible = false


func _boton_luz() -> void:
	if not jugador.activo or not jugador.tiene_linterna:
		return
	if falla:
		tocar("clic", -8)  # no prende
		return
	jugador.linterna(not jugador.linterna_on)
	controles.linterna_on = jugador.linterna_on
	tocar("clic", -8)


var _tocando := false
var _t_aguja: Tween


## Pista: mientras Luka toca el radio, la senal casi entra. Le falta algo.
func _tocar_radio() -> void:
	if _tocando:
		return
	_tocando = true
	var estaba := estatica.volume_db
	estatica.volume_db = -26.0
	casa.radio_prendido(0.8)
	tocar("radio_luka", 0, casa.radio.global_position + Vector3(0, 0.2, 0), 3.0)
	for x: float in [0.172, 0.150, 0.168, 0.158, 0.165]:  # casi la agarra
		_aguja(x, 0.16)
		await esperar(0.30)
	estatica.volume_db = estaba
	casa.radio_prendido(0.30 if etapa == "libre" else 0.0)  # sin lampara todavia esta apagado
	_aguja(0.074, 0.45)  # y se le va
	await esperar(0.8)
	_tocando = false


## La aguja del radio va de 0.056 a 0.194: lo que mide su cuadro.
func _aguja(x: float, s: float) -> void:
	if _t_aguja:
		_t_aguja.kill()
	_t_aguja = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_t_aguja.tween_property(casa.radio.get_node("Aguja"), "position:x", clampf(x, 0.062, 0.188), s)


func _poner() -> void:
	evento = true
	radio_listo = true
	tocar("metal", -4, casa.radio.global_position)
	casa.antena_puesta.visible = true
	casa.tocon.visible = false
	jugador.lleva("")
	estatica.stop()
	# primero busca la senal
	var donde := casa.radio.global_position + Vector3(0, 0.2, 0)
	_miedo_meta = 0.35
	tocar("radio_busca", 2, donde, 4.0)
	var va := 0.10
	for i in 41:
		casa.radio_prendido(randf_range(0.12, 0.55))
		# brinca de un lado a otro; al final ya nada mas anda cerca
		if i % 3 == 0:
			var lejos := lerpf(0.060, 0.016, i / 40.0)
			va = lerpf(0.125, 0.165, i / 40.0) + lejos * (1.0 if i % 2 == 0 else -1.0) * randf_range(0.6, 1.0)
			_aguja(va, 0.26)
		else:
			_aguja(va + randf_range(-0.007, 0.007), 0.12)
		await esperar(0.30)
	# y encima de los ultimos tronidos entra la voz
	tocar("radio_mama", 2, casa.radio.global_position + Vector3(0, 0.2, 0), 4.0)
	_miedo_meta = 0.45
	var luz := create_tween()
	luz.tween_method(casa.radio_prendido, 0.0, 1.0, 1.4)
	_aguja(0.165, 0.5)
	await esperar(8.4)
	casa.pantalla_tele.emission_energy_multiplier = 0.35
	await esperar(0.12)
	casa.pantalla_tele.emission_energy_multiplier = 0.0
	await esperar(3.76)
	# se corta de golpe, a media palabra
	tocar("clic", 0, casa.radio.global_position)
	casa.radio_prendido(0.0)
	_puerta_sola()


var _tele := 0  # 0 falta, 1 pura estatica, 2 ya la vio
var _s_tele: AudioStreamPlayer3D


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
	_s_tele = _sonido3("estatica", donde, 2, 3.5)
	_s_tele.stream.loop = true
	_s_tele.play()
	_miedo_meta = 0.5
	while true:
		tocar("clic", 0, donde)
		m.set_shader_parameter("nieve", 1.0)
		m.set_shader_parameter("cuadro", 0.0)
		casa.tele_imagen.visible = true
		_estatica_tele()
		evento = false  # mientras no la vea, la casa sigue
		_espera_sustos(25.0)
		var visto := 0.0
		while visto < 0.6:
			await cuadro()
			casa.foco_tele.light_energy = randf_range(0.65, 1.05)
			visto = visto + get_process_delta_time() if _ve_tele() and not evento and not huyendo else 0.0
		evento = true
		if await _cinta(m):
			break
	await _tras_la_tele()


## La vista se le va acercando a la tele, para que todo se alcance a ver.
func _acerca(fov: float, s: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(jugador.camara, "fov", fov, s)


func _estatica_tele() -> void:
	# si ya sento al oso, lo llama mas fuerte
	_s_tele.volume_db = 7.0 if puede_cosas.has("oso_puesto") else 2.0
	_s_tele.max_distance = 0.0


## Ella sube la misma escalera que se va a abrir. Ya casi llega y se apaga. Dice si la vio toda.
func _cinta(m: ShaderMaterial) -> bool:
	create_tween().tween_method(func(f: float) -> void: m.set_shader_parameter("nieve", f), 1.0, 0.07, 0.7)
	create_tween().tween_property(_s_tele, "volume_db", -9.0, 0.7)
	_acerca(46.0, 2.0)
	var t := 0.0
	var no := 0.0
	while t < 6.7:
		await cuadro()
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
	# si todavia no tiene la llave, antes de apagarse le ensena donde
	if casa.cuartos.llave.visible:
		_pon_senal()
		_s_tele.volume_db = -16.0
		t = 0.0
		while t < 2.4:
			await cuadro()
			var dt := get_process_delta_time()
			t += dt
			casa.foco_tele.light_energy = randf_range(0.55, 0.95)
			m.set_shader_parameter("marca", smoothstep(0.0, 0.25, t) * (1.0 if randf() > 0.06 else 0.35))
			m.set_shader_parameter("nieve", lerpf(0.5, 0.10, smoothstep(0.0, 0.5, t)))
			no = 0.0 if _ve_tele(true) else no + dt
			if no > 1.0:
				m.set_shader_parameter("marca", 0.0)
				_acerca(68.0, 0.4)
				return false
	_s_tele.volume_db = -80.0
	tocar("clic", 2, casa.tele_imagen.global_position)
	casa.tele_imagen.visible = false
	casa.foco_tele.light_energy = 0.0
	return true


var _senal := false            # ya salio en la tele, y en la pared del bano
static var _cae_espejo := true  # una partida si y otra no, hasta que pase de nivel


## En la pared, arriba del deposito, queda la misma senal. Y la tina, con sangre.
func _pon_senal() -> void:
	if _senal:
		return
	_senal = true
	var c := casa.cuartos
	c.senal.visible = true
	c.sangre.visible = true
	if _cortina == 1:
		_cortina = 0
		c.cortina.scale.z = 1.0


## Se queda todo callado y oscuro. La luz del pasillo se muere, y alguien viene.
func _tras_la_tele() -> void:
	_tele = 2
	puede_cosas["tele"] = true
	_s_tele.queue_free()
	_acerca(68.0, 1.2)
	await esperar(2.5)
	_lamp = 0.0
	for f: float in [0.1, 0.9, 0.0, 0.6, 0.15, 1.0]:
		jugador.parpadeo = f
		await esperar(0.10)
	_peligro(Vector3(0, 0.3, -14.5))


## Hace un ruido para que voltee y espera a que vea hacia alla. Si no voltea, lo repite.
func _que_voltee(punto: Vector3, sonido: String, veces: int) -> void:
	for i in veces:
		tocar(sonido, 2, punto)
		await esperar(1.35)
		var falta := 2.4
		while falta > 0.0:
			if jugador.ve(punto, 0.72):
				return
			await cuadro()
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
			tocar("cierra2", 4, hoja, 4.0)
		await cuadro()
		paciencia -= get_process_delta_time()
	await esperar(2.6)
	var m := casa.manija("249")
	if p.abierta:
		# no dejo de verla: entonces se cierra enfrente de el
		_rechina("249", false, "rechina_mucho", 2)
		await esperar(2.5)
		tocar("cierra2", 4, m, 4.0)
	else:
		# se oye la manija; espera a que voltee
		await _que_voltee(m, "manija_lenta", 3)
		_rechina("249", true, "rechina_mucho", 2)
	casa.huellas_salen.visible = true
	_miedo_meta = 0.7
	var espera := 13.0
	while espera > 0.0 and jugador.position.x < -1.3:
		await cuadro()
		espera -= get_process_delta_time()
	await esperar(0.8)
	_prende_tele()


# ---------------------------------------------------------------- lo que cruza el pasillo

## Una sola vez por partida. Primero truena una tabla al fondo del pasillo, para que voltee,
## y no cruza hasta que Luka este viendo y alumbrando hacia alla.
func _espera_ente(dt: float) -> void:
	if _ente == 2:
		return
	var tarde := _t_libre > ENTE_TARDE and etapa == "libre" and not evento and not huyendo and _t_libre - _susto_fue > 40.0
	var callado := _callado() if _ente == 0 else not evento and jugador.activo and not jugador.escondido and not controles.nota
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
	var ahi := _luz_prendida() and absf(p.x) < 0.9 and p.z > -7.4 and p.z < -1.9
	if _ente == 0:
		if ahi:
			_ente = 1
			_t_ente = 0.0
			_ente_viendo = 0.0
			tocar("tabla", 7, Vector3(0.3, 0.1, -11.0), 6.0)
		return
	if _t_ente < 5.0 and _t_ente + dt >= 5.0:
		tocar("tabla", 9, Vector3(-0.3, 0.1, -10.6), 6.0, 0.9)
	_t_ente += dt
	if _t_ente > 14.0:
		# no volteo: lo vuelve a intentar mas al rato
		_ente = 0
		_ruido_en = _t_libre
		return
	_ente_viendo = _ente_viendo + dt if ahi and jugador.ve(Vector3(0, 0.9, -10.8), 0.93) else 0.0
	if _ente_viendo > 0.35 and _t_ente > 1.0:
		_cruza_ente()


func _cruza_ente() -> void:
	_ente = 2
	evento = true
	_ruido_en = _t_libre
	var e := Ente.new()
	add_child(e)
	tocar("paso_lejos2", 2, Vector3(0, 0.2, -10.8), 5.0)
	await e.cruza(Vector3(-1.75, 0, -11.35), Vector3(1.95, 0, -10.15), 0.55)
	casa.tira_silla()
	await esperar(0.5)
	tocar("silla_cae", 6, casa.silla_250.global_position, 7.0)
	jugador.susto = 0.6
	create_tween().tween_property(jugador, "susto", 0.0, 1.2)
	_miedo_meta = 0.6
	await esperar(3.5)
	# silencio. La puerta se queda abierta
	_miedo_meta = 0.2
	evento = false
	_paso_susto(true)


# ---------------------------------------------------------------- escondites

## dentro: donde queda Luka. ojos: altura. mira: hacia donde ve. fuera: por donde sale.
## puerta: la del cuarto. frente: donde se para quien lo busca.
const ESCONDITES := {
	"cama": {dentro = Vector3(3.80, 0, -3.22), ojos = 0.20, mira = PI / 2 + 0.06, abre = 0.5, fuera = Vector3(4.05, 0, -2.42), puerta = "248", z = -3.2, frente = Vector3(2.45, 0.3, -3.15)},
	"ropero": {dentro = Vector3(5.06, 0, -10.2), ojos = 0.98, mira = PI / 2, abre = 0.30, fuera = Vector3(4.05, 0, -10.2), puerta = "250", z = -10.2, frente = Vector3(3.7, 0.3, -10.2)},
	"tina": {dentro = Vector3(5.04, 0, -6.22), ojos = 0.80, mira = 0.86, abre = 0.6, fuera = Vector3(4.15, 0, -6.55), puerta = "247", z = -6.4, frente = Vector3(3.7, 0.3, -6.7)},
	"escritorio": {dentro = Vector3(-4.16, 0, -12.10), ojos = 0.50, mira = PI / 2, abre = 0.5, fuera = Vector3(-5.05, 0, -12.10), puerta = "245", z = -11.3, frente = Vector3(-3.2, 0.3, -11.9)},
}


## Se puede esconder cuando quiera, haya peligro o no.
func _esconderse(k: String) -> void:
	if _moviendo or jugador.escondido:
		return
	_moviendo = true
	var e: Dictionary = ESCONDITES[k]
	escondite = k
	jugador.activo = false
	jugador.escondido = true
	if k == "ropero":
		tocar("puerta_ropero", -4)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.5)
		await esperar(0.35)
	elif k == "tina":
		if casa.cuartos.chorro.visible:
			_cerrar_agua()
		tocar("papel_suena", -10)
	else:
		tocar("paso_luka2", -8)
	if k == "escritorio" and jugador.position.x > e.dentro.x - 0.25:
		await _rodea([Vector3(minf(jugador.position.x, -3.35), 0, -10.84), Vector3(-5.10, 0, -10.84), Vector3(-5.10, 0, -11.85)])
	jugador.centro_escondite = jugador.rotation.y + angle_difference(jugador.rotation.y, e.mira)
	jugador.abre_escondite = e.abre
	# primero se agacha y luego se mete
	var tarda := clampf(Vector2(jugador.position.x - e.dentro.x, jugador.position.z - e.dentro.z).length() / 2.4, 0.9, 1.5)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(jugador.camara, "position", Vector3(0, e.ojos, 0), 0.7)
	t.tween_property(jugador.camara, "rotation:x", 0.0, 0.7)
	t.tween_property(jugador, "position", e.dentro, tarda).set_delay(0.3)
	t.tween_property(jugador, "rotation:y", jugador.centro_escondite, 0.9).set_delay(0.5)
	if k == "ropero":
		t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-4.5), 0.9).set_delay(0.9)
		t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(4.5), 0.9).set_delay(0.9)
	elif k == "tina":
		if _cortina == 1:
			_cortina = 0  # ya la movio el; otro dia sera
		t.tween_property(casa.cuartos.cortina, "scale:z", 1.42, 0.8).set_delay(0.6)
	await t.finished
	jugador.activo = true
	_metido = true
	_moviendo = false
	_t_aire = 0.4
	_t_empuja = 0.0


## Corre por estos puntos, volteando hacia donde va.
func _rodea(ruta: Array[Vector3]) -> void:
	var j := jugador
	for q in ruta:
		var d := q - j.position
		d.y = 0.0
		if d.length() < 0.25:
			continue
		var t := create_tween().set_parallel()
		var s := d.length() / 2.5
		t.tween_property(j, "position", q, s)
		t.tween_property(j, "rotation:y", j.rotation.y + angle_difference(j.rotation.y, atan2(-d.x, -d.z)), minf(s, 0.28))
		tocar("paso_luka%d" % randi_range(1, 3), -11)
		await t.finished


func _salir() -> void:
	if _moviendo or not _metido:
		return
	_moviendo = true
	_metido = false
	jugador.activo = false
	var e: Dictionary = ESCONDITES[escondite]
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	var tarda := 0.0
	if escondite == "ropero":
		tarda = 0.5
		tocar("puerta_ropero", -9)
		t.tween_property(casa.hoja_izq, "rotation:y", deg_to_rad(-62), 0.9)
		t.tween_property(casa.hoja_der, "rotation:y", deg_to_rad(62), 0.9)
	elif escondite == "tina":
		tarda = 0.3
		tocar("papel_suena", -10)
		t.tween_property(casa.cuartos.cortina, "scale:z", 1.0, 0.7)
	t.tween_property(jugador, "position", e.fuera, 0.9).set_delay(tarda)
	t.tween_property(jugador.camara, "position", Vector3(0, Jugador.OJOS, 0), 0.8).set_delay(tarda + 0.5)
	await t.finished
	if not _moviendo:
		return  # se desmayo mientras salia
	_afuera()
	jugador.activo = true


func _afuera() -> void:
	if escondite == "ropero":
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(casa.hoja_der, "rotation:y", deg_to_rad(18), 0.9)
	escondite = ""
	_metido = false
	_moviendo = false
	jugador.escondido = false


# ---------------------------------------------------------------- peligro

func _luz_prendida() -> bool:
	return jugador.linterna_on and jugador.tiene_linterna and not falla


## Lo que anda cerca se come la luz. No vuelve a prender hasta que se va.
func _muere_lampara() -> void:
	if falla:
		return
	falla = true
	if jugador.linterna_on:
		for f: float in [0.7, 0.35, 0.8, 0.2, 0.5, 0.12, 0.25, 0.05]:
			jugador.parpadeo = f
			await esperar(randf_range(0.09, 0.22))
		tocar("clic", -14)
	jugador.parpadeo = 0.0


## Nadie esta haciendo ruido ni pasa nada.
func _callado() -> bool:
	return not evento and jugador.activo and not jugador.escondido and not controles.nota and _t_libre - _ruido_en > 9.0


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
	_ruido_en = _t_libre
	tocar(["toca1", "toca2", "toca3"].pick_random(), 1, casa.manija(mejor) if mejor != "" else Vector3(0, 1.1, 1.0), 4.0)


## La jala y se mueve, pero algo la detiene del otro lado.
func _puerta_entrada(punto: Vector3) -> void:
	_jalones += 1
	var fuerte := mini(_jalones, 3)
	tocar(["cerrada4", "cerrada_sacude", "cerrada_fuerte"][fuerte - 1], 1, punto)
	_sacude(casa.entrada, 0.0, [1, 5, 2][fuerte - 1])


## Muy lejos relampaguea, sin lluvia. Su luz se mete por debajo de la puerta.
func _tormenta(dt: float) -> void:
	_t_rayo -= dt
	if _t_rayo > 0.0:
		return
	var viendo := jugador.position.z > -5.5 and absf(jugador.position.x) < 1.0 and jugador.ve(Vector3(0, 0.1, 0.9), 0.80)
	_t_rayo = randf_range(6.0, 11.0) if viendo else randf_range(14.0, 30.0)
	for f: float in [1.0, 0.25, 0.8, 0.4, 0.15, 0.0]:
		casa.rendija.set_shader_parameter("fuerza", f)
		await esperar(0.07)
	if viendo:
		await esperar(1.6)
		tocar("trueno", -24)


## Sin avisar: la lampara falla y se oyen pasos.
func _sorpresa() -> void:
	evento = true
	for f: float in [0.4, 1.0, 0.1, 0.8, 0.0, 0.5]:
		jugador.parpadeo = f
		await esperar(0.11)
	jugador.parpadeo = 1.0
	# empieza del lado contrario del pasillo
	_peligro(Vector3(0, 0.3, -14.5 if jugador.position.z > -7.5 else -0.2))


## Alguien camina hacia Luka. Tiene unos segundos para esconderse. Solo pasa una vez cada peligro.
func _peligro(origen: Vector3, segundos := PARA_ESCONDERSE) -> void:
	evento = true
	_origen = origen
	huyendo = true
	controles.apuro = true
	_miedo_meta = 1.0
	var n := 0
	var salvo := false
	while (n < segundos or _metido) and not salvo:
		if _metido:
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
		tocar("paso_lejos%d" % (1 + n % 3), lerpf(-8, -2, k), _origen.lerp(meta, k * 0.72), 4.0)
		if n % 7 == 5 and not falla:
			jugador.parpadeo = 0.25
			await esperar(0.12)
			if not falla:
				jugador.parpadeo = 1.0
		await esperar(1.0)
		n += 1
		while _moviendo:
			await cuadro()
	_fase = ""
	if salvo:
		_mareo_meta = 0.0
	else:
		await _lo_atrapan()
	huyendo = false
	controles.apuro = false
	if not ciclo:
		_calma()


## Espera, pero se fija si Luka sale.
func _aguanta(s: float) -> bool:
	while s > 0.0:
		await cuadro()
		s -= get_process_delta_time()
		if not _metido:
			return false
	return true


func _paso(i: int, db: float, p: Vector3) -> bool:
	tocar("paso_lejos%d" % (1 + i % 3), db, p, 3.5)
	return await _aguanta(1.0)


## Ya esta escondido. Regresa "salvo", "lejos" (salio antes de tiempo) o "cerca" (lo encontraron).
func _ronda(avance: float) -> String:
	var e: Dictionary = ESCONDITES[escondite]
	var lado := signf(e.dentro.x)
	var pasillo := Vector3(0, 0.3, e.z)
	var umbral := Vector3(lado * 0.8, 0.3, e.z)
	_fase = "lejos"
	_muere_lampara()
	if _t_lamp and _t_lamp.is_running():
		_t_lamp.kill()  # todavia no terminaba de prender
	else:
		_lamp_antes = _lamp
	_t_lamp = create_tween().set_parallel()
	_t_lamp.tween_property(self, "_lamp", 0.0, 2.5)
	if escondite == "cama":
		# todo se apaga, menos una pizca. No se prende nada despues
		casa.resto.visible = true
		_t_lamp.tween_property(casa.resto, "light_energy", RESTO, 2.5)
	var ini := _origen.lerp(pasillo, avance)
	for i in 4:
		if escondite == "cama" and i >= 2:
			# los pasos se detienen
			if not await _aguanta(1.1):
				return _se_fue("lejos")
		elif not await _paso(i, lerpf(-6, 0, i / 3.0), ini.lerp(pasillo, i / 3.0)):
			return _se_fue("lejos")
	_fase = "cerca"
	var primera := not puede_cosas.has("escondido")
	puede_cosas["escondido"] = true
	if escondite == "cama":
		# desde abajo de la cama, a oscuras, algo sin forma cruza el pasillo arrastrandose
		if not casa.puertas["248"].abierta:
			tocar("manija_lenta", 2, casa.manija("248"))
			if not await _aguanta(1.3):
				return _se_fue("cerca")
			_rechina("248", true, "rechina_mucho", 1)
			if not await _aguanta(3.2):
				return _se_fue("cerca")
		var de: float = e.z + (2.2 if _origen.z > e.z else -2.2)
		var a: float = e.z * 2.0 - de
		_arrastre = _sonido3("arrastra", Vector3(0, 0.3, 0), 4, 3.5)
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
			tocar("manija_lenta", 2, casa.manija(e.puerta))
			if not await _aguanta(1.3):
				return _se_fue("cerca")
			_rechina(e.puerta, true, SUENA[e.puerta][2], SUENA[e.puerta][3] + 4.0)
			if not await _aguanta(0.9):
				return _se_fue("cerca")
		for i in 3:
			if not await _paso(i, 2.0 + i, umbral.lerp(e.frente, i / 2.0)):
				return _se_fue("cerca")
		# se para enfrente. No se ve nada: solo se oye respirar
		tocar("tabla", -4, e.frente)
		if not await _aguanta(1.6):
			return _se_fue("cerca")
		tocar("respira_afuera", 2, e.frente + Vector3(lado * 0.5, 1.0, 0), 2.0)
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
		_miedo_meta = [0.62, 0.42, 0.22][i]
		var p := Vector3(-lado * 1.5, 1.2, e.z + [-2.0, 3.0, -5.0][i])
		p.z = clampf(p.z, -14.0, -0.5)
		tocar(_quejas.pop_back(), [-1.0, -8.0, -16.0][i], p, 4.0)
		if not await _aguanta([6.0, 5.5, 6.5][i]):
			return _se_fue("salvo")
	_miedo_meta = 0.1
	await _aguanta(2.0)
	return _se_fue("salvo")


var _quejas: Array = []
var _arrastre: AudioStreamPlayer3D
var _lamp_antes := 1.0
var _t_lamp: Tween
const RESTO := 0.20


func _se_fue(como: String) -> String:
	casa.sombra_fuerza(0.0)
	if _t_lamp and _t_lamp.is_running():
		_t_lamp.kill()
	_t_lamp = create_tween().set_parallel()
	_t_lamp.tween_property(self, "_lamp", _lamp_antes, 2.0)
	_t_lamp.tween_property(casa.resto, "light_energy", 0.0, 2.0)
	_t_lamp.chain().tween_property(casa.resto, "visible", false, 0.0)
	if como != "salvo" and is_instance_valid(_arrastre):
		_arrastre.stop()
		_arrastre.queue_free()
	return como


## No se escondio a tiempo, o salio antes. Corren hacia el y se detienen justo detras.
func _lo_atrapan() -> void:
	while _moviendo:
		await cuadro()
	_atrapado += 1
	jugador.activo = false
	controles._vec = Vector2.ZERO
	await _se_desmaya()
	velo.set_shader_parameter("negro", 1.0)
	jugador.caida = 0.0
	jugador.mareo = 0.0
	_mareo_meta = 0.0
	_parpado = 0.0
	_miedo_meta = 0.4
	await esperar(3.4)
	if _atrapado >= 3:
		# otra vez desde el principio
		ciclo = true
		get_tree().reload_current_scene()
		return
	falla = false
	jugador.parpadeo = 1.0
	if _atrapado == 1:
		await _despierta_cama()
	else:
		await _despierta_ropero()


## Se le doblan las rodillas y cae de lado. Alcanza a oir que algo llega junto a el.
func _se_desmaya() -> void:
	var j := jugador
	_mareo_meta = 1.0
	_miedo_meta = 0.55
	tocar("respira_luka", -5)
	var t := create_tween()
	t.tween_property(j, "caida", 0.42, 0.8).set_trans(Tween.TRANS_SINE)
	t.tween_property(j, "caida", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	tocar("cierra2", -3, null, 3.0, 0.55)
	tocar("tabla", -9, null, 3.0, 0.8)
	j.susto = 0.9
	create_tween().tween_property(j, "susto", 0.0, 0.5)
	await esperar(0.5)
	await _parpadea(1.0, 0.5)
	await esperar(0.35)
	_muere_lampara()
	_parpadea(0.42, 0.9)
	var atras := j.global_basis.z
	for i in 4:
		tocar("paso_lejos%d" % (1 + i % 3), -3.0 + i * 1.5, j.position + atras * (3.6 - i * 0.9) + Vector3(0, 0.2, 0), 1.3)
		await esperar(0.75)
	await _parpadea(1.0, 0.6)
	await esperar(0.4)
	tocar("respira_afuera", -1, j.position + atras * 0.4 + Vector3(0, 0.5, 0), 0.6)
	await _parpadea(0.62, 0.8)
	await _parpadea(1.0, 1.4)
	await esperar(0.5)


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
	_dentro = ""
	await fundir(0.0, 3.0)
	tocar("suspiro", -4)
	j.activo = true
	await esperar(4.0)
	j.activo = false
	tocar("papel_suena", -8)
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
		tocar("clic", -8)
	j.activo = true


## Encerrado a oscuras, y sin lo que traia: eso regreso a su lugar.
func _despierta_ropero() -> void:
	var j := jugador
	var e: Dictionary = ESCONDITES["ropero"]
	var traia := j.en_mano
	if traia != "":
		var n: Node3D = {"antena": casa.antena, "oso": casa.oso}[traia]
		n.reparent(_lugar[traia][0], false)
		n.transform = _lugar[traia][1]
		n.visible = true
		j.lleva("")
	j.escondido = true
	escondite = "ropero"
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
	_dentro = ""
	await fundir(0.0, 2.5)
	tocar("respira_luka", -6)
	_metido = true
	_t_empuja = 0.0
	j.activo = true


## Ya paso. Si estaba escondido, sale cuando quiera.
func _calma() -> void:
	_miedo_meta = 0.12
	falla = false
	jugador.parpadeo = 1.0
	if mecedora_fase == 1 and not casa.cuartos.nota.visible:
		# otra vez en su lugar, quieta y con la nota
		casa.cuartos.poner_silla()
		casa.cuartos.mecer(0.0)
		casa.cuartos.nota.visible = true
	evento = false
	_ruido_en = _t_libre
	_paso_susto(true)


# ---------------------------------------------------------------- bano (247)

## La primera vez la regadera se abre sola. Despues, una cosa distinta en cada visita hasta que se acaben.
## Solo no pasa nada si acaba de haber un susto. Lo que no alcanzo a ver no cuenta: se queda para la otra.
func _revisa_bano(dt: float) -> void:
	var c := casa.cuartos
	var adentro := _dentro == "247"
	var p := jugador.position
	var lejos := p.distance_to(Vector3(1.0, 0, -6.4))
	if _senal:
		# lo de la llave va solo. Cuando ya la tiene y se va, el bano queda como si nada
		if not c.llave.visible and not adentro and lejos > 3.2 and not evento and not _ve_tina():
			_senal = false
			c.senal.visible = false
			c.sangre.visible = false
		return
	if adentro:
		_t_bano += dt
		if _cortina == 0 and jugador.ve(CORTINA, 0.6):
			_vio_abierta = true
		if _bano in ["cortina", "sangre"]:
			_t_visto = _t_visto + dt if _luz_prendida() and jugador.ve(CORTINA if _bano == "cortina" else TINA, 0.72) else 0.0
			if _t_visto > 0.4:
				_vio_cerrada = _vio_cerrada or _bano == "cortina"
				_ya_vio_bano()
				_paso_susto(false)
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
	return etapa == "libre" and not evento and not huyendo and not jugador.escondido and not casa.cuartos.chorro.visible and _t_libre - _susto_fue > 45.0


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
			if _dentro == "247":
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
	if _azote and not evento and _dentro == "247":
		var p: Dictionary = casa.puertas["247"]
		if p.abierta and not p.mueve and jugador.position.x < 2.75 and jugador.position.x > 2.2 and jugador.ve(Vector3(1.17, 1.1, -6.42), 0.6):
			_azota_bano()
		return
	if _cortina != 1 or evento:
		return
	var antes := _tension
	if _dentro == "247":
		_tension = clampf(1.0 - (absf(jugador.position.x - 4.56) - 0.75) / 2.2, 0.0, 1.0)
	else:
		_tension = 0.0
	if _tension > 0.0:
		_miedo_meta = 0.25 + 0.70 * _tension
		_espera_sustos(30.0)
		_t_jadeo -= dt
		if _tension > 0.3 and _t_jadeo <= 0.0:
			_t_jadeo = 3.55
			tocar("respira_rapido", lerpf(-24.0, -7.0, _tension))
	elif antes > 0.0:
		_miedo_meta = 0.2


var _t_jadeo := 0.0


## Se abre despacito... y no hay nada.
func _abre_cortina() -> void:
	evento = true
	_cortina = 2
	_tension = 1.0
	_miedo_meta = 1.0
	jugador.quieto = true
	create_tween().tween_property(jugador, "susto", 1.0, 1.2)
	tocar("respira_rapido", -5)
	await esperar(2.2)
	tocar("cortina", 2, Vector3(4.56, 1.9, -6.8))
	var t := create_tween()
	for k: float in [2.30, 2.24, 2.02, 1.96, 1.70, 1.62, 1.34, 1.28, 1.0]:
		t.tween_property(casa.cuartos.cortina, "scale:z", k, randf_range(0.42, 0.58)).set_trans(Tween.TRANS_SINE)
	await esperar(1.35)
	tocar("respira_rapido", -5)
	await t.finished
	# silencio
	_tension = 0.0
	create_tween().tween_property(jugador, "susto", 0.0, 1.0)
	await esperar(1.5)
	tocar("suspiro", -3)
	_miedo_meta = 0.12
	jugador.quieto = false
	await esperar(3.0)
	evento = false
	_paso_susto(true)
	_azote = true  # el portazo es el remate de este mismo susto


## Justo cuando ya se iba.
func _azota_bano() -> void:
	_azote = false
	_atorada = true
	_paso_susto(true)
	_ruido_en = _t_libre
	tocar("azota_bano", 8, Vector3(1.17, 1.2, -6.42), 5.0)
	casa.mover_puerta("247", false, 0.13)
	await esperar(0.12)
	jugador.susto = 1.0
	create_tween().tween_property(jugador, "susto", 0.0, 0.8)
	_miedo_meta = 0.8
	await esperar(5.0)
	if not evento:
		_miedo_meta = 0.12


## Se abre sola. Sigue corriendo hasta que la vea; si se va sin verla, no cuenta.
func _abrir_agua() -> void:
	_bano = "abre"
	_espera_sustos(20.0)
	var p := Vector3(4.96, 1.6, -7.5)
	tocar("tuberia", 0, p)
	await esperar(1.3)
	casa.cuartos.chorro.visible = true
	_ruido_en = _t_libre
	_miedo_meta = 0.5
	_agua = _sonido3("regadera", p, 0, 3.0)
	_agua.stream.loop = true
	_agua.play()
	var corre := 0.0
	var visto := 0.0
	while casa.cuartos.chorro.visible and corre < (14.0 if visto > 0.5 else 45.0):
		await cuadro()
		corre += get_process_delta_time()
		if _dentro == "247" and _luz_prendida() and jugador.ve(p - Vector3(0, 0.4, 0), 0.66):
			visto += get_process_delta_time()
		elif _dentro != "247" and corre > 3.0 and visto <= 0.5 and jugador.position.distance_to(Vector3(1.0, 0, -6.4)) > 3.0:
			break
	if visto > 0.5 or not casa.cuartos.chorro.visible:
		_bano = "agua"
		_ya_vio_bano()
		_paso_susto(false)
	else:
		_bano = "ya"
	_cerrar_agua()


## Se cae hasta que este viendo hacia el espejo. Si no voltea, truena tantito.
func _espera_espejo(dt: float) -> void:
	var e := casa.cuartos.espejo.global_position
	var bien := _luz_prendida() and jugador.camara.global_position.distance_to(e) < 3.6 and jugador.ve(e, 0.74)
	_t_visto = _t_visto + dt if bien else 0.0
	if _t_visto > 0.35:
		_ya_vio_bano()
		_espejo()
		return
	if _t_bano > 6.0 and _t_libre - _ruido_en > 6.0:
		_ruido_en = _t_libre
		tocar("cerrada1", -9, e, 2.5, 1.5)


func _cerrar_agua() -> void:
	if not casa.cuartos.chorro.visible:
		return
	casa.cuartos.chorro.visible = false
	tocar("metal", -10, Vector3(4.96, 1.0, -7.8))
	_agua.queue_free()
	if not evento:
		_miedo_meta = 0.2


func _espejo() -> void:
	evento = true
	await casa.cuartos.tirar_espejo()
	tocar("vidrio", 4, Vector3(2.95, 0.3, -7.2), 5.0)
	_miedo_meta = 0.8
	await esperar(2.6)
	tocar("lamento", 0, Vector3(2.95, 1.2, -9.4), 4.0)
	await esperar(12.0)
	_miedo_meta = 0.2
	evento = false
	_paso_susto(true)


# ---------------------------------------------------------------- cuarto vacio (246)

## La primera vez solo esta la marca en el polvo. Al salir, el reloj regresa y empieza la cuenta.
func _entra_vacio() -> void:
	if mecedora_fase == 0 and entradas == 0 and jugador.tiene_linterna:
		entradas = 1


var _horas := 0  # 0: no ha salido el reloj. 1: ya esta. 4: ya dio las tres campanadas
## cuantos segundos espera, y que hora marca
const CAMPANADAS := [[25.0, 60.0], [15.0, 120.0], [5.0, 171.0]]


## Sale por completo y, en cuanto deja de verlo, aparece el reloj.
func _sale_vacio() -> void:
	if mecedora_fase > 0 or entradas != 1 or _horas > 0:
		return
	while jugador.ve(Cuartos.RELOJ + Vector3(0, 1.4, 0), 0.45) and casa.puertas["246"].abierta:
		await cuadro()
		if _dentro == "246":
			return  # no alcanzo a perderlo de vista
	if _horas > 0:
		return
	_horas = 1
	casa.cuartos.hora(0.0)
	for q: Array in CAMPANADAS:
		var falta: float = q[0]
		while falta > 0.0:
			await cuadro()
			if not evento and not huyendo:  # si esta pasando otra cosa, la cuenta espera
				falta -= get_process_delta_time()
		_ruido_en = _t_libre
		_espera_sustos(30.0)
		casa.cuartos.reloj.poner(q[1])
		tocar("campana", 4, Cuartos.RELOJ + Vector3(0, 1.8, 0), 9.0)
	entradas = 4
	_horas = 4


const CARATULA := Cuartos.RELOJ + Vector3(0.13, 1.88, 0)
var _t_reloj := 0.0


## Ya dio las tres. Lo demas no empieza hasta que este adentro viendo el reloj.
func _espera_reloj(dt: float) -> void:
	if mecedora_fase > 0 or _horas != 4:
		return
	var bien := _dentro == "246" and jugador.position.x < -1.7 and not evento and not huyendo and jugador.activo and not controles.nota and jugador.ve(CARATULA, 0.80)
	_t_reloj = _t_reloj + dt if bien else 0.0
	if _t_reloj > 0.5:
		_t_reloj = 0.0
		_reloj_loco()


var _encerrado := false


## La puerta se azota detras de el, y ya no abre hasta que pase todo.
func _encierra() -> void:
	_encerrado = true
	var d: Dictionary = casa.puertas["246"]
	while d.mueve:
		await cuadro()
	if d.abierta:
		casa.mover_puerta("246", false, 0.13)
		await esperar(0.11)
		tocar("azota_251", 3, Vector3(-1.17, 1.2, -2.0), 3.5)
		jugador.susto = 0.9
		create_tween().tween_property(jugador, "susto", 0.0, 0.9)
	else:
		tocar("cerrada3", 2, casa.manija("246"))
		_sacude(d.nodo, -PI / 2)


## Se queda encerrado. Las manecillas se vuelven locas y, en ese momento, todo se pone negro.
func _reloj_loco() -> void:
	evento = true
	mecedora_fase = 1
	_horas = 5
	var c := casa.cuartos
	var arriba := Cuartos.RELOJ + Vector3(0, 1.8, 0)
	c.callar_reloj()
	_encierra()
	await esperar(1.7)
	var s := _sonido3("tictac_rapido", arriba, 1, 4.0)
	s.stream.loop = true
	s.play()
	# suena para que voltee. No giran hasta que las este viendo
	var visto := 0.0
	while visto < 0.35:
		await cuadro()
		visto = visto + get_process_delta_time() if jugador.ve(CARATULA, 0.80) else 0.0
	s.pitch_scale = 1.3
	s.volume_db = 4.0
	_miedo_meta = 0.6
	var m := 171.0
	var t := 0.0
	while t < 1.7:
		await cuadro()
		var dt := get_process_delta_time()
		t += dt
		m += 1500.0 * pow(t / 1.7, 2.0) * dt
		c.reloj.poner(m)
	s.queue_free()
	await _negro(c)
	_mecedora()


## Diez segundos sin ver nada. Las puertas de toda la casa se abren y se azotan.
func _negro(c: Cuartos) -> void:
	falla = true
	jugador.parpadeo = 0.0
	tocar("clic", -4)
	velo.set_shader_parameter("negro", 1.0)
	jugador.quieto = true  # puede voltear, pero no irse
	# la silla ya esta ahi, aunque no la vea
	var p := _a_espaldas()
	if p == Vector3.INF:
		p = Cuartos.SILLA
	var hacia := jugador.position - p
	c.poner_silla(p, atan2(-hacia.x, -hacia.z))
	c.mecer(0.0)
	c.reloj.poner(180.0)
	# sin corazon: ese nada mas avisa cuando hay que esconderse. Aqui lo que se oye es su respiracion
	_miedo_meta = 0.8
	tocar("respira_rapido", -6)
	await esperar(0.55)
	_azotando = true
	var i := 0
	for k: String in casa.puertas:
		_azota_sola(k, 0.17 * i)
		i += 1
	await esperar(4.2)
	tocar("respira_rapido", -4)
	await esperar(5.2)
	_azotando = false
	await esperar(0.9)
	# y de golpe, nada
	await esperar(1.3)
	velo.set_shader_parameter("negro", 0.0)
	jugador.quieto = false


var _azotando := false
const PORTAZOS := ["azota_251", "cierra1", "azota_bano", "cierra2", "azota_final"]


func _azota_sola(k: String, espera: float) -> void:
	await esperar(espera)
	var n: Node3D = casa.puertas[k].nodo
	var choca: CollisionShape3D = n.get_meta("choque")
	choca.set_deferred("disabled", true)
	casa.puertas[k].mueve = true
	var cerrada := deg_to_rad(Casa.PUERTAS[k][1])
	var abierta := lerpf(cerrada, deg_to_rad(Casa.PUERTAS[k][2]), 0.62)
	var m := casa.manija(k)
	while _azotando:
		var s := randf_range(0.20, 0.34)
		create_tween().tween_property(n, "rotation:y", abierta, s)
		if randf() < 0.45:
			tocar(SUENA[k][2], -7, m, 3.0, randf_range(1.5, 1.9))
		await esperar(s + randf_range(0.05, 0.40))
		create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).tween_property(n, "rotation:y", cerrada, 0.13)
		await esperar(0.11)
		tocar(PORTAZOS.pick_random(), randf_range(-5.0, 0.0), m, 4.5, randf_range(0.84, 1.18))
		await esperar(randf_range(0.20, 0.75))
	# la del 246 no abre hasta que vea la mecedora
	n.rotation.y = cerrada
	casa.puertas[k].abierta = false
	casa.puertas[k].mueve = false


## Se mece sola, siempre atras de el. Y entonces hay que esconderse.
func _mecedora() -> void:
	falla = true
	jugador.parpadeo = 0.0
	_miedo_meta = 0.8
	var c := casa.cuartos
	var p := _a_espaldas()
	var limite := 20.0
	while p == Vector3.INF and limite > 0.0:
		await cuadro()  # anda donde no cabe
		limite -= get_process_delta_time()
		p = _a_espaldas()
	if p == Vector3.INF:
		p = Cuartos.SILLA
	var hacia := jugador.position - p
	c.poner_silla(p, atan2(-hacia.x, -hacia.z))
	c.mecer(0.15)
	# se oye atras. Al voltear, la lampara todavia alcanza a ensenarla
	var s := _sonido3("mecedora", p + Vector3(0, 0.4, 0), 3, 3.0)
	s.stream.loop = true
	s.play()
	var visto := 0.0
	var t := 0.0
	var toca := 0.0
	# no lo deja salir hasta que la vea. Si no voltea, lo llama otra vez
	while visto < 2.4 and t < 90.0:
		await cuadro()
		var dt := get_process_delta_time()
		t += dt
		if jugador.ve(p + Vector3(0, 0.6, 0), 0.74) and _junto_a(p):
			visto += dt
		if fposmod(t, 7.0) < 5.0 and fposmod(t, 7.0) + dt >= 5.0 and visto == 0.0:
			tocar("respira_afuera", 3, p + Vector3(0, 1.1, 0), 2.0)
		toca -= dt
		if toca <= 0.0:
			toca = randf_range(0.05, 0.22)
			jugador.parpadeo = [0.0, 0.12, 0.35, 0.75, 0.95].pick_random()
	# cada vez mas fuerte, y se apaga todo
	jugador.parpadeo = 0.0
	tocar("clic", -10)
	c.mecer(0.24)
	create_tween().tween_property(s, "volume_db", 7.0, 1.5)
	tocar("respira_afuera", 2, jugador.position + jugador.global_basis.z * 0.8 + Vector3(0, 1.3, 0), 2.0)
	_quita_mecedora(s, p)
	await esperar(1.1)
	# ahora si: regresa la luz, la puerta se abre sola y el corazon le dice que corra
	falla = false
	for f: float in [0.15, 0.8, 0.0, 0.5, 1.0]:
		jugador.parpadeo = f
		await esperar(0.08)
	_encerrado = false
	_rechina("246", true, "rechina_251", 1.0)
	await esperar(0.7)
	_peligro(p + Vector3(0, 0.3, 0))


## Sigue meciendose hasta que la deja de ver. Se calla de golpe.
func _quita_mecedora(s: AudioStreamPlayer3D, p: Vector3) -> void:
	await esperar(2.0)
	while evento and not _metido and (_junto_a(p) or jugador.position.distance_to(p) < 3.0):
		await cuadro()
	if is_instance_valid(s):
		s.queue_free()
	if not casa.cuartos.nota.visible:
		casa.cuartos.quitar_silla()


## Estan en el mismo cuarto, o se alcanza a ver por la puerta del 246.
func _junto_a(p: Vector3) -> bool:
	var o := jugador.position
	if absf(o.x) > 1.17 and o.x > 0.0:
		return false
	if (o.x < -1.17) == (p.x < -1.17):
		return o.x > -1.17 or o.z > -5.1
	var z := lerpf(o.z, p.z, (-1.17 - o.x) / (p.x - o.x))
	return casa.puertas["246"].abierta and z < -1.68 and z > -2.42


## Un lugar libre atras de Luka, que no estorbe la salida. INF si no cabe.
func _a_espaldas() -> Vector3:
	var o := jugador.position
	var f := -jugador.global_basis.z
	var lugares: Array[Vector3] = []
	for x: float in [-4.9, -4.3, -3.7, -3.1, -2.5]:
		for z: float in [-0.75, -1.35, -2.0, -2.65, -3.25, -3.85, -4.45]:
			if not (x < -4.6 and z < -3.6) and not (x > -2.7 and z < -1.2 and z > -2.8):
				lugares.append(Vector3(x, 0, z))
	for z: float in [-0.9, -1.45, -2.05, -4.35, -5.2, -7.6, -8.4]:
		lugares.append(Vector3(0.66, 0, z))
	var mejor := Vector3.INF
	var puntos := -99.0
	for p in lugares:
		var d := p - o
		d.y = 0.0
		var l := d.length()
		if l < 1.25 or l > 3.6 or not _junto_a(p) or p.distance_to(casa.silla.position) < 0.9:
			continue
		var atras := -d.normalized().dot(f)
		if atras < -0.40:
			continue  # ahi si la veria aparecer
		var v := atras * 2.0 - absf(l - 1.8) * 0.6
		if v > puntos:
			puntos = v
			mejor = p
	return mejor


const ACERTIJO := ["|Somos doce hermanos", "|y nunca llegamos arriba.", "|Nos falta uno.", "I|Vive en una cama.", "V|Siéntalo con nosotros.", "II|Lo miras a los ojos,", "|pero no te ve."]


func _leer_nota() -> void:
	tocar("papel_suena", -6)
	jugador.activo = false
	controles._vec = Vector2.ZERO
	controles.renglones = ACERTIJO
	controles.nota = load("res://arte/texturas/hoja.png")
	if not puede_cosas.has("toca_nota"):
		puede_cosas["toca_nota"] = true
		await esperar(3.0)
		if controles.nota:
			_ruido_en = _t_libre
			_espera_sustos(75.0)
			tocar("toca2", 2, casa.manija("246"), 3.5)  # atras de el


func _cerrar_nota() -> void:
	controles.nota = null
	tocar("papel_suena", -10)
	jugador.activo = true
	mecedora_fase = 2


# ---------------------------------------------------------------- la escalera

const LA_V := 3  # el escalon donde va, contando desde cero


## Solo se queda en el de la V. En cualquier otro se cae y rueda hasta abajo.
func _sienta_oso(i: int) -> void:
	evento = true
	var o := casa.oso
	jugador.lleva("")
	o.reparent(casa)
	o.position = Vector3(0.05, (i + 1) * 0.24, -12.92 - i * 0.3)
	o.rotation = Vector3.ZERO
	o.visible = true
	tocar("papel_suena", -10)
	if i != LA_V:
		await esperar(0.9)
		await _rueda_oso(i)
		evento = false
		_ruido_en = _t_libre
		return
	puede_cosas["oso_puesto"] = true
	if puede_cosas.has("tele"):
		_abre_arriba()
		return
	# falta lo del radio y la tele: lo llama mas fuerte, hasta el pasillo
	await esperar(1.6)
	tocar("tabla", 5, Vector3(0, 2.6, -15.4), 6.0)
	await esperar(1.2)
	if _tele == 1:
		_estatica_tele()
	elif not radio_listo:
		estatica.max_distance = 0.0
		estatica.unit_size = 4.0
		estatica.volume_db = 6.0
	evento = false


func _rueda_oso(i: int) -> void:
	var o := casa.oso
	var t := create_tween()
	t.tween_property(o, "rotation:x", 0.55, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for j in range(i, -1, -1):
		var giro := 0.55 + (i - j + 1) * 1.45
		t.tween_property(o, "position:z", -12.92 - (j - 1) * 0.3 + (0.12 if j == 0 else 0.0), 0.21)
		t.parallel().tween_property(o, "position:y", j * 0.24 + 0.10, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(o, "rotation:x", giro, 0.21)
		t.tween_callback(func() -> void: tocar("paso_luka%d" % (1 + j % 3), -4, o.global_position, 2.5, 0.72))
	t.tween_property(o, "rotation", Vector3(-PI / 2, 0.7, 0), 0.16)
	t.parallel().tween_property(o, "position", Vector3(0.14, 0.085, -12.42), 0.16)
	await t.finished
	tocar("papel_suena", -12, o.global_position)


## Ya sento al oso y ya vio la tele, pero no estaba ahi: lo llama, y se abre cuando este viendo.
func _espera_arriba(dt: float) -> void:
	if not puede_cosas.has("oso_puesto") or not puede_cosas.has("tele") or puede_cosas.has("arriba"):
		return
	if evento or huyendo or jugador.escondido or not jugador.activo or controles.nota or _t_libre - _susto_fue < 5.0:
		return
	_espera_sustos(15.0)
	if jugador.position.z < -9.8 and absf(jugador.position.x) < 1.0 and jugador.ve(Vector3(0, 1.3, -14.0), 0.85):
		_abre_arriba()
		return
	_t_llama -= dt
	if _t_llama <= 0.0:
		_t_llama = 11.0
		tocar("tabla", 7, Vector3(0, 1.4, -14.0), 7.0)


var _t_llama := 0.0


func _abre_arriba() -> void:
	evento = true
	puede_cosas["arriba"] = true
	await esperar(2.8)
	_miedo_meta = 0.7
	# alguien baja de donde no hay nada
	for i in 6:
		tocar("paso_lejos%d" % (1 + i % 3), -4 + i, Vector3(0, 4.2, -17.0 + i * 0.35), 4.0)
		await esperar(0.85)
	await fundir(1.0, 0.06)  # un parpadeo de Luka
	tocar("azota_final", 5, Vector3(0, 3.2, -15.7), 5.0)
	casa.abrir_techo()
	await esperar(0.9)
	await fundir(0.0, 0.5)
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
	_cae_espejo = true
	titulo.text = "Cuarto 251"
	pie.text = "Falta el piso de arriba.\nToca para jugar otra vez"
	titulo.modulate.a = 1.0
	await esperar(2.5)
	create_tween().tween_property(pie, "modulate:a", 0.8, 1.0)
	etapa = "fin"
	controles.jugando = false
