# Utilidades compartidas de los golems (mismo formato que animales-voxel / novia: Parts, Y arriba, mira a -Z, studs).
import json, os, math
import numpy as np
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"
class Modelo:
    def __init__(s, nombre, nombre_es):
        s.nombre, s.nombre_es, s.P, s.piv, s.par = nombre, nombre_es, [], {}, {}
    def b(s, n, size, c, col, g, mat="Plastic", r=(0, 0, 0), **extra):
        assert not any(p["name"] == n for p in s.P), n
        d = dict(name=n, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in c], rot=[round(float(v), 2) for v in r],
                 color=col, material=mat, group=g); d.update(extra); s.P.append(d); return d
    def top(s, x, z, grupos=None, por_defecto=0.0):
        """altura de la cara superior más alta bajo (x, z) (cajas sin girar)."""
        t = por_defecto
        for p in s.P:
            if grupos and p["group"] not in grupos: continue
            if any(abs(v) > 1 for v in p["rot"]): continue
            c, z_ = p["center"], p["size"]
            if abs(c[0] - x) < z_[0]/2 and abs(c[2] - z) < z_[2]/2: t = max(t, c[1] + z_[1]/2)
        return t
    def grupo_local(s, pre, g, origen, yaw=0, pitch=0, roll=0, esc=1.0):
        """devuelve una función f(nombre, size, centro_local, color, mat, r_local) que coloca piezas en un marco girado."""
        Rb = R(0, yaw, 0) @ R(pitch, 0, roll); t = np.array(origen, float)
        def f(n, size, cen, col, mat="Plastic", r=(0, 0, 0), **extra):
            cw = t + Rb @ (np.array(cen, float)*esc); Rw = Rb @ R(*r)
            return s.b(f"{pre}_{n}", tuple(v*esc for v in size), tuple(cw), col, g, mat, r=euler(Rw), **extra)
        return f
    def guardar(s, back_height=0.0, extra=None):
        os.makedirs(f"{RAIZ}/modelo", exist_ok=True)
        pts = np.vstack([np.array([np.array(p["center"]) - np.array(p["size"])/2, np.array(p["center"]) + np.array(p["size"])/2]) for p in s.P])
        lo, hi = pts.min(0), pts.max(0); tot = [round(float(v), 3) for v in hi - lo]
        d = dict(nombre=s.nombre, nombre_es=s.nombre_es, rig=2, rideable=False, backHeight=back_height, totalSize=tot, blocks=len(s.P),
                 pivots=s.piv, parents=s.par, parts=s.P, zona="lobby", tipo="golem")
        if hasattr(s, 'crit'): d['criaturas'] = s.crit
        if extra: d.update(extra)
        json.dump(d, open(f"{RAIZ}/modelo/mentor_{s.nombre}.json", "w"), indent=1, ensure_ascii=False)
        f = lambda v: ",".join(("%g" % x) for x in v)
        L = [f"{p['name']} | {f(p['size'])} | {f(p['center'])} | {f(p['rot'])} | {p['color']} | {p['material']} | {p['group']}" for p in s.P]
        L += [f"back height = {back_height}", f"total size = {f(tot)}"]
        open(f"{RAIZ}/modelo/mentor_{s.nombre}.txt", "w").write("\n".join(L) + "\n")
        print(s.nombre, len(s.P), "piezas, tamaño", tot, "min", lo.round(2))
        return d
def R(rx, ry, rz):
    a, b_, c = (math.radians(v) for v in (rx, ry, rz))
    Rx = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    Ry = np.array([[math.cos(b_), 0, math.sin(b_)], [0, 1, 0], [-math.sin(b_), 0, math.cos(b_)]])
    Rz = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
    return Rx @ Ry @ Rz
def euler(M):
    if abs(M[0, 2]) > 0.99999:     # bloqueo de cardán (ry = ±90): fija rx=0 y resuelve rz
        b_ = math.copysign(math.pi/2, M[0, 2]); a = 0.0; c = math.atan2(M[1, 0], M[1, 1])
        return tuple(round(math.degrees(v), 2) for v in (a, b_, c))
    b_ = math.asin(max(-1, min(1, M[0, 2]))); c = math.atan2(-M[0, 1], M[0, 0]); a = math.atan2(-M[1, 2], M[2, 2])
    return tuple(round(math.degrees(v), 2) for v in (a, b_, c))
