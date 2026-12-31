class_name Hefe
extends Control
## El logo de HEFE Estudio, al abrir el juego. Dura menos de 4 segundos y se puede saltar.

signal termino

const COLORES: Array[Vector3] = [Vector3(1.0, 0.816, 0.102), Vector3(1.0, 0.439, 0.125), Vector3(0.910, 0.149, 0.329), Vector3(0.494, 0.227, 0.871), Vector3(0.063, 0.690, 0.675)]
const RUMBO := Vector2(0.50, 0.866)  # hacia donde se van las capas
const HONDO := 58.0
const GOLPES := [0.35, 0.56, 0.78, 1.03]
const PORTAZO := 2.72
const FIN := 3.8
const NITIDO := 1.5  # las imagenes vienen mas grandes que el dibujo de 1920 x 1080
const LUGAR := [283.75, 656.25, 968.75, 1281.25]
const ARRIBA := 197.0

var _t := 0.0
var _listo := 3  # unos cuadros para cargar todo antes de empezar
var _marco: Control
var _letras: Array[ColorRect] = []
var _mapas := {}
var _estudio: TextureRect
var _voz: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.set_anchors_preset(Control.PRESET_FULL_RECT)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(negro)
	_marco = Control.new()
	_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_marco)
	for n: String in ["h", "e", "f", "gente0", "gente1", "gente2", "gente3", "gente4", "gente5", "gente6"]:
		_mapas[n] = load("res://arte/hefe/%s.png" % n)
	for i in 4:
		var l := ColorRect.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/hefe.gdshader")
		m.set_shader_parameter("colores", COLORES)
		l.material = m
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.visible = false
		_marco.add_child(l)
		_letras.append(l)
	_estudio = TextureRect.new()
	_estudio.texture = load("res://arte/hefe/estudio.png")
	_estudio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_estudio.modulate = Color(1.0, 0.965, 0.87)
	_estudio.position = Vector2(960.0 - _estudio.texture.get_width() * 0.5, 878.0)
	_estudio.visible = false
	_marco.add_child(_estudio)
	_voz = AudioStreamPlayer.new()
	_voz.stream = load("res://arte/sonidos/hefe.ogg")
	_voz.volume_db = -2.0
	add_child(_voz)


## Recien empezado no se salta: suele ser un toque de mas, de cuando estaba cargando.
func saltar(ya := false) -> void:
	if ya or _t > 1.0:
		_t = FIN


func _process(dt: float) -> void:
	if _listo > 0:
		_listo -= 1
		if _listo == 0:
			_voz.play()
		return
	_t += dt
	if _t >= FIN:
		set_process(false)
		_voz.stop()
		termino.emit()
		return
	_dibuja(_t)


func _pon(i: int, mapa: String, baja: float, hondo: float, quita := 0, fase := 0) -> void:
	var l := _letras[i]
	l.visible = quita <= 4
	if quita > 4:
		return
	var tex: Texture2D = _mapas[mapa]
	var atras := hondo * quita / 4.0
	l.size = tex.get_size() / NITIDO
	l.position = Vector2(LUGAR[i], ARRIBA + baja) + RUMBO * atras
	var m: ShaderMaterial = l.material
	m.set_shader_parameter("mapa", tex)
	m.set_shader_parameter("hondo", maxf(hondo - atras, 0.5))
	m.set_shader_parameter("quita", quita)
	m.set_shader_parameter("fase", fase)


func _dibuja(t: float) -> void:
	var z := 1.0
	var tiembla := Vector2.ZERO
	for l in _letras:
		l.visible = false
	_estudio.visible = false
	if t < 1.52:
		# cada toquido pone una letra
		for i in 4:
			var u: float = t - GOLPES[i]
			if u >= 0.0:
				_pon(i, "hefe"[i], -26.0 * exp(-u * 26.0) * cos(u * 60.0), HONDO * (1.0 - exp(-u * 24.0) * cos(u * 42.0)))
	elif t >= 1.56 and t < 1.60:
		for i in 4:
			_pon(i, "hefe"[i], 0.0, HONDO)
	elif t >= 1.65 and t < 2.60:
		# la H son dos personas
		var a := smoothstep(1.88, 2.18, t)
		var u := maxf(0.0, (t - 2.30) / 0.30)
		_pon(0, "gente%d" % roundi(a * 6.0), 0.0, HONDO * (1.0 + 0.25 * a + 1.1 * u), 0 if t < 2.30 else 1 + int(u * 5.0))
		for i in [1, 2, 3]:
			_pon(i, "hefe"[i], 0.0, HONDO)
	elif t >= PORTAZO and t < 3.67:
		var u := t - PORTAZO
		var e := exp(-u * 11.0)
		var q := int((t - 3.50) / 0.034) + 1 if t >= 3.50 else 0
		for i in 4:
			_pon(i, "hefe"[i], 0.0, HONDO * (1.0 + 1.5 * e), q, int(u * 30.0) % 4 if u < 0.14 else 0)
		_estudio.visible = true
		_estudio.modulate.a = maxf(0.0, 1.0 - q * 0.25)
		z = 1.0 + 0.13 * e
		tiembla = Vector2(10.0 * sin(u * 110.0), 13.0 * cos(u * 93.0)) * e
	var s := minf(size.x / 1920.0, size.y / 1080.0)
	_marco.scale = Vector2.ONE * s * z
	_marco.position = size * 0.5 - Vector2(960, 540) * s + (Vector2(960, 480) * (1.0 - z) + tiembla) * s
