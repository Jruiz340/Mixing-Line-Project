# Fuente ÚNICA de las cámaras de C00–C09 (Fase 8). Se escribe en segundos (atados al índice de clips) y se compila a golpes (formato 12.4).
# Genera roblox/EscenasData.lua. Los planos nuevos usan el vocabulario de la biblia 12.4: PG PM PP CONTRA PICADO DOLLY ORBITA PAN RESPIRO.
import math, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mundo as M
RAIZ = "/workspace/mixing-line-v5/escenas-b"
PLANOS = {   # defaults de 12.4: dist = horizontal, alto = altura de la cámara sobre el ancla, dy = altura del punto mirado sobre el ancla
    "PG":      dict(dist=75, alto=25, dy=0,  fov=60),
    "PM":      dict(dist=12, alto=4.25, dy=4.25, fov=45),
    "PP":      dict(dist=5,  alto=3.5, dy=3.5, fov=36),
    "CONTRA":  dict(dist=14, alto=0.5, dy=8,  fov=50, roll=0),
    "PICADO":  dict(dist=12, alto=14, dy=0,   fov=50),
    "DOLLY":   dict(dist=22, alto=5,  dy=5,   fov=50),
    "ORBITA":  dict(dist=11, alto=4,  dy=4,   fov=45),
    "PAN":     dict(dist=40, alto=8,  dy=4,   fov=50),
    "RESPIRO": dict(dist=12, alto=4.25, dy=4.25, fov=45),
}
# ---------- anclas propias (PROPUESTA: coordenadas de mundo; el lobby real ya tiene la fuente, el cerezo y el cañón: pasar sus posiciones) ----------
def mir(p): return M.amundo("mirador", p)
CAB_A = (30.0, 66.0, -240.0); CAB_B = (-30.0, 8.0, 40.0)         # cable: estación del cañón -> estación de la plaza
def cable(u): return tuple(round(a + (b - a)*u, 3) for a, b in zip(CAB_A, CAB_B))
PUNTOS = {
    "Esc_Fuente":            dict(pos=(-22, 0, 28), desc="centro de la fuente de la plaza (maqueta)"),
    "Esc_Lucero_Fuente":     dict(pos=(-22, 1.8, 35.2), mira=(-22, 0, 60), desc="Lucero sentada en el borde de la fuente (C01)"),
    "Esc_Pinta_Fuente":      dict(pos=(-20.0, 7.0, 35.0), mira=(-20, 7.0, 60), desc="Pinta flotando junto a Lucero (C01)"),
    "Esc_Linea_Entra":       dict(pos=(-72, 2.5, 30), mira=(-22, 2.5, 30), desc="por aquí entra la línea (C01)"),
    "Esc_Lucero_C02":        dict(pos=(6, 0, 16), mira=(0, 3, -3.6), desc="Lucero frente al Escenario mirando la concha (C02)"),
    "Esc_PG_Teclado":        dict(pos=(0, 24, 16), mira=(0, 2, 60), fov=60, desc="PG de la plaza hacia el Gran Teclado (la Camara_PG_Teclado real cae dentro del Escenario con la composición actual)"),
    "Esc_Sordina_Manos":     dict(pos=(-23.4, 9.1, -7.2), mira=(-23.4, 9.1, -30), desc="manos de Sordina tirando de la cuerda del telón (C00, PP)"),
    "Esc_Sordina_Telon":     dict(pos=(-26, 2.6, -2.5), mira=(-26, 2.6, -30), desc="Sordina de espaldas junto a la cuerda del telón (C00)"),
    "Esc_Cerezo":            dict(pos=(-34, 0, 38), desc="el cerezo junto a la fuente (maqueta)"),
    "Esc_Lucero_Cerezo":     dict(pos=(-25.5, 0, 42), mira=(-32, 3.5, 38), desc="Lucero frente al cerezo (C05)"),
    "Esc_Golem_Cerezo":      dict(pos=(-30.5, 0, 34), mira=(-25, 3, 42), desc="el Golem del Cerezo en la plaza (C05)"),
    "Esc_Mano_Duo":          dict(pos=(-25.5, 3.6, 42), mira=(-32, 3.6, 38), desc="mano de Lucero e hilo de la línea (C05)"),
    "Esc_Lucero_Plaza":      dict(pos=(4, 0, 24), mira=(0, 3, 70), desc="Lucero en la plaza, con la mano en el afro (C07)"),
    "Esc_Pinta_Plaza":       dict(pos=(6.5, 4.2, 24.5), mira=(0, 4.2, 70), desc="Pinta flotando junto a Lucero (C07)"),
    "Esc_Espiral_Ini":       dict(pos=mir((9, -30, 0)), desc="pie de la espiral de la Torre del Ritmo (C06)"),
    "Esc_Espiral_Fin":       dict(pos=mir((-5, 0.15, 5.2)), desc="escotilla de la cima (C06)"),
    "Esc_Lucero_C03":        dict(pos=(14, 0, 34), mira=(51, 3, 51), desc="Lucero en la plaza mirando hacia la primera tecla (C03)"),
    "Esc_Pinta_Cerezo":      dict(pos=(-23.4, 4.4, 42.6), mira=(-32, 4.4, 38), desc="Pinta junto a Lucero en el cerezo (C05)"),
    "Esc_Pinta_Cima":        dict(pos=mir((-3.2, 4.4, 3.0)), mira=mir((0, 4.4, -30)), desc="Pinta flotando junto a Lucero en la cima (C06)"),
    "Esc_Raso_Plaza":        dict(pos=(-14, 0, 44), mira=(-14, 3, 36), desc="el Mudo Raso cubre un farol con un trapo (C07)"),
    "Esc_Plomo_Plaza":       dict(pos=(16, 0, 40), mira=(16, 2, 34), desc="el Mudo Plomo tapa un banco (C07)"),
    "Esc_Cable_A":           dict(pos=CAB_A, desc="estación del cañón (extremo alto del cable)"),
    "Esc_Cable_B":           dict(pos=CAB_B, desc="estación de la plaza (extremo bajo del cable)"),
    "Esc_Cable_U45":         dict(pos=cable(0.45), desc="cable a 45 %"),
    "Esc_Cable_U70":         dict(pos=cable(0.70), desc="cable a 70 %"),
    "Esc_Cable_U90":         dict(pos=cable(0.90), desc="cable a 90 %"),
    "Esc_Tarabita_Canon":    dict(pos=(30, 66.1, -234), mira=(30 - 14, 66.1, -234 + 38), desc="Doña Tarabita en la estación del cañón, manivela (C08)"),
    "Esc_Tarabita_Plaza":    dict(pos=(-30, 8.0, 36), mira=(-10, 8.0, 56), desc="Doña Tarabita en la estación de la plaza (C09)"),
    "Esc_Compas_Plaza":      dict(pos=(-14, 0, 52), mira=(-30, 4, 38), desc="el Golem del Compás espera la cabina (C09)"),
    "Esc_Cabina_Llegada":    dict(pos=(-30, 8.0, 40), desc="donde frena la cabina (C09)"),
}
for k, v in PUNTOS.items(): v["pos"] = tuple(round(float(a), 3) for a in v["pos"]); v["mira"] = tuple(round(float(a), 3) for a in v["mira"]) if v.get("mira") else None
# ---------- escenas ----------
def P(s, plano, sujeto=None, cam=None, ata=None, **kw):
    d = dict(s=s, plano=plano); 
    if sujeto: d["sujeto"] = sujeto
    if cam: d["cam"] = cam
    if ata: d["ata"] = ata
    d.update(kw); return d
def ev(valor, kind="camara"): return dict(ev=kind, valor=valor)
def cl(pj, clip): return dict(pj=pj, clip=clip)
E = "escenario:"; T = "teclado:"; MI = "mirador:"
ESC = [
 dict(id="C00", dur=30, bpm=120, mundo=dict(escenario=5, teclas=25, vivos="escenario", calderon=0.0, cielo=3, luz=3),
  titulo="Apertura: «La nota última»",
  planos=[
   P(0,  "PG", cam=E+"Camara_PG_Escenario", ata=cl("batuta", "dirigir_acorde_final"), nota="PG del Gran Teatro lleno"),
   P(4,  "DOLLY", "PuntoNPC_Batuta", dolly=(70, 26), dy=6, alto=15, fov=52, nota="DOLLY hacia la Directora"),
   P(8,  "PM", "PuntoNPC_Batuta", dist=13, dy=7, alto=14, az=-12, ata=cl("batuta", "acorde_sostenido"), nota="PM de su batuta"),
   P(10, "PICADO", "Esc_Sordina_Telon", dist=10, alto=22, dy=5, az=0, ata=cl("sordina", "bajar_telon_a_medias"), nota="PICADO del telonero junto a la cuerda"),
   P(14, "PP", "Esc_Sordina_Manos", dist=6, alto=0.4, dy=0, az=25, fov=36, ata=ev("acorde_no_se_apaga", "sonido"), nota="PP de sus manos temblando"),
   P(16, "PM", "PuntoNPC_Batuta", dist=13, dy=7, alto=14, az=12, ata=cl("batuta", "no_se_apaga"), nota="ella, extrañada: el acorde sigue"),
   P(20, "PG", cam=E+"Camara_Lateral", ata=ev("golems_a_piedra", "vfx"), mundo=dict(vivos="piedra_en_orden"), nota="los 25 golems se vuelven piedra, en orden de teclas"),
   P(26, "CONTRA", "Calderon_Punto", dist=130, alto=-62, dy=0, az=35, fov=55, mundo=dict(calderon=1.0), ata=ev("calderon_baja"), nota="CONTRA del Calderón bajando como un arco gris"),
  ]),
 dict(id="C01", dur=25, bpm=120, mundo=dict(escenario=0, teclas=0, vivos="piedra", calderon=1.0, cielo=0, luz=0, maquetas=["fuente"]),
  titulo="La plaza gris",
  planos=[
   P(0,  "PG", cam=E+"Camara_Plaza_Niebla", ata=ev("pg_plaza_gris"), fov=62, nota="PG de la plaza gris; el Calderón enorme arriba"),
   P(4,  "PM", "Esc_Lucero_Fuente", dist=11, dy=3.2, alto=3.6, az=-25, ata=ev("pm_lucero_fuente"), nota="PM de Lucero sentada en el borde de la fuente"),
   P(8,  "PP", "Esc_Lucero_Fuente", dist=5, dy=3.8, alto=4.2, az=-35, fov=36, ata=ev("pp_pinta_en_la_mano"), nota="PP de Pinta posándose en su mano"),
   P(11, "PM", "Esc_Lucero_Fuente", dist=12, dy=4.4, alto=4.6, az=-30, pan=dict(a="Esc_Linea_Entra", k=0.35), ata=ev("la_linea_entra"), nota="la línea entra por un lado"),
   P(18, "DOLLY", "Esc_Lucero_Fuente", dolly=(13, 5.5), dy=4.6, alto=4.6, az=-30, fov=42, ata=ev("dolly_in_lucero"), nota="DOLLY-IN en Lucero"),
  ]),
 dict(id="C02", dur=20, bpm=150, mundo=dict(escenario=0, teclas=0, vivos="piedra", calderon=1.0, cielo=0, luz=0, concha="cerrar_la_concha"),
  titulo="«Chisss.»",
  planos=[
   P(0,   "PG", cam=E+"Camara_PG_Escenario", ata=ev("pg_escenario_apagado"), nota="PG del Escenario apagado"),
   P(2.0, "PICADO", cam=E+"Camara_Picado_Concha", ata=ev("picado_concha"), nota="PICADO a la concha polvorienta"),
   P(3.6, "PM", cam=E+"Camara_PM_Concha", ata=cl("concha", "asomar_de_la_concha"), mundo=dict(concha="asomar_de_la_concha"), nota="PM al abrirse"),
   P(6.8, "PP", cam=E+"Camara_PP_Libreto", fov=36, ata=ev("pp_mano_con_tinta"), mundo=dict(concha="chisss"), nota="PP de la mano manchada de tinta con el libreto"),
   P(9.6, "PM", "PuntoNPC_Concha", dist=11, dy=7.2, alto=7, az=22, ata=cl("concha", "idle_mirar"), mundo=dict(concha="idle_mirar"), nota="PM: mira a Lucero"),
   P(16.8, "PG", cam=E+"Camara_PG_Escenario", ata=cl("concha", "cerrar_la_concha"), mundo=dict(concha="cerrar_la_concha"), nota="PG final: cierra la concha"),
  ]),
 dict(id="C03", dur=25, bpm=120, mundo=dict(escenario=0, teclas=0, vivos="piedra", calderon=1.0, cielo=0, luz=0, concha="idle", compas="vivo"),
  titulo="Primera tecla",
  planos=[
   P(0,  "PG", cam="Esc_PG_Teclado", ata=ev("pg_plaza"), nota="PG de la plaza"),
   P(3,  "PICADO", cam=T+"Camara_Picado_Teclado", ata=ev("picado_gran_teclado"), nota="PICADO al Gran Teclado (25 teclas grises)"),
   P(8,  "PP", cam=T+"Camara_PP_Tecla_1", ata=ev("pp_primera_tecla"), mundo=dict(teclas=1), nota="PP de la primera tecla que se hunde"),
   P(12, "DOLLY", cam=T+"Camara_Dolly_Ini", entre=T+"Camara_Dolly_Fin", ata=ev("dolly_fila"), mundo=dict(teclas=1), nota="DOLLY por la fila de teclas"),
   P(17, "PM", "Esc_Compas_C03", dist=11, dy=4.5, alto=4.5, az=0, ata=ev("babble:compas", "sonido"), mundo=dict(teclas=1), nota="PM del Compás: reverencia y babble"),
   P(20, "PM", "PuntoNPC_Concha", dist=11, dy=7.2, alto=7, az=15, ata=cl("concha", "contar_con_la_mano"), mundo=dict(teclas=1), nota="Concha: «Faltan veinticuatro.»"),
  ]),
 dict(id="C05", dur=25, bpm=120, mundo=dict(escenario=1, teclas=3, vivos="hasta3", calderon=1.0, cielo=1, luz=1, maquetas=["fuente", "cerezo"]),
  titulo="El primer Dúo",
  planos=[
   P(0,  "PG", "Esc_Cerezo", dist=62, alto=24, dy=3, az=30, fov=58, ata=ev("pg_cerezo"), nota="PG del cerezo"),
   P(3,  "ORBITA", "Esc_Lucero_Cerezo", dist=11, alto=4.5, dy=4.2, az=-70, orbita=dict(grados=-70), ata=ev("orbita_lucero_linea"), nota="ÓRBITA lenta alrededor de Lucero y la línea"),
   P(9.5, "PP", "Esc_Mano_Duo", dist=5, alto=4.0, dy=3.6, az=-40, fov=36, ata=ev("pp_mano_y_hilo"), nota="PP de la mano de Lucero y el hilo de la línea"),
   P(14, "CONTRA", "Calderon_Punto", dist=130, alto=-62, dy=0, az=35, fov=55, mundo=dict(grieta=1), ata=ev("picado_cielo"), nota="al cielo: el Calderón se agrieta"),
   P(20, "PM", "Esc_Lucero_Cerezo", dist=12, dy=4.4, alto=4.6, az=-20, nota="PM: Lucero y el cerezo, ya en paz"),
  ]),
 dict(id="C06", dur=30, bpm=120, mundo=dict(escenario=1, teclas=5, vivos="hasta5", calderon=1.0, cielo=1, luz=1, mirador=1),
  titulo="Primer Pulso",
  planos=[
   P(0,  "PICADO", "Esc_Espiral_Ini", sigue=dict(a="Esc_Espiral_Fin"), orbita=dict(grados=220), dist=32, alto=26, dy=0, fov=50, ata=ev("picado_espiral"), nota="subida en PICADO por la espiral de plataformas"),
   P(9,  "PG", "PuntoNPC_Lucero_Llegada", dist=42, alto=15, dy=4, az=180, fov=60, ata=ev("pg_mundo_calderon"), nota="PG de todo el mundo: el Calderón enorme al fondo"),
   P(14, "PP", cam=MI+"Camara_Cartel", ata=ev("pp_cartel"), nota="PP del cartel: «Gran Función de Despedida»"),
   P(20, "CONTRA", "Antena_Punta", dist=16, alto=-24, dy=0, fov=52, roll=-3, ata=ev("contra_linea_pulso"), nota="CONTRA de la línea lanzando un pulso"),
  ]),
 dict(id="C07", dur=15, bpm=150, mundo=dict(escenario=1, teclas=5, vivos="hasta5", calderon=1.0, cielo=0, luz=0, niebla=0.004),
  titulo="Una silueta",
  planos=[
   P(0,   "PG", cam=E+"Camara_Plaza_Niebla", fov=60, nota="PG de la plaza en niebla"),
   P(3.2, "PM", "Esc_Lucero_Plaza", dist=10, dy=4.2, alto=4.4, az=-40, ata=cl("pinta", "asustarse"), nota="PM: Pinta ve la silueta y se esconde en el afro"),
   P(8.4, "CONTRA", "PuntoNPC_Sordina_Lejos", dist=62, alto=0.8, dy=9, roll=3, fov=45, ata=cl("sordina", "apagar"), nota="CONTRA muy lejano: el cono torcido y la capa de telón"),
   P(11.2, "PG", cam=E+"Camara_PG_Escenario", ata=ev("luz_escenario_off", "vfx"), mundo=dict(luz_off=1), nota="se apaga una luz del Escenario"),
  ]),
 dict(id="C08", dur=20, bpm=120, mundo=dict(escenario=1, teclas=5, vivos="hasta5", calderon=1.0, cielo=2, luz=2, maquetas=["canon"]),
  titulo="La cabina",
  planos=[
   P(0,  "PG", "Esc_Tarabita_Canon", dist=70, alto=24, dy=-4, az=30, fov=60, mundo=dict(cabina=0.55), ata=ev("pg_canon"), nota="PG del cañón"),
   P(2,  "PAN", "Esc_Cable_U70", dist=46, alto=10, dy=0, az=90, pan=dict(a="Esc_Cable_U45", k=1.0), fov=50, mundo=dict(cabina=0.55), ata=ev("pan_cable"), nota="PAN lateral siguiendo el cable"),
   P(5,  "PM", "Esc_Cable_U45", dist=15, alto=3, dy=1.5, az=70, mundo=dict(cabina=0.45), ata=ev("cabina_llega_sola", "modelo"), nota="PM de la cabina vacía que llega sola"),
   P(7,  "PP", "Esc_Tarabita_Canon", dist=6, alto=4.4, dy=3.0, az=40, fov=36, mundo=dict(cabina=0.3), ata=ev("pp_tarabita_manivela"), nota="PP de Tarabita girando la manivela"),
   P(9,  "PM", "Esc_Tarabita_Canon", dist=12, alto=5.6, dy=5.0, az=30, mundo=dict(cabina=0.2), ata=cl("tarabita", "llamar_a_montar"), nota="PM: «¡Móntate, mija, que el cable aguanta!»"),
   P(13, "RESPIRO", "Esc_Tarabita_Canon", dist=27, alto=6.0, dy=5.4, az=28, ata=cl("tarabita", "escuchar_el_cable"), mundo=dict(cabina=0.2), nota="RESPIRO: «Del otro lado se oye algo»"),
  ]),
 dict(id="C09", dur=25, bpm=120, mundo=dict(escenario=1, teclas=10, vivos="hasta10", calderon=1.0, cielo=2, luz=2, maquetas=["canon"], cabina=0.45, golems_cabina=10),
  titulo="Cabina llena",
  planos=[
   P(0,  "PG", "Calderon_Punto", dist=125, alto=-68, dy=-4, fov=60, mundo=dict(cabina=0.50), ata=ev("pg_cielo"), nota="PG del cielo: la cabina cruza el arco del Calderón"),
   P(8,  "PM", "Esc_Cable_U90", dist=16, alto=2, dy=2, az=65, sigue=dict(a="Esc_Cabina_Llegada"), mundo=dict(cabina=0.90), ata=ev("pm_cabina_10_golems"), nota="PM de la cabina con los 10 golems asomados"),
   P(12, "DOLLY", "Esc_Compas_Plaza", dolly=(17, 6), dy=5, alto=5, az=30, fov=46, mundo=dict(cabina=0.99), ata=ev("dolly_in_compas"), nota="llegada: DOLLY-IN al Compás"),
   P(18, "PM", "Esc_Tarabita_Plaza", dist=13, dy=8, alto=7.5, az=25, mundo=dict(cabina=0.99), ata=cl("tarabita", "presentar_cabina"), nota="Tarabita: «Vean pues.»"),
  ]),
]
# anclas propias extra de C03 (el Compás sale de la sala del piano hacia la plaza)
PUNTOS["Esc_Compas_C03"] = dict(pos=(40, 0, 42), mira=(30, 3, 58), desc="el Golem del Compás sale de su sala y hace la reverencia (C03)")
for k in ("Esc_Compas_C03",):
    v = PUNTOS[k]; v["pos"] = tuple(float(a) for a in v["pos"]); v["mira"] = tuple(float(a) for a in v["mira"])
# ---------- plantilla de despertar (C04): 25 variantes por datos ----------
C04 = dict(id="C04", dur=14, bpm=150, titulo="Despertar de golem (plantilla)",
  planos=[
   P(0,   "PG", "{lugar}", dist=60, alto=22, dy=3, az=25, fov=58, ata=ev("pg_lugar"), nota="(1) PG del lugar con el golem de piedra"),
   P(1.6, "{tipo2}", "{lugar}", dolly=(16, 8), ata=ev("contra_cara"), nota="(2) PICADO/CONTRA lento hacia su cara"),
   P(3.2, "PM", "{lugar}", dist=11, ata=cl("golem:{golem}", "despertar_historia"), shake=dict(t=0, amp=0.15, dur=0.3), nota="(3) PM: abre los ojos y hace su clip de despertar"),
   P(11.2, "PM", "{tecla}", dist=12, shake=dict(t=0, amp=0.15, dur=0.3), ata=ev("corte_tecla"), nota="(4) CORTE en el golpe: su tecla se hunde y suena su nota"),
  ])

# ---- datos por golem para la plantilla C04 (se rellenan desde los modelos de golem: altura) ----
import json as _j
_QA = "/workspace/mixing-line-v5/animaciones-mentores/modelo_qa"
_ZT = _j.load(open("/workspace/mixing-line-v5/lobby-teclado-escenario/modelo/zona_teclado.json"))
def _altura(clave):
    d = _j.load(open(f"{_QA}/golem_{clave}__despertar_historia__4.json")); return max(p["center"][1] + p["size"][1]/2 for p in d["parts"])
_H = {t["golem"]: _altura(t["golem"]) for t in _ZT["teclas"]}
_MED = sorted(_H.values())[len(_H)//2]
DESPERTAR = {t["golem"]: dict(cap=t["n"], golem=t["golem"], lugar="teclado:Golem_" + t["golem"], tecla="teclado:Nota_%02d" % t["n"], altura=round(_H[t["golem"]], 2),
                              tipo2=("CONTRA" if _H[t["golem"]] >= _MED else "PICADO"), dyPM=round(0.62*_H[t["golem"]], 2), ancla="Golem_" + t["golem"]) for t in _ZT["teclas"]}

# =====================================================================================================
# FASE 9 · C10–C20 + FB (Final B).  Mismas reglas y mismo compilador que la Fase 8.
# Prefijos de zona nuevos: muelle:, foso:, eco:, calderon:.  Anclas Esc_* = PROPUESTA (el lobby real no las trae).
# =====================================================================================================
MU = "muelle:"; FO = "foso:"; EC = "eco:"; CA = "calderon:"
_B = dict(
  Esc_Sordina_C13_Ini  = dict(pos=(6, 0.2, 52), mira=(0, 0.2, 12),   desc="Sordina entra deslizándose por la plaza (C13)"),
  Esc_Sordina_C13_Alto = dict(pos=(0, 0.2, 9.0), mira=(0, 0.2, -30), desc="Sordina se detiene frente a Lucero (C13)"),
  Esc_Sordina_C13_Fin  = dict(pos=(-8, 0.2, 40), mira=(-8, 0.2, 80), desc="Sordina se aleja (C13)"),
  Esc_Pinta_C13        = dict(pos=(5.0, 9.6, 4.8), mira=(5.0, 9.6, 30), desc="Pinta junto a Lucero (C13)"),
  Esc_Sordina_Telon    = dict(pos=(-26, 2.6, -2.5), mira=(-26, 2.6, -30), desc="Sordina baja el telón despacio, recuerdo (C11)"),
  Esc_Lucero_C14       = dict(pos=(0.5, 2.6, -3.5), mira=(-11, 2.6, -9.5), desc="Lucero muda mira a Cantera (C14)"),
  Esc_Lucero_C16       = dict(pos=(-9.8, -14.2, -45.2), mira=(-3.8, -14.2, -43.9), desc="Lucero en la galería del Foso, frente a Cantera (C16)"),
  Esc_Pinta_C16        = dict(pos=(-9.0, -8.2, -48.2), mira=(-3.8, -8.2, -43.9), desc="Pinta zumbando junto a Lucero (C16)"),
  Esc_Cantera_Eco      = dict(pos=(-7.4, -13.3, -134.7), mira=(-11, -11.2, -139.2), desc="Cantera junto a Lucero en el estrado del Eco (C15)"),
  Esc_Golem_Ruinas_Eco = dict(pos=(-11, -14.2, -112.0), mira=(-11, -12.0, -96.0), desc="el Golem de las Ruinas guía el Eco (C15)"),
  Esc_Lucero_C17       = dict(pos=(-3.0, 0, 14.0), mira=(0, 0, 60), desc="Lucero ante la fila de 25 golems (C17)"),
  Esc_Pinta_C17        = dict(pos=(-1.2, 8.0, 14.4), mira=(0, 8.0, 60), desc="Pinta sobre el hombro de Lucero (C17)"),
  Esc_Tarabita_C17     = dict(pos=(-14, 0, 15.0), mira=(0, 0, 60), desc="Tarabita (C17)"),
  Esc_Diapason_C17     = dict(pos=(-9, 0, 14.0), mira=(0, 0, 60), desc="Diapasón (C17)"),
  Esc_Cantera_C17      = dict(pos=(3.5, 0, 14.0), mira=(0, 0, 60), desc="Cantera (C17)"),
  Esc_Barlovento_C17   = dict(pos=(9, 0, 14.0), mira=(0, 0, 60), desc="Barlovento (C17)"),
  Esc_PG_Teclado       = dict(pos=(0, 20, 6), mira=(0, 3, 50), desc="PG del teclado de 25 golems desde la plaza (C17) — la real Camara_PG_Teclado cae dentro del Escenario"),
  Esc_Dolly25_Ini      = dict(pos=(40, 7.0, 14), mira=(28, 3.5, 46), desc="inicio del dolly de las 25 teclas (C17)"),
  Esc_Dolly25_Fin      = dict(pos=(-40, 7.0, 14), mira=(-28, 3.5, 46), desc="final del dolly de las 25 teclas (C17)"),
  Esc_Sordina_C18      = dict(pos=(0, 2.6, 6.0), mira=(0, 2.6, -20), desc="Sordina frente a Lucero en el interior del Calderón (C18)"),
  Esc_Lucero_C18       = dict(pos=(0, 2.6, -6.0), mira=(0, 2.6, 30), desc="Lucero muda ante Sordina (C18)"),
  Esc_Luz_C18          = dict(pos=(2.2, 12.0, 3.7), mira=(0, 12.0, 30), desc="la luz que Sordina no logra apagar, bajo la copa del apagavelas (C18)"),
  Esc_PG_Interior      = dict(pos=(0, 13, 36), mira=(0, 5, -10), desc="PG del interior del Calderón desde el patio (C18/C19)"),
  Esc_Linea_Ini        = dict(pos=(36, 3.0, 34), desc="la línea nace al fondo de la plaza (C18)"),
  Esc_Linea_Fin        = dict(pos=(2.5, 3.0, -4.5), desc="la línea llega a Lucero (C18)"),
  Esc_Lucero_C19       = dict(pos=(0, 2.6, -9.0), mira=(0, 2.6, 30), desc="Lucero canta la última nota (C19)"),
  Esc_Sordina_C19      = dict(pos=(-7, 2.6, -2.0), mira=(0, 2.6, -19), desc="Sordina de pie ante la estatua de Batuta (C19)"),
  Esc_Pinta_C19        = dict(pos=(5.0, 9.6, -8.4), mira=(5.0, 9.6, 30), desc="Pinta junto a Lucero (C19)"),
  Esc_Silueta          = dict(pos=(0, 56, -85), desc="silueta dorada de la Directora en el arco del Calderón (C17)"),
  Esc_Lucero_C20       = dict(pos=(3.6, 2.6, -14.0), mira=(0, 3.5, -19), desc="Lucero recibe la batuta de Batuta (C20)"),
  Esc_Pinta_C20        = dict(pos=(7.0, 9.6, -13.6), mira=(0, 9.6, -19), desc="Pinta junto a Lucero (C20)"),
  Esc_G20_Centro       = dict(pos=(0, 0, 26.0), mira=(0, 0, 70), desc="centro del grupo que mira al cielo (C20)"),
  Esc_G20_Tarabita     = dict(pos=(-9, 0, 24.0), mira=(0, 0, 70), desc="Tarabita en el grupo (C20)"),
  Esc_G20_Diapason     = dict(pos=(-4.5, 0, 26.0), mira=(0, 0, 70), desc="Diapasón en el grupo (C20)"),
  Esc_G20_Lucero       = dict(pos=(0, 0, 27.0), mira=(0, 0, 70), desc="Lucero en el grupo (C20)"),
  Esc_G20_Pinta        = dict(pos=(2.6, 8.0, 27.4), mira=(0, 8.0, 70), desc="Pinta en el grupo (C20)"),
  Esc_G20_Cantera      = dict(pos=(4.5, 0, 26.0), mira=(0, 0, 70), desc="Cantera en el grupo (C20)"),
  Esc_G20_Barlovento   = dict(pos=(9, 0, 24.0), mira=(0, 0, 70), desc="Barlovento en el grupo (C20)"),
  Esc_Sordina_FB       = dict(pos=(0, 2.6, -13.0), mira=(0, 2.6, -40), desc="Sordina dirige el silencio desde el podio (FB)"),
  Esc_Baton_FB         = dict(pos=(0, 3.5, -16.0), desc="punto donde Batuta tiende la batuta a Sordina (FB)"),
)
for _g in ("Tarabita", "Diapason", "Lucero", "Cantera", "Barlovento"):      # el grupo vuelve a mirar al Escenario en FB (aplauso)
    _B["Esc_GF_" + _g] = dict(pos=_B["Esc_G20_" + _g]["pos"], mira=(_B["Esc_G20_" + _g]["pos"][0], 0, -30), desc=_g + " aplaude mirando al Escenario (FB)")
_B["Esc_GF_Pinta"] = dict(pos=_B["Esc_G20_Pinta"]["pos"], mira=(2.6, 8.0, -30), desc="Pinta aplaude (FB)")
for k, v in _B.items(): v["pos"] = tuple(round(float(a), 3) for a in v["pos"]); v["mira"] = tuple(round(float(a), 3) for a in v["mira"]) if v.get("mira") else None
PUNTOS.update(_B)

_LA = dict(escenario=5, teclas=25, vivos="hasta25", calderon=0.0, cielo=3, luz=3)
ESC_B = [
 dict(id="C10", dur=20, bpm=150, mundo=dict(sin_lobby1=1, muelle=2, boyas=(1, 2, 3), cielo=2, luz=2, suelo="agua"), titulo="La corchea del mar",
  planos=[
   P(0,   "PG", cam=MU+"Camara_PG_Muelle", ata=ev("pg_mar_quieto"), nota="PG del lago quieto"),
   P(2,   "CONTRA", cam=MU+"Camara_Contra_Muelle", ata=ev("contra_capitana_proa"), nota="CONTRA de la Capitana en la proa"),
   P(7.6, "PP", MU+"PuntoNPC_Diapason_Proa", dist=8.5, alto=2.4, dy=2.0, az=55, fov=40, ata=ev("pp_diapason_bota"), nota="PP: golpea la bota con el diapasón"),
   P(9.2, "PICADO", cam=MU+"Camara_Picado_Muelle", mundo=dict(anillos=1), ata=ev("anillos_vibracion", "vfx"), nota="PICADO: anillos de vibración sobre el agua"),
   P(11.2, "PM", MU+"PuntoNPC_Diapason_Proa", dist=12, alto=4.4, dy=4.25, az=60, mundo=dict(anillos=1), ata=cl("diapason", "afinar_el_mar"), nota="PM de la Capitana afinando el mar"),
   P(16,  "PG", cam=MU+"Camara_PG_Muelle", mundo=dict(anillos=1, muelle=5, cielo=2), ata=ev("mar_afinado", "sonido"), nota="PG: el mar afinado"),
  ]),
 dict(id="C11", dur=30, bpm=90, mundo=dict(escenario=3, teclas=11, vivos="hasta11", calderon=1.0, cielo=1, luz=1), titulo="El telón (recuerdo)",
  planos=[
   P(0,    "PM", T+"Golem_arrecife", dist=11, dy=DESPERTAR["arrecife"]["dyPM"], alto=DESPERTAR["arrecife"]["dyPM"], az=0, ata=cl("golem:arrecife", "despertar_historia"), nota="PM del Golem del Arrecife, que despierta de memoria"),
   P(5.4,  "PM", "Esc_Sordina_Telon", dist=14, alto=7, dy=7, az=0, mundo=dict(escenario=5, teclas=0, vivos="escenario", calderon=0.0, cielo=2, luz=2, sepia=1), ata=ev("recuerdo_sepia", "vfx"), nota="RECUERDO en sepia: Sordina baja el telón despacio"),
   P(12,   "PP", "Esc_Sordina_Telon", dist=9, alto=3.6, dy=3.2, az=-30, fov=40, mundo=dict(escenario=5, teclas=0, vivos="escenario", calderon=0.0, cielo=2, luz=2, sepia=1), nota="PP de sus manos en la cuerda del telón"),
   P(18,   "RESPIRO", "Esc_Sordina_Telon", dist=20, alto=7, dy=7, az=75, mundo=dict(escenario=5, teclas=0, vivos="escenario", calderon=0.0, cielo=2, luz=2, sepia=1), ata=cl("sordina", "escuchar"), nota="RESPIRO: Sordina escucha"),
   P(22,   "PP", "Esc_Sordina_Telon", dist=5, alto=8.7, dy=8.7, az=0, fov=36, mundo=dict(escenario=5, teclas=0, vivos="escenario", calderon=0.0, cielo=2, luz=2, sepia=1), ata=ev("pp_ojos"), nota="PP a los ojos de Sordina"),
  ]),
 dict(id="C12", dur=25, bpm=90, mundo=dict(sin_lobby1=1, muelle=3, boyas=(1, 2, 3), cielo=3, luz=3, suelo="agua"), titulo="La Capitana y el manglar",
  planos=[
   P(0,    "PG", cam=MU+"Camara_PG_Muelle", ata=ev("pg_manglar_atardecer"), nota="PG del muelle al atardecer, con el Golem del Manglar en la orilla"),
   P(4,    "PM", MU+"PuntoNPC_Diapason", dist=11, alto=4.4, dy=4.25, az=170, ata=ev("pm_capitana_espaldas"), nota="PM de la Capitana de espaldas (mira el mar)"),
   P(7.5,  "PP", MU+"PuntoNPC_Diapason", dist=5.5, alto=4.6, dy=4.6, az=15, fov=36, ata=cl("diapason", "decir_con_pena"), nota="PP: «lo del manglar»"),
   P(13,   "PP", MU+"PuntoNPC_Lucero_Llegada", dist=5, alto=3.0, dy=2.6, az=-25, fov=36, ata=ev("pp_lucero_suelo"), nota="PP de Lucero mirando al suelo"),
   P(16.8, "PM", MU+"PuntoNPC_Diapason", dist=11, alto=4.4, dy=4.25, az=-20, ata=cl("diapason", "decir_con_pena"), nota="PM de la Capitana: segunda pena"),
   P(19.4, "RESPIRO", MU+"PuntoNPC_Lucero_Llegada", dist=20, alto=4.5, dy=3.0, az=65, ata=cl("lucero", "mirar_al_suelo"), nota="RESPIRO: Lucero mira al suelo"),
  ]),
 dict(id="C13", dur=40, bpm=100, mundo=dict(escenario=3, teclas=15, vivos="hasta15", calderon=1.0, cielo=1, luz=1), titulo="Sordina apaga a Pinta y a Lucero",
  planos=[
   P(0,    "PG", cam=E+"Camara_PG_Escenario", ata=cl("lucero", "idle"), nota="PG: Lucero espera en el Escenario"),
   P(2.4,  "CONTRA", cam=E+"Camara_Contra_Sordina", roll=-3, ata=cl("sordina", "caminar"), nota="CONTRA: Sordina se desliza hacia ella"),
   P(8.4,  "PM", "escenario:PuntoNPC_Lucero_Escenario", dist=17, alto=4.5, dy=4.5, az=-80, fov=50, ata=cl("lucero", "escuchar"), nota="PM de perfil: Lucero y Sordina frente a frente"),
   P(14.4, "PP", "escenario:PuntoNPC_Lucero_Escenario", dist=9, alto=3.2, dy=3.0, az=-90, fov=44, ata=cl("sordina", "acercar_dedo"), nota="PP: el dedo de Sordina a los labios de Lucero"),
   P(18.6, "PP", "Esc_Pinta_C13", dist=4.5, alto=1.2, dy=0, az=30, fov=36, ata=cl("pinta", "apagarse"), nota="PP: Pinta se apaga"),
   P(23.4, "PM", "escenario:PuntoNPC_Lucero_Escenario", dist=13, alto=4.2, dy=3.6, az=-70, ata=ev("lucero->lucero_muda", "modelo"), nota="PM: Lucero queda muda"),
   P(27,   "CONTRA", "Esc_Sordina_C13_Alto", dist=11, alto=4.0, dy=8, roll=-3, az=30, ata=cl("sordina", "pedir_perdon"), nota="CONTRA: Sordina pide perdón"),
   P(32.4, "PG", cam=E+"Camara_PG_Escenario", ata=cl("sordina", "alejarse_lento"), nota="PG: Sordina se aleja; la música se corta"),
  ]),
 dict(id="C14", dur=30, bpm=120, mundo=dict(escenario=4, teclas=15, vivos="hasta15", calderon=1.0, cielo=4, luz=4, foso=3), titulo="Cantera abre el Foso",
  planos=[
   P(0,    "PG", cam=E+"Camara_PG_Escenario", ata=ev("pg_escenario_noche"), nota="PG nocturno del Escenario"),
   P(3,    "PICADO", cam=E+"Camara_Picado_Trampilla", ata=ev("picado_trampilla"), nota="PICADO a la trampilla"),
   P(5,    "PM", cam=E+"Camara_PM_Cantera", ata=ev("pm_cantera_golpeando"), nota="PM de Cantera golpeando: tac, tac-tac, tac"),
   P(9.5,  "PM", "Esc_Lucero_C14", dist=10, alto=3.4, dy=3.2, az=-20, ata=cl("lucero_muda", "entender_toques"), nota="PM de Lucero muda entendiendo los toques"),
   P(13,   "PP", "escenario:PuntoNPC_Cantera_Trampilla", dist=6, alto=3.8, dy=1.0, az=-30, fov=36, ata=cl("cantera", "toques_tac"), nota="PP: la mano de Cantera sobre la trampilla"),
   P(16.5, "PM", "escenario:PuntoNPC_Cantera_Trampilla", dist=10, alto=4.6, dy=4.5, az=40, ata=cl("cantera", "invitar_a_bajar"), nota="PM: Cantera invita a bajar"),
   P(20,   "PG", FO+"Escalera_Fin", dist=16, alto=3, dy=7, az=0, fov=55, mundo=dict(subsuelo=1), ata=cl("cantera", "caminar"), nota="PG desde la Galería hacia la escalera: Cantera empieza a bajar"),
   P(23,   "PP", FO+"PuntoNPC_Tictac", dist=4.5, alto=4.4, dy=4.4, az=0, fov=36, mundo=dict(subsuelo=1, tictac=1), ata=ev("pp_ojo_laton_tictac"), nota="PP al ojo de latón de Tictac"),
   P(25,   "PM", "Esc_Lucero_C14", dist=11, alto=3.4, dy=3.2, az=30, ata=cl("lucero_muda", "asentir"), nota="PM: Lucero asiente y se prepara a bajar"),
  ]),
 dict(id="C15", dur=50, bpm=100, mundo=dict(sin_lobby1=1, eco=4, paginas=(1, 2, 3, 4, 5, 6, 7), cielo=0, luz=0, subsuelo=1), titulo="El Eco y los seis murales",
  planos=[
   P(0,    "PG", cam=EC+"Camara_PG_Eco", ata=cl("golem:ruinas", "idle"), nota="PG de la Cámara del Eco desde la entrada, con el Golem de las Ruinas"),
   P(3,    "ORBITA", cam=EC+"Camara_Mural_1", orbita=dict(grados=8), ata=cl("batuta", "marcar_compas"), nota="mural 1: Batuta marca el compás"),
   P(10.5, "PP", cam=EC+"Camara_Mural_2", ata=cl("sordina", "bajar_telon_despacio"), nota="mural 2: Sordina baja el telón"),
   P(18,   "PP", cam=EC+"Camara_Mural_3", ata=ev("mural_3"), nota="mural 3"),
   P(26,   "PP", cam=EC+"Camara_Mural_4", ata=cl("sordina", "manos_en_la_cabeza"), nota="mural 4: Sordina con las manos en la cabeza"),
   P(34,   "PP", cam=EC+"Camara_Mural_5", ata=cl("batuta", "corte_de_golpe"), nota="mural 5: Batuta corta de golpe"),
   P(41,   "PP", cam=EC+"Camara_Mural_6", ata=ev("mural_6"), nota="mural 6"),
   P(44,   "PM", "eco:PuntoNPC_Lucero_Eco", dist=12, alto=4.0, dy=3.0, az=-20, ata=cl("lucero", "bajar_la_cabeza"), nota="PM: Lucero y Cantera bajan la cabeza"),
  ]),
 dict(id="C16", dur=35, bpm=100, mundo=dict(sin_lobby1=1, foso=3, faroles=(1, 2, 3, 4, 5, 6, 7, 8), cielo=0, luz=0, subsuelo=1), titulo="Lucero recupera la voz",
  planos=[
   P(0,    "PM", "Esc_Lucero_C16", dist=12, alto=3.4, dy=3.0, az=90, ata=ev("pm_lucero"), nota="PM de Lucero muda en la galería"),
   P(3,    "PP", "Esc_Lucero_C16", dist=3.6, alto=2.85, dy=2.85, az=10, fov=36, ata=ev("pp_boca"), nota="PP a su boca: intenta cantar"),
   P(7,    "PP", "Esc_Pinta_C16", dist=3.2, alto=-0.6, dy=-0.9, az=20, fov=36, ata=ev("pp_pinta_zumbando"), nota="PP de Pinta zumbando a ritmo"),
   P(9.5,  "PM", "Esc_Lucero_C16", dist=13, alto=4.2, dy=4.0, az=-90, ata=ev("pm_las_dos"), nota="PM de las dos: Lucero tararea"),
   P(14,   "PP", "Esc_Lucero_C16", dist=4.2, alto=3.0, dy=2.9, az=15, fov=36, ata=ev("lucero_muda->lucero", "modelo"), nota="PP: Lucero recupera la voz y canta «Sigue.»"),
   P(19.2, "PM", cam=FO+"Camara_PM_Cantera", ata=cl("cantera", "golpe_unico"), nota="PM de Cantera: un solo golpe"),
   P(21.6, "CONTRA", cam=FO+"Camara_Techo", mundo=dict(foso=4), ata=ev("picado_techo_se_derrite"), nota="plano al techo: el fieltro se derrite (la ancla real mira hacia arriba)"),
   P(24,   "PM", "Esc_Lucero_C16", dist=12, alto=3.6, dy=3.2, az=90, mundo=dict(foso=4), ata=cl("lucero", "feliz"), nota="PM: Lucero feliz"),
   P(30,   "PG", cam=FO+"Camara_PG_Galeria", mundo=dict(foso=4), nota="PG de la Galería, ya con el fieltro cayendo"),
  ]),
 dict(id="C17", dur=40, bpm=120, mundo=dict(escenario=5, teclas=25, vivos="fila", calderon=1.0, cielo=3, luz=3, maquetas=["silueta"]), titulo="Las 25 teclas",
  planos=[
   P(0,    "PG", cam="Esc_PG_Teclado", ata=ev("pg_plaza"), nota="PG de la plaza con los 25 golems de piedra"),
   P(3,    "DOLLY", cam="Esc_Dolly25_Ini", entre="Esc_Dolly25_Fin", ata=ev("dolly_25_teclas"), nota="DOLLY lateral a lo largo de las 25 teclas, una nota por golem"),
   P(28.5, "PM", T+"Fila_01_compas", dist=11, alto=4.5, dy=4.5, az=40, ata=cl("golem:compas", "saludar"), nota="PM: el Compás saluda"),
   P(31,   "PG", cam=E+"Camara_Plaza_Niebla", ata=ev("pg_todos_juntos"), nota="PG: los cinco aplauden con la fila"),
   P(35,   "PG", cam=CA+"Camara_PG_Cielo", ata=ev("silueta_dorada_directora", "vfx"), nota="PG del cielo: la silueta dorada en el arco"),
  ]),
 dict(id="C18", dur=45, bpm=80, mundo=dict(escenario=0, teclas=0, vivos="piedra", calderon=0.0, cielo=5, luz=5), titulo="Sordina no puede apagar",
  planos=[
   P(0,    "PG", cam="Esc_PG_Interior", ata=cl("sordina", "idle"), nota="PG del interior del Calderón: Sordina y Lucero"),
   P(6,    "CONTRA", "Esc_Sordina_C18", dist=14, alto=0.8, dy=9, roll=3, az=35, ata=cl("sordina", "quedate"), nota="CONTRA: «Quédate»"),
   P(10,   "PM", "Esc_Lucero_C18", dist=11, alto=3.4, dy=3.2, az=-25, ata=cl("lucero_muda", "negar"), nota="PM: Lucero niega con la cabeza"),
   P(14,   "PP", "Esc_Luz_C18", dist=5, alto=2.0, dy=1.0, az=30, fov=36, mundo=dict(luz_c18=1), ata=cl("sordina", "apagar_dudando"), nota="PP: el apagavelas baja sobre la luz"),
   P(18.1, "PP", "Esc_Luz_C18", dist=4, alto=0.8, dy=0.2, az=75, fov=36, mundo=dict(luz_c18=1), ata=ev("luz_no_se_apaga", "vfx"), nota="PP: la luz no se apaga"),
   P(22,   "PM", "Esc_Sordina_C18", dist=12, alto=8.0, dy=9, az=20, ata=cl("sordina", "para_que_terminar"), nota="PM de Sordina: «¿para qué terminar?»"),
   P(26,   "PG", cam=E+"Camara_Lateral", mundo=dict(linea="auto"), ata=ev("linea_avanza"), nota="PG lateral: la línea avanza hacia el Escenario"),
   P(30,   "RESPIRO", "Esc_Lucero_C18", dist=26, alto=3.6, dy=3.0, az=-15, mundo=dict(linea="auto"), ata=cl("lucero_muda", "mirar_al_suelo"), nota="RESPIRO: Lucero mira al suelo"),
  ]),
 dict(id="C19", dur=60, bpm=72, mundo=dict(escenario=0, teclas=0, vivos="piedra", calderon=0.0, cielo=5, luz=5), titulo="La última nota",
  planos=[
   P(0,    "PG", cam="Esc_PG_Interior", ata=cl("lucero", "cantar_la_ultima_nota"), nota="PG: Lucero canta la última nota"),
   P(5,    "PP", "Esc_Lucero_C19", dist=5.5, alto=3.1, dy=3.1, az=15, fov=36, nota="PP de Lucero cantando"),
   P(12,   "DOLLY", "Esc_Lucero_C19", dolly=(8, 70), alto=3, dy=3, az=0, orbita=dict(grados=0, sube=38), fov=55, ata=cl("lucero", "terminar_la_nota"), nota="DOLLY-OUT con grúa: el silencio de 4 segundos"),
   P(22,   "PM", "escenario:PuntoNPC_Batuta", dist=11, alto=7.0, dy=7.5, az=10, ata=cl("batuta_dormida", "despertar_estatua"), nota="PM: la estatua de Batuta despierta"),
   P(26,   "PP", "escenario:PuntoNPC_Batuta", dist=6, alto=8.2, dy=8.4, az=8, fov=36, ata=ev("batuta_dormida->batuta", "modelo"), nota="PP: abre los ojos"),
   P(30,   "PM", "escenario:PuntoNPC_Batuta", dist=12, alto=6.5, dy=7.0, az=-12, ata=cl("batuta", "agradecer"), nota="PM: Batuta agradece"),
   P(35.5, "CONTRA", "Esc_Sordina_C19", dist=14, alto=0.8, dy=9, roll=3, az=30, ata=cl("sordina", "inclinar_cono"), nota="CONTRA: Sordina inclina el cono"),
   P(40,   "PM", "Esc_Sordina_C19", dist=12, alto=8.0, dy=8.5, az=-20, ata=cl("sordina", "sentir_el_final"), nota="PM: Sordina siente el final"),
   P(47,   "PP", "Esc_Sordina_C19", dist=6, alto=7.0, dy=8.0, az=35, fov=38, ata=cl("sordina", "soltar_apagavelas"), nota="PP: suelta el apagavelas"),
   P(50.5, "PM", "escenario:PuntoNPC_Sordina_Butaca", dist=10, alto=3.5, dy=3.5, az=-30, ata=cl("sordina", "sentarse_en_la_butaca"), nota="PM: Sordina se sienta en la butaca"),
   P(55,   "PG", cam=E+"Camara_PG_Escenario", mundo=dict(escenario=5, teclas=25, vivos="escenario", cielo=3, luz=3), ata=cl("batuta", "aplaudir"), nota="PG: la sala vuelve a color y aplaude"),
  ]),
 dict(id="C20", dur=60, bpm=110, mundo=dict(_LA), titulo="El pase de la batuta",
  planos=[
   P(0,    "PG", cam=E+"Camara_PG_Escenario", ata=cl("sordina", "sentado_escuchando"), nota="PG: Sordina escucha desde la butaca"),
   P(8,    "PM", cam=E+"Camara_PM_Concha", ata=ev("pm_concha_sale"), nota="PM: Concha sale de su concha"),
   P(16,   "PM", "escenario:PuntoNPC_Batuta", dist=13, alto=6.5, dy=7.0, az=15, ata=cl("batuta", "entregar_batuta"), nota="PM: Batuta entrega la batuta"),
   P(21,   "PP", "escenario:PuntoNPC_Concha", dist=5, alto=3.6, dy=3.2, az=15, fov=38, ata=cl("concha", "reir_bajito"), nota="PP: Concha ríe bajito"),
   P(24,   "PM", "escenario:PuntoNPC_Batuta", dist=11, alto=6.0, dy=7.5, az=-10, ata=cl("batuta", "decir_sabio"), nota="PM: Batuta dice lo sabio"),
   P(30,   "PP", "escenario:PuntoNPC_Batuta", dist=6, alto=8.2, dy=8.4, az=0, fov=36, ata=cl("batuta", "mirar_a_la_linea"), nota="PP: Batuta mira a la línea"),
   P(40,   "CONTRA", "escenario:PuntoNPC_Batuta", dist=16, alto=1.0, dy=9, az=-30, ata=cl("batuta", "abrir_mangas"), nota="CONTRA: Batuta abre las mangas"),
   P(47.5, "ORBITA", "Esc_G20_Centro", dist=12, alto=5, dy=7, az=0, orbita=dict(grados=80, sube=6), ata=cl("tarabita", "mirar_al_cielo"), nota="ORBITA alrededor del grupo que mira al cielo"),
  ]),
 dict(id="FB", dur=40, bpm=72, mundo=dict(_LA), titulo="Final B · el silencio dirigido",
  planos=[
   P(0,    "PM", cam=E+"Camara_PM_Concha", ata=cl("concha", "coser_el_compas"), nota="PM: Concha cose el compás"),
   P(4,    "PM", "escenario:PuntoNPC_Batuta", dist=13, alto=6.5, dy=7.0, az=-15, ata=cl("batuta", "tender_la_batuta"), nota="PM: Batuta tiende la batuta"),
   P(7.5,  "PP", "Esc_Baton_FB", dist=7, alto=3.5, dy=3.5, az=90, fov=36, ata=ev("transferir:batuta", "atrezo"), nota="PP: la batuta pasa de una mano a otra"),
   P(12,   "CONTRA", "Esc_Sordina_FB", dist=10, alto=3.5, dy=9, roll=3, az=50, ata=cl("sordina", "dirigir_silencio"), nota="CONTRA: Sordina dirige el silencio"),
   P(16.5, "PG", cam=EC+"Camara_Contra_Campana", mundo=dict(subsuelo=1, eco=4, finalb=1, paginas=tuple(range(1, 11))), ata=ev("silencio_dirigido_4s", "sonido"), nota="INSERTO (propuesta editorial): la campana del Eco en silencio"),
   P(22.5, "PM", "Esc_Sordina_FB", dist=12, alto=7.5, dy=8.0, az=-10, ata=cl("sordina", "inclinar_cono"), nota="PM: Sordina inclina el cono; aplauso de la sala"),
   P(30,   "DOLLY", cam=E+"Camara_PG_Escenario", dolly=(66, 92), ata=None, nota="DOLLY-OUT lento: la sala aplaude"),
  ]),
]
ESC = ESC + ESC_B
REPARTO_B = {
 "C10": [dict(pj="diapason", anc=MU+"PuntoNPC_Diapason_Proa")],
 "C11": [dict(pj="sordina", anc="Esc_Sordina_Telon", t0=5.0)],
 "C12": [dict(pj="diapason", anc=MU+"PuntoNPC_Diapason"), dict(pj="lucero", anc=MU+"PuntoNPC_Lucero_Llegada")],
 "C13": [dict(pj="lucero", anc=E+"PuntoNPC_Lucero_Escenario", t1=23.0), dict(pj="lucero_muda", anc=E+"PuntoNPC_Lucero_Escenario", t0=23.0), dict(pj="pinta", anc="Esc_Pinta_C13"),
         dict(pj="sordina", de="Esc_Sordina_C13_Ini", a="Esc_Sordina_C13_Alto", ta=2.0, tb=9.5, t1=32.0), dict(pj="sordina", de="Esc_Sordina_C13_Alto", a="Esc_Sordina_C13_Fin", ta=32.0, tb=40.0, t0=32.0)],
 "C14": [dict(pj="cantera", anc=E+"PuntoNPC_Cantera_Trampilla", t1=20.0), dict(pj="cantera", de=E+"PuntoNPC_Cantera_Trampilla", a=FO+"Escalera_Inicio", ta=20.0, tb=21.5, t0=20.0, t1=21.5),
         dict(pj="cantera", de=FO+"Escalera_Inicio", a=FO+"Escalera_Fin", ta=21.5, tb=33.6, t0=21.5), dict(pj="lucero_muda", anc="Esc_Lucero_C14")],
 "C15": [dict(pj="lucero", anc=EC+"PuntoNPC_Lucero_Eco"), dict(pj="cantera", anc="Esc_Cantera_Eco")],
 "C16": [dict(pj="cantera", anc=FO+"PuntoNPC_Cantera"), dict(pj="lucero_muda", anc="Esc_Lucero_C16", t1=13.4), dict(pj="lucero", anc="Esc_Lucero_C16", t0=13.4), dict(pj="pinta", anc="Esc_Pinta_C16")],
 "C17": [dict(pj="lucero", anc="Esc_Lucero_C17"), dict(pj="pinta", anc="Esc_Pinta_C17"), dict(pj="tarabita", anc="Esc_Tarabita_C17"), dict(pj="diapason", anc="Esc_Diapason_C17"),
         dict(pj="cantera", anc="Esc_Cantera_C17"), dict(pj="barlovento", anc="Esc_Barlovento_C17"), dict(pj="concha", anc=E+"PuntoNPC_Concha")],
 "C18": [dict(pj="sordina", anc="Esc_Sordina_C18"), dict(pj="lucero_muda", anc="Esc_Lucero_C18")],
 "C19": [dict(pj="batuta_dormida", anc=E+"PuntoNPC_Batuta", t1=26.0), dict(pj="batuta", anc=E+"PuntoNPC_Batuta", t0=26.0), dict(pj="lucero", anc="Esc_Lucero_C19"), dict(pj="pinta", anc="Esc_Pinta_C19"),
         dict(pj="sordina", anc="Esc_Sordina_C19", t1=47.0), dict(pj="sordina", de="Esc_Sordina_C19", a=E+"PuntoNPC_Sordina_Butaca", ta=47.5, tb=50.4, t0=47.0)],
 "C20": [dict(pj="sordina", anc=E+"PuntoNPC_Sordina_Butaca"), dict(pj="batuta", anc=E+"PuntoNPC_Batuta"), dict(pj="concha", anc=E+"PuntoNPC_Concha"),
         dict(pj="lucero", anc="Esc_Lucero_C20", t1=44.0), dict(pj="lucero", de="Esc_Lucero_C20", a="Esc_G20_Lucero", ta=44.0, tb=47.0, t0=44.0), dict(pj="pinta", anc="Esc_Pinta_C20", t1=44.0),
         dict(pj="pinta", de="Esc_Pinta_C20", a="Esc_G20_Pinta", ta=44.0, tb=47.0, t0=44.0), dict(pj="tarabita", anc="Esc_G20_Tarabita"), dict(pj="diapason", anc="Esc_G20_Diapason"),
         dict(pj="cantera", anc="Esc_G20_Cantera"), dict(pj="barlovento", anc="Esc_G20_Barlovento")],
 "FB":  [dict(pj="sordina", anc=E+"PuntoNPC_Sordina_Butaca", t1=1.0), dict(pj="sordina", de=E+"PuntoNPC_Sordina_Butaca", a="Esc_Sordina_FB", ta=1.0, tb=5.6, t0=1.0),
         dict(pj="batuta", anc=E+"PuntoNPC_Batuta"), dict(pj="concha", anc=E+"PuntoNPC_Concha"), dict(pj="lucero", anc="Esc_GF_Lucero"), dict(pj="pinta", anc="Esc_GF_Pinta"),
         dict(pj="tarabita", anc="Esc_GF_Tarabita"), dict(pj="diapason", anc="Esc_GF_Diapason"), dict(pj="cantera", anc="Esc_GF_Cantera"), dict(pj="barlovento", anc="Esc_GF_Barlovento")],
}
GOLEMS_B = {   # (clave, ancla, estado de golem 0..4)
 "C11": [("arrecife", T+"Golem_arrecife", 3)], "C12": [("manglar", MU+"Golem_manglar_Orilla", 4)], "C15": [("ruinas", "Esc_Golem_Ruinas_Eco", 4)],
}
