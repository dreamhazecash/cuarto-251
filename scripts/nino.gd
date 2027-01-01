class_name Nino
extends Node3D
## Uno de los doce. Sentado en una esquina del 246, abrazandose las rodillas.
## Apenas se alcanza a distinguir, un segundo. Ya que no esta, se le oye llorar.

const GRANDE := 1.18

var luna: OmniLight3D  # una pizca de luz en la pared de atras: sin eso no se distingue nada
var _cuerpo: Node3D


func armar(casa: Casa) -> void:
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.10, 0.095, 0.09)
	m.roughness = 1.0
	m.metallic_specular = 0.0
	casa.modelo(_cuerpo, "nino", m)
	_cuerpo.scale = Vector3.ONE * GRANDE
	luna = OmniLight3D.new()
	luna.light_color = Color(0.42, 0.55, 0.80)
	luna.light_energy = 0.62
	luna.omni_range = 2.0
	luna.omni_attenuation = 0.8
	luna.light_specular = 0.0
	add_child(luna)


## Contra la pared, medio de lado, para que se le note como se abraza.
func sienta(donde: Vector3, luka: Vector3) -> void:
	position = donde
	var a := atan2(luka.x - donde.x, luka.z - donde.z)
	var centro := atan2(-3.48 - donde.x, -2.46 - donde.z)
	_cuerpo.rotation.y = a + (0.95 if angle_difference(a, centro) > 0.0 else -0.95)
	luna.position = Vector3(sin(a), 0, cos(a)) * -0.16 + Vector3(0, 0.78, 0)
