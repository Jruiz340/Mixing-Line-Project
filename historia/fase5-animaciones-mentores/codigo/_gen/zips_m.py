# Arma las zips de entrega (cada una < 18 MB) y las verifica con testzip().  cd personajes-mentores && python3 _gen/zips_m.py
import os, zipfile, glob, shutil
from PIL import Image
os.makedirs("entrega", exist_ok=True)
LIM = 18*1024*1024
def zip_(nombre, arch):
    p = f"entrega/{nombre}"
    if os.path.exists(p): os.remove(p)
    with zipfile.ZipFile(p, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for f, a in arch: z.write(f, a)
    with zipfile.ZipFile(p) as z: bad = z.testzip(); n = len(z.namelist())
    sz = os.path.getsize(p); assert bad is None and sz < LIM, (nombre, bad, sz)
    print(f"{nombre}: {sz/1024/1024:.2f} MB, {n} archivos, testzip OK"); return sz
def walk(d, pref, excl=()):
    out = []
    for r, _, fs in os.walk(d):
        if "__pycache__" in r: continue
        for f in fs:
            if f.endswith(".pyc") or f in excl: continue
            fp = os.path.join(r, f); out.append((fp, os.path.join(pref, os.path.relpath(fp, d))))
    return out
# 1) código: Lua, clips, parche, test, generadores y modelos JSON
code = walk("roblox", "roblox") + walk("_gen", "_gen") + walk("modelo", "modelo") + [("PARCHE_ConstruirAnimal.diff", "PARCHE_ConstruirAnimal.diff"), ("test_mentores.luau", "test_mentores.luau"), ("_tmp/NOTAS.md", "NOTAS.md")]
if os.path.exists("LISTO.txt"): code.append(("LISTO.txt", "LISTO.txt"))
code += [("../personajes-sombra/roblox/Sombra.lua", "fase2_actualizado/Sombra.lua")]   # solo cambia `alto` de los Mudos
zip_("mentores-codigo.zip", code)
# 2) previews para teléfono
zip_("mentores-previews.zip", [(f, os.path.basename(f)) for f in sorted(glob.glob("previews/*.jpg"))])
# 3) renders HD (JPG) : héroes 1400x1600 y vistas
os.makedirs("_tmp/hd", exist_ok=True); hd = []
for f in sorted(glob.glob("render/*_heroe.png") + glob.glob("render/tmp/*.png")):
    o = "_tmp/hd/" + os.path.basename(f).replace(".png", ".jpg"); Image.open(f).convert("RGB").save(o, quality=90); hd.append((o, os.path.basename(o)))
zip_("mentores-render-hd.zip", hd)
# 4) poses de QA
qa = []
for f in sorted(glob.glob("render/qa/*.png")):
    o = "_tmp/hd/qa_" + os.path.basename(f).replace(".png", ".jpg"); Image.open(f).convert("RGB").save(o, quality=85); qa.append((o, os.path.basename(o)[3:]))
zip_("mentores-qa-poses.zip", qa)
