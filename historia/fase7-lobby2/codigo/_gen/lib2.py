# Utilidades comunes de los generadores del Lobby 2.
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *
def E6(*specs):
    """est por estado 0..5 (= actos completos): cada spec = '#hex'/clave | (color, material) | None (=igual al anterior)."""
    out, last = [], None
    for i in range(6):
        sp = specs[i] if i < len(specs) else None
        if sp is None: sp = last
        last = sp
        out.append({} if sp is None else (dict(c=sp[0], m=sp[1]) if isinstance(sp, tuple) else dict(c=sp)))
    return out
def E2(a, b):
    """est por item 0 (apagado) / 1 (encendido)."""
    f = lambda sp: dict(c=sp[0], m=sp[1]) if isinstance(sp, tuple) else dict(c=sp)
    return [f(a), f(b)]
def pol(r, th): return (r*math.sin(math.radians(th)), r*math.cos(math.radians(th)))   # th desde +Z hacia +X
