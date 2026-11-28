# PersonajesHistoriaData.lua (ModuleScript) desde modelo/sombra_*.json — mismo formato que GolemsData / AnimalesData.
import json, glob
RAIZ = "/workspace/mixing-line-v5/animaciones-sombra"
f = lambda v: "{ " + ", ".join(("%g" % x) for x in v) + " }"
js = sorted((json.load(open(p)) for p in glob.glob(f"{RAIZ}/modelo/sombra_*.json") if not p.endswith("resumen_clips.json")), key=lambda d: d["numero"])
HOVER = {"polilla": 1.0}
L = ["--!strict", "-- PersonajesHistoriaData (ModuleScript) · Mixing Line · La Última Nota · Fase 2: personajes de la sombra (voxel de Parts)",
     "-- Don Sordina, Mudos Raso/Plomo/Polilla, Madama Batuta (despierta y dormida). Mismo formato que GolemsData; claves `sombra_<nombre>`.",
     "-- Generado por animaciones-sombra/_gen/lua_datos_s.py desde modelo/*.json. No editar a mano.",
     "-- Ejes Roblox en studs: X derecha, Y arriba, mira a -Z. Suelo Y=0. rot en grados (CFrame.Angles).",
     "-- RIG: Raiz -> body(cadera) -> head, armL/armR, legL/legR, tail, tail2, crit1, wingL/wingR ; arm2L/arm2R cuelgan de armL/armR (forro de la manga de Batuta); hair cuelga de head.",
     "-- Todos los grupos ya existen en ORDEN de ConstruirAnimal/AnimalAnimator: no hace falta tocar el animador.",
     "local PersonajesHistoriaData = {}", ""]
for d in js:
    k = "sombra_" + d["nombre"]
    L += [f"PersonajesHistoriaData.{k} = {{", f'\tnombre_es = "{d["nombre_es"]}",', f'\tnumero = {d["numero"]},', f'\tbioma = "{d["bioma"]}",',
          f'\tarquetipo = "{d.get("arquetipo", "")}",', "\trig = 2,", "\trideable = false,", "\tbackHeight = 0,", f'\ttotalSize = {f(d["totalSize"])},',
          f'\tblocks = {d["blocks"]},', '\tzona = "lobby",', '\ttipo = "sombra",']
    if d["nombre"] in HOVER: L.append(f'\thoverHeight = {HOVER[d["nombre"]]},')
    L += ["\tcriaturas = {"]
    for g, c in sorted(d.get("criaturas", {}).items()): L.append(f'\t\t{g} = {{ tipo = "{c["tipo"]}", modo = "{c["modo"]}" }},')
    L += ["\t},", "\tpivots = {"] + [f"\t\t{g} = {f(v)}," for g, v in d["pivots"].items()] + ["\t},", "\tparents = {"]
    L += [f'\t\t{g} = "{v}",' for g, v in d["parents"].items()] + ["\t},", "\tparts = {"]
    for p in d["parts"]:
        L.append(f'\t\t{{ name = "{p["name"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", group = "{p["group"]}"'
                 + (f', reflectance = {p["reflectance"]}' if p.get("reflectance") else "")
                 + (f', transparency = {p["transparency"]}' if p.get("transparency") else "") + ' },')
    L += ["\t},", "}", ""]
L += ["return PersonajesHistoriaData", ""]
open(f"{RAIZ}/roblox/PersonajesHistoriaData.lua", "w").write("\n".join(L))
mats = sorted({p["material"] for d in js for p in d["parts"]})
print(len(js), "personajes", sum(d["blocks"] for d in js), "piezas; materiales:", mats)
