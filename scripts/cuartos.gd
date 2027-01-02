class_name Cuartos
extends Node3D
## Bano de los 60 (247), oficina (245) y el cuarto de la mecedora (246).

var casa: Casa
var bano: Node3D
var oficina: Node3D
var vacio: Node3D
var cajones: Array[Node3D] = []
var cajon_abierto: Array[bool] = []
var llave: Node3D
var nota: Node3D
var reloj: Reloj
var tictac: AudioStreamPlayer3D
var mecedora: Node3D
var silla_en := SILLA      # donde esta la mecedora
var _silla_gira := 0.30
var espejo: Node3D
var vidrios: Node3D
var sangre: Node3D
var senal: MeshInstance3D  # la misma que sale en la tele. Va en el mueble donde esta la llave, apenas marcada
var llave_en := "taza"     # taza, escritorio, archivero o cajonera
var _llave_cajon := 0
var chorro: Node3D          # el agua de la regadera
var chorrito: Node3D        # la del lavabo
var llaves_tina: Array[Node3D] = []
var llaves_lavabo: Array[Node3D] = []
var _aguas: Array[ShaderMaterial] = []
var cortina: Node3D
var luz_ventana: OmniLight3D
var ventana: Node3D          # la del 246
var _choque_silla: CollisionShape3D
var _choque_reloj: CollisionShape3D
var _polvos: Array[Node3D] = []
var silla_oficina: Node3D
const CORTINA_CERRADA := 2.42
var _t := 0.0
var _vaiven := 0.0
const ESPEJO := Vector3(2.95, 1.50, -7.80)
const SILLA := Vector3(-3.45, 0, -1.62)
const TAPA := Vector3(4.02, 0.785, -7.732)
const BISAGRA := Vector3(4.02, 0.430, -7.605)   # donde giran el asiento y la tapa de la taza
const BOQUILLA := Vector3(4.96, 1.915, -7.560)  # la cara de la regadera, por donde sale el agua
const RUMBO := Vector3(0, -0.934, 0.358)
const PICO := Vector3(2.95, 1.012, -7.668)
var asiento: Node3D
var tapa_taza: Node3D
var tapa_tanque: MeshInstance3D
var archivos: Array[Node3D] = []
var archivo_abierto: Array[bool] = []
var linterna: Node3D       # apagada, en un cajon de alguno de estos muebles
var gavetas: Array[Dictionary] = []  # la de la mesa del radio y las tres de la cajonera: {nodo, eje, cerrada, abierta, si}
var _linterna_en: Array = ["archivero", 1]
static var _ultimo_cuarto := ""
const RELOJ := Vector3(-5.60, 0, -4.35)


func _ready() -> void:
	casa._mat("azulejo", 0.6, 0.34).albedo_color = Color(0.66, 0.62, 0.56)
	casa._mat("mosaico", 0.8, 0.45).albedo_color = Color(0.72, 0.68, 0.60)
	casa._mat("esmalte", 1.0, 0.22)
	casa._liso("cromo", Color(0.42, 0.42, 0.40), 0.28, 0.45)
	casa._liso("papelito", Color(0.55, 0.49, 0.36), 0.95)
	casa._liso("libro1", Color(0.16, 0.05, 0.04), 0.8)
	casa._liso("libro2", Color(0.05, 0.09, 0.07), 0.8)
	casa._liso("libro3", Color(0.15, 0.11, 0.06), 0.8)
	bano = _cuarto(_bano)
	oficina = _cuarto(_oficina)
	vacio = _cuarto(_vacio)
	for c: Node3D in [bano, oficina, vacio]:
		c.visible = false
	_gavetas()
	_sortea_linterna()


## Cada cuarto cuelga de su nodo: con la puerta cerrada no se dibuja.
func _cuarto(armar: Callable) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var antes := casa._acum
	casa._acum = {}
	armar.call(n)
	casa._soltar(n)
	casa._acum = antes
	return n


func _omni(padre: Node3D, pos: Vector3, c: Color, e: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	padre.add_child(l)
	return l


# ---------------------------------------------------------------- bano

func _bano(n: Node3D) -> void:
	casa.caja("mosaico", Vector3(3.28, 0.006, -6.80), Vector3(4.2, 0.012, 2.16))
	for d: Array in [[Vector3(3.28, 0.70, -5.74), Vector3(4.2, 1.40, 0.02)], [Vector3(3.28, 0.70, -7.86), Vector3(4.2, 1.40, 0.02)], [Vector3(5.36, 0.70, -6.80), Vector3(0.02, 1.40, 2.16)], [Vector3(1.215, 0.70, -7.42), Vector3(0.02, 1.40, 0.90)], [Vector3(1.215, 0.70, -5.78), Vector3(0.02, 1.40, 0.10)]]:
		casa.caja("azulejo", d[0], d[1])
		casa.caja("techo", d[0] + Vector3(0, 1.55, 0), Vector3(d[1].x, 1.70, d[1].z))
		casa.caja("negro", d[0] + Vector3(0, 0.71, 0), Vector3(d[1].x + 0.012, 0.05, d[1].z + 0.012))
	# arriba de la puerta, y su marco por este lado
	casa.caja("techo", Vector3(1.215, 2.68, -6.40), Vector3(0.02, 0.84, 1.24))
	casa.caja("madera", Vector3(1.225, 1.065, -5.845), Vector3(0.05, 2.13, 0.05))
	casa.caja("madera", Vector3(1.225, 1.065, -6.955), Vector3(0.05, 2.13, 0.07))
	casa.caja("madera", Vector3(1.230, 2.20, -6.40), Vector3(0.06, 0.15, 1.24))
	casa.choque(Vector3(4.96, 0.4, -6.80), Vector3(0.80, 0.8, 1.9))
	casa.choque(Vector3(2.95, 0.5, -7.62), Vector3(0.55, 1.0, 0.42))
	casa.choque(Vector3(4.02, 0.4, -7.50), Vector3(0.42, 0.8, 0.62))
	var rosa: StandardMaterial3D = casa.mats["esmalte"].duplicate()
	rosa.albedo_color = Color(0.50, 0.35, 0.31)
	rosa.uv1_triplanar = true
	rosa.uv1_scale = Vector3.ONE * 0.9
	casa.modelo(n, "tina", rosa).position = Vector3(4.96, 0, -6.80)
	casa.modelo(n, "lavabo", rosa).position = Vector3(2.95, 0, -7.62)
	casa.modelo(n, "inodoro", rosa).position = Vector3(4.02, 0, -7.50)
	# el deposito: la tapa se quita, y adentro hay agua
	tapa_tanque = casa.modelo(n, "tapa_tanque", rosa)
	tapa_tanque.position = TAPA
	var agua := MeshInstance3D.new()
	var qa := QuadMesh.new()
	qa.size = Vector2(0.376, 0.118)
	agua.mesh = qa
	var ma := StandardMaterial3D.new()
	ma.albedo_color = Color(0.05, 0.055, 0.035, 0.55)
	ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ma.roughness = 0.08
	agua.material_override = ma
	agua.rotation.x = -PI / 2
	agua.position = Vector3(4.02, 0.728, -7.735)
	n.add_child(agua)
	casa.caja("fierro", Vector3(4.02, 0.690, -7.735), Vector3(0.38, 0.01, 0.12))
	llave = Node3D.new()
	hacer_llave(llave)
	casa.brillito(llave, Vector3(0, 0.012, 0.030), 0.55)
	n.add_child(llave)
	llave.position = Vector3(4.00, 0.744, -7.772)
	llave.rotation = Vector3(-0.35, PI / 2, 0)
	llave.visible = false  # no esta hasta que la tele le dice donde
	casa.cilindro(n, "perilla", Vector3(3.93, 0.742, -7.735), 0.004, 0.004, 0.17, Vector3(0, 0, PI / 2 - 0.12))
	var hueso: StandardMaterial3D = rosa.duplicate()
	hueso.albedo_color = Color(0.30, 0.27, 0.20)
	hueso.uv1_scale = Vector3.ONE * 1.7
	hueso.roughness = 0.55
	# el asiento y la tapa: cada uno sube y baja por su lado
	asiento = Node3D.new()
	tapa_taza = Node3D.new()
	for b: Array in [[asiento, "asiento"], [tapa_taza, "tapa_taza"]]:
		n.add_child(b[0])
		b[0].position = BISAGRA
		casa.modelo(b[0], b[1], hueso)
	for x: float in [-0.075, 0.075]:
		casa.cilindro(n, "cromo", BISAGRA + Vector3(x, -0.004, 0), 0.0105, 0.0105, 0.046, Vector3(0, 0, PI / 2))
	# el agua de adentro, quieta y sucia
	var hondo := CylinderMesh.new()
	hondo.top_radius = 1.0
	hondo.bottom_radius = 1.0
	hondo.height = 0.002
	hondo.radial_segments = 28
	var aguita := MeshInstance3D.new()
	aguita.mesh = hondo
	aguita.scale = Vector3(0.100, 1.0, 0.139)
	aguita.position = Vector3(4.02, 0.262, -7.395)
	var mag := StandardMaterial3D.new()
	mag.albedo_color = Color(0.075, 0.066, 0.038)
	mag.roughness = 0.05
	mag.metallic_specular = 0.7
	aguita.material_override = mag
	n.add_child(aguita)
	casa.cilindro(n, "cromo", Vector3(4.02 - 0.225, 0.70, -7.50 - 0.175), 0.009, 0.009, 0.04, Vector3(0, 0, PI / 2))
	casa.cilindro(n, "cromo", Vector3(4.02 - 0.243, 0.692, -7.50 - 0.140), 0.010, 0.007, 0.085, Vector3(PI / 2 + 0.18, 0, 0))
	# llaves y regadera
	for x: float in [-0.13, 0.13]:
		llaves_lavabo.append(_perilla(n, Vector3(2.95 + x, 0.985, -7.775), false))
		llaves_tina.append(_perilla(n, Vector3(4.96 + x, 0.98, -7.815), true))
	casa.cilindro(n, "cromo", Vector3(2.95, 0.990, -7.785), 0.018, 0.013, 0.08)
	casa.cilindro(n, "cromo", Vector3(2.95, 1.040, -7.733), 0.0115, 0.0125, 0.130, Vector3(PI / 2, 0, 0))
	_bolita(n, "cromo", Vector3(2.95, 1.034, -7.785), 0.0145)
	_bolita(n, "cromo", Vector3(2.95, 1.040, -7.668), 0.0125)
	casa.cilindro(n, "cromo", PICO + Vector3(0, 0.013, 0), 0.0100, 0.0120, 0.028)
	casa.cilindro(n, "negro", PICO, 0.0075, 0.0075, 0.002)
	# la regadera: el tubo sube por el muro, se asoma y la boquilla ve para abajo
	casa.cilindro(n, "cromo", Vector3(4.96, 1.50, -7.83), 0.011, 0.011, 1.02)
	_bolita(n, "cromo", Vector3(4.96, 2.01, -7.83), 0.0135)
	casa.cilindro(n, "cromo", Vector3(4.96, 2.005, -7.720), 0.0105, 0.0105, 0.225, Vector3(PI / 2 + 0.05, 0, 0))
	var va := atan2(RUMBO.z, -RUMBO.y)
	_bolita(n, "cromo", BOQUILLA - RUMBO * 0.090, 0.0150)
	casa.cilindro(n, "cromo", BOQUILLA - RUMBO * 0.070, 0.0160, 0.0120, 0.034, Vector3(-va, 0, 0))
	casa.cilindro(n, "cromo", BOQUILLA - RUMBO * 0.034, 0.0560, 0.0170, 0.046, Vector3(-va, 0, 0))
	casa.cilindro(n, "cromo", BOQUILLA - RUMBO * 0.006, 0.0580, 0.0580, 0.012, Vector3(-va, 0, 0))
	for i in 30:
		var ag := i * 2.399963
		var ra := sqrt((i + 0.5) / 30.0) * 0.049
		casa.cilindro(n, "negro", BOQUILLA + Vector3(cos(ag) * ra, 0, 0) + Vector3(0, RUMBO.z, -RUMBO.y) * sin(ag) * ra, 0.0022, 0.0022, 0.002, Vector3(-va, 0, 0))
	# cortina vieja, recogida de un lado
	casa.cilindro(n, "cromo", Vector3(4.56, 2.05, -6.80), 0.012, 0.012, 2.1, Vector3(PI / 2, 0, 0))
	var tela := StandardMaterial3D.new()
	tela.albedo_texture = load("res://arte/texturas/esmalte.png")
	tela.albedo_color = Color(0.36, 0.32, 0.23)
	tela.roughness = 0.6
	tela.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var m := 44
	for i in m + 1:
		var k := float(i) / m
		for j in 2:
			var baja := float(j)
			st.set_uv(Vector2(k * 1.2, baja * 1.4))
			st.add_vertex(Vector3(4.56 - 0.055 * baja + sin(k * 46.0) * (0.030 + 0.022 * baja) , 2.03 - 1.62 * baja + 0.02 * sin(k * 20.0) * baja, -5.80 - k * (0.72 + 0.10 * baja)))
	for i in m:
		for v: int in [0, 1, 2, 1, 3, 2]:
			st.add_index(i * 2 + v)
	st.generate_normals()
	var cor := MeshInstance3D.new()
	cor.mesh = st.commit()
	cor.material_override = tela
	cor.position.z = 5.80
	cortina = Node3D.new()
	cortina.position.z = -5.80  # se estira desde el muro
	n.add_child(cortina)
	cortina.add_child(cor)
	# botiquin con espejo
	espejo = casa._aparte("Espejo", ESPEJO, 0.0, func() -> void:
		for s: float in [-1.0, 1.0]:
			casa.caja("cromo", Vector3(s * 0.25, 0, 0), Vector3(0.03, 0.70, 0.05))
			casa.caja("cromo", Vector3(0, s * 0.335, 0), Vector3(0.53, 0.03, 0.05))
		casa.caja("negro", Vector3(0, 0, -0.01), Vector3(0.50, 0.66, 0.02)))
	espejo.reparent(n)
	var q := QuadMesh.new()
	q.size = Vector2(0.47, 0.64)
	var vid := MeshInstance3D.new()
	vid.mesh = q
	var mv := StandardMaterial3D.new()
	mv.albedo_texture = load("res://arte/texturas/espejo.png")
	mv.albedo_color = Color(2.2, 2.3, 2.3)
	mv.roughness = 0.12
	mv.metallic_specular = 0.9
	vid.material_override = mv
	vid.position.z = 0.006
	espejo.add_child(vid)
	# lampara muerta, toallero, tapete
	casa.caja("cromo", Vector3(2.95, 2.02, -7.83), Vector3(0.46, 0.07, 0.05))
	for x: float in [-0.15, 0.0, 0.15]:
		casa.cilindro(n, "sabana", Vector3(2.95 + x, 2.02, -7.76), 0.032, 0.040, 0.09, Vector3(PI / 2, 0, 0))
	casa.cilindro(n, "cromo", Vector3(3.3, 1.18, -5.80), 0.010, 0.010, 0.62, Vector3(0, 0, PI / 2))
	casa.caja("cobija", Vector3(3.22, 0.97, -5.80), Vector3(0.34, 0.44, 0.03))
	casa.caja("cobija", Vector3(4.05, 0.018, -6.62), Vector3(0.52, 0.016, 0.80), Transform3D(Basis(Vector3.UP, 0.05), Vector3(0.30, 0, 0.21)))
	# lo que a veces hay en la tina
	sangre = Node3D.new()
	n.add_child(sangre)
	var rojo := StandardMaterial3D.new()
	rojo.albedo_color = Color(0.115, 0.004, 0.004)
	rojo.roughness = 0.07
	rojo.metallic_specular = 0.8
	var p := PlaneMesh.new()
	p.size = Vector2(0.60, 1.44)
	var sup := MeshInstance3D.new()
	sup.mesh = p
	sup.material_override = rojo
	sup.position = Vector3(4.96, 0.475, -6.80)
	sangre.add_child(sup)
	for g: Array in [[-6.55, 0.42, 0.030], [-6.62, 0.25, 0.018], [-7.05, 0.50, 0.024], [-6.93, 0.16, 0.014]]:
		var b := BoxMesh.new()
		b.size = Vector3(0.006, g[1], g[2])
		var c := MeshInstance3D.new()
		c.mesh = b
		c.material_override = rojo
		c.position = Vector3(4.577, 0.53 - g[1] * 0.5, g[0])
		sangre.add_child(c)
		c = MeshInstance3D.new()
		b = BoxMesh.new()
		b.size = Vector3(0.10, 0.006, g[2])
		c.mesh = b
		c.material_override = rojo
		c.position = Vector3(4.62, 0.541, g[0])
		sangre.add_child(c)
	sangre.visible = false
	senal = MeshInstance3D.new()
	var qs := QuadMesh.new()
	qs.size = Vector2(0.21, 0.21)
	senal.mesh = qs
	var ms := StandardMaterial3D.new()
	ms.albedo_texture = load("res://arte/texturas/senal.png")
	ms.albedo_color = Color(0.72, 0.50, 0.34, 0.36)  # como rasgunado: se le ve lo claro a la madera
	ms.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ms.roughness = 0.9
	ms.render_priority = 2
	senal.material_override = ms
	senal.visible = false
	n.add_child(senal)
	_chorro(n)
	_vidrios(n)


## La regadera y la llave del lavabo. El agua sale de la boquilla y cae donde debe.
func _chorro(n: Node3D) -> void:
	chorro = Node3D.new()
	n.add_child(chorro)
	_agua_de(chorro, 210, {"boca": BOQUILLA, "rumbo": RUMBO, "ancho": 0.046, "abre": 0.42, "fuerza": 2.7, "suelo": 0.085, "grueso": 0.0021, "largo": 0.034})
	_salpica(chorro, 46, Vector3(4.96, 0.09, -7.13), Vector2(0.13, 0.20), 1.25, 0.011)
	_charco(chorro, Vector3(4.96, 0.092, -6.82), Vector2(0.54, 1.30), Vector3(0, 0, -0.31))
	chorro.visible = false
	chorrito = Node3D.new()
	n.add_child(chorrito)
	_agua_de(chorrito, 46, {"boca": PICO, "rumbo": Vector3(0, -0.985, 0.17).normalized(), "ancho": 0.0035, "abre": 0.03, "fuerza": 0.75, "suelo": 0.800, "grueso": 0.0034, "largo": 0.045})
	_salpica(chorrito, 20, Vector3(2.95, 0.806, -7.640), Vector2(0.018, 0.018), 0.62, 0.006)
	_charco(chorrito, Vector3(2.95, 0.800, -7.585), Vector2(0.235, 0.165), Vector3(0, 0, -0.055))
	chorrito.visible = false


func _agua_de(padre: Node3D, cuantas: int, v: Dictionary) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = cuantas
	for i in cuantas:
		var a := i * 2.399963  # los agujeritos, en espiral
		var r := sqrt(fposmod(i * 0.618034, 1.0))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(cos(a) * r, sin(a) * r, randf())))
	_agua(padre, mm, "chorro", v)


func _salpica(padre: Node3D, cuantas: int, donde: Vector3, regado: Vector2, brinca: float, tam: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tam
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = cuantas
	for i in cuantas:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(randf(), randf(), randf())))
	_agua(padre, mm, "salpica", {"donde": donde, "regado": regado, "brinca": brinca})


func _agua(padre: Node3D, mm: MultiMesh, cual: String, v: Dictionary) -> void:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/%s.gdshader" % cual)
	for k: String in v:
		m.set_shader_parameter(k, v[k])
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(2.5, 0, -8.0), Vector3(3.0, 2.2, 2.0))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mi)
	_aguas.append(m)


func _charco(padre: Node3D, pos: Vector3, medida: Vector2, pega: Vector3) -> void:
	var p := PlaneMesh.new()
	p.size = medida
	var mi := MeshInstance3D.new()
	mi.mesh = p
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/charco.gdshader")
	m.set_shader_parameter("pega", pega)
	m.set_shader_parameter("medida", medida)
	mi.material_override = m
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mi)


## Cuanto se ve el agua: a oscuras, casi nada.
func luz_agua(f: float) -> void:
	for m in _aguas:
		m.set_shader_parameter("luz", f)


func _bolita(n: Node3D, mat: String, pos: Vector3, r: float) -> void:
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2.0
	b.radial_segments = 14
	b.rings = 7
	var m := MeshInstance3D.new()
	m.mesh = b
	m.material_override = casa.mats[mat]
	m.position = pos
	n.add_child(m)


## Una llave de cruz. La perilla gira sobre su propio eje.
func _perilla(n: Node3D, pos: Vector3, acostada: bool) -> Node3D:
	var k := Node3D.new()
	k.position = pos
	if acostada:
		k.rotation.x = PI / 2
	n.add_child(k)
	var g := Node3D.new()
	k.add_child(g)
	casa.cilindro(k, "cromo", Vector3(0, -0.022, 0), 0.030, 0.020, 0.022)
	casa.cilindro(g, "cromo", Vector3(0, 0.006, 0), 0.013, 0.015, 0.040)
	for a: float in [0.0, PI / 2]:
		casa.cilindro(g, "cromo", Vector3(0, 0.020, 0), 0.0065, 0.0065, 0.074, Vector3(PI / 2, a, 0))
		for s: float in [-1.0, 1.0]:
			casa.cilindro(g, "cromo", Vector3(sin(a) * 0.037 * s, 0.020, cos(a) * 0.037 * s), 0.0095, 0.0095, 0.012, Vector3(PI / 2, a, 0))
	casa.cilindro(g, "sabana", Vector3(0, 0.0275, 0), 0.0085, 0.0085, 0.004)
	return g


## Le da vuelta a las dos llaves: abre o cierra.
func gira_llaves(cuales: Array[Node3D], abre: bool, s := 0.55) -> void:
	for i in cuales.size():
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(cuales[i], "rotation:y", (2.4 if abre else 0.0) * (1.0 if i == 0 else -1.0), s)


func _vidrios(n: Node3D) -> void:
	vidrios = Node3D.new()
	n.add_child(vidrios)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	seed(60)
	for i in 46:
		var a := randf() * TAU
		var r := randf_range(0.05, 0.75)
		var c := Vector3(2.95 + cos(a) * r, 0.018, -7.15 + sin(a) * r * 0.6)
		var t := randf_range(0.02, 0.10)
		var g := randf() * TAU
		var inc := Vector3(randf_range(-0.12, 0.12), 1, randf_range(-0.12, 0.12)).normalized()
		for k: float in [0.0, -2.3, -4.0]:
			st.set_normal(inc)
			st.set_uv(Vector2(randf(), randf()))
			st.add_vertex(c + Vector3(cos(g + k), 0.0, sin(g + k)) * t * randf_range(0.6, 1.0))
	randomize()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.34, 0.38, 0.39)
	m.roughness = 0.08
	m.metallic_specular = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	vidrios.add_child(mi)
	vidrios.visible = false


## El espejo se cae solo: pega en el lavabo y revienta en el piso.
func tirar_espejo() -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(espejo, "position:y", 1.22, 0.24)
	t.tween_property(espejo, "rotation:x", 0.35, 0.24)
	await t.finished
	t = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(espejo, "position", Vector3(2.99, 0.04, -7.10), 0.30)
	t.tween_property(espejo, "rotation", Vector3(-PI / 2, 0.3, 0), 0.30)
	await t.finished
	espejo.get_child(-1).visible = false  # se queda el marco vacio
	vidrios.visible = true


# ---------------------------------------------------------------- oficina

## El escritorio le da la espalda a la puerta: los cajones y el hueco quedan del otro lado.
const ESCRITORIO := Vector3(-4.20, 0, -12.10)

func _oficina(n: Node3D) -> void:
	var d := casa._aparte("Escritorio", ESCRITORIO, PI, func() -> void:
		casa.caja("madera", Vector3(0, 0.765, 0), Vector3(0.80, 0.045, 1.74))
		casa.caja("madera", Vector3(-0.36, 0.385, 0), Vector3(0.03, 0.735, 1.66))
		for s: float in [-1.0, 1.0]:
			for z: float in [0.31, 0.83]:
				casa.caja("madera", Vector3(0, 0.40, s * z), Vector3(0.72, 0.70, 0.03))
			casa.caja("madera", Vector3(-0.378, 0.40, s * 0.42), Vector3(0.012, 0.50, 0.62))
			casa.caja("madera", Vector3(0, 0.05, s * 0.57), Vector3(0.70, 0.06, 0.52))
			for y: float in [0.29, 0.52]:
				casa.caja("madera", Vector3(0.345, y, s * 0.57), Vector3(0.02, 0.02, 0.52))
		casa.caja("papelito", Vector3.ZERO, Vector3(0.22, 0.012, 0.30), Transform3D(Basis(Vector3.UP, 0.15), Vector3(0.10, 0.794, 0.05)))
		casa.caja("papelito", Vector3.ZERO, Vector3(0.22, 0.004, 0.30), Transform3D(Basis(Vector3.UP, -0.5), Vector3(0.16, 0.790, -0.38)))
		casa.caja("libro2", Vector3(-0.12, 1.12, 0.60), Vector3(0.15, 0.07, 0.30)))
	d.reparent(n)
	casa.cilindro(d, "laton", Vector3(-0.16, 0.80, 0.60), 0.085, 0.075, 0.03)
	casa.cilindro(d, "laton", Vector3(-0.16, 0.95, 0.60), 0.010, 0.010, 0.30)
	for s: float in [-1.0, 1.0]:
		casa.choque(ESCRITORIO + Vector3(0, 0.40, s * 0.57), Vector3(0.74, 0.80, 0.55))
	casa.choque(ESCRITORIO + Vector3(0.34, 0.40, 0), Vector3(0.10, 0.80, 0.70))
	# 6 cajones: 0,1,2 de un lado y 3,4,5 del otro, de arriba a abajo
	for i in 6:
		var y: float = [0.635, 0.405, 0.175][i % 3]
		var z := 0.57 if i < 3 else -0.57
		var g := casa._aparte("Cajon%d" % i, Vector3.ZERO, 0.0, func() -> void:
			casa.caja("madera", Vector3(0, 0, 0), Vector3(0.026, 0.205, 0.47))
			casa.caja("madera", Vector3(0.012, 0, 0), Vector3(0.012, 0.15, 0.40))
			for s: float in [-1.0, 1.0]:
				casa.caja("jaladera", Vector3(0.020, 0.012, s * 0.088), Vector3(0.006, 0.050, 0.044))
			casa.caja("jaladera", Vector3(0.058, 0.012, 0), Vector3(0.018, 0.022, 0.215))
			for s: float in [-1.0, 1.0]:
				casa.caja("jaladera", Vector3(0.038, 0.012, s * 0.088), Vector3(0.036, 0.018, 0.018))
			casa.caja("tabla", Vector3(-0.29, -0.085, 0), Vector3(0.56, 0.012, 0.43))
			for s: float in [-1.0, 1.0]:
				casa.caja("tabla", Vector3(-0.29, -0.02, s * 0.215), Vector3(0.56, 0.13, 0.012))
			casa.caja("tabla", Vector3(-0.565, -0.02, 0), Vector3(0.012, 0.13, 0.43))
			if i in [0, 1, 3, 4]:
				casa.caja("papelito", Vector3(0, 0, 0), Vector3(0.21, 0.004 + 0.006 * (i % 2), 0.28), Transform3D(Basis(Vector3.UP, 0.3 - i * 0.17), Vector3(-0.18, -0.072, 0.02)))
			if i == 2:
				casa.caja("negro", Vector3(-0.2, -0.05, 0.05), Vector3(0.10, 0.05, 0.14)))
		g.reparent(d, false)
		g.position = Vector3(0.36, y, z)
		cajones.append(g)
		cajon_abierto.append(false)
	# silla de oficina
	silla_oficina = casa._aparte("SillaOficina", Vector3(-5.42, 0, -13.05), 0.9, casa._silla)
	silla_oficina.reparent(n)
	var estorbo := StaticBody3D.new()
	var fs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.38, 0.8, 0.38)
	fs.shape = bs
	estorbo.add_child(fs)
	estorbo.position = Vector3(-5.42, 0.4, -13.05)
	add_child(estorbo)
	# librero
	var l := Vector3(-3.1, 0, -13.72)
	for x: float in [-0.75, 0.75]:
		casa.caja("madera", l + Vector3(x, 1.05, 0), Vector3(0.04, 2.1, 0.34))
	casa.caja("madera", l + Vector3(0, 1.05, -0.15), Vector3(1.5, 2.1, 0.03))
	seed(12)
	for i in 6:
		var y := 0.06 + i * 0.40
		casa.caja("madera", l + Vector3(0, y, 0), Vector3(1.5, 0.035, 0.34))
		if i == 5:
			break
		var x := -0.70
		while x < 0.62:
			var g := randf_range(0.025, 0.06)
			if randf() < 0.78:
				var h := randf_range(0.22, 0.32)
				casa.caja("libro%d" % randi_range(1, 3), l + Vector3(x + g * 0.5, y + 0.018 + h * 0.5, 0.02), Vector3(g - 0.004, h, 0.21))
			else:
				x += randf_range(0.03, 0.14)
			x += g
	randomize()
	casa.choque(l + Vector3(0, 1.0, 0), Vector3(1.55, 2.0, 0.40))
	# archivero
	var a := Vector3(-1.75, 0, -13.60)
	_archivero(n, a)
	casa.choque(a + Vector3(0, 0.66, 0), Vector3(0.48, 1.4, 0.60))
	# reloj parado a las 2:51
	var r := Vector3(-5.77, 2.05, -12.1)
	casa.cilindro(n, "madera", r, 0.21, 0.21, 0.04, Vector3(0, 0, PI / 2))
	_caratula(n, r + Vector3(0.0215, 0, 0), 0.188)
	# el cuarto lo mira desde +X: para alla, las manecillas giran en negativo
	for m: Array in [[TAU * 51.0 / 60.0, 0.118, 0.008, 0.026], [TAU * 2.85 / 12.0, 0.076, 0.014, 0.029]]:
		casa.caja("negro", Vector3(0, m[1] * 0.5 - 0.012, 0), Vector3(0.003, m[1] + 0.024, m[2]), Transform3D(Basis(Vector3.RIGHT, -m[0]), r + Vector3(m[3], 0, 0)))
	casa.cilindro(n, "laton", r + Vector3(0.031, 0, 0), 0.010, 0.010, 0.006, Vector3(0, 0, PI / 2))
	casa._lamina("retrato1", Vector3(-3.0, 1.75, -10.095), PI, Vector2(0.54, 0.72)).reparent(n)
	casa.caja("alfombra", Vector3(-3.6, 0.004, -11.9), Vector3(1.5, 0.010, 2.0))


## La misma cara del reloj de pie, recortada en redondo. Mira hacia +X.
func _caratula(n: Node3D, pos: Vector3, radio: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 40:
		for a: float in [-1.0, i * TAU / 40.0, (i + 1) * TAU / 40.0]:
			var q := Vector2.ZERO if a < 0.0 else Vector2(sin(a), cos(a))
			st.set_normal(Vector3.RIGHT)
			st.set_uv(Vector2(0.5 + q.x * 0.49, 0.5 - q.y * 0.49))
			st.add_vertex(Vector3(0, q.y, -q.x) * radio)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/texturas/caratula.png")
	m.albedo_color = Color(0.62, 0.60, 0.56)
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = pos
	n.add_child(mi)


## De abajo hacia arriba.
func _archivero(n: Node3D, a: Vector3) -> void:
	for s: float in [-1.0, 1.0]:
		casa.caja("fierro", a + Vector3(s * 0.221, 0.66, 0), Vector3(0.018, 1.32, 0.56))
	casa.caja("fierro", a + Vector3(0, 0.66, -0.271), Vector3(0.44, 1.32, 0.018))
	for i in 5:
		casa.caja("fierro", a + Vector3(0, 0.014 + i * 0.322, 0), Vector3(0.44, 0.026, 0.56))
	for i in 4:
		var g := casa._aparte("Archivo%d" % i, Vector3.ZERO, 0.0, func() -> void:
			casa.caja("fierro", Vector3.ZERO, Vector3(0.424, 0.288, 0.018))
			casa.caja("fierro", Vector3(0, 0, 0.010), Vector3(0.376, 0.240, 0.006))
			casa.caja("perilla", Vector3(0, 0.024, 0.040), Vector3(0.190, 0.026, 0.014))
			for s: float in [-1.0, 1.0]:
				casa.caja("perilla", Vector3(s * 0.082, 0.024, 0.025), Vector3(0.016, 0.022, 0.034))
				casa.caja("fierro", Vector3(s * 0.196, -0.045, -0.255), Vector3(0.008, 0.16, 0.49))
			casa.caja("perilla", Vector3(0, 0.088, 0.014), Vector3(0.092, 0.050, 0.003))
			casa.caja("papelito", Vector3(0, 0.088, 0.016), Vector3(0.078, 0.036, 0.002))
			casa.caja("fierro", Vector3(0, -0.122, -0.255), Vector3(0.39, 0.008, 0.49))
			casa.caja("fierro", Vector3(0, -0.045, -0.500), Vector3(0.39, 0.16, 0.008))
			if i == 1:
				for j in 3:
					casa.caja("papelito", Vector3.ZERO, Vector3(0.24, 0.015, 0.31), Transform3D(Basis(Vector3.UP, 0.10 - 0.13 * j), Vector3(0.01 * j, -0.113 + 0.016 * j, -0.31)))
			else:
				for j in [5, 3, 0, 7][i]:
					casa.caja("papelito", Vector3.ZERO, Vector3(0.33, 0.19, 0.004), Transform3D(Basis(Vector3.RIGHT, -0.16 - 0.03 * (j % 3)), Vector3(0.006 * (j % 2), -0.030 - 0.01 * (j % 3), -0.45 + j * 0.055))))
		g.reparent(n, false)
		g.position = a + Vector3(0, 0.175 + i * 0.322, 0.285)
		archivos.append(g)
		archivo_abierto.append(false)


## El cajon de la mesa del radio (0) y los de la cajonera, de arriba a abajo (1, 2 y 3).
func _gavetas() -> void:
	_gaveta(Vector3(-5.17, 0.607, -7.5), 0.0, Vector3(0.44, 0.110, 0.50), "position:x", 0.30)
	for y: float in [0.697, 0.450, 0.200]:
		_gaveta(Vector3(1.95, y, -11.83), -PI / 2, Vector3(0.42, 0.222, 0.84), "position:z", 0.30)
	# lo que quedo adentro
	_papel(gavetas[0].nodo, Vector3(-0.20, -0.036, 0.06), 0.25)
	_papel(gavetas[1].nodo, Vector3(-0.20, -0.084, -0.16), 0.5)
	_papel(gavetas[3].nodo, Vector3(-0.22, -0.084, 0.18), -0.3)


## tam: fondo, alto y ancho. El frente mira hacia +X antes de girar.
func _gaveta(pos: Vector3, giro: float, tam: Vector3, eje: String, sale: float) -> void:
	var g := casa._aparte("Gaveta%d" % gavetas.size(), pos, giro, func() -> void:
		var abajo := -tam.y * 0.5 + 0.018
		casa.caja("madera", Vector3.ZERO, Vector3(0.024, tam.y, tam.z))
		casa.caja("madera", Vector3(0.011, 0, 0), Vector3(0.012, tam.y - 0.05, tam.z - 0.06))
		for s: float in ([-0.26, 0.26] if tam.z > 0.6 else [0.0]):
			casa.caja("jaladera", Vector3(0.019, 0, s), Vector3(0.006, 0.042, 0.042))
			casa.caja("jaladera", Vector3(0.034, 0, s), Vector3(0.030, 0.016, 0.016))
			casa.caja("jaladera", Vector3(0.054, 0, s), Vector3(0.016, 0.032, 0.032))
		casa.caja("tabla", Vector3(-tam.x * 0.5, abajo, 0), Vector3(tam.x, 0.010, tam.z - 0.04))
		var alto := tam.y - 0.045
		for s: float in [-1.0, 1.0]:
			casa.caja("tabla", Vector3(-tam.x * 0.5, abajo + alto * 0.5, s * (tam.z * 0.5 - 0.022)), Vector3(tam.x, alto, 0.012))
		casa.caja("tabla", Vector3(-tam.x, abajo + alto * 0.5, 0), Vector3(0.012, alto, tam.z - 0.04)))
	var c := pos.x if eje == "position:x" else pos.z
	gavetas.append({nodo = g, eje = eje, cerrada = c, abierta = c + sale, si = false})


func _papel(g: Node3D, pos: Vector3, giro: float) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.21, 0.004, 0.28)
	m.mesh = b
	m.material_override = casa.mats["papelito"]
	m.position = pos
	m.rotation.y = giro
	g.add_child(m)


func mover_gaveta(i: int) -> void:
	var g := gavetas[i]
	g.si = not g.si
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(g.nodo, g.eje, g.abierta if g.si else g.cerrada, 0.55)


## Cada partida la lampara sale en otro cuarto: el 249, la oficina o el del armario. Nunca dos veces seguidas en el mismo.
func _sortea_linterna(menos := "") -> void:
	var l := ["249", "245", "250"]
	l.erase(_ultimo_cuarto)
	l.erase(menos)
	_ultimo_cuarto = l.pick_random()
	pon_linterna({"249": "radio", "245": ["archivero", "escritorio"].pick_random(), "250": "cajonera"}[_ultimo_cuarto])


## Apagada: nada dice en cual esta.
func pon_linterna(donde: String) -> void:
	if linterna == null:
		linterna = Node3D.new()
		linterna.scale = Vector3.ONE * 1.35
		casa.armar_linterna(linterna).emission_energy_multiplier = 0.0
	elif linterna.get_parent():
		linterna.get_parent().remove_child(linterna)
	var l: Array = {
		"archivero": [1, Vector3(0.0, -0.040, -0.36), PI / 2 + 0.35],
		"escritorio": [4, Vector3(-0.24, -0.035, 0.02), 0.35],
		"radio": [0, Vector3(-0.21, -0.001, 0.02), 0.30],
		"cajonera": [2, Vector3(-0.22, -0.053, 0.10), 0.45],
	}[donde]
	_linterna_en = [donde, l[0]]
	var en: Node3D = archivos[l[0]] if donde == "archivero" else (cajones[l[0]] if donde == "escritorio" else gavetas[l[0]].nodo)
	en.add_child(linterna)
	linterna.position = l[1]
	linterna.rotation = Vector3(0.02, l[2], 0)


## Cada partida la llave sale en otro lado, nunca en el cuarto donde estaba la lampara. El signo va en el mismo mueble.
func sortea_llave() -> void:
	var l := ["247", "245", "250"]
	l.erase(_ultimo_cuarto)
	pon_llave({"247": "taza", "245": ["archivero", "escritorio"].pick_random(), "250": "cajonera"}[l.pick_random()])


## cual: el cajon. Si no se dice, le toca uno al azar. Nada mas donde Luka alcanza a ver adentro.
func pon_llave(donde: String, cual := -1) -> void:
	llave_en = donde
	for n: Node3D in [llave, senal]:
		n.get_parent().remove_child(n)
	var tinta: StandardMaterial3D = senal.material_override
	tinta.albedo_color = Color(0.72, 0.50, 0.34, 0.23)
	match donde:
		"taza":
			# en el azulejo, arriba del deposito
			bano.add_child(llave)
			llave.position = Vector3(4.00, 0.744, -7.772)
			llave.rotation = Vector3(-0.35, PI / 2, 0)
			bano.add_child(senal)
			_raya(Vector3(4.02, 1.20, -7.847), Vector3(0, 0, 0.06), 1.0)
			tinta.albedo_color = Color(0.16, 0.08, 0.05, 0.27)
		"escritorio":
			var i: int = cual if cual >= 0 else [0, 1, 3, 5].pick_random()
			_llave_cajon = i
			cajon_abierto[i] = false
			cajones[i].position.x = 0.36
			_acuesta_llave(cajones[i], Vector3(-0.28, -0.058, -0.04))
			_raya(Vector3(0.0195, 0.0, 0.168), Vector3(0, PI / 2, 0.06), 0.62)
			tinta.albedo_color.a = 0.30
		"archivero":
			var i: int = cual if cual >= 0 else 1
			_llave_cajon = i
			archivo_abierto[i] = false
			archivos[i].position.z = -13.315
			_acuesta_llave(archivos[i], Vector3(-0.09, -0.062, -0.27))
			_raya(Vector3(0.0, -0.068, 0.0145), Vector3(0, 0, 0.06), 0.60)
		"cajonera":
			var i: int = cual if cual >= 0 else [2, 3].pick_random()
			_llave_cajon = i
			gavetas[i].si = false
			gavetas[i].nodo.set_indexed(gavetas[i].eje, gavetas[i].cerrada)
			_acuesta_llave(gavetas[i].nodo, Vector3(-0.27, -0.076, -0.10))
			_raya(Vector3(0.0185, 0.0, 0.0), Vector3(0, PI / 2, 0.06), 0.80)


func _acuesta_llave(en: Node3D, p: Vector3) -> void:
	en.add_child(llave)
	llave.position = p
	llave.rotation = Vector3(0, 0.7, PI / 2)
	en.add_child(senal)


func _raya(p: Vector3, giro: Vector3, tam: float) -> void:
	senal.position = p
	senal.rotation = giro
	senal.scale = Vector3.ONE * tam


## La del deposito la cuida manos.gd; las demas, con abrir su cajon.
func llave_a_la_vista() -> bool:
	match llave_en:
		"escritorio":
			return oficina.visible and cajon_abierto[_llave_cajon]
		"archivero":
			return oficina.visible and archivo_abierto[_llave_cajon]
		"cajonera":
			return gavetas[_llave_cajon].si
	return false


## De golpe, con la pantalla en negro: que no se note donde la guardaron.
func cierra_cajones() -> void:
	for i in cajones.size():
		cajon_abierto[i] = false
		cajones[i].position.x = 0.36
	for i in archivos.size():
		archivo_abierto[i] = false
		archivos[i].position.z = -13.315
	for g in gavetas:
		g.si = false
		g.nodo.set_indexed(g.eje, g.cerrada)


## Ya abrio el cajon donde esta.
func linterna_a_la_vista() -> bool:
	var i: int = _linterna_en[1]
	match _linterna_en[0]:
		"archivero":
			return oficina.visible and archivo_abierto[i]
		"escritorio":
			return oficina.visible and cajon_abierto[i]
	return gavetas[i].si


func mover_archivo(i: int) -> void:
	archivo_abierto[i] = not archivo_abierto[i]
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(archivos[i], "position:z", -13.60 + 0.285 + (0.40 if archivo_abierto[i] else 0.0), 0.65)


func hacer_llave(padre: Node3D) -> void:
	var o := TorusMesh.new()
	o.inner_radius = 0.012
	o.outer_radius = 0.021
	o.rings = 16
	o.ring_segments = 8
	var m := MeshInstance3D.new()
	m.mesh = o
	m.material_override = casa.mats["perilla"]
	m.position.z = 0.030
	m.rotation.z = PI / 2
	padre.add_child(m)
	casa.cilindro(padre, "perilla", Vector3(0, 0, -0.030), 0.0045, 0.0045, 0.085, Vector3(PI / 2, 0, 0))
	for z: float in [-0.066, -0.052]:
		var b := BoxMesh.new()
		b.size = Vector3(0.004, 0.022, 0.008)
		var d := MeshInstance3D.new()
		d.mesh = b
		d.material_override = casa.mats["perilla"]
		d.position = Vector3(0, -0.012, z)
		padre.add_child(d)


## La tapa del deposito: la acuesta sobre el asiento, o la regresa a su lugar. Tarda lo mismo que su sonido.
const ACOSTADA := Vector3(4.03, 0.481, -7.40)
var tapa_arriba := false
var asiento_arriba := false


## Donde queda acostada: sobre la tapa de la taza, sobre el asiento, o atravesada en la pura taza.
func _acostada() -> Vector3:
	return ACOSTADA - Vector3(0, 0.0 if not tapa_arriba else (0.037 if not asiento_arriba else 0.062), 0)


## Sube o baja una sola pieza de la taza. El golpecito suena al llegar.
func mueve_taza(cual: String) -> float:
	var n := tapa_taza if cual == "tapa_taza" else asiento
	var sube: bool
	if cual == "tapa_taza":
		tapa_arriba = not tapa_arriba
		sube = tapa_arriba
	else:
		asiento_arriba = not asiento_arriba
		sube = asiento_arriba
	var s := 0.62 if sube else 0.50
	var t := create_tween()
	# parada queda recargada en el deposito; al caer rebota tantito
	t.tween_property(n, "rotation:x", deg_to_rad(-90.0) if sube else 0.0, s).set_trans(Tween.TRANS_SINE if sube else Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT if sube else Tween.EASE_IN)
	if sube:
		t.tween_property(n, "rotation:x", deg_to_rad(-88.3), 0.06)
		t.tween_property(n, "rotation:x", deg_to_rad(-90.0), 0.08)
	else:
		t.tween_property(n, "rotation:x", deg_to_rad(-2.6), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "rotation:x", 0.0, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return s


func mueve_tapa(quitar: bool) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	var acuesta := _acostada()
	var alto := Vector3(0, 0.09 if not tapa_arriba else 0.20, 0)  # que pase por encima de la que esta parada
	t.tween_property(tapa_tanque, "position", (TAPA if quitar else acuesta) + alto, 0.34)
	t.tween_property(tapa_tanque, "position", (acuesta if quitar else TAPA) + alto, 0.40)
	t.parallel().tween_property(tapa_tanque, "rotation:y", 0.24 if quitar else 0.0, 0.40)
	t.tween_property(tapa_tanque, "position", acuesta if quitar else TAPA, 0.24).set_ease(Tween.EASE_IN)


func mover_cajon(i: int) -> void:
	cajon_abierto[i] = not cajon_abierto[i]
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(cajones[i], "position:x", 0.36 + (0.34 if cajon_abierto[i] else 0.0), 0.55)


# ---------------------------------------------------------------- cuarto de la mecedora

func _vacio(n: Node3D) -> void:
	var v := casa._aparte("VentanaSola", Vector3(-5.785, 1.62, -1.05), PI / 2, func() -> void:
		casa.caja("luna", Vector3.ZERO, Vector3(1.5, 1.7, 0.02))
		for s: float in [-1.0, 1.0]:
			casa.caja("madera", Vector3(s * 0.79, 0, 0.02), Vector3(0.12, 1.95, 0.08))
			casa.caja("madera", Vector3(0, s * 0.90, 0.02), Vector3(1.75, 0.12, 0.09))
		casa.caja("madera", Vector3(0, 0, 0.02), Vector3(0.05, 1.75, 0.05))
		casa.caja("madera", Vector3(0, 0.25, 0.02), Vector3(1.5, 0.05, 0.05)))
	v.reparent(n)
	ventana = v
	luz_ventana = _omni(n, Vector3(-4.7, 1.8, -1.10), Color(0.45, 0.62, 0.92), 0.55, 5.2)
	luz_ventana.light_cull_mask = 1
	_polvo(n)
	mecedora = casa._aparte("Mecedora", SILLA, 0.0, func() -> void:
		casa.caja("madera", Vector3(0, 0.44, 0), Vector3(0.52, 0.035, 0.48))
		for s: float in [-1.0, 1.0]:
			casa.caja("madera", Vector3(s * 0.235, 0.24, -0.20), Vector3(0.036, 0.42, 0.036))
			casa.caja("madera", Vector3(s * 0.235, 0.24, 0.20), Vector3(0.036, 0.42, 0.036))
			casa.caja("madera", Vector3(s * 0.245, 0.56, -0.20), Vector3(0.030, 0.24, 0.030))
			casa.caja("madera", Vector3(s * 0.255, 0.675, 0.01), Vector3(0.055, 0.026, 0.50))
			casa.caja("madera", Vector3.ZERO, Vector3(0.040, 0.86, 0.036), Transform3D(Basis(Vector3.RIGHT, 0.17), Vector3(s * 0.225, 0.85, 0.29)))
			for i in 9:
				var a := (i - 4) * 0.082
				casa.caja("madera", Vector3.ZERO, Vector3(0.036, 0.034, 0.098), Transform3D(Basis(Vector3.RIGHT, -a), Vector3(s * 0.235, 1.12 - 1.10 * cos(a), 1.10 * sin(a))))
		for i in 5:
			casa.caja("madera", Vector3.ZERO, Vector3(0.020, 0.72, 0.016), Transform3D(Basis(Vector3.RIGHT, 0.17), Vector3(-0.15 + i * 0.075, 0.82, 0.285)))
		casa.caja("madera", Vector3.ZERO, Vector3(0.50, 0.11, 0.030), Transform3D(Basis(Vector3.RIGHT, 0.17), Vector3(0, 1.24, 0.357))))
	mecedora.reparent(n)
	nota = Node3D.new()
	mecedora.add_child(nota)
	var q := QuadMesh.new()
	q.size = Vector2(0.21, 0.27)
	var h := MeshInstance3D.new()
	h.mesh = q
	var mh := StandardMaterial3D.new()
	mh.albedo_texture = load("res://arte/texturas/hoja.png")
	mh.roughness = 1.0
	h.material_override = mh
	h.rotation = Vector3(-PI / 2, 0.25, 0)
	h.position = Vector3(0.02, 0.462, -0.03)
	nota.add_child(h)
	casa.brillitos[nota] = []
	var b := StaticBody3D.new()
	_choque_silla = CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(0.50, 0.9, 0.55)
	_choque_silla.shape = f
	_choque_silla.disabled = true
	b.add_child(_choque_silla)
	b.position = SILLA + Vector3(0, 0.45, 0)
	add_child(b)
	mecedora.visible = false
	nota.visible = false
	# de perfil a la puerta, a contraluz de la ventana
	mecedora.rotation.y = 0.30


## Polvo en todo el cuarto, menos donde estuvo el reloj.
func _polvo(n: Node3D) -> void:
	_polvo_paredes(n)
	for d: Array in [["polvo", Vector2(4.64, 5.0), Vector3(-3.48, 0.004, -2.5), Vector3(-PI / 2, 0, 0)]]:
		var q := QuadMesh.new()
		q.size = d[1]
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://arte/texturas/%s.png" % d[0])
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 1.0
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = m
		mi.position = d[2]
		mi.rotation = d[3]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		_polvos.append(mi)
	reloj = Reloj.new()
	n.add_child(reloj)
	reloj.armar(casa)
	reloj.position = RELOJ
	reloj.rotation.y = PI / 2
	reloj.visible = false
	tictac = AudioStreamPlayer3D.new()
	tictac.stream = load("res://arte/sonidos/tictac.ogg")
	tictac.stream.loop = true
	tictac.unit_size = 2.0
	tictac.max_distance = 7.5
	tictac.volume_db = -3.0
	add_child(tictac)
	tictac.position = RELOJ + Vector3(0, 1.7, 0)
	var b := StaticBody3D.new()
	_choque_reloj = CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(0.40, 2.2, 0.60)
	_choque_reloj.shape = f
	_choque_reloj.disabled = true
	b.add_child(_choque_reloj)
	b.position = RELOJ + Vector3(0, 1.1, 0)
	add_child(b)


func _polvo_paredes(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# [normal, donde empieza, hacia donde corre, cuanto]. El tapiz, la madera de abajo y sus filos
	for p: Array in [
		[Vector3.RIGHT, Vector3(-5.80, 0, 0.0), Vector3.FORWARD, 5.0],
		[Vector3.LEFT, Vector3(-1.16, 0, -5.0), Vector3.BACK, 2.42],
		[Vector3.LEFT, Vector3(-1.16, 0, -1.42), Vector3.BACK, 1.42],
		[Vector3.BACK, Vector3(-5.80, 0, -4.92), Vector3.RIGHT, 4.64],
		[Vector3.FORWARD, Vector3(-1.16, 0, -0.08), Vector3.LEFT, 4.64],
	]:
		_cara(st, p[0], p[1] + p[0] * 0.004, p[2] * p[3], Vector3.UP * 3.0)
		_cara(st, p[0], p[1] + p[0] * 0.030, p[2] * p[3], Vector3.UP * 0.80)
		_cara(st, p[0], p[1] + p[0] * 0.038 + Vector3.UP * 0.80, p[2] * p[3], Vector3.UP * 0.06)
		_cara(st, Vector3.UP, p[1] + p[0] * 0.038 + Vector3.UP * 0.863, p[2] * p[3], -p[0] * 0.038)
	# arriba de la puerta
	_cara(st, Vector3.LEFT, Vector3(-1.164, 2.30, -2.58), Vector3.BACK * 1.16, Vector3.UP * 0.70)
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/polvo.gdshader")
	m.set_shader_parameter("nubes", load("res://arte/texturas/nubes.png"))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	_polvos.append(mi)


func _cara(st: SurfaceTool, normal: Vector3, o: Vector3, a: Vector3, b: Vector3) -> void:
	st.set_normal(normal)
	for v: Vector3 in ([o, o + b, o + a, o + a, o + b, o + a + b] if a.cross(b).dot(normal) > 0.0 else [o, o + a, o + b, o + b, o + a, o + a + b]):
		st.add_vertex(v)


## El mismo cuarto, la noche en que ella entro: sin polvo y con el reloj parado a las 2:51.
func aquella_noche(si: bool) -> void:
	vacio.visible = si
	reloj.visible = si
	reloj.poner(171.0)
	reloj.anda = not si
	luz_ventana.visible = not si
	for m in _polvos:
		m.visible = not si


## Regresa el reloj, a esta hora.
func hora(m: float) -> void:
	reloj.visible = true
	reloj.poner(m)
	_choque_reloj.set_deferred("disabled", false)
	if not tictac.playing:
		tictac.play()


func callar_reloj() -> void:
	tictac.stop()
	reloj.anda = false


## Cuando se voltea, en segundos de su sonido. Entre una y otra va de un lado al otro, que es cuando truena.
## Las da herramientas/freesound_sonidos.py
const VUELTAS := [0.0, 1.89, 3.61, 5.71, 7.28, 9.32, 10.94, 12.78, 14.03]
var suena_silla: AudioStreamPlayer3D


## Se mece sola, o se queda quieta.
func mecer(cuanto: float, tarda := 0.4) -> void:
	_t = 0.0
	mecedora.visible = true
	_choque_silla.set_deferred("disabled", false)
	create_tween().tween_property(self, "_vaiven", cuanto, tarda)


## La mueve de lugar. Sin decir donde, regresa al suyo.
func poner_silla(p := SILLA, gira := 0.30) -> void:
	silla_en = p
	_silla_gira = gira
	_choque_silla.get_parent().position = p + Vector3(0, 0.45, 0)


func quitar_silla() -> void:
	mecedora.visible = false
	_vaiven = 0.0
	_choque_silla.set_deferred("disabled", true)


func _process(dt: float) -> void:
	if not mecedora.visible:
		return
	_t += dt
	# va con su sonido: si se separan, manda el sonido
	if is_instance_valid(suena_silla) and suena_silla.playing and absf(suena_silla.get_playback_position() - fmod(_t, VUELTAS[-1])) > 0.15:
		_t = suena_silla.get_playback_position()
	var s := fmod(_t, VUELTAS[-1])
	var i := 0
	while i < VUELTAS.size() - 2 and s >= VUELTAS[i + 1]:
		i += 1
	var a := _vaiven * cos(PI * inverse_lerp(VUELTAS[i], VUELTAS[i + 1], s)) * (1.0 if i % 2 == 0 else -1.0)
	var base := Basis(Vector3.UP, _silla_gira)
	var giro := Basis(Vector3.RIGHT, a)
	var c := Vector3(0, 1.1, 0)
	mecedora.transform = Transform3D(base * giro, silla_en + base * (c + Vector3(0, 0, 1.1 * a) - giro * c))
