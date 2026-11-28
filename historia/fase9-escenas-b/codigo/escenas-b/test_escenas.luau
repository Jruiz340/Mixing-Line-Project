
-- ===== mocks mínimos de Roblox para probar EscenaCamara (la cámara, la GUI y los servicios son simulados) =====
local V3mt = {}
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x*x + y*y + z*z) }, V3mt) end
V3mt.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
Color3 = { new = function(r, g, b) return { r, g, b } end }
UDim2 = { new = function(a, b, c, d) return { a, b, c, d } end }
CFrame = { lookAt = function(a, b) return { pos = a, look = b, roll = 0 } end, Angles = function(x, y, z) return { roll = z } end }
local CFmt = { __mul = function(a, b) return { pos = a.pos, look = a.look, roll = b.roll } end }
CFrame.lookAt = function(a, b) return setmetatable({ pos = a, look = b, roll = 0 }, CFmt) end
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { CameraType = enum(), RaycastFilterType = enum(), UserInputType = enum(), KeyCode = enum() }
RaycastParams = { new = function() return {} end }
local function senal()
	local s = { _f = {} }
	function s:Connect(f) local c = { f = f, on = true }; function c:Disconnect() self.on = false end; table.insert(self._f, c); return c end
	function s:Fire(...) for _, c in self._f do if c.on then c.f(...) end end end
	return s
end
local function obj(clase)
	local o = { ClassName = clase, Name = clase, _h = {} }
	local mt = {}
	mt.__newindex = function(t, k, v) rawset(t, k, v); if k == "Parent" and v and v._h then table.insert(v._h, t) end end
	function o:Destroy() self.destruido = true end
	function o:WaitForChild(n) return self end
	return setmetatable(o, mt)
end
Instance = { new = function(c) return obj(c) end }
CAM = obj("Camera"); CAM.CameraType = "Custom"; CAM.CFrame = "cf0"; CAM.FieldOfView = 70; CAM.ViewportSize = { X = 1920, Y = 1080 }
RAYO = nil
workspace = { CurrentCamera = CAM, Raycast = function(_, o, d, p) if RAYO then return RAYO(o, d) end return nil end }
RENDER, INBEGAN, INENDED = senal(), senal(), senal()
SERV = { RunService = { RenderStepped = RENDER }, UserInputService = { InputBegan = INBEGAN, InputEnded = INENDED },
	Players = { LocalPlayer = { WaitForChild = function() return obj("PlayerGui") end } } }
game = { GetService = function(_, n) return SERV[n] end }

MODS = {}
SCRIPT = { Parent = { WaitForChild = function(_, n) return MODS[n] end } }
MODS.EscenasData = (function(script)
local require = function(x) return x end

-- EscenasData (ModuleScript) · Mixing Line · La Última Nota · Fases 8 y 9 · cámaras de C00–C20 + FB (Final B)
-- Generado por escenas-b/_gen/lua_datos.py desde escenas_datos.py. No editar a mano.
-- Formato de la biblia 12.4: planos con `t` y `dur` en GOLPES de la escena (los cortes caen en el golpe), `plano` PG/PM/PP/CONTRA/PICADO/DOLLY/ORBITA/PAN/RESPIRO, `sujeto` = ancla.
-- Cada plano se ata al índice de clips (EscenasClips): `ata = { ev, valor }` (evento) o `{ pj, clip }` (acción); el corte cae a ≤ 1 golpe de esa pista.
-- Extensiones (todas opcionales): cam (ancla de cámara: pos/mira/fov), entre (segunda ancla de cámara), dist/alto/dy/az (m. horizontal, altura de la cámara, altura mirada, giro en grados), dolly {d1,d2}, orbita {grados,sube}, sigue {a}, pan {a,k}, shake {t,amp,dur}, roll, fovFin, lineal, mundo (estado del lobby).
-- Anclas: 'zona:Nombre' (escenario, teclado, calderon, mirador, muelle, foso, eco) o `Esc_*` (PUNTOS: PROPUESTA en coordenadas de mundo; el lobby real ya tiene fuente, cerezo y cañón: sustituir por sus posiciones).
local D = {}

D.PLANOS = {
	CONTRA = { dist = 14, alto = 0.5, dy = 8, fov = 50, roll = 0 },
	DOLLY = { dist = 22, alto = 5, dy = 5, fov = 50 },
	ORBITA = { dist = 11, alto = 4, dy = 4, fov = 45 },
	PAN = { dist = 40, alto = 8, dy = 4, fov = 50 },
	PG = { dist = 75, alto = 25, dy = 0, fov = 60 },
	PICADO = { dist = 12, alto = 14, dy = 0, fov = 50 },
	PM = { dist = 12, alto = 4.25, dy = 4.25, fov = 45 },
	PP = { dist = 5, alto = 3.5, dy = 3.5, fov = 36 },
	RESPIRO = { dist = 12, alto = 4.25, dy = 4.25, fov = 45 },
}

-- marco de mundo = marco del Escenario (origen, +Z a la plaza). El cable une la estación del cañón (A) con la de la plaza (B).
D.CABLE = { A = { 30, 66, -240 }, B = { -30, 8, 40 } }

D.PUNTOS = {
	Esc_Barlovento_C17 = { pos = { 9, 0, 14 }, mira = { 0, 0, 60 }, desc = "Barlovento (C17)" },
	Esc_Baton_FB = { pos = { 0, 3.5, -16 }, desc = "punto donde Batuta tiende la batuta a Sordina (FB)" },
	Esc_Cabina_Llegada = { pos = { -30, 8, 40 }, desc = "donde frena la cabina (C09)" },
	Esc_Cable_A = { pos = { 30, 66, -240 }, desc = "estación del cañón (extremo alto del cable)" },
	Esc_Cable_B = { pos = { -30, 8, 40 }, desc = "estación de la plaza (extremo bajo del cable)" },
	Esc_Cable_U45 = { pos = { 3, 39.9, -114 }, desc = "cable a 45 %" },
	Esc_Cable_U70 = { pos = { -12, 25.4, -44 }, desc = "cable a 70 %" },
	Esc_Cable_U90 = { pos = { -24, 13.8, 12 }, desc = "cable a 90 %" },
	Esc_Cantera_C17 = { pos = { 3.5, 0, 14 }, mira = { 0, 0, 60 }, desc = "Cantera (C17)" },
	Esc_Cantera_Eco = { pos = { -7.4, -13.3, -134.7 }, mira = { -11, -11.2, -139.2 }, desc = "Cantera junto a Lucero en el estrado del Eco (C15)" },
	Esc_Cerezo = { pos = { -34, 0, 38 }, desc = "el cerezo junto a la fuente (maqueta)" },
	Esc_Compas_C03 = { pos = { 40, 0, 42 }, mira = { 30, 3, 58 }, desc = "el Golem del Compás sale de su sala y hace la reverencia (C03)" },
	Esc_Compas_Plaza = { pos = { -14, 0, 52 }, mira = { -30, 4, 38 }, desc = "el Golem del Compás espera la cabina (C09)" },
	Esc_Diapason_C17 = { pos = { -9, 0, 14 }, mira = { 0, 0, 60 }, desc = "Diapasón (C17)" },
	Esc_Dolly25_Fin = { pos = { -40, 7, 14 }, mira = { -28, 3.5, 46 }, desc = "final del dolly de las 25 teclas (C17)" },
	Esc_Dolly25_Ini = { pos = { 40, 7, 14 }, mira = { 28, 3.5, 46 }, desc = "inicio del dolly de las 25 teclas (C17)" },
	Esc_Espiral_Fin = { pos = { 150.795, 35.75, 47.17 }, desc = "escotilla de la cima (C06)" },
	Esc_Espiral_Ini = { pos = { 155.761, 5.6, 33.085 }, desc = "pie de la espiral de la Torre del Ritmo (C06)" },
	Esc_Fuente = { pos = { -22, 0, 28 }, desc = "centro de la fuente de la plaza (maqueta)" },
	Esc_G20_Barlovento = { pos = { 9, 0, 24 }, mira = { 0, 0, 70 }, desc = "Barlovento en el grupo (C20)" },
	Esc_G20_Cantera = { pos = { 4.5, 0, 26 }, mira = { 0, 0, 70 }, desc = "Cantera en el grupo (C20)" },
	Esc_G20_Centro = { pos = { 0, 0, 26 }, mira = { 0, 0, 70 }, desc = "centro del grupo que mira al cielo (C20)" },
	Esc_G20_Diapason = { pos = { -4.5, 0, 26 }, mira = { 0, 0, 70 }, desc = "Diapasón en el grupo (C20)" },
	Esc_G20_Lucero = { pos = { 0, 0, 27 }, mira = { 0, 0, 70 }, desc = "Lucero en el grupo (C20)" },
	Esc_G20_Pinta = { pos = { 2.6, 8, 27.4 }, mira = { 0, 8, 70 }, desc = "Pinta en el grupo (C20)" },
	Esc_G20_Tarabita = { pos = { -9, 0, 24 }, mira = { 0, 0, 70 }, desc = "Tarabita en el grupo (C20)" },
	Esc_GF_Barlovento = { pos = { 9, 0, 24 }, mira = { 9, 0, -30 }, desc = "Barlovento aplaude mirando al Escenario (FB)" },
	Esc_GF_Cantera = { pos = { 4.5, 0, 26 }, mira = { 4.5, 0, -30 }, desc = "Cantera aplaude mirando al Escenario (FB)" },
	Esc_GF_Diapason = { pos = { -4.5, 0, 26 }, mira = { -4.5, 0, -30 }, desc = "Diapason aplaude mirando al Escenario (FB)" },
	Esc_GF_Lucero = { pos = { 0, 0, 27 }, mira = { 0, 0, -30 }, desc = "Lucero aplaude mirando al Escenario (FB)" },
	Esc_GF_Pinta = { pos = { 2.6, 8, 27.4 }, mira = { 2.6, 8, -30 }, desc = "Pinta aplaude (FB)" },
	Esc_GF_Tarabita = { pos = { -9, 0, 24 }, mira = { -9, 0, -30 }, desc = "Tarabita aplaude mirando al Escenario (FB)" },
	Esc_Golem_Cerezo = { pos = { -30.5, 0, 34 }, mira = { -25, 3, 42 }, desc = "el Golem del Cerezo en la plaza (C05)" },
	Esc_Golem_Ruinas_Eco = { pos = { -11, -14.2, -112 }, mira = { -11, -12, -96 }, desc = "el Golem de las Ruinas guía el Eco (C15)" },
	Esc_Linea_Entra = { pos = { -72, 2.5, 30 }, mira = { -22, 2.5, 30 }, desc = "por aquí entra la línea (C01)" },
	Esc_Linea_Fin = { pos = { 2.5, 3, -4.5 }, desc = "la línea llega a Lucero (C18)" },
	Esc_Linea_Ini = { pos = { 36, 3, 34 }, desc = "la línea nace al fondo de la plaza (C18)" },
	Esc_Lucero_C02 = { pos = { 6, 0, 16 }, mira = { 0, 3, -3.6 }, desc = "Lucero frente al Escenario mirando la concha (C02)" },
	Esc_Lucero_C03 = { pos = { 14, 0, 34 }, mira = { 51, 3, 51 }, desc = "Lucero en la plaza mirando hacia la primera tecla (C03)" },
	Esc_Lucero_C14 = { pos = { 0.5, 2.6, -3.5 }, mira = { -11, 2.6, -9.5 }, desc = "Lucero muda mira a Cantera (C14)" },
	Esc_Lucero_C16 = { pos = { -9.8, -14.2, -45.2 }, mira = { -3.8, -14.2, -43.9 }, desc = "Lucero en la galería del Foso, frente a Cantera (C16)" },
	Esc_Lucero_C17 = { pos = { -3, 0, 14 }, mira = { 0, 0, 60 }, desc = "Lucero ante la fila de 25 golems (C17)" },
	Esc_Lucero_C18 = { pos = { 0, 2.6, -6 }, mira = { 0, 2.6, 30 }, desc = "Lucero muda ante Sordina (C18)" },
	Esc_Lucero_C19 = { pos = { 0, 2.6, -9 }, mira = { 0, 2.6, 30 }, desc = "Lucero canta la última nota (C19)" },
	Esc_Lucero_C20 = { pos = { 3.6, 2.6, -14 }, mira = { 0, 3.5, -19 }, desc = "Lucero recibe la batuta de Batuta (C20)" },
	Esc_Lucero_Cerezo = { pos = { -25.5, 0, 42 }, mira = { -32, 3.5, 38 }, desc = "Lucero frente al cerezo (C05)" },
	Esc_Lucero_Fuente = { pos = { -22, 1.8, 35.2 }, mira = { -22, 0, 60 }, desc = "Lucero sentada en el borde de la fuente (C01)" },
	Esc_Lucero_Plaza = { pos = { 4, 0, 24 }, mira = { 0, 3, 70 }, desc = "Lucero en la plaza, con la mano en el afro (C07)" },
	Esc_Luz_C18 = { pos = { 2.2, 12, 3.7 }, mira = { 0, 12, 30 }, desc = "la luz que Sordina no logra apagar, bajo la copa del apagavelas (C18)" },
	Esc_Mano_Duo = { pos = { -25.5, 3.6, 42 }, mira = { -32, 3.6, 38 }, desc = "mano de Lucero e hilo de la línea (C05)" },
	Esc_PG_Interior = { pos = { 0, 13, 36 }, mira = { 0, 5, -10 }, desc = "PG del interior del Calderón desde el patio (C18/C19)" },
	Esc_PG_Teclado = { pos = { 0, 20, 6 }, mira = { 0, 3, 50 }, desc = "PG del teclado de 25 golems desde la plaza (C17) — la real Camara_PG_Teclado cae dentro del Escenario" },
	Esc_Pinta_C13 = { pos = { 5, 9.6, 4.8 }, mira = { 5, 9.6, 30 }, desc = "Pinta junto a Lucero (C13)" },
	Esc_Pinta_C16 = { pos = { -9, -8.2, -48.2 }, mira = { -3.8, -8.2, -43.9 }, desc = "Pinta zumbando junto a Lucero (C16)" },
	Esc_Pinta_C17 = { pos = { -1.2, 8, 14.4 }, mira = { 0, 8, 60 }, desc = "Pinta sobre el hombro de Lucero (C17)" },
	Esc_Pinta_C19 = { pos = { 5, 9.6, -8.4 }, mira = { 5, 9.6, 30 }, desc = "Pinta junto a Lucero (C19)" },
	Esc_Pinta_C20 = { pos = { 7, 9.6, -13.6 }, mira = { 0, 9.6, -19 }, desc = "Pinta junto a Lucero (C20)" },
	Esc_Pinta_Cerezo = { pos = { -23.4, 4.4, 42.6 }, mira = { -32, 4.4, 38 }, desc = "Pinta junto a Lucero en el cerezo (C05)" },
	Esc_Pinta_Cima = { pos = { 150.256, 40, 44.379 }, mira = { 126.951, 40, 20.797 }, desc = "Pinta flotando junto a Lucero en la cima (C06)" },
	Esc_Pinta_Fuente = { pos = { -20, 7, 35 }, mira = { -20, 7, 60 }, desc = "Pinta flotando junto a Lucero (C01)" },
	Esc_Pinta_Plaza = { pos = { 6.5, 4.2, 24.5 }, mira = { 0, 4.2, 70 }, desc = "Pinta flotando junto a Lucero (C07)" },
	Esc_Plomo_Plaza = { pos = { 16, 0, 40 }, mira = { 16, 2, 34 }, desc = "el Mudo Plomo tapa un banco (C07)" },
	Esc_Raso_Plaza = { pos = { -14, 0, 44 }, mira = { -14, 3, 36 }, desc = "el Mudo Raso cubre un farol con un trapo (C07)" },
	Esc_Silueta = { pos = { 0, 56, -85 }, desc = "silueta dorada de la Directora en el arco del Calderón (C17)" },
	Esc_Sordina_C13_Alto = { pos = { 0, 0.2, 9 }, mira = { 0, 0.2, -30 }, desc = "Sordina se detiene frente a Lucero (C13)" },
	Esc_Sordina_C13_Fin = { pos = { -8, 0.2, 40 }, mira = { -8, 0.2, 80 }, desc = "Sordina se aleja (C13)" },
	Esc_Sordina_C13_Ini = { pos = { 6, 0.2, 52 }, mira = { 0, 0.2, 12 }, desc = "Sordina entra deslizándose por la plaza (C13)" },
	Esc_Sordina_C18 = { pos = { 0, 2.6, 6 }, mira = { 0, 2.6, -20 }, desc = "Sordina frente a Lucero en el interior del Calderón (C18)" },
	Esc_Sordina_C19 = { pos = { -7, 2.6, -2 }, mira = { 0, 2.6, -19 }, desc = "Sordina de pie ante la estatua de Batuta (C19)" },
	Esc_Sordina_FB = { pos = { 0, 2.6, -13 }, mira = { 0, 2.6, -40 }, desc = "Sordina dirige el silencio desde el podio (FB)" },
	Esc_Sordina_Manos = { pos = { -23.4, 9.1, -7.2 }, mira = { -23.4, 9.1, -30 }, desc = "manos de Sordina tirando de la cuerda del telón (C00, PP)" },
	Esc_Sordina_Telon = { pos = { -26, 2.6, -2.5 }, mira = { -26, 2.6, -30 }, desc = "Sordina baja el telón despacio, recuerdo (C11)" },
	Esc_Tarabita_C17 = { pos = { -14, 0, 15 }, mira = { 0, 0, 60 }, desc = "Tarabita (C17)" },
	Esc_Tarabita_Canon = { pos = { 30, 66.1, -234 }, mira = { 16, 66.1, -196 }, desc = "Doña Tarabita en la estación del cañón, manivela (C08)" },
	Esc_Tarabita_Plaza = { pos = { -30, 8, 36 }, mira = { -10, 8, 56 }, desc = "Doña Tarabita en la estación de la plaza (C09)" },
}

D.ESCENAS = {
	C00 = {
		id = "C00",
		titulo = "Apertura: «La nota última»",
		bpm = 120,
		dur = 30,
		golpes = 60,
		mundo = { calderon = 0, cielo = 3, escenario = 5, luz = 3, teclas = 25, vivos = "escenario" },
		planos = {
			{
				dur = 8,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "dirigir_acorde_final", pj = "batuta" },
				nota = "PG del Gran Teatro lleno",
			},
			{
				dur = 8,
				t = 8,
				plano = "DOLLY",
				sujeto = "PuntoNPC_Batuta",
				alto = 15,
				dy = 6,
				fov = 52,
				dolly = { 70, 26 },
				nota = "DOLLY hacia la Directora",
			},
			{
				dur = 4,
				t = 16,
				plano = "PM",
				sujeto = "PuntoNPC_Batuta",
				dist = 13,
				alto = 14,
				dy = 7,
				az = -12,
				ata = { clip = "acorde_sostenido", pj = "batuta" },
				nota = "PM de su batuta",
			},
			{
				dur = 8,
				t = 20,
				plano = "PICADO",
				sujeto = "Esc_Sordina_Telon",
				dist = 10,
				alto = 22,
				dy = 5,
				az = 0,
				ata = { clip = "bajar_telon_a_medias", pj = "sordina" },
				nota = "PICADO del telonero junto a la cuerda",
			},
			{
				dur = 4,
				t = 28,
				plano = "PP",
				sujeto = "Esc_Sordina_Manos",
				dist = 6,
				alto = 0.4,
				dy = 0,
				az = 25,
				fov = 36,
				ata = { ev = "sonido", valor = "acorde_no_se_apaga" },
				nota = "PP de sus manos temblando",
			},
			{
				dur = 8,
				t = 32,
				plano = "PM",
				sujeto = "PuntoNPC_Batuta",
				dist = 13,
				alto = 14,
				dy = 7,
				az = 12,
				ata = { clip = "no_se_apaga", pj = "batuta" },
				nota = "ella, extrañada: el acorde sigue",
			},
			{
				dur = 12,
				mundo = { vivos = "piedra_en_orden" },
				t = 40,
				plano = "PG",
				cam = "escenario:Camara_Lateral",
				ata = { ev = "vfx", valor = "golems_a_piedra" },
				nota = "los 25 golems se vuelven piedra, en orden de teclas",
			},
			{
				dur = 8,
				mundo = { calderon = 1 },
				t = 52,
				plano = "CONTRA",
				sujeto = "Calderon_Punto",
				dist = 130,
				alto = -62,
				dy = 0,
				az = 35,
				fov = 55,
				ata = { ev = "camara", valor = "calderon_baja" },
				nota = "CONTRA del Calderón bajando como un arco gris",
			},
		},
	},
	C01 = {
		id = "C01",
		titulo = "La plaza gris",
		bpm = 120,
		dur = 25,
		golpes = 50,
		mundo = {
			calderon = 1,
			cielo = 0,
			escenario = 0,
			luz = 0,
			maquetas = {
				"fuente",
			},
			teclas = 0,
			vivos = "piedra",
		},
		planos = {
			{
				dur = 8,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_Plaza_Niebla",
				fov = 62,
				ata = { ev = "camara", valor = "pg_plaza_gris" },
				nota = "PG de la plaza gris; el Calderón enorme arriba",
			},
			{
				dur = 8,
				t = 8,
				plano = "PM",
				sujeto = "Esc_Lucero_Fuente",
				dist = 11,
				alto = 3.6,
				dy = 3.2,
				az = -25,
				ata = { ev = "camara", valor = "pm_lucero_fuente" },
				nota = "PM de Lucero sentada en el borde de la fuente",
			},
			{
				dur = 6,
				t = 16,
				plano = "PP",
				sujeto = "Esc_Lucero_Fuente",
				dist = 5,
				alto = 4.2,
				dy = 3.8,
				az = -35,
				fov = 36,
				ata = { ev = "camara", valor = "pp_pinta_en_la_mano" },
				nota = "PP de Pinta posándose en su mano",
			},
			{
				dur = 14,
				t = 22,
				plano = "PM",
				sujeto = "Esc_Lucero_Fuente",
				dist = 12,
				alto = 4.6,
				dy = 4.4,
				az = -30,
				pan = { a = "Esc_Linea_Entra", k = 0.35 },
				ata = { ev = "camara", valor = "la_linea_entra" },
				nota = "la línea entra por un lado",
			},
			{
				dur = 14,
				t = 36,
				plano = "DOLLY",
				sujeto = "Esc_Lucero_Fuente",
				alto = 4.6,
				dy = 4.6,
				az = -30,
				fov = 42,
				dolly = { 13, 5.5 },
				ata = { ev = "camara", valor = "dolly_in_lucero" },
				nota = "DOLLY-IN en Lucero",
			},
		},
	},
	C02 = {
		id = "C02",
		titulo = "«Chisss.»",
		bpm = 150,
		dur = 20,
		golpes = 50,
		mundo = {
			calderon = 1,
			cielo = 0,
			concha = "cerrar_la_concha",
			escenario = 0,
			luz = 0,
			teclas = 0,
			vivos = "piedra",
		},
		planos = {
			{
				dur = 5,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { ev = "camara", valor = "pg_escenario_apagado" },
				nota = "PG del Escenario apagado",
			},
			{
				dur = 4,
				t = 5,
				plano = "PICADO",
				cam = "escenario:Camara_Picado_Concha",
				ata = { ev = "camara", valor = "picado_concha" },
				nota = "PICADO a la concha polvorienta",
			},
			{
				dur = 8,
				mundo = { concha = "asomar_de_la_concha" },
				t = 9,
				plano = "PM",
				cam = "escenario:Camara_PM_Concha",
				ata = { clip = "asomar_de_la_concha", pj = "concha" },
				nota = "PM al abrirse",
			},
			{
				dur = 7,
				mundo = { concha = "chisss" },
				t = 17,
				plano = "PP",
				cam = "escenario:Camara_PP_Libreto",
				fov = 36,
				ata = { ev = "camara", valor = "pp_mano_con_tinta" },
				nota = "PP de la mano manchada de tinta con el libreto",
			},
			{
				dur = 18,
				mundo = { concha = "idle_mirar" },
				t = 24,
				plano = "PM",
				sujeto = "PuntoNPC_Concha",
				dist = 11,
				alto = 7,
				dy = 7.2,
				az = 22,
				ata = { clip = "idle_mirar", pj = "concha" },
				nota = "PM: mira a Lucero",
			},
			{
				dur = 8,
				mundo = { concha = "cerrar_la_concha" },
				t = 42,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "cerrar_la_concha", pj = "concha" },
				nota = "PG final: cierra la concha",
			},
		},
	},
	C03 = {
		id = "C03",
		titulo = "Primera tecla",
		bpm = 120,
		dur = 25,
		golpes = 50,
		mundo = {
			calderon = 1,
			cielo = 0,
			compas = "vivo",
			concha = "idle",
			escenario = 0,
			luz = 0,
			teclas = 0,
			vivos = "piedra",
		},
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				cam = "Esc_PG_Teclado",
				ata = { ev = "camara", valor = "pg_plaza" },
				nota = "PG de la plaza",
			},
			{
				dur = 10,
				t = 6,
				plano = "PICADO",
				cam = "teclado:Camara_Picado_Teclado",
				ata = { ev = "camara", valor = "picado_gran_teclado" },
				nota = "PICADO al Gran Teclado (25 teclas grises)",
			},
			{
				dur = 8,
				mundo = { teclas = 1 },
				t = 16,
				plano = "PP",
				cam = "teclado:Camara_PP_Tecla_1",
				ata = { ev = "camara", valor = "pp_primera_tecla" },
				nota = "PP de la primera tecla que se hunde",
			},
			{
				dur = 10,
				mundo = { teclas = 1 },
				t = 24,
				plano = "DOLLY",
				cam = "teclado:Camara_Dolly_Ini",
				entre = "teclado:Camara_Dolly_Fin",
				ata = { ev = "camara", valor = "dolly_fila" },
				nota = "DOLLY por la fila de teclas",
			},
			{
				dur = 6,
				mundo = { teclas = 1 },
				t = 34,
				plano = "PM",
				sujeto = "Esc_Compas_C03",
				dist = 11,
				alto = 4.5,
				dy = 4.5,
				az = 0,
				ata = { ev = "sonido", valor = "babble:compas" },
				nota = "PM del Compás: reverencia y babble",
			},
			{
				dur = 10,
				mundo = { teclas = 1 },
				t = 40,
				plano = "PM",
				sujeto = "PuntoNPC_Concha",
				dist = 11,
				alto = 7,
				dy = 7.2,
				az = 15,
				ata = { clip = "contar_con_la_mano", pj = "concha" },
				nota = "Concha: «Faltan veinticuatro.»",
			},
		},
	},
	C05 = {
		id = "C05",
		titulo = "El primer Dúo",
		bpm = 120,
		dur = 25,
		golpes = 50,
		mundo = {
			calderon = 1,
			cielo = 1,
			escenario = 1,
			luz = 1,
			maquetas = {
				"fuente",
				"cerezo",
			},
			teclas = 3,
			vivos = "hasta3",
		},
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				sujeto = "Esc_Cerezo",
				dist = 62,
				alto = 24,
				dy = 3,
				az = 30,
				fov = 58,
				ata = { ev = "camara", valor = "pg_cerezo" },
				nota = "PG del cerezo",
			},
			{
				dur = 13,
				t = 6,
				plano = "ORBITA",
				sujeto = "Esc_Lucero_Cerezo",
				dist = 11,
				alto = 4.5,
				dy = 4.2,
				az = -70,
				orbita = { grados = -70 },
				ata = { ev = "camara", valor = "orbita_lucero_linea" },
				nota = "ÓRBITA lenta alrededor de Lucero y la línea",
			},
			{
				dur = 9,
				t = 19,
				plano = "PP",
				sujeto = "Esc_Mano_Duo",
				dist = 5,
				alto = 4,
				dy = 3.6,
				az = -40,
				fov = 36,
				ata = { ev = "camara", valor = "pp_mano_y_hilo" },
				nota = "PP de la mano de Lucero y el hilo de la línea",
			},
			{
				dur = 12,
				mundo = { grieta = 1 },
				t = 28,
				plano = "CONTRA",
				sujeto = "Calderon_Punto",
				dist = 130,
				alto = -62,
				dy = 0,
				az = 35,
				fov = 55,
				ata = { ev = "camara", valor = "picado_cielo" },
				nota = "al cielo: el Calderón se agrieta",
			},
			{
				dur = 10,
				t = 40,
				plano = "PM",
				sujeto = "Esc_Lucero_Cerezo",
				dist = 12,
				alto = 4.6,
				dy = 4.4,
				az = -20,
				nota = "PM: Lucero y el cerezo, ya en paz",
			},
		},
	},
	C06 = {
		id = "C06",
		titulo = "Primer Pulso",
		bpm = 120,
		dur = 30,
		golpes = 60,
		mundo = {
			calderon = 1,
			cielo = 1,
			escenario = 1,
			luz = 1,
			mirador = 1,
			teclas = 5,
			vivos = "hasta5",
		},
		planos = {
			{
				dur = 18,
				t = 0,
				plano = "PICADO",
				sujeto = "Esc_Espiral_Ini",
				dist = 32,
				alto = 26,
				dy = 0,
				fov = 50,
				orbita = { grados = 220 },
				sigue = { a = "Esc_Espiral_Fin" },
				ata = { ev = "camara", valor = "picado_espiral" },
				nota = "subida en PICADO por la espiral de plataformas",
			},
			{
				dur = 10,
				t = 18,
				plano = "PG",
				sujeto = "PuntoNPC_Lucero_Llegada",
				dist = 42,
				alto = 15,
				dy = 4,
				az = 180,
				fov = 60,
				ata = { ev = "camara", valor = "pg_mundo_calderon" },
				nota = "PG de todo el mundo: el Calderón enorme al fondo",
			},
			{
				dur = 12,
				t = 28,
				plano = "PP",
				cam = "mirador:Camara_Cartel",
				ata = { ev = "camara", valor = "pp_cartel" },
				nota = "PP del cartel: «Gran Función de Despedida»",
			},
			{
				dur = 20,
				t = 40,
				plano = "CONTRA",
				sujeto = "Antena_Punta",
				dist = 16,
				alto = -24,
				dy = 0,
				fov = 52,
				roll = -3,
				ata = { ev = "camara", valor = "contra_linea_pulso" },
				nota = "CONTRA de la línea lanzando un pulso",
			},
		},
	},
	C07 = {
		id = "C07",
		titulo = "Una silueta",
		bpm = 150,
		dur = 15,
		golpes = 38,
		mundo = {
			calderon = 1,
			cielo = 0,
			escenario = 1,
			luz = 0,
			niebla = 0.004,
			teclas = 5,
			vivos = "hasta5",
		},
		planos = {
			{ dur = 8, t = 0, plano = "PG", cam = "escenario:Camara_Plaza_Niebla", fov = 60, nota = "PG de la plaza en niebla" },
			{
				dur = 13,
				t = 8,
				plano = "PM",
				sujeto = "Esc_Lucero_Plaza",
				dist = 10,
				alto = 4.4,
				dy = 4.2,
				az = -40,
				ata = { clip = "asustarse", pj = "pinta" },
				nota = "PM: Pinta ve la silueta y se esconde en el afro",
			},
			{
				dur = 7,
				t = 21,
				plano = "CONTRA",
				sujeto = "PuntoNPC_Sordina_Lejos",
				dist = 62,
				alto = 0.8,
				dy = 9,
				fov = 45,
				roll = 3,
				ata = { clip = "apagar", pj = "sordina" },
				nota = "CONTRA muy lejano: el cono torcido y la capa de telón",
			},
			{
				dur = 10,
				mundo = { luz_off = 1 },
				t = 28,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { ev = "vfx", valor = "luz_escenario_off" },
				nota = "se apaga una luz del Escenario",
			},
		},
	},
	C08 = {
		id = "C08",
		titulo = "La cabina",
		bpm = 120,
		dur = 20,
		golpes = 40,
		mundo = {
			calderon = 1,
			cielo = 2,
			escenario = 1,
			luz = 2,
			maquetas = {
				"canon",
			},
			teclas = 5,
			vivos = "hasta5",
		},
		planos = {
			{
				dur = 4,
				mundo = { cabina = 0.55 },
				t = 0,
				plano = "PG",
				sujeto = "Esc_Tarabita_Canon",
				dist = 70,
				alto = 24,
				dy = -4,
				az = 30,
				fov = 60,
				ata = { ev = "camara", valor = "pg_canon" },
				nota = "PG del cañón",
			},
			{
				dur = 6,
				mundo = { cabina = 0.55 },
				t = 4,
				plano = "PAN",
				sujeto = "Esc_Cable_U70",
				dist = 46,
				alto = 10,
				dy = 0,
				az = 90,
				fov = 50,
				pan = { a = "Esc_Cable_U45", k = 1 },
				ata = { ev = "camara", valor = "pan_cable" },
				nota = "PAN lateral siguiendo el cable",
			},
			{
				dur = 4,
				mundo = { cabina = 0.45 },
				t = 10,
				plano = "PM",
				sujeto = "Esc_Cable_U45",
				dist = 15,
				alto = 3,
				dy = 1.5,
				az = 70,
				ata = { ev = "modelo", valor = "cabina_llega_sola" },
				nota = "PM de la cabina vacía que llega sola",
			},
			{
				dur = 4,
				mundo = { cabina = 0.3 },
				t = 14,
				plano = "PP",
				sujeto = "Esc_Tarabita_Canon",
				dist = 6,
				alto = 4.4,
				dy = 3,
				az = 40,
				fov = 36,
				ata = { ev = "camara", valor = "pp_tarabita_manivela" },
				nota = "PP de Tarabita girando la manivela",
			},
			{
				dur = 8,
				mundo = { cabina = 0.2 },
				t = 18,
				plano = "PM",
				sujeto = "Esc_Tarabita_Canon",
				dist = 12,
				alto = 5.6,
				dy = 5,
				az = 30,
				ata = { clip = "llamar_a_montar", pj = "tarabita" },
				nota = "PM: «¡Móntate, mija, que el cable aguanta!»",
			},
			{
				dur = 14,
				mundo = { cabina = 0.2 },
				t = 26,
				plano = "RESPIRO",
				sujeto = "Esc_Tarabita_Canon",
				dist = 27,
				alto = 6,
				dy = 5.4,
				az = 28,
				ata = { clip = "escuchar_el_cable", pj = "tarabita" },
				nota = "RESPIRO: «Del otro lado se oye algo»",
			},
		},
	},
	C09 = {
		id = "C09",
		titulo = "Cabina llena",
		bpm = 120,
		dur = 25,
		golpes = 50,
		mundo = {
			cabina = 0.45,
			calderon = 1,
			cielo = 2,
			escenario = 1,
			golems_cabina = 10,
			luz = 2,
			maquetas = {
				"canon",
			},
			teclas = 10,
			vivos = "hasta10",
		},
		planos = {
			{
				dur = 16,
				mundo = { cabina = 0.5 },
				t = 0,
				plano = "PG",
				sujeto = "Calderon_Punto",
				dist = 125,
				alto = -68,
				dy = -4,
				fov = 60,
				ata = { ev = "camara", valor = "pg_cielo" },
				nota = "PG del cielo: la cabina cruza el arco del Calderón",
			},
			{
				dur = 8,
				mundo = { cabina = 0.9 },
				t = 16,
				plano = "PM",
				sujeto = "Esc_Cable_U90",
				dist = 16,
				alto = 2,
				dy = 2,
				az = 65,
				sigue = { a = "Esc_Cabina_Llegada" },
				ata = { ev = "camara", valor = "pm_cabina_10_golems" },
				nota = "PM de la cabina con los 10 golems asomados",
			},
			{
				dur = 12,
				mundo = { cabina = 0.99 },
				t = 24,
				plano = "DOLLY",
				sujeto = "Esc_Compas_Plaza",
				alto = 5,
				dy = 5,
				az = 30,
				fov = 46,
				dolly = { 17, 6 },
				ata = { ev = "camara", valor = "dolly_in_compas" },
				nota = "llegada: DOLLY-IN al Compás",
			},
			{
				dur = 14,
				mundo = { cabina = 0.99 },
				t = 36,
				plano = "PM",
				sujeto = "Esc_Tarabita_Plaza",
				dist = 13,
				alto = 7.5,
				dy = 8,
				az = 25,
				ata = { clip = "presentar_cabina", pj = "tarabita" },
				nota = "Tarabita: «Vean pues.»",
			},
		},
	},
	C10 = {
		id = "C10",
		titulo = "La corchea del mar",
		bpm = 150,
		dur = 20,
		golpes = 50,
		mundo = { boyas = { 1, 2, 3 }, cielo = 2, luz = 2, muelle = 2, sin_lobby1 = 1, suelo = "agua" },
		planos = {
			{
				dur = 5,
				t = 0,
				plano = "PG",
				cam = "muelle:Camara_PG_Muelle",
				ata = { ev = "camara", valor = "pg_mar_quieto" },
				nota = "PG del lago quieto",
			},
			{
				dur = 14,
				t = 5,
				plano = "CONTRA",
				cam = "muelle:Camara_Contra_Muelle",
				ata = { ev = "camara", valor = "contra_capitana_proa" },
				nota = "CONTRA de la Capitana en la proa",
			},
			{
				dur = 4,
				t = 19,
				plano = "PP",
				sujeto = "muelle:PuntoNPC_Diapason_Proa",
				dist = 8.5,
				alto = 2.4,
				dy = 2,
				az = 55,
				fov = 40,
				ata = { ev = "camara", valor = "pp_diapason_bota" },
				nota = "PP: golpea la bota con el diapasón",
			},
			{
				dur = 5,
				mundo = { anillos = 1 },
				t = 23,
				plano = "PICADO",
				cam = "muelle:Camara_Picado_Muelle",
				ata = { ev = "vfx", valor = "anillos_vibracion" },
				nota = "PICADO: anillos de vibración sobre el agua",
			},
			{
				dur = 12,
				mundo = { anillos = 1 },
				t = 28,
				plano = "PM",
				sujeto = "muelle:PuntoNPC_Diapason_Proa",
				dist = 12,
				alto = 4.4,
				dy = 4.25,
				az = 60,
				ata = { clip = "afinar_el_mar", pj = "diapason" },
				nota = "PM de la Capitana afinando el mar",
			},
			{
				dur = 10,
				mundo = { anillos = 1, cielo = 2, muelle = 5 },
				t = 40,
				plano = "PG",
				cam = "muelle:Camara_PG_Muelle",
				ata = { ev = "sonido", valor = "mar_afinado" },
				nota = "PG: el mar afinado",
			},
		},
	},
	C11 = {
		id = "C11",
		titulo = "El telón (recuerdo)",
		bpm = 90,
		dur = 30,
		golpes = 45,
		mundo = { calderon = 1, cielo = 1, escenario = 3, luz = 1, teclas = 11, vivos = "hasta11" },
		planos = {
			{
				dur = 8,
				t = 0,
				plano = "PM",
				sujeto = "teclado:Golem_arrecife",
				dist = 11,
				alto = 3.68,
				dy = 3.68,
				az = 0,
				ata = { clip = "despertar_historia", pj = "golem:arrecife" },
				nota = "PM del Golem del Arrecife, que despierta de memoria",
			},
			{
				dur = 10,
				mundo = {
					calderon = 0,
					cielo = 2,
					escenario = 5,
					luz = 2,
					sepia = 1,
					teclas = 0,
					vivos = "escenario",
				},
				t = 8,
				plano = "PM",
				sujeto = "Esc_Sordina_Telon",
				dist = 14,
				alto = 7,
				dy = 7,
				az = 0,
				ata = { ev = "vfx", valor = "recuerdo_sepia" },
				nota = "RECUERDO en sepia: Sordina baja el telón despacio",
			},
			{
				dur = 9,
				mundo = {
					calderon = 0,
					cielo = 2,
					escenario = 5,
					luz = 2,
					sepia = 1,
					teclas = 0,
					vivos = "escenario",
				},
				t = 18,
				plano = "PP",
				sujeto = "Esc_Sordina_Telon",
				dist = 9,
				alto = 3.6,
				dy = 3.2,
				az = -30,
				fov = 40,
				nota = "PP de sus manos en la cuerda del telón",
			},
			{
				dur = 6,
				mundo = {
					calderon = 0,
					cielo = 2,
					escenario = 5,
					luz = 2,
					sepia = 1,
					teclas = 0,
					vivos = "escenario",
				},
				t = 27,
				plano = "RESPIRO",
				sujeto = "Esc_Sordina_Telon",
				dist = 20,
				alto = 7,
				dy = 7,
				az = 75,
				ata = { clip = "escuchar", pj = "sordina" },
				nota = "RESPIRO: Sordina escucha",
			},
			{
				dur = 12,
				mundo = {
					calderon = 0,
					cielo = 2,
					escenario = 5,
					luz = 2,
					sepia = 1,
					teclas = 0,
					vivos = "escenario",
				},
				t = 33,
				plano = "PP",
				sujeto = "Esc_Sordina_Telon",
				dist = 5,
				alto = 8.7,
				dy = 8.7,
				az = 0,
				fov = 36,
				ata = { ev = "camara", valor = "pp_ojos" },
				nota = "PP a los ojos de Sordina",
			},
		},
	},
	C12 = {
		id = "C12",
		titulo = "La Capitana y el manglar",
		bpm = 90,
		dur = 25,
		golpes = 38,
		mundo = { boyas = { 1, 2, 3 }, cielo = 3, luz = 3, muelle = 3, sin_lobby1 = 1, suelo = "agua" },
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				cam = "muelle:Camara_PG_Muelle",
				ata = { ev = "camara", valor = "pg_manglar_atardecer" },
				nota = "PG del muelle al atardecer, con el Golem del Manglar en la orilla",
			},
			{
				dur = 5,
				t = 6,
				plano = "PM",
				sujeto = "muelle:PuntoNPC_Diapason",
				dist = 11,
				alto = 4.4,
				dy = 4.25,
				az = 170,
				ata = { ev = "camara", valor = "pm_capitana_espaldas" },
				nota = "PM de la Capitana de espaldas (mira el mar)",
			},
			{
				dur = 9,
				t = 11,
				plano = "PP",
				sujeto = "muelle:PuntoNPC_Diapason",
				dist = 5.5,
				alto = 4.6,
				dy = 4.6,
				az = 15,
				fov = 36,
				ata = { clip = "decir_con_pena", pj = "diapason" },
				nota = "PP: «lo del manglar»",
			},
			{
				dur = 5,
				t = 20,
				plano = "PP",
				sujeto = "muelle:PuntoNPC_Lucero_Llegada",
				dist = 5,
				alto = 3,
				dy = 2.6,
				az = -25,
				fov = 36,
				ata = { ev = "camara", valor = "pp_lucero_suelo" },
				nota = "PP de Lucero mirando al suelo",
			},
			{
				dur = 4,
				t = 25,
				plano = "PM",
				sujeto = "muelle:PuntoNPC_Diapason",
				dist = 11,
				alto = 4.4,
				dy = 4.25,
				az = -20,
				ata = { clip = "decir_con_pena", pj = "diapason" },
				nota = "PM de la Capitana: segunda pena",
			},
			{
				dur = 9,
				t = 29,
				plano = "RESPIRO",
				sujeto = "muelle:PuntoNPC_Lucero_Llegada",
				dist = 20,
				alto = 4.5,
				dy = 3,
				az = 65,
				ata = { clip = "mirar_al_suelo", pj = "lucero" },
				nota = "RESPIRO: Lucero mira al suelo",
			},
		},
	},
	C13 = {
		id = "C13",
		titulo = "Sordina apaga a Pinta y a Lucero",
		bpm = 100,
		dur = 40,
		golpes = 67,
		mundo = { calderon = 1, cielo = 1, escenario = 3, luz = 1, teclas = 15, vivos = "hasta15" },
		planos = {
			{
				dur = 4,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "idle", pj = "lucero" },
				nota = "PG: Lucero espera en el Escenario",
			},
			{
				dur = 10,
				t = 4,
				plano = "CONTRA",
				cam = "escenario:Camara_Contra_Sordina",
				roll = -3,
				ata = { clip = "caminar", pj = "sordina" },
				nota = "CONTRA: Sordina se desliza hacia ella",
			},
			{
				dur = 10,
				t = 14,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Lucero_Escenario",
				dist = 17,
				alto = 4.5,
				dy = 4.5,
				az = -80,
				fov = 50,
				ata = { clip = "escuchar", pj = "lucero" },
				nota = "PM de perfil: Lucero y Sordina frente a frente",
			},
			{
				dur = 7,
				t = 24,
				plano = "PP",
				sujeto = "escenario:PuntoNPC_Lucero_Escenario",
				dist = 9,
				alto = 3.2,
				dy = 3,
				az = -90,
				fov = 44,
				ata = { clip = "acercar_dedo", pj = "sordina" },
				nota = "PP: el dedo de Sordina a los labios de Lucero",
			},
			{
				dur = 8,
				t = 31,
				plano = "PP",
				sujeto = "Esc_Pinta_C13",
				dist = 4.5,
				alto = 1.2,
				dy = 0,
				az = 30,
				fov = 36,
				ata = { clip = "apagarse", pj = "pinta" },
				nota = "PP: Pinta se apaga",
			},
			{
				dur = 6,
				t = 39,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Lucero_Escenario",
				dist = 13,
				alto = 4.2,
				dy = 3.6,
				az = -70,
				ata = { ev = "modelo", valor = "lucero->lucero_muda" },
				nota = "PM: Lucero queda muda",
			},
			{
				dur = 9,
				t = 45,
				plano = "CONTRA",
				sujeto = "Esc_Sordina_C13_Alto",
				dist = 11,
				alto = 4,
				dy = 8,
				az = 30,
				roll = -3,
				ata = { clip = "pedir_perdon", pj = "sordina" },
				nota = "CONTRA: Sordina pide perdón",
			},
			{
				dur = 13,
				t = 54,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "alejarse_lento", pj = "sordina" },
				nota = "PG: Sordina se aleja; la música se corta",
			},
		},
	},
	C14 = {
		id = "C14",
		titulo = "Cantera abre el Foso",
		bpm = 120,
		dur = 30,
		golpes = 60,
		mundo = {
			calderon = 1,
			cielo = 4,
			escenario = 4,
			foso = 3,
			luz = 4,
			teclas = 15,
			vivos = "hasta15",
		},
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { ev = "camara", valor = "pg_escenario_noche" },
				nota = "PG nocturno del Escenario",
			},
			{
				dur = 4,
				t = 6,
				plano = "PICADO",
				cam = "escenario:Camara_Picado_Trampilla",
				ata = { ev = "camara", valor = "picado_trampilla" },
				nota = "PICADO a la trampilla",
			},
			{
				dur = 9,
				t = 10,
				plano = "PM",
				cam = "escenario:Camara_PM_Cantera",
				ata = { ev = "camara", valor = "pm_cantera_golpeando" },
				nota = "PM de Cantera golpeando: tac, tac-tac, tac",
			},
			{
				dur = 7,
				t = 19,
				plano = "PM",
				sujeto = "Esc_Lucero_C14",
				dist = 10,
				alto = 3.4,
				dy = 3.2,
				az = -20,
				ata = { clip = "entender_toques", pj = "lucero_muda" },
				nota = "PM de Lucero muda entendiendo los toques",
			},
			{
				dur = 7,
				t = 26,
				plano = "PP",
				sujeto = "escenario:PuntoNPC_Cantera_Trampilla",
				dist = 6,
				alto = 3.8,
				dy = 1,
				az = -30,
				fov = 36,
				ata = { clip = "toques_tac", pj = "cantera" },
				nota = "PP: la mano de Cantera sobre la trampilla",
			},
			{
				dur = 7,
				t = 33,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Cantera_Trampilla",
				dist = 10,
				alto = 4.6,
				dy = 4.5,
				az = 40,
				ata = { clip = "invitar_a_bajar", pj = "cantera" },
				nota = "PM: Cantera invita a bajar",
			},
			{
				dur = 6,
				mundo = { subsuelo = 1 },
				t = 40,
				plano = "PG",
				sujeto = "foso:Escalera_Fin",
				dist = 16,
				alto = 3,
				dy = 7,
				az = 0,
				fov = 55,
				ata = { clip = "caminar", pj = "cantera" },
				nota = "PG desde la Galería hacia la escalera: Cantera empieza a bajar",
			},
			{
				dur = 4,
				mundo = { subsuelo = 1, tictac = 1 },
				t = 46,
				plano = "PP",
				sujeto = "foso:PuntoNPC_Tictac",
				dist = 4.5,
				alto = 4.4,
				dy = 4.4,
				az = 0,
				fov = 36,
				ata = { ev = "camara", valor = "pp_ojo_laton_tictac" },
				nota = "PP al ojo de latón de Tictac",
			},
			{
				dur = 10,
				t = 50,
				plano = "PM",
				sujeto = "Esc_Lucero_C14",
				dist = 11,
				alto = 3.4,
				dy = 3.2,
				az = 30,
				ata = { clip = "asentir", pj = "lucero_muda" },
				nota = "PM: Lucero asiente y se prepara a bajar",
			},
		},
	},
	C15 = {
		id = "C15",
		titulo = "El Eco y los seis murales",
		bpm = 100,
		dur = 50,
		golpes = 84,
		mundo = { cielo = 0, eco = 4, luz = 0, paginas = { 1, 2, 3, 4, 5, 6, 7 }, sin_lobby1 = 1, subsuelo = 1 },
		planos = {
			{
				dur = 5,
				t = 0,
				plano = "PG",
				cam = "eco:Camara_PG_Eco",
				ata = { clip = "idle", pj = "golem:ruinas" },
				nota = "PG de la Cámara del Eco desde la entrada, con el Golem de las Ruinas",
			},
			{
				dur = 13,
				t = 5,
				plano = "ORBITA",
				cam = "eco:Camara_Mural_1",
				orbita = { grados = 8 },
				ata = { clip = "marcar_compas", pj = "batuta" },
				nota = "mural 1: Batuta marca el compás",
			},
			{
				dur = 12,
				t = 18,
				plano = "PP",
				cam = "eco:Camara_Mural_2",
				ata = { clip = "bajar_telon_despacio", pj = "sordina" },
				nota = "mural 2: Sordina baja el telón",
			},
			{
				dur = 13,
				t = 30,
				plano = "PP",
				cam = "eco:Camara_Mural_3",
				ata = { ev = "camara", valor = "mural_3" },
				nota = "mural 3",
			},
			{
				dur = 14,
				t = 43,
				plano = "PP",
				cam = "eco:Camara_Mural_4",
				ata = { clip = "manos_en_la_cabeza", pj = "sordina" },
				nota = "mural 4: Sordina con las manos en la cabeza",
			},
			{
				dur = 11,
				t = 57,
				plano = "PP",
				cam = "eco:Camara_Mural_5",
				ata = { clip = "corte_de_golpe", pj = "batuta" },
				nota = "mural 5: Batuta corta de golpe",
			},
			{
				dur = 5,
				t = 68,
				plano = "PP",
				cam = "eco:Camara_Mural_6",
				ata = { ev = "camara", valor = "mural_6" },
				nota = "mural 6",
			},
			{
				dur = 11,
				t = 73,
				plano = "PM",
				sujeto = "eco:PuntoNPC_Lucero_Eco",
				dist = 12,
				alto = 4,
				dy = 3,
				az = -20,
				ata = { clip = "bajar_la_cabeza", pj = "lucero" },
				nota = "PM: Lucero y Cantera bajan la cabeza",
			},
		},
	},
	C16 = {
		id = "C16",
		titulo = "Lucero recupera la voz",
		bpm = 100,
		dur = 35,
		golpes = 59,
		mundo = { cielo = 0, faroles = { 1, 2, 3, 4, 5, 6, 7, 8 }, foso = 3, luz = 0, sin_lobby1 = 1, subsuelo = 1 },
		planos = {
			{
				dur = 5,
				t = 0,
				plano = "PM",
				sujeto = "Esc_Lucero_C16",
				dist = 12,
				alto = 3.4,
				dy = 3,
				az = 90,
				ata = { ev = "camara", valor = "pm_lucero" },
				nota = "PM de Lucero muda en la galería",
			},
			{
				dur = 7,
				t = 5,
				plano = "PP",
				sujeto = "Esc_Lucero_C16",
				dist = 3.6,
				alto = 2.85,
				dy = 2.85,
				az = 10,
				fov = 36,
				ata = { ev = "camara", valor = "pp_boca" },
				nota = "PP a su boca: intenta cantar",
			},
			{
				dur = 4,
				t = 12,
				plano = "PP",
				sujeto = "Esc_Pinta_C16",
				dist = 3.2,
				alto = -0.6,
				dy = -0.9,
				az = 20,
				fov = 36,
				ata = { ev = "camara", valor = "pp_pinta_zumbando" },
				nota = "PP de Pinta zumbando a ritmo",
			},
			{
				dur = 7,
				t = 16,
				plano = "PM",
				sujeto = "Esc_Lucero_C16",
				dist = 13,
				alto = 4.2,
				dy = 4,
				az = -90,
				ata = { ev = "camara", valor = "pm_las_dos" },
				nota = "PM de las dos: Lucero tararea",
			},
			{
				dur = 9,
				t = 23,
				plano = "PP",
				sujeto = "Esc_Lucero_C16",
				dist = 4.2,
				alto = 3,
				dy = 2.9,
				az = 15,
				fov = 36,
				ata = { ev = "modelo", valor = "lucero_muda->lucero" },
				nota = "PP: Lucero recupera la voz y canta «Sigue.»",
			},
			{
				dur = 4,
				t = 32,
				plano = "PM",
				cam = "foso:Camara_PM_Cantera",
				ata = { clip = "golpe_unico", pj = "cantera" },
				nota = "PM de Cantera: un solo golpe",
			},
			{
				dur = 4,
				mundo = { foso = 4 },
				t = 36,
				plano = "CONTRA",
				cam = "foso:Camara_Techo",
				ata = { ev = "camara", valor = "picado_techo_se_derrite" },
				nota = "plano al techo: el fieltro se derrite (la ancla real mira hacia arriba)",
			},
			{
				dur = 10,
				mundo = { foso = 4 },
				t = 40,
				plano = "PM",
				sujeto = "Esc_Lucero_C16",
				dist = 12,
				alto = 3.6,
				dy = 3.2,
				az = 90,
				ata = { clip = "feliz", pj = "lucero" },
				nota = "PM: Lucero feliz",
			},
			{
				dur = 9,
				mundo = { foso = 4 },
				t = 50,
				plano = "PG",
				cam = "foso:Camara_PG_Galeria",
				nota = "PG de la Galería, ya con el fieltro cayendo",
			},
		},
	},
	C17 = {
		id = "C17",
		titulo = "Las 25 teclas",
		bpm = 120,
		dur = 40,
		golpes = 80,
		mundo = {
			calderon = 1,
			cielo = 3,
			escenario = 5,
			luz = 3,
			maquetas = {
				"silueta",
			},
			teclas = 25,
			vivos = "fila",
		},
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				cam = "Esc_PG_Teclado",
				ata = { ev = "camara", valor = "pg_plaza" },
				nota = "PG de la plaza con los 25 golems de piedra",
			},
			{
				dur = 51,
				t = 6,
				plano = "DOLLY",
				cam = "Esc_Dolly25_Ini",
				entre = "Esc_Dolly25_Fin",
				ata = { ev = "camara", valor = "dolly_25_teclas" },
				nota = "DOLLY lateral a lo largo de las 25 teclas, una nota por golem",
			},
			{
				dur = 5,
				t = 57,
				plano = "PM",
				sujeto = "teclado:Fila_01_compas",
				dist = 11,
				alto = 4.5,
				dy = 4.5,
				az = 40,
				ata = { clip = "saludar", pj = "golem:compas" },
				nota = "PM: el Compás saluda",
			},
			{
				dur = 8,
				t = 62,
				plano = "PG",
				cam = "escenario:Camara_Plaza_Niebla",
				ata = { ev = "camara", valor = "pg_todos_juntos" },
				nota = "PG: los cinco aplauden con la fila",
			},
			{
				dur = 10,
				t = 70,
				plano = "PG",
				cam = "calderon:Camara_PG_Cielo",
				ata = { ev = "vfx", valor = "silueta_dorada_directora" },
				nota = "PG del cielo: la silueta dorada en el arco",
			},
		},
	},
	C18 = {
		id = "C18",
		titulo = "Sordina no puede apagar",
		bpm = 80,
		dur = 45,
		golpes = 60,
		mundo = { calderon = 0, cielo = 5, escenario = 0, luz = 5, teclas = 0, vivos = "piedra" },
		planos = {
			{
				dur = 8,
				t = 0,
				plano = "PG",
				cam = "Esc_PG_Interior",
				ata = { clip = "idle", pj = "sordina" },
				nota = "PG del interior del Calderón: Sordina y Lucero",
			},
			{
				dur = 5,
				t = 8,
				plano = "CONTRA",
				sujeto = "Esc_Sordina_C18",
				dist = 14,
				alto = 0.8,
				dy = 9,
				az = 35,
				roll = 3,
				ata = { clip = "quedate", pj = "sordina" },
				nota = "CONTRA: «Quédate»",
			},
			{
				dur = 6,
				t = 13,
				plano = "PM",
				sujeto = "Esc_Lucero_C18",
				dist = 11,
				alto = 3.4,
				dy = 3.2,
				az = -25,
				ata = { clip = "negar", pj = "lucero_muda" },
				nota = "PM: Lucero niega con la cabeza",
			},
			{
				dur = 5,
				mundo = { luz_c18 = 1 },
				t = 19,
				plano = "PP",
				sujeto = "Esc_Luz_C18",
				dist = 5,
				alto = 2,
				dy = 1,
				az = 30,
				fov = 36,
				ata = { clip = "apagar_dudando", pj = "sordina" },
				nota = "PP: el apagavelas baja sobre la luz",
			},
			{
				dur = 5,
				mundo = { luz_c18 = 1 },
				t = 24,
				plano = "PP",
				sujeto = "Esc_Luz_C18",
				dist = 4,
				alto = 0.8,
				dy = 0.2,
				az = 75,
				fov = 36,
				ata = { ev = "vfx", valor = "luz_no_se_apaga" },
				nota = "PP: la luz no se apaga",
			},
			{
				dur = 6,
				t = 29,
				plano = "PM",
				sujeto = "Esc_Sordina_C18",
				dist = 12,
				alto = 8,
				dy = 9,
				az = 20,
				ata = { clip = "para_que_terminar", pj = "sordina" },
				nota = "PM de Sordina: «¿para qué terminar?»",
			},
			{
				dur = 5,
				mundo = { linea = "auto" },
				t = 35,
				plano = "PG",
				cam = "escenario:Camara_Lateral",
				ata = { ev = "camara", valor = "linea_avanza" },
				nota = "PG lateral: la línea avanza hacia el Escenario",
			},
			{
				dur = 20,
				mundo = { linea = "auto" },
				t = 40,
				plano = "RESPIRO",
				sujeto = "Esc_Lucero_C18",
				dist = 26,
				alto = 3.6,
				dy = 3,
				az = -15,
				ata = { clip = "mirar_al_suelo", pj = "lucero_muda" },
				nota = "RESPIRO: Lucero mira al suelo",
			},
		},
	},
	C19 = {
		id = "C19",
		titulo = "La última nota",
		bpm = 72,
		dur = 60,
		golpes = 72,
		mundo = { calderon = 0, cielo = 5, escenario = 0, luz = 5, teclas = 0, vivos = "piedra" },
		planos = {
			{
				dur = 6,
				t = 0,
				plano = "PG",
				cam = "Esc_PG_Interior",
				ata = { clip = "cantar_la_ultima_nota", pj = "lucero" },
				nota = "PG: Lucero canta la última nota",
			},
			{
				dur = 8,
				t = 6,
				plano = "PP",
				sujeto = "Esc_Lucero_C19",
				dist = 5.5,
				alto = 3.1,
				dy = 3.1,
				az = 15,
				fov = 36,
				nota = "PP de Lucero cantando",
			},
			{
				dur = 12,
				t = 14,
				plano = "DOLLY",
				sujeto = "Esc_Lucero_C19",
				alto = 3,
				dy = 3,
				az = 0,
				fov = 55,
				dolly = { 8, 70 },
				orbita = { grados = 0, sube = 38 },
				ata = { clip = "terminar_la_nota", pj = "lucero" },
				nota = "DOLLY-OUT con grúa: el silencio de 4 segundos",
			},
			{
				dur = 5,
				t = 26,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 11,
				alto = 7,
				dy = 7.5,
				az = 10,
				ata = { clip = "despertar_estatua", pj = "batuta_dormida" },
				nota = "PM: la estatua de Batuta despierta",
			},
			{
				dur = 5,
				t = 31,
				plano = "PP",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 6,
				alto = 8.2,
				dy = 8.4,
				az = 8,
				fov = 36,
				ata = { ev = "modelo", valor = "batuta_dormida->batuta" },
				nota = "PP: abre los ojos",
			},
			{
				dur = 7,
				t = 36,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 12,
				alto = 6.5,
				dy = 7,
				az = -12,
				ata = { clip = "agradecer", pj = "batuta" },
				nota = "PM: Batuta agradece",
			},
			{
				dur = 5,
				t = 43,
				plano = "CONTRA",
				sujeto = "Esc_Sordina_C19",
				dist = 14,
				alto = 0.8,
				dy = 9,
				az = 30,
				roll = 3,
				ata = { clip = "inclinar_cono", pj = "sordina" },
				nota = "CONTRA: Sordina inclina el cono",
			},
			{
				dur = 8,
				t = 48,
				plano = "PM",
				sujeto = "Esc_Sordina_C19",
				dist = 12,
				alto = 8,
				dy = 8.5,
				az = -20,
				ata = { clip = "sentir_el_final", pj = "sordina" },
				nota = "PM: Sordina siente el final",
			},
			{
				dur = 5,
				t = 56,
				plano = "PP",
				sujeto = "Esc_Sordina_C19",
				dist = 6,
				alto = 7,
				dy = 8,
				az = 35,
				fov = 38,
				ata = { clip = "soltar_apagavelas", pj = "sordina" },
				nota = "PP: suelta el apagavelas",
			},
			{
				dur = 5,
				t = 61,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Sordina_Butaca",
				dist = 10,
				alto = 3.5,
				dy = 3.5,
				az = -30,
				ata = { clip = "sentarse_en_la_butaca", pj = "sordina" },
				nota = "PM: Sordina se sienta en la butaca",
			},
			{
				dur = 6,
				mundo = { cielo = 3, escenario = 5, luz = 3, teclas = 25, vivos = "escenario" },
				t = 66,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "aplaudir", pj = "batuta" },
				nota = "PG: la sala vuelve a color y aplaude",
			},
		},
	},
	C20 = {
		id = "C20",
		titulo = "El pase de la batuta",
		bpm = 110,
		dur = 60,
		golpes = 110,
		mundo = { calderon = 0, cielo = 3, escenario = 5, luz = 3, teclas = 25, vivos = "hasta25" },
		planos = {
			{
				dur = 15,
				t = 0,
				plano = "PG",
				cam = "escenario:Camara_PG_Escenario",
				ata = { clip = "sentado_escuchando", pj = "sordina" },
				nota = "PG: Sordina escucha desde la butaca",
			},
			{
				dur = 14,
				t = 15,
				plano = "PM",
				cam = "escenario:Camara_PM_Concha",
				ata = { ev = "camara", valor = "pm_concha_sale" },
				nota = "PM: Concha sale de su concha",
			},
			{
				dur = 9,
				t = 29,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 13,
				alto = 6.5,
				dy = 7,
				az = 15,
				ata = { clip = "entregar_batuta", pj = "batuta" },
				nota = "PM: Batuta entrega la batuta",
			},
			{
				dur = 6,
				t = 38,
				plano = "PP",
				sujeto = "escenario:PuntoNPC_Concha",
				dist = 5,
				alto = 3.6,
				dy = 3.2,
				az = 15,
				fov = 38,
				ata = { clip = "reir_bajito", pj = "concha" },
				nota = "PP: Concha ríe bajito",
			},
			{
				dur = 11,
				t = 44,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 11,
				alto = 6,
				dy = 7.5,
				az = -10,
				ata = { clip = "decir_sabio", pj = "batuta" },
				nota = "PM: Batuta dice lo sabio",
			},
			{
				dur = 18,
				t = 55,
				plano = "PP",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 6,
				alto = 8.2,
				dy = 8.4,
				az = 0,
				fov = 36,
				ata = { clip = "mirar_a_la_linea", pj = "batuta" },
				nota = "PP: Batuta mira a la línea",
			},
			{
				dur = 14,
				t = 73,
				plano = "CONTRA",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 16,
				alto = 1,
				dy = 9,
				az = -30,
				ata = { clip = "abrir_mangas", pj = "batuta" },
				nota = "CONTRA: Batuta abre las mangas",
			},
			{
				dur = 23,
				t = 87,
				plano = "ORBITA",
				sujeto = "Esc_G20_Centro",
				dist = 12,
				alto = 5,
				dy = 7,
				az = 0,
				orbita = { grados = 80, sube = 6 },
				ata = { clip = "mirar_al_cielo", pj = "tarabita" },
				nota = "ORBITA alrededor del grupo que mira al cielo",
			},
		},
	},
	FB = {
		id = "FB",
		titulo = "Final B · el silencio dirigido",
		bpm = 72,
		dur = 40,
		golpes = 48,
		mundo = { calderon = 0, cielo = 3, escenario = 5, luz = 3, teclas = 25, vivos = "hasta25" },
		planos = {
			{
				dur = 5,
				t = 0,
				plano = "PM",
				cam = "escenario:Camara_PM_Concha",
				ata = { clip = "coser_el_compas", pj = "concha" },
				nota = "PM: Concha cose el compás",
			},
			{
				dur = 4,
				t = 5,
				plano = "PM",
				sujeto = "escenario:PuntoNPC_Batuta",
				dist = 13,
				alto = 6.5,
				dy = 7,
				az = -15,
				ata = { clip = "tender_la_batuta", pj = "batuta" },
				nota = "PM: Batuta tiende la batuta",
			},
			{
				dur = 5,
				t = 9,
				plano = "PP",
				sujeto = "Esc_Baton_FB",
				dist = 7,
				alto = 3.5,
				dy = 3.5,
				az = 90,
				fov = 36,
				ata = { ev = "atrezo", valor = "transferir:batuta" },
				nota = "PP: la batuta pasa de una mano a otra",
			},
			{
				dur = 6,
				t = 14,
				plano = "CONTRA",
				sujeto = "Esc_Sordina_FB",
				dist = 10,
				alto = 3.5,
				dy = 9,
				az = 50,
				roll = 3,
				ata = { clip = "dirigir_silencio", pj = "sordina" },
				nota = "CONTRA: Sordina dirige el silencio",
			},
			{
				dur = 7,
				mundo = { eco = 4, finalb = 1, paginas = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, subsuelo = 1 },
				t = 20,
				plano = "PG",
				cam = "eco:Camara_Contra_Campana",
				ata = { ev = "sonido", valor = "silencio_dirigido_4s" },
				nota = "INSERTO (propuesta editorial): la campana del Eco en silencio",
			},
			{
				dur = 9,
				t = 27,
				plano = "PM",
				sujeto = "Esc_Sordina_FB",
				dist = 12,
				alto = 7.5,
				dy = 8,
				az = -10,
				ata = { clip = "inclinar_cono", pj = "sordina" },
				nota = "PM: Sordina inclina el cono; aplauso de la sala",
			},
			{ dur = 12, t = 36, plano = "DOLLY", cam = "escenario:Camara_PG_Escenario", dolly = { 66, 92 }, nota = "DOLLY-OUT lento: la sala aplaude" },
		},
	},
}

-- C04 · plantilla de despertar (4 planos): {campo} se rellena con D.DESPERTAR[clave]; instanciar con EscenaRunner.escenaC04(clave)
D.PLANTILLA_C04 = {
	id = "C04",
	titulo = "Despertar de golem (plantilla)",
	bpm = 150,
	dur = 14,
	golpes = 35,
	planos = {
		{
			dur = 4,
			t = 0,
			plano = "PG",
			sujeto = "{lugar}",
			dist = 60,
			alto = 22,
			dy = 3,
			az = 25,
			fov = 58,
			ata = { ev = "camara", valor = "pg_lugar" },
			nota = "(1) PG del lugar con el golem de piedra",
		},
		{
			dur = 4,
			t = 4,
			plano = "{tipo2}",
			sujeto = "{lugar}",
			dolly = { 16, 8 },
			ata = { ev = "camara", valor = "contra_cara" },
			nota = "(2) PICADO/CONTRA lento hacia su cara",
		},
		{
			dur = 20,
			t = 8,
			plano = "PM",
			sujeto = "{lugar}",
			dist = 11,
			shake = { dur = 0.3, t = 0, amp = 0.15 },
			ata = { clip = "despertar_historia", pj = "golem:{golem}" },
			nota = "(3) PM: abre los ojos y hace su clip de despertar",
		},
		{
			dur = 7,
			t = 28,
			plano = "PM",
			sujeto = "{tecla}",
			dist = 12,
			shake = { dur = 0.3, t = 0, amp = 0.15 },
			ata = { ev = "camara", valor = "corte_tecla" },
			nota = "(4) CORTE en el golpe: su tecla se hunde y suena su nota",
		},
	},
}

D.DESPERTAR = {
	arrecife = {
		cap = 12,
		golem = "arrecife",
		lugar = "teclado:Golem_arrecife",
		tecla = "teclado:Nota_12",
		altura = 5.94,
		tipo2 = "PICADO",
		dyPM = 3.68,
		ancla = "Golem_arrecife",
	},
	aurora = {
		cap = 24,
		golem = "aurora",
		lugar = "teclado:Golem_aurora",
		tecla = "teclado:Nota_24",
		altura = 10.18,
		tipo2 = "CONTRA",
		dyPM = 6.31,
		ancla = "Golem_aurora",
	},
	bambu = {
		cap = 5,
		golem = "bambu",
		lugar = "teclado:Golem_bambu",
		tecla = "teclado:Nota_05",
		altura = 10.58,
		tipo2 = "CONTRA",
		dyPM = 6.56,
		ancla = "Golem_bambu",
	},
	cerezo = {
		cap = 4,
		golem = "cerezo",
		lugar = "teclado:Golem_cerezo",
		tecla = "teclado:Nota_04",
		altura = 9.13,
		tipo2 = "CONTRA",
		dyPM = 5.66,
		ancla = "Golem_cerezo",
	},
	compas = {
		cap = 1,
		golem = "compas",
		lugar = "teclado:Golem_compas",
		tecla = "teclado:Nota_01",
		altura = 9.27,
		tipo2 = "CONTRA",
		dyPM = 5.75,
		ancla = "Golem_compas",
	},
	cristal = {
		cap = 18,
		golem = "cristal",
		lugar = "teclado:Golem_cristal",
		tecla = "teclado:Nota_18",
		altura = 10.25,
		tipo2 = "CONTRA",
		dyPM = 6.35,
		ancla = "Golem_cristal",
	},
	desierto = {
		cap = 8,
		golem = "desierto",
		lugar = "teclado:Golem_desierto",
		tecla = "teclado:Nota_08",
		altura = 10.18,
		tipo2 = "CONTRA",
		dyPM = 6.31,
		ancla = "Golem_desierto",
	},
	girasoles = {
		cap = 3,
		golem = "girasoles",
		lugar = "teclado:Golem_girasoles",
		tecla = "teclado:Nota_03",
		altura = 5.76,
		tipo2 = "PICADO",
		dyPM = 3.57,
		ancla = "Golem_girasoles",
	},
	glaciar = {
		cap = 23,
		golem = "glaciar",
		lugar = "teclado:Golem_glaciar",
		tecla = "teclado:Nota_23",
		altura = 9.38,
		tipo2 = "CONTRA",
		dyPM = 5.82,
		ancla = "Golem_glaciar",
	},
	hongos = {
		cap = 17,
		golem = "hongos",
		lugar = "teclado:Golem_hongos",
		tecla = "teclado:Nota_17",
		altura = 7.16,
		tipo2 = "PICADO",
		dyPM = 4.44,
		ancla = "Golem_hongos",
	},
	invierno = {
		cap = 22,
		golem = "invierno",
		lugar = "teclado:Golem_invierno",
		tecla = "teclado:Nota_22",
		altura = 8.36,
		tipo2 = "PICADO",
		dyPM = 5.18,
		ancla = "Golem_invierno",
	},
	luciernagas = {
		cap = 15,
		golem = "luciernagas",
		lugar = "teclado:Golem_luciernagas",
		tecla = "teclado:Nota_15",
		altura = 5.33,
		tipo2 = "PICADO",
		dyPM = 3.3,
		ancla = "Golem_luciernagas",
	},
	manglar = {
		cap = 13,
		golem = "manglar",
		lugar = "teclado:Golem_manglar",
		tecla = "teclado:Nota_13",
		altura = 7.45,
		tipo2 = "PICADO",
		dyPM = 4.62,
		ancla = "Golem_manglar",
	},
	montana = {
		cap = 25,
		golem = "montana",
		lugar = "teclado:Golem_montana",
		tecla = "teclado:Nota_25",
		altura = 9.6,
		tipo2 = "CONTRA",
		dyPM = 5.95,
		ancla = "Golem_montana",
	},
	oasis = {
		cap = 9,
		golem = "oasis",
		lugar = "teclado:Golem_oasis",
		tecla = "teclado:Nota_09",
		altura = 5.38,
		tipo2 = "PICADO",
		dyPM = 3.34,
		ancla = "Golem_oasis",
	},
	oeste = {
		cap = 10,
		golem = "oeste",
		lugar = "teclado:Golem_oeste",
		tecla = "teclado:Nota_10",
		altura = 9.12,
		tipo2 = "CONTRA",
		dyPM = 5.66,
		ancla = "Golem_oeste",
	},
	otono = {
		cap = 14,
		golem = "otono",
		lugar = "teclado:Golem_otono",
		tecla = "teclado:Nota_14",
		altura = 6.2,
		tipo2 = "PICADO",
		dyPM = 3.84,
		ancla = "Golem_otono",
	},
	pantano = {
		cap = 16,
		golem = "pantano",
		lugar = "teclado:Golem_pantano",
		tecla = "teclado:Nota_16",
		altura = 4.05,
		tipo2 = "PICADO",
		dyPM = 2.51,
		ancla = "Golem_pantano",
	},
	playa = {
		cap = 11,
		golem = "playa",
		lugar = "teclado:Golem_playa",
		tecla = "teclado:Nota_11",
		altura = 10.42,
		tipo2 = "CONTRA",
		dyPM = 6.46,
		ancla = "Golem_playa",
	},
	primavera = {
		cap = 2,
		golem = "primavera",
		lugar = "teclado:Golem_primavera",
		tecla = "teclado:Nota_02",
		altura = 9.41,
		tipo2 = "CONTRA",
		dyPM = 5.83,
		ancla = "Golem_primavera",
	},
	ruinas = {
		cap = 19,
		golem = "ruinas",
		lugar = "teclado:Golem_ruinas",
		tecla = "teclado:Nota_19",
		altura = 8.2,
		tipo2 = "PICADO",
		dyPM = 5.09,
		ancla = "Golem_ruinas",
	},
	sabana = {
		cap = 7,
		golem = "sabana",
		lugar = "teclado:Golem_sabana",
		tecla = "teclado:Nota_07",
		altura = 8.5,
		tipo2 = "CONTRA",
		dyPM = 5.27,
		ancla = "Golem_sabana",
	},
	selva = {
		cap = 6,
		golem = "selva",
		lugar = "teclado:Golem_selva",
		tecla = "teclado:Nota_06",
		altura = 7.84,
		tipo2 = "PICADO",
		dyPM = 4.86,
		ancla = "Golem_selva",
	},
	tormenta = {
		cap = 21,
		golem = "tormenta",
		lugar = "teclado:Golem_tormenta",
		tecla = "teclado:Nota_21",
		altura = 7.76,
		tipo2 = "PICADO",
		dyPM = 4.81,
		ancla = "Golem_tormenta",
	},
	volcan = {
		cap = 20,
		golem = "volcan",
		lugar = "teclado:Golem_volcan",
		tecla = "teclado:Nota_20",
		altura = 11.19,
		tipo2 = "CONTRA",
		dyPM = 6.94,
		ancla = "Golem_volcan",
	},
}

-- Fase 9: quién está en cada escena nueva y dónde (para quien construya la escena). pj + anc (fijo) o de/a/ta/tb (camina entre dos anclas); t0/t1 en segundos de la escena.
D.REPARTO = {
	C10 = {
		{ anc = "muelle:PuntoNPC_Diapason_Proa", pj = "diapason" },
	},
	C11 = {
		{ anc = "Esc_Sordina_Telon", pj = "sordina", t0 = 5 },
	},
	C12 = {
		{ anc = "muelle:PuntoNPC_Diapason", pj = "diapason" },
		{ anc = "muelle:PuntoNPC_Lucero_Llegada", pj = "lucero" },
	},
	C13 = {
		{ anc = "escenario:PuntoNPC_Lucero_Escenario", pj = "lucero", t1 = 23 },
		{ anc = "escenario:PuntoNPC_Lucero_Escenario", pj = "lucero_muda", t0 = 23 },
		{ anc = "Esc_Pinta_C13", pj = "pinta" },
		{ a = "Esc_Sordina_C13_Alto", de = "Esc_Sordina_C13_Ini", pj = "sordina", t1 = 32, ta = 2, tb = 9.5 },
		{ a = "Esc_Sordina_C13_Fin", de = "Esc_Sordina_C13_Alto", pj = "sordina", t0 = 32, ta = 32, tb = 40 },
	},
	C14 = {
		{ anc = "escenario:PuntoNPC_Cantera_Trampilla", pj = "cantera", t1 = 20 },
		{
			a = "foso:Escalera_Inicio",
			de = "escenario:PuntoNPC_Cantera_Trampilla",
			pj = "cantera",
			t0 = 20,
			t1 = 21.5,
			ta = 20,
			tb = 21.5,
		},
		{ a = "foso:Escalera_Fin", de = "foso:Escalera_Inicio", pj = "cantera", t0 = 21.5, ta = 21.5, tb = 33.6 },
		{ anc = "Esc_Lucero_C14", pj = "lucero_muda" },
	},
	C15 = {
		{ anc = "eco:PuntoNPC_Lucero_Eco", pj = "lucero" },
		{ anc = "Esc_Cantera_Eco", pj = "cantera" },
	},
	C16 = {
		{ anc = "foso:PuntoNPC_Cantera", pj = "cantera" },
		{ anc = "Esc_Lucero_C16", pj = "lucero_muda", t1 = 13.4 },
		{ anc = "Esc_Lucero_C16", pj = "lucero", t0 = 13.4 },
		{ anc = "Esc_Pinta_C16", pj = "pinta" },
	},
	C17 = {
		{ anc = "Esc_Lucero_C17", pj = "lucero" },
		{ anc = "Esc_Pinta_C17", pj = "pinta" },
		{ anc = "Esc_Tarabita_C17", pj = "tarabita" },
		{ anc = "Esc_Diapason_C17", pj = "diapason" },
		{ anc = "Esc_Cantera_C17", pj = "cantera" },
		{ anc = "Esc_Barlovento_C17", pj = "barlovento" },
		{ anc = "escenario:PuntoNPC_Concha", pj = "concha" },
	},
	C18 = {
		{ anc = "Esc_Sordina_C18", pj = "sordina" },
		{ anc = "Esc_Lucero_C18", pj = "lucero_muda" },
	},
	C19 = {
		{ anc = "escenario:PuntoNPC_Batuta", pj = "batuta_dormida", t1 = 26 },
		{ anc = "escenario:PuntoNPC_Batuta", pj = "batuta", t0 = 26 },
		{ anc = "Esc_Lucero_C19", pj = "lucero" },
		{ anc = "Esc_Pinta_C19", pj = "pinta" },
		{ anc = "Esc_Sordina_C19", pj = "sordina", t1 = 47 },
		{ a = "escenario:PuntoNPC_Sordina_Butaca", de = "Esc_Sordina_C19", pj = "sordina", t0 = 47, ta = 47.5, tb = 50.4 },
	},
	C20 = {
		{ anc = "escenario:PuntoNPC_Sordina_Butaca", pj = "sordina" },
		{ anc = "escenario:PuntoNPC_Batuta", pj = "batuta" },
		{ anc = "escenario:PuntoNPC_Concha", pj = "concha" },
		{ anc = "Esc_Lucero_C20", pj = "lucero", t1 = 44 },
		{ a = "Esc_G20_Lucero", de = "Esc_Lucero_C20", pj = "lucero", t0 = 44, ta = 44, tb = 47 },
		{ anc = "Esc_Pinta_C20", pj = "pinta", t1 = 44 },
		{ a = "Esc_G20_Pinta", de = "Esc_Pinta_C20", pj = "pinta", t0 = 44, ta = 44, tb = 47 },
		{ anc = "Esc_G20_Tarabita", pj = "tarabita" },
		{ anc = "Esc_G20_Diapason", pj = "diapason" },
		{ anc = "Esc_G20_Cantera", pj = "cantera" },
		{ anc = "Esc_G20_Barlovento", pj = "barlovento" },
	},
	FB = {
		{ anc = "escenario:PuntoNPC_Sordina_Butaca", pj = "sordina", t1 = 1 },
		{ a = "Esc_Sordina_FB", de = "escenario:PuntoNPC_Sordina_Butaca", pj = "sordina", t0 = 1, ta = 1, tb = 5.6 },
		{ anc = "escenario:PuntoNPC_Batuta", pj = "batuta" },
		{ anc = "escenario:PuntoNPC_Concha", pj = "concha" },
		{ anc = "Esc_GF_Lucero", pj = "lucero" },
		{ anc = "Esc_GF_Pinta", pj = "pinta" },
		{ anc = "Esc_GF_Tarabita", pj = "tarabita" },
		{ anc = "Esc_GF_Diapason", pj = "diapason" },
		{ anc = "Esc_GF_Cantera", pj = "cantera" },
		{ anc = "Esc_GF_Barlovento", pj = "barlovento" },
	},
}
D.GOLEMS_ESCENA = {
	C11 = {
		{
			"arrecife",
			"teclado:Golem_arrecife",
			3,
		},
	},
	C12 = {
		{
			"manglar",
			"muelle:Golem_manglar_Orilla",
			4,
		},
	},
	C15 = {
		{
			"ruinas",
			"Esc_Golem_Ruinas_Eco",
			4,
		},
	},
}

D.ORDEN_C04 = {
	"compas",
	"primavera",
	"girasoles",
	"cerezo",
	"bambu",
	"selva",
	"sabana",
	"desierto",
	"oasis",
	"oeste",
	"playa",
	"arrecife",
	"manglar",
	"otono",
	"luciernagas",
	"pantano",
	"hongos",
	"cristal",
	"ruinas",
	"volcan",
	"tormenta",
	"invierno",
	"glaciar",
	"aurora",
	"montana",
}

return D

end)(SCRIPT)
MODS.EscenasMundo = (function(script)
local require = function(x) return x end

-- EscenasMundo (ModuleScript) · Mixing Line · Fase 8 · resolución de anclas en el marco de MUNDO (el del Escenario: origen, +Z hacia la plaza).
-- Puro (sin APIs de Roblox, números en vez de Vector3). Une: anclas de las zonas del Lobby 1 y 2 (en su composición) + anclas propias `Esc_*` (EscenasData.PUNTOS).
--   local Mundo = require(...EscenasMundo)
--   local resolver = Mundo.nuevo({ escenario = ZonaEscenarioData, teclado = ZonaTecladoData, calderon = CalderonData, mirador = ZonaMiradorData }, EscenasData)
--   resolver("escenario:Camara_PG_Escenario") --> { pos = {x,y,z}, mira = {x,y,z}?, fov = number? }
-- En el juego, con el lobby ya construido, usar Mundo.desdeLobby(buscar) donde buscar(nombre) devuelve el Attachment (CL.ancla de ConstruirLobby1/2).
local Mundo = {}

Mundo.ORDEN = { "escenario", "teclado", "calderon", "mirador", "muelle", "foso", "eco" }
-- misma composición que Lobby1Logica.COMPOSICION y Lobby2Logica.COMPOSICION (el teclado: giro 180° alrededor del centro del arco, que cae en z = 0)
Mundo.COMPOSICION = ({
	escenario = { pos = { 0, 0, 0 }, yaw = 0 },
	teclado = { pos = { 0, 0, 60 }, yaw = 180 },
	calderon = { pos = { 0, 42, -85 }, yaw = 0 },
	mirador = { pos = { 150, 35.6, 40 }, yaw = 50.2 },
	muelle = { pos = { -170, 0, 70 }, yaw = 90 },
	foso = { pos = { -11, -14.16, -54.9 }, yaw = 0 },
	eco = { pos = { -11, -14.16, -96.2 }, yaw = 0 }, -- foso + camaraEco.enFoso (0, 0, -41.3)
} :: any) :: { [string]: { pos: { number }, yaw: number } }

export type Ancla = { pos: { number }, mira: { number }?, fov: number? }

-- giro de yaw grados alrededor de +Y (igual que CFrame.Angles(0, yaw, 0))
function Mundo.giroY(v: { number }, yaw: number): { number }
	local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	return { v[1] * c + v[3] * s, v[2], -v[1] * s + v[3] * c }
end

function Mundo.aMundo(zona: string, p: { number }): { number }
	local k = Mundo.COMPOSICION[zona]
	local q = Mundo.giroY(p, k.yaw)
	return { q[1] + k.pos[1], q[2] + k.pos[2], q[3] + k.pos[3] }
end

-- zonas = { [clave] = módulo Data con .anclas = { {name, pos, mira?, fov?} } }; extras = EscenasData (PUNTOS); opciones.marco = { pos, yaw } si el lobby se construyó con otro marco
function Mundo.nuevo(zonas: { [string]: any }, extras: any?, opciones: any?): (string) -> Ancla
	local marco = opciones and opciones.marco
	local function aM(p: { number }): { number }
		if not marco then return p end
		local q = Mundo.giroY(p, marco.yaw or 0)
		return { q[1] + marco.pos[1], q[2] + marco.pos[2], q[3] + marco.pos[3] }
	end
	local porZona: { [string]: { [string]: Ancla } } = {}
	for _, z in Mundo.ORDEN do
		local data = zonas[z]
		if data then
			local t = {}
			for _, a in data.anclas do
				local e: Ancla = { pos = aM(Mundo.aMundo(z, a.pos)) }
				if a.mira then e.mira = aM(Mundo.aMundo(z, a.mira)) end
				if a.fov then e.fov = a.fov end
				t[a.name] = e
			end
			porZona[z] = t
		end
	end
	local propios: { [string]: Ancla } = {}
	if extras and extras.PUNTOS then
		for n, a in extras.PUNTOS do propios[n] = { pos = aM(a.pos), mira = if a.mira then aM(a.mira) else nil, fov = a.fov } end
	end
	return function(nombre: string): Ancla
		local p = propios[nombre]
		if p then return p end
		local z, n = string.match(nombre, "^(%a+):(.+)$")
		if z and n then
			local t = porZona[z]
			local a = t and t[n]
			assert(a, "[EscenasMundo] ancla desconocida: " .. nombre)
			return a
		end
		for _, zz in Mundo.ORDEN do
			local t = porZona[zz]
			if t and t[nombre] then return t[nombre] end
		end
		error("[EscenasMundo] ancla desconocida: " .. nombre)
	end
end

-- Con el lobby construido: buscar(nombre, zona?) -> Attachment? (zona = 'escenario'|'teclado'|… si el nombre iba como 'zona:Nombre'; p. ej. function(n) return CL1.ancla(lobby1, n) or CL2.ancla(lobby2, n) end). Los Esc_* siguen saliendo de EscenasData.PUNTOS
-- (o de `propios`, una tabla nombre -> Attachment/BasePart con el objeto real del lobby para sustituir una propuesta).
function Mundo.desdeLobby(buscar: (string, string?) -> any?, extras: any?, propios: { [string]: any }?): (string) -> Ancla
	local function deAtt(at: any): Ancla
		local wp, look = at.WorldPosition, at.WorldCFrame.LookVector
		local a: Ancla = { pos = { wp.X, wp.Y, wp.Z }, mira = { wp.X + look.X * 100, wp.Y + look.Y * 100, wp.Z + look.Z * 100 } }
		local f = at:GetAttribute("FOV")
		if f then a.fov = f end
		return a
	end
	return function(nombre: string): Ancla
		if propios and propios[nombre] then return deAtt(propios[nombre]) end
		if extras and extras.PUNTOS and extras.PUNTOS[nombre] then
			local a = extras.PUNTOS[nombre]
			return { pos = a.pos, mira = a.mira }
		end
		local z, n = string.match(nombre, "^(%a+):(.+)$")
		local at = buscar(n or nombre, z)
		assert(at, "[EscenasMundo] ancla desconocida: " .. nombre)
		return deAtt(at)
	end
end

return Mundo

end)(SCRIPT)
MODS.EscenaRunner = (function(script)
local require = function(x) return x end

-- EscenaRunner (ModuleScript) · Mixing Line · La Última Nota · Fase 8 · solver de cámara + reproductor de las escenas de EscenasData.
-- PURO: sin APIs de Roblox (números y tablas {x,y,z}); se prueba con Luau/Lune. El enlace con workspace.CurrentCamera está en EscenaCamara.lua.
-- Todo es determinista (nada aleatorio): el temblor es una onda seno con envolvente lineal.
--
--   local R = require(...EscenaRunner)
--   local c = R.compilar(R.escena("C03"))                      -- golpes -> segundos; "C04:compas" instancia la plantilla de despertar
--   local est = R.camara(c, t, resolver)                        -- { pos, look, fov, roll, plano, golpe, corte, letterbox }
--   local ctrl = R.jugar("C03", { resolver = resolver, alCamara = function(est) ... end, alTerminar = ... })
--   ctrl.paso(dt)   -- cada fotograma;  ctrl.alEvento(ev, valor)  -- resincroniza con onEvento de Sombra.escena / GolemHistoria.escena
local Datos = require(script.Parent:WaitForChild("EscenasData")) :: any
local R = {}

export type Estado = { pos: { number }, look: { number }, fov: number, roll: number, plano: number, golpe: number, corte: boolean, letterbox: number }

R.PLANOS = Datos.PLANOS
R.ROLL_MAX = 3         -- 12.4: Roll ±3°
R.FOV_MIN, R.FOV_MAX = 35, 65
R.MIN_GOLPES = 4       -- 12.4: un plano dura al menos 4 golpes
R.TOLERANCIA = 1.0     -- el corte cae a ≤ 1 golpe de la pista del índice a la que se ata
R.LETTERBOX_ENTRA, R.LETTERBOX_SALE = 0.5, 0.5   -- 12.4: 2.35:1, entra en 0.5 s y sale en 0.5 s

-- ------------------------------------------------------------------ matemáticas
local function ease(u: number, lineal: boolean?): number
	u = math.min(1, math.max(0, u))
	if lineal then return u end
	return u * u * (3 - 2 * u)
end
local function lerp3(a: { number }, b: { number }, t: number): { number }
	return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end
local function giroY(v: { number }, yaw: number): { number }
	local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	return { v[1] * c + v[3] * s, v[2], -v[1] * s + v[3] * c }
end
local function dir0(S: any): { number }
	if S.mira then
		local dx, dz = S.mira[1] - S.pos[1], S.mira[3] - S.pos[3]
		local n = math.sqrt(dx * dx + dz * dz)
		if n > 1e-6 then return { dx / n, 0, dz / n } end
	end
	return { 0, 0, 1 }
end
R.ease, R.giroY = ease, giroY

-- ------------------------------------------------------------------ escenas
local function copiar(v: any): any
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in v do t[k] = copiar(x) end
	return t
end
local function sustituir(v: any, d: any): any
	if type(v) == "string" then
		local solo = string.match(v, "^{(%w+)}$")
		if solo then return d[solo] end
		return (string.gsub(v, "{(%w+)}", function(k) return tostring(d[k]) end))
	elseif type(v) == "table" then
		local t = {}
		for k, x in v do t[k] = sustituir(x, d) end
		return t
	end
	return v
end

-- plantilla C04 con los datos de un golem (25 variantes por datos)
function R.escenaC04(clave: string): any
	local d = Datos.DESPERTAR[clave]
	assert(d, "[EscenaRunner] golem desconocido: " .. clave)
	local e = sustituir(Datos.PLANTILLA_C04, d)
	e.id = "C04:" .. clave
	local p2 = e.planos[2]
	local h = d.altura
	if p2.plano == "CONTRA" then
		p2.dist, p2.alto, p2.dolly, p2.fov, p2.roll = 14, 0.8, { 16, 8 }, 50, 3
		p2.dy = math.floor(h * 0.78 * 100 + 0.5) / 100
	else
		p2.dist, p2.alto, p2.dy, p2.dolly, p2.fov = 12, math.floor((h + 6) * 100 + 0.5) / 100, math.floor(h * 0.7 * 100 + 0.5) / 100, { 16, 8 }, 50
	end
	e.planos[3].alto, e.planos[3].dy = d.dyPM, d.dyPM
	return e
end

function R.escena(id: string): any
	local clave = string.match(id, "^C04:(.+)$")
	if clave then return R.escenaC04(clave) end
	local e = Datos.ESCENAS[id]
	assert(e, "[EscenaRunner] escena desconocida: " .. id)
	return e
end

-- golpes -> segundos. Devuelve una copia con spb (segundos por golpe), tS y durS en cada plano.
function R.compilar(e: any): any
	local spb = 60 / e.bpm
	local c = { id = e.id, bpm = e.bpm, spb = spb, golpes = e.golpes, dur = e.golpes * spb, titulo = e.titulo, mundo = e.mundo, planos = {} }
	for i, p in e.planos do
		local q = copiar(p)
		q.tS = p.t * spb
		q.durS = p.dur * spb
		q.i = i
		c.planos[i] = q
	end
	return c
end

-- defaults del tipo de plano (12.4) + fov de la ancla de cámara
function R.normalizar(p: any, fovAncla: number?): any
	local base = Datos.PLANOS[p.plano]
	assert(base, "[EscenaRunner] plano desconocido: " .. tostring(p.plano))
	local q = table.clone(p)
	for _, k in { "dist", "alto", "dy" } do
		if q[k] == nil then q[k] = base[k] end
	end
	if q.az == nil then q.az = 0 end
	if q.roll == nil then q.roll = base.roll or 0 end
	if q.fov == nil then q.fov = fovAncla or base.fov end
	return q
end

-- ------------------------------------------------------------------ solver
-- cámara en el golpe `bRel` (0..dur) del plano p; spb = segundos por golpe (para el temblor)
function R.solve(p0: any, bRel: number, resolver: (string) -> any, spb: number): { pos: { number }, look: { number }, fov: number, roll: number }
	local p = p0
	if not p._n then
		local fa = nil
		if p0.cam then fa = resolver(p0.cam).fov end
		p = R.normalizar(p0, fa)
	end
	local u = if p.dur <= 0 then 0 else math.min(1, math.max(0, bRel / p.dur))
	local e = ease(u, p.lineal)
	local pos: { number }, look: { number }
	local fov = p.fov
	if p.cam then
		local Ca = resolver(p.cam)
		local S = if p.sujeto then resolver(p.sujeto) else nil
		local pos0 = Ca.pos
		local look0 = Ca.mira or (if S then S.pos else pos0)
		if p.entre then
			local C2 = resolver(p.entre)
			pos = lerp3(pos0, C2.pos, e)
			look = lerp3(look0, C2.mira or C2.pos, e)
		else
			pos, look = pos0, look0
		end
		if p.dolly or p.orbita then
			local v = { pos[1] - look[1], pos[2] - look[2], pos[3] - look[3] }
			local d0 = math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
			if p.dolly then
				local k = (p.dolly[1] + (p.dolly[2] - p.dolly[1]) * e) / d0
				v = { v[1] * k, v[2] * k, v[3] * k }
			end
			if p.orbita then v = giroY(v, p.orbita.grados * e) end
			pos = { look[1] + v[1], look[2] + v[2], look[3] + v[3] }
		end
	else
		local S = resolver(p.sujeto)
		local S0 = S.pos
		local Sp = S0
		if p.sigue then Sp = lerp3(S0, resolver(p.sigue.a).pos, e) end
		local az = p.az + (if p.orbita then p.orbita.grados * e else 0)
		local al = p.alto + (if p.orbita then (p.orbita.sube or 0) * e else 0)
		local ds = p.dist
		if p.dolly then ds = p.dolly[1] + (p.dolly[2] - p.dolly[1]) * e end
		if p.plano == "RESPIRO" then ds = p.dist - bRel * 1.0 end
		local d = giroY(dir0(S), az)
		pos = { Sp[1] + d[1] * ds, Sp[2] + al, Sp[3] + d[3] * ds }
		look = { Sp[1], Sp[2] + p.dy, Sp[3] }
		if p.pan then
			local d00 = giroY(dir0(S), p.az)
			pos = { S0[1] + d00[1] * p.dist, S0[2] + p.alto, S0[3] + d00[3] * p.dist }
			local A = resolver(p.pan.a).pos
			local k = p.pan.k or 1.0
			look = lerp3({ S0[1], S0[2] + p.dy, S0[3] }, { A[1], A[2] + p.dy, A[3] }, e * k)
		end
	end
	if p.fovFin then fov = fov + (p.fovFin - fov) * e end
	local roll = p.roll + ((if p.rollFin then p.rollFin else p.roll) - p.roll) * e
	local sh = p.shake
	if sh then
		local tau = (bRel - (sh.t or 0)) * spb
		if tau >= 0 and tau < sh.dur then
			local env = 1 - tau / sh.dur
			local ox, oy = sh.amp * env * math.sin(47 * tau), sh.amp * env * math.sin(61 * tau + 1.3)
			pos = { pos[1] + ox, pos[2] + oy, pos[3] }
			look = { look[1] + ox, look[2] + oy, look[3] }
		end
	end
	return { pos = pos, look = look, fov = fov, roll = roll }
end

-- la cámara nunca atraviesa piezas: raycast(origen, dirUnit, largo) -> distancia del impacto | nil; si choca, retrocede hasta el impacto - margen
function R.ajustarColision(objetivo: { number }, pos: { number }, raycast: ((o: { number }, d: { number }, largo: number) -> number?)?, margen: number?): { number }
	if not raycast then return pos end
	local v = { pos[1] - objetivo[1], pos[2] - objetivo[2], pos[3] - objetivo[3] }
	local L = math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
	if L < 1e-6 then return pos end
	local d = { v[1] / L, v[2] / L, v[3] / L }
	local h = raycast(objetivo, d, L)
	if h and h < L then
		local m = math.max(0.5, h - (margen or 0.5))
		return { objetivo[1] + d[1] * m, objetivo[2] + d[2] * m, objetivo[3] + d[3] * m }
	end
	return pos
end

-- ------------------------------------------------------------------ consulta por tiempo
-- índice del plano activo en el golpe b (0-based con fracciones)
function R.planoEn(c: any, b: number): number
	local idx = 1
	for i, p in c.planos do
		if b >= p.t then idx = i end
	end
	return idx
end

-- letterbox 0..1 (0 = sin barras, 1 = barras completas 2.35:1): entra en `entra` s y sale en `sale` s antes del final
function R.letterbox(t: number, dur: number, entra: number?, sale: number?): number
	local a, b = entra or R.LETTERBOX_ENTRA, sale or R.LETTERBOX_SALE
	local v = 1
	if t < a then v = t / a end
	if t > dur - b then v = math.min(v, (dur - t) / b) end
	return ease(v)
end

-- estado de la cámara en el instante t (segundos de escena). `prev` = plano anterior para marcar `corte`
function R.camara(c: any, t: number, resolver: (string) -> any, raycast: any?, prevPlano: number?): Estado
	local tt = math.min(math.max(t, 0), c.dur)
	local b = tt / c.spb
	local i = R.planoEn(c, b)
	local p = c.planos[i]
	local s = R.solve(p, math.min(b - p.t, p.dur), resolver, c.spb)
	local pos = s.pos
	if raycast then pos = R.ajustarColision(s.look, pos, raycast, 0.5) end
	return { pos = pos, look = s.look, fov = s.fov, roll = s.roll, plano = i, golpe = b, corte = prevPlano ~= nil and prevPlano ~= i, letterbox = R.letterbox(tt, c.dur) }
end

-- ------------------------------------------------------------------ reglas y ataduras al índice de clips
-- indice = EscenasClips.ESCENAS ; devuelve la lista de problemas (vacía = bien)
function R.revisar(c: any, indice: any, resolver: ((string) -> any)?): { string }
	local pr: { string } = {}
	local id = (string.match(c.id, "^(C%d+)") or c.id)
	local idx = indice and indice[id]
	for i, p0 in c.planos do
		local fa = if p0.cam and resolver then resolver(p0.cam).fov else nil
		local p = R.normalizar(p0, fa)
		local function mal(m: string) table.insert(pr, string.format("%s plano %s: %s", tostring(c.id), tostring(i), m)) end
		if p.t ~= math.floor(p.t) or p.dur ~= math.floor(p.dur) then mal("t y dur deben ser golpes enteros (los cortes caen en el golpe)") end
		if p.dur < R.MIN_GOLPES then mal("dura " .. p.dur .. " golpes (< 4)") end
		if p.fov < R.FOV_MIN or p.fov > R.FOV_MAX then mal("fov " .. p.fov .. " fuera de 35–65") end
		if math.abs(p.roll) > R.ROLL_MAX then mal("roll " .. p.roll .. " > ±3°") end
		if p.plano == "DOLLY" and p.dur < 8 then mal("DOLLY < 8 golpes") end
		if i > 1 and p.t ~= c.planos[i - 1].t + c.planos[i - 1].dur then mal("no empieza donde acaba el anterior") end
		if p.shake and not (c.id:match("^C04") or p.shake.dur <= 0.3) then mal("shake > 0.3 s") end
		local a = p.ata
		if idx and a then
			local tiempos: { number } = {}
			for _, x in idx.pistas do
				if a.ev then
					if x.tipo == "evento" and x.ev == a.ev and x.valor == a.valor then table.insert(tiempos, x.t) end
				else
					local pj: string = a.pj
					if c.id:match("^C04:") then pj = (string.gsub(pj, "^golem:" .. string.sub(c.id, 5) .. "$", "golem:<clave>")) end
					if x.tipo ~= "evento" and x.pj == pj and x.clip == a.clip then table.insert(tiempos, x.t) end
				end
			end
			if #tiempos == 0 then
				mal("atadura inexistente en el índice")
			else
				local mejor = math.huge
				for _, tt in tiempos do mejor = math.min(mejor, math.abs(p.t * c.spb - tt)) end
				if mejor / c.spb > R.TOLERANCIA + 1e-9 then mal(string.format("corte a %.2f s vs índice (%.2f golpes de error)", p.t * c.spb, mejor / c.spb)) end
			end
		end
	end
	local ult = c.planos[#c.planos]
	if ult and ult.t + ult.dur ~= c.golpes then table.insert(pr, c.id .. ": los planos no cubren la escena entera") end
	return pr
end

-- ------------------------------------------------------------------ reproductor
-- opciones = { resolver, velocidad = 1, alCamara(estado), alPlano(i, plano, c), alTerminar(), raycast, bloqueo = false }
-- ctrl = { paso(dt), alEvento(ev, valor, pista?), alAccion(pj, clip), saltar(), cancelar(), tiempo(), estado(), compilada }
function R.jugar(id: string, opciones: any): any
	local op: any = opciones or {}
	assert(op.resolver ~= nil, "[EscenaRunner] falta opciones.resolver")
	local c = R.compilar(R.escena(id))
	local vel = op.velocidad or 1
	local t = 0.0
	local activo = true
	local ult: number? = nil
	local est: Estado? = nil
	local ctrl: any = { compilada = c }
	local alPlano: ((number, any, any) -> ())? = op.alPlano
	local alCamara: ((Estado) -> ())? = op.alCamara
	local alTerminar: (() -> ())? = op.alTerminar
	local function emitir()
		local e = R.camara(c, t, op.resolver, op.raycast, ult)
		if e.plano ~= ult then
			ult = e.plano
			if alPlano then alPlano(e.plano, c.planos[e.plano], c) end
		end
		est = e
		if alCamara then alCamara(e) end
	end
	local function terminar()
		activo = false
		if alTerminar then alTerminar() end
	end
	function ctrl.paso(dt: number): Estado?
		if not activo then return est end
		t += dt * vel
		if t >= c.dur then
			t = c.dur
			emitir()
			terminar()
			return est
		end
		emitir()
		return est
	end
	-- resincroniza con el índice de clips: si el reloj se ha desviado más de un golpe del plano atado, salta a su inicio
	local function sync(p: any)
		local objetivo = p.tS
		if math.abs(t - objetivo) > c.spb then
			t = objetivo
			if activo then emitir() end
		end
	end
	function ctrl.alEvento(ev: string, valor: any?, _pista: any?)
		for _, p in c.planos do
			if p.ata and p.ata.ev == ev and p.ata.valor == valor then sync(p); return end
		end
	end
	function ctrl.alAccion(pj: string, clip: string)
		for _, p in c.planos do
			if p.ata and p.ata.pj == pj and p.ata.clip == clip then sync(p); return end
		end
	end
	function ctrl.saltar()
		if not activo then return end
		t = c.dur
		terminar()
	end
	function ctrl.cancelar() activo = false end
	function ctrl.tiempo(): number return t end
	function ctrl.estado(): Estado? return est end
	function ctrl.activo(): boolean return activo end
	emitir()
	return ctrl
end

return R

end)(SCRIPT)
MODS.EscenaCamara = (function(script)
local require = function(x) return x end

-- EscenaCamara (LocalScript/ModuleScript de cliente) · Mixing Line · Fase 8 · enlaza EscenaRunner con workspace.CurrentCamera.
-- Pone la cámara en Scriptable, aplica pos/look/fov/roll del solver en cada RenderStepped, dibuja el letterbox 2.35:1 (entra y sale en 0.5 s),
-- evita atravesar piezas (raycast y retroceso) y ofrece «mantener para saltar» (1 s). Al terminar restaura la cámara del juego.
--
--   local EC = require(...EscenaCamara)
--   local resolver = Mundo.nuevo({ escenario = ..., teclado = ..., calderon = ..., mirador = ... }, EscenasData)      -- o Mundo.desdeLobby(...)
--   local ctrl = EC.reproducir("C03", { resolver = resolver, ignorar = { personajes }, alTerminar = function() ... end })
--   -- con los clips: la escena de clips (Sombra.escena / GolemHistoria.escena) y la cámara arrancan juntas y se resincronizan por onEvento
--   local ctrl = EC.conClips("C03", actores, Sombra.escena, { resolver = resolver })
local Runner = require(script.Parent:WaitForChild("EscenaRunner")) :: any
local EC = {}

EC.ASPECTO = 2.35
EC.SALTAR_SEG = 1.0

local function servicio(nombre: string): any
	return (game :: any):GetService(nombre)
end

-- opciones = { resolver, velocidad = 1, ignorar = { Instance }, alPlano(i, plano), alTerminar(), padreGui = PlayerGui?, saltar = true, saltarSeg = 1.0 }
function EC.reproducir(id: string, opciones: any): any
	local op: any = opciones or {}
	assert(op.resolver ~= nil, "[EscenaCamara] falta opciones.resolver")
	local RunService, UIS = servicio("RunService"), servicio("UserInputService")
	local cam: any = (workspace :: any).CurrentCamera
	local guardado = { tipo = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	cam.CameraType = Enum.CameraType.Scriptable

	-- letterbox
	local gui: any = Instance.new("ScreenGui")
	gui.Name = "EscenaLetterbox"; gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 50
	local function barra(arriba: boolean): any
		local f: any = Instance.new("Frame")
		f.BackgroundColor3 = Color3.new(0, 0, 0); f.BorderSizePixel = 0
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AnchorPoint = Vector2.new(0, if arriba then 0 else 1)
		f.Position = UDim2.new(0, 0, if arriba then 0 else 1, 0)
		f.Parent = gui
		return f
	end
	local arriba, abajo = barra(true), barra(false)
	local pista: any = Instance.new("TextLabel")
	pista.BackgroundTransparency = 1; pista.TextTransparency = 0.5; pista.TextColor3 = Color3.new(1, 1, 1); pista.TextSize = 14
	pista.AnchorPoint = Vector2.new(1, 1); pista.Position = UDim2.new(1, -12, 1, -6); pista.Size = UDim2.new(0, 220, 0, 18)
	pista.Text = "mantén pulsado para saltar"; pista.Parent = gui
	local pg = op.padreGui
	if not pg then
		local jugador = servicio("Players").LocalPlayer
		pg = jugador and jugador:WaitForChild("PlayerGui")
	end
	gui.Parent = pg

	local ignorar = op.ignorar or {}
	local rp: any = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = ignorar
	local function raycast(o: { number }, d: { number }, largo: number): number?
		local r = (workspace :: any):Raycast(Vector3.new(o[1], o[2], o[3]), Vector3.new(d[1] * largo, d[2] * largo, d[3] * largo), rp)
		return if r then (r.Position - Vector3.new(o[1], o[2], o[3])).Magnitude else nil
	end

	local conexiones: { any } = {}
	local function conectar(senal: any, f: any)
		local c: any = senal:Connect(f)
		table.insert(conexiones, c)
	end
	local ctrl: any
	local terminada = false
	local function limpiar()
		if terminada then return end
		terminada = true
		for _, c in conexiones do c:Disconnect() end
		cam.CameraType = guardado.tipo; cam.CFrame = guardado.cf; cam.FieldOfView = guardado.fov
		gui:Destroy()
	end
	local function aplicar(e: any)
		cam.CFrame = CFrame.lookAt(Vector3.new(e.pos[1], e.pos[2], e.pos[3]), Vector3.new(e.look[1], e.look[2], e.look[3])) * CFrame.Angles(0, 0, math.rad(e.roll))
		cam.FieldOfView = e.fov
		local vs = cam.ViewportSize
		local alto = math.max(0, (1 - (vs.X / vs.Y) / EC.ASPECTO) / 2) * e.letterbox
		arriba.Size = UDim2.new(1, 0, alto, 0); abajo.Size = UDim2.new(1, 0, alto, 0)
		pista.TextTransparency = if e.letterbox >= 1 then 0.5 else 1
	end
	ctrl = Runner.jugar(id, {
		resolver = op.resolver, velocidad = op.velocidad, raycast = raycast, alCamara = aplicar, alPlano = op.alPlano,
		alTerminar = function()
			limpiar()
			local fin: (() -> ())? = op.alTerminar
			if fin then fin() end
		end,
	})
	conectar(RunService.RenderStepped, function(dt: number) ctrl.paso(dt) end)

	-- mantener para saltar (espacio, intro, A del mando, toque largo)
	if op.saltar ~= false then
		local desde: number? = nil
		conectar(UIS.InputBegan, function(input: any, _procesado: boolean)
			local t = input.UserInputType
			if t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.ButtonA then desde = os.clock() end
		end)
		conectar(UIS.InputEnded, function(_input: any, _p: boolean) desde = nil end)
		conectar(RunService.RenderStepped, function()
			if desde and os.clock() - desde >= (op.saltarSeg or EC.SALTAR_SEG) then desde = nil; ctrl.saltar() end
		end)
	end
	return ctrl
end

-- escenaClips = Sombra.escena | GolemHistoria.escena: function(id, actores, { velocidad, onEvento, alTerminar }) -> { cancelar, saltar }
-- La cámara manda el fin de escena; los eventos de clips resincronizan los cortes (ctrl.alEvento) y las pistas «accion» llegan por alAccion si el módulo de clips las expone.
function EC.conClips(id: string, actores: any, escenaClips: (string, any, any) -> any, opciones: any): any
	local op: any = opciones or {}
	local clips: any
	local usuarioFin: (() -> ())? = op.alTerminar
	local usuarioEvento: ((string, any, any) -> ())? = op.onEvento
	local camaraCtrl: any
	camaraCtrl = EC.reproducir(id, {
		resolver = op.resolver, velocidad = op.velocidad, ignorar = op.ignorar, alPlano = op.alPlano, padreGui = op.padreGui, saltar = op.saltar,
		alTerminar = function()
			local cancelar: (() -> ())? = if clips then clips.cancelar else nil
			if cancelar then cancelar() end
			if usuarioFin then usuarioFin() end
		end,
	})
	clips = escenaClips(id, actores, {
		velocidad = op.velocidad or 1,
		onEvento = function(ev: string, valor: any, pista: any)
			camaraCtrl.alEvento(ev, valor, pista)
			if usuarioEvento then usuarioEvento(ev, valor, pista) end
		end,
		alTerminar = function() camaraCtrl.saltar() end,
	})
	return { camara = camaraCtrl, clips = clips, saltar = function() camaraCtrl.saltar() end }
end

return EC

end)(SCRIPT)

-- ===== esperados de Python (camara.py: mismo solver) =====
ANCLAS_EXP = {
	["Antena_Punta"] = { pos = { 140.1412, 62.8000, 40.8972 }, mira = nil, fov = nil },
	["Calderon_Punto"] = { pos = { 0.0000, 70.0000, -85.0000 }, mira = nil, fov = nil },
	["Esc_Baton_FB"] = { pos = { 0.0000, 3.5000, -16.0000 }, mira = nil, fov = nil },
	["Esc_Cabina_Llegada"] = { pos = { -30.0000, 8.0000, 40.0000 }, mira = nil, fov = nil },
	["Esc_Cable_U45"] = { pos = { 3.0000, 39.9000, -114.0000 }, mira = nil, fov = nil },
	["Esc_Cable_U70"] = { pos = { -12.0000, 25.4000, -44.0000 }, mira = nil, fov = nil },
	["Esc_Cable_U90"] = { pos = { -24.0000, 13.8000, 12.0000 }, mira = nil, fov = nil },
	["Esc_Cerezo"] = { pos = { -34.0000, 0.0000, 38.0000 }, mira = nil, fov = nil },
	["Esc_Compas_C03"] = { pos = { 40.0000, 0.0000, 42.0000 }, mira = { 30.0000, 3.0000, 58.0000 }, fov = nil },
	["Esc_Compas_Plaza"] = { pos = { -14.0000, 0.0000, 52.0000 }, mira = { -30.0000, 4.0000, 38.0000 }, fov = nil },
	["Esc_Dolly25_Fin"] = { pos = { -40.0000, 7.0000, 14.0000 }, mira = { -28.0000, 3.5000, 46.0000 }, fov = nil },
	["Esc_Dolly25_Ini"] = { pos = { 40.0000, 7.0000, 14.0000 }, mira = { 28.0000, 3.5000, 46.0000 }, fov = nil },
	["Esc_Espiral_Fin"] = { pos = { 150.7950, 35.7500, 47.1700 }, mira = nil, fov = nil },
	["Esc_Espiral_Ini"] = { pos = { 155.7610, 5.6000, 33.0850 }, mira = nil, fov = nil },
	["Esc_G20_Centro"] = { pos = { 0.0000, 0.0000, 26.0000 }, mira = { 0.0000, 0.0000, 70.0000 }, fov = nil },
	["Esc_Linea_Entra"] = { pos = { -72.0000, 2.5000, 30.0000 }, mira = { -22.0000, 2.5000, 30.0000 }, fov = nil },
	["Esc_Lucero_C14"] = { pos = { 0.5000, 2.6000, -3.5000 }, mira = { -11.0000, 2.6000, -9.5000 }, fov = nil },
	["Esc_Lucero_C16"] = { pos = { -9.8000, -14.2000, -45.2000 }, mira = { -3.8000, -14.2000, -43.9000 }, fov = nil },
	["Esc_Lucero_C18"] = { pos = { 0.0000, 2.6000, -6.0000 }, mira = { 0.0000, 2.6000, 30.0000 }, fov = nil },
	["Esc_Lucero_C19"] = { pos = { 0.0000, 2.6000, -9.0000 }, mira = { 0.0000, 2.6000, 30.0000 }, fov = nil },
	["Esc_Lucero_Cerezo"] = { pos = { -25.5000, 0.0000, 42.0000 }, mira = { -32.0000, 3.5000, 38.0000 }, fov = nil },
	["Esc_Lucero_Fuente"] = { pos = { -22.0000, 1.8000, 35.2000 }, mira = { -22.0000, 0.0000, 60.0000 }, fov = nil },
	["Esc_Lucero_Plaza"] = { pos = { 4.0000, 0.0000, 24.0000 }, mira = { 0.0000, 3.0000, 70.0000 }, fov = nil },
	["Esc_Luz_C18"] = { pos = { 2.2000, 12.0000, 3.7000 }, mira = { 0.0000, 12.0000, 30.0000 }, fov = nil },
	["Esc_Mano_Duo"] = { pos = { -25.5000, 3.6000, 42.0000 }, mira = { -32.0000, 3.6000, 38.0000 }, fov = nil },
	["Esc_PG_Interior"] = { pos = { 0.0000, 13.0000, 36.0000 }, mira = { 0.0000, 5.0000, -10.0000 }, fov = nil },
	["Esc_PG_Teclado"] = { pos = { 0.0000, 20.0000, 6.0000 }, mira = { 0.0000, 3.0000, 50.0000 }, fov = nil },
	["Esc_Pinta_C13"] = { pos = { 5.0000, 9.6000, 4.8000 }, mira = { 5.0000, 9.6000, 30.0000 }, fov = nil },
	["Esc_Pinta_C16"] = { pos = { -9.0000, -8.2000, -48.2000 }, mira = { -3.8000, -8.2000, -43.9000 }, fov = nil },
	["Esc_Sordina_C13_Alto"] = { pos = { 0.0000, 0.2000, 9.0000 }, mira = { 0.0000, 0.2000, -30.0000 }, fov = nil },
	["Esc_Sordina_C18"] = { pos = { 0.0000, 2.6000, 6.0000 }, mira = { 0.0000, 2.6000, -20.0000 }, fov = nil },
	["Esc_Sordina_C19"] = { pos = { -7.0000, 2.6000, -2.0000 }, mira = { 0.0000, 2.6000, -19.0000 }, fov = nil },
	["Esc_Sordina_FB"] = { pos = { 0.0000, 2.6000, -13.0000 }, mira = { 0.0000, 2.6000, -40.0000 }, fov = nil },
	["Esc_Sordina_Manos"] = { pos = { -23.4000, 9.1000, -7.2000 }, mira = { -23.4000, 9.1000, -30.0000 }, fov = nil },
	["Esc_Sordina_Telon"] = { pos = { -26.0000, 2.6000, -2.5000 }, mira = { -26.0000, 2.6000, -30.0000 }, fov = nil },
	["Esc_Tarabita_Canon"] = { pos = { 30.0000, 66.1000, -234.0000 }, mira = { 16.0000, 66.1000, -196.0000 }, fov = nil },
	["Esc_Tarabita_Plaza"] = { pos = { -30.0000, 8.0000, 36.0000 }, mira = { -10.0000, 8.0000, 56.0000 }, fov = nil },
	["PuntoNPC_Batuta"] = { pos = { 0.0000, 3.4600, -19.0000 }, mira = { 0.0000, 3.4600, 30.0000 }, fov = nil },
	["PuntoNPC_Concha"] = { pos = { 0.0000, 2.9000, -3.6000 }, mira = { 0.0000, 2.9000, 30.0000 }, fov = nil },
	["PuntoNPC_Lucero_Llegada"] = { pos = { 149.2580, 35.7500, 45.8898 }, mira = { 126.9515, 38.8000, 20.7967 }, fov = nil },
	["PuntoNPC_Sordina_Lejos"] = { pos = { 0.0000, 0.2000, 78.0000 }, mira = { 0.0000, 0.2000, 0.0000 }, fov = nil },
	["calderon:Camara_PG_Cielo"] = { pos = { 0.0000, 2.0000, 175.0000 }, mira = { 0.0000, 68.0000, -85.0000 }, fov = 60 },
	["eco:Camara_Contra_Campana"] = { pos = { -11.0000, -13.2600, -127.2000 }, mira = { -11.0000, -7.1600, -139.2000 }, fov = 55 },
	["eco:Camara_Mural_1"] = { pos = { -3.0000, -6.1600, -108.2000 }, mira = { -25.0000, -5.7600, -108.2000 }, fov = 42 },
	["eco:Camara_Mural_2"] = { pos = { -3.0000, -6.1600, -124.2000 }, mira = { -25.0000, -5.7600, -124.2000 }, fov = 42 },
	["eco:Camara_Mural_3"] = { pos = { -3.0000, -6.1600, -140.2000 }, mira = { -25.0000, -5.7600, -140.2000 }, fov = 42 },
	["eco:Camara_Mural_4"] = { pos = { -19.0000, -6.1600, -108.2000 }, mira = { 3.0000, -5.7600, -108.2000 }, fov = 42 },
	["eco:Camara_Mural_5"] = { pos = { -19.0000, -6.1600, -124.2000 }, mira = { 3.0000, -5.7600, -124.2000 }, fov = 42 },
	["eco:Camara_Mural_6"] = { pos = { -19.0000, -6.1600, -140.2000 }, mira = { 3.0000, -5.7600, -140.2000 }, fov = 42 },
	["eco:Camara_PG_Eco"] = { pos = { -11.0000, -7.6600, -86.2000 }, mira = { -11.0000, -9.1600, -126.2000 }, fov = 64 },
	["eco:PuntoNPC_Lucero_Eco"] = { pos = { -15.2000, -13.2600, -134.7000 }, mira = { -11.0000, -11.1600, -139.2000 }, fov = nil },
	["escenario:Camara_Contra_Sordina"] = { pos = { 0.0000, 0.8000, 24.0000 }, mira = { 0.0000, 8.0000, 60.0000 }, fov = 55 },
	["escenario:Camara_Lateral"] = { pos = { 34.0000, 12.0000, 16.0000 }, mira = { 0.0000, 6.6000, -8.0000 }, fov = 50 },
	["escenario:Camara_PG_Escenario"] = { pos = { 0.0000, 17.0000, 56.0000 }, mira = { 0.0000, 8.6000, -10.0000 }, fov = 58 },
	["escenario:Camara_PM_Cantera"] = { pos = { -5.0000, 6.6000, -2.0000 }, mira = { -11.0000, 5.8000, -8.0000 }, fov = 38 },
	["escenario:Camara_PM_Concha"] = { pos = { 0.0000, 8.1000, 9.4000 }, mira = { 0.0000, 6.8000, -3.6000 }, fov = 40 },
	["escenario:Camara_PP_Libreto"] = { pos = { 0.8000, 7.6000, 2.4000 }, mira = { 0.2000, 6.0000, -2.6000 }, fov = 32 },
	["escenario:Camara_Picado_Concha"] = { pos = { 0.0000, 16.6000, 3.4000 }, mira = { 0.0000, 4.1000, -3.6000 }, fov = 42 },
	["escenario:Camara_Picado_Trampilla"] = { pos = { -11.0000, 17.6000, -4.0000 }, mira = { -11.0000, 2.6000, -9.5000 }, fov = 44 },
	["escenario:Camara_Plaza_Niebla"] = { pos = { 0.0000, 15.0000, 70.0000 }, mira = { 0.0000, 4.0000, -6.0000 }, fov = 60 },
	["escenario:PuntoNPC_Batuta"] = { pos = { 0.0000, 3.4600, -19.0000 }, mira = { 0.0000, 3.4600, 30.0000 }, fov = nil },
	["escenario:PuntoNPC_Cantera_Trampilla"] = { pos = { -11.0000, 2.6000, -7.0000 }, mira = { -11.0000, 2.6000, -9.5000 }, fov = nil },
	["escenario:PuntoNPC_Concha"] = { pos = { 0.0000, 2.9000, -3.6000 }, mira = { 0.0000, 2.9000, 30.0000 }, fov = nil },
	["escenario:PuntoNPC_Lucero_Escenario"] = { pos = { 0.0000, 2.6000, 4.0000 }, mira = { 0.0000, 2.6000, 30.0000 }, fov = nil },
	["escenario:PuntoNPC_Sordina_Butaca"] = { pos = { -3.7000, 1.0900, 9.0000 }, mira = { 0.0000, 1.0000, -12.0000 }, fov = nil },
	["foso:Camara_PG_Galeria"] = { pos = { -11.0000, -7.6600, -28.9000 }, mira = { -11.0000, -10.6600, -74.9000 }, fov = 62 },
	["foso:Camara_PM_Cantera"] = { pos = { -8.6000, -11.3600, -38.9000 }, mira = { -3.8000, -11.3600, -43.9000 }, fov = 42 },
	["foso:Camara_Techo"] = { pos = { -11.0000, -12.3600, -38.9000 }, mira = { -11.0000, -3.1600, -74.9000 }, fov = 58 },
	["foso:Escalera_Fin"] = { pos = { -11.0000, -13.1600, -33.9000 }, mira = { -11.0000, -12.6600, -86.9000 }, fov = nil },
	["foso:PuntoNPC_Tictac"] = { pos = { -16.2000, -14.1600, -47.1000 }, mira = { -16.2000, -12.3600, -44.9000 }, fov = nil },
	["mirador:Camara_Cartel"] = { pos = { 144.1104, 38.8000, 40.8200 }, mira = { 139.3730, 38.7000, 40.2571 }, fov = 40 },
	["muelle:Camara_Contra_Muelle"] = { pos = { -174.0000, 1.9000, 66.5000 }, mira = { -198.0000, 9.0000, 77.0000 }, fov = 62 },
	["muelle:Camara_PG_Muelle"] = { pos = { -146.0000, 13.0000, 46.0000 }, mira = { -194.0000, 3.0000, 73.0000 }, fov = 58 },
	["muelle:Camara_Picado_Muelle"] = { pos = { -178.0000, 46.0000, 70.0000 }, mira = { -196.0000, 0.0000, 70.0000 }, fov = 50 },
	["muelle:PuntoNPC_Diapason"] = { pos = { -210.4000, 1.6500, 66.4000 }, mira = { -172.0000, 1.6500, 70.0000 }, fov = nil },
	["muelle:PuntoNPC_Diapason_Proa"] = { pos = { -198.8000, 2.1000, 81.5000 }, mira = { -215.0000, 3.0000, 81.5000 }, fov = nil },
	["muelle:PuntoNPC_Lucero_Llegada"] = { pos = { -173.5000, 1.6500, 70.0000 }, mira = { -210.0000, 1.6500, 70.0000 }, fov = nil },
	["teclado:Camara_Dolly_Fin"] = { pos = { -33.8390, 6.0000, 31.1600 }, mira = { -28.5180, 3.5000, 59.5210 }, fov = 46 },
	["teclado:Camara_Dolly_Ini"] = { pos = { 33.8390, 6.0000, 31.1600 }, mira = { 28.5180, 3.5000, 59.5210 }, fov = 46 },
	["teclado:Camara_PP_Tecla_1"] = { pos = { 36.9930, 4.8000, 37.2520 }, mira = { 42.2780, 1.4000, 42.5740 }, fov = 38 },
	["teclado:Camara_Picado_Teclado"] = { pos = { 0.0000, 58.0000, 20.0000 }, mira = { -0.0000, 1.5000, 64.0000 }, fov = 52 },
	["teclado:Fila_01_compas"] = { pos = { 30.7850, 0.4000, 31.4370 }, mira = { -0.0000, 0.4000, 71.4370 }, fov = nil },
	["teclado:Golem_arrecife"] = { pos = { 8.0930, 2.2000, 72.1480 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_aurora"] = { pos = { -45.0950, 2.2000, 56.8960 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_bambu"] = { pos = { 38.4720, 2.2000, 61.5680 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_cerezo"] = { pos = { 42.0800, 3.6200, 59.6520 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_compas"] = { pos = { 51.1560, 2.2000, 51.5150 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_cristal"] = { pos = { -23.8760, 2.2000, 68.5620 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_desierto"] = { pos = { 23.8760, 2.2000, 68.5620 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_girasoles"] = { pos = { 45.0950, 2.2000, 56.8960 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_glaciar"] = { pos = { -42.0800, 3.6200, 59.6520 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_hongos"] = { pos = { -16.0840, 2.2000, 70.7960 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_invierno"] = { pos = { -38.4720, 2.2000, 61.5680 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_luciernagas"] = { pos = { -8.0930, 2.2000, 72.1480 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_manglar"] = { pos = { -0.0000, 2.2000, 72.6000 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_montana"] = { pos = { -51.1560, 2.2000, 51.5150 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_oasis"] = { pos = { 20.1220, 3.6200, 70.1720 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_oeste"] = { pos = { 16.0840, 2.2000, 70.7960 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_otono"] = { pos = { -4.0750, 3.6200, 72.8860 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_pantano"] = { pos = { -12.1740, 3.6200, 71.9780 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_playa"] = { pos = { 12.1740, 3.6200, 71.9780 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_primavera"] = { pos = { 48.4670, 3.6200, 54.5890 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_ruinas"] = { pos = { -27.8180, 3.6200, 67.4920 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_sabana"] = { pos = { 27.8180, 3.6200, 67.4920 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_selva"] = { pos = { 31.3690, 2.2000, 65.4730 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Golem_tormenta"] = { pos = { -35.1680, 3.6200, 63.9700 }, mira = { 0.0000, 3.6200, 0.0000 }, fov = nil },
	["teclado:Golem_volcan"] = { pos = { -31.3690, 2.2000, 65.4730 }, mira = { 0.0000, 2.2000, 0.0000 }, fov = nil },
	["teclado:Nota_01"] = { pos = { 43.3350, 1.7000, 43.6390 }, mira = nil, fov = nil },
	["teclado:Nota_02"] = { pos = { 44.4830, 3.1200, 50.1020 }, mira = nil, fov = nil },
	["teclado:Nota_03"] = { pos = { 38.2010, 1.7000, 48.1970 }, mira = nil, fov = nil },
	["teclado:Nota_04"] = { pos = { 38.6210, 3.1200, 54.7490 }, mira = nil, fov = nil },
	["teclado:Nota_05"] = { pos = { 32.5900, 1.7000, 52.1550 }, mira = nil, fov = nil },
	["teclado:Nota_06"] = { pos = { 26.5730, 1.7000, 55.4630 }, mira = nil, fov = nil },
	["teclado:Nota_07"] = { pos = { 25.5320, 3.1200, 61.9450 }, mira = nil, fov = nil },
	["teclado:Nota_08"] = { pos = { 20.2250, 1.7000, 58.0790 }, mira = nil, fov = nil },
	["teclado:Nota_09"] = { pos = { 18.4680, 3.1200, 64.4050 }, mira = nil, fov = nil },
	["teclado:Nota_10"] = { pos = { 13.6250, 1.7000, 59.9720 }, mira = nil, fov = nil },
	["teclado:Nota_11"] = { pos = { 11.1740, 3.1200, 66.0620 }, mira = nil, fov = nil },
	["teclado:Nota_12"] = { pos = { 6.8550, 1.7000, 61.1170 }, mira = nil, fov = nil },
	["teclado:Nota_13"] = { pos = { -0.0000, 1.7000, 61.5000 }, mira = nil, fov = nil },
	["teclado:Nota_14"] = { pos = { -3.7400, 3.1200, 66.8960 }, mira = nil, fov = nil },
	["teclado:Nota_15"] = { pos = { -6.8550, 1.7000, 61.1170 }, mira = nil, fov = nil },
	["teclado:Nota_16"] = { pos = { -11.1740, 3.1200, 66.0620 }, mira = nil, fov = nil },
	["teclado:Nota_17"] = { pos = { -13.6250, 1.7000, 59.9720 }, mira = nil, fov = nil },
	["teclado:Nota_18"] = { pos = { -20.2250, 1.7000, 58.0790 }, mira = nil, fov = nil },
	["teclado:Nota_19"] = { pos = { -25.5320, 3.1200, 61.9450 }, mira = nil, fov = nil },
	["teclado:Nota_20"] = { pos = { -26.5730, 1.7000, 55.4630 }, mira = nil, fov = nil },
	["teclado:Nota_21"] = { pos = { -32.2770, 3.1200, 58.7130 }, mira = nil, fov = nil },
	["teclado:Nota_22"] = { pos = { -32.5900, 1.7000, 52.1550 }, mira = nil, fov = nil },
	["teclado:Nota_23"] = { pos = { -38.6210, 3.1200, 54.7490 }, mira = nil, fov = nil },
	["teclado:Nota_24"] = { pos = { -38.2010, 1.7000, 48.1970 }, mira = nil, fov = nil },
	["teclado:Nota_25"] = { pos = { -43.3350, 1.7000, 43.6390 }, mira = nil, fov = nil },
}
SOLVE_EXP = {
	{ "C00", 1, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C00", 1, 4.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C00", 1, 8.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C00", 2, 0.0000, { 0.0000, 18.4600, 51.0000 }, { 0.0000, 9.4600, -19.0000 }, 52.0000, 0.0000 },
	{ "C00", 2, 4.0000, { 0.0000, 18.4600, 29.0000 }, { 0.0000, 9.4600, -19.0000 }, 52.0000, 0.0000 },
	{ "C00", 2, 8.0000, { 0.0000, 18.4600, 7.0000 }, { 0.0000, 9.4600, -19.0000 }, 52.0000, 0.0000 },
	{ "C00", 3, 0.0000, { -2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 3, 2.0000, { -2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 3, 4.0000, { -2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 4, 0.0000, { -26.0000, 24.6000, -12.5000 }, { -26.0000, 7.6000, -2.5000 }, 50.0000, 0.0000 },
	{ "C00", 4, 4.0000, { -26.0000, 24.6000, -12.5000 }, { -26.0000, 7.6000, -2.5000 }, 50.0000, 0.0000 },
	{ "C00", 4, 8.0000, { -26.0000, 24.6000, -12.5000 }, { -26.0000, 7.6000, -2.5000 }, 50.0000, 0.0000 },
	{ "C00", 5, 0.0000, { -25.9357, 9.5000, -12.6378 }, { -23.4000, 9.1000, -7.2000 }, 36.0000, 0.0000 },
	{ "C00", 5, 2.0000, { -25.9357, 9.5000, -12.6378 }, { -23.4000, 9.1000, -7.2000 }, 36.0000, 0.0000 },
	{ "C00", 5, 4.0000, { -25.9357, 9.5000, -12.6378 }, { -23.4000, 9.1000, -7.2000 }, 36.0000, 0.0000 },
	{ "C00", 6, 0.0000, { 2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 6, 4.0000, { 2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 6, 8.0000, { 2.7029, 17.4600, -6.2841 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C00", 7, 0.0000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C00", 7, 6.0000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C00", 7, 12.0000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C00", 8, 0.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C00", 8, 4.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C00", 8, 8.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C01", 1, 0.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 62.0000, 0.0000 },
	{ "C01", 1, 4.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 62.0000, 0.0000 },
	{ "C01", 1, 8.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 62.0000, 0.0000 },
	{ "C01", 2, 0.0000, { -26.6488, 5.4000, 45.1694 }, { -22.0000, 5.0000, 35.2000 }, 45.0000, 0.0000 },
	{ "C01", 2, 4.0000, { -26.6488, 5.4000, 45.1694 }, { -22.0000, 5.0000, 35.2000 }, 45.0000, 0.0000 },
	{ "C01", 2, 8.0000, { -26.6488, 5.4000, 45.1694 }, { -22.0000, 5.0000, 35.2000 }, 45.0000, 0.0000 },
	{ "C01", 3, 0.0000, { -24.8679, 6.0000, 39.2958 }, { -22.0000, 5.6000, 35.2000 }, 36.0000, 0.0000 },
	{ "C01", 3, 3.0000, { -24.8679, 6.0000, 39.2958 }, { -22.0000, 5.6000, 35.2000 }, 36.0000, 0.0000 },
	{ "C01", 3, 6.0000, { -24.8679, 6.0000, 39.2958 }, { -22.0000, 5.6000, 35.2000 }, 36.0000, 0.0000 },
	{ "C01", 4, 0.0000, { -28.0000, 6.4000, 45.5923 }, { -22.0000, 6.2000, 35.2000 }, 45.0000, 0.0000 },
	{ "C01", 4, 7.0000, { -28.0000, 6.4000, 45.5923 }, { -30.7500, 6.3225, 34.2900 }, 45.0000, 0.0000 },
	{ "C01", 4, 14.0000, { -28.0000, 6.4000, 45.5923 }, { -39.5000, 6.4450, 33.3800 }, 45.0000, 0.0000 },
	{ "C01", 5, 0.0000, { -28.5000, 6.4000, 46.4583 }, { -22.0000, 6.4000, 35.2000 }, 42.0000, 0.0000 },
	{ "C01", 5, 7.0000, { -26.6250, 6.4000, 43.2107 }, { -22.0000, 6.4000, 35.2000 }, 42.0000, 0.0000 },
	{ "C01", 5, 14.0000, { -24.7500, 6.4000, 39.9631 }, { -22.0000, 6.4000, 35.2000 }, 42.0000, 0.0000 },
	{ "C02", 1, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C02", 1, 2.5000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C02", 1, 5.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C02", 2, 0.0000, { 0.0000, 16.6000, 3.4000 }, { 0.0000, 4.1000, -3.6000 }, 42.0000, 0.0000 },
	{ "C02", 2, 2.0000, { 0.0000, 16.6000, 3.4000 }, { 0.0000, 4.1000, -3.6000 }, 42.0000, 0.0000 },
	{ "C02", 2, 4.0000, { 0.0000, 16.6000, 3.4000 }, { 0.0000, 4.1000, -3.6000 }, 42.0000, 0.0000 },
	{ "C02", 3, 0.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C02", 3, 4.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C02", 3, 8.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C02", 4, 0.0000, { 0.8000, 7.6000, 2.4000 }, { 0.2000, 6.0000, -2.6000 }, 36.0000, 0.0000 },
	{ "C02", 4, 3.5000, { 0.8000, 7.6000, 2.4000 }, { 0.2000, 6.0000, -2.6000 }, 36.0000, 0.0000 },
	{ "C02", 4, 7.0000, { 0.8000, 7.6000, 2.4000 }, { 0.2000, 6.0000, -2.6000 }, 36.0000, 0.0000 },
	{ "C02", 5, 0.0000, { 4.1207, 9.9000, 6.5990 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C02", 5, 9.0000, { 4.1207, 9.9000, 6.5990 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C02", 5, 18.0000, { 4.1207, 9.9000, 6.5990 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C02", 6, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C02", 6, 4.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C02", 6, 8.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C03", 1, 0.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C03", 1, 3.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C03", 1, 6.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C03", 2, 0.0000, { 0.0000, 58.0000, 20.0000 }, { -0.0000, 1.5000, 64.0000 }, 52.0000, 0.0000 },
	{ "C03", 2, 5.0000, { 0.0000, 58.0000, 20.0000 }, { -0.0000, 1.5000, 64.0000 }, 52.0000, 0.0000 },
	{ "C03", 2, 10.0000, { 0.0000, 58.0000, 20.0000 }, { -0.0000, 1.5000, 64.0000 }, 52.0000, 0.0000 },
	{ "C03", 3, 0.0000, { 36.9930, 4.8000, 37.2520 }, { 42.2780, 1.4000, 42.5740 }, 38.0000, 0.0000 },
	{ "C03", 3, 4.0000, { 36.9930, 4.8000, 37.2520 }, { 42.2780, 1.4000, 42.5740 }, 38.0000, 0.0000 },
	{ "C03", 3, 8.0000, { 36.9930, 4.8000, 37.2520 }, { 42.2780, 1.4000, 42.5740 }, 38.0000, 0.0000 },
	{ "C03", 4, 0.0000, { 33.8390, 6.0000, 31.1600 }, { 28.5180, 3.5000, 59.5210 }, 46.0000, 0.0000 },
	{ "C03", 4, 5.0000, { 0.0000, 6.0000, 31.1600 }, { 0.0000, 3.5000, 59.5210 }, 46.0000, 0.0000 },
	{ "C03", 4, 10.0000, { -33.8390, 6.0000, 31.1600 }, { -28.5180, 3.5000, 59.5210 }, 46.0000, 0.0000 },
	{ "C03", 5, 0.0000, { 34.1700, 4.5000, 51.3280 }, { 40.0000, 4.5000, 42.0000 }, 45.0000, 0.0000 },
	{ "C03", 5, 3.0000, { 34.1700, 4.5000, 51.3280 }, { 40.0000, 4.5000, 42.0000 }, 45.0000, 0.0000 },
	{ "C03", 5, 6.0000, { 34.1700, 4.5000, 51.3280 }, { 40.0000, 4.5000, 42.0000 }, 45.0000, 0.0000 },
	{ "C03", 6, 0.0000, { 2.8470, 9.9000, 7.0252 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C03", 6, 5.0000, { 2.8470, 9.9000, 7.0252 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C03", 6, 10.0000, { 2.8470, 9.9000, 7.0252 }, { 0.0000, 10.1000, -3.6000 }, 45.0000, 0.0000 },
	{ "C05", 1, 0.0000, { -3.0000, 24.0000, 91.6936 }, { -34.0000, 3.0000, 38.0000 }, 58.0000, 0.0000 },
	{ "C05", 1, 3.0000, { -3.0000, 24.0000, 91.6936 }, { -34.0000, 3.0000, 38.0000 }, 58.0000, 0.0000 },
	{ "C05", 1, 6.0000, { -3.0000, 24.0000, 91.6936 }, { -34.0000, 3.0000, 38.0000 }, 58.0000, 0.0000 },
	{ "C05", 2, 0.0000, { -23.2867, 4.5000, 31.2250 }, { -25.5000, 4.2000, 42.0000 }, 45.0000, 0.0000 },
	{ "C05", 2, 6.5000, { -17.5067, 4.5000, 34.4431 }, { -25.5000, 4.2000, 42.0000 }, 45.0000, 0.0000 },
	{ "C05", 2, 13.0000, { -14.6178, 4.5000, 40.3945 }, { -25.5000, 4.2000, 42.0000 }, 45.0000, 0.0000 },
	{ "C05", 3, 0.0000, { -27.0776, 7.6000, 37.2554 }, { -25.5000, 7.2000, 42.0000 }, 36.0000, 0.0000 },
	{ "C05", 3, 4.5000, { -27.0776, 7.6000, 37.2554 }, { -25.5000, 7.2000, 42.0000 }, 36.0000, 0.0000 },
	{ "C05", 3, 9.0000, { -27.0776, 7.6000, 37.2554 }, { -25.5000, 7.2000, 42.0000 }, 36.0000, 0.0000 },
	{ "C05", 4, 0.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C05", 4, 6.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C05", 4, 12.0000, { 74.5649, 8.0000, 21.4898 }, { 0.0000, 70.0000, -85.0000 }, 55.0000, 0.0000 },
	{ "C05", 5, 0.0000, { -32.9525, 4.6000, 32.5947 }, { -25.5000, 4.4000, 42.0000 }, 45.0000, 0.0000 },
	{ "C05", 5, 5.0000, { -32.9525, 4.6000, 32.5947 }, { -25.5000, 4.4000, 42.0000 }, 45.0000, 0.0000 },
	{ "C05", 5, 10.0000, { -32.9525, 4.6000, 32.5947 }, { -25.5000, 4.4000, 42.0000 }, 45.0000, 0.0000 },
	{ "C06", 1, 0.0000, { 155.7610, 31.6000, 65.0850 }, { 155.7610, 5.6000, 33.0850 }, 50.0000, 0.0000 },
	{ "C06", 1, 9.0000, { 183.3482, 46.6750, 29.1829 }, { 153.2780, 20.6750, 40.1275 }, 50.0000, 0.0000 },
	{ "C06", 1, 18.0000, { 130.2258, 61.7500, 22.6566 }, { 150.7950, 35.7500, 47.1700 }, 50.0000, 0.0000 },
	{ "C06", 2, 0.0000, { 177.1623, 50.7500, 77.2800 }, { 149.2580, 39.7500, 45.8898 }, 60.0000, 0.0000 },
	{ "C06", 2, 5.0000, { 177.1623, 50.7500, 77.2800 }, { 149.2580, 39.7500, 45.8898 }, 60.0000, 0.0000 },
	{ "C06", 2, 10.0000, { 177.1623, 50.7500, 77.2800 }, { 149.2580, 39.7500, 45.8898 }, 60.0000, 0.0000 },
	{ "C06", 3, 0.0000, { 144.1104, 38.8000, 40.8200 }, { 139.3730, 38.7000, 40.2571 }, 40.0000, 0.0000 },
	{ "C06", 3, 6.0000, { 144.1104, 38.8000, 40.8200 }, { 139.3730, 38.7000, 40.2571 }, 40.0000, 0.0000 },
	{ "C06", 3, 12.0000, { 144.1104, 38.8000, 40.8200 }, { 139.3730, 38.7000, 40.2571 }, 40.0000, 0.0000 },
	{ "C06", 4, 0.0000, { 140.1412, 38.8000, 56.8972 }, { 140.1412, 62.8000, 40.8972 }, 52.0000, -3.0000 },
	{ "C06", 4, 10.0000, { 140.1412, 38.8000, 56.8972 }, { 140.1412, 62.8000, 40.8972 }, 52.0000, -3.0000 },
	{ "C06", 4, 20.0000, { 140.1412, 38.8000, 56.8972 }, { 140.1412, 62.8000, 40.8972 }, 52.0000, -3.0000 },
	{ "C07", 1, 0.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C07", 1, 4.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C07", 1, 8.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C07", 2, 0.0000, { -3.0673, 4.4000, 31.0748 }, { 4.0000, 4.2000, 24.0000 }, 45.0000, 0.0000 },
	{ "C07", 2, 6.5000, { -3.0673, 4.4000, 31.0748 }, { 4.0000, 4.2000, 24.0000 }, 45.0000, 0.0000 },
	{ "C07", 2, 13.0000, { -3.0673, 4.4000, 31.0748 }, { 4.0000, 4.2000, 24.0000 }, 45.0000, 0.0000 },
	{ "C07", 3, 0.0000, { 0.0000, 1.0000, 16.0000 }, { 0.0000, 9.2000, 78.0000 }, 45.0000, 3.0000 },
	{ "C07", 3, 3.5000, { 0.0000, 1.0000, 16.0000 }, { 0.0000, 9.2000, 78.0000 }, 45.0000, 3.0000 },
	{ "C07", 3, 7.0000, { 0.0000, 1.0000, 16.0000 }, { 0.0000, 9.2000, 78.0000 }, 45.0000, 3.0000 },
	{ "C07", 4, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C07", 4, 5.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C07", 4, 10.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C08", 1, 0.0000, { 41.8847, 90.1000, -165.0163 }, { 30.0000, 62.1000, -234.0000 }, 60.0000, 0.0000 },
	{ "C08", 1, 2.0000, { 41.8847, 90.1000, -165.0163 }, { 30.0000, 62.1000, -234.0000 }, 60.0000, 0.0000 },
	{ "C08", 1, 4.0000, { 41.8847, 90.1000, -165.0163 }, { 30.0000, 62.1000, -234.0000 }, 60.0000, 0.0000 },
	{ "C08", 2, 0.0000, { 34.0000, 35.4000, -44.0000 }, { -12.0000, 25.4000, -44.0000 }, 50.0000, 0.0000 },
	{ "C08", 2, 3.0000, { 34.0000, 35.4000, -44.0000 }, { -4.5000, 32.6500, -79.0000 }, 50.0000, 0.0000 },
	{ "C08", 2, 6.0000, { 34.0000, 35.4000, -44.0000 }, { 3.0000, 39.9000, -114.0000 }, 50.0000, 0.0000 },
	{ "C08", 3, 0.0000, { 17.0954, 42.9000, -108.8697 }, { 3.0000, 41.4000, -114.0000 }, 45.0000, 0.0000 },
	{ "C08", 3, 2.0000, { 17.0954, 42.9000, -108.8697 }, { 3.0000, 41.4000, -114.0000 }, 45.0000, 0.0000 },
	{ "C08", 3, 4.0000, { 17.0954, 42.9000, -108.8697 }, { 3.0000, 41.4000, -114.0000 }, 45.0000, 0.0000 },
	{ "C08", 4, 0.0000, { 32.0300, 70.5000, -228.3538 }, { 30.0000, 69.1000, -234.0000 }, 36.0000, 0.0000 },
	{ "C08", 4, 2.0000, { 32.0300, 70.5000, -228.3538 }, { 30.0000, 69.1000, -234.0000 }, 36.0000, 0.0000 },
	{ "C08", 4, 4.0000, { 32.0300, 70.5000, -228.3538 }, { 30.0000, 69.1000, -234.0000 }, 36.0000, 0.0000 },
	{ "C08", 5, 0.0000, { 32.0374, 71.7000, -222.1742 }, { 30.0000, 71.1000, -234.0000 }, 45.0000, 0.0000 },
	{ "C08", 5, 4.0000, { 32.0374, 71.7000, -222.1742 }, { 30.0000, 71.1000, -234.0000 }, 45.0000, 0.0000 },
	{ "C08", 5, 8.0000, { 32.0374, 71.7000, -222.1742 }, { 30.0000, 71.1000, -234.0000 }, 45.0000, 0.0000 },
	{ "C08", 6, 0.0000, { 33.6527, 72.1000, -207.2482 }, { 30.0000, 71.5000, -234.0000 }, 45.0000, 0.0000 },
	{ "C08", 6, 7.0000, { 32.7057, 72.1000, -214.1839 }, { 30.0000, 71.5000, -234.0000 }, 45.0000, 0.0000 },
	{ "C08", 6, 14.0000, { 31.7587, 72.1000, -221.1195 }, { 30.0000, 71.5000, -234.0000 }, 45.0000, 0.0000 },
	{ "C09", 1, 0.0000, { 0.0000, 2.0000, 40.0000 }, { 0.0000, 66.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C09", 1, 8.0000, { 0.0000, 2.0000, 40.0000 }, { 0.0000, 66.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C09", 1, 16.0000, { 0.0000, 2.0000, 40.0000 }, { 0.0000, 66.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C09", 2, 0.0000, { -9.4991, 15.8000, 18.7619 }, { -24.0000, 15.8000, 12.0000 }, 45.0000, 0.0000 },
	{ "C09", 2, 4.0000, { -12.4991, 12.9000, 32.7619 }, { -27.0000, 12.9000, 26.0000 }, 45.0000, 0.0000 },
	{ "C09", 2, 8.0000, { -15.4991, 10.0000, 46.7619 }, { -30.0000, 10.0000, 40.0000 }, 45.0000, 0.0000 },
	{ "C09", 3, 0.0000, { -30.6770, 5.0000, 48.7021 }, { -14.0000, 5.0000, 52.0000 }, 46.0000, 0.0000 },
	{ "C09", 3, 6.0000, { -25.2815, 5.0000, 49.7691 }, { -14.0000, 5.0000, 52.0000 }, 46.0000, 0.0000 },
	{ "C09", 3, 12.0000, { -19.8860, 5.0000, 50.8360 }, { -14.0000, 5.0000, 52.0000 }, 46.0000, 0.0000 },
	{ "C09", 4, 0.0000, { -17.7840, 15.5000, 40.4463 }, { -30.0000, 16.0000, 36.0000 }, 45.0000, 0.0000 },
	{ "C09", 4, 7.0000, { -17.7840, 15.5000, 40.4463 }, { -30.0000, 16.0000, 36.0000 }, 45.0000, 0.0000 },
	{ "C09", 4, 14.0000, { -17.7840, 15.5000, 40.4463 }, { -30.0000, 16.0000, 36.0000 }, 45.0000, 0.0000 },
	{ "C10", 1, 0.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C10", 1, 2.5000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C10", 1, 5.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C10", 2, 0.0000, { -174.0000, 1.9000, 66.5000 }, { -198.0000, 9.0000, 77.0000 }, 62.0000, 0.0000 },
	{ "C10", 2, 7.0000, { -174.0000, 1.9000, 66.5000 }, { -198.0000, 9.0000, 77.0000 }, 62.0000, 0.0000 },
	{ "C10", 2, 14.0000, { -174.0000, 1.9000, 66.5000 }, { -198.0000, 9.0000, 77.0000 }, 62.0000, 0.0000 },
	{ "C10", 3, 0.0000, { -203.6754, 4.5000, 88.4628 }, { -198.8000, 4.1000, 81.5000 }, 40.0000, 0.0000 },
	{ "C10", 3, 2.0000, { -203.6754, 4.5000, 88.4628 }, { -198.8000, 4.1000, 81.5000 }, 40.0000, 0.0000 },
	{ "C10", 3, 4.0000, { -203.6754, 4.5000, 88.4628 }, { -198.8000, 4.1000, 81.5000 }, 40.0000, 0.0000 },
	{ "C10", 4, 0.0000, { -178.0000, 46.0000, 70.0000 }, { -196.0000, 0.0000, 70.0000 }, 50.0000, 0.0000 },
	{ "C10", 4, 2.5000, { -178.0000, 46.0000, 70.0000 }, { -196.0000, 0.0000, 70.0000 }, 50.0000, 0.0000 },
	{ "C10", 4, 5.0000, { -178.0000, 46.0000, 70.0000 }, { -196.0000, 0.0000, 70.0000 }, 50.0000, 0.0000 },
	{ "C10", 5, 0.0000, { -204.8000, 6.5000, 91.8923 }, { -198.8000, 6.3500, 81.5000 }, 45.0000, 0.0000 },
	{ "C10", 5, 6.0000, { -204.8000, 6.5000, 91.8923 }, { -198.8000, 6.3500, 81.5000 }, 45.0000, 0.0000 },
	{ "C10", 5, 12.0000, { -204.8000, 6.5000, 91.8923 }, { -198.8000, 6.3500, 81.5000 }, 45.0000, 0.0000 },
	{ "C10", 6, 0.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C10", 6, 5.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C10", 6, 10.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C11", 1, 0.0000, { 6.8668, 5.8800, 61.2166 }, { 8.0930, 5.8800, 72.1480 }, 45.0000, 0.0000 },
	{ "C11", 1, 4.0000, { 6.8668, 5.8800, 61.2166 }, { 8.0930, 5.8800, 72.1480 }, 45.0000, 0.0000 },
	{ "C11", 1, 8.0000, { 6.8668, 5.8800, 61.2166 }, { 8.0930, 5.8800, 72.1480 }, 45.0000, 0.0000 },
	{ "C11", 2, 0.0000, { -26.0000, 9.6000, -16.5000 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 2, 5.0000, { -26.0000, 9.6000, -16.5000 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 2, 10.0000, { -26.0000, 9.6000, -16.5000 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 3, 0.0000, { -21.5000, 6.2000, -10.2942 }, { -26.0000, 5.8000, -2.5000 }, 40.0000, 0.0000 },
	{ "C11", 3, 4.5000, { -21.5000, 6.2000, -10.2942 }, { -26.0000, 5.8000, -2.5000 }, 40.0000, 0.0000 },
	{ "C11", 3, 9.0000, { -21.5000, 6.2000, -10.2942 }, { -26.0000, 5.8000, -2.5000 }, 40.0000, 0.0000 },
	{ "C11", 4, 0.0000, { -45.3185, 9.6000, -7.6764 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 4, 3.0000, { -42.4207, 9.6000, -6.8999 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 4, 6.0000, { -39.5230, 9.6000, -6.1235 }, { -26.0000, 9.6000, -2.5000 }, 45.0000, 0.0000 },
	{ "C11", 5, 0.0000, { -26.0000, 11.3000, -7.5000 }, { -26.0000, 11.3000, -2.5000 }, 36.0000, 0.0000 },
	{ "C11", 5, 6.0000, { -26.0000, 11.3000, -7.5000 }, { -26.0000, 11.3000, -2.5000 }, 36.0000, 0.0000 },
	{ "C11", 5, 12.0000, { -26.0000, 11.3000, -7.5000 }, { -26.0000, 11.3000, -2.5000 }, 36.0000, 0.0000 },
	{ "C12", 1, 0.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C12", 1, 3.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C12", 1, 6.0000, { -146.0000, 13.0000, 46.0000 }, { -194.0000, 3.0000, 73.0000 }, 58.0000, 0.0000 },
	{ "C12", 2, 0.0000, { -221.0073, 6.0500, 63.4871 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 2, 2.5000, { -221.0073, 6.0500, 63.4871 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 2, 5.0000, { -221.0073, 6.0500, 63.4871 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 3, 0.0000, { -204.9777, 6.2500, 65.4786 }, { -210.4000, 6.2500, 66.4000 }, 36.0000, 0.0000 },
	{ "C12", 3, 4.5000, { -204.9777, 6.2500, 65.4786 }, { -210.4000, 6.2500, 66.4000 }, 36.0000, 0.0000 },
	{ "C12", 3, 9.0000, { -204.9777, 6.2500, 65.4786 }, { -210.4000, 6.2500, 66.4000 }, 36.0000, 0.0000 },
	{ "C12", 4, 0.0000, { -178.0315, 4.6500, 67.8869 }, { -173.5000, 4.2500, 70.0000 }, 36.0000, 0.0000 },
	{ "C12", 4, 2.5000, { -178.0315, 4.6500, 67.8869 }, { -173.5000, 4.2500, 70.0000 }, 36.0000, 0.0000 },
	{ "C12", 4, 5.0000, { -178.0315, 4.6500, 67.8869 }, { -173.5000, 4.2500, 70.0000 }, 36.0000, 0.0000 },
	{ "C12", 5, 0.0000, { -200.4597, 6.0500, 71.1106 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 5, 2.0000, { -200.4597, 6.0500, 71.1106 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 5, 4.0000, { -200.4597, 6.0500, 71.1106 }, { -210.4000, 5.9000, 66.4000 }, 45.0000, 0.0000 },
	{ "C12", 6, 0.0000, { -181.9524, 6.1500, 88.1262 }, { -173.5000, 4.6500, 70.0000 }, 45.0000, 0.0000 },
	{ "C12", 6, 4.5000, { -180.0506, 6.1500, 84.0478 }, { -173.5000, 4.6500, 70.0000 }, 45.0000, 0.0000 },
	{ "C12", 6, 9.0000, { -178.1488, 6.1500, 79.9694 }, { -173.5000, 4.6500, 70.0000 }, 45.0000, 0.0000 },
	{ "C13", 1, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C13", 1, 2.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C13", 1, 4.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C13", 2, 0.0000, { 0.0000, 0.8000, 24.0000 }, { 0.0000, 8.0000, 60.0000 }, 55.0000, -3.0000 },
	{ "C13", 2, 5.0000, { 0.0000, 0.8000, 24.0000 }, { 0.0000, 8.0000, 60.0000 }, 55.0000, -3.0000 },
	{ "C13", 2, 10.0000, { 0.0000, 0.8000, 24.0000 }, { 0.0000, 8.0000, 60.0000 }, 55.0000, -3.0000 },
	{ "C13", 3, 0.0000, { -16.7417, 7.1000, 6.9520 }, { 0.0000, 7.1000, 4.0000 }, 50.0000, 0.0000 },
	{ "C13", 3, 5.0000, { -16.7417, 7.1000, 6.9520 }, { 0.0000, 7.1000, 4.0000 }, 50.0000, 0.0000 },
	{ "C13", 3, 10.0000, { -16.7417, 7.1000, 6.9520 }, { 0.0000, 7.1000, 4.0000 }, 50.0000, 0.0000 },
	{ "C13", 4, 0.0000, { -9.0000, 5.8000, 4.0000 }, { 0.0000, 5.6000, 4.0000 }, 44.0000, 0.0000 },
	{ "C13", 4, 3.5000, { -9.0000, 5.8000, 4.0000 }, { 0.0000, 5.6000, 4.0000 }, 44.0000, 0.0000 },
	{ "C13", 4, 7.0000, { -9.0000, 5.8000, 4.0000 }, { 0.0000, 5.6000, 4.0000 }, 44.0000, 0.0000 },
	{ "C13", 5, 0.0000, { 7.2500, 10.8000, 8.6971 }, { 5.0000, 9.6000, 4.8000 }, 36.0000, 0.0000 },
	{ "C13", 5, 4.0000, { 7.2500, 10.8000, 8.6971 }, { 5.0000, 9.6000, 4.8000 }, 36.0000, 0.0000 },
	{ "C13", 5, 8.0000, { 7.2500, 10.8000, 8.6971 }, { 5.0000, 9.6000, 4.8000 }, 36.0000, 0.0000 },
	{ "C13", 6, 0.0000, { -12.2160, 6.8000, 8.4463 }, { 0.0000, 6.2000, 4.0000 }, 45.0000, 0.0000 },
	{ "C13", 6, 3.0000, { -12.2160, 6.8000, 8.4463 }, { 0.0000, 6.2000, 4.0000 }, 45.0000, 0.0000 },
	{ "C13", 6, 6.0000, { -12.2160, 6.8000, 8.4463 }, { 0.0000, 6.2000, 4.0000 }, 45.0000, 0.0000 },
	{ "C13", 7, 0.0000, { -5.5000, 4.2000, -0.5263 }, { 0.0000, 8.2000, 9.0000 }, 50.0000, -3.0000 },
	{ "C13", 7, 4.5000, { -5.5000, 4.2000, -0.5263 }, { 0.0000, 8.2000, 9.0000 }, 50.0000, -3.0000 },
	{ "C13", 7, 9.0000, { -5.5000, 4.2000, -0.5263 }, { 0.0000, 8.2000, 9.0000 }, 50.0000, -3.0000 },
	{ "C13", 8, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C13", 8, 6.5000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C13", 8, 13.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C14", 1, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C14", 1, 3.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C14", 1, 6.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C14", 2, 0.0000, { -11.0000, 17.6000, -4.0000 }, { -11.0000, 2.6000, -9.5000 }, 44.0000, 0.0000 },
	{ "C14", 2, 2.0000, { -11.0000, 17.6000, -4.0000 }, { -11.0000, 2.6000, -9.5000 }, 44.0000, 0.0000 },
	{ "C14", 2, 4.0000, { -11.0000, 17.6000, -4.0000 }, { -11.0000, 2.6000, -9.5000 }, 44.0000, 0.0000 },
	{ "C14", 3, 0.0000, { -5.0000, 6.6000, -2.0000 }, { -11.0000, 5.8000, -8.0000 }, 38.0000, 0.0000 },
	{ "C14", 3, 4.5000, { -5.0000, 6.6000, -2.0000 }, { -11.0000, 5.8000, -8.0000 }, 38.0000, 0.0000 },
	{ "C14", 3, 9.0000, { -5.0000, 6.6000, -2.0000 }, { -11.0000, 5.8000, -8.0000 }, 38.0000, 0.0000 },
	{ "C14", 4, 0.0000, { -6.2491, 6.0000, -10.8790 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C14", 4, 3.5000, { -6.2491, 6.0000, -10.8790 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C14", 4, 7.0000, { -6.2491, 6.0000, -10.8790 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C14", 5, 0.0000, { -8.0000, 6.4000, -12.1962 }, { -11.0000, 3.6000, -7.0000 }, 36.0000, 0.0000 },
	{ "C14", 5, 3.5000, { -8.0000, 6.4000, -12.1962 }, { -11.0000, 3.6000, -7.0000 }, 36.0000, 0.0000 },
	{ "C14", 5, 7.0000, { -8.0000, 6.4000, -12.1962 }, { -11.0000, 3.6000, -7.0000 }, 36.0000, 0.0000 },
	{ "C14", 6, 0.0000, { -17.4279, 7.2000, -14.6604 }, { -11.0000, 7.1000, -7.0000 }, 45.0000, 0.0000 },
	{ "C14", 6, 3.5000, { -17.4279, 7.2000, -14.6604 }, { -11.0000, 7.1000, -7.0000 }, 45.0000, 0.0000 },
	{ "C14", 6, 7.0000, { -17.4279, 7.2000, -14.6604 }, { -11.0000, 7.1000, -7.0000 }, 45.0000, 0.0000 },
	{ "C14", 7, 0.0000, { -11.0000, -10.1600, -49.9000 }, { -11.0000, -6.1600, -33.9000 }, 55.0000, 0.0000 },
	{ "C14", 7, 3.0000, { -11.0000, -10.1600, -49.9000 }, { -11.0000, -6.1600, -33.9000 }, 55.0000, 0.0000 },
	{ "C14", 7, 6.0000, { -11.0000, -10.1600, -49.9000 }, { -11.0000, -6.1600, -33.9000 }, 55.0000, 0.0000 },
	{ "C14", 8, 0.0000, { -16.2000, -9.7600, -42.6000 }, { -16.2000, -9.7600, -47.1000 }, 36.0000, 0.0000 },
	{ "C14", 8, 2.0000, { -16.2000, -9.7600, -42.6000 }, { -16.2000, -9.7600, -47.1000 }, 36.0000, 0.0000 },
	{ "C14", 8, 4.0000, { -16.2000, -9.7600, -42.6000 }, { -16.2000, -9.7600, -47.1000 }, 36.0000, 0.0000 },
	{ "C14", 9, 0.0000, { -10.4900, 6.0000, -3.0303 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C14", 9, 5.0000, { -10.4900, 6.0000, -3.0303 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C14", 9, 10.0000, { -10.4900, 6.0000, -3.0303 }, { 0.5000, 5.8000, -3.5000 }, 45.0000, 0.0000 },
	{ "C15", 1, 0.0000, { -11.0000, -7.6600, -86.2000 }, { -11.0000, -9.1600, -126.2000 }, 64.0000, 0.0000 },
	{ "C15", 1, 2.5000, { -11.0000, -7.6600, -86.2000 }, { -11.0000, -9.1600, -126.2000 }, 64.0000, 0.0000 },
	{ "C15", 1, 5.0000, { -11.0000, -7.6600, -86.2000 }, { -11.0000, -9.1600, -126.2000 }, 64.0000, 0.0000 },
	{ "C15", 2, 0.0000, { -3.0000, -6.1600, -108.2000 }, { -25.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 2, 6.5000, { -3.0536, -6.1600, -109.7346 }, { -25.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 2, 13.0000, { -3.2141, -6.1600, -111.2618 }, { -25.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 3, 0.0000, { -3.0000, -6.1600, -124.2000 }, { -25.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 3, 6.0000, { -3.0000, -6.1600, -124.2000 }, { -25.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 3, 12.0000, { -3.0000, -6.1600, -124.2000 }, { -25.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 4, 0.0000, { -3.0000, -6.1600, -140.2000 }, { -25.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 4, 6.5000, { -3.0000, -6.1600, -140.2000 }, { -25.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 4, 13.0000, { -3.0000, -6.1600, -140.2000 }, { -25.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 5, 0.0000, { -19.0000, -6.1600, -108.2000 }, { 3.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 5, 7.0000, { -19.0000, -6.1600, -108.2000 }, { 3.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 5, 14.0000, { -19.0000, -6.1600, -108.2000 }, { 3.0000, -5.7600, -108.2000 }, 42.0000, 0.0000 },
	{ "C15", 6, 0.0000, { -19.0000, -6.1600, -124.2000 }, { 3.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 6, 5.5000, { -19.0000, -6.1600, -124.2000 }, { 3.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 6, 11.0000, { -19.0000, -6.1600, -124.2000 }, { 3.0000, -5.7600, -124.2000 }, 42.0000, 0.0000 },
	{ "C15", 7, 0.0000, { -19.0000, -6.1600, -140.2000 }, { 3.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 7, 2.5000, { -19.0000, -6.1600, -140.2000 }, { 3.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 7, 5.0000, { -19.0000, -6.1600, -140.2000 }, { 3.0000, -5.7600, -140.2000 }, 42.0000, 0.0000 },
	{ "C15", 8, 0.0000, { -4.5055, -9.2600, -140.1432 }, { -15.2000, -10.2600, -134.7000 }, 45.0000, 0.0000 },
	{ "C15", 8, 5.5000, { -4.5055, -9.2600, -140.1432 }, { -15.2000, -10.2600, -134.7000 }, 45.0000, 0.0000 },
	{ "C15", 8, 11.0000, { -4.5055, -9.2600, -140.1432 }, { -15.2000, -10.2600, -134.7000 }, 45.0000, 0.0000 },
	{ "C16", 1, 0.0000, { -7.2590, -10.8000, -56.9279 }, { -9.8000, -11.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 1, 2.5000, { -7.2590, -10.8000, -56.9279 }, { -9.8000, -11.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 1, 5.0000, { -7.2590, -10.8000, -56.9279 }, { -9.8000, -11.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 2, 0.0000, { -6.2027, -11.3500, -45.0602 }, { -9.8000, -11.3500, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 2, 3.5000, { -6.2027, -11.3500, -45.0602 }, { -9.8000, -11.3500, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 2, 7.0000, { -6.2027, -11.3500, -45.0602 }, { -9.8000, -11.3500, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 3, 0.0000, { -5.9852, -8.8000, -47.1272 }, { -9.0000, -9.1000, -48.2000 }, 36.0000, 0.0000 },
	{ "C16", 3, 2.0000, { -5.9852, -8.8000, -47.1272 }, { -9.0000, -9.1000, -48.2000 }, 36.0000, 0.0000 },
	{ "C16", 3, 4.0000, { -5.9852, -8.8000, -47.1272 }, { -9.0000, -9.1000, -48.2000 }, 36.0000, 0.0000 },
	{ "C16", 4, 0.0000, { -12.5528, -10.0000, -32.4948 }, { -9.8000, -10.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 4, 3.5000, { -12.5528, -10.0000, -32.4948 }, { -9.8000, -10.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 4, 7.0000, { -12.5528, -10.0000, -32.4948 }, { -9.8000, -10.2000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 5, 0.0000, { -5.6049, -11.2000, -45.4033 }, { -9.8000, -11.3000, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 5, 4.5000, { -5.6049, -11.2000, -45.4033 }, { -9.8000, -11.3000, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 5, 9.0000, { -5.6049, -11.2000, -45.4033 }, { -9.8000, -11.3000, -45.2000 }, 36.0000, 0.0000 },
	{ "C16", 6, 0.0000, { -8.6000, -11.3600, -38.9000 }, { -3.8000, -11.3600, -43.9000 }, 42.0000, 0.0000 },
	{ "C16", 6, 2.0000, { -8.6000, -11.3600, -38.9000 }, { -3.8000, -11.3600, -43.9000 }, 42.0000, 0.0000 },
	{ "C16", 6, 4.0000, { -8.6000, -11.3600, -38.9000 }, { -3.8000, -11.3600, -43.9000 }, 42.0000, 0.0000 },
	{ "C16", 7, 0.0000, { -11.0000, -12.3600, -38.9000 }, { -11.0000, -3.1600, -74.9000 }, 58.0000, 0.0000 },
	{ "C16", 7, 2.0000, { -11.0000, -12.3600, -38.9000 }, { -11.0000, -3.1600, -74.9000 }, 58.0000, 0.0000 },
	{ "C16", 7, 4.0000, { -11.0000, -12.3600, -38.9000 }, { -11.0000, -3.1600, -74.9000 }, 58.0000, 0.0000 },
	{ "C16", 8, 0.0000, { -7.2590, -10.6000, -56.9279 }, { -9.8000, -11.0000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 8, 5.0000, { -7.2590, -10.6000, -56.9279 }, { -9.8000, -11.0000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 8, 10.0000, { -7.2590, -10.6000, -56.9279 }, { -9.8000, -11.0000, -45.2000 }, 45.0000, 0.0000 },
	{ "C16", 9, 0.0000, { -11.0000, -7.6600, -28.9000 }, { -11.0000, -10.6600, -74.9000 }, 62.0000, 0.0000 },
	{ "C16", 9, 4.5000, { -11.0000, -7.6600, -28.9000 }, { -11.0000, -10.6600, -74.9000 }, 62.0000, 0.0000 },
	{ "C16", 9, 9.0000, { -11.0000, -7.6600, -28.9000 }, { -11.0000, -10.6600, -74.9000 }, 62.0000, 0.0000 },
	{ "C17", 1, 0.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C17", 1, 3.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C17", 1, 6.0000, { 0.0000, 20.0000, 6.0000 }, { 0.0000, 3.0000, 50.0000 }, 60.0000, 0.0000 },
	{ "C17", 2, 0.0000, { 40.0000, 7.0000, 14.0000 }, { 28.0000, 3.5000, 46.0000 }, 50.0000, 0.0000 },
	{ "C17", 2, 25.5000, { 0.0000, 7.0000, 14.0000 }, { 0.0000, 3.5000, 46.0000 }, 50.0000, 0.0000 },
	{ "C17", 2, 51.0000, { -40.0000, 7.0000, 14.0000 }, { -28.0000, 3.5000, 46.0000 }, 50.0000, 0.0000 },
	{ "C17", 3, 0.0000, { 31.2489, 4.9000, 42.4272 }, { 30.7850, 4.9000, 31.4370 }, 45.0000, 0.0000 },
	{ "C17", 3, 2.5000, { 31.2489, 4.9000, 42.4272 }, { 30.7850, 4.9000, 31.4370 }, 45.0000, 0.0000 },
	{ "C17", 3, 5.0000, { 31.2489, 4.9000, 42.4272 }, { 30.7850, 4.9000, 31.4370 }, 45.0000, 0.0000 },
	{ "C17", 4, 0.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C17", 4, 4.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C17", 4, 8.0000, { 0.0000, 15.0000, 70.0000 }, { 0.0000, 4.0000, -6.0000 }, 60.0000, 0.0000 },
	{ "C17", 5, 0.0000, { 0.0000, 2.0000, 175.0000 }, { 0.0000, 68.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C17", 5, 5.0000, { 0.0000, 2.0000, 175.0000 }, { 0.0000, 68.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C17", 5, 10.0000, { 0.0000, 2.0000, 175.0000 }, { 0.0000, 68.0000, -85.0000 }, 60.0000, 0.0000 },
	{ "C18", 1, 0.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C18", 1, 4.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C18", 1, 8.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C18", 2, 0.0000, { -8.0301, 3.4000, -5.4681 }, { 0.0000, 11.6000, 6.0000 }, 50.0000, 3.0000 },
	{ "C18", 2, 2.5000, { -8.0301, 3.4000, -5.4681 }, { 0.0000, 11.6000, 6.0000 }, 50.0000, 3.0000 },
	{ "C18", 2, 5.0000, { -8.0301, 3.4000, -5.4681 }, { 0.0000, 11.6000, 6.0000 }, 50.0000, 3.0000 },
	{ "C18", 3, 0.0000, { -4.6488, 6.0000, 3.9694 }, { 0.0000, 5.8000, -6.0000 }, 45.0000, 0.0000 },
	{ "C18", 3, 3.0000, { -4.6488, 6.0000, 3.9694 }, { 0.0000, 5.8000, -6.0000 }, 45.0000, 0.0000 },
	{ "C18", 3, 6.0000, { -4.6488, 6.0000, 3.9694 }, { 0.0000, 5.8000, -6.0000 }, 45.0000, 0.0000 },
	{ "C18", 4, 0.0000, { 4.3303, 14.0000, 8.2235 }, { 2.2000, 13.0000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 4, 2.5000, { 4.3303, 14.0000, 8.2235 }, { 2.2000, 13.0000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 4, 5.0000, { 4.3303, 14.0000, 8.2235 }, { 2.2000, 13.0000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 5, 0.0000, { 5.9640, 12.8000, 5.0537 }, { 2.2000, 12.2000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 5, 2.5000, { 5.9640, 12.8000, 5.0537 }, { 2.2000, 12.2000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 5, 5.0000, { 5.9640, 12.8000, 5.0537 }, { 2.2000, 12.2000, 3.7000 }, 36.0000, 0.0000 },
	{ "C18", 6, 0.0000, { -4.1042, 10.6000, -5.2763 }, { 0.0000, 11.6000, 6.0000 }, 45.0000, 0.0000 },
	{ "C18", 6, 3.0000, { -4.1042, 10.6000, -5.2763 }, { 0.0000, 11.6000, 6.0000 }, 45.0000, 0.0000 },
	{ "C18", 6, 6.0000, { -4.1042, 10.6000, -5.2763 }, { 0.0000, 11.6000, 6.0000 }, 45.0000, 0.0000 },
	{ "C18", 7, 0.0000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C18", 7, 2.5000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C18", 7, 5.0000, { 34.0000, 12.0000, 16.0000 }, { 0.0000, 6.6000, -8.0000 }, 50.0000, 0.0000 },
	{ "C18", 8, 0.0000, { -6.7293, 6.2000, 19.1141 }, { 0.0000, 5.6000, -6.0000 }, 45.0000, 0.0000 },
	{ "C18", 8, 10.0000, { -4.1411, 6.2000, 9.4548 }, { 0.0000, 5.6000, -6.0000 }, 45.0000, 0.0000 },
	{ "C18", 8, 20.0000, { -1.5529, 6.2000, -0.2044 }, { 0.0000, 5.6000, -6.0000 }, 45.0000, 0.0000 },
	{ "C19", 1, 0.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C19", 1, 3.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C19", 1, 6.0000, { 0.0000, 13.0000, 36.0000 }, { 0.0000, 5.0000, -10.0000 }, 60.0000, 0.0000 },
	{ "C19", 2, 0.0000, { 1.4235, 5.7000, -3.6874 }, { 0.0000, 5.7000, -9.0000 }, 36.0000, 0.0000 },
	{ "C19", 2, 4.0000, { 1.4235, 5.7000, -3.6874 }, { 0.0000, 5.7000, -9.0000 }, 36.0000, 0.0000 },
	{ "C19", 2, 8.0000, { 1.4235, 5.7000, -3.6874 }, { 0.0000, 5.7000, -9.0000 }, 36.0000, 0.0000 },
	{ "C19", 3, 0.0000, { 0.0000, 5.6000, -1.0000 }, { 0.0000, 5.6000, -9.0000 }, 55.0000, 0.0000 },
	{ "C19", 3, 6.0000, { 0.0000, 24.6000, 30.0000 }, { 0.0000, 5.6000, -9.0000 }, 55.0000, 0.0000 },
	{ "C19", 3, 12.0000, { 0.0000, 43.6000, 61.0000 }, { 0.0000, 5.6000, -9.0000 }, 55.0000, 0.0000 },
	{ "C19", 4, 0.0000, { 1.9101, 10.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 4, 2.5000, { 1.9101, 10.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 4, 5.0000, { 1.9101, 10.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 5, 0.0000, { 0.8350, 11.6600, -13.0584 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C19", 5, 2.5000, { 0.8350, 11.6600, -13.0584 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C19", 5, 5.0000, { 0.8350, 11.6600, -13.0584 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C19", 6, 0.0000, { -2.4949, 9.9600, -7.2622 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 6, 3.5000, { -2.4949, 9.9600, -7.2622 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 6, 7.0000, { -2.4949, 9.9600, -7.2622 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C19", 7, 0.0000, { -8.8564, 3.4000, -15.8764 }, { -7.0000, 11.6000, -2.0000 }, 50.0000, 3.0000 },
	{ "C19", 7, 2.5000, { -8.8564, 3.4000, -15.8764 }, { -7.0000, 11.6000, -2.0000 }, 50.0000, 3.0000 },
	{ "C19", 7, 5.0000, { -8.8564, 3.4000, -15.8764 }, { -7.0000, 11.6000, -2.0000 }, 50.0000, 3.0000 },
	{ "C19", 8, 0.0000, { 1.0886, 10.6000, -10.8643 }, { -7.0000, 11.1000, -2.0000 }, 45.0000, 0.0000 },
	{ "C19", 8, 4.0000, { 1.0886, 10.6000, -10.8643 }, { -7.0000, 11.1000, -2.0000 }, 45.0000, 0.0000 },
	{ "C19", 8, 8.0000, { 1.0886, 10.6000, -10.8643 }, { -7.0000, 11.1000, -2.0000 }, 45.0000, 0.0000 },
	{ "C19", 9, 0.0000, { -8.3109, 9.6000, -7.8550 }, { -7.0000, 10.6000, -2.0000 }, 38.0000, 0.0000 },
	{ "C19", 9, 2.5000, { -8.3109, 9.6000, -7.8550 }, { -7.0000, 10.6000, -2.0000 }, 38.0000, 0.0000 },
	{ "C19", 9, 5.0000, { -8.3109, 9.6000, -7.8550 }, { -7.0000, 10.6000, -2.0000 }, 38.0000, 0.0000 },
	{ "C19", 10, 0.0000, { 2.7269, 4.5900, 1.3387 }, { -3.7000, 4.5900, 9.0000 }, 45.0000, 0.0000 },
	{ "C19", 10, 2.5000, { 2.7269, 4.5900, 1.3387 }, { -3.7000, 4.5900, 9.0000 }, 45.0000, 0.0000 },
	{ "C19", 10, 5.0000, { 2.7269, 4.5900, 1.3387 }, { -3.7000, 4.5900, 9.0000 }, 45.0000, 0.0000 },
	{ "C19", 11, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C19", 11, 3.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C19", 11, 6.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C20", 1, 0.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C20", 1, 7.5000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C20", 1, 15.0000, { 0.0000, 17.0000, 56.0000 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C20", 2, 0.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C20", 2, 7.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C20", 2, 14.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "C20", 3, 0.0000, { 3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 3, 4.5000, { 3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 3, 9.0000, { 3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 4, 0.0000, { 1.2941, 6.5000, 1.2296 }, { 0.0000, 6.1000, -3.6000 }, 38.0000, 0.0000 },
	{ "C20", 4, 3.0000, { 1.2941, 6.5000, 1.2296 }, { 0.0000, 6.1000, -3.6000 }, 38.0000, 0.0000 },
	{ "C20", 4, 6.0000, { 1.2941, 6.5000, 1.2296 }, { 0.0000, 6.1000, -3.6000 }, 38.0000, 0.0000 },
	{ "C20", 5, 0.0000, { -1.9101, 9.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 5, 5.5000, { -1.9101, 9.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 5, 11.0000, { -1.9101, 9.4600, -8.1671 }, { 0.0000, 10.9600, -19.0000 }, 45.0000, 0.0000 },
	{ "C20", 6, 0.0000, { 0.0000, 11.6600, -13.0000 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C20", 6, 9.0000, { 0.0000, 11.6600, -13.0000 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C20", 6, 18.0000, { 0.0000, 11.6600, -13.0000 }, { 0.0000, 11.8600, -19.0000 }, 36.0000, 0.0000 },
	{ "C20", 7, 0.0000, { -8.0000, 4.4600, -5.1436 }, { 0.0000, 12.4600, -19.0000 }, 50.0000, 0.0000 },
	{ "C20", 7, 7.0000, { -8.0000, 4.4600, -5.1436 }, { 0.0000, 12.4600, -19.0000 }, 50.0000, 0.0000 },
	{ "C20", 7, 14.0000, { -8.0000, 4.4600, -5.1436 }, { 0.0000, 12.4600, -19.0000 }, 50.0000, 0.0000 },
	{ "C20", 8, 0.0000, { 0.0000, 5.0000, 38.0000 }, { 0.0000, 7.0000, 26.0000 }, 45.0000, 0.0000 },
	{ "C20", 8, 11.5000, { 7.7135, 8.0000, 35.1925 }, { 0.0000, 7.0000, 26.0000 }, 45.0000, 0.0000 },
	{ "C20", 8, 23.0000, { 11.8177, 11.0000, 28.0838 }, { 0.0000, 7.0000, 26.0000 }, 45.0000, 0.0000 },
	{ "FB", 1, 0.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "FB", 1, 2.5000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "FB", 1, 5.0000, { 0.0000, 8.1000, 9.4000 }, { 0.0000, 6.8000, -3.6000 }, 40.0000, 0.0000 },
	{ "FB", 2, 0.0000, { -3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "FB", 2, 2.0000, { -3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "FB", 2, 4.0000, { -3.3646, 9.9600, -6.4430 }, { 0.0000, 10.4600, -19.0000 }, 45.0000, 0.0000 },
	{ "FB", 3, 0.0000, { 7.0000, 7.0000, -16.0000 }, { 0.0000, 7.0000, -16.0000 }, 36.0000, 0.0000 },
	{ "FB", 3, 2.5000, { 7.0000, 7.0000, -16.0000 }, { 0.0000, 7.0000, -16.0000 }, 36.0000, 0.0000 },
	{ "FB", 3, 5.0000, { 7.0000, 7.0000, -16.0000 }, { 0.0000, 7.0000, -16.0000 }, 36.0000, 0.0000 },
	{ "FB", 4, 0.0000, { -7.6604, 6.1000, -19.4279 }, { 0.0000, 11.6000, -13.0000 }, 50.0000, 3.0000 },
	{ "FB", 4, 3.0000, { -7.6604, 6.1000, -19.4279 }, { 0.0000, 11.6000, -13.0000 }, 50.0000, 3.0000 },
	{ "FB", 4, 6.0000, { -7.6604, 6.1000, -19.4279 }, { 0.0000, 11.6000, -13.0000 }, 50.0000, 3.0000 },
	{ "FB", 5, 0.0000, { -11.0000, -13.2600, -127.2000 }, { -11.0000, -7.1600, -139.2000 }, 55.0000, 0.0000 },
	{ "FB", 5, 3.5000, { -11.0000, -13.2600, -127.2000 }, { -11.0000, -7.1600, -139.2000 }, 55.0000, 0.0000 },
	{ "FB", 5, 7.0000, { -11.0000, -13.2600, -127.2000 }, { -11.0000, -7.1600, -139.2000 }, 55.0000, 0.0000 },
	{ "FB", 6, 0.0000, { 2.0838, 10.1000, -24.8177 }, { 0.0000, 10.6000, -13.0000 }, 45.0000, 0.0000 },
	{ "FB", 6, 4.5000, { 2.0838, 10.1000, -24.8177 }, { 0.0000, 10.6000, -13.0000 }, 45.0000, 0.0000 },
	{ "FB", 6, 9.0000, { 2.0838, 10.1000, -24.8177 }, { 0.0000, 10.6000, -13.0000 }, 45.0000, 0.0000 },
	{ "FB", 7, 0.0000, { 0.0000, 16.9328, 55.4719 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "FB", 7, 6.0000, { 0.0000, 18.5741, 68.3678 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "FB", 7, 12.0000, { 0.0000, 20.2154, 81.2638 }, { 0.0000, 8.6000, -10.0000 }, 58.0000, 0.0000 },
	{ "C04:compas", 1, 0.0000, { -5.1535, 24.2000, 30.7968 }, { 51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:compas", 1, 2.0000, { -5.1535, 24.2000, 30.7968 }, { 51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:compas", 1, 4.0000, { -5.1535, 24.2000, 30.7968 }, { 51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:compas", 2, 0.0000, { 39.8819, 3.0000, 40.1618 }, { 51.1560, 9.4300, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:compas", 2, 2.0000, { 42.7004, 3.0000, 43.0001 }, { 51.1560, 9.4300, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:compas", 2, 4.0000, { 45.5190, 3.0000, 45.8384 }, { 51.1560, 9.4300, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:compas", 3, 0.0000, { 43.4051, 8.0945, 43.7097 }, { 51.1560, 8.0945, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:compas", 3, 10.0000, { 43.4051, 7.9500, 43.7097 }, { 51.1560, 7.9500, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:compas", 3, 20.0000, { 43.4051, 7.9500, 43.7097 }, { 51.1560, 7.9500, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:compas", 4, 0.0000, { 43.3350, 6.0945, 55.6390 }, { 43.3350, 6.0945, 43.6390 }, 45.0000, 0.0000 },
	{ "C04:compas", 4, 3.5000, { 43.3350, 5.9500, 55.6390 }, { 43.3350, 5.9500, 43.6390 }, 45.0000, 0.0000 },
	{ "C04:compas", 4, 7.0000, { 43.3350, 5.9500, 55.6390 }, { 43.3350, 5.9500, 43.6390 }, 45.0000, 0.0000 },
	{ "C04:primavera", 1, 0.0000, { -6.5984, 25.6200, 30.7605 }, { 48.4670, 6.6200, 54.5890 }, 58.0000, 0.0000 },
	{ "C04:primavera", 1, 2.0000, { -6.5984, 25.6200, 30.7605 }, { 48.4670, 6.6200, 54.5890 }, 58.0000, 0.0000 },
	{ "C04:primavera", 1, 4.0000, { -6.5984, 25.6200, 30.7605 }, { 48.4670, 6.6200, 54.5890 }, 58.0000, 0.0000 },
	{ "C04:primavera", 2, 0.0000, { 37.8441, 4.4200, 42.6243 }, { 48.4670, 10.9600, 54.5890 }, 50.0000, 3.0000 },
	{ "C04:primavera", 2, 2.0000, { 40.4998, 4.4200, 45.6155 }, { 48.4670, 10.9600, 54.5890 }, 50.0000, 3.0000 },
	{ "C04:primavera", 2, 4.0000, { 43.1556, 4.4200, 48.6066 }, { 48.4670, 10.9600, 54.5890 }, 50.0000, 3.0000 },
	{ "C04:primavera", 3, 0.0000, { 41.1638, 9.5945, 46.3633 }, { 48.4670, 9.5945, 54.5890 }, 45.0000, 0.0000 },
	{ "C04:primavera", 3, 10.0000, { 41.1638, 9.4500, 46.3633 }, { 48.4670, 9.4500, 54.5890 }, 45.0000, 0.0000 },
	{ "C04:primavera", 3, 20.0000, { 41.1638, 9.4500, 46.3633 }, { 48.4670, 9.4500, 54.5890 }, 45.0000, 0.0000 },
	{ "C04:primavera", 4, 0.0000, { 44.4830, 7.5145, 62.1020 }, { 44.4830, 7.5145, 50.1020 }, 45.0000, 0.0000 },
	{ "C04:primavera", 4, 3.5000, { 44.4830, 7.3700, 62.1020 }, { 44.4830, 7.3700, 50.1020 }, 45.0000, 0.0000 },
	{ "C04:primavera", 4, 7.0000, { 44.4830, 7.3700, 62.1020 }, { 44.4830, 7.3700, 50.1020 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 1, 0.0000, { -8.5542, 24.2000, 30.0303 }, { 45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:girasoles", 1, 2.0000, { -8.5542, 24.2000, 30.0303 }, { 45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:girasoles", 1, 4.0000, { -8.5542, 24.2000, 30.0303 }, { 45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:girasoles", 2, 0.0000, { 35.1567, 13.9600, 44.3569 }, { 45.0950, 6.2300, 56.8960 }, 50.0000, 0.0000 },
	{ "C04:girasoles", 2, 2.0000, { 37.6412, 13.9600, 47.4917 }, { 45.0950, 6.2300, 56.8960 }, 50.0000, 0.0000 },
	{ "C04:girasoles", 2, 4.0000, { 40.1258, 13.9600, 50.6264 }, { 45.0950, 6.2300, 56.8960 }, 50.0000, 0.0000 },
	{ "C04:girasoles", 3, 0.0000, { 38.2624, 5.9145, 48.2754 }, { 45.0950, 5.9145, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 3, 10.0000, { 38.2624, 5.7700, 48.2754 }, { 45.0950, 5.7700, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 3, 20.0000, { 38.2624, 5.7700, 48.2754 }, { 45.0950, 5.7700, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 4, 0.0000, { 38.2010, 6.0945, 60.1970 }, { 38.2010, 6.0945, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 4, 3.5000, { 38.2010, 5.9500, 60.1970 }, { 38.2010, 5.9500, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:girasoles", 4, 7.0000, { 38.2010, 5.9500, 60.1970 }, { 38.2010, 5.9500, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 1, 0.0000, { -9.9860, 25.6200, 29.8336 }, { 42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:cerezo", 1, 2.0000, { -9.9860, 25.6200, 29.8336 }, { 42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:cerezo", 1, 4.0000, { -9.9860, 25.6200, 29.8336 }, { 42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:cerezo", 2, 0.0000, { 32.8571, 4.4200, 46.5777 }, { 42.0800, 10.7400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:cerezo", 2, 2.0000, { 35.1628, 4.4200, 49.8463 }, { 42.0800, 10.7400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:cerezo", 2, 4.0000, { 37.4685, 4.4200, 53.1148 }, { 42.0800, 10.7400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:cerezo", 3, 0.0000, { 35.7392, 9.4245, 50.6634 }, { 42.0800, 9.4245, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 3, 10.0000, { 35.7392, 9.2800, 50.6634 }, { 42.0800, 9.2800, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 3, 20.0000, { 35.7392, 9.2800, 50.6634 }, { 42.0800, 9.2800, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 4, 0.0000, { 38.6210, 7.5145, 66.7490 }, { 38.6210, 7.5145, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 4, 3.5000, { 38.6210, 7.3700, 66.7490 }, { 38.6210, 7.3700, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:cerezo", 4, 7.0000, { 38.6210, 7.3700, 66.7490 }, { 38.6210, 7.3700, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:bambu", 1, 0.0000, { -11.8483, 24.2000, 28.8897 }, { 38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:bambu", 1, 2.0000, { -11.8483, 24.2000, 28.8897 }, { 38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:bambu", 1, 4.0000, { -11.8483, 24.2000, 28.8897 }, { 38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:bambu", 2, 0.0000, { 29.9933, 3.0000, 47.9992 }, { 38.4720, 10.4500, 61.5680 }, 50.0000, 3.0000 },
	{ "C04:bambu", 2, 2.0000, { 32.1130, 3.0000, 51.3914 }, { 38.4720, 10.4500, 61.5680 }, 50.0000, 3.0000 },
	{ "C04:bambu", 2, 4.0000, { 34.2326, 3.0000, 54.7836 }, { 38.4720, 10.4500, 61.5680 }, 50.0000, 3.0000 },
	{ "C04:bambu", 3, 0.0000, { 32.6429, 8.9045, 52.2395 }, { 38.4720, 8.9045, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:bambu", 3, 10.0000, { 32.6429, 8.7600, 52.2395 }, { 38.4720, 8.7600, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:bambu", 3, 20.0000, { 32.6429, 8.7600, 52.2395 }, { 38.4720, 8.7600, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:bambu", 4, 0.0000, { 32.5900, 6.0945, 64.1550 }, { 32.5900, 6.0945, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:bambu", 4, 3.5000, { 32.5900, 5.9500, 64.1550 }, { 32.5900, 5.9500, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:bambu", 4, 7.0000, { 32.5900, 5.9500, 64.1550 }, { 32.5900, 5.9500, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:selva", 1, 0.0000, { -14.9948, 24.2000, 27.3889 }, { 31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:selva", 1, 2.0000, { -14.9948, 24.2000, 27.3889 }, { 31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:selva", 1, 4.0000, { -14.9948, 24.2000, 27.3889 }, { 31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:selva", 2, 0.0000, { 24.4557, 16.0400, 51.0436 }, { 31.3690, 7.6900, 65.4730 }, 50.0000, 0.0000 },
	{ "C04:selva", 2, 2.0000, { 26.1840, 16.0400, 54.6510 }, { 31.3690, 7.6900, 65.4730 }, 50.0000, 0.0000 },
	{ "C04:selva", 2, 4.0000, { 27.9124, 16.0400, 58.2583 }, { 31.3690, 7.6900, 65.4730 }, 50.0000, 0.0000 },
	{ "C04:selva", 3, 0.0000, { 26.6161, 7.2045, 55.5528 }, { 31.3690, 7.2045, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:selva", 3, 10.0000, { 26.6161, 7.0600, 55.5528 }, { 31.3690, 7.0600, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:selva", 3, 20.0000, { 26.6161, 7.0600, 55.5528 }, { 31.3690, 7.0600, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:selva", 4, 0.0000, { 26.5730, 6.0945, 67.4630 }, { 26.5730, 6.0945, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:selva", 4, 3.5000, { 26.5730, 5.9500, 67.4630 }, { 26.5730, 5.9500, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:selva", 4, 7.0000, { 26.5730, 5.9500, 67.4630 }, { 26.5730, 5.9500, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:sabana", 1, 0.0000, { -16.3477, 25.6200, 26.8793 }, { 27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:sabana", 1, 2.0000, { -16.3477, 25.6200, 26.8793 }, { 27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:sabana", 1, 4.0000, { -16.3477, 25.6200, 26.8793 }, { 27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:sabana", 2, 0.0000, { 21.7209, 4.4200, 52.6992 }, { 27.8180, 10.2500, 67.4920 }, 50.0000, 3.0000 },
	{ "C04:sabana", 2, 2.0000, { 23.2452, 4.4200, 56.3974 }, { 27.8180, 10.2500, 67.4920 }, 50.0000, 3.0000 },
	{ "C04:sabana", 2, 4.0000, { 24.7695, 4.4200, 60.0956 }, { 27.8180, 10.2500, 67.4920 }, 50.0000, 3.0000 },
	{ "C04:sabana", 3, 0.0000, { 23.6263, 9.0345, 57.3220 }, { 27.8180, 9.0345, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:sabana", 3, 10.0000, { 23.6263, 8.8900, 57.3220 }, { 27.8180, 8.8900, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:sabana", 3, 20.0000, { 23.6263, 8.8900, 57.3220 }, { 27.8180, 8.8900, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:sabana", 4, 0.0000, { 25.5320, 7.5145, 73.9450 }, { 25.5320, 7.5145, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:sabana", 4, 3.5000, { 25.5320, 7.3700, 73.9450 }, { 25.5320, 7.3700, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:sabana", 4, 7.0000, { 25.5320, 7.3700, 73.9450 }, { 25.5320, 7.3700, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:desierto", 1, 0.0000, { -17.9540, 24.2000, 25.5475 }, { 23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:desierto", 1, 2.0000, { -17.9540, 24.2000, 25.5475 }, { 23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:desierto", 1, 4.0000, { -17.9540, 24.2000, 25.5475 }, { 23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:desierto", 2, 0.0000, { 18.6141, 3.0000, 53.4520 }, { 23.8760, 10.1400, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:desierto", 2, 2.0000, { 19.9296, 3.0000, 57.2295 }, { 23.8760, 10.1400, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:desierto", 2, 4.0000, { 21.2450, 3.0000, 61.0070 }, { 23.8760, 10.1400, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:desierto", 3, 0.0000, { 20.2584, 8.6545, 58.1739 }, { 23.8760, 8.6545, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:desierto", 3, 10.0000, { 20.2584, 8.5100, 58.1739 }, { 23.8760, 8.5100, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:desierto", 3, 20.0000, { 20.2584, 8.5100, 58.1739 }, { 23.8760, 8.5100, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:desierto", 4, 0.0000, { 20.2250, 6.0945, 70.0790 }, { 20.2250, 6.0945, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:desierto", 4, 3.5000, { 20.2250, 5.9500, 70.0790 }, { 20.2250, 5.9500, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:desierto", 4, 7.0000, { 20.2250, 5.9500, 70.0790 }, { 20.2250, 5.9500, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:oasis", 1, 0.0000, { -19.2418, 25.6200, 24.8897 }, { 20.1220, 6.6200, 70.1720 }, 58.0000, 0.0000 },
	{ "C04:oasis", 1, 2.0000, { -19.2418, 25.6200, 24.8897 }, { 20.1220, 6.6200, 70.1720 }, 58.0000, 0.0000 },
	{ "C04:oasis", 1, 4.0000, { -19.2418, 25.6200, 24.8897 }, { 20.1220, 6.6200, 70.1720 }, 58.0000, 0.0000 },
	{ "C04:oasis", 2, 0.0000, { 15.7117, 15.0000, 54.7918 }, { 20.1220, 7.3900, 70.1720 }, 50.0000, 0.0000 },
	{ "C04:oasis", 2, 2.0000, { 16.8143, 15.0000, 58.6369 }, { 20.1220, 7.3900, 70.1720 }, 50.0000, 0.0000 },
	{ "C04:oasis", 2, 4.0000, { 17.9169, 15.0000, 62.4819 }, { 20.1220, 7.3900, 70.1720 }, 50.0000, 0.0000 },
	{ "C04:oasis", 3, 0.0000, { 17.0899, 7.1045, 59.5981 }, { 20.1220, 7.1045, 70.1720 }, 45.0000, 0.0000 },
	{ "C04:oasis", 3, 10.0000, { 17.0899, 6.9600, 59.5981 }, { 20.1220, 6.9600, 70.1720 }, 45.0000, 0.0000 },
	{ "C04:oasis", 3, 20.0000, { 17.0899, 6.9600, 59.5981 }, { 20.1220, 6.9600, 70.1720 }, 45.0000, 0.0000 },
	{ "C04:oasis", 4, 0.0000, { 18.4680, 7.5145, 76.4050 }, { 18.4680, 7.5145, 64.4050 }, 45.0000, 0.0000 },
	{ "C04:oasis", 4, 3.5000, { 18.4680, 7.3700, 76.4050 }, { 18.4680, 7.3700, 64.4050 }, 45.0000, 0.0000 },
	{ "C04:oasis", 4, 7.0000, { 18.4680, 7.3700, 76.4050 }, { 18.4680, 7.3700, 64.4050 }, 45.0000, 0.0000 },
	{ "C04:oeste", 1, 0.0000, { -20.6901, 24.2000, 23.3865 }, { 16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:oeste", 1, 2.0000, { -20.6901, 24.2000, 23.3865 }, { 16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:oeste", 1, 4.0000, { -20.6901, 24.2000, 23.3865 }, { 16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:oeste", 2, 0.0000, { 12.5393, 3.0000, 55.1936 }, { 16.0840, 9.3100, 70.7960 }, 50.0000, 3.0000 },
	{ "C04:oeste", 2, 2.0000, { 13.4255, 3.0000, 59.0942 }, { 16.0840, 9.3100, 70.7960 }, 50.0000, 3.0000 },
	{ "C04:oeste", 2, 4.0000, { 14.3117, 3.0000, 62.9948 }, { 16.0840, 9.3100, 70.7960 }, 50.0000, 3.0000 },
	{ "C04:oeste", 3, 0.0000, { 13.6470, 8.0045, 60.0693 }, { 16.0840, 8.0045, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:oeste", 3, 10.0000, { 13.6470, 7.8600, 60.0693 }, { 16.0840, 7.8600, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:oeste", 3, 20.0000, { 13.6470, 7.8600, 60.0693 }, { 16.0840, 7.8600, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:oeste", 4, 0.0000, { 13.6250, 6.0945, 71.9720 }, { 13.6250, 6.0945, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:oeste", 4, 3.5000, { 13.6250, 5.9500, 71.9720 }, { 13.6250, 5.9500, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:oeste", 4, 7.0000, { 13.6250, 5.9500, 71.9720 }, { 13.6250, 5.9500, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:playa", 1, 0.0000, { -21.8965, 25.6200, 22.5897 }, { 12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:playa", 1, 2.0000, { -21.8965, 25.6200, 22.5897 }, { 12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:playa", 1, 4.0000, { -21.8965, 25.6200, 22.5897 }, { 12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:playa", 2, 0.0000, { 9.5057, 4.4200, 56.2021 }, { 12.1740, 11.7500, 71.9780 }, 50.0000, 3.0000 },
	{ "C04:playa", 2, 2.0000, { 10.1728, 4.4200, 60.1460 }, { 12.1740, 11.7500, 71.9780 }, 50.0000, 3.0000 },
	{ "C04:playa", 2, 4.0000, { 10.8399, 4.4200, 64.0900 }, { 12.1740, 11.7500, 71.9780 }, 50.0000, 3.0000 },
	{ "C04:playa", 3, 0.0000, { 10.3396, 10.2245, 61.1320 }, { 12.1740, 10.2245, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:playa", 3, 10.0000, { 10.3396, 10.0800, 61.1320 }, { 12.1740, 10.0800, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:playa", 3, 20.0000, { 10.3396, 10.0800, 61.1320 }, { 12.1740, 10.0800, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:playa", 4, 0.0000, { 11.1740, 7.5145, 78.0620 }, { 11.1740, 7.5145, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:playa", 4, 3.5000, { 11.1740, 7.3700, 78.0620 }, { 11.1740, 7.3700, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:playa", 4, 7.0000, { 11.1740, 7.3700, 78.0620 }, { 11.1740, 7.3700, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 1, 0.0000, { -23.1678, 24.2000, 20.9351 }, { 8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:arrecife", 1, 2.0000, { -23.1678, 24.2000, 20.9351 }, { 8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:arrecife", 1, 4.0000, { -23.1678, 24.2000, 20.9351 }, { 8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:arrecife", 2, 0.0000, { 6.3094, 14.1400, 56.2477 }, { 8.0930, 6.3600, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:arrecife", 2, 2.0000, { 6.7553, 14.1400, 60.2228 }, { 8.0930, 6.3600, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:arrecife", 2, 4.0000, { 7.2012, 14.1400, 64.1979 }, { 8.0930, 6.3600, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:arrecife", 3, 0.0000, { 6.8668, 6.0245, 61.2166 }, { 8.0930, 6.0245, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 3, 10.0000, { 6.8668, 5.8800, 61.2166 }, { 8.0930, 5.8800, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 3, 20.0000, { 6.8668, 5.8800, 61.2166 }, { 8.0930, 5.8800, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 4, 0.0000, { 6.8550, 6.0945, 73.1170 }, { 6.8550, 6.0945, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 4, 3.5000, { 6.8550, 5.9500, 73.1170 }, { 6.8550, 5.9500, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:arrecife", 4, 7.0000, { 6.8550, 5.9500, 73.1170 }, { 6.8550, 5.9500, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:manglar", 1, 0.0000, { -25.3571, 24.2000, 18.2215 }, { -0.0000, 5.2000, 72.6000 }, 58.0000, 0.0000 },
	{ "C04:manglar", 1, 2.0000, { -25.3571, 24.2000, 18.2215 }, { -0.0000, 5.2000, 72.6000 }, 58.0000, 0.0000 },
	{ "C04:manglar", 1, 4.0000, { -25.3571, 24.2000, 18.2215 }, { -0.0000, 5.2000, 72.6000 }, 58.0000, 0.0000 },
	{ "C04:manglar", 2, 0.0000, { 0.0000, 15.6500, 56.6000 }, { -0.0000, 7.4200, 72.6000 }, 50.0000, 0.0000 },
	{ "C04:manglar", 2, 2.0000, { -0.0000, 15.6500, 60.6000 }, { -0.0000, 7.4200, 72.6000 }, 50.0000, 0.0000 },
	{ "C04:manglar", 2, 4.0000, { -0.0000, 15.6500, 64.6000 }, { -0.0000, 7.4200, 72.6000 }, 50.0000, 0.0000 },
	{ "C04:manglar", 3, 0.0000, { -0.0000, 6.9645, 61.6000 }, { -0.0000, 6.9645, 72.6000 }, 45.0000, 0.0000 },
	{ "C04:manglar", 3, 10.0000, { -0.0000, 6.8200, 61.6000 }, { -0.0000, 6.8200, 72.6000 }, 45.0000, 0.0000 },
	{ "C04:manglar", 3, 20.0000, { -0.0000, 6.8200, 61.6000 }, { -0.0000, 6.8200, 72.6000 }, 45.0000, 0.0000 },
	{ "C04:manglar", 4, 0.0000, { -0.0000, 6.0945, 73.5000 }, { -0.0000, 6.0945, 61.5000 }, 45.0000, 0.0000 },
	{ "C04:manglar", 4, 3.5000, { -0.0000, 5.9500, 73.5000 }, { -0.0000, 5.9500, 61.5000 }, 45.0000, 0.0000 },
	{ "C04:manglar", 4, 7.0000, { -0.0000, 5.9500, 73.5000 }, { -0.0000, 5.9500, 61.5000 }, 45.0000, 0.0000 },
	{ "C04:otono", 1, 0.0000, { -26.3570, 25.6200, 17.1768 }, { -4.0750, 6.6200, 72.8860 }, 58.0000, 0.0000 },
	{ "C04:otono", 1, 2.0000, { -26.3570, 25.6200, 17.1768 }, { -4.0750, 6.6200, 72.8860 }, 58.0000, 0.0000 },
	{ "C04:otono", 1, 4.0000, { -26.3570, 25.6200, 17.1768 }, { -4.0750, 6.6200, 72.8860 }, 58.0000, 0.0000 },
	{ "C04:otono", 2, 0.0000, { -3.1818, 15.8200, 56.9109 }, { -4.0750, 7.9600, 72.8860 }, 50.0000, 0.0000 },
	{ "C04:otono", 2, 2.0000, { -3.4051, 15.8200, 60.9047 }, { -4.0750, 7.9600, 72.8860 }, 50.0000, 0.0000 },
	{ "C04:otono", 2, 4.0000, { -3.6284, 15.8200, 64.8985 }, { -4.0750, 7.9600, 72.8860 }, 50.0000, 0.0000 },
	{ "C04:otono", 3, 0.0000, { -3.4610, 7.6045, 61.9032 }, { -4.0750, 7.6045, 72.8860 }, 45.0000, 0.0000 },
	{ "C04:otono", 3, 10.0000, { -3.4610, 7.4600, 61.9032 }, { -4.0750, 7.4600, 72.8860 }, 45.0000, 0.0000 },
	{ "C04:otono", 3, 20.0000, { -3.4610, 7.4600, 61.9032 }, { -4.0750, 7.4600, 72.8860 }, 45.0000, 0.0000 },
	{ "C04:otono", 4, 0.0000, { -3.7400, 7.5145, 78.8960 }, { -3.7400, 7.5145, 66.8960 }, 45.0000, 0.0000 },
	{ "C04:otono", 4, 3.5000, { -3.7400, 7.3700, 78.8960 }, { -3.7400, 7.3700, 66.8960 }, 45.0000, 0.0000 },
	{ "C04:otono", 4, 7.0000, { -3.7400, 7.3700, 78.8960 }, { -3.7400, 7.3700, 66.8960 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 1, 0.0000, { -27.2303, 24.2000, 15.2818 }, { -8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:luciernagas", 1, 2.0000, { -27.2303, 24.2000, 15.2818 }, { -8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:luciernagas", 1, 4.0000, { -27.2303, 24.2000, 15.2818 }, { -8.0930, 5.2000, 72.1480 }, 58.0000, 0.0000 },
	{ "C04:luciernagas", 2, 0.0000, { -6.3094, 13.5300, 56.2477 }, { -8.0930, 5.9300, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:luciernagas", 2, 2.0000, { -6.7553, 13.5300, 60.2228 }, { -8.0930, 5.9300, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:luciernagas", 2, 4.0000, { -7.2012, 13.5300, 64.1979 }, { -8.0930, 5.9300, 72.1480 }, 50.0000, 0.0000 },
	{ "C04:luciernagas", 3, 0.0000, { -6.8668, 5.6445, 61.2166 }, { -8.0930, 5.6445, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 3, 10.0000, { -6.8668, 5.5000, 61.2166 }, { -8.0930, 5.5000, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 3, 20.0000, { -6.8668, 5.5000, 61.2166 }, { -8.0930, 5.5000, 72.1480 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 4, 0.0000, { -6.8550, 6.0945, 73.1170 }, { -6.8550, 6.0945, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 4, 3.5000, { -6.8550, 5.9500, 73.1170 }, { -6.8550, 5.9500, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:luciernagas", 4, 7.0000, { -6.8550, 5.9500, 73.1170 }, { -6.8550, 5.9500, 61.1170 }, 45.0000, 0.0000 },
	{ "C04:pantano", 1, 0.0000, { -28.1075, 25.6200, 14.1323 }, { -12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:pantano", 1, 2.0000, { -28.1075, 25.6200, 14.1323 }, { -12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:pantano", 1, 4.0000, { -28.1075, 25.6200, 14.1323 }, { -12.1740, 6.6200, 71.9780 }, 58.0000, 0.0000 },
	{ "C04:pantano", 2, 0.0000, { -9.5057, 13.6700, 56.2021 }, { -12.1740, 6.4500, 71.9780 }, 50.0000, 0.0000 },
	{ "C04:pantano", 2, 2.0000, { -10.1728, 13.6700, 60.1460 }, { -12.1740, 6.4500, 71.9780 }, 50.0000, 0.0000 },
	{ "C04:pantano", 2, 4.0000, { -10.8399, 13.6700, 64.0900 }, { -12.1740, 6.4500, 71.9780 }, 50.0000, 0.0000 },
	{ "C04:pantano", 3, 0.0000, { -10.3396, 6.2745, 61.1320 }, { -12.1740, 6.2745, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:pantano", 3, 10.0000, { -10.3396, 6.1300, 61.1320 }, { -12.1740, 6.1300, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:pantano", 3, 20.0000, { -10.3396, 6.1300, 61.1320 }, { -12.1740, 6.1300, 71.9780 }, 45.0000, 0.0000 },
	{ "C04:pantano", 4, 0.0000, { -11.1740, 7.5145, 78.0620 }, { -11.1740, 7.5145, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:pantano", 4, 3.5000, { -11.1740, 7.3700, 78.0620 }, { -11.1740, 7.3700, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:pantano", 4, 7.0000, { -11.1740, 7.3700, 78.0620 }, { -11.1740, 7.3700, 66.0620 }, 45.0000, 0.0000 },
	{ "C04:hongos", 1, 0.0000, { -28.7638, 24.2000, 12.1511 }, { -16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:hongos", 1, 2.0000, { -28.7638, 24.2000, 12.1511 }, { -16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:hongos", 1, 4.0000, { -28.7638, 24.2000, 12.1511 }, { -16.0840, 5.2000, 70.7960 }, 58.0000, 0.0000 },
	{ "C04:hongos", 2, 0.0000, { -12.5393, 15.3600, 55.1936 }, { -16.0840, 7.2100, 70.7960 }, 50.0000, 0.0000 },
	{ "C04:hongos", 2, 2.0000, { -13.4255, 15.3600, 59.0942 }, { -16.0840, 7.2100, 70.7960 }, 50.0000, 0.0000 },
	{ "C04:hongos", 2, 4.0000, { -14.3117, 15.3600, 62.9948 }, { -16.0840, 7.2100, 70.7960 }, 50.0000, 0.0000 },
	{ "C04:hongos", 3, 0.0000, { -13.6470, 6.7845, 60.0693 }, { -16.0840, 6.7845, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:hongos", 3, 10.0000, { -13.6470, 6.6400, 60.0693 }, { -16.0840, 6.6400, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:hongos", 3, 20.0000, { -13.6470, 6.6400, 60.0693 }, { -16.0840, 6.6400, 70.7960 }, 45.0000, 0.0000 },
	{ "C04:hongos", 4, 0.0000, { -13.6250, 6.0945, 71.9720 }, { -13.6250, 6.0945, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:hongos", 4, 3.5000, { -13.6250, 5.9500, 71.9720 }, { -13.6250, 5.9500, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:hongos", 4, 7.0000, { -13.6250, 5.9500, 71.9720 }, { -13.6250, 5.9500, 59.9720 }, 45.0000, 0.0000 },
	{ "C04:cristal", 1, 0.0000, { -29.9392, 24.2000, 8.8691 }, { -23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:cristal", 1, 2.0000, { -29.9392, 24.2000, 8.8691 }, { -23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:cristal", 1, 4.0000, { -29.9392, 24.2000, 8.8691 }, { -23.8760, 5.2000, 68.5620 }, 58.0000, 0.0000 },
	{ "C04:cristal", 2, 0.0000, { -18.6141, 3.0000, 53.4520 }, { -23.8760, 10.2000, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:cristal", 2, 2.0000, { -19.9296, 3.0000, 57.2295 }, { -23.8760, 10.2000, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:cristal", 2, 4.0000, { -21.2450, 3.0000, 61.0070 }, { -23.8760, 10.2000, 68.5620 }, 50.0000, 3.0000 },
	{ "C04:cristal", 3, 0.0000, { -20.2584, 8.6945, 58.1739 }, { -23.8760, 8.6945, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:cristal", 3, 10.0000, { -20.2584, 8.5500, 58.1739 }, { -23.8760, 8.5500, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:cristal", 3, 20.0000, { -20.2584, 8.5500, 58.1739 }, { -23.8760, 8.5500, 68.5620 }, 45.0000, 0.0000 },
	{ "C04:cristal", 4, 0.0000, { -20.2250, 6.0945, 70.0790 }, { -20.2250, 6.0945, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:cristal", 4, 3.5000, { -20.2250, 5.9500, 70.0790 }, { -20.2250, 5.9500, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:cristal", 4, 7.0000, { -20.2250, 5.9500, 70.0790 }, { -20.2250, 5.9500, 58.0790 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 1, 0.0000, { -30.5399, 25.6200, 7.5538 }, { -27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:ruinas", 1, 2.0000, { -30.5399, 25.6200, 7.5538 }, { -27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:ruinas", 1, 4.0000, { -30.5399, 25.6200, 7.5538 }, { -27.8180, 6.6200, 67.4920 }, 58.0000, 0.0000 },
	{ "C04:ruinas", 2, 0.0000, { -21.7209, 17.8200, 52.6992 }, { -27.8180, 9.3600, 67.4920 }, 50.0000, 0.0000 },
	{ "C04:ruinas", 2, 2.0000, { -23.2452, 17.8200, 56.3974 }, { -27.8180, 9.3600, 67.4920 }, 50.0000, 0.0000 },
	{ "C04:ruinas", 2, 4.0000, { -24.7695, 17.8200, 60.0956 }, { -27.8180, 9.3600, 67.4920 }, 50.0000, 0.0000 },
	{ "C04:ruinas", 3, 0.0000, { -23.6263, 8.8545, 57.3220 }, { -27.8180, 8.8545, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 3, 10.0000, { -23.6263, 8.7100, 57.3220 }, { -27.8180, 8.7100, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 3, 20.0000, { -23.6263, 8.7100, 57.3220 }, { -27.8180, 8.7100, 67.4920 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 4, 0.0000, { -25.5320, 7.5145, 73.9450 }, { -25.5320, 7.5145, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 4, 3.5000, { -25.5320, 7.3700, 73.9450 }, { -25.5320, 7.3700, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:ruinas", 4, 7.0000, { -25.5320, 7.3700, 73.9450 }, { -25.5320, 7.3700, 61.9450 }, 45.0000, 0.0000 },
	{ "C04:volcan", 1, 0.0000, { -30.7410, 24.2000, 5.4763 }, { -31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:volcan", 1, 2.0000, { -30.7410, 24.2000, 5.4763 }, { -31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:volcan", 1, 4.0000, { -30.7410, 24.2000, 5.4763 }, { -31.3690, 5.2000, 65.4730 }, 58.0000, 0.0000 },
	{ "C04:volcan", 2, 0.0000, { -24.4557, 3.0000, 51.0436 }, { -31.3690, 10.9300, 65.4730 }, 50.0000, 3.0000 },
	{ "C04:volcan", 2, 2.0000, { -26.1840, 3.0000, 54.6510 }, { -31.3690, 10.9300, 65.4730 }, 50.0000, 3.0000 },
	{ "C04:volcan", 2, 4.0000, { -27.9124, 3.0000, 58.2583 }, { -31.3690, 10.9300, 65.4730 }, 50.0000, 3.0000 },
	{ "C04:volcan", 3, 0.0000, { -26.6161, 9.2845, 55.5528 }, { -31.3690, 9.2845, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:volcan", 3, 10.0000, { -26.6161, 9.1400, 55.5528 }, { -31.3690, 9.1400, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:volcan", 3, 20.0000, { -26.6161, 9.1400, 55.5528 }, { -31.3690, 9.1400, 65.4730 }, 45.0000, 0.0000 },
	{ "C04:volcan", 4, 0.0000, { -26.5730, 6.0945, 67.4630 }, { -26.5730, 6.0945, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:volcan", 4, 3.5000, { -26.5730, 5.9500, 67.4630 }, { -26.5730, 5.9500, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:volcan", 4, 7.0000, { -26.5730, 5.9500, 67.4630 }, { -26.5730, 5.9500, 55.4630 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 1, 0.0000, { -31.1914, 25.6200, 4.1019 }, { -35.1680, 6.6200, 63.9700 }, 58.0000, 0.0000 },
	{ "C04:tormenta", 1, 2.0000, { -31.1914, 25.6200, 4.1019 }, { -35.1680, 6.6200, 63.9700 }, 58.0000, 0.0000 },
	{ "C04:tormenta", 1, 4.0000, { -31.1914, 25.6200, 4.1019 }, { -35.1680, 6.6200, 63.9700 }, 58.0000, 0.0000 },
	{ "C04:tormenta", 2, 0.0000, { -27.4599, 17.3800, 49.9491 }, { -35.1680, 9.0500, 63.9700 }, 50.0000, 0.0000 },
	{ "C04:tormenta", 2, 2.0000, { -29.3869, 17.3800, 53.4543 }, { -35.1680, 9.0500, 63.9700 }, 50.0000, 0.0000 },
	{ "C04:tormenta", 2, 4.0000, { -31.3140, 17.3800, 56.9596 }, { -35.1680, 9.0500, 63.9700 }, 50.0000, 0.0000 },
	{ "C04:tormenta", 3, 0.0000, { -29.8687, 8.5745, 54.3306 }, { -35.1680, 8.5745, 63.9700 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 3, 10.0000, { -29.8687, 8.4300, 54.3306 }, { -35.1680, 8.4300, 63.9700 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 3, 20.0000, { -29.8687, 8.4300, 54.3306 }, { -35.1680, 8.4300, 63.9700 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 4, 0.0000, { -32.2770, 7.5145, 70.7130 }, { -32.2770, 7.5145, 58.7130 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 4, 3.5000, { -32.2770, 7.3700, 70.7130 }, { -32.2770, 7.3700, 58.7130 }, 45.0000, 0.0000 },
	{ "C04:tormenta", 4, 7.0000, { -32.2770, 7.3700, 70.7130 }, { -32.2770, 7.3700, 58.7130 }, 45.0000, 0.0000 },
	{ "C04:invierno", 1, 0.0000, { -31.1598, 24.2000, 2.0152 }, { -38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:invierno", 1, 2.0000, { -31.1598, 24.2000, 2.0152 }, { -38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:invierno", 1, 4.0000, { -31.1598, 24.2000, 2.0152 }, { -38.4720, 5.2000, 61.5680 }, 58.0000, 0.0000 },
	{ "C04:invierno", 2, 0.0000, { -29.9933, 16.5600, 47.9992 }, { -38.4720, 8.0500, 61.5680 }, 50.0000, 0.0000 },
	{ "C04:invierno", 2, 2.0000, { -32.1130, 16.5600, 51.3914 }, { -38.4720, 8.0500, 61.5680 }, 50.0000, 0.0000 },
	{ "C04:invierno", 2, 4.0000, { -34.2326, 16.5600, 54.7836 }, { -38.4720, 8.0500, 61.5680 }, 50.0000, 0.0000 },
	{ "C04:invierno", 3, 0.0000, { -32.6429, 7.5245, 52.2395 }, { -38.4720, 7.5245, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:invierno", 3, 10.0000, { -32.6429, 7.3800, 52.2395 }, { -38.4720, 7.3800, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:invierno", 3, 20.0000, { -32.6429, 7.3800, 52.2395 }, { -38.4720, 7.3800, 61.5680 }, 45.0000, 0.0000 },
	{ "C04:invierno", 4, 0.0000, { -32.5900, 6.0945, 64.1550 }, { -32.5900, 6.0945, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:invierno", 4, 3.5000, { -32.5900, 5.9500, 64.1550 }, { -32.5900, 5.9500, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:invierno", 4, 7.0000, { -32.5900, 5.9500, 64.1550 }, { -32.5900, 5.9500, 52.1550 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 1, 0.0000, { -31.4548, 25.6200, 0.6003 }, { -42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:glaciar", 1, 2.0000, { -31.4548, 25.6200, 0.6003 }, { -42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:glaciar", 1, 4.0000, { -31.4548, 25.6200, 0.6003 }, { -42.0800, 6.6200, 59.6520 }, 58.0000, 0.0000 },
	{ "C04:glaciar", 2, 0.0000, { -32.8571, 4.4200, 46.5777 }, { -42.0800, 10.9400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:glaciar", 2, 2.0000, { -35.1628, 4.4200, 49.8463 }, { -42.0800, 10.9400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:glaciar", 2, 4.0000, { -37.4685, 4.4200, 53.1148 }, { -42.0800, 10.9400, 59.6520 }, 50.0000, 3.0000 },
	{ "C04:glaciar", 3, 0.0000, { -35.7392, 9.5845, 50.6634 }, { -42.0800, 9.5845, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 3, 10.0000, { -35.7392, 9.4400, 50.6634 }, { -42.0800, 9.4400, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 3, 20.0000, { -35.7392, 9.4400, 50.6634 }, { -42.0800, 9.4400, 59.6520 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 4, 0.0000, { -38.6210, 7.5145, 66.7490 }, { -38.6210, 7.5145, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 4, 3.5000, { -38.6210, 7.3700, 66.7490 }, { -38.6210, 7.3700, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:glaciar", 4, 7.0000, { -38.6210, 7.3700, 66.7490 }, { -38.6210, 7.3700, 54.7490 }, 45.0000, 0.0000 },
	{ "C04:aurora", 1, 0.0000, { -31.1903, 24.2000, -1.4706 }, { -45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:aurora", 1, 2.0000, { -31.1903, 24.2000, -1.4706 }, { -45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:aurora", 1, 4.0000, { -31.1903, 24.2000, -1.4706 }, { -45.0950, 5.2000, 56.8960 }, 58.0000, 0.0000 },
	{ "C04:aurora", 2, 0.0000, { -35.1567, 3.0000, 44.3569 }, { -45.0950, 10.1400, 56.8960 }, 50.0000, 3.0000 },
	{ "C04:aurora", 2, 2.0000, { -37.6412, 3.0000, 47.4917 }, { -45.0950, 10.1400, 56.8960 }, 50.0000, 3.0000 },
	{ "C04:aurora", 2, 4.0000, { -40.1258, 3.0000, 50.6264 }, { -45.0950, 10.1400, 56.8960 }, 50.0000, 3.0000 },
	{ "C04:aurora", 3, 0.0000, { -38.2624, 8.6545, 48.2754 }, { -45.0950, 8.6545, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:aurora", 3, 10.0000, { -38.2624, 8.5100, 48.2754 }, { -45.0950, 8.5100, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:aurora", 3, 20.0000, { -38.2624, 8.5100, 48.2754 }, { -45.0950, 8.5100, 56.8960 }, 45.0000, 0.0000 },
	{ "C04:aurora", 4, 0.0000, { -38.2010, 6.0945, 60.1970 }, { -38.2010, 6.0945, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:aurora", 4, 3.5000, { -38.2010, 5.9500, 60.1970 }, { -38.2010, 5.9500, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:aurora", 4, 7.0000, { -38.2010, 5.9500, 60.1970 }, { -38.2010, 5.9500, 48.1970 }, 45.0000, 0.0000 },
	{ "C04:montana", 1, 0.0000, { -30.8321, 24.2000, -4.9380 }, { -51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:montana", 1, 2.0000, { -30.8321, 24.2000, -4.9380 }, { -51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:montana", 1, 4.0000, { -30.8321, 24.2000, -4.9380 }, { -51.1560, 5.2000, 51.5150 }, 58.0000, 0.0000 },
	{ "C04:montana", 2, 0.0000, { -39.8819, 3.0000, 40.1618 }, { -51.1560, 9.6900, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:montana", 2, 2.0000, { -42.7004, 3.0000, 43.0001 }, { -51.1560, 9.6900, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:montana", 2, 4.0000, { -45.5190, 3.0000, 45.8384 }, { -51.1560, 9.6900, 51.5150 }, 50.0000, 3.0000 },
	{ "C04:montana", 3, 0.0000, { -43.4051, 8.2945, 43.7097 }, { -51.1560, 8.2945, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:montana", 3, 10.0000, { -43.4051, 8.1500, 43.7097 }, { -51.1560, 8.1500, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:montana", 3, 20.0000, { -43.4051, 8.1500, 43.7097 }, { -51.1560, 8.1500, 51.5150 }, 45.0000, 0.0000 },
	{ "C04:montana", 4, 0.0000, { -43.3350, 6.0945, 55.6390 }, { -43.3350, 6.0945, 43.6390 }, 45.0000, 0.0000 },
	{ "C04:montana", 4, 3.5000, { -43.3350, 5.9500, 55.6390 }, { -43.3350, 5.9500, 43.6390 }, 45.0000, 0.0000 },
	{ "C04:montana", 4, 7.0000, { -43.3350, 5.9500, 55.6390 }, { -43.3350, 5.9500, 43.6390 }, 45.0000, 0.0000 },
}

-- ===== cuerpo de pruebas =====
local fallos, total = 0, 0
local function ok(c: any, msg: string)
	total += 1
	if not c then fallos += 1; print("FALLA: " .. msg) end
end
local function cerca(a: number, b: number, tol: number?) return math.abs(a - b) <= (tol or 2e-3) end
local function cerca3(a: any, b: any, tol: number?) return cerca(a[1], b[1], tol) and cerca(a[2], b[2], tol) and cerca(a[3], b[3], tol) end

local Datos, Mundo, R, EC = MODS.EscenasData, MODS.EscenasMundo, MODS.EscenaRunner, MODS.EscenaCamara
local Idx = require("./test_refs/EscenasClips")
local ZE, ZT, ZC = require("./test_refs/ZonaEscenarioData"), require("./test_refs/ZonaTecladoData"), require("./test_refs/CalderonData")
local ZM, ZMU, ZF, ZEC = require("./test_refs/ZonaMiradorData"), require("./test_refs/ZonaMuelleData"), require("./test_refs/ZonaFosoData"), require("./test_refs/ZonaCamaraEcoData")
local L1, L2 = require("./test_refs/Lobby1Logica"), require("./test_refs/Lobby2Logica")
local Story = require("./test_refs/StoryData")
local zonas = { escenario = ZE, teclado = ZT, calderon = ZC, mirador = ZM, muelle = ZMU, foso = ZF, eco = ZEC }
local resolver = Mundo.nuevo(zonas, Datos)

-- ---------------------------------------------------------------- 1. datos
local IDS = { "C00", "C01", "C02", "C03", "C05", "C06", "C07", "C08", "C09", "C10", "C11", "C12", "C13", "C14", "C15", "C16", "C17", "C18", "C19", "C20", "FB" }
local SUBSUELO = { C14 = true, C15 = true, C16 = true, FB = true }   -- planos dentro del Foso/Eco (y < 0 es correcto)
local nPlanos = 0
for _, id in IDS do
	local e = Datos.ESCENAS[id]
	ok(e ~= nil, id .. " existe")
	nPlanos += #e.planos
	ok(e.dur == Idx.ESCENAS[id].dur, id .. ": dur = índice de clips (" .. tostring(e.dur) .. ")")
	ok(e.golpes == math.ceil(e.dur * e.bpm / 60 - 1e-9), id .. ": golpes = ceil(dur / spb)")
end
ok(nPlanos == 138, "138 planos en C00–C20 + FB sin C04 (48 de C00–C09 + 90 de C10–FB; hay " .. nPlanos .. ")")
ok(Datos.PLANTILLA_C04 ~= nil and #Datos.PLANTILLA_C04.planos == 4, "plantilla C04 de 4 planos")
local nClaves = 0
for k, d in Datos.DESPERTAR do nClaves += 1; ok(Idx.GOLEMS[k] ~= nil and Idx.GOLEMS[k].cap == d.cap, "C04: golem " .. k .. " = EscenasClips.GOLEMS") end
ok(nClaves == 25 and #Datos.ORDEN_C04 == 25, "25 variantes de despertar")
ok(Idx.ESCENAS["C04"] ~= nil and Idx.DESPERTAR ~= nil, "C04 y DESPERTAR existen en el índice de clips")
ok(Idx.ESCENAS.C04.dur == 14 and Datos.PLANTILLA_C04.dur == 14, "C04 dura 14 s como el índice")
-- las escenas se pueden pedir también con su cuando de StoryData
for _, id in IDS do
	local ok_ = false
	for _, es in Story.ESCENAS do if es.id == id then ok_ = true end end
	ok(ok_, id .. " existe en StoryData.ESCENAS")
end

-- ---------------------------------------------------------------- 2. reglas de 12.4 y ataduras al índice (138 + 25 variantes)
local conAta, sinAta = 0, 0
for _, id in IDS do
	local c = R.compilar(R.escena(id))
	local pr = R.revisar(c, Idx.ESCENAS, resolver)
	for _, m in pr do print("  " .. m) end
	ok(#pr == 0, id .. ": reglas 12.4 y ataduras (" .. #pr .. " problemas)")
	for _, p in c.planos do if p.ata then conAta += 1 else sinAta += 1 end end
end
for _, k in Datos.ORDEN_C04 do
	local c = R.compilar(R.escena("C04:" .. k))
	local pr = R.revisar(c, Idx.ESCENAS, resolver)
	ok(#pr == 0, "C04:" .. k .. ": reglas y ataduras (" .. #pr .. ")")
	ok(#c.planos == 4 and c.planos[1].t == 0 and c.planos[2].t == 4 and c.planos[3].t == 8 and c.planos[4].t == 28, "C04:" .. k .. ": cortes 0/4/8/28 golpes")
end
ok(conAta >= 120, "casi todos los planos atados al índice (" .. conAta .. " atados, " .. sinAta .. " libres)")
-- los cortes de escena coinciden con los eventos `camara` del índice: cada evento camara tiene un plano atado
for _, id in IDS do
	local c = R.compilar(R.escena(id))
	for _, x in Idx.ESCENAS[id].pistas do
		if x.tipo == "evento" and x.ev == "camara" then
			local hay = false
			for _, p in c.planos do if p.ata and p.ata.ev == "camara" and p.ata.valor == x.valor then hay = true end end
			ok(hay, id .. ": evento de cámara «" .. tostring(x.valor) .. "» del índice tiene su plano")
		end
	end
end

-- ---------------------------------------------------------------- 3. anclas en el marco de mundo
ok(cerca3(Mundo.COMPOSICION.teclado.pos, L1.COMPOSICION.teclado.centroArco) and Mundo.COMPOSICION.teclado.yaw == L1.COMPOSICION.teclado.yaw, "composición del teclado = Lobby1Logica")
ok(cerca3(Mundo.COMPOSICION.calderon.pos, L1.COMPOSICION.calderon.pos) and Mundo.COMPOSICION.calderon.yaw == L1.COMPOSICION.calderon.yaw, "composición del Calderón = Lobby1Logica")
for _, k in { "muelle", "mirador", "foso" } do
	ok(cerca3(Mundo.COMPOSICION[k].pos, L2.COMPOSICION[k].pos) and Mundo.COMPOSICION[k].yaw == L2.COMPOSICION[k].yaw, "composición de " .. k .. " = Lobby2Logica")
end
ok(cerca3(Mundo.COMPOSICION.eco.pos, { L2.COMPOSICION.foso.pos[1] + L2.COMPOSICION.camaraEco.enFoso[1], L2.COMPOSICION.foso.pos[2] + L2.COMPOSICION.camaraEco.enFoso[2], L2.COMPOSICION.foso.pos[3] + L2.COMPOSICION.camaraEco.enFoso[3] }), "composición de la Cámara del Eco = foso + enFoso")
local nA = 0
for nombre, e in ANCLAS_EXP do
	nA += 1
	local a = resolver(nombre)
	ok(cerca3(a.pos, e.pos), "ancla " .. nombre .. " (pos) = Python")
	ok((a.mira == nil) == (e.mira == nil) and (a.mira == nil or cerca3(a.mira, e.mira)), "ancla " .. nombre .. " (mira) = Python")
	ok(a.fov == e.fov, "ancla " .. nombre .. " (fov) = Python")
end
ok(nA >= 60, "anclas usadas por las escenas: " .. nA)
-- la trampilla del Foso coincide con la del Escenario (ya probado en Lobby 2); aquí: el Teclado concéntrico con el Escenario
ok(cerca3(resolver("teclado:Centro_Arco").pos, { 0, 0, 0 }), "Centro_Arco del Teclado cae en el origen (frente del Escenario)")
ok(cerca(resolver("teclado:Golem_compas").pos[1], 51.156) and cerca(resolver("teclado:Golem_compas").pos[3], 51.515), "Golem_compas en mundo")
local okE = pcall(resolver, "Esc_NoExiste"); ok(not okE, "ancla desconocida falla con error")
-- marco: si el lobby se construye en otro marco, las anclas se desplazan
local r2 = Mundo.nuevo(zonas, Datos, { marco = { pos = { 100, 0, 0 }, yaw = 0 } })
ok(cerca3(r2("Esc_Fuente").pos, { 78, 0, 28 }), "marco desplaza las anclas")
-- desdeLobby con Attachments simulados
local function att(x, y, z, lx, lz, fov) return { WorldPosition = { X = x, Y = y, Z = z }, WorldCFrame = { LookVector = { X = lx, Y = 0, Z = lz } }, GetAttribute = function(_, k) return if k == "FOV" then fov else nil end } end
local rL = Mundo.desdeLobby(function(n, z) return if n == "Camara_PG_Escenario" then att(0, 17, 56, 0, -1, 58) else nil end, Datos)
ok(rL("escenario:Camara_PG_Escenario").fov == 58 and rL("escenario:Camara_PG_Escenario").mira[3] == -44, "desdeLobby lee Attachment")
ok(rL("Esc_Fuente").pos[1] == -22, "desdeLobby usa PUNTOS para Esc_*")

-- ---------------------------------------------------------------- 4. solver = Python (todas las escenas y las 25 variantes)
local compiladas: { [string]: any } = {}
local function comp(id: string) if not compiladas[id] then compiladas[id] = R.compilar(R.escena(id)) end return compiladas[id] end
local nM = 0
for _, m in SOLVE_EXP do
	local id, i, b, pos, look, fov, roll = m[1], m[2], m[3], m[4], m[5], m[6], m[7]
	local c = comp(id)
	local s = R.solve(c.planos[i], b, resolver, c.spb)
	nM += 1
	ok(cerca3(s.pos, pos, 2e-3) and cerca3(s.look, look, 2e-3) and cerca(s.fov, fov, 2e-3) and cerca(s.roll, roll, 2e-3), string.format("solver %s plano %d b=%.2f = Python", id, i, b))
	ok(s.pos[2] > (if SUBSUELO[id] then -30 else 0.1), string.format("%s plano %d b=%.2f: la cámara no queda bajo el suelo (y=%.2f)", id, i, b, s.pos[2]))
end
ok(nM == #SOLVE_EXP and nM > 700, "muestras cruzadas con Python: " .. nM)

-- ---------------------------------------------------------------- 5. propiedades del solver
-- cortes en el golpe: en t = plano.t * spb arranca el plano siguiente y `corte` se marca una sola vez por plano
for _, id in IDS do
	local c = comp(id)
	local prev: number? = nil
	local cortes = 0
	local t = 0.0
	while t <= c.dur + 1e-9 do
		local e = R.camara(c, t, resolver, nil, prev)
		if e.corte then cortes += 1 end
		prev = e.plano
		t += 1 / 60
	end
	ok(cortes == #c.planos - 1, id .. ": " .. cortes .. " cortes a 60 fps (" .. (#c.planos - 1) .. " esperados)")
	for i, p in c.planos do ok(R.camara(c, p.tS + 1e-6, resolver).plano == i, id .. ": en el golpe " .. p.t .. " empieza el plano " .. i) end
end
-- DOLLY de C01: la distancia baja de 13 a 5.5 con ease inout; el roll de C06 plano 4 está dentro de ±3
do
	local c = comp("C01"); local p = c.planos[5]
	local function dist(b) local s = R.solve(p, b, resolver, c.spb); local S = resolver(p.sujeto).pos; return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2) end
	ok(cerca(dist(0), 13, 1e-3) and cerca(dist(p.dur), 5.5, 1e-3) and cerca(dist(p.dur / 2), 9.25, 1e-3), "C01 dolly 13 -> 5.5 (ease inout, mitad = media)")
	ok(dist(p.dur * 0.25) > dist(p.dur * 0.75), "dolly monótono")
	local c6 = comp("C06")
	ok(math.abs(R.solve(c6.planos[4], 3, resolver, c6.spb).roll) <= 3, "roll de C06 ≤ 3°")
end
-- ORBITA de C05: el ángulo respecto al sujeto gira `grados`
do
	local c = comp("C05"); local p = c.planos[2]
	local S = resolver(p.sujeto).pos
	local function ang(b) local s = R.solve(p, b, resolver, c.spb); return math.deg(math.atan2(s.pos[1] - S[1], s.pos[3] - S[3])) end
	local d = ang(p.dur) - ang(0)
	ok(cerca(math.abs(d), 70, 1e-2) or cerca(math.abs(d), 290, 1e-2), "C05 órbita de 70° (" .. d .. ")")
end
-- PAN de C08: la cámara no se mueve y la mirada recorre el cable
do
	local c = comp("C08"); local p = c.planos[2]
	local a, b = R.solve(p, 0, resolver, c.spb), R.solve(p, p.dur, resolver, c.spb)
	ok(cerca3(a.pos, b.pos, 1e-6) and not cerca3(a.look, b.look, 1), "C08 PAN: cámara fija, mirada se mueve")
	ok(cerca3(b.look, { resolver("Esc_Cable_U45").pos[1], resolver("Esc_Cable_U45").pos[2] + p.dy, resolver("Esc_Cable_U45").pos[3] }, 1e-3), "C08 PAN termina en Esc_Cable_U45")
end
-- RESPIRO de C08: avanza 1 stud por golpe
do
	local c = comp("C08"); local p = c.planos[6]
	local function dist(b) local s = R.solve(p, b, resolver, c.spb); local S = resolver(p.sujeto).pos; return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2) end
	ok(cerca(dist(0) - dist(8), 8, 1e-3), "RESPIRO avanza 1 stud por golpe")
end
-- shake de C04: solo 0.3 s, fuera de la ventana no se mueve, determinista
do
	local c = comp("C04:compas"); local p = c.planos[3]
	local a0 = R.solve(p, 0.0, resolver, c.spb); local a1 = R.solve(p, 0.5, resolver, c.spb); local a2 = R.solve(p, 3.0, resolver, c.spb); local a3 = R.solve(p, 3.0, resolver, c.spb)
	local q0 = table.clone(p); q0.shake = nil
	ok(not cerca3(a0.pos, R.solve(q0, 0.0, resolver, c.spb).pos, 1e-6), "el temblor mueve la cámara al golpe 0")
	ok(a2.pos[1] == a3.pos[1], "el temblor es determinista")
	local q = table.clone(p); q.shake = nil
	local sin = R.solve(q, 3.0, resolver, c.spb)
	ok(cerca3(a2.pos, sin.pos, 1e-9), "fuera de la ventana de 0.3 s no hay temblor")
	ok(p.shake.dur <= 0.3 and p.shake.amp <= 0.2, "shake suave de ≤ 0.3 s")
	-- shake solo en C04 (golpes de despertar/concertino)
	for _, id in IDS do for _, pp in comp(id).planos do ok(pp.shake == nil, id .. ": sin shake (solo despertares y concertinos)") end end
end
-- colisión: si el raycast choca a 6 studs, la cámara retrocede a 5.5; sin impacto no se mueve
do
	local pos, obj = { 0, 5, 40 }, { 0, 5, 0 }
	local r = R.ajustarColision(obj, pos, function(o, d, largo) return 6 end, 0.5)
	ok(cerca(r[3], 5.5, 1e-6) and cerca(r[2], 5, 1e-6), "colisión: retrocede hasta el impacto - margen")
	ok(R.ajustarColision(obj, pos, function() return nil end, 0.5)[3] == 40, "sin impacto no se mueve")
	ok(R.ajustarColision(obj, pos, nil, 0.5)[3] == 40, "sin raycast no se mueve")
	ok(R.ajustarColision(obj, pos, function() return 0.1 end, 0.5)[3] >= 0.5, "nunca pasa del objetivo")
end
-- letterbox 2.35:1: entra en 0.5 s y sale en 0.5 s
ok(R.letterbox(0, 30) == 0 and R.letterbox(0.5, 30) == 1 and R.letterbox(15, 30) == 1 and R.letterbox(30, 30) == 0 and cerca(R.letterbox(0.25, 30), 0.5, 1e-9) and cerca(R.letterbox(29.75, 30), 0.5, 1e-9), "letterbox entra/sale en 0.5 s")

-- ---------------------------------------------------------------- 6. reproductor
do
	local planos, cortes, estados, fin = {}, 0, 0, 0
	local ctrl = R.jugar("C03", { resolver = resolver, alPlano = function(i, p, c) table.insert(planos, i) end, alCamara = function(e) estados += 1; if e.corte then cortes += 1 end end, alTerminar = function() fin += 1 end })
	local pasos = 0
	while ctrl.activo() and pasos < 5000 do ctrl.paso(1 / 60); pasos += 1 end
	ok(fin == 1 and #planos == 6 and planos[1] == 1 and planos[6] == 6, "C03: 6 planos en orden, un solo alTerminar")
	ok(cortes == 5, "C03: 5 cortes")
	ok(pasos >= 1499 and pasos <= 1502, "C03 dura 25 s a 60 fps (" .. pasos .. " pasos)")
	ok(cerca(ctrl.tiempo(), 25, 1e-6), "tiempo final = dur")
	local t0 = ctrl.paso(1 / 60)
	ok(fin == 1, "tras terminar, paso no hace nada")
end
do -- velocidad x2 y determinismo
	local function correr(vel)
		local seq = {}
		local ctrl = R.jugar("C02", { resolver = resolver, velocidad = vel, alCamara = function(e) table.insert(seq, e.pos[1] + e.pos[2] * 3 + e.pos[3] * 7 + e.fov) end })
		local n = 0
		while ctrl.activo() do ctrl.paso(1 / 30); n += 1 end
		return n, seq
	end
	local n1, s1 = correr(1); local n2, s2 = correr(2); local n3, s3 = correr(1)
	ok(n1 >= 598 and n1 <= 602 and n2 >= 298 and n2 <= 302, "velocidad 2 = mitad de pasos (" .. n1 .. "/" .. n2 .. ")")
	local igual = #s1 == #s3
	for i = 1, #s1 do if s1[i] ~= s3[i] then igual = false end end
	ok(igual, "dos reproducciones idénticas (nada aleatorio)")
end
do -- resincronización con el índice de clips
	local ctrl = R.jugar("C03", { resolver = resolver })
	ctrl.alEvento("camara", "dolly_fila")
	ok(cerca(ctrl.tiempo(), 12.0, 1e-9) and ctrl.estado().plano == 4, "alEvento(camara, dolly_fila) salta a 12.0 s y al plano 4")
	ctrl.paso(0.2)
	ctrl.alEvento("camara", "dolly_fila")
	ok(cerca(ctrl.tiempo(), 12.2, 1e-9), "dentro de un golpe no se reajusta")
	ctrl.alAccion("concha", "contar_con_la_mano")
	ok(cerca(ctrl.tiempo(), 20.0, 1e-9) and ctrl.estado().plano == 6, "alAccion(concha, contar_con_la_mano) salta al plano 6")
	ctrl.alEvento("camara", "no_existe")
	ok(cerca(ctrl.tiempo(), 20.0, 1e-9), "evento desconocido se ignora")
	ctrl.saltar()
	ok(not ctrl.activo(), "saltar termina la escena")
	local c2 = R.jugar("C00", { resolver = resolver }); c2.cancelar(); c2.paso(1); ok(c2.tiempo() == 0, "cancelar detiene sin llamar a alTerminar")
end
do -- las 25 variantes de despertar se reproducen
	local n = 0
	for _, k in Datos.ORDEN_C04 do
		local fin = 0
		local ctrl = R.jugar("C04:" .. k, { resolver = resolver, alTerminar = function() fin += 1 end })
		while ctrl.activo() do ctrl.paso(1 / 20) end
		n += fin
	end
	ok(n == 25, "25 variantes de C04 terminan")
end

-- ---------------------------------------------------------------- 7. binding de Roblox (EscenaCamara) con mocks
do
	CAM.CameraType = "Custom"; CAM.FieldOfView = 70; CAM.CFrame = "cf0"
	local fin = 0
	local ctrl = EC.reproducir("C02", { resolver = resolver, alTerminar = function() fin += 1 end, saltarSeg = 0 })
	ok(CAM.CameraType == "Scriptable", "cámara en Scriptable")
	RENDER:Fire(1.0)
	ok(CAM.FieldOfView == resolver("escenario:Camara_PG_Escenario").fov and CAM.CFrame.pos.X ~= nil, "aplica FOV y CFrame del plano 1 (ancla de cámara)")
	for _ = 1, 10 do RENDER:Fire(1.0) end
	ok(fin == 0, "aún no termina")
	local barras = 0
	for _, h in (ctrl and {} or {}) do barras += 1 end
	INBEGAN:Fire({ UserInputType = "Keyboard", KeyCode = "Space" }, false)
	RENDER:Fire(0.016)
	ok(fin == 1, "mantener para saltar (saltarSeg = 0) termina la escena")
	ok(CAM.CameraType == "Custom" and CAM.FieldOfView == 70 and CAM.CFrame == "cf0", "al terminar restaura la cámara del juego")
	RENDER:Fire(1.0)
	ok(fin == 1, "tras terminar no reacciona")
end
do -- raycast simulado: si hay pared a 3 studs del objetivo, la cámara se acerca
	CAM.CameraType = "Custom"
	RAYO = function(o, d) return { Position = { X = o.X, Y = o.Y, Z = o.Z, Magnitude = 0 } } end
	local ctrl = EC.reproducir("C01", { resolver = resolver, saltar = false })
	RENDER:Fire(0.016)
	RAYO = nil
	local dx, dy, dz = CAM.CFrame.pos.X - CAM.CFrame.look.X, CAM.CFrame.pos.Y - CAM.CFrame.look.Y, CAM.CFrame.pos.Z - CAM.CFrame.look.Z
	ok(math.sqrt(dx * dx + dy * dy + dz * dz) <= 0.6, "con una pared pegada al objetivo la cámara se queda a ≤ 0.6 studs")
	ctrl.saltar()
	ok(CAM.CameraType == "Custom", "saltar restaura")
end
do -- conClips: cámara y clips arrancan juntos; los eventos del índice resincronizan
	CAM.CameraType = "Custom"
	local eventos, fin = {}, 0
	local sincronizado
	local fake = function(id, actores, op)
		sincronizado = op
		return { cancelar = function() eventos.cancelado = true end, saltar = function() end }
	end
	local h = EC.conClips("C03", { a = 1 }, fake, { resolver = resolver, saltar = false, onEvento = function(ev, v) table.insert(eventos, ev .. ":" .. tostring(v)) end, alTerminar = function() fin += 1 end })
	ok(sincronizado ~= nil and sincronizado.velocidad == 1, "conClips lanza la escena de clips")
	sincronizado.onEvento("camara", "dolly_fila", {})
	ok(cerca(h.camara.tiempo(), 12.0, 1e-9) and eventos[1] == "camara:dolly_fila", "onEvento resincroniza y reenvía al usuario")
	h.saltar()
	ok(fin == 1 and eventos.cancelado == true and CAM.CameraType == "Custom", "saltar cancela los clips, restaura la cámara y avisa una vez")
end

-- ---------------------------------------------------------------- 7. Fase 9: C10–C20 + FB
do
	local EXP = { C10 = { 150, 50, 6 }, C11 = { 90, 45, 5 }, C12 = { 90, 38, 6 }, C13 = { 100, 67, 8 }, C14 = { 120, 60, 9 }, C15 = { 100, 84, 8 }, C16 = { 100, 59, 9 }, C17 = { 120, 80, 5 }, C18 = { 80, 60, 8 }, C19 = { 72, 72, 11 }, C20 = { 110, 110, 8 }, FB = { 72, 48, 7 } }
	local nTot = 0
	for id, v in EXP do
		local c = comp(id)
		ok(c.bpm == v[1] and c.golpes == v[2] and #c.planos == v[3], string.format("%s: bpm %d, %d golpes, %d planos", id, v[1], v[2], v[3]))
		ok(c.planos[1].t == 0, id .. ": el primer plano arranca en el golpe 0")
		ok(c.planos[#c.planos].t + c.planos[#c.planos].dur == c.golpes, id .. ": los planos cubren todos los golpes")
		nTot += #c.planos
		for i, p in c.planos do
			ok(p.dur >= 4, string.format("%s plano %d: >= 4 golpes", id, i))
			ok(p.fov == nil or (p.fov >= 35 and p.fov <= 65), string.format("%s plano %d: fov 35–65", id, i))
		end
	end
	ok(nTot == 90, "90 planos nuevos en C10–FB (hay " .. nTot .. ")")
	-- cada escena nueva tiene sus actores y su mundo declarados para quien construya la escena
	for id in EXP do ok(Datos.ESCENAS[id].mundo ~= nil, id .. ": declara su mundo") end
	-- anclas de las zonas del Lobby 2 en el marco de mundo (muelle yaw 90, foso y eco sin giro)
	local pg = resolver("muelle:Camara_PG_Muelle")
	ok(pg.pos[1] < -100 and pg.mira ~= nil, "muelle:Camara_PG_Muelle está en el lago (x < -100)")
	ok(cerca3(resolver("foso:Escalera_Inicio").pos, { -11, -0.2, -10.6 }, 0.2), "foso:Escalera_Inicio en mundo")
	ok(cerca(resolver("eco:Camara_Contra_Campana").pos[1], -11, 0.2) and resolver("eco:Camara_Contra_Campana").pos[3] < -120, "eco:Camara_Contra_Campana en mundo")
	-- C17: el DOLLY recorre las 25 teclas de lado a lado a altura constante
	local c = comp("C17"); local p = c.planos[2]
	local a, b = R.solve(p, 0, resolver, c.spb), R.solve(p, p.dur, resolver, c.spb)
	ok(p.plano == "DOLLY" and p.dur >= 51 and cerca(a.pos[1], 40, 1e-3) and cerca(b.pos[1], -40, 1e-3) and cerca(a.pos[2], b.pos[2], 1e-6), "C17 dolly lateral de x=+40 a x=-40 (" .. p.dur .. " golpes)")
	-- las 25 anclas de la fila existen y el PM del Compás las usa
	for _, k in Datos.ORDEN_C04 do ok(resolver("teclado:Fila_" .. string.format("%02d", table.find(Datos.ORDEN_C04, k) :: number) .. "_" .. k).pos ~= nil, "teclado:Fila_NN_" .. k) end
	-- C19: DOLLY-OUT con grúa: la distancia crece y la cámara sube
	local c19 = comp("C19"); local q = c19.planos[3]
	local S = resolver(q.sujeto).pos
	local function dd(bb) local s = R.solve(q, bb, resolver, c19.spb); return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2), s.pos[2] end
	local d0, y0 = dd(0); local d1, y1 = dd(q.dur)
	ok(q.plano == "DOLLY" and q.dur >= 8 and cerca(d0, 8, 1e-3) and cerca(d1, 70, 1e-3) and y1 - y0 > 30, "C19 dolly-out con grúa (8 -> 70 studs, sube " .. string.format("%.1f", y1 - y0) .. ")")
	-- C20: ORBITA de 80° alrededor del grupo
	local c20 = comp("C20"); local o = c20.planos[8]
	local G = resolver(o.sujeto).pos
	local function an(bb) local s = R.solve(o, bb, resolver, c20.spb); return math.deg(math.atan2(s.pos[1] - G[1], s.pos[3] - G[3])) end
	ok(o.plano == "ORBITA" and cerca(math.abs(an(o.dur) - an(0)), 80, 1e-2), "C20 órbita de 80° alrededor del grupo")
	-- FB: DOLLY-OUT lento con la cámara real del Escenario
	local fb = comp("FB"); local f7 = fb.planos[7]
	local fa, fz = R.solve(f7, 0, resolver, fb.spb), R.solve(f7, f7.dur, resolver, fb.spb)
	ok(f7.plano == "DOLLY" and f7.dur >= 8 and fz.pos[3] > fa.pos[3] + 20, "FB dolly-out lento (" .. f7.dur .. " golpes)")
	-- C13: los CONTRA de Sordina llevan roll de ±3°; C18/C19 también
	for _, par in { { "C13", 2 }, { "C13", 7 }, { "C18", 2 }, { "C19", 7 }, { "FB", 4 } } do
		local cc = comp(par[1]); local pp = cc.planos[par[2]]
		ok(pp.plano == "CONTRA" and math.abs(pp.roll or 0) >= 2 and math.abs(pp.roll or 0) <= 3, par[1] .. " plano " .. par[2] .. ": CONTRA de Sordina con roll")
	end
	-- cambios de modelo atados: Lucero muda (C13), Lucero recupera la voz (C16), Batuta despierta (C19)
	for _, par in { { "C13", "lucero->lucero_muda" }, { "C16", "lucero_muda->lucero" }, { "C19", "batuta_dormida->batuta" } } do
		local cc = comp(par[1]); local hay = false
		for _, pp in cc.planos do if pp.ata and pp.ata.ev == "modelo" and pp.ata.valor == par[2] then hay = true end end
		ok(hay, par[1] .. ": un plano atado al cambio de modelo " .. par[2])
	end
	-- C11 es un recuerdo: los planos de Sordina llevan sepia; el resto de las escenas no
	local c11 = comp("C11"); local nSep = 0
	for _, pp in c11.planos do if pp.mundo and pp.mundo.sepia then nSep += 1 end end
	ok(nSep == 4, "C11: 4 planos en sepia (" .. nSep .. ")")
	-- los planos que bajan al Foso/Eco avisan `subsuelo`: sin suelo de plaza
	local nSub = 0
	for _, id in { "C14", "C15", "C16", "FB" } do for _, pp in comp(id).planos do if (pp.mundo and pp.mundo.subsuelo) or Datos.ESCENAS[id].mundo.subsuelo then nSub += 1 end end end
	ok(nSub >= 12, "planos subterráneos marcados `subsuelo` (" .. nSub .. ")")
	-- los 5 planos de la Capitana en C10/C12 usan anclas del Muelle
	local nMu = 0
	for _, id in { "C10", "C12" } do for _, pp in comp(id).planos do if (pp.cam and string.find(pp.cam, "muelle:")) or (pp.sujeto and string.find(pp.sujeto, "muelle:")) then nMu += 1 end end end
	ok(nMu == 12, "C10 y C12: 12 planos con anclas del Muelle (" .. nMu .. ")")
	-- reproductor: FB (el silencio) y C19 (la más larga) corren de principio a fin
	for _, id in { "FB", "C19", "C15" } do
		local planos, fin = {}, 0
		local ctrl = R.jugar(id, { resolver = resolver, alPlano = function(i) table.insert(planos, i) end, alTerminar = function() fin += 1 end })
		local pasos = 0
		while ctrl.activo() and pasos < 9000 do ctrl.paso(1 / 60); pasos += 1 end
		local ce = comp(id)
		ok(fin == 1 and #planos == #ce.planos and cerca(ctrl.tiempo(), ce.dur, 1e-6), id .. ": el reproductor recorre sus " .. #ce.planos .. " planos y termina una vez")
	end
end

print(string.format("escenas-b (C00–C20 + FB): %d comprobaciones, %d fallas", total, fallos))
if fallos > 0 then error("hay fallas") end
