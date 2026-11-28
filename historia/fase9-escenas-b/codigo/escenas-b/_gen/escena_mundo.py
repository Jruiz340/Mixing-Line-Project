# Arma una escena REAL para el storyboard: zonas del Lobby 1/2 en su composición + personajes posados (poser) + maquetas + cámara del solver.
import json, math, os, sys, subprocess
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v5/lobby2/_gen")
import fotos as F                      # colocar, resolver (Lobby 1), resolver2 (Lobby 2), luces_zona, golem_parts
from base import R, euler
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mundo as M, escenas_datos as D, camara as C
RAIZ = D.RAIZ; BLENDER = "/workspace/tools/blender-4.2.3-linux-x64/blender"
QA = "/workspace/mixing-line-v5/animaciones-mentores/modelo_qa"
ZJ = {z: json.load(open(M.ZONAS[z][0])) for z in ("escenario", "teclado", "calderon", "mirador", "muelle", "foso", "eco")}
CLAVES = [t["golem"] for t in ZJ["teclado"]["teclas"]]
ACTO_DE = {t["n"]: t["acto"] for t in ZJ["teclado"]["teclas"]}
CIELOS = {0: [(0.0, "#CFC6B8"), (0.35, "#B3ADA4"), (1.0, "#8E8A85")], 1: [(0.0, "#F9C9A2"), (0.30, "#F2B2A4"), (1.0, "#8EA6D8")],
          2: [(0.0, "#F4E6C6"), (0.30, "#BFDDF0"), (1.0, "#5E9BD0")], 3: [(0.0, "#FFB070"), (0.30, "#E8826E"), (1.0, "#6B4E8E")],
          4: [(0.0, "#2A3358"), (0.30, "#161C3C"), (1.0, "#080B1C")], 5: [(0.0, "#3A2E5C"), (0.35, "#1E1840"), (1.0, "#0A0818")]}
LUZ = {0: ("#E8E0D4", 0.7), 1: ("#FFD2B0", 1.0), 2: ("#FFF0D6", 1.0), 3: ("#FFB98A", 1.0), 4: ("#8FA6E8", 0.95), 5: ("#B8A8F0", 0.55)}
SUELOC = {0: "#7B746C", 1: "#7E6C5C", 2: "#8A8070", 3: "#7D6050", 4: "#3A3A4C", 5: "#2A2838"}
FAM = {"lucero": "m", "pinta": "m", "concha": "m", "tarabita": "m", "diapason": "m", "cantera": "m", "barlovento": "m", "lucero_muda": "m", "sordina": "s", "batuta": "s", "batuta_dormida": "s", "raso": "s", "plomo": "s", "polilla": "s"}
def yaw_de(pos, mira):
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]; return math.degrees(math.atan2(-dx, -dz))
def A(nombre): return C.resolver(nombre)
# reparto por escena: (pj, ancla, [extra])
CAST = {
 "C00": [("batuta", "PuntoNPC_Batuta"), ("sordina", "Esc_Sordina_Telon")],
 "C01": [("lucero", "Esc_Lucero_Fuente"), ("pinta", "Esc_Pinta_Fuente")],
 "C02": [("concha", "PuntoNPC_Concha"), ("lucero", "Esc_Lucero_C02")],
 "C03": [("concha", "PuntoNPC_Concha"), ("lucero", "Esc_Lucero_C03")],
 "C05": [("lucero", "Esc_Lucero_Cerezo"), ("pinta", "Esc_Pinta_Cerezo")],
 "C06": [("lucero", "PuntoNPC_Lucero_Llegada"), ("pinta", "Esc_Pinta_Cima")],
 "C07": [("lucero", "Esc_Lucero_Plaza"), ("pinta", "Esc_Pinta_Plaza"), ("sordina", "PuntoNPC_Sordina_Lejos"), ("raso", "Esc_Raso_Plaza"), ("plomo", "Esc_Plomo_Plaza")],
 "C08": [("tarabita", "Esc_Tarabita_Canon")],
 "C09": [("tarabita", "Esc_Tarabita_Plaza")],
}
CASTB = dict(D.REPARTO_B)   # escenas de la Fase 9
GOLEM_CAST = {"C03": [("compas", "Esc_Compas_C03", 4)], "C05": [("cerezo", "Esc_Golem_Cerezo", 4)], "C09": [("compas", "Esc_Compas_Plaza", 4)]}
GOLEM_CAST.update(D.GOLEMS_B)
def pistas_de(esc_id, pj):
    return [x for x in C.IDX[esc_id]["pistas"] if x.get("pj") == pj and x.get("tipo") in ("accion", "base")]
def pos_actor(esc_id, pj, anc, plano_c, u):
    """posición del actor; en planos con `sigue` (C06 espiral, C09 cabina) el protagonista acompaña al sujeto"""
    a = A(anc); pos = np.array(a["pos"], float)
    if esc_id == "C06" and pj in ("lucero", "pinta") and plano_c is not None and plano_c["plano"] == "PICADO" and "sigue" in plano_c:
        e = C.ease(u); B = np.array(A(plano_c["sigue"]["a"])["pos"], float); S0 = np.array(A(plano_c["sujeto"])["pos"], float)
        pos = S0 + (B - S0)*e + (np.array([1.2, 0, 0.0]) if pj == "pinta" else 0) + (np.array([0, 4.2, 0]) if pj == "pinta" else 0)
        return pos, plano_c
    return pos, None
def maquetas(cfg, T=0.0):
    P = []
    def blk(n, size, c, col, mat="Slate", rot=(0, 0, 0)): P.append(dict(name=n, shape="Block", size=list(size), center=list(c), rot=list(rot), color=col, material=mat))
    def cyl(n, c, h, d, col, mat="Slate", rot=(0, 0, 90)): P.append(dict(name=n, shape="Cylinder", size=[h, d, d], center=list(c), rot=list(rot), color=col, material=mat))
    def ball(n, c, d, col, mat="Fabric"): P.append(dict(name=n, shape="Ball", size=[d, d, d], center=list(c), rot=[0, 0, 0], color=col, material=mat))
    ms = cfg.get("maquetas", [])
    if "fuente" in ms:
        x, _, z = D.PUNTOS["Esc_Fuente"]["pos"]
        cyl("Fuente_Borde", (x, 0.9, z), 1.8, 17, "#9A948B"); cyl("Fuente_Agua", (x, 1.7, z), 1.8, 15, "#7F8F90", "SmoothPlastic")
        cyl("Fuente_Columna", (x, 4.0, z), 6.0, 2.4, "#A39D93"); cyl("Fuente_Cuenco", (x, 7.4, z), 0.9, 6.5, "#9A948B"); cyl("Fuente_Cuenco2", (x, 7.9, z), 0.4, 5.2, "#7F8F90", "SmoothPlastic")
    if "cerezo" in ms:
        x, _, z = D.PUNTOS["Esc_Cerezo"]["pos"]
        blk("Cerezo_Tronco", (1.8, 8, 1.8), (x, 4, z), "#5B4332", "Wood"); blk("Cerezo_Rama1", (1.0, 4.5, 1.0), (x + 1.8, 8.4, z), "#5B4332", "Wood", (0, 0, -40)); blk("Cerezo_Rama2", (1.0, 4.5, 1.0), (x - 1.8, 8.2, z + .3), "#5B4332", "Wood", (0, 0, 40))
        for i, (dx, dy, dz, d) in enumerate([(0, 12, 0, 8.5), (-4.5, 10.3, 0.5, 6), (4.5, 10.3, -0.5, 6), (0.5, 14.5, 0.8, 5.5), (-2, 11, 3.5, 5.5), (2, 11, -3.5, 5.5)]):
            ball(f"Cerezo_Copa{i}", (x + dx, dy, z + dz), d, "#E7A9BA")
    if "canon" in ms:
        ax, ay, az_ = D.CAB_A; bx, by, bz = D.CAB_B
        blk("Canon_Roca1", (70, 84, 60), (ax + 52, ay - 44, az_ - 6), "#8D6B52"); blk("Canon_Roca2", (60, 70, 60), (ax - 48, ay - 38, az_ - 4), "#8A6850"); blk("Canon_Roca3", (150, 120, 40), (ax, ay - 66, az_ - 36), "#7B5C46")
        blk("Canon_Plataforma", (24, 2, 22), (ax, ay - 1.0 + 0.0, az_ + 2), "#6B5444", "Wood"); blk("Canon_Caseta", (9, 8, 8), (ax + 7, ay + 4, az_ - 3), "#7A5A3E", "Wood"); blk("Canon_Techo", (11, 1, 10), (ax + 7, ay + 8.5, az_ - 3), "#4B3A2D", "Wood")
        cyl("Canon_Polea", (ax, ay + 7.0, az_ + 5), 1.2, 9, "#C9A24A", "Metal", rot=(0, 90, 0)); blk("Canon_Poste1", (1.2, 14, 1.2), (ax - 3, ay + 7, az_ + 5), "#4B3A2D", "Wood"); blk("Canon_Poste2", (1.2, 14, 1.2), (ax + 3, ay + 7, az_ + 5), "#4B3A2D", "Wood")
        blk("Plaza_Plataforma", (14, 1.2, 14), (bx, by - 0.6, bz + 0.0), "#6B5444", "Wood"); blk("Plaza_Poste", (1.6, 18, 1.6), (bx - 5, by + 8, bz - 3), "#4B3A2D", "Wood")
        v = np.array([bx - ax, by - ay, bz - az_], float); L = np.linalg.norm(v); x_ = v/L; z_ = np.cross(x_, [0, 1, 0]); z_ /= np.linalg.norm(z_); y_ = np.cross(z_, x_)
        Rm = np.stack([x_, y_, z_], axis=1); c = (np.array(D.CAB_A) + np.array(D.CAB_B))/2 + np.array([0, 7.0, 0])
        P.append(dict(name="Canon_Cable", shape="Cylinder", size=[float(L), 0.5, 0.5], center=[float(a) for a in c], rot=[float(a) for a in euler(Rm)], color="#2A241E", material="Metal"))
        u = cfg.get("cabina"); 
        if u is not None:
            p0 = np.array(D.cable(u)) + np.array([0, 7.0, 0])           # el cable va 7 studs por encima de los anclajes (para que pase por encima de las estaciones)
            hx = math.degrees(math.atan2(-(bx - ax), -(bz - az_))) + 90   # eje largo de la cabina a lo largo del cable
            cab = [dict(name="Cab_Suelo", shape="Block", size=[14, 0.8, 8], center=[0, -7.0, 0], rot=[0, 0, 0], color="#6B4A32", material="Wood")]
            for nm, (sx, sy, sz, cx, cy, cz) in dict(F=(14, 3.4, 0.6, 0, -5.2, 3.7), B=(14, 3.4, 0.6, 0, -5.2, -3.7), L=(0.6, 3.4, 8, -6.7, -5.2, 0), Rr=(0.6, 3.4, 8, 6.7, -5.2, 0)).items():
                cab.append(dict(name=f"Cab_{nm}", shape="Block", size=[sx, sy, sz], center=[cx, cy, cz], rot=[0, 0, 0], color="#8B5E3C", material="Wood"))
            cab += [dict(name="Cab_Techo", shape="Block", size=[15, 0.6, 9], center=[0, -2.2, 0], rot=[0, 0, 0], color="#B88A4A", material="Metal"), dict(name="Cab_Varilla1", shape="Block", size=[0.5, 4.8, 0.5], center=[-5, -4.6, 0], rot=[0, 0, 0], color="#C9A24A", material="Metal"), dict(name="Cab_Varilla2", shape="Block", size=[0.5, 4.8, 0.5], center=[5, -4.6, 0], rot=[0, 0, 0], color="#C9A24A", material="Metal"),
                    dict(name="Cab_Colgador", shape="Block", size=[0.6, 2.2, 0.6], center=[0, -1.1, 0], rot=[0, 0, 0], color="#2A241E", material="Metal")]
            P += F.colocar(cab, p0 + np.array([0, 0.0, 0]), hx, "Cab_")
            for i in range(cfg.get("golems_cabina", 0)):
                clave = CLAVES[i]; gx = -5.4 + (i % 5)*2.7; gz = -1.7 if i < 5 else 1.7
                d = json.load(open(f"{QA}/golem_{clave}__despertar_historia__4.json"))
                loc = F.colocar(d["parts"], (gx, -6.6, gz), 0, "", 0.36)
                P += F.colocar(loc, p0, hx, f"CabG_{clave}_")
    return P
def teclado(cfg, T):
    teclas_n = cfg.get("teclas", 0); oro = 2 if teclas_n >= 25 and cfg.get("escenario") == 5 else 1
    tk = {n: (oro if n <= teclas_n else 0) for n in range(1, 26)}
    actos = {a: all(tk[n] >= 1 for n in range(1, 26) if ACTO_DE[n] == a) for a in range(1, 6)}
    P = F.resolver(ZJ["teclado"]["parts"], teclas=tk, actos=actos)
    out = F.colocar(P, (0, 0, 60), 180, "T_")
    return out
def golems_teclado(cfg, T, excepto=()):
    out = []; viv = cfg.get("vivos", "piedra"); az = M.anclas_zonas()["teclado"]
    if viv in ("escenario", "piedra_en_orden", "coro_piedra"): return out
    if viv == "fila":
        for i, c in enumerate(CLAVES):
            a = az["Fila_%02d_%s" % (i + 1, c)]; out += F.golem_parts(c, a["pos"], a["mira"], 4)
        return out
    nviv = {"piedra": 0}.get(viv, int(viv.replace("hasta", "")) if viv.startswith("hasta") else 0)
    for i, c in enumerate(CLAVES):
        if c in excepto: continue
        a = az["Golem_" + c]; out += F.golem_parts(c, a["pos"], a["mira"], 4 if i < nviv else 0)
    return out
def coro_escenario(cfg, T):
    out = []; viv = cfg.get("vivos")
    if viv not in ("escenario", "piedra_en_orden", "coro_piedra"): return out
    az = M.anclas_zonas()["escenario"]
    n_piedra = 0 if viv == "escenario" else (25 if viv == "coro_piedra" else max(0, min(25, int((T - 20.0)/0.22) + 1)))
    for i, c in enumerate(CLAVES):
        a = az.get("Golem_Fila_" + c)
        if not a: continue
        out += F.golem_parts(c, a["pos"], a["mira"], 0 if i < n_piedra else 4)
    return out
def cielo_luces(cfg):
    sk = cfg.get("cielo", 0); c, k = LUZ[sk]
    return CIELOS[sk], [dict(tipo="area", pos=[-120, 200, 220], obj=[0, 10, 10], energia=2.2e6*k, color=c, tam=120), dict(tipo="area", pos=[160, 80, 120], obj=[0, 10, 0], energia=6e5*k, color=c, tam=100),
                        dict(tipo="area", pos=[0, 160, -200], obj=[0, 20, -20], energia=6e5*k, color=c, tam=120)]
def merge(a, b):
    out = dict(a); out.update({k: v for k, v in (b or {}).items()}); return out
def reparto(esc_id, T):
    """actores activos en T: [(pj, pos, mira)]. Entradas de CASTB: dict(pj, anc | de+a+ta+tb, t0, t1)"""
    out = []
    for e in CASTB.get(esc_id, []):
        if not (e.get("t0", 0.0) <= T < e.get("t1", 1e9)): continue
        if "de" in e:
            a, b = A(e["de"]), A(e["a"]); k = 0.0 if T <= e["ta"] else (1.0 if T >= e["tb"] else (T - e["ta"])/(e["tb"] - e["ta"]))
            pa, pb = np.array(a["pos"], float), np.array(b["pos"], float); pos = pa + (pb - pa)*k
            mira = b.get("mira") if (k <= 0.0 or k >= 1.0) and b.get("mira") else tuple(pos + (pb - pa)/max(1e-6, np.linalg.norm(pb - pa))*10)
            if k <= 0.0 and a.get("mira"): mira = a["mira"]
            if 0.0 < k < 1.0: mira = tuple(pos + (pb - pa)/max(1e-6, np.linalg.norm(pb - pa))*10)
        else:
            a = A(e["anc"]); pos = np.array(a["pos"], float); mira = a.get("mira")
        out.append((e["pj"], pos, mira))
    return out
def pj_de(esc_id):
    return sorted({e["pj"] for e in CASTB.get(esc_id, [])})
def maquetas_b(cfg, T=0.0):
    P = []
    ms = cfg.get("maquetas", [])
    def blk(n, size, c, col, mat="Slate", rot=(0, 0, 0)): P.append(dict(name=n, shape="Block", size=list(size), center=list(c), rot=list(rot), color=col, material=mat))
    def ball(n, c, d, col, mat="Neon"): P.append(dict(name=n, shape="Ball", size=[d, d, d], center=list(c), rot=[0, 0, 0], color=col, material=mat))
    if "silueta" in ms:      # silueta dorada de la Directora dentro del Calderón (marcador)
        x, y, z = D.PUNTOS["Esc_Silueta"]["pos"] if "Esc_Silueta" in D.PUNTOS else (0, 56, -85)
        ball("Silueta_Cabeza", (x, y + 7.5, z), 3.2, "#FFD27A"); blk("Silueta_Cuerpo", (6.0, 11, 1.2), (x, y + 1.0, z), "#FFD27A", "Neon"); blk("Silueta_Falda", (9.0, 5, 1.2), (x, y - 6.0, z), "#FFC25A", "Neon")
        blk("Silueta_Brazo_L", (1.2, 8, 1.0), (x - 4.5, y + 2.5, z), "#FFD27A", "Neon", (0, 0, 25)); blk("Silueta_Brazo_R", (1.2, 8, 1.0), (x + 4.5, y + 2.5, z), "#FFD27A", "Neon", (0, 0, -25))
    if cfg.get("luz_c18") is not None:      # la luz que Sordina no logra apagar (marcador)
        x, y, z = D.PUNTOS["Esc_Luz_C18"]["pos"]
        ball("Luz_C18", (x, y, z), 0.6 if cfg["luz_c18"] else 0.25, "#FFC860")
    if cfg.get("tictac"):                    # Tictac, el autómata (marcador: cuerpo de latón + ojo grande)
        a = D.PUNTOS["Esc_Tictac"] if "Esc_Tictac" in D.PUNTOS else None
        x, y, z = -16.2, -14.2, -47.1
        blk("Tictac_Cuerpo", (2.4, 3.2, 2.0), (x, y + 1.6, z), "#8A6A3A", "Metal"); blk("Tictac_Cuello", (0.8, 1.2, 0.8), (x, y + 3.6, z), "#6E5430", "Metal")
        ball("Tictac_Ojo", (x, y + 4.4, z + 0.2), 2.2, "#D9B25A", "Metal"); ball("Tictac_Pupila", (x, y + 4.4, z + 1.2), 0.8, "#1A1208", "SmoothPlastic")
    if cfg.get("linea") is not None:         # la línea avanza por el escenario (cuerda de luz; marcador)
        a = np.array(D.PUNTOS["Esc_Linea_Ini"]["pos"], float); b = np.array(D.PUNTOS["Esc_Linea_Fin"]["pos"], float); k = min(1.0, max(0.0, (T - 26.0)/10.0)) if cfg["linea"] == "auto" else float(cfg["linea"])
        if k > 0.01:
            v = (b - a)*k; L = float(np.linalg.norm(v)); xh = v/L; zh = np.cross(xh, [0, 1, 0]); zh /= np.linalg.norm(zh); yh = np.cross(zh, xh)
            Rm = np.stack([xh, yh, zh], axis=1)
            P.append(dict(name="Linea_Cuerda", shape="Cylinder", size=[L, 0.35, 0.35], center=[float(q) for q in (a + v/2)], rot=[float(q) for q in euler(Rm)], color="#FFF2B8", material="Neon"))
            ball("Linea_Cabeza", tuple(float(q) for q in (a + v)), 0.9, "#FFFFFF")
    return P
def luces_interior(cfg):
    L = []
    if cfg.get("foso") is not None:
        c = {3: "#FFD9B0", 4: "#FFE6BC", 5: "#FFF0CC"}.get(cfg["foso"], "#FFD9B0"); ox, oy, oz = -11, -14.16, -54.9
        L += [dict(tipo="punto", pos=[ox + x, oy + 9.2, oz + z], energia=(24000 if cfg["foso"] == 3 else 9000), color=c, radio=0.6) for x in (-6, 6) for z in (-26, -9, 8)]
    if cfg.get("eco") is not None:
        fb = bool(cfg.get("finalb")); c = "#FFE2B0" if fb else "#E8DCC8"; ox, oy, oz = -11, -14.16, -96.2
        L += [dict(tipo="punto", pos=[ox + x, oy + 12.5, oz + z], energia=5500*(1.4 if fb else 1.0), color=c, radio=0.8) for x in (-7, 7) for z in (-8, -22, -36)] + [dict(tipo="punto", pos=[ox, oy + 10, oz - 46], energia=5500, color=c, radio=0.8)]
    return L
def armar(esc_id, plano_c, u, T, cfg, poses):
    """-> (parts, luces, cielo). poses = {pj: parts locales ya posados}"""
    P = []; SL = []
    if not cfg.get("sin_lobby1"):
        P += F.resolver(ZJ["escenario"]["parts"], estado=cfg.get("escenario", 0))
        P += teclado(cfg, T)
        excepto = tuple(g[0] for g in GOLEM_CAST.get(esc_id, []))
        P += golems_teclado(cfg, T, excepto) + coro_escenario(cfg, T)
        k = cfg.get("calderon", 0.0)
        if k > 0: P += F.colocar(F.resolver(ZJ["calderon"]["parts"], estado=0), (0, 42, -85), 0, "C_", k)
        SL = F.luces_zona(P, max_luces=22)
    if cfg.get("mirador") is not None:
        mp = F.resolver2(ZJ["mirador"]["parts"], estado=cfg["mirador"], abierta=cfg.get("mirador_abierta", False))
        P += F.colocar(mp, (150, 35.6, 40), 50.2, "MI_")
    if cfg.get("muelle") is not None:
        s_ = cfg["muelle"]; bo = {n: 1 for n in cfg.get("boyas", ())}
        mp = F.resolver2(ZJ["muelle"]["parts"], estado=s_, abierta=True, items={"boyas": bo}, mostrar=("anillo",) if cfg.get("anillos") else ())
        mp = F.colocar(mp, (-170, 0, 70), 90, "MU_"); P += mp; SL += F.luces_zona(mp, max_luces=10)
    if cfg.get("foso") is not None:
        s_ = cfg["foso"]; fo = {n: 1 for n in cfg.get("faroles", ())}
        fp = F.resolver2(ZJ["foso"]["parts"], estado=s_, abierta=(s_ >= 3), items={"faroles": fo}, flags=("plano",) if cfg.get("plano") else ())
        fp = F.colocar(fp, (-11, -14.16, -54.9), 0, "FO_"); P += fp; SL += F.luces_zona(fp, max_luces=14)
    if cfg.get("eco") is not None:
        s_ = cfg["eco"]; pg = {n: 1 for n in cfg.get("paginas", ())}
        ep = F.resolver2(ZJ["eco"]["parts"], estado=s_, abierta=True, items={"paginas": pg}, flags=("finalb",) if cfg.get("finalb") else (), mostrar=("anillo",) if cfg.get("anillos") else ())
        ep = F.colocar(ep, (-11, -14.16, -96.2), 0, "EC_"); P += ep; SL += F.luces_zona(ep, max_luces=14)
    P += maquetas(cfg, T) + maquetas_b(cfg, T)
    if esc_id in CASTB:
        for (pj, pos, mira) in reparto(esc_id, T):
            if pj not in poses: continue
            yw = yaw_de(pos, mira) if mira else 180.0
            P += F.colocar(poses[pj], tuple(pos), yw, f"A_{pj}_")
    else:
        for (pj, anc) in CAST.get(esc_id, []):
            if pj not in poses: continue
            a = A(anc); pos, _ = pos_actor(esc_id, pj, anc, plano_c, u)
            yw = yaw_de(a["pos"], a["mira"]) if a.get("mira") else 180.0
            P += F.colocar(poses[pj], tuple(pos), yw, f"A_{pj}_")
    for (clave, anc, k_) in GOLEM_CAST.get(esc_id, []):
        a = A(anc); P += F.golem_parts(clave, a["pos"], a["mira"], k_, f"GA_{clave}_")
    sky, L = cielo_luces(cfg)
    L = L + luces_interior(cfg)
    if cfg.get("luz_off") and not cfg.get("sin_lobby1"): SL = SL[: max(0, len(SL) - 3)]
    return P, L + SL, sky
def suelo(cfg):
    if cfg.get("subsuelo") or cfg.get("sin_suelo"): return []
    if cfg.get("suelo") == "agua":
        return [dict(name="env_agua", shape="Block", size=[2400, 0.2, 2400], center=[-170, -2.3, 70], rot=[0, 0, 0], color={0: "#7B746C", 1: "#7E6C5C", 2: "#6FA9B5", 3: "#D49A78", 4: "#27355E", 5: "#6FBFAE"}[cfg.get("muelle", 2)], material="Fabric")]
    if cfg.get("suelo"): return [dict(name="env_suelo", shape="Block", size=[1400, 0.2, 1400], center=[0, cfg["suelo"][0], -300], rot=[0, 0, 0], color=cfg["suelo"][1], material="Fabric")]
    return suelo_a(cfg)
def suelo_a(cfg): return [dict(name="env_suelo", shape="Block", size=[1400, 0.2, 1400], center=[0, -0.12, -300], rot=[0, 0, 0], color=SUELOC[cfg.get("cielo", 0)], material="Slate")]
