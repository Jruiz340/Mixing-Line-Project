--[[
	Theme
	De que color es este nivel y en que lugar transcurre.

	Un nivel guarda solo el NOMBRE del tema. Aqui se resuelve a la tabla de
	colores, y si el nombre no existe se cae al tema por defecto en vez de
	reventar: un nivel de la comunidad puede traer cualquier cosa escrita.
]]

local Lighting = game:GetService("Lighting")

local Config = require(script.Parent.Config)

local Theme = {}

-- El post-proceso de base de cada tema; las claves de cielo (Stage.sky)
-- parten de aqui y Theme.apply vuelve aqui.
Theme.POST = {
	tint = Color3.fromRGB(255, 255, 255),
	contrast = 0.1,
	saturation = 0.05,
	brightness = 0,
	bloom = 0.5,
	blur = 0,
}

function Theme.get(level)
	local name = level and level.theme
	local theme = Config.themes[name] or Config.themes[Config.defaultTheme]
	return theme, (Config.themes[name] and name) or Config.defaultTheme
end

-- Nombres validos, para que el servidor pueda revisar lo que manda un cliente.
function Theme.exists(name)
	return typeof(name) == "string" and Config.themes[name] ~= nil
end

--[[
	Pinta el ambiente. Se hace desde el cliente porque el tema cambia con cada
	nivel y Lighting es local a quien lo ve: no hay razon para molestar al
	servidor ni para que el tema de uno afecte al de otro.
]]
function Theme.apply(theme)
	Lighting.Ambient = theme.ambient
	Lighting.OutdoorAmbient = theme.ambient
	Lighting.FogColor = theme.fog
	-- Hasta donde se ve: los niveles, cerca (90-360); el lobby pide mas
	-- (fogStart/fogEnd) para que se vean sus montanas.
	Lighting.FogStart = theme.fogStart or 90
	Lighting.FogEnd = theme.fogEnd or 360

	-- Sol alto y suave: sombras cortas y definidas, sin caras quemadas.
	-- Un tema puede pedir otra hora (el lobby: tarde dorada, 03/11/2026).
	Lighting.ClockTime = theme.clockTime or 13.5
	Lighting.Brightness = theme.brightness or 1.7
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.35

	--[[
		El cielo de las referencias es un color liso, y Roblox no tiene un
		"cielo de color". Lo que si tiene es la Atmosphere: con densidad alta
		tine el fondo entero de su color, y con sol y estrellas apagados no
		queda nada del cielo original asomando.
	]]
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.Parent = Lighting
	end
	-- theme.sun: se ve el sol (el lobby, al atardecer); si no, cielo liso.
	sky.CelestialBodiesShown = theme.sun == true
	sky.StarCount = 0
	sky.SunAngularSize = theme.sun and 14 or 0
	sky.MoonAngularSize = 0

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Parent = Lighting
	end
	atmosphere.Color = theme.fog
	-- Un tema puede pedir otro color en el horizonte (el lobby: durazno bajo
	-- un cielo menta); si no, el fondo es liso.
	atmosphere.Decay = theme.skyDecay or theme.fog
	-- Suficiente para tapar el cielo, no tanto como para lavar lo cercano.
	atmosphere.Density = theme.atmosphere or 0.48
	atmosphere.Haze = theme.haze or 2.4
	atmosphere.Glare = theme.glare or 0
	atmosphere.Offset = 0.75

	-- El retoque de color: el de base o el que pida el tema (el lobby lo
	-- quiere más cálido y menos saturado, 03/11/2026).
	local post = theme.post or Theme.POST
	local correction = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not correction and theme.post then
		correction = Instance.new("ColorCorrectionEffect")
		correction.Parent = Lighting
	end
	if correction then
		correction.TintColor = post.tint or Theme.POST.tint
		correction.Contrast = post.contrast or Theme.POST.contrast
		correction.Saturation = post.saturation or Theme.POST.saturation
		correction.Brightness = post.brightness or Theme.POST.brightness
	end
	-- Lo que las claves de cielo pudieron cambiar vuelve a la base.
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Intensity = post.bloom or Theme.POST.bloom
	end
	local blur = Lighting:FindFirstChild("DL_Blur")
	if blur then
		blur.Size = Theme.POST.blur
	end
end

return Theme
