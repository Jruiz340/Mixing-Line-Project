# Pega ids de Roblox en los configs: python3 rellenar_ids.py ids.csv
# ids.csv: una línea por archivo "ruta,id"  (ruta como la clave de IDS, p. ej. primavera/voz/silaba_01 ; id numérico o rbxassetid://…)
import sys, re, os, csv
R = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "roblox")
ids = {}
for fila in csv.reader(open(sys.argv[1], encoding="utf-8")):
    if len(fila) < 2: continue
    k = fila[0].strip().removesuffix(".ogg"); v = fila[1].strip()
    if v.isdigit(): v = "rbxassetid://" + v
    ids[k] = v
for cfg in ("GolemSonidosConfig.lua", "AnimalSonidosConfig.lua"):
    p = os.path.join(R, cfg); s = open(p, encoding="utf-8").read(); n = 0
    def rep(m):
        global n
        k = m.group(1)
        if k in ids: n += 1; return f'["{k}"] = "{ids[k]}",'
        return m.group(0)
    s = re.sub(r'\["([^"]+)"\] = "[^"]*",', rep, s)
    open(p, "w", encoding="utf-8").write(s); print(cfg, n, "ids")
