class_name Juego
extends Node3D
## Junta todo: lo que comparten los cuartos, los sonidos y lo que se revisa en cada cuadro.

# cada pedazo de la partida, en scripts/partes
var menu := Menu.new()
var llegada := Llegada.new()
var manos := Manos.new()
var sala := Sala.new()
var bano := Bano.new()
var vacio := Vacio.new()
var escalera := Escalera.new()
var escondites := Escondites.new()
var peligro := Peligro.new()
var sustos := Sustos.new()

# lo que comparten todos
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
var puede_cosas := {}
var _dentro := ""
var _capa: CanvasLayer
var _t_libre := 0.0
var _ruido_en := -99.0   # cuando sono lo ultimo fuerte
var etapa := "titulo"
static var hefe_visto := false   # el logo sale una vez, al abrir el juego
static var intro_vista := false  # al repetir la partida ya no sale
static var ciclo := false        # lo atraparon tres veces: todo empieza de nuevo
var _tension := 0.0
var _entorno: Environment
var viento: AudioStreamPlayer
var mama: Mama
var _t_latido := 0.0
var _miedo_meta := 0.12
var _lamp := 1.0
var _era_251 := true
var _ojos := 0.0
var _vista: ColorRect      # lo que ve cuando se marea
var _t_medir := 0.0
var _cuadros := 0


func _ready() -> void:
	for p: Parte in [menu, llegada, manos, sala, bano, vacio, escalera, escondites, peligro, sustos]:
		p.juego = self
		add_child(p)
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
	sustos._ente_turno = randi() % 2
	controles.hay_linterna = false
	add_child(jugador)
	jugador.position = Vector3(0, 0, 0.35)
	menu._letras(capa)
	controles.voltear.connect(jugador.mirar)
	controles.toco.connect(manos._toco)
	controles.cerrar_nota.connect(vacio._cerrar_nota)
	controles.luz.connect(manos._boton_luz)
	controles.toque.connect(menu._toque)
	controles.consejos.connect(func() -> void: menu._consejos(false))
	controles.reiniciar.connect(get_tree().reload_current_scene)
	latido = _sonido("latido", -20)
	estatica = _sonido3("estatica", Vector3(-5.4, 0.9, -7.5), -80, 0.9)
	estatica.max_distance = 5.5  # solo se oye al asomarse a ese cuarto
	estatica.stream.loop = true
	if ciclo:
		ciclo = false
		velo.set_shader_parameter("negro", 1.0)
		llegada._despierta_251()
	elif hefe_visto:
		menu._titulo()
	else:
		menu._hefe()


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


func _process(dt: float) -> void:
	jugador.miedo = move_toward(jugador.miedo, _miedo_meta, dt * 0.35)
	velo.set_shader_parameter("orilla", 0.72 + 0.6 * jugador.miedo)
	jugador.mareo = move_toward(jugador.mareo, 0.0 if jugador.escondido else peligro._mareo_meta, dt * 0.6)
	_vista.visible = jugador.mareo > 0.0 or peligro._parpado > 0.0
	if _vista.visible:
		_vista.material.set_shader_parameter("mareo", jugador.mareo)
		_vista.material.set_shader_parameter("parpado", peligro._parpado)
	if (huyendo or jugador.escondido or _tension > 0.0) and jugador.miedo > 0.3:
		_t_latido -= dt
		if _t_latido <= 0.0:
			_t_latido = lerpf(1.15, 0.52 - 0.14 * _tension, jugador.miedo)
			latido.volume_db = lerpf(-22, -6.5, jugador.miedo)
			latido.play()
		escondites._t_aire -= dt
		if escondites._t_aire <= 0.0 and escondites._metido:
			escondites._t_aire = lerpf(5.5, 3.6, jugador.miedo)
			tocar("respira_luka", lerpf(-24, -9, jugador.miedo))
	if etapa == "libre":
		_t_libre += dt
		sustos._tormenta(dt)
		sustos._reloj_sustos(dt)
		bano._cerca_cortina(dt)
		vacio._espera_reloj(dt)
		sustos._ayuda(dt)
		sustos._ayuda_llave(dt)
		escalera._espera_arriba(dt)
	if escondites._metido and not controles.nota:
		# empujar la palanca tambien sirve para salir
		escondites._t_empuja = escondites._t_empuja + dt if controles.mover().length() > 0.6 else 0.0
		if escondites._t_empuja > 0.7:
			escondites._salir()
	var ti := Time.get_ticks_msec() * 0.001
	var chis := 1.0 if sin(ti * 2.3) + sin(ti * 5.1) + sin(ti * 11.7) > -1.9 else 0.35
	casa.lampara_fuerza(_lamp * chis)
	for l in casa.numeros:
		l.visible = jugador.luz.visible
	_brillos()
	_a_oscuras(dt)
	manos._t_asco -= dt
	var c := jugador.camara.global_transform
	var hacia := Vector3(4.35, 0.1, -3.35) - c.origin
	var rebota := smoothstep(5.0, 2.5, hacia.length()) * smoothstep(0.55, 0.85, hacia.normalized().dot(-c.basis.z))
	casa.rebote.set_shader_parameter("fuerza", 0.0 if not jugador.luz.visible else 0.085 * rebota * jugador.luz.light_energy / 7.0)
	_cuidar_velocidad(dt)
	_revisar()


## Sin lampara nada mas ve lo que tiene cerca. Lo demas de la casa apenas se adivina.
func _a_oscuras(dt: float) -> void:
	var busca := etapa == "buscar_linterna"
	# cuando hay peligro, o esta escondido, se ve igual que siempre
	var apago := etapa == "libre" and not jugador.linterna_on and not evento and not huyendo and not jugador.escondido
	_ojos = move_toward(_ojos, 1.0 if busca or apago or vacio._desatada else 0.0, dt * (0.22 if busca else 0.8))
	_entorno.ambient_light_energy = lerpf(0.16, 0.34, _ojos)
	_entorno.fog_density = lerpf(0.085, 0.125, _ojos)
	jugador.cerca = _ojos


## La llave, la antena y la hoja nada mas se ven con la lampara. Lo de metal, ademas, brilla al pasarle la luz.
func _brillos() -> void:
	var luz := jugador.luz.visible
	var cu := casa.cuartos
	if cu.chorro.visible or cu.chorrito.visible:
		# el agua se ve si la alumbra; si no, apenas
		var da := (Vector3(4.96, 1.0, -7.3) if cu.chorro.visible else Cuartos.PICO) - jugador.camara.global_position
		cu.luz_agua(0.14 + 0.86 * clampf(jugador.luz.light_energy / 7.0, 0.0, 1.0) * smoothstep(0.55, 0.88, da.normalized().dot(-jugador.luz.global_basis.z)) if luz else 0.14)
	var t := Time.get_ticks_msec() * 0.001
	for n: Node3D in casa.brillitos:
		if not n.is_visible_in_tree():
			continue
		for h: Node3D in n.get_children():
			h.visible = luz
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
	var c := casa.cuartos
	if n != c.llave:
		return true
	return manos._sin_tapa and not manos._tapa_mueve if c.llave_en == "taza" else c.llave_a_la_vista()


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
	if _era_251 and etapa not in ["hefe", "aviso", "titulo", "intro", "inicio", "corre"] and not jugador.ve(Vector3(-0.98, 1.1, -2.0), 0.35):
		# deja de verla y ya no es el 251
		_era_251 = false
		casa.numero_puerta(casa.puerta_251, "246")
	if etapa in ["hefe", "aviso", "titulo", "intro", "corre"]:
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
			vacio._entra_vacio()
		elif antes == "246":
			vacio._sale_vacio()
	for k: String in ["245", "246", "247"]:
		var d: Dictionary = casa.puertas[k]
		var lejos := k == "245" and vacio._desatada and p.z > -7.0  # a oscuras no se alcanza a ver; asi no se traba
		casa.ver_cuarto(k, (d.abierta or d.mueve or _dentro == k) and not lejos)
