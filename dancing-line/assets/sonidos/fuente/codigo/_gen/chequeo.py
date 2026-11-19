import sys, glob, numpy as np, soundfile as sf, json
root = sys.argv[1]; malos = []; n = 0; durs = 0
for f in sorted(glob.glob(f"{root}/**/*.wav", recursive=True)):
    x, sr = sf.read(f); n += 1; durs += len(x) / sr
    pk = np.abs(x).max(); ini = abs(x[0]); fin = abs(x[-1])
    d = np.abs(np.diff(x)); salto = d.max() / (np.percentile(d, 99.9) + 1e-9)
    loop = "bucle" in f
    p = []
    if pk > 0.92: p.append(f"pico {pk:.2f}")
    if pk < 0.1: p.append(f"bajo {pk:.2f}")
    if not loop and (ini > 0.02 or fin > 0.02): p.append(f"borde {ini:.3f}/{fin:.3f}")
    if loop and abs(x[0] - x[-1]) > 0.05: p.append("bucle salta")
    if salto > 6: p.append(f"click? {salto:.1f}")
    if loop:
        w = int(sr * 0.25); rms = np.sqrt(np.convolve(x ** 2, np.ones(w) / w, "valid"))
        if (rms < rms.max() * 0.01).mean() > 0.05: p.append("bucle con silencio")
    if np.isnan(x).any(): p.append("NaN")
    if p: malos.append((f.split(root)[-1], p))
print(n, "archivos", round(durs, 1), "s;", len(malos), "con avisos")
for m in malos[:60]: print(m)
