# Trazas de muestra (SÓLO para los renders): 4 líneas de una ronda a medias en la rejilla 24x24 (mismas reglas que DueloLogica).
# celda (i, j): i -> +X, j -> +Z. Direcciones: 0 = +X (este), 1 = +Z (hacia la plaza), 2 = -X, 3 = -Z.
CEL, N, HALF, EY = 2.5, 24, 30.0, 1.0
DIRS = [(1, 0), (0, 1), (-1, 0), (0, -1)]
INICIOS = [((3, 3), 0), ((20, 3), 1), ((20, 20), 2), ((3, 20), 3)]
COLORES = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C"]          # granate, azul pizarra, verde oliva, ciruela (el oro queda reservado al giro dorado)
CLAROS = ["#E07A62", "#86B2DA", "#A6CC78", "#C9A0DE"]
NOMBRE_COLOR = ["granate", "azul", "verde", "ciruela"]
FORMAS = ["rombo", "circulo", "triangulo", "cuadrado"]
def centro(i, j, y=EY): return (-HALF + CEL*(i + 0.5), y, -HALF + CEL*(j + 0.5))
# movimientos por tiempo (letra = dirección): E S W N
RUTAS = ["EEEEEESSSSSEEEEESS", "SSSSSWWWSSSSSSWWWW", "WWWWNNNWWWWWNNNNWW", "NNNNNNEEEENNEEENNN"]
GIRO_DORADO = {0: [6, 11, 16], 1: [5, 8, 14], 2: [4, 7, 12], 3: [6, 10, 13]}   # índices de tramo dorados (giro a tiempo)
NOTAS = [(12, 5), (5, 9), (18, 17)]
def simular(n_tiempos=None, choque_p4=False):
    """devuelve [{celdas:[(i,j)...], dorados:set(idx), dir, vivo}] ; choque_p4 alarga P4 hasta chocar con el rastro de P1"""
    D = {"E": 0, "S": 1, "W": 2, "N": 3}
    ocup = {}; out = []
    for k, ((i, j), d0) in enumerate(INICIOS):
        out.append(dict(celdas=[(i, j)], dorados=set(GIRO_DORADO[k]), dir=d0, vivo=True)); ocup[(i, j)] = k
    rutas = [list(r) for r in RUTAS]
    if choque_p4: rutas = [r + ["S", "E", "E", "E"][:0] for r in rutas]; rutas[3] += ["N"]*1
    n = n_tiempos or max(len(r) for r in rutas)
    for t in range(n):
        for k, L in enumerate(out):
            if not L["vivo"] or t >= len(rutas[k]): continue
            d = D[rutas[k][t]]; i, j = L["celdas"][-1]; di, dj = DIRS[d]; c = (i + di, j + dj)
            if c in ocup or not (0 <= c[0] < N and 0 <= c[1] < N): L["vivo"] = False; L["choque"] = c; continue
            L["celdas"].append(c); L["dir"] = d; ocup[c] = k
    return out
if __name__ == "__main__":
    for k, L in enumerate(simular()): print(k, L["vivo"], L["celdas"][-1], len(L["celdas"]))
    for k, L in enumerate(simular(choque_p4=True)): print(k, L["vivo"], L.get("choque"), L["celdas"][-1])
