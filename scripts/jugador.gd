class_name Jugador
extends CharacterBody3D
## Luka: camina, voltea, y se le ven solo las manos.

const VEL := 1.75
const OJOS := 1.08

var controles: Controles
var casa: Casa
var activo := false
var escondido := false
var linterna_on := true
var parpadeo := 1.0
var miedo := 0.15

var camara: Camera3D
var luz: SpotLight3D
var relleno: OmniLight3D
var mano_der: Node3D
var mano_izq: Node3D
var _lente: StandardMaterial3D
var _paso := 0.0
var _t := 0.0
var _giro := Vector2.ZERO
var _vaiven := Vector2.ZERO
var _izq_y := -0.35
var en_mano := ""  # una sola cosa a la vez: antena, llave u oso
var _cosas := {}
var alcanza_a := Vector3(0, -0.1, -0.5)
var estira := 0.0
var alcanza := 0.0  # la mano vacia que toca algo
var _toca: Node3D
var _pasos: Array[AudioStreamPlayer] = []
var centro_escondite := 0.0
var abre_escondite := 0.35
var _encoge := 0.0
# intro: su mama lo lleva de la mano
var guiado := false
var rumbo := 0.0
var destino := Vector3.ZERO
var paso_guiado := 1.15
var tiene_linterna := true
var _saca := 1.0
var manos_juntas: Node3D
var _cerrada: MeshInstance3D
var _abierta: MeshInstance3D
var _libre := Vector2.ZERO
var _suelta := 0.0


func _ready() -> void:
	var f := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.21
	c.height = 1.15
	f.shape = c
	f.position.y = 0.6
	add_child(f)
	camara = Camera3D.new()
	camara.position.y = OJOS
	camara.fov = 68
	camara.near = 0.03
	camara.far = 30
	add_child(camara)
	luz = SpotLight3D.new()
	luz.light_color = Color(1.0, 0.86, 0.64)
	luz.spot_range = 12.0
	luz.spot_angle = 40.0
	luz.spot_angle_attenuation = 0.42
	luz.spot_attenuation = 0.9
	luz.shadow_enabled = true
	luz.shadow_bias = 0.08
	luz.shadow_normal_bias = 2.6
	luz.light_specular = 0.35
	luz.light_cull_mask = 1
	camara.add_child(luz)
	luz.position = Vector3(0.10, -0.10, -0.05)  # atras de la mano, para que no se meta en las paredes
	relleno = OmniLight3D.new()
	relleno.light_color = Color(0.85, 0.80, 0.78)
	relleno.light_energy = 0.16
	relleno.omni_range = 4.0
	relleno.light_specular = 0.0
	camara.add_child(relleno)
	relleno.position = Vector3(0, 0.12, 0.05)
	for i in 3:
		var a := AudioStreamPlayer.new()
		a.stream = load("res://arte/sonidos/paso_luka%d.ogg" % (i + 1))
		a.volume_db = -15
		add_child(a)
		_pasos.append(a)
	_manos()


func _manos() -> void:
	var piel := StandardMaterial3D.new()
	piel.albedo_color = Color(0.72, 0.49, 0.37)
	piel.vertex_color_use_as_albedo = true
	piel.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	piel.roughness = 0.60
	var pijama := StandardMaterial3D.new()
	pijama.albedo_color = Color(0.25, 0.34, 0.46)
	pijama.albedo_texture = load("res://arte/texturas/cobija.png")
	pijama.albedo_color = Color(1.5, 1.6, 1.9)
	pijama.roughness = 1.0
	mano_der = Node3D.new()
	camara.add_child(mano_der)
	casa.modelo(mano_der, "mano_der", piel)
	casa.modelo(mano_der, "manga_der", pijama)
	_lente = casa.armar_linterna(mano_der)
	mano_izq = Node3D.new()
	camara.add_child(mano_izq)
	casa.modelo(mano_izq, "mano_izq", piel)
	casa.modelo(mano_izq, "manga_izq", pijama)
	for k: String in ["antena", "llave", "oso"]:
		var n := Node3D.new()
		mano_izq.add_child(n)
		n.visible = false
		_cosas[k] = n
	casa.varilla(_cosas["antena"])
	casa.cuartos.hacer_llave(_cosas["llave"])
	_cosas["llave"].position = Vector3(0, 0, -0.045)
	casa.modelo(_cosas["oso"], "oso", casa.mats["oso"])
	_cosas["oso"].position = Vector3(0.0, -0.045, 0.060)
	_cosas["oso"].scale = Vector3.ONE * 0.62
	_cosas["oso"].rotation = Vector3(-1.45, 0.0, 0.25)
	for c: Node3D in _cosas.values():
		for h in c.get_children():
			h.layers = 2
			h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_toca = Node3D.new()
	camara.add_child(_toca)
	casa.modelo(_toca, "mano_izq_alcanza", piel)
	casa.modelo(_toca, "manga_alcanza", pijama)
	_toca.visible = false
	manos_juntas = Node3D.new()
	camara.add_child(manos_juntas)
	_cerrada = casa.modelo(manos_juntas, "mano_izq_toma", piel)
	_abierta = casa.modelo(manos_juntas, "mano_izq_suelta", piel)
	_abierta.visible = false
	casa.modelo(manos_juntas, "manga_toma", pijama)
	manos_juntas.visible = false
	for n in mano_der.get_children() + mano_izq.get_children() + manos_juntas.get_children() + _toca.get_children():
		if n is not GeometryInstance3D:
			continue
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.layers = 2  # la linterna no alumbra las manos


func mirar(d: Vector2) -> void:
	if guiado:
		_libre = (_libre - d * 0.0026).clamp(Vector2(-0.5, -0.3), Vector2(0.5, 0.35))
		return
	if not activo:
		return
	var s := 0.0036
	_vaiven += d * 0.0006
	if escondido:
		rotation.y = clampf(rotation.y - d.x * s * 0.4, centro_escondite - abre_escondite, centro_escondite + abre_escondite)
		camara.rotation.x = clampf(camara.rotation.x - d.y * s * 0.4, -0.25, 0.3)
		return
	rotation.y -= d.x * s
	camara.rotation.x = clampf(camara.rotation.x - d.y * s, -1.15, 1.0)


## Su mama lo suelta: la mano de el se queda un momento en el aire.
func bajar_mano() -> void:
	await get_tree().create_timer(0.22, false).timeout
	_cerrada.visible = false
	_abierta.visible = true
	await get_tree().create_timer(2.6, false).timeout
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_suelta", 1.0, 1.8)


func lleva(cosa: String) -> void:
	en_mano = cosa
	for k: String in _cosas:
		_cosas[k].visible = k == cosa


## Estira la mano hacia lo que se toco.
func alcanzar(punto: Vector3) -> void:
	var a := camara.to_local(punto)
	alcanza_a = a.normalized() * clampf(a.length() - 0.13, 0.30, 0.60) + Vector3(-0.01, -0.06, 0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "alcanza", 1.0, 0.22)
	t.tween_property(self, "alcanza", 0.0, 0.34)
	await get_tree().create_timer(0.22, false).timeout


func ve(punto: Vector3, margen := 0.80) -> bool:
	var d := (punto - camara.global_position).normalized()
	return d.dot(-camara.global_basis.z) > margen


func apunta(objeto: Vector3, distancia: float) -> bool:
	return camara.global_position.distance_to(objeto) < distancia and ve(objeto, 0.72)


func linterna(si: bool) -> void:
	linterna_on = si


func _physics_process(dt: float) -> void:
	var m := Vector2.ZERO
	if activo and not escondido:
		m = controles.mover()
	var dir := (global_basis * Vector3(m.x, 0, m.y)) * VEL
	velocity.x = move_toward(velocity.x, dir.x, dt * 9)
	velocity.z = move_toward(velocity.z, dir.z, dt * 9)
	velocity.y = -1.0
	if guiado:
		var antes_p := position
		position = position.move_toward(destino, paso_guiado * dt)
		velocity = (position - antes_p) / maxf(dt, 0.0001)
	elif not escondido:
		move_and_slide()
	var v := Vector2(velocity.x, velocity.z).length() if not escondido else 0.0
	# si hay algo enfrente, Luka encoge los brazos
	var o := camara.global_position
	var rayo := PhysicsRayQueryParameters3D.create(o, o - camara.global_basis.z * 0.62, 0xFFFFFFFF, [get_rid()])
	var pega := get_world_3d().direct_space_state.intersect_ray(rayo)
	var meta := 0.0 if pega.is_empty() else 1.0 - clampf((o.distance_to(pega.position) - 0.2) / 0.42, 0.0, 1.0)
	_encoge = lerpf(_encoge, meta, minf(1, dt * 12))
	var antes := int(_paso)
	_paso += v * dt * 1.55
	if int(_paso) != antes and v > 0.4:
		_pasos[randi() % 3].play()


func _process(dt: float) -> void:
	_t += dt
	if guiado:
		rotation.y = rumbo + _libre.x
		camara.rotation.x = _libre.y
	var sube := absf(sin(_paso * PI)) * 0.022
	var lado := cos(_paso * PI) * 0.012
	if not escondido:
		camara.position = Vector3(lado, OJOS + sube, 0)
	_vaiven = _vaiven.lerp(Vector2.ZERO, minf(1, dt * 7)).limit_length(0.06)
	var tiembla := Vector3(sin(_t * 31.0) + sin(_t * 47.3), sin(_t * 37.7) + sin(_t * 53.1), 0) * 0.0011 * maxf(0.0, miedo - 0.25)
	var resp := sin(_t * (1.6 + miedo * 2.5)) * 0.0035
	mano_der.position = Vector3(0.150 - _vaiven.x + lado * 0.6, -0.150 + _vaiven.y + resp + sube * 0.5 - _encoge * 0.05, -0.30 + _encoge * 0.16) + tiembla
	mano_der.rotation = Vector3(0.10 + tiembla.y * 6.0, 0.10 + _vaiven.x * 2.0 + tiembla.x * 6.0, 0.10)
	var meta := (-0.140 if en_mano != "" and alcanza < 0.05 else -0.42)
	_izq_y = lerpf(_izq_y, meta, minf(1, dt * 6))
	mano_izq.position = Vector3(-0.155 - _vaiven.x - lado * 0.6 + estira * 0.08, _izq_y + _vaiven.y - resp + sube * 0.5 + estira * 0.05 - _encoge * 0.04, -0.31 - estira * 0.16 + _encoge * 0.14 * (1.0 - estira)) + tiembla
	mano_izq.rotation = Vector3(0.75 + tiembla.y * 5.0, -0.28, -0.12)
	mano_izq.visible = _izq_y > -0.40
	_toca.visible = alcanza > 0.01
	_toca.position = Vector3(-0.16, -0.46, -0.32).lerp(alcanza_a, alcanza) + tiembla
	_toca.rotation = Vector3(0.22, -0.20, -0.18)
	_saca = move_toward(_saca, 1.0 if tiene_linterna else 0.0, dt * 1.8)
	mano_der.visible = not escondido and _saca > 0.01
	mano_der.position.y -= 0.30 * (1.0 - smoothstep(0.0, 1.0, _saca))
	if manos_juntas.visible:
		var jala := sin(_paso * PI) * 0.010
		manos_juntas.position = Vector3(-0.130 - _vaiven.x - lado, -0.125 + _vaiven.y + sube * 0.6 + resp - _suelta * 0.35, -0.36 + jala) + tiembla
		manos_juntas.rotation = Vector3(0.72, 0.22, 0.10)
		if _suelta > 0.98:
			manos_juntas.visible = false
	# la linterna se debilita con el miedo
	var f := (1.0 if linterna_on and tiene_linterna else 0.0) * parpadeo * (1.0 - 0.35 * miedo)
	f *= 0.96 + 0.04 * sin(_t * 23.0) * sin(_t * 7.3)
	luz.light_energy = 7.0 * f * (1.0 - 0.72 * _encoge)
	luz.visible = f > 0.01
	luz.rotation = Vector3(tiembla.y * 5.0 + resp * 1.5 + _vaiven.y * 0.8, tiembla.x * 5.0 + _vaiven.x * 0.9, 0)
	_lente.emission_energy_multiplier = 2.2 * f
	relleno.light_energy = 0.20 + 0.14 * f + 0.16 * (1.0 - _saca)
