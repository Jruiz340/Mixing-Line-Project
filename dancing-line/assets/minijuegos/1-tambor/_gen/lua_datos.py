# GolemsDataRitmo.lua y PersonajesDataRitmo.lua (mismo formato que GolemsData/PersonajesData) + IDS de sonidos.
import json, glob, os
B = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor"
f = lambda v: "{ " + ", ".join(("%g" % x) for x in v) + " }"
def parts(d, tab):
    L = []
    for p in d["parts"]:
        L.append(f'{tab}{{ name = "{p["name"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", group = "{p["group"]}"'
                 + (f', reflectance = {p["reflectance"]}' if p.get("reflectance") else "")
                 + (f', transparency = {p["transparency"]}' if p.get("transparency") else "") + ' },')
    return L
def entrada(k, d, tipo, extra):
    L = [f"\t{k} = {{", f'\t\tnombre_es = "{d["nombre_es"]}",'] + [f"\t\t{a} = {b}," for a, b in extra] + [
         "\t\trig = 2,", "\t\trideable = false,", "\t\tbackHeight = 0,", f'\t\ttotalSize = {f(d["totalSize"])},', f'\t\tblocks = {d["blocks"]},',
         '\t\tzona = "lobby",', f'\t\ttipo = "{tipo}",']
    if d.get("criaturas"):
        L += ["\t\tcriaturas = {"] + [f'\t\t\t{g} = {{ tipo = "{c["tipo"]}", modo = "{c["modo"]}" }},' for g, c in sorted(d["criaturas"].items())] + ["\t\t},"]
    L += ["\t\tpivots = {"] + [f"\t\t\t{g} = {f(v)}," for g, v in d["pivots"].items()] + ["\t\t},", "\t\tparents = {"]
    L += [f'\t\t\t{g} = "{v}",' for g, v in d["parents"].items()] + ["\t\t},", "\t\tparts = {"] + parts(d, "\t\t\t") + ["\t\t},", "\t},"]
    return L
g = json.load(open(f"{B}/personajes/modelo/golem_metronomo.json"))
L = ["--!strict", "-- GolemsDataRitmo (ModuleScript) · golems únicos de los minijuegos de ritmo (mismo formato que GolemsData).",
     "-- Generado por minijuegos-ritmo/1-tambor/_gen/lua_datos.py. No editar a mano. RegistroRitmo lo fusiona en GolemsData.",
     "-- RIG golem: Raiz -> body -> head, armL/armR, legL/legR ; crit1 = péndulo del pecho, crit2 = llave de cuerda (ambos cuelgan de body).",
     "return {"]
L += entrada("golem_metronomo", g, "golem", [("numero", g["numero"]), ("bioma", f'"{g["bioma"]}"'), ("arquetipo", f'"{g["arquetipo"]}"'), ("minijuego", '"tambor"')])
L += ["}", ""]
open(f"{B}/personajes/roblox/GolemsDataRitmo.lua", "w").write("\n".join(L))
L = ["--!strict", "-- PersonajesDataRitmo (ModuleScript) · personajes con contexto humano de los minijuegos de ritmo (formato PersonajesData).",
     "-- Generado por minijuegos-ritmo/1-tambor/_gen/lua_datos.py. No editar a mano. RegistroRitmo lo fusiona en PersonajesData.",
     "-- RIG humanoide v2: body(cadera) -> head -> hair ; body -> armL/armR/legL/legR. La burbuja se ancla en la Part 'cabeza'.",
     "return {"]
for n in ("maestra_celestina", "don_garzon"):
    d = json.load(open(f"{B}/personajes/modelo/{n}.json"))
    L += entrada(n, d, "personaje", [("oficio", f'"{d["oficio"]}"'), ("minijuego", '"tambor"')])
L += ["}", ""]
open(f"{B}/personajes/roblox/PersonajesDataRitmo.lua", "w").write("\n".join(L))
# IDS de sonidos (rutas sin .ogg, vacías hasta subir los assets)
reg = json.load(open(f"{B}/sonidos/registro.json"))
rutas = sorted(os.path.relpath(r[0], f"{B}/sonidos")[:-4] for r in reg)
open(f"{B}/_tmp/rutas_sonidos.json", "w").write(json.dumps(rutas))
print("ok", len(rutas), "sonidos")
