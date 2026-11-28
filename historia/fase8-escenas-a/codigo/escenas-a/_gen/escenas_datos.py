# Fuente ÚNICA de las cámaras de C00–C09 (Fase 8). Se escribe en segundos (atados al índice de clips) y se compila a golpes (formato 12.4).
# Genera roblox/EscenasData.lua. Los planos nuevos usan el vocabulario de la biblia 12.4: PG PM PP CONTRA PICADO DOLLY ORBITA PAN RESPIRO.
import math, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mundo as M
RAIZ = "/workspace/mixing-line-v5/escenas-a"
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
