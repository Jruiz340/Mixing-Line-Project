#!/usr/bin/env python3
"""Convierte una lista de taps (compas.pulso) en tiempos, longitudes de segmento y coordenadas.
Uso: python3 taps_to_path.py  (corre el ejemplo reducido de la Seccion 15 del informe)
[Inferencia] Los dos rumbos alternados se asumen a +/-45 grados del eje principal (nota de la wiki en
'Storm of Anger': unico nivel con final a 90 grados en vez de 45)."""
import math

def tap_time(compas, pulso, bpm, offset=0.0, pulsos_por_compas=4):
    """compas y pulso empiezan en 1. pulso admite fracciones (1.5 = 'y' del pulso 1)."""
    return offset + ((compas - 1) * pulsos_por_compas + (pulso - 1)) * 60.0 / bpm

def build(taps, bpm, v, dur, offset=0.0, ppc=4):
    ts = [tap_time(c, p, bpm, offset, ppc) for c, p in taps]
    rows, x, y, d, s = [], 0.0, 0.0, 0.0, 1  # s=+1 derecha, -1 izquierda
    prev = 0.0
    for i, t in enumerate(ts):
        dt = t - prev                       # segmento que termina en este tap
        L = v * dt                          # distancia = velocidad x tiempo
        x += s * L * math.sin(math.radians(45)); y += L * math.cos(math.radians(45)); d += L
        rows.append((i + 1, taps[i], round(t, 3), round(dt, 3), round(L, 2), round(100 * t / dur, 1), round(x, 2), round(y, 2), 'D' if s > 0 else 'I'))
        s = -s; prev = t
    return rows

if __name__ == '__main__':
    BPM, V, DUR = 120, 6.0, 16.0        # 8 compases a 120 BPM = 16 s; la linea arranca en el compas 1 pulso 1 (t=0)
    taps = ([(1,3),(2,1),(2,3)] +                                        # intro: cada 2 pulsos (la linea ya arranca en 1.1)
            [(c,p) for c in (3,4) for p in (1,2,3,4)] +                   # estrofa: cada pulso
            [(5,1),(5,2),(5,3),(5,4)] + [(6,p/2+0.5) for p in range(1,9)] # build: pulsos y luego corcheas
            + [(7,1),(7,2),(7,3),(7,4),(8,1),(8,2)])                      # drop y nota final
    print('n | compas.pulso | t(s) | dt(s) | segmento(u) | % | x | y | giro')
    for r in build(taps, BPM, V, DUR): print(*r, sep=' | ')
