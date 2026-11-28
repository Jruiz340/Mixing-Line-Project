# Fase 5 · «despertar de historia» propio de cada uno de los 25 golems (biblia 6 y 8.2): clip `despertar_historia`.
# Todos parten de la pose de estatua (EST de clips_golem) y terminan en la pose neutra (idle) a t=1; la 2ª mitad es el gesto único del golem.
# Duración = 5.6 * T segundos (T = tempo propio del golem). Signos: body/head -rx = adelante/abajo; brazos +rx adelante/arriba; fuera = k*rz (armR +, armL -).
import math, sys, os
sys.path.insert(0, "/workspace/mixing-line-v5/animaciones-mentores/_gen")
from clips_historia_m import osc_v

META = {  # clave: (capitulo, nombre, tecla, balbuceo, descripcion del gesto)
 "compas":      (1, "Golem del Compás", "Do3", "¡Pa-pa-RAM, tin-tin-TÍN!", "se levanta de su reverencia; la barriga-tambor hace pa-pa-RAM y la bocina toca la fanfarria"),
 "primavera":   (2, "Golem de Primavera", "Do♯3", "Mmo-ro, mmo-ro… ¡mmo-ROOO!", "estira los brazos de nudillos, le brotan flores de los hombros y la abeja se le posa en la cabeza"),
 "girasoles":   (3, "Golem de los Girasoles", "Re3", "¡Ji-ji-jii-LÍ!", "su girasol-aureola gira hacia el sol por primera vez; risita de cuatro notas"),
 "cerezo":      (4, "Golem del Cerezo", "Re♯3", "Aaah-lu… lu-lai… lai.", "suspira largo; los pétalos caen cuando la línea y Lucero suenan juntas"),
 "bambu":       (5, "Golem de Bambú", "Mi3", "¡Toc. Toc-toc. TOC!", "un nudo cruje: se dobla en reverencia y no se rompe"),
 "selva":       (6, "Golem de la Selva", "Fa3", "¡Uu-a-a-UU! Ka-ka-KAA!", "sus 4 brazos tocan 4 ritmos distintos y de repente se sincronizan"),
 "sabana":      (7, "Golem de la Sabana", "Fa♯3", "Rrrom-bo… rrom-BO.", "los pájaros de su lomo cantan; las voces de la fauna regresan"),
 "desierto":    (8, "Golem del Desierto", "Sol3", "S-s-su… sss-suu?", "asoma la cabeza, apoya la oreja en la arena y señala hacia arriba (el Calderón)"),
 "oasis":       (9, "Golem del Oasis", "Sol♯3", "Glu-glu… glooo.", "el estanque de su caparazón se llena, la palmera da sombra y asoman los peces"),
 "oeste":       (10, "Golem del Cañón", "La3", "Jey-jo… jeyyy-JO.", "se toca el ala del sombrero-meseta; su eco responde dos compases tarde"),
 "playa":       (11, "Golem de la Playa", "La♯3", "¡Pfff-ja-ja-JAA!", "su cabeza de castillo se deshace en arena y se rehace con la ola"),
 "arrecife":    (12, "Golem del Arrecife", "Si3", "¡Clic-clic! ¿Clic-CLAC?", "una pinza abre un nicho donde guardaba un recuerdo; los peces nadan por el aire"),
 "manglar":     (13, "Golem del Manglar", "Do4", "Uuum… uuum-mmm.", "estira el cuello como garza y da UN paso lento que mueve todo el manglar"),
 "otono":       (14, "Golem de Otoño", "Do♯4", "Hhh-aaa-ahmm… zzz.", "bosteza, se estira y las hojas que le cubrían caen en remolino"),
 "luciernagas": (15, "Golem de las Luciérnagas", "Re4", "Pi-pi… pi-PI-pi.", "su farol-panza se enciende y las luciérnagas encienden los neones uno por uno"),
 "pantano":     (16, "Golem del Pantano", "Re♯4", "¡Kro! ¡Kro-kro-kro!", "asoma los ojos de torreta; las libélulas titilan una a una"),
 "hongos":      (17, "Golem de los Hongos", "Mi4", "Pomf… po-po-pomf…?", "su sombrero de seta se infla y suelta esporas de luz que forman un mapa"),
 "cristal":     (18, "Golem de Cristal", "Fa4", "¡Tiiin-ling! Ti-ling.", "su cristal de hombro vibra con una nota pura y la lanza al aire"),
 "ruinas":      (19, "Golem de las Ruinas", "Fa♯4", "Mmmh… arr-oo… mmhh.", "sus piedras flotantes forman, una a una, los 6 murales"),
 "volcan":      (20, "Golem del Volcán", "Sol4", "¡RRRUM-ba-BUM!", "su cráter humea y lanza un chorro de brasas"),
 "tormenta":    (21, "Golem de la Tormenta", "Sol♯4", "¡Bzzt-KRAK! Bzzt!", "estalla un trueno en el golpe y la lluvia empieza como un aplauso"),
 "invierno":    (22, "Golem de Invierno", "La4", "Grrrmf. Hmpf. …Grmf.", "se le caen los carámbanos de la barba y refunfuña con los brazos cruzados… sonriendo"),
 "glaciar":     (23, "Golem del Glaciar", "La♯4", "Brrr-RUUM… bruu.", "se endereza (crujen los hielos) y extiende el iceberg-hombro como puente"),
 "aurora":      (24, "Golem de la Aurora", "Si4", "Aaa-ooo-iii (coro)", "se abre la capucha, el ojo brilla y las cintas se mueven como una partitura"),
 "montana":     (25, "Golem Anciano de la Montaña", "Do5", "Muuuu… mmmm… ¡MUUU!", "levanta la cabeza (tardó una eternidad), mira al Calderón y su nota cierra la octava"),
}
# eventos de escena por golem: (fracción del clip, ev, valor). Todos tienen además: 0.0 estatua · 0.22 grieta · 0.55 balbuceo · 0.92 nota.
VFX = {
 "compas": [(0.6, "vfx", "tambor_pa"), (0.7, "vfx", "tambor_pa"), (0.82, "vfx", "bocina_fanfarria")],
 "primavera": [(0.62, "vfx", "flores_hombros"), (0.8, "modelo", "abeja_se_posa")],
 "girasoles": [(0.62, "vfx", "aureola_gira_al_sol"), (0.8, "sonido", "risita_4_notas")],
 "cerezo": [(0.7, "vfx", "petalos_caen")],
 "bambu": [(0.5, "sonido", "crujido_nudo")], "selva": [(0.78, "sonido", "ritmos_se_sincronizan")],
 "sabana": [(0.68, "sonido", "pajaros_cantan"), (0.85, "sonido", "voces_de_la_fauna")],
 "desierto": [(0.82, "camara", "mirar_al_calderon")], "oasis": [(0.6, "vfx", "estanque_se_llena"), (0.8, "vfx", "palmera_sombra")],
 "oeste": [(0.62, "sonido", "toque_ala"), (0.86, "sonido", "eco_2_compases_tarde")], "playa": [(0.6, "vfx", "castillo_se_deshace"), (0.82, "vfx", "ola_lo_rehace")],
 "arrecife": [(0.64, "vfx", "nicho_se_abre"), (0.8, "vfx", "peces_en_el_aire")], "manglar": [(0.74, "vfx", "manglar_se_mueve")],
 "otono": [(0.8, "vfx", "hojas_en_remolino")], "luciernagas": [(0.62, "vfx", "farol_se_enciende"), (0.8, "vfx", "neones_uno_por_uno")],
 "pantano": [(0.64, "sonido", "libelulas_titilan")], "hongos": [(0.7, "vfx", "esporas_forman_mapa")],
 "cristal": [(0.68, "sonido", "nota_pura"), (0.8, "vfx", "cristal_lanza_nota")], "ruinas": [(0.7, "vfx", "murales_6_piedras")],
 "volcan": [(0.7, "vfx", "chorro_de_brasas")], "tormenta": [(0.62, "vfx", "trueno_flash"), (0.74, "sonido", "lluvia_aplauso")],
 "invierno": [(0.6, "vfx", "caen_caramb")], "glaciar": [(0.5, "sonido", "crujen_hielos"), (0.8, "modelo", "iceberg_puente")],
 "aurora": [(0.62, "vfx", "capucha_se_abre"), (0.76, "vfx", "cintas_aurora")], "montana": [(0.78, "camara", "mirar_al_calderon"), (0.88, "sonido", "nota_cierra_octava")],
}

def agregar(nombre, sp, G, C, clip, K0, O0, s, brazos, EST):
    T = G["T"]; P = sp.grupos
    c = clip("despertar_historia", 5.6, False, "accion", siguiente="idle")
    CH = ("rx", "ry", "rz", "px", "py", "pz")
    def S(g, ch): return EST.get(g, [0]*6)[CH.index(ch)] if g in EST else 0.0
    done = set()
    def kk(g, ch, pairs):
        """canal con subida desde la estatua (0..0.5) + los pares del gesto (t > 0.5)"""
        if g not in P: return
        pre = [(0, S(g, ch)), (0.2, S(g, ch)), (0.5, 0)]
        pairs = [p for p in pairs if p[0] > 0.5 + 1e-6]
        if pairs and pairs[0][1] is not None and pairs[0][0] > 0.51 and abs(pairs[0][1]) > 1e-6 and not any(abs(p[0]-0.5) < 1e-6 for p in pairs): pass
        c.keys(g, ch, pre + pairs, "Sine.InOut"); done.add((g, ch))
    def kf(g, ch, pairs):                    # canal completo (el autor da todo, incluida la estatua en t=0)
        if g in P: c.keys(g, ch, pairs, "Sine.InOut"); done.add((g, ch))
    def o(g, ch, amp, cyc, ph, d0, d1, base=0.0):
        if g in P: osc_v(c, g, ch, amp, cyc, ph, base, d0, d1)
    L, R = "armL", "armR"; L2, R2 = "arm2L", "arm2R"
    # ================== gestos (tiempos 0.5..1.0) ==================
    if nombre == "compas":
        kk(L, "rx", [(0.58, 0), (0.62, 52, "Back.Out"), (0.68, 8), (0.82, 8), (1, 0)]); kk(L, "rz", [(0.62, 0), (0.62, 14), (0.82, 14), (1, 0)])   # pa (tambor)
        kk(R, "rx", [(0.66, 0), (0.7, 52, "Back.Out"), (0.76, 8), (0.82, 8), (1, 0)]); kk(R, "rz", [(0.7, 0), (0.7, -14), (0.82, -14), (1, 0)])
        kk(L, "rz", [(0.84, 14), (0.88, -70, "Back.Out"), (0.96, -60), (1, 0)])
        kf(R2, "rz", [(0, 0), (1, 0)])
        kk("body", "py", [(0.8, 0), (0.84, 0.4*s, "Quad.Out"), (0.94, 0), (1, 0)]); kk("head", "rx", [(0.8, 0), (0.86, 14, "Back.Out"), (1, 0)])
        for i, g in enumerate(("crit1", "crit2")): kf(g, "py", [(0, 0), (0.78, 0), (0.86, 1.0 + 0.4*i, "Quad.Out"), (1, 0)])
    elif nombre == "primavera":
        for g, k in ((L, -1), (R, 1)):
            kk(g, "rx", [(0.62, 0), (0.74, 150, "Back.Out"), (0.9, 140), (1, 0)]); kk(g, "rz", [(0.62, 0), (0.74, k*30), (0.9, k*28), (1, 0)])
        kk("body", "rx", [(0.62, 0), (0.78, 8), (0.92, 6), (1, 0)]); kk("head", "rx", [(0.62, 0), (0.8, 10), (1, 0)])
        for i, g in enumerate(("crit1", "crit2", "crit3")): kf(g, "py", [(0, 0), (0.62, 0), (0.78, 1.4 + 0.3*i, "Quad.Out"), (1, 0.2)])
        kf("crit4", "py", [(0, 0), (0.8, 0), (0.86, 0.5), (0.9, 0), (0.95, 0.3), (1, 0)])
    elif nombre == "girasoles":
        kk("head", "rx", [(0.58, 0), (0.7, 22, "Back.Out"), (0.95, 18), (1, 0)]); kk("head", "ry", [(0.58, 0), (0.74, 42, "Quad.Out"), (0.9, 40), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.6, 0), (0.72, 120, "Back.Out"), (0.95, 110), (1, 0)]); kk(g, "rz", [(0.6, 0), (0.72, k*40), (0.95, k*36), (1, 0)])
        o("body", "py", 0.14*s, 4, 0.0, 0.76, 0.98); o("body", "rz", 3, 4, 0.1, 0.76, 0.98)
    elif nombre == "cerezo":
        kk("head", "rx", [(0.55, 0), (0.7, 18), (0.9, 16), (1, 0)]); kk("body", "py", [(0.55, 0), (0.7, 0.2*s), (0.84, -0.06*s), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.7, 6), (0.84, -3), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.75, 40), (0.95, 30), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.75, k*34), (0.95, k*30), (1, 0)])
        o("head", "rz", 4, 1, 0.0, 0.7, 0.98); kf("crit2", "py", [(0, 0), (0.6, 0), (0.8, 0.8), (1, 0.2)])
    elif nombre == "bambu":
        kk("body", "rz", [(0.52, 0), (0.54, 4), (0.58, -3), (0.6, 3), (0.62, 0)]); kk("body", "rx", [(0.62, 0), (0.78, -30, "Quad.InOut"), (0.88, -30), (0.97, 3, "Back.Out"), (1, 0)])
        kk("head", "rx", [(0.62, 0), (0.78, -10), (0.88, -10), (0.97, 4), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.62, 0), (0.78, 10), (0.88, 10), (1, 0)])
    elif nombre == "selva":
        for i, g in enumerate((L, R, L2, R2)):
            k = -1 if g.endswith("L") else 1
            if g in P:
                kf(g, "rz", [(0, S(g, "rz")), (0.2, S(g, "rz")), (0.5, 0), (1, 0)]); kf(g, "rx", [(0, S(g, "rx")), (0.2, S(g, "rx")), (0.5, 40), (1, 0)])
                o(g, "rx", 38, 1 + i, 0.25*i, 0.5, 0.78, base=40); o(g, "rx", 38, 3, 0.0, 0.78, 0.96, base=40)     # 4 ritmos distintos -> uno solo
        o("body", "py", 0.1*s, 3, 0.0, 0.78, 0.96); kk("head", "ry", [(0.55, 0), (0.62, 20), (0.7, -20), (0.78, 20), (0.86, 0), (1, 0)])
    elif nombre == "sabana":
        kk("head", "rx", [(0.55, 0), (0.7, 26, "Back.Out"), (0.9, 22), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.7, 8), (0.9, 6), (1, 0)]); kk("body", "py", [(0.55, 0), (0.7, 0.2*s), (0.9, 0.12*s), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.7, -22), (0.9, -16), (1, 0)])
        kf("crit1", "py", [(0, 0), (0.62, 0), (0.66, 0.35), (0.7, 0), (0.78, 0.35), (0.82, 0), (1, 0)]); kf("crit2", "py", [(0, 0), (0.6, 0), (0.78, 0.7, "Quad.Out"), (1, 0.4)])
    elif nombre == "desierto":
        kk("body", "rx", [(0.52, 0), (0.6, -30, "Quad.Out"), (0.74, -34), (0.82, 4), (1, 0)]); kk("head", "rz", [(0.52, 0), (0.6, 38), (0.74, 40), (0.82, 0), (1, 0)]); kk("head", "rx", [(0.52, 0), (0.6, -12), (0.74, -10), (0.84, 20, "Back.Out"), (1, 0)])
        kk(R, "rx", [(0.8, 0), (0.86, 168, "Back.Out"), (0.96, 160), (1, 0)]); kk(R, "rz", [(0.8, 0), (0.86, 8), (1, 0)]); kk("body", "py", [(0.52, 0), (0.6, -0.5*s), (0.74, -0.5*s), (0.84, 0), (1, 0)])
        kf("crit1", "px", [(0, 0), (0.7, 0), (0.78, 0.7), (1, 0)])
    elif nombre == "oasis":
        kk("body", "py", [(0.55, 0), (0.72, 0.3*s, "Quad.Out"), (0.88, 0.08*s), (1, 0)]); kk("head", "rx", [(0.55, 0), (0.72, 14), (0.85, -6), (1, 0)]); o("body", "rz", 2.4, 1, 0.0, 0.6, 0.98)
        kf("crit1", "py", [(0, -0.4), (0.55, -0.4), (0.7, 0.9, "Back.Out"), (0.82, 0.2), (0.9, 0.6), (1, 0)]); kf("crit2", "py", [(0, 0), (0.6, 0), (0.8, 0.8), (1, 0.2)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.75, 30), (0.95, 20), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.75, k*20), (1, 0)])
    elif nombre == "oeste":
        kk(R, "rx", [(0.55, 0), (0.64, 150, "Back.Out"), (0.7, 148), (0.74, 140), (0.78, 150), (0.86, 148), (0.9, 142), (0.94, 150), (1, 0)]); kk(R, "rz", [(0.55, 0), (0.64, 18), (0.94, 18), (1, 0)])
        kk("head", "rz", [(0.55, 0), (0.64, 6), (0.74, 0), (0.86, -5), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.7, 4), (1, 0)]); kk("head", "rx", [(0.55, 0), (0.64, 6), (1, 0)])
    elif nombre == "playa":
        kk("head", "py", [(0.55, 0), (0.62, -1.1*s, "Quad.In"), (0.74, -1.0*s), (0.84, 0.15*s, "Back.Out"), (0.92, 0), (1, 0)]); o("head", "rz", 8, 4, 0.0, 0.55, 0.74)
        kk("body", "py", [(0.55, 0), (0.62, -0.25*s), (0.84, 0.15*s), (1, 0)]); o("body", "py", 0.1*s, 6, 0.0, 0.84, 0.98); o("body", "rz", 3, 3, 0.2, 0.84, 0.98)
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.84, 70), (0.96, 40), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.84, k*30), (1, 0)])
        kf("crit2", "px", [(0, 0), (0.7, 0), (0.78, 0.8), (0.86, -0.4), (1, 0)])
    elif nombre == "arrecife":
        kk(R2 if R2 in P else R, "rz", [(0.55, 0), (0.66, 60, "Back.Out"), (0.74, 40), (0.82, 62), (0.94, 56), (1, 0)]); kk(R2 if R2 in P else R, "rx", [(0.55, 0), (0.66, 50), (0.94, 44), (1, 0)])
        kk("head", "ry", [(0.55, 0), (0.7, 26), (0.9, 24), (1, 0)]); kk("body", "ry", [(0.55, 0), (0.7, 10), (0.9, 9), (1, 0)]); kk("body", "py", [(0.55, 0), (0.66, 0.15*s), (0.8, 0), (1, 0)])
        for i, g in enumerate(("crit1", "crit2")): kf(g, "py", [(0, 0), (0.7, 0), (0.84, 1.6 + 0.5*i, "Quad.Out"), (1, 0.4)])
    elif nombre == "manglar":
        kk("head", "py", [(0.55, 0), (0.68, 0.7*s, "Quad.Out"), (0.8, 0.6*s), (0.9, 0), (1, 0)]); kk("head", "rx", [(0.55, 0), (0.68, 18), (0.84, 12), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.7, 6), (0.84, -8), (1, 0)])
        kk("legL", "rx", [(0.7, 0), (0.78, 28, "Quad.Out"), (0.88, 0), (1, 0)]); kk("body", "pz", [(0.7, 0), (0.88, -0.5), (1, 0)]); kk("body", "py", [(0.78, 0), (0.84, 0.1*s), (0.9, -0.04*s), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.78, -14), (1, 0)])
        kf("crit1", "py", [(0, 0), (0.6, 0), (0.78, 0.9, "Quad.Out"), (1, 0.2)])
    elif nombre == "otono":
        kk("head", "rx", [(0.52, 0), (0.62, 32, "Quad.Out"), (0.76, 30), (0.84, -4), (1, 0)]); kk("body", "rx", [(0.52, 0), (0.64, 10), (0.76, 10), (0.84, 0), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.52, 0), (0.64, 168, "Back.Out"), (0.76, 164), (0.86, 40), (1, 0)]); kk(g, "rz", [(0.52, 0), (0.64, k*24), (0.76, k*22), (0.86, 0), (1, 0)])
        o("body", "ry", 18, 3, 0.0, 0.84, 0.99); kf("crit1", "py", [(0, 0), (0.86, 0), (0.9, 0.4), (0.94, 0), (1, 0)])
    elif nombre == "luciernagas":
        kk("body", "rx", [(0.52, 0), (0.6, -6), (0.74, 4), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.52, 0), (0.62, 60), (0.72, 58), (0.84, 20), (1, 0)]); kk(g, "rz", [(0.52, 0), (0.62, -k*30), (0.72, -k*28), (0.86, k*40, "Back.Out"), (1, 0)])
        kk("head", "rx", [(0.52, 0), (0.62, -10), (0.8, 8), (1, 0)])
        for i, g in enumerate(("crit1", "crit2", "crit3")): kf(g, "py", [(0, 0), (0.6 + 0.08*i, 0), (0.72 + 0.08*i, 1.3, "Back.Out"), (1, 0.3)])
    elif nombre == "pantano":
        kk("body", "py", [(0.52, -0.45*s), (0.58, -0.45*s), (0.62, -0.2*s), (0.68, -0.2*s), (0.72, 0.08*s), (0.9, 0), (1, 0)])
        kk("body", "py", [(0.55, 0), (0.6, 0.12*s), (0.64, 0), (0.7, 0.16*s), (0.74, 0), (0.8, 0.2*s), (0.9, 0), (1, 0)]); kk("head", "ry", [(0.55, 0), (0.6, 24), (0.66, 24), (0.7, -22), (0.78, -22), (0.84, 8), (0.92, 0), (1, 0)])
        kk("head", "rx", [(0.55, 0), (0.6, 6), (0.7, -4), (0.84, 6), (1, 0)]); o("body", "rz", 2, 6, 0.0, 0.55, 0.9)
        for i, g in enumerate(("crit1", "crit2")): kf(g, "py", [(0, 0), (0.6 + 0.1*i, 0), (0.64 + 0.1*i, 0.5), (0.68 + 0.1*i, 0.1), (0.72 + 0.1*i, 0.6), (0.9, 0.2), (1, 0)])
    elif nombre == "hongos":
        kk("head", "py", [(0.55, 0), (0.64, 0.5*s, "Quad.Out"), (0.7, 0), (0.76, 0.5*s, "Quad.Out"), (0.82, 0), (0.88, 0.6*s, "Quad.Out"), (0.96, 0), (1, 0)])
        kk("body", "py", [(0.55, 0), (0.64, 0.1*s), (0.7, 0), (0.76, 0.1*s), (0.82, 0), (0.88, 0.14*s), (0.96, 0), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.88, 120, "Back.Out"), (0.97, 100), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.88, k*34), (1, 0)])
        kf("crit1", "py", [(0, 0), (0.7, 0), (0.84, 0.6), (1, 0)]); kf("crit2", "py", [(0, 0), (0.7, 0), (0.88, 1.0), (1, 0.3)])
    elif nombre == "cristal":
        o(R, "rz", 3, 18, 0.0, 0.5, 0.7, base=0); kk(R, "rx", [(0.55, 0), (0.68, 30), (0.74, 160, "Back.Out"), (0.9, 150), (1, 0)]); kk(R, "rz", [(0.55, 0), (0.74, 20), (0.9, 18), (1, 0)])
        kk(L, "rx", [(0.55, 0), (0.74, 20), (1, 0)]); kk("head", "rx", [(0.55, 0), (0.74, 18, "Back.Out"), (0.92, 14), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.74, 6), (0.92, 5), (1, 0)]); kk("body", "py", [(0.55, 0), (0.78, 0.12*s), (1, 0)])
        kf("crit1", "py", [(0, 0), (0.7, 0), (0.86, 1.4, "Quad.Out"), (1, 0.4)]); kf("crit2", "py", [(0, 0), (0.74, 0), (0.9, 1.0), (1, 0.2)])
    elif nombre == "ruinas":
        for i, (g, k) in enumerate(((L, -1), (R, 1))):
            kk(g, "rx", [(0.55, 0), (0.66, 100, "Back.Out"), (0.74, 60), (0.82, 110), (0.9, 70), (0.96, 80), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.66, k*40), (0.96, k*34), (1, 0)])
            o(g, "rx", 12, 3, 0.5*i, 0.66, 0.96, base=0)
        kk("body", "py", [(0.55, 0), (0.7, 0.3*s, "Quad.Out"), (0.94, 0.2*s), (1, 0)])
        kk("head", "ry", [(0.55, 0), (0.64, -22), (0.72, 22), (0.8, -22), (0.88, 22), (0.94, -10), (1, 0)]); kk("head", "rx", [(0.55, 0), (0.7, 8), (1, 0)])
    elif nombre == "volcan":
        o("body", "rz", 2.2, 12, 0.0, 0.3, 0.6)
        kk("body", "py", [(0.55, 0), (0.62, -0.5*s, "Quad.In"), (0.7, 0.35*s, "Quad.Out"), (0.8, 0), (1, 0)]); kk("body", "rx", [(0.55, 0), (0.62, -14), (0.7, 12, "Back.Out"), (0.85, 4), (1, 0)])
        kk("head", "rx", [(0.55, 0), (0.62, -8), (0.7, 40, "Back.Out"), (0.86, 30), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.62, 20), (0.7, 168, "Back.Out"), (0.86, 150), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.7, k*40), (0.86, k*34), (1, 0)])
        for i, g in enumerate(("crit1", "crit2")): kf(g, "py", [(0, 0), (0.66, 0), (0.78, 2.6 + 0.8*i, "Quad.Out"), (0.98, 0.2), (1, 0)])
    elif nombre == "tormenta":
        kk("body", "py", [(0.55, 0), (0.6, 0.5*s, "Quad.Out"), (0.68, 0), (1, 0)]); o("body", "rz", 5, 14, 0.0, 0.6, 0.68); kk("head", "rx", [(0.55, 0), (0.6, 14), (0.7, 0), (1, 0)])
        for g, k in ((L, -1), (R, 1)):
            kk(g, "rx", [(0.55, 0), (0.62, 150, "Back.Out"), (0.72, 72), (1, 0)])
            o(g, "rz", 14*k, 5, 0.0, 0.72, 0.98, base=-k*20)
        o("body", "py", 0.08*s, 5, 0.1, 0.72, 0.98)
        for i, g in enumerate(("crit2", "crit3")): kf(g, "py", [(0, 0), (0.58, 0), (0.62, 1.2), (0.7, 0), (0.76, 0.8), (0.82, 0), (1, 0)])
    elif nombre == "invierno":
        o("head", "ry", 22, 5, 0.0, 0.52, 0.66); kk("head", "rx", [(0.52, 0), (0.58, -6), (0.7, -10), (0.9, 6), (1, 0)])
        for g, k in ((L, -1), (R, 1)): kk(g, "rx", [(0.55, 0), (0.7, 62, "Quad.Out"), (0.92, 60), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.7, -k*40, "Quad.Out"), (0.92, -k*38), (1, 0)])    # brazos cruzados
        kk("body", "rx", [(0.55, 0), (0.7, -5), (0.9, -3), (1, 0)]); o("body", "py", 0.05*s, 4, 0.0, 0.7, 0.9); kf("crit1", "py", [(0, 0), (0.7, 0), (0.8, 0.3), (0.86, 0), (1, 0)])
    elif nombre == "glaciar":
        kk("body", "rx", [(0.52, 0), (0.56, -4), (0.6, -2), (0.66, -6), (0.7, 0), (1, 0)]); o("body", "rz", 1.8, 6, 0.0, 0.5, 0.7)
        kk(R, "rz", [(0.7, 0), (0.82, 86, "Quad.InOut"), (0.95, 84), (1, 0)]); kk(R, "rx", [(0.7, 0), (0.82, 8), (0.95, 8), (1, 0)])
        kk("body", "rz", [(0.7, 0), (0.82, -6), (0.95, -5), (1, 0)]); kk("head", "ry", [(0.7, 0), (0.84, 24), (0.95, 22), (1, 0)])
    elif nombre == "aurora":
        kk("head", "rx", [(0.52, 0), (0.64, 14, "Quad.Out"), (0.9, 10), (1, 0)]); kk("body", "py", [(0.55, 0), (0.7, 0.35*s), (0.9, 0.25*s), (1, 0)])
        for i, (g, k) in enumerate(((L, -1), (R, 1))):
            kk(g, "rx", [(0.55, 0), (0.68, 120, "Quad.Out"), (0.8, 60), (0.9, 130), (0.97, 90), (1, 0)]); kk(g, "rz", [(0.55, 0), (0.68, k*50), (0.8, k*30), (0.9, k*56), (1, 0)])
        o("body", "rz", 3, 1, 0.0, 0.62, 0.98); kf("crit1", "py", [(0, 0), (0.7, 0), (0.78, 0.2), (0.86, 0), (1, 0)]); kf("crit2", "py", [(0, 0), (0.64, 0), (0.84, 1.4), (1, 0.4)])
    elif nombre == "montana":
        kk("head", "rx", [(0.5, 0), (0.78, 30, "Quad.InOut"), (0.92, 26), (1, 0)]); kk("body", "rx", [(0.5, 0), (0.8, 5), (0.92, 4), (1, 0)]); kk("body", "py", [(0.5, 0), (0.8, 0.2*s), (0.92, 0.1*s), (1, 0)])
        kk(L, "rx", [(0.62, 0), (0.84, 38), (0.94, 34), (1, 0)]); kk(L, "rz", [(0.62, 0), (0.84, -10), (1, 0)]); kk("head", "ry", [(0.5, 0), (0.7, 6), (0.9, 0), (1, 0)])
        kf("crit1", "py", [(0, 0), (0.8, 0), (0.88, 0.4), (0.94, 0), (1, 0)]); kf("crit2", "py", [(0, 0), (0.7, 0), (0.9, 1.0), (1, 0.3)])
    # ================== lo común: subida desde la estatua en los canales que el gesto no tocó ==================
    o("body", "rz", 1.5, 8, 0.0, 0.03, 0.22)                                         # se agrieta y tiembla antes de moverse (igual que despertar_estatua)
    for g, v in EST.items():
        if g not in P: continue
        for i, ch in enumerate(CH):
            if abs(v[i]) < 1e-6 or (g, ch) in done: continue
            c.keys(g, ch, [(0, v[i]), (0.2, v[i]), (0.38, -v[i]*0.1, "Quad.Out"), (0.5, 0)], "Sine.InOut")
    # limpieza final: todo vuelve exactamente a neutro en t=1 (los canales de gesto ya lo hacen)
    if nombre not in ("pantano",): pass
    return c
