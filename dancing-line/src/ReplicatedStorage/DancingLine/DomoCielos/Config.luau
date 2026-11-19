--[[
	DomoCielos / Config
	Los cielos que cambia la palanca del domo del lobby. GENERADO por _gen/lua_config.py
	(desde _gen/config_cielos.py, la misma fuente de los renders): si cambias valores aquí a mano,
	cámbialos también allí o se pierden al regenerar.

	LO QUE FALTA POR LLENAR (no hay ids inventados):
	  - skybox: los 6 ids de imagen de cada cielo (texturas/<cielo>/SkyboxXx.png).
	  - musica: un id de audio por cielo (Juan los elige). Vacío = sigue la lista de la plaza.
	  - texturas: los 4 ids de texturas/vidrio/*.png.
	  - sonidos.palanca: vacío = usa Config.sounds.uiClick del juego.
]]

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Config = {}

-- Orden de la palanca: cada tirón pasa al siguiente (y del último vuelve al primero).
Config.cielos = {
	-- (18/11/2026, Mixing Line) EL DE SIEMPRE: el crepúsculo del campamento. No trae
	-- skybox propio: su luz sale del tema del lobby (Lobby.themeFor(modo oscuro)), así que
	-- el lobby sigue como lo aprobó el dueño hasta que alguien tira de la palanca.
	{
		id = "campamento",
		nombre = "El campamento",
		tema = true,
		icono = "",
		pip = rgb(232, 150, 96),
		skybox = { Bk = "", Dn = "", Ft = "", Lf = "", Rt = "", Up = "" },
		musica = "",
		luz = { ClockTime = 17.35 },
		atmosfera = { Density = 0.36, Offset = 0.75, Color = rgb(150, 124, 120), Decay = rgb(214, 128, 86), Glare = 0.3, Haze = 1.6 },
		correccion = { TintColor = rgb(255, 228, 204), Brightness = 0.02, Contrast = 0.16, Saturation = -0.16 },
		bloom = 0.45,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 7, MoonAngularSize = 0, StarCount = 0 },
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(206, 226, 230),
			Transparency = 0.85,
			Reflectance = 0,
			Material = Enum.Material.Glass,
			textura = "",
			texturaTransparencia = 1,
			texturaColor = rgb(255, 255, 255),
		},
		marco = rgb(107, 68, 41),
		relampagos = false,
	},
	{
		id = "primavera",
		nombre = "Primavera",
		icono = "",
		pip = rgb(158, 216, 204), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/primavera/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://80373869812044", Dn = "rbxassetid://82847856486522", Ft = "rbxassetid://90259269514923", Lf = "rbxassetid://80776716438622", Rt = "rbxassetid://109613437487813", Up = "rbxassetid://106858734209911" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: folk acústico tranquilo (la de siempre de la plaza)
		musica = "rbxassetid://1839639766", -- (18/11/2026) Sunny Meadow Guitar (APM): guitarra de pradera
		luz = {
			ClockTime = 13.5,
			Brightness = 2,
			Ambient = rgb(150, 160, 155),
			OutdoorAmbient = rgb(170, 182, 176),
			ColorShift_Top = rgb(255, 240, 225),
			ColorShift_Bottom = rgb(200, 230, 220),
			EnvironmentDiffuseScale = 0.4,
			EnvironmentSpecularScale = 0.3,
			FogColor = rgb(214, 240, 232), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.28, Offset = 0.2, Color = rgb(214, 240, 232), Decay = rgb(255, 224, 206), Glare = 0, Haze = 0.6 },
		correccion = { TintColor = rgb(255, 252, 248), Brightness = 0, Contrast = 0.08, Saturation = 0.05 },
		bloom = 0.4,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 11, MoonAngularSize = 11, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(206, 238, 228),
			Transparency = 0.84,
			Reflectance = 0.05,
			Material = Enum.Material.SmoothPlastic,
			textura = "ondas", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.82,
			texturaColor = rgb(255, 255, 255),
		},
		marco = rgb(122, 92, 52),
		relampagos = false,
	},
	{
		id = "amanecer",
		nombre = "Amanecer",
		icono = "",
		pip = rgb(242, 185, 160), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/amanecer/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://80938272969391", Dn = "rbxassetid://95753130042796", Ft = "rbxassetid://113180841724251", Lf = "rbxassetid://75681832200818", Rt = "rbxassetid://84009881641387", Up = "rbxassetid://80377532911810" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: piano suave, que despierta
		musica = "rbxassetid://1839412727", -- (18/11/2026) Morning Light (APM): suave, que despierta
		luz = {
			ClockTime = 6.4,
			Brightness = 1.6,
			Ambient = rgb(150, 132, 150),
			OutdoorAmbient = rgb(172, 142, 160),
			ColorShift_Top = rgb(255, 190, 150),
			ColorShift_Bottom = rgb(150, 140, 200),
			EnvironmentDiffuseScale = 0.35,
			EnvironmentSpecularScale = 0.3,
			FogColor = rgb(247, 179, 154), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.3, Offset = 0.2, Color = rgb(247, 179, 154), Decay = rgb(156, 141, 186), Glare = 0.3, Haze = 1 },
		correccion = { TintColor = rgb(255, 242, 236), Brightness = 0, Contrast = 0.08, Saturation = 0.05 },
		bloom = 0.55,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 14, MoonAngularSize = 8, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = 90,
		vidrio = {
			Color = rgb(255, 222, 214),
			Transparency = 0.84,
			Reflectance = 0.06,
			Material = Enum.Material.SmoothPlastic,
			textura = "ondas", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.84,
			texturaColor = rgb(255, 240, 230),
		},
		marco = rgb(122, 92, 52),
		relampagos = false,
	},
	{
		id = "dia",
		nombre = "Día soleado",
		icono = "",
		pip = rgb(127, 182, 230), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/dia/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://102137577100622", Dn = "rbxassetid://113781728620283", Ft = "rbxassetid://133180464240993", Lf = "rbxassetid://130838220191456", Rt = "rbxassetid://132463882317852", Up = "rbxassetid://136533041764525" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: guitarra alegre, de mediodía
		musica = "rbxassetid://1835290380", -- (18/11/2026) Welcome Sunshine (APM): alegre, de mediodía
		luz = {
			ClockTime = 12.5,
			Brightness = 2.4,
			Ambient = rgb(140, 150, 165),
			OutdoorAmbient = rgb(160, 172, 190),
			ColorShift_Top = rgb(255, 250, 240),
			ColorShift_Bottom = rgb(180, 200, 230),
			EnvironmentDiffuseScale = 0.4,
			EnvironmentSpecularScale = 0.35,
			FogColor = rgb(200, 225, 245), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.26, Offset = 0.2, Color = rgb(200, 225, 245), Decay = rgb(140, 180, 230), Glare = 0.2, Haze = 0.5 },
		correccion = { TintColor = rgb(255, 255, 255), Brightness = 0, Contrast = 0.1, Saturation = 0.05 },
		bloom = 0.4,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 11, MoonAngularSize = 8, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(214, 234, 255),
			Transparency = 0.86,
			Reflectance = 0.06,
			Material = Enum.Material.SmoothPlastic,
			textura = "ondas", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.85,
			texturaColor = rgb(255, 255, 255),
		},
		marco = rgb(122, 92, 52),
		relampagos = false,
	},
	{
		id = "atardecer",
		nombre = "Atardecer",
		icono = "",
		pip = rgb(240, 154, 92), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/atardecer/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://73738411631305", Dn = "rbxassetid://72797187186884", Ft = "rbxassetid://97412325073420", Lf = "rbxassetid://74035453776244", Rt = "rbxassetid://70800952657492", Up = "rbxassetid://91607432595136" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: jazz cálido de tarde
		musica = "rbxassetid://88939599170790", -- (18/11/2026) Golden Sunset Swing: jazz cálido de tarde
		luz = {
			ClockTime = 17.75,
			Brightness = 1.5,
			Ambient = rgb(150, 112, 110),
			OutdoorAmbient = rgb(172, 122, 120),
			ColorShift_Top = rgb(255, 170, 110),
			ColorShift_Bottom = rgb(120, 90, 160),
			EnvironmentDiffuseScale = 0.35,
			EnvironmentSpecularScale = 0.35,
			FogColor = rgb(247, 154, 94), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.32, Offset = 0.2, Color = rgb(247, 154, 94), Decay = rgb(110, 70, 120), Glare = 0.5, Haze = 1.2 },
		correccion = { TintColor = rgb(255, 238, 226), Brightness = 0, Contrast = 0.1, Saturation = 0.05 },
		bloom = 0.6,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 16, MoonAngularSize = 8, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = 270,
		vidrio = {
			Color = rgb(255, 214, 188),
			Transparency = 0.84,
			Reflectance = 0.07,
			Material = Enum.Material.SmoothPlastic,
			textura = "ondas", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.84,
			texturaColor = rgb(255, 230, 200),
		},
		marco = rgb(122, 92, 52),
		relampagos = false,
	},
	{
		id = "noche",
		nombre = "Noche estrellada",
		icono = "",
		pip = rgb(42, 52, 102), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/noche/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://97345787285860", Dn = "rbxassetid://116511614040642", Ft = "rbxassetid://110468867743033", Lf = "rbxassetid://118035125518132", Rt = "rbxassetid://129273945628377", Up = "rbxassetid://136151703452275" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: nana tranquila / lo-fi suave
		musica = "rbxassetid://76778885834949", -- (18/11/2026) Moonlight's Quiet Flow: tranquila, de noche
		luz = {
			ClockTime = 0,
			Brightness = 1,
			Ambient = rgb(92, 102, 140),
			OutdoorAmbient = rgb(82, 92, 136),
			ColorShift_Top = rgb(150, 170, 255),
			ColorShift_Bottom = rgb(40, 40, 80),
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0.3,
			FogColor = rgb(38, 48, 90), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.26, Offset = 0.15, Color = rgb(38, 48, 90), Decay = rgb(20, 26, 60), Glare = 0, Haze = 0.4 },
		correccion = { TintColor = rgb(228, 234, 255), Brightness = 0.02, Contrast = 0.08, Saturation = -0.05 },
		bloom = 0.7,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 8, MoonAngularSize = 14, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(150, 170, 232),
			Transparency = 0.88,
			Reflectance = 0.08,
			Material = Enum.Material.SmoothPlastic,
			textura = "escarcha", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.88,
			texturaColor = rgb(200, 215, 255),
		},
		marco = rgb(96, 76, 48),
		relampagos = false,
		nubes = "noche", -- (Mixing Line) cómo se ven las nubes de cubos del lobby
	},
	{
		id = "aurora",
		nombre = "Aurora boreal",
		icono = "",
		pip = rgb(92, 224, 164), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/aurora/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://107740182186881", Dn = "rbxassetid://77966704894942", Ft = "rbxassetid://124194648749964", Lf = "rbxassetid://107529599332795", Rt = "rbxassetid://84800995689564", Up = "rbxassetid://139333034580440" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: ambiente etéreo, sintes suaves
		-- (18/11/2026, el dueño: "la aurora no tiene sonido") "Elixir" sonaba casi
		-- en silencio (medido: volumen medio 9,7 frente a ~80 de las demás).
		-- Ahora "Northern Lights" (APM, instrumental, 4:32): media 60.
		musica = "rbxassetid://1837446999",
		luz = {
			ClockTime = 22,
			Brightness = 1,
			Ambient = rgb(82, 112, 122),
			OutdoorAmbient = rgb(72, 110, 115),
			ColorShift_Top = rgb(120, 255, 200),
			ColorShift_Bottom = rgb(60, 40, 100),
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0.3,
			FogColor = rgb(26, 58, 74), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.26, Offset = 0.15, Color = rgb(26, 58, 74), Decay = rgb(10, 26, 44), Glare = 0, Haze = 0.3 },
		correccion = { TintColor = rgb(228, 255, 246), Brightness = 0.02, Contrast = 0.08, Saturation = 0 },
		bloom = 0.8,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 8, MoonAngularSize = 10, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(172, 236, 216),
			Transparency = 0.88,
			Reflectance = 0.08,
			Material = Enum.Material.SmoothPlastic,
			textura = "escarcha", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.88,
			texturaColor = rgb(200, 255, 235),
		},
		marco = rgb(96, 76, 48),
		relampagos = false,
		nubes = "noche", -- (Mixing Line) cómo se ven las nubes de cubos del lobby
	},
	{
		id = "tormenta",
		nombre = "Tormenta",
		icono = "",
		pip = rgb(110, 118, 132), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/tormenta/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://137000543316754", Dn = "rbxassetid://81862395775589", Ft = "rbxassetid://139198843079201", Lf = "rbxassetid://74613192755050", Rt = "rbxassetid://77095299917862", Up = "rbxassetid://136160908370193" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: lluvia con piano grave
		musica = "rbxassetid://1839682506", -- (18/11/2026) After Rain (APM): grave, de lluvia
		luz = {
			ClockTime = 15,
			Brightness = 0.9,
			Ambient = rgb(110, 115, 125),
			OutdoorAmbient = rgb(115, 120, 130),
			ColorShift_Top = rgb(180, 190, 205),
			ColorShift_Bottom = rgb(60, 65, 75),
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0.4,
			FogColor = rgb(124, 134, 146), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.38, Offset = 0.1, Color = rgb(124, 134, 146), Decay = rgb(60, 66, 78), Glare = 0, Haze = 2 },
		correccion = { TintColor = rgb(232, 236, 246), Brightness = -0.02, Contrast = 0.06, Saturation = -0.25 },
		bloom = 0.3,
		cielo = { CelestialBodiesShown = false, SunAngularSize = 0, MoonAngularSize = 0, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(178, 188, 204),
			Transparency = 0.82,
			Reflectance = 0.1,
			Material = Enum.Material.SmoothPlastic,
			textura = "gotas", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.55,
			texturaColor = rgb(220, 230, 245),
		},
		marco = rgb(84, 72, 56),
		relampagos = true,
		nubes = "tormenta", -- (Mixing Line) cómo se ven las nubes de cubos del lobby
	},
	{
		id = "cosmos",
		nombre = "Cosmos musical",
		icono = "",
		pip = rgb(154, 90, 200), -- color del puntito del dial y del orbe de la palanca
		-- SKYBOX: sube las 6 imágenes de texturas/cosmos/ (Asset Manager) y pega aquí los ids. Vacío = sin skybox (solo luz y niebla).
		skybox = { Bk = "rbxassetid://71656399080614", Dn = "rbxassetid://76933981315010", Ft = "rbxassetid://122470166754239", Lf = "rbxassetid://104369371068522", Rt = "rbxassetid://107563555088989", Up = "rbxassetid://71164838815218" },
		-- MÚSICA: PENDIENTE (Juan). Id de un audio del Creator Store, p. ej. "rbxassetid://123". Vacío = suena la lista normal de la plaza.
		-- Idea: vals espacial / caja de música
		musica = "rbxassetid://9040117356", -- (18/11/2026) Transparencies 3 (APM): caja de música del espacio
		luz = {
			ClockTime = 0,
			Brightness = 1,
			Ambient = rgb(112, 92, 150),
			OutdoorAmbient = rgb(102, 82, 150),
			ColorShift_Top = rgb(230, 190, 255),
			ColorShift_Bottom = rgb(60, 40, 110),
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0.3,
			FogColor = rgb(60, 32, 96), -- (con Atmosphere, Roblox ignora la niebla clásica; se deja igual por si acaso)
		},
		atmosfera = { Density = 0.26, Offset = 0.15, Color = rgb(60, 32, 96), Decay = rgb(30, 16, 60), Glare = 0, Haze = 0.4 },
		correccion = { TintColor = rgb(242, 232, 255), Brightness = 0.02, Contrast = 0.08, Saturation = 0.1 },
		bloom = 0.8,
		cielo = { CelestialBodiesShown = true, SunAngularSize = 8, MoonAngularSize = 10, StarCount = 0 },
		-- dirección (grados, 0 = SkyboxFt, 90 = SkyboxRt) del resplandor pintado en el skybox; el cliente gira el cielo para que coincida con el sol
		resplandorAzimut = nil,
		vidrio = {
			Color = rgb(212, 184, 255),
			Transparency = 0.86,
			Reflectance = 0.08,
			Material = Enum.Material.SmoothPlastic,
			textura = "vitral", -- clave de Config.texturas ("" = sin textura)
			texturaTransparencia = 0.35,
			texturaColor = rgb(70, 52, 30),
		},
		marco = rgb(150, 116, 54),
		relampagos = false,
		nubes = "noche", -- (Mixing Line) cómo se ven las nubes de cubos del lobby
	},
}

Config.cieloInicial = "campamento" -- el que hay al abrir un servidor (el del lobby de siempre)

Config.transicion = {
	duracion = 4.5, -- segundos de toda la transición (luz y niebla)
	ola = 3.2, -- lo que tarda la ola de color en cruzar el domo de lado a lado
	panel = 0.7, -- lo que tarda cada panel en cambiar cuando le llega la ola
	brillo = 0.18, -- destello del frente de la ola (0 = sin destello)
	nieblaPico = 0.62, -- Atmosphere.Density en el punto medio: tapa el cambio de skybox
	hazePico = 2.6,
	cambioSkybox = 0.45, -- en qué fracción de la duración se cambia el skybox (con la niebla al máximo)
}

Config.palanca = {
	nombre = "PalancaDomo", -- si ya existe un Model con este nombre en workspace (puesto a mano en Studio), se usa ese
	-- Dónde se construye si no existe: CFrame absoluto, o nil = junto a la plaza (Lobby.at(gx, gy)) mirando a su centro.
	cframe = nil,
	-- (18/11/2026, mirado en Studio) a la derecha de la salida, en el borde de la
	-- plaza, mirando a la fogata: el sitio de Grok pisaba el cofre de la racha
	rejilla = { 22, 23.47 },
	enfriamiento = 6, -- segundos entre cambios (para todos: el cielo es global)
	porJugador = 2, -- segundos mínimos entre tirones de un mismo jugador
	textoAccion = "Elegir el cielo",
	textoObjeto = "Palanca del domo",
	distancia = 9,
	mantener = 0.2, -- HoldDuration del ProximityPrompt
	reposo = 24, -- grados de la palanca en reposo (hacia atrás)
	tirada = -24, -- grados al tirar (hacia el jugador)
}

Config.domo = {
	-- Cómo encontrar los paneles (en este orden): 1) etiqueta de CollectionService, 2) un Model con alguno de estos nombres
	-- en workspace o dentro de workspace.Lobby, 3) nada (el cielo y la luz cambian igual, solo no se repintan paneles).
	etiqueta = "DomoPanel",
	nombres = { "Domo", "Dome", "Cupula", "Cúpula", "DomoLobby" },
	-- Dentro del modelo, es panel toda BasePart con Transparency >= esto o de material Glass; lo opaco (marcos) se deja.
	minTransparencia = 0.12,
	excluir = { "Marco", "Frame", "Viga", "Beam", "Base", "Muro" }, -- nombres que contienen esto no son paneles
	texturaEnPaneles = true, -- pone un Texture en la cara interior de cada panel
	estudiosPorMosaico = 16, -- StudsPerTileU/V de esas texturas
	marcos = {
		crear = false, -- (Mixing Line: la cúpula ya tiene costillas de nogal y aros de latón) dibuja marcos (barras) en las aristas de los paneles Part/WedgePart: tapan uniones y dan estructura
		grosor = 0.6,
		material = Enum.Material.Metal,
	},
	ola = "palanca", -- de dónde sale la ola: "palanca" (desde el lado de la palanca) o "cenit" (de arriba hacia abajo)
}

Config.musica = {
	volumen = 0.28, -- igual que Config.lobbyMusicVolume del juego; LineClient puede ajustarlo con DomoCielosCliente.volumen(v)
	fundido = 2.5,
}

-- Ids de las texturas de vidrio (texturas/vidrio/*.png). Vacío = esa textura no se usa.
Config.texturas = { ondas = "rbxassetid://135176032381406", escarcha = "rbxassetid://82170871883605", gotas = "rbxassetid://132620277936380", vitral = "rbxassetid://108930072975662" }

Config.sonidos = {
	palanca = "", -- clac de la palanca. Vacío = Config.sounds.uiClick del juego (ya existe)
	trueno = "", -- opcional, para los relámpagos de la tormenta
}

-- Gira el skybox para que el resplandor pintado (amanecer/atardecer) quede donde está el sol de Roblox.
-- Si en Studio el resplandor sale justo al lado contrario del sol, cambia signo a -1.
Config.alinearResplandor = { activo = true, signo = 1 }

-- Modo oscuro del jugador: "ignorar" (manda el cielo del domo) o "noche" (quien tenga modo oscuro ve siempre "noche").
Config.modoOscuro = "ignorar"

return Config
