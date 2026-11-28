# LUCERO · la novia con nombre. NO se rediseña: `lucero` = copia exacta del modelo novia (para poder tener sus clips de historia);
# `lucero_muda` = misma figura tras el dedo de fieltro de Sordina: un parche de fieltro gris sobre los labios y sus mariquitas del pelo en gris (Pinta conserva el rojo).
import json, copy
from sl import *
NOVIA = "/workspace/mixing-line-v4/personaje-novia/modelo/animal_novia.json"
GRIS = {"#C8372D": "#8A8680", "#D9473B": "#9C9892"}

def _base(nombre):
    d = json.load(open(NOVIA)); M = nuevo(nombre)
    M.P = copy.deepcopy(d["parts"]); M.piv = {k: v for k, v in d["pivots"].items()}; M.par = dict(d["parents"])
    return M

PERS = dict(tempo=1.0, energia=0.6, marcha="ligera", saludo="timido", feliz="saltito", idle="tocar_afro")
@golem(13, "lucero", "Lucero", "Lobby", "novia",
       "la novia de siempre (chica afro de unos veinte años con un afro grande y mariquitas orbitando) con nombre y papel; modelo idéntico al de PersonajeNovia",
       "valiente por encima de lo que cree, tímida cuando la miran de frente, curiosa y de pocas palabras; toca su afro cuando piensa", "afro con mariquitas y la compañera Pinta a su lado", PERS)
def lucero():
    return _base("lucero"), dict(origen="novia")

@golem(14, "lucero_muda", "Lucero (sin voz)", "Acto IV · El Foso", "novia",
       "Lucero tras el dedo de fieltro de Sordina: parche de fieltro gris sobre los labios con dos puntadas, mariquitas del pelo desteñidas en gris; Pinta sigue roja",
       "muda: gestos, tarareo y el zumbido de Pinta; escucha más que nunca", "labios sellados con fieltro y mariquitas grises", dict(PERS, energia=0.4, feliz="contenida"))
def lucero_muda():
    M = _base("lucero_muda")
    for p in M.P:
        if p["group"] in ("bug1", "bug2", "bug3", "bugHair") and p["color"] in GRIS:
            p["color"] = GRIS[p["color"]]; p.pop("reflectance", None)
    M.b("fieltro_labios", (0.4, 0.22, 0.05), (0, 2.84, -0.575), "#7A746E", "head", "Fabric"); M.b("fieltro_borde", (0.46, 0.05, 0.05), (0, 2.96, -0.572), "#5E5953", "head", "Fabric"); M.b("fieltro_borde_b", (0.46, 0.05, 0.05), (0, 2.72, -0.572), "#5E5953", "head", "Fabric")
    for i in range(3): M.b(f"puntada{i+1}", (0.025, 0.2, 0.03), (-0.12 + 0.12*i, 2.84, -0.605), "#3A2F2A", "head", "Plastic")
    return M, dict(origen="novia", muda=True)
