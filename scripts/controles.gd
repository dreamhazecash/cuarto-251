class_name Controles
extends Control
## Controles para los pulgares: izquierdo camina, derecho voltea.
## En la compu tambien: WASD, arrastrar con el mouse, E y F.

signal voltear(delta: Vector2)
signal toco(donde: Vector2)  # un toque corto sobre algo del cuarto
signal cerrar_nota
signal luz
signal toque(donde: Vector2)
signal reiniciar
signal consejos

const R_PALANCA := 78.0
var apuro := false   # con prisa el dedo resbala: los toques cuentan aunque se mueva
const NADIE := -2147483648  # ningun dedo (el iPhone usa numeros raros)

var visibles := false
var solo_mirar := false
var pausado := false
var jugando := false
var nota: Texture2D
var renglones: Array = []
var _bajo := {}
var _letra_nota: Font
var linterna_on := true
var hay_linterna := true
var trae := ""        # lo que lleva Luka: antena u oso
var _guardo := ""     # lo que se echo a la bolsa: su dibujito sale un momento
var _t_guardo := 0.0
var _dibujo: Texture2D
var _ve_dibujo := 0.0
var _dedo_mov := NADIE
var _dedo_mira := NADIE
var _pos_mira := Vector2.ZERO
var _origen := Vector2.ZERO
var _vec := Vector2.ZERO
var _letra: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # para poder quitar la pausa
	_letra_nota = load("res://arte/fuentes/ReenieBeanie.ttf")
	_letra = load("res://arte/fuentes/PatrickHand-Regular.ttf")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Input.emulate_mouse_from_touch = false
	if OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android"):
		Input.emulate_touch_from_mouse = false  # el celular manda toque y mouse a la vez
		get_viewport().size_changed.connect(_parado)


func esta_parado() -> bool:
	var v := DisplayServer.window_get_size()
	return v.x < v.y and (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"))


## Con el celular parado no se juega: se queda en pausa.
func _parado() -> void:
	if esta_parado() and jugando and not pausado:
		pausa(true)


func _p_luz() -> Vector2:
	return Vector2(size.x - 104, size.y - 104)


func _p_pausa() -> Vector2:
	return Vector2(size.x - 92, 52)


func pausa(si: bool) -> void:
	pausado = si
	_dedo_mov = NADIE
	_dedo_mira = NADIE
	_vec = Vector2.ZERO
	get_tree().paused = si


func _toca_pausa(p: Vector2) -> void:
	var c := size * 0.5
	if absf(p.x - c.x) > 230:
		return
	if absf(p.y - (c.y - 90)) < 44:
		pausa(false)
	elif absf(p.y - c.y) < 44:
		consejos.emit()
	elif absf(p.y - (c.y + 90)) < 44:
		pausa(false)
		reiniciar.emit()


func mover() -> Vector2:
	var k := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	return (k + _vec).limit_length(1.0)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_ESCAPE and (visibles or solo_mirar):
			pausa(not pausado)
		elif pausado:
			return
		elif not visibles:
			toque.emit(-Vector2.ONE)
		elif nota:
			cerrar_nota.emit()
		elif e.physical_keycode == KEY_E:
			toco.emit(size * 0.5)
		elif e.physical_keycode == KEY_F:
			luz.emit()
	elif e is InputEventScreenTouch:
		if e.pressed:
			if pausado:
				_toca_pausa(e.position)
				return
			if (visibles or solo_mirar) and e.position.distance_to(_p_pausa()) < 46:
				pausa(true)
				return
			if solo_mirar:
				_dedo_mira = e.index
				_pos_mira = e.position
				return
			if not visibles:
				toque.emit(e.position)
				return
			if nota:
				cerrar_nota.emit()
				return
			if hay_linterna and e.position.distance_to(_p_luz()) < 54:
				luz.emit()
				return
			_bajo[e.index] = [e.position, Time.get_ticks_msec()]
			if e.position.x < size.x * 0.45:
				# el dedo mas nuevo manda: si el celular "perdio" uno, no se queda trabado
				_dedo_mov = e.index
				_origen = e.position
				_vec = Vector2.ZERO
			else:
				_dedo_mira = e.index
				_pos_mira = e.position
		else:
			if _bajo.has(e.index):
				var b: Array = _bajo[e.index]
				_bajo.erase(e.index)
				if visibles and not pausado and not nota and e.position.distance_to(b[0]) < (46 if apuro else 32) and Time.get_ticks_msec() - b[1] < (650 if apuro else 500):
					toco.emit(e.position)
			if e.index == _dedo_mov:
				_dedo_mov = NADIE
				_vec = Vector2.ZERO
			if e.index == _dedo_mira:
				_dedo_mira = NADIE
	elif e is InputEventScreenDrag:
		if e.index == _dedo_mov:
			var d: Vector2 = e.position - _origen
			if d.length() > R_PALANCA:
				_origen = e.position - d.limit_length(R_PALANCA)
			_vec = (e.position - _origen) / R_PALANCA
			if _vec.length() < 0.14:
				_vec = Vector2.ZERO
		elif e.index == _dedo_mira:
			# No usar e.relative: en navegador, con dos dedos, Godot 4.8 lo calcula
			# contra la posicion del OTRO dedo y la vista brinca de ida y vuelta.
			var giro: Vector2 = e.position - _pos_mira
			_pos_mira = e.position
			voltear.emit(giro)


func _process(dt: float) -> void:
	_t_guardo -= dt
	var que := _guardo if _t_guardo > 0.0 else trae
	if que != "" and _ve_dibujo <= 0.0:
		_dibujo = load("res://arte/texturas/trae_%s.png" % que)
	var es := que != "" and _dibujo and _dibujo.resource_path.contains(que)
	_ve_dibujo = move_toward(_ve_dibujo, 1.0 if es else 0.0, dt * 1.6)
	queue_redraw()


func guarda(que: String) -> void:
	_guardo = que
	_t_guardo = 3.2


## Solo se ven la linterna y la pausa. Para agarrar o abrir algo, se toca la cosa.
func _draw() -> void:
	var hueso := Color(0.86, 0.82, 0.72)
	if pausado:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.78))
		var c := size * 0.5
		draw_string(_letra, Vector2(0, c.y - 77), "Seguir", HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, hueso)
		draw_string(_letra, Vector2(0, c.y + 11), "Instrucciones", HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, Color(hueso, 0.75))
		draw_string(_letra, Vector2(0, c.y + 101), "Volver a empezar", HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, Color(hueso, 0.6))
		return
	if nota:
		_dibuja_nota()
		return
	if not visibles and not solo_mirar:
		return
	var z := _p_pausa()
	for x: float in [-6.0, 6.0]:
		draw_line(z + Vector2(x, -10), z + Vector2(x, 10), Color(hueso, 0.34), 5.0, true)
	if not visibles:
		return
	# un dibujito a lapiz, casi borrado, de lo que trae
	if _ve_dibujo > 0.0:
		draw_texture_rect(_dibujo, Rect2(Vector2(44, size.y - 142), Vector2(98, 98)), false, Color(0.93, 0.87, 0.72, 0.34 * _ve_dibujo))
	if hay_linterna:
		var l := _p_luz()
		draw_arc(l, 36, 0, TAU, 48, Color(hueso, 0.20), 2.0, true)
		var hl := Color(hueso, 0.50 if linterna_on else 0.24)
		draw_set_transform(l, -0.6)
		draw_rect(Rect2(-20, -5, 20, 10), hl)
		draw_colored_polygon(PackedVector2Array([Vector2(1, -5), Vector2(10, -10), Vector2(10, 10), Vector2(1, 5)]), hl)
		draw_set_transform(Vector2.ZERO)


func _dibuja_nota() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.80))
	var alto := size.y * 0.94
	var ancho := alto * 0.92
	var o := Vector2((size.x - ancho) * 0.5, size.y * 0.03)
	draw_texture_rect(nota, Rect2(o, Vector2(ancho, alto)), false, Color(0.80, 0.76, 0.68))
	# cada renglon: "numero|texto". Los que siguen de otro no traen numero y van mas juntos
	var letra := int(alto * 0.076)
	var tinta := Color(0.10, 0.07, 0.06, 0.92)
	var y := alto * 0.165
	for i in renglones.size():
		var r: PackedStringArray = renglones[i].split("|")
		draw_string(_letra_nota, o + Vector2(ancho * 0.10, y), r[0], HORIZONTAL_ALIGNMENT_LEFT, ancho * 0.14, letra, tinta)
		draw_string(_letra_nota, o + Vector2(ancho * 0.24, y), r[1], HORIZONTAL_ALIGNMENT_LEFT, ancho * 0.74, letra, tinta)
		y += alto * (0.123 if r[1].ends_with(".") or i + 1 == renglones.size() else 0.095)
