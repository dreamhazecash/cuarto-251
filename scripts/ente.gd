class_name Ente
extends MeshInstance3D
## Algo cruza el fondo del pasillo, como si diera un solo paso. No se alcanza a saber que fue.

func _init() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(2.6, 2.4)
	mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/ente.gdshader")
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## De la oficina al cuarto del ropero, en un parpadeo.
func cruza(de: Vector3, a: Vector3, segundos: float) -> void:
	var t := 0.0
	while t < segundos:
		var k := t / segundos
		position = de.lerp(a, k) + Vector3(0, 1.14 + 0.09 * sin(PI * k), 0)
		await get_tree().process_frame
		while get_tree().paused:
			await get_tree().process_frame
		t += get_process_delta_time()
	queue_free()
