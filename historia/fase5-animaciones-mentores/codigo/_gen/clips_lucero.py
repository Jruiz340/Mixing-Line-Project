# Clips de LUCERO: pack completo de la novia (v4, sin tocar) + gestos nuevos de historia (voz y «muda»).
# Genera roblox/Clips/mentor_lucero.lua y mentor_lucero_muda.lua. Uso: python3 clips_lucero.py
import sys, importlib.util, math, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen"); sys.path.insert(0, "/workspace/mixing-line-v4/personaje-novia/_gen")
spec = importlib.util.spec_from_file_location("clips_novia", "/workspace/mixing-line-v4/personaje-novia/_gen/clips.py"); N = importlib.util.module_from_spec(spec); spec.loader.exec_module(N)
from anim_core import Clip
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"
C, K, clip = N.C, N.K, N.clip

# ---- tararear: bucle suave con la mano en la garganta; las mariquitas bajan el vuelo
c = clip("tararear", 3.2, True, "accion")
K(c, "armR", "rx", [(0, 74), (1, 74)]); K(c, "armR", "rz", [(0, -22), (1, -22)]); c.osc("armR", "rx", 4, 2, 0.0)
c.osc("body", "rz", 2.5, 1, 0.0); c.osc("body", "py", 0.02, 2, 0.0); c.osc("head", "rz", 5, 1, 0.1); c.osc("head", "rx", 2.5, 2, 0.0, base=3); c.osc("hair", "rz", 3, 1, 0.25); c.osc("hair", "py", 0.03, 2, 0.1)
c.osc("armL", "rz", 3, 1, 0.3, base=-4); c.osc("bugSide", "py", 0.1, 2, 0.0, base=0.05); c.osc("bugSide", "px", 0.15, 1, 0.0, base=-0.4)
# ---- tocar_labios: despierta sin voz y se toca los labios (el primer momento tras el dedo de fieltro)
c = clip("tocar_labios", 3.4, False, "accion")
K(c, "armR", "rx", [(0, 0), (0.25, 116, "Back.Out"), (0.8, 112), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.25, -16), (0.8, -14), (1, 0)])
K(c, "head", "rx", [(0, 0), (0.25, -8), (0.8, -6), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 6), (0.8, 4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -3), (0.8, -2), (1, 0)])
K(c, "armL", "rx", [(0, 0), (0.3, -12), (0.8, -10), (1, 0)]); K(c, "hair", "rz", [(0, 0), (0.3, 3), (1, 0)]); K(c, "bugSide", "py", [(0, 0), (0.3, -0.15), (0.8, -0.12), (1, 0)]); K(c, "bugSide", "px", [(0, 0), (0.3, -0.5), (0.8, -0.5), (1, 0)])
# ---- callar: «shhh» con el dedo
c = clip("callar", 2.2, False, "accion")
K(c, "armR", "rx", [(0, 0), (0.2, 118, "Back.Out"), (0.75, 114), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, -12), (0.75, -10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, 3), (0.75, 3), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.2, 8), (0.75, 8), (1, 0)])
# ---- gesto_sigue: «Sigue.» con la mano y un paso al frente
c = clip("gesto_sigue", 2.2, False, "accion")
K(c, "armR", "rx", [(0, 0), (0.15, 86, "Back.Out"), (0.3, 72), (0.42, 90), (0.54, 72), (0.66, 90), (0.9, 12), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, 14), (0.9, 6), (1, 0)])
K(c, "body", "rx", [(0, 0), (0.2, -6), (0.8, -4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -5), (0.42, 4), (0.55, -5), (1, 0)]); K(c, "legL", "rx", [(0, 0), (0.25, 14), (0.5, 0)]); K(c, "bugSide", "pz", [(0, 0), (0.3, -0.8), (0.8, -0.6), (1, 0)])
# ---- escuchar: ladea la cabeza, mano en forma de cuenco junto a la oreja
c = clip("escuchar", 3.4, False, "accion")
K(c, "head", "rz", [(0, 0), (0.22, 16), (0.8, 16), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.22, -12), (0.8, -12), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.22, -112, "Back.Out"), (0.8, -108), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.22, 28), (0.8, 26), (1, 0)])
K(c, "body", "rz", [(0, 0), (0.22, 3), (0.8, 3), (1, 0)]); K(c, "hair", "rz", [(0, 0), (0.3, 5), (1, 0)]); K(c, "bugSide", "px", [(0, 0), (0.3, -0.4), (0.8, -0.4), (1, 0)])
# ---- llorar_sin_voz: hombros que tiemblan sin ruido, manos a la cara
c = clip("llorar_sin_voz", 4.4, False, "accion")
for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.2, 112, "Back.Out"), (0.85, 110), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -16*s*-1), (0.85, -16*s*-1), (1, 0)])
K(c, "head", "rx", [(0, 0), (0.2, -20), (0.85, -18), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -8), (0.85, -7), (1, 0)]); c.osc("body", "py", 0.022, 10, 0.0, desde=0.2, hasta=0.85); c.osc("hair", "rz", 2.5, 5, 0.0, desde=0.2, hasta=0.85)
K(c, "bugSide", "py", [(0, 0), (0.3, -0.25), (0.85, -0.2), (1, 0)]); K(c, "bugSide", "px", [(0, 0), (0.3, -1.4), (0.85, -1.4), (1, 0)]); K(c, "bugSide", "pz", [(0, 0), (0.3, -0.5), (0.85, -0.5), (1, 0)])
# ---- cantar: recupera la voz en el Foso; brazos abiertos, cabeza arriba
c = clip("cantar", 5.0, False, "accion")
for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.18, 48*s, "Back.Out"), (0.5, 62*s), (0.85, 54*s), (1, 0)]); K(c, g, "rx", [(0, 0), (0.18, 18), (0.85, 14), (1, 0)])
K(c, "head", "rx", [(0, 0), (0.18, 14, "Back.Out"), (0.85, 12), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.18, 4), (0.85, 3), (1, 0)]); K(c, "body", "py", [(0, 0), (0.18, 0.05), (0.5, 0.1), (0.85, 0.05), (1, 0)]); c.osc("head", "rz", 3, 2, 0.0, desde=0.2, hasta=0.85); c.osc("hair", "rz", 4, 2, 0.15, desde=0.2, hasta=0.85)
K(c, "bugSide", "py", [(0, 0), (0.3, 0.7), (0.85, 0.8), (1, 0)]); K(c, "bugSide", "px", [(0, 0), (0.3, -1.4), (0.85, -1.4), (1, 0)])
# ---- tocar_nota: «la nota que tú no puedes»: extiende el dedo y Pinta se posa en él y suena
c = clip("tocar_nota", 3.4, False, "accion")
K(c, "armR", "rx", [(0, 0), (0.18, 100, "Back.Out"), (0.7, 98), (0.82, 90), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.18, 10), (0.7, 10), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -7), (0.7, -6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, -6), (0.7, -5), (1, 0)])
K(c, "bugSide", "px", [(0, 0), (0.2, -0.6), (0.45, -1.35), (0.72, -1.35), (1, 0)]); K(c, "bugSide", "py", [(0, 0), (0.2, 0.7), (0.45, 0.2), (0.72, 0.2), (1, 0)]); K(c, "bugSide", "pz", [(0, 0), (0.2, -0.6), (0.45, -1.15), (0.72, -1.15), (1, 0)])
c.osc("bugSide", "rz", 7, 6, 0.0, desde=0.5, hasta=0.72)
# ---- apoyarse_borde: se apoya en el borde de la pantalla cuando pausas (bucle)
c = clip("apoyarse_borde", 4.5, True, "accion")
K(c, "body", "rz", [(0, 7), (1, 7)]); c.osc("body", "rz", 1.2, 1, 0.0); K(c, "head", "rz", [(0, -8), (1, -8)]); c.osc("head", "ry", 6, 1, 0.2); K(c, "legR", "rz", [(0, 8), (1, 8)]); K(c, "legR", "rx", [(0, 10), (1, 10)])
K(c, "armR", "rz", [(0, 12), (1, 12)]); K(c, "armR", "rx", [(0, -10), (1, -10)]); K(c, "armL", "rx", [(0, 30), (1, 30)]); K(c, "armL", "rz", [(0, -18), (1, -18)]); c.osc("hair", "rz", 2, 1, 0.3); c.osc("body", "py", 0.012, 2, 0.0)
# ---- buscar_con_la_mano: a oscuras, tantea el aire
c = clip("buscar_con_la_mano", 4.0, False, "accion")
for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.2, 84, "Back.Out"), (0.85, 82), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, 10*s), (0.5, -6*s), (0.7, 14*s), (0.85, 4*s), (1, 0)])
K(c, "body", "rx", [(0, 0), (0.2, -7), (0.85, -6), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 18), (0.5, -18), (0.75, 10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, 4), (0.85, 4), (1, 0)]); K(c, "bugSide", "pz", [(0, 0), (0.3, -1.0), (0.85, -1.0), (1, 0)]); K(c, "bugSide", "px", [(0, 0), (0.3, -1.0), (0.85, -1.0), (1, 0)])
# ---- hablar (bucle de historia) y gestos_mudos (lo mismo sin palabras: manos grandes y expresivas)
c = clip("hablar", 2.8, True, "accion")
c.osc("head", "rx", 2.5, 4, 0.0); c.osc("head", "ry", 5, 1, 0.1); c.osc("body", "ry", 2.5, 1, 0.2); K(c, "armR", "rx", [(0, 22), (0.3, 36), (0.55, 18), (0.8, 32), (1, 22)]); K(c, "armR", "rz", [(0, 12), (0.3, 22), (0.6, 10), (0.85, 18), (1, 12)]); c.osc("armL", "rx", 5, 1, 0.4, base=8); c.osc("hair", "rz", 2, 1, 0.2)
c = clip("gestos_mudos", 3.4, True, "accion")
for g, s in (("armL", -1), ("armR", 1)):
    K(c, g, "rx", [(0, 30), (0.25, 70), (0.5, 40), (0.75, 78), (1, 30)]); K(c, g, "rz", [(0, 14*s), (0.25, 34*s), (0.5, 18*s), (0.75, 40*s), (1, 14*s)])
c.osc("head", "rz", 5, 2, 0.0); c.osc("head", "rx", 3, 2, 0.2); c.osc("body", "ry", 4, 1, 0.1); c.osc("hair", "rz", 3, 1, 0.3); c.osc("bugSide", "py", 0.1, 2, 0.0, base=0.1)
c = clip("asentir", 1.3, False, "accion"); K(c, "head", "rx", [(0, 0), (0.18, -13), (0.38, 3), (0.58, -10), (0.78, 1), (1, 0)]); K(c, "hair", "py", [(0, 0), (0.2, -0.04), (0.4, 0.02), (1, 0)])
c = clip("negar", 1.5, False, "accion"); K(c, "head", "ry", [(0, 0), (0.15, 18), (0.35, -18), (0.55, 14), (0.75, -9), (1, 0)]); K(c, "hair", "rz", [(0, 0), (0.2, -5), (0.4, 5), (0.6, -3), (1, 0)])
c = clip("senalar", 2.4, False, "accion"); K(c, "armR", "rx", [(0, 0), (0.1, -10), (0.24, 88, "Back.Out"), (0.78, 86), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.24, 8), (0.78, 8), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.2, -10), (0.78, -10), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.22, -6), (0.78, -6), (1, 0)])
c = clip("triste", 3.4, False, "accion"); K(c, "body", "rx", [(0, 0), (0.25, -6), (0.8, -6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, -18), (0.8, -18), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.3, 8), (0.8, 8), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.3, 8), (0.8, 8), (1, 0)]); K(c, "hair", "py", [(0, 0), (0.3, -0.08), (0.8, -0.07), (1, 0)]); K(c, "bugSide", "py", [(0, 0), (0.3, -0.3), (0.8, -0.28), (1, 0)])
N.IDLES[:] = ["timida", "tocar_afro", "mirar_mariquita", "saludar"]
NUEVOS = ["tararear", "tocar_labios", "callar", "gesto_sigue", "escuchar", "llorar_sin_voz", "cantar", "tocar_nota", "apoyarse_borde", "buscar_con_la_mano", "hablar", "gestos_mudos", "asentir", "negar", "senalar", "triste"]
import clips_extra as X
import clips_historia_m as HM; HM.lucero(clip, K, C)

def escribir():
    import construir as cons
    for c in C.values():
        if not c.meta.get("aditivo"): N.suelo(c, N.PLANTAR.get(c.nombre, "no_hundir"))
    for c in C.values():
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    class CX: ts = 1.0
    res = {}
    for nombre in ("lucero", "lucero_muda"):
        cons.ARQUETIPO["mentor_" + nombre] = "humanoide"
        todos = dict(C)
        al = dict(N.ALIAS); al.update(X.ALIAS[nombre])
        for a, b_ in al.items(): todos[a] = C[b_]
        if nombre == "lucero_muda": todos["hablar"] = C["gestos_mudos"]
        # clips con el nombre «mariquitas» = aditivo siempre encendido; alias criaturas para el wrapper
        todos["criaturas"] = C["mariquitas"]
        s_ = cons.escribir_lua("mentor_" + nombre, CX, todos, N.IDLES)
        s_ = s_.replace("(generado por pack/_gen/construir.py", "(generado por personajes-mentores/_gen/clips_lucero.py")
        os.makedirs(f"{RAIZ}/roblox/Clips", exist_ok=True); open(f"{RAIZ}/roblox/Clips/mentor_{nombre}.lua", "w").write(s_)
        res[nombre] = dict(clips=sorted(todos), n_clips=len(todos), kb=round(len(s_)/1024, 1)); print(nombre, len(todos), "clips", round(len(s_)/1024, 1), "KB")
    return res
if __name__ == "__main__":
    r = escribir(); rs = json.load(open(f"{RAIZ}/modelo/resumen_clips.json")); rs.update(r); json.dump(rs, open(f"{RAIZ}/modelo/resumen_clips.json", "w"), indent=1, ensure_ascii=False)
