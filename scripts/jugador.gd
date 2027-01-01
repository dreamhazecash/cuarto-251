class_name Jugador
extends CharacterBody3D
## Luka: camina y voltea. De el no se ve nada.

const VEL := 1.75
const OJOS := 1.05  # un nino de 6 o 7 anos mide 1.17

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
var cerca := 0.0  # 1: a oscuras, nada mas ve lo que tiene cerca
var _paso := 0.0
var _t := 0.0
var _giro := Vector2.ZERO
var _vaiven := Vector2.ZERO
var en_mano := ""  # una sola cosa a la vez: antena u oso
var quieto := false     # puede voltear, pero no moverse
var susto := 0.0        # cuanto le tiembla la vista
var mareo := 0.0        # cuanto se le mueve todo, antes de desmayarse
var caida := 0.0        # 0 de pie, 1 tirado de lado en el piso
var _pasos: Array[AudioStreamPlayer] = []
var centro_escondite := 0.0
var abre_escondite := 0.35
var _encoge := 0.0
# intro: va atras de su mama
var guiado := false
var rumbo := 0.0
var destino := Vector3.ZERO
var paso_guiado := 1.15
var tiene_linterna := true
var _saca := 1.0
var suelo := ""          # "tierra" en el camino de la entrada
var _tierra: Array[AudioStreamPlayer] = []
var _cual := 0           # que paso sono: no se repite el mismo
var _negrura := 0.0     # escondido y sin lampara no se ilumina nada
var _libre := Vector2.ZERO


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
	luz.shadow_bias = 0.30
	luz.shadow_normal_bias = 1.0
	luz.light_specular = 0.35
	luz.light_cull_mask = 3
	camara.add_child(luz)
	luz.position = Vector3(0.10, -0.10, -0.05)
	relleno = OmniLight3D.new()
	relleno.light_color = Color(0.85, 0.80, 0.78)
	relleno.light_energy = 0.16
	relleno.omni_range = 4.0
	relleno.light_specular = 0.0
	camara.add_child(relleno)
	relleno.position = Vector3(0, 0.12, 0.05)
	for i in 6:
		var a := AudioStreamPlayer.new()
		a.stream = load("res://arte/sonidos/paso_luka%d.ogg" % (i + 1))
		a.volume_db = -25
		add_child(a)
		_pasos.append(a)
	for i in 6:
		var a := AudioStreamPlayer.new()
		a.stream = load("res://arte/sonidos/tierra%d.ogg" % (i + 1))
		a.volume_db = -17
		add_child(a)
		_tierra.append(a)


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


func lleva(cosa: String) -> void:
	en_mano = cosa
	controles.trae = cosa


func ve(punto: Vector3, margen := 0.80) -> bool:
	var d := (punto - camara.global_position).normalized()
	return d.dot(-camara.global_basis.z) > margen


func apunta(objeto: Vector3, distancia: float) -> bool:
	return camara.global_position.distance_to(objeto) < distancia and ve(objeto, 0.72)


func linterna(si: bool) -> void:
	linterna_on = si


func _physics_process(dt: float) -> void:
	var m := Vector2.ZERO
	if activo and not escondido and not quieto:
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
	# si hay algo enfrente, la luz baja para no deslumbrar
	var o := camara.global_position
	var rayo := PhysicsRayQueryParameters3D.create(o, o - camara.global_basis.z * 0.62, 0xFFFFFFFF, [get_rid()])
	var pega := get_world_3d().direct_space_state.intersect_ray(rayo)
	var meta := 0.0 if pega.is_empty() else 1.0 - clampf((o.distance_to(pega.position) - 0.2) / 0.42, 0.0, 1.0)
	_encoge = lerpf(_encoge, meta, minf(1, dt * 12))
	var antes := int(_paso)
	_paso += v * dt * 1.55
	if int(_paso) != antes and v > 0.4:
		if suelo == "tierra" and global_position.z > 2.0:
			var a := _tierra[randi() % 6]
			a.pitch_scale = randf_range(1.14, 1.26)  # pies mas chicos
			a.play()
		else:
			_cual = (_cual + randi_range(1, 5)) % 6
			_pasos[_cual].pitch_scale = randf_range(0.94, 1.06)
			_pasos[_cual].play()


func _process(dt: float) -> void:
	_t += dt
	if guiado:
		rotation.y = rumbo + _libre.x
		camara.rotation.x = _libre.y
	var sube := absf(sin(_paso * PI)) * 0.022
	var lado := cos(_paso * PI) * 0.012
	if not escondido:
		camara.position = Vector3(lado, OJOS + sube, 0).lerp(Vector3(0, 0.17, 0), caida)
	_vaiven = _vaiven.lerp(Vector2.ZERO, minf(1, dt * 7)).limit_length(0.06)
	var tiembla := Vector3(sin(_t * 31.0) + sin(_t * 47.3), sin(_t * 37.7) + sin(_t * 53.1), 0) * 0.0011 * maxf(0.0, miedo - 0.25)
	var resp := sin(_t * (1.6 + miedo * 2.5)) * 0.0035
	_saca = move_toward(_saca, 1.0 if tiene_linterna else 0.0, dt * 1.8)
	var s := susto * susto
	camara.h_offset = (sin(_t * 43.0) + sin(_t * 61.0)) * 0.0045 * s
	camara.v_offset = (sin(_t * 51.0) + sin(_t * 37.0)) * 0.0045 * s
	camara.rotation.z = (sin(_t * 33.0) + sin(_t * 47.0)) * 0.0050 * s
	camara.rotation.z += sin(_t * 1.5) * 0.07 * mareo + 1.30 * smoothstep(0.40, 1.0, caida)
	if caida > 0.0:
		camara.rotation.x = lerpf(camara.rotation.x, 0.10, minf(1, dt * 4))
	# la linterna se debilita con el miedo
	var f := (1.0 if linterna_on and tiene_linterna else 0.0) * parpadeo * (1.0 - 0.35 * miedo)
	f *= 0.96 + 0.04 * sin(_t * 23.0) * sin(_t * 7.3)
	luz.light_energy = 7.0 * f * (1.0 - 0.72 * _encoge)
	luz.visible = f > 0.01
	luz.rotation = Vector3(tiembla.y * 5.0 + resp * 1.5 + _vaiven.y * 0.8, tiembla.x * 5.0 + _vaiven.x * 0.9, 0)
	_negrura = move_toward(_negrura, 1.0 if escondido and tiene_linterna and parpadeo < 0.05 else 0.0, dt * 0.9)
	relleno.light_energy = lerpf(0.20 + 0.14 * f + 0.16 * (1.0 - _saca), 0.50, cerca) * (1.0 - 0.85 * _negrura)
	relleno.omni_range = lerpf(4.0, 3.0, cerca)
