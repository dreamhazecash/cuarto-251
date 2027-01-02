class_name Menu
extends Parte
## El logo, el menu y como empieza la partida.

static var idioma := "es"        # por ahora solo cambia el letrero
var _idiomas := {}
var _t_titulo: Tween
var _menu: Instrucciones
var _aviso: Aviso
var _logo: Hefe
var _mudo := false
var _otra_vez := false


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
	juego.titulo = _letrero(capa, "ReenieBeanie.ttf", 170, 0.18, 0.62)
	juego.pie = _letrero(capa, "PatrickHand-Regular.ttf", 30, 0.60, 0.82)
	for d: Array in [["es", "Español", 0.30, 0.49], ["en", "English", 0.51, 0.70]]:
		var l := _letrero(capa, "ReenieBeanie.ttf", 50, 0.85, 0.98)
		l.text = d[1]
		l.anchor_left = d[2]
		l.anchor_right = d[3]
		_idiomas[d[0]] = l


## Por ahora es de adorno: se prende el que tocas, como con una lampara que falla.
func _elige_idioma(k: String) -> void:
	idioma = k
	juego.tocar("clic", -8)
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


## El logo. Sale solo, en cuanto abre el juego. Si el celular esta parado, espera a que lo volteen.
## En la pagina, si nadie ha tocado sale callado. Si lo tocan, empieza otra vez, ya con sonido.
func _hefe() -> void:
	Juego.hefe_visto = true
	juego.velo.set_shader_parameter("negro", 1.0)
	juego.etapa = "hefe"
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
	juego.etapa = "aviso"
	_aviso = Aviso.new()
	juego._capa.add_child(_aviso)
	await _aviso.termino
	_aviso.queue_free()
	_aviso = null
	juego.etapa = "titulo"
	_titulo()


func _pon_logo() -> void:
	_logo = Hefe.new()
	juego._capa.add_child(_logo)
	await _logo.termino
	_logo.queue_free()
	_logo = null


## Le pregunta algo a la pagina. En la app no hay pagina: todo esta listo.
func _pagina(que: String) -> bool:
	return not OS.has_feature("web") or bool(JavaScriptBridge.eval("!window.cuarto || window.cuarto." + que, true))


func _titulo() -> void:
	juego.velo.set_shader_parameter("negro", 1.0)
	_menu = _consejos(true)
	juego._capa.move_child(_menu, juego.titulo.get_index())
	_acomoda(true)
	juego.titulo.text = "Cuarto 251"
	juego.pie.text = "Ponte audífonos y apaga la luz. Toca la pantalla para empezar"
	_t_titulo = create_tween()
	_t_titulo.tween_property(juego.titulo, "modulate:a", 1.0, 1.2)
	_t_titulo.tween_property(juego.pie, "modulate:a", 0.8, 0.8)
	for i: String in _idiomas:
		_idiomas[i].add_theme_color_override("font_color", Color(1.0, 0.86, 0.58) if i == idioma else Color(0.88, 0.84, 0.74))
		_t_titulo.parallel().tween_property(_idiomas[i], "modulate:a", 1.0 if i == idioma else 0.20, 0.8)


func _toque(donde: Vector2) -> void:
	if juego.etapa == "titulo":
		for i: String in _idiomas:
			if _idiomas[i].get_global_rect().grow(14).has_point(donde):
				_t_titulo.kill()
				juego.titulo.modulate.a = 1.0
				juego.pie.modulate.a = 0.8
				_elige_idioma(i)
				return
		juego.etapa = "inicio"
		_jugar()
	elif juego.etapa == "hefe" and _logo:
		_logo.saltar(_mudo)
		_otra_vez = _otra_vez or _mudo
		_mudo = false
	elif juego.etapa == "aviso" and _aviso:
		if _aviso.toca(donde) != "":
			juego.tocar("clic", -6)
	elif juego.etapa == "fin":
		juego.etapa = "recarga"
		get_tree().reload_current_scene()


func _consejos(en_menu: bool) -> Instrucciones:
	var i := Instrucciones.new()
	i.menu = en_menu
	juego._capa.add_child(i)
	return i


## En el menu el titulo va arriba, para que quepan las instrucciones. Al final va en medio.
func _acomoda(en_menu: bool) -> void:
	juego.titulo.add_theme_font_size_override("font_size", 128 if en_menu else 170)
	juego.titulo.anchor_top = 0.01 if en_menu else 0.18
	juego.titulo.anchor_bottom = 0.22 if en_menu else 0.62
	juego.pie.add_theme_font_size_override("font_size", 29 if en_menu else 30)
	juego.pie.anchor_top = 0.75 if en_menu else 0.60
	juego.pie.anchor_bottom = 0.84 if en_menu else 0.82


func _jugar() -> void:
	_t_titulo.kill()
	juego.tocar("clic", -6)
	for l: Label in _idiomas.values():
		l.visible = false
	if not Juego.intro_vista:
		juego.titulo.modulate.a = 0.0
		juego.pie.modulate.a = 0.0
		await _menu.empieza()
		_acomoda(false)
		await juego.llegada._intro()
		return
	var t := create_tween().set_parallel()
	t.tween_property(juego.titulo, "modulate:a", 0.0, 1.0)
	t.tween_property(juego.pie, "modulate:a", 0.0, 0.6)
	t.tween_property(_menu, "modulate:a", 0.0, 0.8)
	await juego.esperar(1.0)
	_menu.queue_free()
	_acomoda(false)
	juego.llegada._despierta_251()
