class_name Aviso
extends Control
## Despues del logo: el +13 con una luz que falla, y la pregunta. No guarda nada: pregunta cada vez que se abre.

signal termino

const HUESO := Color(0.88, 0.84, 0.74)
## La luz falla despacio: cuanto alumbra y a que segundo. Se repite.
const FALLA := [[0.0, 1.0], [1.30, 1.0], [1.38, 0.25], [1.56, 0.90], [2.10, 0.95], [2.18, 0.10], [2.52, 0.20], [2.62, 1.0], [4.20, 1.0]]
const SI := Rect2(0.19, 0.775, 0.29, 0.155)  # en partes de la pantalla
const NO := Rect2(0.52, 0.775, 0.29, 0.155)

var _t := 0.0
var _menor := 0.0    # cuanto falta para volver a preguntar
var _sale := false
var _trece: TextureRect
var _texto: Label
var _botones: Array[Label] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	_trece = TextureRect.new()
	_trece.texture = load("res://arte/texturas/mas13.png")
	_trece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_trece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_trece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trece.modulate = HUESO
	_lugar(_trece, Rect2(0.0, 0.05, 1.0, 0.44))
	_texto = _letrero(40, Rect2(0.0, 0.51, 1.0, 0.22))
	_botones = [_letrero(38, SI), _letrero(38, NO)]
	_botones[0].text = "Sí, tengo 13 o más"
	_botones[1].text = "No, tengo menos"
	_pregunta()
	create_tween().tween_property(self, "modulate:a", 1.0, 0.7)
	resized.connect(queue_redraw)


func _lugar(c: Control, r: Rect2) -> void:
	c.anchor_left = r.position.x
	c.anchor_right = r.end.x
	c.anchor_top = r.position.y
	c.anchor_bottom = r.end.y
	add_child(c)


func _letrero(tam: int, r: Rect2) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", load("res://arte/fuentes/PatrickHand-Regular.ttf"))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", HUESO)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lugar(l, r)
	return l


func _pregunta() -> void:
	_menor = 0.0
	_texto.text = "Recomendado para mayores de 13 años.\nContiene algo de sangre."
	_ver_botones(true)


func _ver_botones(si: bool) -> void:
	for b in _botones:
		b.visible = si
	queue_redraw()


## Regresa "si", "no" o "" si no le dio a ninguno.
func toca(donde: Vector2) -> String:
	if _t < 0.5 or _sale or _menor > 0.0:
		return ""
	for b in _botones:
		if b.get_global_rect().grow(12).has_point(donde):
			if b == _botones[0]:
				_sale = true
				var t := create_tween()
				t.tween_property(self, "modulate:a", 0.0, 0.5)
				t.tween_callback(termino.emit)
				return "si"
			# se queda aqui. Por si le dio sin querer, al rato vuelve a preguntar
			_menor = 5.0
			_texto.text = "Entonces esta casa todavía no es para ti.\nVuelve cuando cumplas 13."
			_ver_botones(false)
			return "no"
	return ""


func _process(dt: float) -> void:
	_t += dt
	if _menor > 0.0:
		_menor -= dt
		if _menor <= 0.0:
			_pregunta()
	var t := fmod(_t, FALLA[-1][0])
	for i in range(1, FALLA.size()):
		if t <= FALLA[i][0]:
			_trece.modulate.a = lerpf(FALLA[i - 1][1], FALLA[i][1], inverse_lerp(FALLA[i - 1][0], FALLA[i][0], t))
			break


## Las orillas de los botones, como rayadas a mano.
func _draw() -> void:
	if not _botones[0].visible:
		return
	for r: Rect2 in [SI, NO]:
		var p := r.position * size
		var t := r.size * size
		var e := [p + Vector2(3, 0), p + Vector2(t.x, 4), p + t + Vector2(-4, -2), p + Vector2(-2, t.y + 3)]
		for i in 4:
			var a: Vector2 = e[i]
			var b: Vector2 = e[(i + 1) % 4]
			var raya := (b - a).normalized()
			var l := PackedVector2Array()
			for k in 13:
				l.append(a.lerp(b, k / 12.0) + raya * (4.0 * (k / 12.0 - 0.5)) + raya.orthogonal() * (1.6 * sin(k * 0.9 + i * 2.0 + r.position.x * 9.0)))
			draw_polyline(l, Color(HUESO, 0.55), 2.5, true)
