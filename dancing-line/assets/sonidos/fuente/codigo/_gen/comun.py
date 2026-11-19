import numpy as np, subprocess, os, pyloudnorm as pyln
import soundfile as sf
from dsp import SR, recortar_silencio, fundidos
MED = pyln.Meter(SR)
def lufs(x):
    y = x
    while len(y) < SR * 0.6: y = np.concatenate([y, np.zeros(int(SR * 0.05)), x])
    try: return MED.integrated_loudness(y)
    except Exception: return -70
def limitar(x, techo_db=-1.0):
    techo = 10 ** (techo_db / 20)
    p = np.abs(x).max()
    if p <= techo: return x
    # limitador suave: compresión del exceso y luego techo
    k = techo * 0.85
    y = np.where(np.abs(x) > k, np.sign(x) * (k + (techo - k) * np.tanh((np.abs(x) - k) / (techo - k))), x)
    return y * (techo / max(techo, np.abs(y).max()))
def normalizar(x, objetivo=-16.0, techo=-1.0, bucle=False):
    x = np.asarray(x, float)
    if not bucle:
        x = recortar_silencio(x); x = fundidos(x)
    x = x - x.mean()
    L = lufs(x)
    if L > -70: x = x * 10 ** ((objetivo - L) / 20)
    x = limitar(x, techo)
    if not bucle: x = fundidos(x, 0.002, 0.008)
    return x
REG = []  # (ruta, dur, lufs, pico)
def guardar(x, ruta, objetivo=-16.0, bucle=False):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    x = normalizar(x, objetivo, bucle=bucle)
    wav = ruta + ".wav"
    sf.write(wav, x.astype(np.float32), SR, subtype="PCM_16")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-ac", "1", "-c:a", "libvorbis", "-q:a", "5", ruta + ".ogg"], check=True)
    REG.append((ruta + ".ogg", len(x) / SR, lufs(x), 20 * np.log10(np.abs(x).max() + 1e-9)))
    return x
