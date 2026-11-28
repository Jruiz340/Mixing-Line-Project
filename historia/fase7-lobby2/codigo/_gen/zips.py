# arma y verifica los zips de la Fase 7 (cada uno < 18 MB)
import zipfile, os
B = "/workspace/mixing-line-v5/lobby2"; E = f"{B}/entrega"; os.makedirs(E, exist_ok=True)
LIM = 18*1024*1024
def zip_(nombre, items):
    ruta = f"{E}/{nombre}"
    if os.path.exists(ruta): os.remove(ruta)
    with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for rel in items:
            p = f"{B}/{rel}"
            if os.path.isdir(p):
                for r, ds, fs in os.walk(p):
                    ds[:] = [d for d in ds if d != "__pycache__"]
                    for fn in sorted(fs):
                        if fn.endswith((".pyc",)): continue
                        z.write(os.path.join(r, fn), os.path.relpath(os.path.join(r, fn), B))
            elif os.path.exists(p): z.write(p, rel)
    with zipfile.ZipFile(ruta) as z: bad = z.testzip(); n = len(z.namelist())
    sz = os.path.getsize(ruta)
    print(nombre, n, "archivos", round(sz/1024/1024, 2), "MB", "testzip OK" if bad is None else "ROTO " + bad, "<18MB" if sz < LIM else "EXCEDE")
    assert bad is None and sz < LIM
zip_("lobby2.zip", ["roblox", "modelo", "_gen", "IMPLEMENTACION.md", "LISTO.txt", "test_lobby2.luau"])
zip_("lobby2-previews.zip", ["previews"])
