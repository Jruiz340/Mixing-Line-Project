import sys, glob, numpy as np, soundfile as sf, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
fs = sys.argv[2:]; out = sys.argv[1]
fig, ax = plt.subplots(len(fs), 2, figsize=(14, 1.6 * len(fs)), gridspec_kw={"width_ratios": [1, 2]})
for i, f in enumerate(fs):
    x, sr = sf.read(f)
    ax[i, 0].plot(np.arange(len(x)) / sr, x, lw=0.4, color="#c49a5a"); ax[i, 0].set_ylim(-1, 1); ax[i, 0].set_title(f.split("sonidos/")[-1], fontsize=7)
    ax[i, 1].specgram(x, NFFT=1024, Fs=sr, noverlap=768, cmap="magma", vmin=-120); ax[i, 1].set_ylim(0, 10000)
    for a in ax[i]: a.tick_params(labelsize=6)
plt.tight_layout(); plt.savefig(out, dpi=80)
