# Zips de entrega: cada uno < 18 MB, verificado (testzip + tamaño + contenido).
import os, sys, zipfile
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(R)
LIM = 18*1024*1024
def lista(dirs, sueltos):
    out = []
    for d in dirs:
        for r, ds, fs in os.walk(d):
            ds[:] = [x for x in ds if x != "__pycache__"]
            for f in fs: out.append(os.path.join(r, f))
    return out + sueltos
JUEGOS = {
    "entrega/escenas-b.zip": lista(["roblox", "modelo", "modelo_poses", "_gen", "test_refs"], ["IMPLEMENTACION.md", "LISTO.txt", "test_escenas.luau"]),
    "entrega/escenas-b-storyboards.zip": lista(["previews"], ["LISTO.txt"]),
}
os.makedirs("entrega", exist_ok=True)
for z, fs in JUEGOS.items():
    if os.path.exists(z): os.remove(z)
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as Z:
        for f in sorted(fs): Z.write(f, f"escenas-b/{f}")
    n = os.path.getsize(z)
    with zipfile.ZipFile(z) as Z: assert Z.testzip() is None, z; nn = len(Z.namelist())
    assert n < LIM, f"{z} {n} >= 18 MB"
    print(f"{z}: {n/1048576:.2f} MB ({n} B) · {nn} archivos · testzip OK · < 18 MB OK")
