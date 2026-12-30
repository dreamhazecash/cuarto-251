# Mide como suena cada rechinido y saca como se tiene que mover la puerta: cuando truena fuerte, avanza mas.
# Escribe scripts/ritmo.gd. Uso: python3 herramientas/ritmo_puertas.py
import subprocess, numpy as np
F = 16000; Q = int(.025 * F); N = 24
TONO = {'rechina_poco1': .78, 'rechina_poco2': .70, 'rechina_poco3': .75}  # los cortitos van un poco mas lentos
def lee(n): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', 'arte/sonidos/%s.ogg' % n, '-ac', '1', '-ar', str(F), '-f', 'f32le', '-'], capture_output=True).stdout, 'f4')
S = 'class_name Ritmo\n## Como se mueve cada puerta para ir junto con su rechinido. Lo escribe herramientas/ritmo_puertas.py\n\n## sonido: [cuanto tarda en empezar, cuanto dura, tono, avance de 0 a 1]\nconst R := {\n'
for n in ('rechina_251', 'rechina_mucho', 'rechina_menos', 'rechina_poco1', 'rechina_poco2', 'rechina_poco3', 'puerta_casa'):
    x = lee(n); e = np.array([np.sqrt((x[i:i+Q]**2).mean()) for i in range(0, len(x) - Q, Q)]); e = e / np.percentile(e, 97)
    on = np.where(e > .09)[0]; a, b = on[0], on[-1] + 1; v = np.convolve(np.pad(np.minimum(e[a:b], 1), 2, 'edge'), np.ones(5) / 5, 'valid')
    if len(v) * .025 < .7: v = np.append(v, np.linspace(v.max() * .55, 0, 14))  # al final se va sola, ya sin ruido
    v = v + .12 * v.max(); m = 4; v[-m:] *= np.linspace(1, .3, m); c = np.append(0, np.cumsum(v)); c /= c[-1]
    p = np.interp(np.linspace(0, len(v), N + 1), np.arange(len(v) + 1), c); t = TONO.get(n, 1.0)
    S += '\t"%s": [%.2f, %.2f, %.2f, [%s]],\n' % (n, a * .025 / t, len(v) * .025 / t, t, ', '.join('%.3f' % q for q in p))
    print(n, 'empieza %.2f dura %.2f' % (a * .025 / t, len(v) * .025 / t))
S += '''}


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
'''
open('scripts/ritmo.gd', 'w').write(S)
