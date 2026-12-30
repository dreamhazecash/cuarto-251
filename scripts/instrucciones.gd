class_name Instrucciones
extends Control
## Tres consejos a media luz, antes de empezar. Tambien se leen desde la pausa.

signal termino

const CONSEJOS := ["No te quedes en un solo cuarto.", "Fíjate bien.\nLas cosas cambian.", "Si oyes pasos o tu lámpara falla,\nescóndete. Y apaga la luz."]

var desde_pausa := false
var _n := -1
var _t := 0.0
var _fin := false
var _fuerza := 0.0
var _meta := 1.0
var _luz: ShaderMaterial
var _letra: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := ColorRect.new()
	fondo.color = Color(0.115, 0.082, 0.052)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	_letra = Label.new()
	_letra.add_theme_font_override("font", load("res://arte/fuentes/ReenieBeanie.ttf"))
	_letra.add_theme_font_size_override("font_size", 84)
	_letra.add_theme_color_override("font_color", Color(0.93, 0.87, 0.72))
	_letra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_letra)
	var sombra := ColorRect.new()
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_luz = ShaderMaterial.new()
	_luz.shader = load("res://scripts/consejo.gdshader")
	sombra.material = _luz
	add_child(sombra)
	for c: Control in [fondo, sombra, _letra]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sigue()


func _suena(n: String, db: float) -> void:
	var a := AudioStreamPlayer.new()
	a.stream = load("res://arte/sonidos/%s.ogg" % n)
	a.volume_db = db
	add_child(a)
	a.play()


func _sigue() -> void:
	_n += 1
	_t = 0.0
	if _n < CONSEJOS.size():
		_letra.text = CONSEJOS[_n]
		_fuerza = 0.0
		return
	_fin = true
	if desde_pausa:
		termino.emit()
		queue_free()
		return
	# se apaga la luz y alguien da un solo paso
	_meta = 0.0
	_fuerza = 0.0
	_suena("clic", -6)
	await get_tree().create_timer(1.5).timeout
	_suena("paso_lejos2", 0)
	await get_tree().create_timer(1.9).timeout
	termino.emit()
	queue_free()


func _process(dt: float) -> void:
	_t += dt
	_fuerza = move_toward(_fuerza, _meta, dt * 1.6)
	var tiembla := 1.0 if sin(_t * 3.1) + sin(_t * 7.7) + sin(_t * 17.0) > -1.8 else 0.35
	_luz.set_shader_parameter("fuerza", _fuerza * tiembla * (0.94 + 0.06 * sin(_t * 23.0)))
	_luz.set_shader_parameter("centro", Vector2(0.5 + 0.05 * sin(_t * 0.7 + _n) + 0.004 * sin(_t * 9.0), 0.5 + 0.04 * sin(_t * 0.9 + 1.0)))
	_luz.set_shader_parameter("ancho", size.x / maxf(size.y, 1.0))


func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch or e is InputEventKey or e is InputEventScreenDrag):
		return
	get_viewport().set_input_as_handled()
	if not _fin and _t > 0.7 and e is not InputEventScreenDrag and e.pressed and not e.is_echo():
		_sigue()
