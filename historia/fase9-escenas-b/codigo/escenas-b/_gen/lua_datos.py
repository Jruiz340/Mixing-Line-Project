# Escribe roblox/EscenasData.lua desde escenas_datos.py (fuente única).
import sys, os, json, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import escenas_datos as D, camara as C
ORDEN_K = ["id", "titulo", "bpm", "dur", "golpes", "letterbox", "mundo", "planos", "t", "dur", "plano", "sujeto", "cam", "entre", "dist", "alto", "dy", "az", "fov", "fovFin", "roll", "rollFin", "dolly", "orbita", "sigue", "pan", "shake", "lineal", "ata", "mundo", "nota",
           "pos", "mira", "desc", "cap", "golem", "lugar", "tecla", "altura", "tipo2", "dyPM", "ancla"]
def lua(v, ind=0):
    t = "\t"*(ind + 1); te = "\t"*ind
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return (repr(round(v, 4)) if isinstance(v, float) else str(v)).rstrip("0").rstrip(".") if isinstance(v, float) and "." in repr(round(v, 4)) else str(round(v, 4) if isinstance(v, float) else v)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, (list, tuple)):
        if all(isinstance(x, (int, float)) for x in v): return "{ " + ", ".join(lua(x) for x in v) + " }"
        return "{\n" + "".join(t + lua(x, ind + 1) + ",\n" for x in v) + te + "}"
    if isinstance(v, dict):
        ks = sorted(v.keys(), key=lambda k: (ORDEN_K.index(k) if k in ORDEN_K else 999, str(k)))
        if all(isinstance(v[k], (int, float, str, bool, list, tuple)) and not (isinstance(v[k], (list, tuple)) and v[k] and not isinstance(v[k][0], (int, float))) for k in ks) and len(ks) <= 6:
            return "{ " + ", ".join(f"{k if re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', str(k)) else '[' + json.dumps(k) + ']'} = {lua(v[k], ind)}" for k in ks) + " }"
        return "{\n" + "".join(t + f"{k if re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', str(k)) else '[' + json.dumps(k) + ']'} = {lua(v[k], ind + 1)},\n" for k in ks) + te + "}"
    if v is None: return "nil"
    raise TypeError(type(v))
def escena_lua(e):
    c = C.compilar(e); out = dict(id=e["id"], titulo=e.get("titulo", ""), bpm=c["bpm"], dur=e["dur"], golpes=c["golpes"])
    if e.get("mundo"): out["mundo"] = e["mundo"]
    out["planos"] = []
    for p in c["planos"]:
        q = {k: v for k, v in p.items() if k not in ("err",)}; out["planos"].append(q)
    return out
def escribir():
    H = ["--!strict",
         "-- EscenasData (ModuleScript) · Mixing Line · La Última Nota · Fases 8 y 9 · cámaras de C00–C20 + FB (Final B)",
         "-- Generado por escenas-b/_gen/lua_datos.py desde escenas_datos.py. No editar a mano.",
         "-- Formato de la biblia 12.4: planos con `t` y `dur` en GOLPES de la escena (los cortes caen en el golpe), `plano` PG/PM/PP/CONTRA/PICADO/DOLLY/ORBITA/PAN/RESPIRO, `sujeto` = ancla.",
         "-- Cada plano se ata al índice de clips (EscenasClips): `ata = { ev, valor }` (evento) o `{ pj, clip }` (acción); el corte cae a ≤ 1 golpe de esa pista.",
         "-- Extensiones (todas opcionales): cam (ancla de cámara: pos/mira/fov), entre (segunda ancla de cámara), dist/alto/dy/az (m. horizontal, altura de la cámara, altura mirada, giro en grados), dolly {d1,d2}, orbita {grados,sube}, sigue {a}, pan {a,k}, shake {t,amp,dur}, roll, fovFin, lineal, mundo (estado del lobby).",
         "-- Anclas: 'zona:Nombre' (escenario, teclado, calderon, mirador, muelle, foso, eco) o `Esc_*` (PUNTOS: PROPUESTA en coordenadas de mundo; el lobby real ya tiene fuente, cerezo y cañón: sustituir por sus posiciones).",
         "local D = {}", ""]
    H.append("D.PLANOS = " + lua(D.PLANOS) + "\n")
    H.append("-- marco de mundo = marco del Escenario (origen, +Z a la plaza). El cable une la estación del cañón (A) con la de la plaza (B).\nD.CABLE = " + lua(dict(A=list(D.CAB_A), B=list(D.CAB_B))) + "\n")
    H.append("D.PUNTOS = " + lua({k: {kk: vv for kk, vv in v.items() if vv is not None} for k, v in D.PUNTOS.items()}) + "\n")
    H.append("D.ESCENAS = {\n" + "".join(f"\t{e['id']} = " + lua(escena_lua(e), 1) + ",\n" for e in D.ESC) + "}\n")
    H.append("-- C04 · plantilla de despertar (4 planos): {campo} se rellena con D.DESPERTAR[clave]; instanciar con EscenaRunner.escenaC04(clave)\nD.PLANTILLA_C04 = " + lua({k: v for k, v in escena_lua(D.C04).items()}) + "\n")
    H.append("D.DESPERTAR = " + lua(D.DESPERTAR) + "\n")
    H.append("-- Fase 9: quién está en cada escena nueva y dónde (para quien construya la escena). pj + anc (fijo) o de/a/ta/tb (camina entre dos anclas); t0/t1 en segundos de la escena.\nD.REPARTO = " + lua(D.REPARTO_B) + "\nD.GOLEMS_ESCENA = " + lua({k: [list(x) for x in v] for k, v in D.GOLEMS_B.items()}) + "\n")
    H.append("D.ORDEN_C04 = " + lua([t["golem"] for t in D._ZT["teclas"]]) + "\n")
    H.append("return D\n")
    s = "\n".join(H)
    open(f"{D.RAIZ}/roblox/EscenasData.lua", "w").write(s); return len(s)
if __name__ == "__main__": print(escribir())
