class_name Casa
extends Node3D
## Construye el pasillo, los 3 cuartos y los muebles.
## Medidas en metros. El pasillo va hacia -Z.

const ALTO := 3.1
const GRUESO := 0.16

var mats := {}
var _acum := {}

# Cosas que se mueven o cambian durante el juego
var silla: Node3D
var cuadro_que_falta: Node3D
var cuadros: Array[Node3D] = []
var marco_246: Node3D       # el marco de la puerta, por dentro
var radio: Node3D
var antena: Node3D
var antena_puesta: Node3D
var brillitos := {}          # lo que solo se ve con la lampara: [[malla del brillito, su tamano], ...]
var tocon: MeshInstance3D
var foco_radio: OmniLight3D
var sombra: Node3D
var resto: OmniLight3D      # lo unico que se distingue del pasillo cuando todo se apaga
var cuartos: Cuartos
var oso: Node3D
var puertas := {}
var entrada: Node3D
var rendija: ShaderMaterial
var huellas_llegan: Node3D
var huellas_salen: Node3D
var silla_250: Node3D       # bien acomodada, hasta que alguien la tira
var _choque_silla: StaticBody3D
var bulto: MeshInstance3D  # la cobija, cuando alguien lo tapo
var rebote: ShaderMaterial  # la luz que rebota debajo de la cama
var _humo: ShaderMaterial
var hoja_izq: Node3D
var hoja_der: Node3D
var lampara: OmniLight3D
var puerta_251: Node3D
var numeros: Array[Label3D] = []  # los de la escalera: sin lampara no se ven
var _bola_perilla: ArrayMesh
var luz_251: OmniLight3D
var pantalla_tele: StandardMaterial3D
var tele_imagen: MeshInstance3D
var foco_tele: OmniLight3D


func _ready() -> void:
	_materiales()
	_paredes()
	_escalera()
	_puertas()
	_ventanas()
	_cuarto_248()
	_cuarto_249()
	_cuarto_250()
	_pasillo()
	_huellas()
	_soltar(self)
	# lo del pasillo va en otra capa: la luna de los cuartos no lo toca
	var n := Node3D.new()
	n.name = "MaderaPasillo"
	add_child(n)
	_acum = _del_pasillo
	_soltar(n)
	_acum = {}
	for h: MeshInstance3D in n.get_children():
		h.layers = 2
	cuartos = Cuartos.new()
	cuartos.casa = self
	add_child(cuartos)


# ---------------------------------------------------------------- materiales

func _mat(nombre: String, metros: float, aspereza := 0.9, fuerza := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/%s.png" % nombre)
	if ResourceLoader.exists("res://arte/texturas/%s_n.png" % nombre):
		m.normal_enabled = true
		m.normal_texture = load("res://arte/texturas/%s_n.png" % nombre)
		m.normal_scale = fuerza
	m.roughness = aspereza
	m.set_meta("metros", metros)
	mats[nombre] = m
	return m


func _liso(nombre: String, color: Color, aspereza := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = aspereza
	m.metallic = metal
	m.set_meta("metros", 1.0)
	mats[nombre] = m
	return m


func _materiales() -> void:
	_mat("papel", 1.6)
	_mat("piso", 1.6, 0.62)
	_mat("madera", 1.0, 0.55)
	# la de adentro de los cajones: sin barniz, mas clara y sin tablas
	var tabla: StandardMaterial3D = mats["madera"].duplicate()
	tabla.albedo_color = Color(1.0, 0.93, 0.80)
	tabla.normal_enabled = false
	tabla.roughness = 0.95
	tabla.metallic_specular = 0.1
	mats["tabla"] = tabla
	_mat("techo", 3.2)
	_mat("cobija", 0.9)
	_mat("tela", 0.4)
	_mat("alfombra", 1.1)
	_liso("laton", Color(0.55, 0.41, 0.20), 0.36, 0.35)
	_liso("jaladera", Color(0.26, 0.175, 0.075), 0.5, 0.4)
	_liso("perilla", Color(0.150, 0.112, 0.062), 0.46, 0.30)
	_liso("fierro", Color(0.07, 0.065, 0.06), 0.5, 0.6)
	_liso("negro", Color(0.012, 0.011, 0.01), 0.9)
	_liso("sabana", Color(0.42, 0.39, 0.33), 0.95)
	_liso("baquelita", Color(0.16, 0.085, 0.045), 0.32)
	_liso("oso", Color(0.24, 0.15, 0.085), 1.0)
	var luna := _liso("luna", Color(0.0, 0.0, 0.0))
	luna.emission_enabled = true
	luna.emission = Color(0.13, 0.19, 0.27)
	pantalla_tele = _liso("pantalla", Color(0.03, 0.035, 0.03), 0.12)
	pantalla_tele.emission_enabled = true
	pantalla_tele.emission = Color(0.6, 0.75, 0.8)
	pantalla_tele.emission_energy_multiplier = 0.0


# ---------------------------------------------------------------- cajas

## Agrega una caja con textura en metros reales. Todo lo del mismo material se junta en una sola malla.
func caja(material: String, c: Vector3, t: Vector3, base := Transform3D.IDENTITY) -> void:
	if not _acum.has(material):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_acum[material] = s
	var st: SurfaceTool = _acum[material]
	var esc: float = mats[material].get_meta("metros")
	var veta := material in ["madera", "tabla"]
	for eje in 3:
		for signo: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[eje] = signo
			var ua := (eje + 1) % 3
			var va := (eje + 2) % 3
			if eje == 0 or (veta and t[ua] > t[va]):
				var tmp := ua
				ua = va
				va = tmp
			if eje == 0 and veta and t[ua] > t[va]:
				var tmp2 := ua
				ua = va
				va = tmp2
			if eje == 2 and not veta:
				ua = 0
				va = 1
			var u := Vector3.ZERO
			var v := Vector3.ZERO
			u[ua] = 0.5 * t[ua]
			v[va] = 0.5 * t[va]
			var o := c + n * t[eje] * 0.5
			var p := [o - u - v, o + u - v, o + u + v, o - u + v]
			var orden := [0, 1, 2, 0, 2, 3]
			if u.cross(v).dot(n) > 0.0:
				orden = [0, 2, 1, 0, 3, 2]
			for i: int in orden:
				var q: Vector3 = p[i]
				st.set_normal((base.basis * n).normalized())
				st.set_uv(Vector2(q[ua], -q[va]) / esc + (Vector2(c.x + c.y, c.z) * 0.37 if veta else Vector2.ZERO))
				st.add_vertex(base * q)


## Tablero de puerta, por los dos lados, con la orilla inclinada: un filo recto
## tan delgado se ve como rayitas cortadas en la pantalla del celular.
func _tablero(c: Vector2, fuera: Vector2, dentro: Vector2, z0: float, z1: float) -> void:
	var st: SurfaceTool = _acum["madera"]
	var esc: float = mats["madera"].get_meta("metros")
	for s: float in [1.0, -1.0]:
		var a: Array[Vector3] = []
		var b: Array[Vector3] = []
		for e: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
			a.append(Vector3(c.x + e.x * fuera.x, c.y + e.y * fuera.y, s * z0))
			b.append(Vector3(c.x + e.x * dentro.x, c.y + e.y * dentro.y, s * z1))
		var caras := [b]
		for i in 4:
			caras.append([a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]])
		for p: Array in caras:
			var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized() * s
			for i: int in ([0, 2, 1, 0, 3, 2] if s > 0.0 else [0, 1, 2, 0, 2, 3]):
				st.set_normal(n)
				st.set_uv(Vector2(p[i].x, -p[i].y) / esc + Vector2(c.x + c.y, 0.0) * 0.37)
				st.add_vertex(p[i])


## Termina las cajas pendientes y las cuelga de un nodo.
func _soltar(padre: Node3D) -> void:
	for k: String in _acum:
		var st: SurfaceTool = _acum[k]
		st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.name = k
		mi.mesh = st.commit()
		mi.material_override = mats[k]
		padre.add_child(mi)
	_acum.clear()


## Guarda aparte las cajas de un objeto que se mueve solo.
func _aparte(nombre: String, pos: Vector3, giro: float, armar: Callable) -> Node3D:
	var antes := _acum
	_acum = {}
	var n := Node3D.new()
	n.name = nombre
	add_child(n)
	n.position = pos
	n.rotation.y = giro
	armar.call()
	_soltar(n)
	_acum = antes
	return n


func choque(c: Vector3, t: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var f := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = t
	f.shape = s
	b.add_child(f)
	b.position = c
	add_child(b)
	return b


func cilindro(padre: Node3D, material: String, pos: Vector3, radio_a: float, radio_b: float, alto: float, giro := Vector3.ZERO) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = radio_b
	m.bottom_radius = radio_a
	m.height = alto
	m.radial_segments = 20
	m.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mats[material]
	mi.position = pos
	mi.rotation = giro
	padre.add_child(mi)
	return mi


func modelo(padre: Node3D, archivo: String, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://arte/modelos/%s.obj" % archivo)
	mi.material_override = material
	padre.add_child(mi)
	return mi


func _omni(pos: Vector3, color: Color, energia: float, alcance: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energia
	l.omni_range = alcance
	add_child(l)
	return l


# ---------------------------------------------------------------- casa

## Muro recto. huecos: [centro, ancho, alto] medidos sobre el eje del muro.
func muro(eje_z: bool, fijo: float, desde: float, hasta: float, huecos := []) -> void:
	var a := minf(desde, hasta)
	var fin := maxf(desde, hasta)
	huecos.sort_custom(func(x, y): return x[0] < y[0])
	for h: Array in huecos:
		_tramo(eje_z, fijo, a, h[0] - h[1] * 0.5, 0.0)
		_tramo(eje_z, fijo, h[0] - h[1] * 0.5, h[0] + h[1] * 0.5, h[2])
		if fijo == -1.08 and h[0] == -2.0:
			marco_246 = _aparte("Marco246", Vector3.ZERO, 0.0, func() -> void: _marco(eje_z, fijo, h[0], h[1], h[2]))
		else:
			_marco(eje_z, fijo, h[0], h[1], h[2])
		a = h[0] + h[1] * 0.5
	_tramo(eje_z, fijo, a, fin, 0.0)


func _tramo(eje_z: bool, fijo: float, a: float, b: float, piso_y: float) -> void:
	var l := b - a
	if l < 0.01:
		return
	var m := (a + b) * 0.5
	var pon := func(mat: String, y0: float, y1: float, g: float) -> void:
		var c := Vector3(fijo, (y0 + y1) * 0.5, m) if eje_z else Vector3(m, (y0 + y1) * 0.5, fijo)
		var t := Vector3(g, y1 - y0, l) if eje_z else Vector3(l, y1 - y0, g)
		caja(mat, c, t)
	pon.call("papel", maxf(piso_y, 0.0), ALTO, GRUESO)
	pon.call("madera", ALTO - 0.11, ALTO, GRUESO + 0.09)
	if piso_y == 0.0:
		_dos_caras(eje_z, fijo, 0.0, 0.17, m, l, GRUESO + 0.05)
		_dos_caras(eje_z, fijo, 0.17, 0.80, m, l, GRUESO + 0.02)
		_dos_caras(eje_z, fijo, 0.80, 0.86, m, l, GRUESO + 0.07)
		var n := int(l / 0.42)
		for i in n:
			var q := a + (i + 0.5) * l / n
			_dos_caras(eje_z, fijo, 0.17, 0.80, q, 0.055, GRUESO + 0.045)
		var cc := Vector3(fijo, ALTO * 0.5, m) if eje_z else Vector3(m, ALTO * 0.5, fijo)
		choque(cc, Vector3(GRUESO, ALTO, l) if eje_z else Vector3(l, ALTO, GRUESO))


func _marco(eje_z: bool, fijo: float, c: float, w: float, h: float) -> void:
	var g := GRUESO + 0.09
	for s: float in [-1.0, 1.0]:
		var q := c + s * (w * 0.5 + 0.02)
		_dos_caras(eje_z, fijo, 0.0, h, q, 0.12, g)
	_dos_caras(eje_z, fijo, h - 0.025, h + 0.125, c, w + 0.24, g + 0.03)


var _del_pasillo := {}


## Madera pegada a un muro. En los del pasillo, cada cara va por su lado: la luna que entra
## a los cuartos no hace sombra, y pintaba una raya azul del otro lado de la pared.
func _dos_caras(eje_z: bool, fijo: float, y0: float, y1: float, m: float, l: float, g: float) -> void:
	var y := (y0 + y1) * 0.5
	if not eje_z or absf(fijo) != 1.08:
		caja("madera", Vector3(fijo, y, m) if eje_z else Vector3(m, y, fijo), Vector3(g, y1 - y0, l) if eje_z else Vector3(l, y1 - y0, g))
		return
	for s: float in [-1.0, 1.0]:
		var cuarto := _acum
		if s != signf(fijo):
			_acum = _del_pasillo
		caja("madera", Vector3(fijo + s * g * 0.25, y, m), Vector3(g * 0.5, y1 - y0, l))
		_acum = cuarto


func _paredes() -> void:
	caja("piso", Vector3(-0.2, -0.05, -8.0), Vector3(12.0, 0.1, 19.0))
	caja("techo", Vector3(-0.2, ALTO + 0.05, -8.0), Vector3(12.0, 0.1, 19.0))
	choque(Vector3(-0.2, -0.25, -8.0), Vector3(12.0, 0.5, 19.0))
	muro(true, 1.08, 1.0, -17.0, [[-3.2, 1.0, 2.15], [-6.4, 1.0, 2.15], [-10.2, 1.0, 2.15]])
	muro(true, -1.08, 1.0, -17.0, [[-7.5, 1.0, 2.15], [-2.0, 1.0, 2.15], [-11.3, 1.0, 2.15]])
	muro(false, 1.08, -1.0, 1.0)
	muro(false, -17.0, -1.0, 1.0)
	muro(false, -1.0, 1.16, 5.4)
	muro(false, -5.6, 1.16, 5.4)
	muro(true, 5.48, -1.0, -5.6)
	muro(false, -8.0, 1.16, 5.4)
	muro(false, -12.4, 1.16, 5.4)
	muro(true, 5.48, -8.0, -12.4)
	muro(false, -5.0, -5.8, -1.16)
	muro(false, -10.0, -5.8, -1.16)
	muro(true, -5.88, -5.0, -10.0)
	# bano, oficina y el cuarto vacio
	muro(true, 5.48, -5.6, -8.0)
	muro(false, -14.0, -5.8, -1.16)
	muro(true, -5.88, -10.0, -14.0)
	muro(false, 0.0, -5.8, -1.16)
	muro(true, -5.88, 0.0, -5.0)


## Una escalera que sube y topa con el techo.
func _escalera() -> void:
	for i in 12:
		var h := (i + 1) * 0.24
		var z := -12.9 - i * 0.3
		var alto := minf(h, 1.4)  # mas alto que ancho, la veta saldria parada
		caja("madera", Vector3(0, h - alto * 0.5, z), Vector3(1.98, alto, 0.3))
		caja("madera", Vector3(0, h - 0.015, z + 0.02), Vector3(1.98, 0.035, 0.34))
	choque(Vector3(0, 1.5, -13.2), Vector3(2.0, 3.0, 0.9))
	# tres numeros a mano, apenas se ven; los de arriba van pegados a la orilla, porque desde abajo
	# el escalon de adelante tapa lo demas: de arriba para abajo, I en el
	# penultimo y II en el quinto. La V, donde va el oso, hasta abajo: en el primero
	for m: Array in [[0, "V", -0.37, -0.09, 0.0013, 0.85, 7, 0.100], [7, "II", 0.66, 0.04, 0.0016, 0.72, 6, 0.150], [10, "I", -0.55, 0.05, 0.0016, 0.92, 9, 0.172]]:
		var l := Label3D.new()
		l.text = m[1]
		l.font = load("res://arte/fuentes/%s.ttf" % ("PatrickHand-Regular" if m[1] == "V" else "ReenieBeanie"))
		l.font_size = 96
		l.pixel_size = m[4]
		l.outline_size = m[6]
		l.outline_modulate = Color(0.02, 0.012, 0.01, m[5])
		l.modulate = Color(0.02, 0.012, 0.01, m[5])
		l.shaded = true
		l.position = Vector3(m[2], m[0] * 0.24 + m[7], -12.9 - m[0] * 0.3 + 0.153)
		l.rotation.z = m[3]
		add_child(l)
		numeros.append(l)
	for s: float in [-0.9, 0.9]:
		caja("madera", Vector3(s, 0.6, -12.68), Vector3(0.13, 1.2, 0.13))
		caja("madera", Vector3(s, 1.24, -12.68), Vector3(0.18, 0.08, 0.18))


func _hoja() -> void:
	caja("madera", Vector3(0.49, 1.06, 0), Vector3(0.96, 2.10, 0.045))
	for y: float in [0.52, 1.52]:
		for x: float in [0.27, 0.71]:
			_tablero(Vector2(x, y), Vector2(0.33, 0.78), Vector2(0.25, 0.70), 0.0225, 0.0375)
	# la chapa; la perilla la pone _perilla()
	caja("perilla", Vector3(0.90, 0.995, 0), Vector3(0.058, 0.185, 0.050))
	for s: float in [-1.0, 1.0]:
		caja("negro", Vector3(0.90, 0.945, s * 0.0252), Vector3(0.008, 0.026, 0.0012))


## Perilla vieja, redonda, por los dos lados.
func _perilla(hoja: Node3D) -> void:
	if _bola_perilla == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# perfil: radio y que tanto sale
		var q: Array[Vector2] = [Vector2(0.027, 0.0), Vector2(0.027, 0.004), Vector2(0.014, 0.008), Vector2(0.011, 0.020), Vector2(0.012, 0.028), Vector2(0.021, 0.034), Vector2(0.029, 0.043), Vector2(0.031, 0.052), Vector2(0.028, 0.061), Vector2(0.018, 0.067), Vector2(0.0, 0.069)]
		for i in q.size():
			for j in 21:
				var a := TAU * j / 20.0
				st.set_uv(Vector2(j / 20.0, i * 0.1))
				st.add_vertex(Vector3(cos(a) * q[i].x, sin(a) * q[i].x, q[i].y))
		for i in q.size() - 1:
			for j in 20:
				var o := i * 21 + j
				for k: int in [o, o + 21, o + 1, o + 1, o + 21, o + 22]:
					st.add_index(k)
		st.generate_normals()
		_bola_perilla = st.commit()
	for s: float in [0.0, PI]:
		var mi := MeshInstance3D.new()
		mi.mesh = _bola_perilla
		mi.material_override = mats["perilla"]
		mi.position = Vector3(0.90, 1.03, 0.025 * cos(s))
		mi.rotation.y = s
		hoja.add_child(mi)


func puerta(pos: Vector3, giro: float, numero: String) -> Node3D:
	# la placa va nada mas del lado del pasillo
	var s := -signf(pos.x) * signf(Basis(Vector3.UP, giro).z.x)
	var n := _aparte("Puerta" + numero, pos, giro, func() -> void:
		_hoja()
		if numero != "":
			caja("laton", Vector3(0.49, 1.99, s * 0.0253), Vector3(0.17, 0.085, 0.0055)))
	_perilla(n)
	# el choque va pegado a la hoja: si la puerta gira, el choque gira con ella
	var b := StaticBody3D.new()
	var f := CollisionShape3D.new()
	var caja_f := BoxShape3D.new()
	caja_f.size = Vector3(0.96, 2.1, 0.07)
	f.shape = caja_f
	b.add_child(f)
	b.position = Vector3(0.49, 1.05, 0)
	n.add_child(b)
	n.set_meta("choque", f)
	if numero != "":
		var l := Label3D.new()
		l.text = numero
		l.font_size = 40
		l.pixel_size = 0.0014
		l.outline_size = 0
		l.modulate = Color(0.03, 0.02, 0.01)
		l.shaded = true
		l.position = Vector3(0.49, 1.99, 0.030 * s)
		l.rotation.y = 0.0 if s > 0 else PI
		n.add_child(l)
	return n


## nombre: [bisagra, giro cerrada, giro abierta, numero]
const PUERTAS := {
	"248": [Vector3(1.17, 0, -2.72), 90.0, -8.0],
	"249": [Vector3(-1.17, 0, -8.0), -90.0, -188.0],
	"250": [Vector3(1.17, 0, -9.72), 90.0, -12.0],
	"247": [Vector3(1.17, 0, -5.92), 90.0, -4.0],
	"245": [Vector3(-1.17, 0, -10.82), 90.0, 174.0],
	"246": [Vector3(-0.975, 0, -2.49), -90.0, 84.0],
}


func _puertas() -> void:
	entrada = puerta(Vector3(-0.49, 0, 0.97), 0, "")  # por aqui entraron; ya no abre
	for s: float in [-1.0, 1.0]:
		caja("madera", Vector3(s * 0.555, 1.065, 0.965), Vector3(0.12, 2.13, 0.13))
	caja("madera", Vector3(0, 2.195, 0.965), Vector3(1.29, 0.15, 0.16))
	_rendija()
	for k: String in PUERTAS:
		var d: Array = PUERTAS[k]
		var n := puerta(d[0], deg_to_rad(d[1]), "251" if k == "246" else k)
		puertas[k] = {"nodo": n, "abierta": false, "mueve": false}
	puerta_251 = puertas["246"].nodo
	luz_251 = _omni(Vector3(-4.55, 2.75, -3.75), Color(1.0, 0.74, 0.44), 0.0, 6.5)
	luz_251.shadow_enabled = true
	luz_251.visible = false


## Abre o cierra. Mientras gira no estorba, para no empujar a Luka.
## Con el nombre de un rechinido, se mueve junto con el.
func mover_puerta(k: String, abrir: bool, s := 1.1, rechinido := "") -> void:
	var p: Dictionary = puertas[k]
	if p.mueve or p.abierta == abrir:
		return
	p.mueve = true
	p.abierta = abrir
	ver_cuarto(k, true)
	var f: CollisionShape3D = p.nodo.get_meta("choque")
	f.set_deferred("disabled", true)
	var hasta := deg_to_rad(PUERTAS[k][2 if abrir else 1])
	var t: Tween
	if rechinido != "":
		t = Ritmo.mueve(p.nodo, hasta, rechinido)
	else:
		t = create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(p.nodo, "rotation:y", hasta, s)
	await t.finished
	p.mueve = false


func manija(k: String) -> Vector3:
	return puertas[k].nodo.to_global(Vector3(0.88, 1.03, 0))


func ver_cuarto(k: String, si: bool) -> void:
	if k == "247":
		cuartos.bano.visible = si
	elif k == "245":
		cuartos.oficina.visible = si
	elif k == "246":
		cuartos.vacio.visible = si


## Se abre el techo arriba de la escalera que no llevaba a nada.
func abrir_techo() -> void:
	var antes := _acum
	_acum = {}
	caja("negro", Vector3(0, 3.092, -15.35), Vector3(1.60, 0.02, 2.6))
	for s: float in [-1.0, 1.0]:
		caja("madera", Vector3(s * 0.83, 3.07, -15.35), Vector3(0.10, 0.08, 2.75))
		caja("madera", Vector3(0, 3.07, -15.35 + s * 1.33), Vector3(1.75, 0.08, 0.10))
	var n := Node3D.new()
	add_child(n)
	_soltar(n)
	_acum = antes


## La luz del cuarto 251. Solo existe mientras ella entra.
func brillo(f: float) -> void:
	luz_251.light_energy = 1.5 * f
	luz_251.visible = f > 0.01


func armar_linterna(padre: Node3D) -> StandardMaterial3D:
	var g := Vector3(-PI / 2, 0, 0)
	cilindro(padre, "fierro", Vector3(0, 0, -0.005), 0.0148, 0.0148, 0.135, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.078), 0.0150, 0.0235, 0.022, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.102), 0.0245, 0.0245, 0.028, g)
	cilindro(padre, "laton", Vector3(0, 0, 0.066), 0.0162, 0.0162, 0.012, g)
	var l := cilindro(padre, "sabana", Vector3(0, 0, -0.1165), 0.0205, 0.0205, 0.002, g)
	var lente := StandardMaterial3D.new()
	lente.albedo_color = Color(0.2, 0.2, 0.18)
	lente.emission_enabled = true
	lente.emission = Color(1.0, 0.86, 0.6)
	l.material_override = lente
	return lente


func numero_puerta(p: Node3D, n: String) -> void:
	for h in p.get_children():
		if h is Label3D:
			h.text = n


func _ventana(c: Vector3, dir: float) -> void:
	# dir: hacia donde mira el cuarto en z
	caja("luna", c, Vector3(1.0, 1.35, 0.02))
	for s: float in [-0.54, 0.54]:
		caja("madera", c + Vector3(s, 0, 0.02 * dir), Vector3(0.12, 1.6, 0.08))
		caja("madera", c + Vector3(0, s * 1.38, 0.02 * dir), Vector3(1.24, 0.12, 0.09))
	caja("madera", c + Vector3(0, 0, 0.02 * dir), Vector3(0.05, 1.4, 0.05))
	var i := 0
	for y: float in [-0.42, -0.02, 0.36]:
		var b := Transform3D(Basis(Vector3(0, 0, 1), [0.09, -0.13, 0.05][i]), c + Vector3([0.05, -0.04, 0.02][i], y, 0.065 * dir))
		caja("madera", Vector3.ZERO, Vector3(1.3, 0.17, 0.025), b)
		i += 1


func _ventanas() -> void:
	_ventana(Vector3(3.4, 1.65, -5.51), 1)
	_omni(Vector3(3.4, 1.7, -4.7), Color(0.45, 0.62, 0.9), 0.22, 4.2).light_cull_mask = 1
	_ventana(Vector3(-3.6, 1.65, -9.91), 1)
	_omni(Vector3(-3.6, 1.7, -9.0), Color(0.45, 0.62, 0.9), 0.20, 4.2).light_cull_mask = 1
	_ventana(Vector3(3.3, 1.65, -12.31), 1)
	_omni(Vector3(3.3, 1.7, -11.4), Color(0.45, 0.62, 0.9), 0.26, 4.2).light_cull_mask = 1


## Cuarto de Luka: cama, oso, dibujo y la antena.
func _cuarto_248() -> void:
	var z := -3.35
	caja("madera", Vector3(4.35, 0.44, z), Vector3(1.9, 0.12, 1.0))
	caja("madera", Vector3(5.33, 0.86, z), Vector3(0.07, 0.96, 1.1))
	caja("madera", Vector3(3.40, 0.52, z), Vector3(0.07, 0.30, 1.1))
	for s: float in [-0.52, 0.52]:
		caja("madera", Vector3(5.33, 0.75, z + s), Vector3(0.09, 1.50, 0.09))
		caja("madera", Vector3(3.40, 0.39, z + s), Vector3(0.09, 0.78, 0.09))
	caja("sabana", Vector3(4.37, 0.58, z), Vector3(1.84, 0.17, 0.94))
	caja("cobija", Vector3(4.10, 0.61, z), Vector3(1.28, 0.16, 1.02))
	caja("cobija", Vector3(4.70, 0.70, z), Vector3(0.20, 0.05, 1.03))
	var alm := SphereMesh.new()
	alm.radius = 0.5
	alm.height = 1.0
	var a := MeshInstance3D.new()
	a.mesh = alm
	a.material_override = mats["sabana"]
	a.scale = Vector3(0.40, 0.17, 0.66)
	a.position = Vector3(5.05, 0.72, z)
	add_child(a)
	choque(Vector3(4.37, 0.45, z), Vector3(2.0, 0.9, 1.1))
	var abajo := PlaneMesh.new()
	abajo.size = Vector2(2.3, 1.5)
	var mr := MeshInstance3D.new()
	mr.mesh = abajo
	rebote = ShaderMaterial.new()
	rebote.shader = load("res://scripts/rebote.gdshader")
	rebote.set_shader_parameter("piso", load("res://arte/texturas/piso.png"))
	mr.material_override = rebote
	mr.position = Vector3(4.35, 0.004, z)
	add_child(mr)
	oso = Node3D.new()
	add_child(oso)
	oso.position = Vector3(4.86, 0.70, z + 0.24)
	oso.rotation = Vector3(-0.15, -PI / 2 + 0.3, 0)
	modelo(oso, "oso", mats["oso"])
	for s: float in [-0.024, 0.024]:
		var ojo := MeshInstance3D.new()
		var e := SphereMesh.new()
		e.radius = 0.008
		e.height = 0.016
		ojo.mesh = e
		ojo.material_override = _liso("ojo", Color(0.01, 0.01, 0.01), 0.1)
		ojo.position = Vector3(s, 0.252, 0.063)
		oso.add_child(ojo)
	_lamina("dibujo", Vector3(5.385, 1.62, z + 0.1), -PI / 2, Vector2(0.56, 0.42), false)
	# asi se ve la cobija con alguien adentro
	var b := SphereMesh.new()
	b.radius = 1.0
	b.height = 2.0
	bulto = MeshInstance3D.new()
	bulto.mesh = b
	var mb: StandardMaterial3D = mats["cobija"].duplicate()
	mb.uv1_triplanar = true
	mb.uv1_world_triplanar = true
	mb.uv1_scale = Vector3.ONE / 0.9
	bulto.material_override = mb
	bulto.position = Vector3(4.02, 0.60, z)
	bulto.scale = Vector3(0.78, 0.25, 0.42)
	bulto.visible = false
	add_child(bulto)
	# buro con lampara muerta
	caja("madera", Vector3(5.12, 0.28, z - 0.86), Vector3(0.42, 0.56, 0.42))
	caja("madera", Vector3(5.10, 0.575, z - 0.86), Vector3(0.50, 0.035, 0.48))
	caja("laton", Vector3(4.90, 0.36, z - 0.86), Vector3(0.03, 0.03, 0.03))
	choque(Vector3(5.12, 0.4, z - 0.86), Vector3(0.5, 0.8, 0.5))
	cilindro(self, "laton", Vector3(5.12, 0.70, z - 0.86), 0.055, 0.018, 0.22)
	cilindro(self, "sabana", Vector3(5.12, 0.90, z - 0.86), 0.15, 0.09, 0.20)
	# baul
	caja("madera", Vector3(2.2, 0.22, -5.2), Vector3(0.95, 0.44, 0.5))
	caja("madera", Vector3(2.2, 0.47, -5.2), Vector3(1.0, 0.06, 0.55))
	for s: float in [-0.3, 0.3]:
		caja("fierro", Vector3(2.2 + s, 0.25, -5.2), Vector3(0.05, 0.51, 0.565))
	choque(Vector3(2.2, 0.4, -5.2), Vector3(1.0, 0.8, 0.55))
	# antena tirada en la esquina de atras de la cama. Brilla cuando le pasa la luz
	antena = Node3D.new()
	antena.name = "Antena"
	add_child(antena)
	varilla(antena)
	antena.position = Vector3(5.06, 0.010, -5.02)
	antena.rotation = Vector3(0, 1.22, 0)
	brillito(antena, Vector3(0, 0.03, -0.10))


## El brillito de lo que es de metal, cuando le pasa la luz.
func brillito(de: Node3D, pos: Vector3, tam := 1.0) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.34, 0.34)
	var d := MeshInstance3D.new()
	d.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/destello.gdshader")
	d.material_override = m
	d.position = pos
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.extra_cull_margin = 0.5
	d.visible = false
	de.add_child(d)
	if not brillitos.has(de):
		brillitos[de] = []
	brillitos[de].append([d, tam])


## Antena telescopica acostada sobre el eje Z.
func varilla(padre: Node3D) -> void:
	var g := Vector3(-PI / 2, 0, 0)
	cilindro(padre, "laton", Vector3(0, 0, 0.055), 0.0062, 0.0062, 0.05, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.03), 0.0046, 0.0046, 0.14, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.16), 0.0034, 0.0034, 0.14, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.29), 0.0022, 0.0022, 0.14, g)
	cilindro(padre, "laton", Vector3(0, 0, -0.366), 0.0052, 0.0052, 0.012, g)


func _lamina(archivo: String, pos: Vector3, giro: float, tam: Vector2, marco := true) -> Node3D:
	var n := _aparte("Cuadro_" + archivo, pos, giro, func() -> void:
		if marco:
			for s: float in [-1.0, 1.0]:
				caja("madera", Vector3(s * (tam.x * 0.5 + 0.03), 0, 0.01), Vector3(0.075, tam.y + 0.13, 0.05))
				caja("madera", Vector3(0, s * (tam.y * 0.5 + 0.03), 0.01), Vector3(tam.x + 0.13, 0.075, 0.05)))
	var q := QuadMesh.new()
	q.size = tam
	var mi := MeshInstance3D.new()
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/%s.png" % archivo)
	m.roughness = 0.5 if marco else 0.95
	if marco:
		m.albedo_color = Color(1.7, 1.6, 1.5)
	mi.material_override = m
	mi.position.z = 0.012
	n.add_child(mi)
	if marco:
		cuadros.append(n)
	return n


func _silla() -> void:
	caja("madera", Vector3(0, 0.45, 0), Vector3(0.40, 0.04, 0.40))
	for x: float in [-0.17, 0.17]:
		for z: float in [-0.17, 0.17]:
			caja("madera", Vector3(x, 0.215, z), Vector3(0.04, 0.43, 0.04))
		caja("madera", Vector3(x, 0.72, -0.18), Vector3(0.04, 0.54, 0.035))
	for y: float in [0.62, 0.78, 0.94]:
		caja("madera", Vector3(0, y, -0.18), Vector3(0.34, 0.075, 0.02))
	caja("madera", Vector3(0, 0.2, 0.17), Vector3(0.32, 0.03, 0.03))


## Cuarto del radio y la tele vieja.
func _cuarto_249() -> void:
	caja("madera", Vector3(-5.40, 0.70, -7.5), Vector3(0.62, 0.05, 1.3))
	# con un cajon al frente
	caja("madera", Vector3(-5.67, 0.61, -7.5), Vector3(0.02, 0.13, 1.16))
	for s: float in [-1.0, 1.0]:
		caja("madera", Vector3(-5.42, 0.61, -7.5 + s * 0.57), Vector3(0.52, 0.13, 0.02))
		caja("madera", Vector3(-5.17, 0.61, -7.5 + s * 0.42), Vector3(0.02, 0.13, 0.32))
	for x: float in [-5.64, -5.18]:
		for z: float in [-8.05, -6.95]:
			caja("madera", Vector3(x, 0.34, z), Vector3(0.06, 0.68, 0.06))
	choque(Vector3(-5.42, 0.5, -7.5), Vector3(0.66, 1.0, 1.32))
	radio = _aparte("Radio", Vector3(-5.42, 0.725, -7.5), PI / 2, func() -> void:
		caja("baquelita", Vector3(0, 0.15, 0), Vector3(0.46, 0.27, 0.20))
		caja("baquelita", Vector3(0, 0.295, 0), Vector3(0.40, 0.03, 0.17))
		caja("baquelita", Vector3(0, 0.012, 0), Vector3(0.49, 0.024, 0.22))
		caja("tela", Vector3(-0.095, 0.165, 0.101), Vector3(0.21, 0.19, 0.006))
		for i in 6:
			caja("baquelita", Vector3(-0.18 + i * 0.034, 0.165, 0.105), Vector3(0.007, 0.19, 0.010))
		caja("laton", Vector3(0.125, 0.205, 0.100), Vector3(0.17, 0.10, 0.008))
		caja("laton", Vector3(0.17, 0.31, -0.05), Vector3(0.035, 0.02, 0.035)))
	for x: float in [0.075, 0.175]:
		cilindro(radio, "negro", Vector3(x, 0.085, 0.115), 0.024, 0.020, 0.03, Vector3(PI / 2, 0, 0))
	var caratula := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.15, 0.08)
	caratula.mesh = q
	caratula.position = Vector3(0.125, 0.205, 0.1055)
	var mc := StandardMaterial3D.new()
	mc.albedo_color = Color(0.20, 0.15, 0.08)
	mc.emission_enabled = true
	mc.emission = Color(1.0, 0.55, 0.16)
	mc.emission_energy_multiplier = 0.0
	caratula.material_override = mc
	caratula.name = "Caratula"
	radio.add_child(caratula)
	var aguja := MeshInstance3D.new()
	var qa := QuadMesh.new()
	qa.size = Vector2(0.004, 0.07)
	aguja.mesh = qa
	aguja.material_override = _liso("aguja", Color(0.35, 0.03, 0.02))
	aguja.position = Vector3(0.10, 0.205, 0.107)
	aguja.name = "Aguja"
	radio.add_child(aguja)
	antena_puesta = Node3D.new()
	radio.add_child(antena_puesta)
	varilla(antena_puesta)
	antena_puesta.position = Vector3(0.17, 0.39, -0.05)
	antena_puesta.rotation = Vector3(PI / 2, 0, 0)
	antena_puesta.visible = false
	# el pedacito roto de donde iba la antena
	tocon = cilindro(radio, "laton", Vector3(0.176, 0.338, -0.05), 0.0065, 0.0050, 0.060, Vector3(0, 0, -0.45))
	foco_radio = _omni(Vector3(-5.0, 1.0, -7.62), Color(1.0, 0.56, 0.2), 0.0, 3.6)
	foco_radio.light_cull_mask = 1
	# tele
	var tele := _aparte("Tele", Vector3(-5.25, 0, -9.42), deg_to_rad(48), func() -> void:
		caja("madera", Vector3(0, 0.22, 0), Vector3(0.62, 0.44, 0.44))
		caja("madera", Vector3(0, 0.70, 0), Vector3(0.66, 0.50, 0.44))
		caja("negro", Vector3(-0.07, 0.71, 0.215), Vector3(0.47, 0.41, 0.02))
		caja("pantalla", Vector3(-0.07, 0.71, 0.222), Vector3(0.42, 0.35, 0.02))
		caja("perilla", Vector3(0.245, 0.62, 0.222), Vector3(0.10, 0.16, 0.01)))
	for y: float in [0.76, 0.85]:
		cilindro(tele, "negro", Vector3(0.245, y, 0.235), 0.026, 0.022, 0.03, Vector3(PI / 2, 0, 0))
	choque(Vector3(-5.25, 0.5, -9.42), Vector3(0.8, 1.0, 0.8))
	var qt := QuadMesh.new()
	qt.size = Vector2(0.42, 0.35)
	tele_imagen = MeshInstance3D.new()
	tele_imagen.mesh = qt
	var mt := ShaderMaterial.new()
	mt.shader = load("res://scripts/tele.gdshader")
	if ResourceLoader.exists("res://arte/texturas/cinta.png"):
		mt.set_shader_parameter("cinta", load("res://arte/texturas/cinta.png"))
	mt.set_shader_parameter("senal", load("res://arte/texturas/senal.png"))
	tele_imagen.material_override = mt
	tele_imagen.position = Vector3(-0.07, 0.71, 0.2335)
	tele_imagen.visible = false
	tele.add_child(tele_imagen)
	foco_tele = _omni(Vector3(-4.85, 0.85, -9.05), Color(0.62, 0.74, 0.86), 0.0, 3.8)
	foco_tele.light_cull_mask = 1
	var s1 := _aparte("Silla2", Vector3(-4.7, 0, -8.55), deg_to_rad(-150), _silla)
	s1.name = "SillaRadio"
	choque(Vector3(-4.7, 0.4, -8.55), Vector3(0.4, 0.8, 0.4))
	_lamina("retrato2", Vector3(-3.5, 1.75, -5.095), PI, Vector2(0.54, 0.72))
	_lamina("retrato1", Vector3(-5.785, 1.85, -6.3), PI / 2, Vector2(0.42, 0.56))
	caja("alfombra", Vector3(-3.6, 0.004, -7.5), Vector3(1.5, 0.010, 2.2))


## Cuarto del ropero.
func _cuarto_250() -> void:
	var c := Vector3(4.98, 0, -10.2)
	caja("madera", c + Vector3(0.36, 1.08, 0), Vector3(0.04, 2.1, 1.36))
	for s: float in [-0.68, 0.68]:
		caja("madera", c + Vector3(0, 1.08, s), Vector3(0.76, 2.1, 0.045))
	caja("madera", c + Vector3(0, 0.05, 0), Vector3(0.80, 0.10, 1.44))
	caja("madera", c + Vector3(0, 2.13, 0), Vector3(0.88, 0.09, 1.52))
	caja("madera", c + Vector3(-0.02, 2.22, 0), Vector3(0.78, 0.10, 1.20))
	choque(c + Vector3(0, 1.1, 0), Vector3(0.80, 2.2, 1.44))
	var hoja := func(s: float) -> Callable:
		return func() -> void:
			caja("madera", Vector3(0, 1.09, s * 0.325), Vector3(0.035, 1.97, 0.645))
			for y: float in [0.60, 1.58]:
				caja("madera", Vector3(0, y, s * 0.325), Vector3(0.05, 0.82, 0.47))
			caja("jaladera", Vector3(-0.021, 1.08, s * 0.575), Vector3(0.008, 0.36, 0.060))
			caja("jaladera", Vector3(-0.072, 1.08, s * 0.575), Vector3(0.022, 0.26, 0.026))
			for y: float in [0.97, 1.19]:
				caja("jaladera", Vector3(-0.045, y, s * 0.575), Vector3(0.050, 0.026, 0.024))
	hoja_izq = _aparte("HojaIzq", c + Vector3(-0.385, 0, -0.66), 0.0, hoja.call(1.0))
	hoja_der = _aparte("HojaDer", c + Vector3(-0.385, 0, 0.66), 0.0, hoja.call(-1.0))
	hoja_izq.rotation.y = deg_to_rad(-62)
	hoja_der.rotation.y = deg_to_rad(18)
	# cajonera, con la sabana que la tapaba caida de un lado. Los cajones los pone Cuartos
	var k := Vector3(1.95, 0, -12.06)
	caja("madera", k + Vector3(0, 0.845, 0), Vector3(0.96, 0.035, 0.52))
	caja("madera", k + Vector3(0, 0.42, -0.225), Vector3(0.90, 0.82, 0.02))
	for s: float in [-0.44, 0.44]:
		caja("madera", k + Vector3(s, 0.42, 0), Vector3(0.025, 0.84, 0.48))
	for y: float in [0.075, 0.325, 0.575, 0.818]:
		caja("madera", k + Vector3(0, y, 0), Vector3(0.87, 0.020, 0.46))
	caja("madera", k + Vector3(0, 0.03, 0.20), Vector3(0.87, 0.06, 0.03))
	_sabana_caida(k + Vector3(-0.485, 0.866, 0))
	choque(k + Vector3(0, 0.45, 0), Vector3(0.98, 0.9, 0.52))
	silla_250 = _aparte("Silla3", Vector3(4.35, 0, -8.36), PI, _silla)
	_choque_silla = choque(Vector3(4.35, 0.45, -8.36), Vector3(0.44, 0.9, 0.44))
	_lamina("retrato3", Vector3(2.4, 1.75, -8.095), PI, Vector2(0.48, 0.64))


## Tela encimada en la orilla de un mueble: un pedazo arriba y lo demas colgando, con pliegues.
func _sabana_caida(orilla: Vector3) -> void:
	var punto := func(u: float, v: float) -> Vector3:
		var z := lerpf(-0.24, 0.275, v)
		if u < 0.45:  # arriba, arrugada
			var f := 1.0 - u / 0.45
			return orilla + Vector3(f * (0.40 + 0.06 * sin(v * 7.0 + 1.0)), 0.004 + 0.010 * absf(sin(u * 23.0 + v * 9.0)) * minf(1.0, f * 3.0), z * (1.0 - 0.10 * f * sin(v * 5.0)))
		var c := (u - 0.45) / 0.55  # colgando
		var pliegue := 0.5 + 0.5 * sin(v * 21.0 + 1.6 * sin(v * 5.0) + c * 1.3)
		return orilla + Vector3(-0.006 - c * (0.012 + 0.050 * pliegue), -c * (0.50 + 0.07 * sin(v * 4.0 + 0.6)), z * (1.0 - 0.10 * c))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in 12:
		for j in 24:
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var uv := Vector2((i + q.x) / 12.0, (j + q.y) / 24.0)
				st.set_uv(uv * Vector2(1.0, 0.6))
				st.add_vertex(punto.call(uv.x, uv.y))
	st.index()
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m: StandardMaterial3D = mats["sabana"].duplicate()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)


func _pasillo() -> void:
	# la alfombra gira para correr a lo largo
	caja("alfombra", Vector3(0, 0.004, -6.05), Vector3(1.1, 0.012, 13.2))
	silla = _aparte("Silla", Vector3(0.70, 0, -4.75), -PI / 2, _silla)
	_lamina("retrato1", Vector3(-0.985, 1.72, -4.4), PI / 2, Vector2(0.46, 0.61))
	cuadro_que_falta = _lamina("retrato2", Vector3(-0.985, 1.72, -5.5), PI / 2, Vector2(0.46, 0.61))
	_lamina("retrato3", Vector3(0.985, 1.72, -8.4), -PI / 2, Vector2(0.46, 0.61))
	_lamina("retrato3", Vector3(-0.985, 1.72, -9.6), PI / 2, Vector2(0.46, 0.61))
	# lamparita de pared, la unica que sirve
	cilindro(self, "laton", Vector3(0.93, 1.90, -1.0), 0.03, 0.05, 0.10)
	caja("laton", Vector3(0.96, 1.86, -1.0), Vector3(0.09, 0.14, 0.09))
	var pan := cilindro(self, "sabana", Vector3(0.90, 2.02, -1.0), 0.095, 0.06, 0.15)
	var mp := StandardMaterial3D.new()
	mp.albedo_color = Color(0.4, 0.3, 0.2)
	mp.emission_enabled = true
	mp.emission = Color(1.0, 0.50, 0.18)
	mp.emission_energy_multiplier = 0.7
	pan.material_override = mp
	pan.name = "Pantalla"
	lampara = _omni(Vector3(0.70, 2.0, -1.0), Color(1.0, 0.58, 0.26), 0.75, 5.0)
	lampara.set_meta("pantalla", mp)
	resto = _omni(Vector3(-0.55, 1.15, -3.2), Color(0.62, 0.50, 0.42), 0.0, 1.75)
	resto.light_specular = 0.0
	resto.visible = false
	# algo sin forma. Se nota solo porque tapa lo poco que se distingue
	sombra = Node3D.new()
	add_child(sombra)
	_humo = ShaderMaterial.new()
	_humo.shader = load("res://scripts/bulto.gdshader")
	var bola := CapsuleMesh.new()
	bola.radius = 0.5
	bola.height = 3.6
	bola.radial_segments = 48
	bola.rings = 24
	var monton := MeshInstance3D.new()
	monton.mesh = bola
	monton.material_override = _humo
	monton.scale = Vector3(0.62, 1.0, 2.15)
	monton.position.y = 1.42
	monton.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	monton.extra_cull_margin = 1.0
	sombra.add_child(monton)
	sombra.visible = false


## Por debajo de la puerta de entrada se mete la luz de los relampagos.
func _rendija() -> void:
	var q := PlaneMesh.new()
	q.size = Vector2(0.94, 0.62)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	rendija = ShaderMaterial.new()
	rendija.shader = load("res://scripts/rendija.gdshader")
	mi.material_override = rendija
	mi.position = Vector3(0, 0.022, 0.62)
	mi.rotation.y = PI
	add_child(mi)


## Pisadas de tierra. Cada una: [x, z, hacia donde ve (0 = al fondo), largo, izquierda]
func _pisadas(lista: Array) -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for h: Array in lista:
		var b := Basis(Vector3.UP, h[2])
		var l: float = h[3] * 0.5
		var a := l * 0.42
		var u := -1.0 if h[4] else 1.0
		for v: Array in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.5 - 0.5 * v[0] * u, 0.5 + 0.5 * v[1]))
			st.add_vertex(Vector3(h[0], 0.0135, h[1]) + b * Vector3(v[0] * a, 0, v[1] * l))
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/pisada.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1, 1, 1, 0.80)
	m.roughness = 0.95
	m.metallic_specular = 0.1
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Un caminito de pisadas por estos puntos.
func _camino(puntos: Array, largo: float, paso: float, separa: float) -> Array:
	var l := []
	var izq := true
	for i in puntos.size() - 1:
		var a: Vector2 = puntos[i]
		var b: Vector2 = puntos[i + 1]
		var d := (b - a).normalized()
		var n := maxi(1, roundi(a.distance_to(b) / paso))
		for k in n:
			var p := a.lerp(b, float(k) / n) + Vector2(d.y, -d.x) * separa * (1.0 if izq else -1.0)
			l.append([p.x, p.y, atan2(-d.x, -d.y) + (0.10 if izq else -0.10), largo, izq])
			izq = not izq
	return l


func _huellas() -> void:
	# las de ella llegan a la puerta 251 y ahi se acaban
	var l := _camino([Vector2(-0.02, 0.62), Vector2(-0.05, -1.35), Vector2(-0.98, -1.98)], 0.255, 0.44, 0.085)
	l.append_array(_camino([Vector2(0.42, 0.62), Vector2(0.60, -0.62)], 0.165, 0.30, 0.055))
	huellas_llegan = _pisadas(l)
	# estas aparecen despues: salen de ahi y se van al fondo
	huellas_salen = _pisadas(_camino([Vector2(-0.90, -2.06), Vector2(-0.18, -2.75), Vector2(-0.10, -7.0), Vector2(0.10, -12.4)], 0.255, 0.46, 0.085))
	huellas_salen.visible = false


## Queda tirada a medio cuarto.
func tira_silla() -> void:
	silla_250.position = Vector3(3.75, 0.21, -9.10)
	silla_250.rotation = Vector3(deg_to_rad(-90), deg_to_rad(28), 0)
	_choque_silla.position = Vector3(3.66, 0.15, -8.94)


## Si nadie la ve, la puerta ya estaba asi. Sin ruido.
func puerta_ya(k: String, abierta: bool) -> void:
	var p: Dictionary = puertas[k]
	p.abierta = abierta
	p.nodo.rotation.y = deg_to_rad(PUERTAS[k][2 if abierta else 1])
	ver_cuarto(k, abierta)


## Cruza el pasillo a jalones, al ritmo de lo que se oye arrastrar. Sin luz.
func cruza_pasillo(desde: float, hasta: float, segundos: float) -> void:
	const JALONES := [[0.1, 1.8, 0.26], [2.35, 4.45, 0.34], [5.05, 6.55, 0.22], [6.95, 8.25, 0.18]]
	sombra.position = Vector3(-0.10, 0, desde)
	_humo.set_shader_parameter("rumbo", signf(hasta - desde))
	sombra_fuerza(1.0)
	var t := 0.0
	while t < segundos and sombra.visible:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		t += get_process_delta_time()
		var k := 0.0
		for j: Array in JALONES:
			k += j[2] * smoothstep(j[0], j[1], t)
		sombra.position.z = lerpf(desde, hasta, k)
	sombra_fuerza(0.0)


func sombra_fuerza(f: float) -> void:
	sombra.visible = f > 0.0
	_humo.set_shader_parameter("fuerza", f)


func radio_prendido(f: float) -> void:
	foco_radio.light_energy = 0.75 * f
	var m: StandardMaterial3D = radio.get_node("Caratula").material_override
	m.emission_energy_multiplier = 1.6 * f


func lampara_fuerza(f: float) -> void:
	lampara.light_energy = 0.75 * f
	lampara.get_meta("pantalla").emission_energy_multiplier = 0.7 * f
