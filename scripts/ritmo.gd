class_name Ritmo
## Como se mueve cada puerta para ir junto con su rechinido. Lo escribe herramientas/ritmo_puertas.py

## sonido: [cuanto tarda en empezar, cuanto dura, tono, avance de 0 a 1]
const R := {
	"rechina_251": [0.08, 2.25, 1.00, [0.000, 0.019, 0.045, 0.073, 0.119, 0.172, 0.224, 0.280, 0.340, 0.384, 0.433, 0.480, 0.531, 0.581, 0.630, 0.681, 0.725, 0.767, 0.811, 0.854, 0.895, 0.933, 0.966, 0.990, 1.000]],
	"rechina_mucho": [0.08, 2.53, 1.00, [0.000, 0.018, 0.039, 0.066, 0.107, 0.140, 0.205, 0.264, 0.311, 0.351, 0.399, 0.452, 0.504, 0.558, 0.602, 0.648, 0.695, 0.741, 0.787, 0.828, 0.868, 0.907, 0.944, 0.980, 1.000]],
	"rechina_menos": [0.00, 1.15, 1.00, [0.000, 0.017, 0.045, 0.090, 0.146, 0.199, 0.250, 0.301, 0.357, 0.416, 0.470, 0.514, 0.559, 0.606, 0.652, 0.698, 0.747, 0.795, 0.841, 0.883, 0.921, 0.953, 0.978, 0.994, 1.000]],
	"rechina_poco1": [0.00, 1.12, 0.78, [0.000, 0.024, 0.061, 0.116, 0.184, 0.259, 0.331, 0.403, 0.472, 0.539, 0.601, 0.654, 0.693, 0.723, 0.744, 0.779, 0.822, 0.860, 0.894, 0.923, 0.949, 0.970, 0.988, 0.996, 1.000]],
	"rechina_poco2": [0.00, 1.04, 0.70, [0.000, 0.047, 0.108, 0.183, 0.260, 0.333, 0.400, 0.463, 0.519, 0.570, 0.614, 0.647, 0.676, 0.715, 0.761, 0.802, 0.840, 0.874, 0.905, 0.932, 0.955, 0.975, 0.989, 0.997, 1.000]],
	"rechina_poco3": [0.00, 1.10, 0.75, [0.000, 0.027, 0.067, 0.123, 0.191, 0.264, 0.338, 0.410, 0.480, 0.543, 0.599, 0.648, 0.687, 0.721, 0.751, 0.794, 0.834, 0.869, 0.901, 0.929, 0.953, 0.973, 0.988, 0.997, 1.000]],
	"puerta_casa": [0.10, 3.70, 1.00, [0.000, 0.018, 0.038, 0.062, 0.104, 0.140, 0.204, 0.260, 0.311, 0.354, 0.406, 0.461, 0.516, 0.569, 0.616, 0.661, 0.708, 0.755, 0.800, 0.841, 0.882, 0.920, 0.957, 0.985, 1.000]],
}


static func avance(sonido: String, k: float) -> float:
	var c: Array = R[sonido][3]
	var x := clampf(k, 0.0, 1.0) * (c.size() - 1)
	var i := mini(int(x), c.size() - 2)
	return lerpf(c[i], c[i + 1], x - i)


## Mueve la puerta al paso del rechinido. Hay que llamarla justo cuando empieza a sonar.
static func mueve(hoja: Node3D, hasta: float, sonido: String) -> Tween:
	var de := hoja.rotation.y
	var t := hoja.create_tween()
	t.tween_interval(maxf(R[sonido][0], 0.01))
	t.tween_method(func(k: float) -> void: hoja.rotation.y = lerpf(de, hasta, avance(sonido, k)), 0.0, 1.0, R[sonido][1])
	return t
