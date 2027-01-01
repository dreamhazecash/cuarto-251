class_name Instrucciones
extends Control
## Las instrucciones a media luz. Salen en el menu, debajo del titulo, y tambien desde la pausa.

const TEXTO := "Fíjate bien. Algo puede verse diferente.\nInteractúa con todo: toca, abre y agarra lo que veas.\nResuelve los acertijos.\nSi tu corazón late muy rápido, algo se acerca. Escóndete:\ncamas, armarios, escritorios... No siempre habrá uno cerca.\nNo salgas hasta que todo se calme."

var menu := false  # en el menu los toques los atiende principal.gd
var _t := 0.0
var _fin := false
var _fuerza := 0.0
var _meta := 1.0
var _luz: ShaderMaterial
var _letra: Label
var _grande: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := ColorRect.new()
	fondo.color = Color(0.115, 0.082, 0.052)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	_letra = _renglones(TEXTO, 46 if menu else 50, 0.22 if menu else 0.03, 0.73)
	_letra.add_theme_constant_override("line_spacing", 0 if menu else 5)
	_grande = _renglones("NO ESTÁS SOLO", 128, 0.30 if menu else 0.70, 0.70 if menu else 0.98)
	_grande.modulate.a = 0.0
	var sombra := ColorRect.new()
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_luz = ShaderMaterial.new()
	_luz.shader = load("res://scripts/consejo.gdshader")
	sombra.material = _luz
	add_child(sombra)
	for c: Control in [fondo, sombra]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if menu:
		return
	var t := create_tween()
	t.tween_interval(1.4)
	t.tween_property(_grande, "modulate:a", 1.0, 0.25)


func _renglones(texto: String, tam: int, arriba: float, abajo: float) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", load("res://arte/fuentes/ReenieBeanie.ttf"))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", Color(0.93, 0.87, 0.72))
	l.anchor_right = 1.0
	l.anchor_top = arriba
	l.anchor_bottom = abajo
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _suena(n: String, db: float) -> void:
	var a := AudioStreamPlayer.new()
	a.stream = load("res://arte/sonidos/%s.ogg" % n)
	a.volume_db = db
	add_child(a)
	a.play()


## Al empezar se va todo y queda una sola frase; luego tambien esa, y alguien da un solo paso.
func empieza() -> void:
	_letra.visible = false
	_grande.modulate.a = 1.0
	_suena("clic", -8)
	await get_tree().create_timer(1.3).timeout
	_meta = 0.0
	_fuerza = 0.0
	_suena("clic", -6)
	await get_tree().create_timer(1.5).timeout
	_suena("paso_lejos2", 0)
	await get_tree().create_timer(1.9).timeout
	queue_free()


func _process(dt: float) -> void:
	_t += dt
	_fuerza = move_toward(_fuerza, _meta, dt * 1.6)
	var tiembla := 1.0 if sin(_t * 3.1) + sin(_t * 7.7) + sin(_t * 17.0) > -1.8 else 0.35
	_luz.set_shader_parameter("fuerza", _fuerza * tiembla * (0.94 + 0.06 * sin(_t * 23.0)))
	_luz.set_shader_parameter("centro", Vector2(0.5 + 0.05 * sin(_t * 0.7) + 0.004 * sin(_t * 9.0), 0.5 + 0.04 * sin(_t * 0.9 + 1.0)))
	_luz.set_shader_parameter("ancho", size.x / maxf(size.y, 1.0))


func _input(e: InputEvent) -> void:
	if menu or not (e is InputEventScreenTouch or e is InputEventKey or e is InputEventScreenDrag):
		return
	get_viewport().set_input_as_handled()
	if not _fin and _t > 1.7 and e is not InputEventScreenDrag and e.pressed and not e.is_echo():
		_fin = true
		queue_free()
