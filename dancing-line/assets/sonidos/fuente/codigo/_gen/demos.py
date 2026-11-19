import os, glob, subprocess, numpy as np, soundfile as sf, json, sys
sys.path.insert(0, os.path.dirname(__file__))
import animales as AM
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SR = 44100
def L(p): x, _ = sf.read(f"{B}/{p}.wav"); return x
def sil(s): return np.zeros(int(SR * s))
def db(x, d): return x * 10 ** (d / 20)
def mp3(x, ruta):
    w = ruta[:-4] + ".tmp.wav"; sf.write(w, np.clip(x, -1, 1).astype(np.float32), SR)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-ac", "1", "-b:a", "128k", ruta], check=True); os.remove(w)
os.makedirs(f"{B}/demos/golems", exist_ok=True)
NOMBRES = sorted(os.listdir(f"{B}/golems"))
todo = []
for g in NOMBRES:
    v = lambda n: L(f"golems/{g}/voz/{n}"); s = lambda n: L(f"golems/{g}/sfx/{n}")
    pasos = []
    for i in [1, 2, 3, 1, 2, 3]: pasos += [s(f"paso_{i}"), sil(0.28)]
    amb = s("ambiente_bucle")[: SR * 3]; amb = amb * np.minimum(1, np.minimum(np.arange(len(amb)), np.arange(len(amb))[::-1]) / (SR * 0.5))
    partes = [s("ding"), sil(0.3), v("emote_saludo"), sil(0.25), v("hablar_1"), sil(0.35), v("hablar_2"), sil(0.6),
              *pasos, sil(0.4), v("emote_pregunta"), sil(0.4), v("emote_risa"), sil(0.4), v("emote_sorpresa"), sil(0.4),
              v("emote_negar"), sil(0.4), v("emote_enojo"), sil(0.4), v("emote_triste"), sil(0.4), v("emote_bostezo"), sil(0.5),
              s("estatua"), sil(0.4), s("despertar_estatua"), sil(0.5), amb]
    x = np.concatenate(partes); mp3(x, f"{B}/demos/golems/demo_{g}.mp3")
    todo += [v("emote_saludo"), sil(0.2), v("hablar_1"), sil(0.3), *pasos[:6], sil(0.2), v("emote_risa"), sil(1.0)]
mp3(np.concatenate(todo), f"{B}/demos/demo_golems_todos.mp3")
# animales
an = []
for k, a in AM.AN.items():
    p = a["pasos"]
    st = []
    for i in [1, 2, 3, 1]: st += [L(f"animales/_comun/pasos/{p}_{i}"), sil(0.22)]
    an += [L(f"animales/{k}/voz_1"), sil(0.25), L(f"animales/{k}/voz_2"), sil(0.25), L(f"animales/{k}/voz_3"), sil(0.25), L(f"animales/{k}/feliz"), sil(0.25), *st, sil(0.9)]
mp3(np.concatenate(an), f"{B}/demos/demo_animales_todos.mp3")
print("ok", len(NOMBRES))
