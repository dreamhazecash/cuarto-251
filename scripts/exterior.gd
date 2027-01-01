class_name Exterior
extends Node3D
## La llegada: viento, neblina, arboles casi pelones y una casita como pura silueta. Solo se usa en el intro.

var casa: Casa
var mama: Mama
var ambiente: Environment
var hoja: Node3D
var _negro: StandardMaterial3D
var _rayo: DirectionalLight3D
const NOCHE := Color(0.007, 0.010, 0.017)
const CIELO := Color(0.106, 0.122, 0.150)
const RAYO := 0.21
const HOJAS := 0.30  # cuantas hojas les quedan a los arboles
const DENSA := 0.098
var _adentro: StandardMaterial3D
var _bancos: ShaderMaterial
var _bajita: ShaderMaterial
var _follaje: ShaderMaterial
var _puntas: Array = []     # donde nacen las hojas de cada arbol
var _vuelan: Array = []     # las que pasan enfrente: [hoja, de donde, a donde, cuanto lleva, cuanto tarda, giro]
var _sigue := 1.0
var jugador: Jugador


func _ready() -> void:
	_negro = StandardMaterial3D.new()
	_negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_negro.albedo_color = NOCHE
	_casita()
	_porche()
	_camino()
	_bosque()
	_neblina()
	_hojas()
	_hojas_piso()
	_rayo = DirectionalLight3D.new()
	_rayo.light_color = Color(0.65, 0.76, 1.0)
	_rayo.light_energy = RAYO
	_rayo.rotation = Vector3(-0.7, 2.6, 0)
	add_child(_rayo)
	var luna := OmniLight3D.new()
	luna.light_color = Color(0.60, 0.72, 1.0)
	luna.light_energy = 1.2
	luna.omni_range = 12.0
	luna.position = Vector3(-1.9, 3.0, 3.6)
	add_child(luna)


func _malla(m: Mesh, pos: Vector3, mat: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation = giro
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _bloque(x: float, z: float, w: float, h: float, punta := 0.0) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(w, h, 3.0)
	_malla(b, Vector3(x, h * 0.5, z), _negro)
	if punta > 0.0:
		var p := PrismMesh.new()
		p.size = Vector3(w * 1.12, punta, 3.2)
		_malla(p, Vector3(x, h + punta * 0.5, z), _negro)


func _torre(x: float, z: float, r: float, h: float, punta: float) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 8
	_malla(c, Vector3(x, h * 0.5, z), _negro)
	var t := CylinderMesh.new()
	t.top_radius = 0.02
	t.bottom_radius = r * 1.25
	t.height = punta
	t.radial_segments = 8
	_malla(t, Vector3(x, h + punta * 0.5, z), _negro)


func _ventana(x: float, y: float, z: float, w: float, h: float, f: float) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.62, 0.34, 0.12) * f
	m.disable_fog = true
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	_malla(q, Vector3(x, y, z), m)
	var b := BoxMesh.new()
	b.size = Vector3(0.05, h, 0.02)
	_malla(b, Vector3(x, y, z + 0.02), _negro)
	b = BoxMesh.new()
	b.size = Vector3(w, 0.05, 0.02)
	_malla(b, Vector3(x, y + h * 0.1, z + 0.02), _negro)


## Por fuera es una casita: cabe un cuarto. Por dentro no se acaba.
func _casita() -> void:
	# el centro va hueco: ahi esta la entrada
	for l: float in [-1.0, 1.0]:
		_bloque(l * 1.95, -3.30, 1.30, 3.0)
	var alto := BoxMesh.new()
	alto.size = Vector3(5.2, 0.5, 3.0)
	_malla(alto, Vector3(0, 3.20, -3.30), _negro)
	var techo := PrismMesh.new()
	techo.size = Vector3(6.1, 1.95, 3.7)
	_malla(techo, Vector3(0, 4.05, -3.45), _negro)
	_bloque(1.55, -3.9, 0.52, 5.35)  # chimenea
	_ventana(-1.62, 1.95, -1.70, 0.66, 0.86, 0.22)


func _porche() -> void:
	var antes := casa._acum
	casa._acum = {}
	for i in 3:
		casa.caja("madera", Vector3(0, 0.075 + i * 0.15, 1.75 - i * 0.32), Vector3(1.7, 0.15, 0.34))
	casa.caja("piso", Vector3(0, 0.40, -0.35), Vector3(3.3, 0.10, 2.9))
	casa.caja("madera", Vector3(0, 2.98, -0.35), Vector3(3.5, 0.12, 2.9))
	for x: float in [-1.5, 1.5]:
		casa.caja("madera", Vector3(x, 1.70, 0.92), Vector3(0.13, 2.5, 0.13))
		casa.caja("madera", Vector3(x, 2.86, 0.92), Vector3(0.28, 0.12, 0.20))
		casa.caja("madera", Vector3(x, 1.20, -0.42), Vector3(0.07, 0.07, 2.6))
		for k in 9:
			casa.caja("madera", Vector3(x, 0.82, -1.55 + k * 0.28), Vector3(0.04, 0.75, 0.04))
	# el frente, de tablas
	for l: float in [-1.0, 1.0]:
		casa.caja("madera", Vector3(l * 1.62, 1.72, -1.8), Vector3(1.94, 2.80, 0.12))
		for k in 13:
			casa.caja("madera", Vector3(l * 1.62, 0.44 + k * 0.215, -1.735), Vector3(1.96, 0.018, 0.03))
		casa.caja("madera", Vector3(l * 0.58, 1.55, -1.74), Vector3(0.14, 2.3, 0.2))
	for s: float in [-0.36, 0.36]:
		casa.caja("madera", Vector3(-1.62 + s, 1.95, -1.70), Vector3(0.07, 0.98, 0.06))
	for s: float in [-0.46, 0.46]:
		casa.caja("madera", Vector3(-1.62, 1.95 + s, -1.70), Vector3(0.80, 0.07, 0.07))
	casa.caja("madera", Vector3(0, 2.92, -1.8), Vector3(1.4, 0.42, 0.12))
	casa.caja("madera", Vector3(0, 2.66, -1.74), Vector3(1.4, 0.14, 0.22))
	casa._soltar(self)
	hoja = Node3D.new()
	add_child(hoja)
	hoja.position = Vector3(-0.49, 0.45, -1.84)
	casa._hoja()
	casa._soltar(hoja)
	casa._perilla(hoja)
	casa._acum = antes
	# adentro no se ve nada: negro
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color.BLACK
	_adentro = m
	var fondo := QuadMesh.new()
	fondo.size = Vector2(2.4, 3.0)
	_malla(fondo, Vector3(0, 1.9, -4.6), m)
	var lado := QuadMesh.new()
	lado.size = Vector2(2.8, 3.0)
	for x: float in [-1.0, 1.0]:
		_malla(lado, Vector3(x * 1.2, 1.9, -3.25), m, Vector3(0, -x * PI / 2, 0))
	var piso := QuadMesh.new()
	piso.size = Vector2(2.4, 2.75)
	_malla(piso, Vector3(0, 0.452, -3.25), m, Vector3(-PI / 2, 0, 0))
	_malla(piso, Vector3(0, 2.93, -3.25), m, Vector3(PI / 2, 0, 0))


func _camino() -> void:
	var tierra := StandardMaterial3D.new()
	tierra.albedo_texture = load("res://arte/texturas/techo.png")
	tierra.normal_enabled = true
	tierra.normal_texture = load("res://arte/texturas/techo_n.png")
	tierra.normal_scale = 2.0
	tierra.albedo_color = Color(1.0, 0.86, 0.70)
	tierra.roughness = 0.96
	tierra.metallic_specular = 0.08
	tierra.uv1_scale = Vector3(16, 16, 1)
	var p := PlaneMesh.new()
	p.size = Vector2(60, 40)
	_malla(p, Vector3(0, 0, 8), tierra)
	var barra := BoxMesh.new()
	barra.size = Vector3(0.035, 1.25, 0.035)
	var riel := BoxMesh.new()
	riel.size = Vector3(0.04, 0.04, 9.0)
	var punta := CylinderMesh.new()
	punta.top_radius = 0.0
	punta.bottom_radius = 0.035
	punta.height = 0.14
	punta.radial_segments = 4
	for s: float in [-1.0, 1.0]:
		for y: float in [0.25, 1.05]:
			_malla(riel, Vector3(s * 1.75, y, 8.5), casa.mats["fierro"])
		for i in 24:
			if (i * 7 + int(s)) % 9 == 0:
				continue
			_malla(barra, Vector3(s * 1.75, 0.62, 4.2 + i * 0.38), casa.mats["fierro"], Vector3(0, 0, sin(i * 5.1) * 0.05))
			_malla(punta, Vector3(s * 1.75, 1.31, 4.2 + i * 0.38), casa.mats["fierro"])


## Tres arboles distintos, repetidos. Se van perdiendo en la neblina.
func _bosque() -> void:
	seed(251)
	var tipos: Array[ArrayMesh] = []
	var copas: Array = []
	_follaje = ShaderMaterial.new()
	_follaje.shader = load("res://scripts/hojas_arbol.gdshader")
	_follaje.set_shader_parameter("tono", NOCHE)
	var lugares: Array = []
	for k in 3:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_puntas = []
		var alto: float = [3.4, 4.2, 2.7][k]
		_rama(st, Vector3(0, -0.1, 0), Vector3(randf_range(-0.10, 0.10), 1, 0.04).normalized(), alto, [0.15, 0.19, 0.13][k], 4)
		tipos.append(st.commit())
		copas.append([_copa(false), _copa(true)])
		lugares.append([])
	# los de la orilla del camino, puestos a mano
	for p: Array in [[-3.3, 9.6, 0, 1.0], [3.5, 8.2, 1, 0.95], [-4.4, 6.0, 1, 1.05], [4.6, 5.0, 0, 1.0], [-3.9, 2.6, 2, 1.1], [4.3, 1.4, 1, 0.9], [-4.6, -1.4, 0, 1.15], [5.0, -2.6, 2, 1.3]]:
		lugares[p[2]].append(Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * p[3]), Vector3(p[0], 0, p[1])))
	# y el monte
	for i in 46:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(lado * randf_range(5.6, 17.0), 0, 13.0 - 22.0 * (i + randf()) / 46.0)
		lugares[i % 3].append(Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.85, 1.45)), p))
	for i in 9:  # atras de la casita
		lugares[i % 3].append(Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(1.1, 1.6)), Vector3(-7.0 + i * 1.75 + randf(), 0, randf_range(-8.5, -6.5))))
	randomize()
	for k in 3:
		_repite(tipos[k], lugares[k], _negro)
		# y sus hojas: los de la orilla del camino se ven de cerca, los del monte no
		_repite(copas[k][0], lugares[k].filter(func(t: Transform3D) -> bool: return absf(t.origin.x) < 5.1 and t.origin.z > -4.0), _follaje)
		_repite(copas[k][1], lugares[k].filter(func(t: Transform3D) -> bool: return not (absf(t.origin.x) < 5.1 and t.origin.z > -4.0)), _follaje)


func _repite(m: Mesh, lugares: Array, mat: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = lugares.size()
	for i in mm.instance_count:
		mm.set_instance_transform(i, lugares[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func _rama(st: SurfaceTool, o: Vector3, d: Vector3, l: float, g: float, n: int) -> void:
	var lados := 6 if n == 4 else (4 if n > 1 else 3)
	var a := d.cross(Vector3(0.3, 0.1, 1)).normalized()
	var b := a.cross(d)
	var fin := g * (0.64 if n > 0 else 0.15)
	for i in lados:
		var q := TAU * i / lados
		var r := TAU * (i + 1) / lados
		var u := a * cos(q) + b * sin(q)
		var v := a * cos(r) + b * sin(r)
		for p: Vector3 in [o + u * g, o + d * l + u * fin, o + v * g, o + v * g, o + d * l + u * fin, o + d * l + v * fin]:
			st.add_vertex(p)
	if n <= 1:
		_puntas.append([o, d, l])
	if n == 0:
		return
	for i in (3 if n > 2 else 2):
		var e := Vector3(randf_range(-1, 1), randf_range(-0.10, 0.65), randf_range(-1, 1))
		_rama(st, o + d * l * (1.0 if i < 2 else 0.72), (d + e * 0.95).normalized(), l * randf_range(0.48, 0.70), fin * (0.95 if i == 0 else 0.7), n - 1)


## Las hojas que quedan: unas ramitas llenas y las demas peladas.
func _copa(lejos: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var azar := RandomNumberGenerator.new()  # aparte, para no mover los arboles de su lugar
	azar.seed = 30
	for p: Array in _puntas:
		if azar.randf() > HOJAS:
			continue
		for i in (13 if lejos else 23):
			var o: Vector3 = p[0] + p[1] * p[2] * azar.randf_range(0.10, 1.10) + Vector3(azar.randf() - 0.5, azar.randf() - 0.6, azar.randf() - 0.5) * 0.30
			var d := (Vector3(azar.randf_range(-1, 1), azar.randf_range(-1.3, 0.3), azar.randf_range(-1, 1))).normalized()
			var a := d.cross(Vector3(azar.randf() - 0.5, 0.3, azar.randf() - 0.5)).normalized()
			var l := azar.randf_range(0.17, 0.29) * (1.25 if lejos else 1.0)
			var w := l * 0.27
			var v := [o, o + d * l * 0.45 + a * w, o + d * l, o + d * l * 0.45 - a * w]
			for q: int in ([0, 1, 3, 1, 2, 3] if not lejos else [0, 1, 2]):
				st.set_uv(Vector2(0.5, [0.15, 0.6, 1.0, 0.6][q]))
				st.add_vertex(v[q] + (a * w * 0.8 if lejos and q == 1 else Vector3.ZERO))
	st.index()
	return st.commit()


## Una hoja seca: con pico, doblada por el nervio y con la punta enroscada.
func _una_hoja(l: float, enrosca := 1.0, fina := true) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f := [[0.0, 0.0, 0.0], [0.22, 0.20, 0.02], [0.45, 0.27, 0.05], [0.72, 0.18, 0.11], [1.0, 0.0, 0.22]]
	if not fina:
		f = [[0.0, 0.0, 0.0], [0.40, 0.27, 0.05], [1.0, 0.0, 0.22]] if l < 0.09 else [[0.0, 0.0, 0.0], [0.26, 0.23, 0.03], [0.62, 0.22, 0.09], [1.0, 0.0, 0.22]]  # las del piso se ven de lejos
	for s: float in [-1.0, 1.0]:
		for i in f.size() - 1:
			var a: Array = f[i]
			var b: Array = f[i + 1]
			var c := [Vector3(0, a[2] * enrosca, a[0]), Vector3(s * a[1], a[2] * enrosca + a[1] * 0.45 * enrosca, a[0]), Vector3(s * b[1], b[2] * enrosca + b[1] * 0.45 * enrosca, b[0]), Vector3(0, b[2] * enrosca, b[0])]
			for q: int in [0, 1, 2, 0, 2, 3]:
				var v: Vector3 = c[q]
				st.set_uv(Vector2(0.5 + v.x * 1.7, v.z))
				st.add_vertex((v - Vector3(0, 0, 0.5)) * l)
	st.generate_normals()
	st.index()
	return st.commit()


## Hojarasca: junto a la reja y al pie de los arboles hay mas; en el camino, unas cuantas.
func _hojas_piso() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 251
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.85
	m.metallic_specular = 0.25
	for tipo in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _una_hoja(0.105 if tipo == 0 else 0.080, 1.0 if tipo == 0 else 0.45, false)
		mm.instance_count = 620
		for i in mm.instance_count:
			var z := azar.randf_range(1.9, 13.2)
			var x := azar.randf_range(-1.55, 1.55)
			if i % 5 > 0:
				# se juntan contra la reja
				x = (1.0 if azar.randf() < 0.5 else -1.0) * (1.72 + azar.randfn(0.0, 0.30) + (absf(azar.randfn(0.0, 1.5)) if i % 2 == 0 else 0.0))
			var b := Basis.from_euler(Vector3(azar.randfn(0.0, 0.28), azar.randf() * TAU, azar.randfn(0.0, 0.30) + (PI if azar.randf() < 0.4 else 0.0)))
			mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * azar.randf_range(0.75, 1.25)), Vector3(x, 0.022 + azar.randf() * 0.012, z)))
			mm.set_instance_color(i, Color(0.52, 0.33, 0.17).lerp([Color(0.30, 0.20, 0.13), Color(0.62, 0.45, 0.20), Color(0.42, 0.20, 0.11)][i % 3], azar.randf()))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	# unas ya se subieron al porche
	for p: Array in [[-0.62, 0.465, 0.55, 0.4], [0.72, 0.465, 0.30, 2.1], [1.15, 0.465, -0.60, 4.0], [-1.22, 0.465, -0.35, 1.2], [0.48, 0.165, 1.72, 5.1], [-0.35, 0.315, 1.42, 3.0], [0.30, 0.465, -0.95, 0.9]]:
		var h := _malla(_una_hoja(0.10), Vector3(p[0], p[1], p[2]), null, Vector3(0.1, p[3], 0.12))
		var c: StandardMaterial3D = m.duplicate()
		c.vertex_color_use_as_albedo = false
		c.albedo_color = Color(0.48, 0.30, 0.15)
		h.material_override = c


## Cada rato pasa una hoja por enfrente: unas frente a mama y otras frente a el. El viento va de izquierda a derecha.
func _process(dt: float) -> void:
	if jugador != null and is_instance_valid(mama) and jugador.velocity.length() > 0.3:
		_sigue -= dt
		if _sigue <= 0.0:
			_sigue = randf_range(1.5, 2.3)
			_suelta_hoja()
	for v: Array in _vuelan.duplicate():
		v[3] += dt
		var k: float = v[3] / v[4]
		var h: MeshInstance3D = v[0]
		if k >= 1.0:
			h.queue_free()
			_vuelan.erase(v)
			continue
		var t: float = v[3]
		h.position = to_local(jugador.global_position) + (v[1] as Vector3).lerp(v[2], k) + Vector3(0.10 * sin(t * 2.1), 0.10 * sin(t * 2.9 + v[5].x) + 0.05 * sin(t * 6.1), 0.06 * cos(t * 2.3))
		h.rotation = Vector3(t * 3.1 + v[5].x, t * 1.9 + v[5].y, 0.9 * sin(t * 2.7) + v[5].z)


var _cuantas := 0
func _suelta_hoja() -> void:
	_cuantas += 1
	# van medidas desde los pies de Luka, para que crucen aunque vayan caminando
	var tarda := randf_range(2.2, 2.8)
	var de := Vector3(-2.3, 1.50, -1.75)  # por delante de ella
	var a := Vector3(2.1, 0.85, -1.15)
	match _cuantas % 3:
		1:  # entre los dos: se ve cruzar sobre la espalda de ella
			de = Vector3(-1.25, 1.42, -0.58)
			a = Vector3(1.45, 0.92, -0.46)
		2:  # mero frente a la cara de el
			de = Vector3(-1.15, 1.16, -0.52)
			a = Vector3(1.10, 1.00, -0.42)
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/hoja_vuela.gdshader")
	m.set_shader_parameter("tono", Color(0.26, 0.165, 0.085).lerp(Color(0.17, 0.085, 0.05), randf()))
	var h := _malla(_una_hoja(randf_range(0.065, 0.090)), to_local(jugador.global_position) + de, m)
	_vuelan.append([h, de, a, 0.0, tarda, Vector3(randf(), randf(), randf()) * TAU])


func _neblina() -> void:
	_bancos = ShaderMaterial.new()
	_bancos.shader = load("res://scripts/neblina.gdshader")
	_bancos.set_shader_parameter("nubes", load("res://arte/texturas/nubes.png"))
	_bancos.set_shader_parameter("fuerza", 0.50)
	_bajita = _bancos.duplicate()
	_bajita.set_shader_parameter("piso", true)
	_bajita.set_shader_parameter("fuerza", 0.80)
	var q := QuadMesh.new()
	q.size = Vector2(36, 5.4)
	for z: float in [8.4, 5.6, 2.9, 0.4, -6.0]:
		_malla(q, Vector3(0, 2.7, z), _bancos)
	var p := PlaneMesh.new()
	p.size = Vector2(34, 26)
	for y: float in [0.16, 0.34]:
		_malla(p, Vector3(y * 6.0, y, 2.6), _bajita)
	_tono(CIELO)


func _tono(c: Color) -> void:
	for m: ShaderMaterial in [_bancos, _bajita]:
		m.set_shader_parameter("tono", c * 1.22)
	if is_instance_valid(mama):
		# que la neblina del suelo se la coma poco a poco, sin raya
		var n := (c * 1.15).lerp(Color.WHITE * c.get_luminance() * 1.15, 0.45).srgb_to_linear()
		mama.pinta("niebla", Vector3(n.r, n.g, n.b) * lerpf(1.9, 0.62, clampf((c.get_luminance() - 0.17) / 0.28, 0.0, 1.0)))


func _hojas() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.055)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = 110
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(randf_range(-6, 6), 0.04, randf_range(2.2, 12))))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/hojas.gdshader")
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-7, -1, 1), Vector3(14, 4, 13))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func empezar(e: Environment) -> void:
	ambiente = e
	e.background_color = CIELO
	e.fog_light_color = CIELO
	e.fog_density = DENSA
	e.fog_sky_affect = 0.0  # para que se vea el relampago


func terminar() -> void:
	ambiente.background_color = Color(0.004, 0.005, 0.007)
	ambiente.fog_light_color = Color(0.030, 0.030, 0.031)
	ambiente.fog_density = 0.085
	queue_free()


func relampago() -> void:
	for f: float in [1.0, 0.25, 0.8, 0.45, 0.2, 0.08, 0.0]:
		if not is_inside_tree():
			return
		var c := CIELO.lerp(Color(0.36, 0.43, 0.56), f)
		ambiente.background_color = c
		await get_tree().process_frame  # el cielo cambia un cuadro despues que lo demas
		if not is_inside_tree():
			return
		ambiente.fog_light_color = c
		_tono(c)
		_rayo.light_energy = RAYO + 1.3 * f
		_negro.albedo_color = NOCHE.lerp(Color(0.035, 0.045, 0.068), f)
		_follaje.set_shader_parameter("tono", _negro.albedo_color)
		await get_tree().create_timer(0.07, false).timeout


func abrir() -> void:
	_adentro.disable_fog = true  # lo de adentro es negro de verdad
	Ritmo.mueve(hoja, deg_to_rad(84), "puerta_casa")
