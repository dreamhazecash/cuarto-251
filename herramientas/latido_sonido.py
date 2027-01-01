"""El corazon de Luka. Los graves se sienten con audifonos; el golpe del pecho es para que
tambien se oiga en la bocina de un celular.  Uso: python3 herramientas/latido_sonido.py"""
import subprocess
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt

F = 44100
SALE = Path(__file__).resolve().parent.parent / "arte/sonidos/latido.ogg"
rng = np.random.default_rng(251)


def pasa(x, tipo, hz, orden=2):
    return sosfilt(butter(orden, hz, tipo, fs=F, output="sos"), x)


def golpe(dura, tono, cae, pecho):
    n = int(dura * F)
    q = np.arange(n) / F
    sube = 1 - np.exp(-q * 260)
    grave = np.sin(2 * np.pi * (tono * q - 34 * q * q)) * np.exp(-q * cae)
    # el pecho: un golpe sordo, como el puno contra un colchon
    ruido = pasa(rng.standard_normal(n), "bandpass", [110, 430])
    ruido /= np.abs(ruido).max()
    cuerpo = sum(a * np.sin(2 * np.pi * f * q + p) * np.exp(-q * d)
                 for f, a, d, p in ((97, .55, 24, .3), (143, .42, 31, 1.1), (211, .30, 40, 2.0), (318, .17, 52, .7)))
    return (grave + pecho * (cuerpo + .8 * ruido * np.exp(-q * 42))) * sube


y = np.zeros(int(.8 * F))
for t, g in ((.01, golpe(.34, 60, 17, .85)), (.245, .72 * golpe(.28, 68, 22, 1.0))):
    i = int(t * F)
    y[i:i + len(g)] += g
y = pasa(np.tanh(y * 1.5), "lowpass", 900)
y *= np.interp(np.arange(len(y)) / F, [0, .7, .8], [1, 1, 0])
y *= .92 / np.abs(y).max()
subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "f32le", "-ar", str(F), "-ac", "1", "-i", "-", "-map_metadata", "-1",
                "-c:a", "libvorbis", "-q:a", "5", str(SALE)], input=y.astype(np.float32).tobytes(), check=True)
