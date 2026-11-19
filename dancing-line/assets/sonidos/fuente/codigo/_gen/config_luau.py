# Genera GolemSonidosConfig.lua y AnimalSonidosConfig.lua (ids vacíos) desde los archivos generados.
import os, glob, json, sys
sys.path.insert(0, os.path.dirname(__file__))
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
import golems as G, animales as AM

def ids(raiz):
    out = []
    for f in sorted(glob.glob(f"{B}/{raiz}/**/*.ogg", recursive=True)):
        out.append(os.path.relpath(f, f"{B}/{raiz}")[:-4])
    return out

def tabla_ids(lst):
    return "\n".join(f'\t["{k}"] = "",' for k in lst)

# ---------- golems ----------
gl = ids("golems")
perfil = []
for k, p in G.P.items():
    vel = p.get("vel", 1.0); rango = p.get("rango", 0.25)
    cada = 2 if vel >= 1.25 else (3 if vel >= 0.8 else 4)  # parlanchines: un blip cada 2 letras; lentos: cada 4
    perfil.append(f'\t{k} = {{ cadaLetras = {cada}, variacionTono = {round(min(0.18, 0.04 + rango * 0.3), 3)}, velocidadTexto = {round(26 * (0.7 + 0.3 * vel), 1)}, '
                  f'volumenVoz = {0.55 if p["f0"] < 110 else 0.5}, pasoVolumen = {0.45 if "pesad" in p["paso"] else 0.32}, flota = {"true" if p["paso"] in ("flotar", "desliz") else "false"} }},')
open(f"{B}/roblox/GolemSonidosConfig.lua", "w").write(f'''-- Configuración de sonidos de los golems (generado por sonidos/_gen/config_luau.py).
-- 1) Sube los .ogg de sonidos/golems a Roblox (Asset Manager → Bulk Import).
-- 2) Pega cada id como "rbxassetid://123..." en IDS (la clave es la ruta del archivo sin .ogg).
--    Los ids vacíos simplemente no suenan (no da error).
return {{
	-- 3D y móvil
	DISTANCIA_MIN = 10,      -- studs a volumen completo
	DISTANCIA_MAX = 70,      -- studs en que se deja de oír (RollOff InverseTapered)
	VOLUMEN_GENERAL = 1.0,
	MAX_VOCES = 10,          -- sonidos simultáneos (todas las fuentes) antes de descartar los nuevos menos importantes
	PASOS_DISTANCIA = 45,    -- más lejos de la cámara no se reproducen pisadas
	AMBIENTE_DISTANCIA = 40, -- el bucle de criaturas solo suena cerca
	VOLUMEN = {{ voz = 0.55, emote = 0.6, paso = 0.32, sfx = 0.6, ambiente = 0.22, ding = 0.5 }},

	-- clip de animación → sonido (los emotes están en voz/, los efectos en sfx/)
	ACCIONES = {{
		saludar = "voz/emote_saludo", asentir = "voz/emote_afirmar", negar = "voz/emote_negar",
		reir = "voz/emote_risa", feliz = "voz/emote_risa", enojado = "voz/emote_enojo", triste = "voz/emote_triste",
		senalar = "voz/emote_pregunta", explicar = "voz/hablar_*", despertar = "voz/emote_sorpresa",
		dormir = "voz/emote_bostezo", sentarse = "sfx/sentarse", levantarse_sentado = "sfx/sentarse",
		emerger = "sfx/emerger", estatua = "sfx/estatua", despertar_estatua = "sfx/despertar_estatua",
	}},
	-- mientras el clip "hablar" está activo y no hay burbuja escribiendo: frases hablar_1..3 con pausas
	HABLAR = {{ clip = "hablar", pausaMin = 0.25, pausaMax = 0.8 }},
	MARCHAS = {{ caminar = 1.0, correr = 1.15 }}, -- volumen relativo de pisadas por clip

	-- personalidad → blips de diálogo
	PERFIL = {{
{chr(10).join(perfil)}
	}},

	IDS = {{
{tabla_ids(gl)}
	}},
}}
''')

# ---------- animales ----------
al = ids("animales")
talla = set(AM.TALLA_COMER["pequeno"])
amb_dormir = {"oso", "osopolar", "osezno", "oseznopolar", "panda", "pandita"}
amb_en = {"gato": '{"echado", "feliz", "sentado"}', "perro": '{"sentado"}'}
filas = []
for k, a in AM.AN.items():
    extra = []
    for c in a["extra"]:
        nombre = c + ("_bucle" if os.path.exists(f"{B}/animales/{k}/{c}_bucle.ogg") else "")
        extra.append(f'{c} = "{nombre}"')
    sets = [a["pasos"]] + AM.EXTRA_SETS.get(k, [])
    marchas = {"caminar": a["pasos"], "correr": a["pasos"], "trotar": a["pasos"], "montado_caminar": a["pasos"], "montado_trote": a["pasos"], "montado_galope": a["pasos"]}
    if "alas" in sets: marchas.update(volar="alas", planear="alas")
    if "nado" in sets: marchas.update(nadar="nado", flotar="nado")
    if a["pasos"] in ("aleteo_mariposa",): marchas.update(volar="aleteo_mariposa")
    if a["pasos"] == "rodar": marchas.update(rodar="rodar")
    if a["pasos"] == "reptante": marchas = {"caminar": "reptante", "correr": "reptante"}
    if a["pasos"] == "nado": marchas = {"nadar": "nado", "caminar": "nado", "correr": "nado"}
    m = ", ".join(f'{c} = "{s}"' for c, s in marchas.items())
    ambEn = '{"dormir"}' if k in amb_dormir else amb_en.get(k, '{"idle", "echado"}')
    filas.append(f'\t{k} = {{ talla = "{"pequeno" if k in talla else "grande"}", pasos = {{ {m} }}, extra = {{ {", ".join(extra)} }}, '
                 f'ambiente = {"true" if a["amb"] else "false"}, ambienteEn = {ambEn} }},')
open(f"{B}/roblox/AnimalSonidosConfig.lua", "w").write(f'''-- Configuración de sonidos de los 62 animales (generado por sonidos/_gen/config_luau.py).
-- Sube los .ogg de sonidos/animales y pega los ids en IDS (clave = ruta sin .ogg). Ids vacíos = silencio.
return {{
	DISTANCIA_MIN = 6,
	DISTANCIA_MAX = 50,
	VOLUMEN_GENERAL = 1.0,
	PASOS_DISTANCIA = 30,
	AMBIENTE_DISTANCIA = 28,
	VOCES_ESPONTANEAS = {{ min = 9, max = 22, distancia = 35 }}, -- cada cuánto (s) un animal en idle hace un sonido si hay un jugador cerca
	VOLUMEN = {{ voz = 0.5, paso = 0.28, sfx = 0.5, ambiente = 0.2 }},

	-- clips comunes a todos los animales → sonido (rutas relativas a la carpeta del animal, "_comun/..." = compartido)
	ACCIONES = {{
		feliz = "feliz", comer_mano = "feliz", bailar = "feliz", mirar_jugador = "voz_*", asustado = "voz_3@1.2",
		comer = "_comun/comer_<talla>", idle_sacudir = "_comun/sacudirse", despertar = "voz_1@0.9",
	}},
	DORMIR = {{ clips = {{ "dormir" }}, sonido = "_comun/dormir_<talla>_bucle" }},

	ESPECIES = {{
{chr(10).join(filas)}
	}},

	IDS = {{
{tabla_ids(al)}
	}},
}}
''')
print(len(gl), len(al))
