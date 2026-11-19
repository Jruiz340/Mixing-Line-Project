import os, numpy as np, soundfile as sf, matplotlib, sys
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap
sys.path.insert(0, os.path.dirname(__file__)); import animales as AM
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
cm = LinearSegmentedColormap.from_list("suave", ["#1f2226", "#3b4a55", "#6f8a8f", "#c9b48a", "#efe6d2"])
def hoja(items, cols, titulo, ruta, fmax=8000):
    rows = int(np.ceil(len(items) / cols))
    fig, ax = plt.subplots(rows, cols, figsize=(cols * 2.6, rows * 1.75), facecolor="#16181b")
    for a in ax.flat: a.axis("off")
    for a, (nombre, f) in zip(ax.flat, items):
        x, sr = sf.read(f)
        a.specgram(x, NFFT=512, Fs=sr, noverlap=384, cmap=cm, vmin=-110, vmax=-20)
        a.set_ylim(0, fmax); a.set_title(nombre, color="#d8d2c4", fontsize=8)
    fig.suptitle(titulo, color="#efe6d2", fontsize=13)
    plt.tight_layout(rect=(0, 0, 1, 0.97)); plt.savefig(ruta, dpi=90, facecolor=fig.get_facecolor()); plt.close()
G = sorted(os.listdir(f"{B}/golems"))
hoja([(g, f"{B}/golems/{g}/voz/hablar_1.wav") for g in G], 5, "Golems · espectrograma de 'hablar_1' (0–8 kHz): cada material deja su huella", f"{B}/demos/hoja_golems_voces.jpg")
hoja([(k, f"{B}/animales/{k}/voz_1.wav") for k in AM.AN], 8, "Animales · espectrograma de 'voz_1' (0–10 kHz)", f"{B}/demos/hoja_animales_voces.jpg", 10000)
