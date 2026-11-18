--[[
	DomoCielos / Palanca
	La mini estructura de la palanca del domo, en Parts (madera oscura y latón, como la tienda).
	GENERADO por _gen/lua_palanca.py desde modelo/palanca.json (el mismo modelo de los renders).

	Palanca.construir(cframe, parent) -> Model "PalancaDomo"
	  - Mira a -Z (su frente, con el dial y la placa, queda hacia donde mire el CFrame).
	  - Todo anclado salvo la palanca y la aguja, que van soldadas a dos pivotes movidos por Motor6D:
	      Motor6D "Bisagra" (la palanca gira en X: C0 = base * CFrame.Angles(rad(angulo), 0, 0))
	      Motor6D "Aguja"   (la flecha del dial gira en Z)
	  - "Prompt": ProximityPrompt en la consola. "Icono" y "Nombre": SurfaceGui con el emoji y el nombre del cielo.
	  - "orbe_nucleo": la esfera de neón de arriba, que toma el color del cielo.
	El cliente (DomoCielosCliente) anima todo eso en local; el servidor solo crea el modelo.
]]

local Palanca = {}

Palanca.REPOSO = 24
Palanca.TIRADA = -24
Palanca.PIVOTE_PALANCA = Vector3.new(-0.85, 3.05, -0.15)
Palanca.PIVOTE_AGUJA = Vector3.new(0, 3.95, 0.81)

-- nombre, tamaño, centro, rotación (grados, como CFrame.Angles), color, material, grupo [, t = transparencia, texto, pantalla]
Palanca.PARTES = {
	{ "zocalo", {3.6, 0.5, 2.8}, {0, 0.25, 0.2}, {0, 0, 0}, {62, 38, 24}, "Wood", "base" },
	{ "zocalo_borde", {3.72, 0.1, 2.92}, {0, 0.52, 0.2}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "escalon", {2.4, 0.26, 0.7}, {0, 0.13, -1.55}, {0, 0, 0}, {92, 58, 36}, "Wood", "base" },
	{ "perno_0", {0.16, 0.08, 0.16}, {-1.62, 0.6, -1.02}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "perno_1", {0.16, 0.08, 0.16}, {1.62, 0.6, -1.02}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "perno_2", {0.16, 0.08, 0.16}, {-1.62, 0.6, 1.42}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "perno_3", {0.16, 0.08, 0.16}, {1.62, 0.6, 1.42}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "columna", {1.7, 2, 1.5}, {0, 1.57, 0.25}, {0, 0, 0}, {92, 58, 36}, "Wood", "base" },
	{ "columna_panel", {1.2, 1.4, 0.06}, {0, 1.6, -0.53}, {0, 0, 0}, {62, 38, 24}, "Wood", "base" },
	{ "esquinero_0", {0.14, 2, 0.14}, {-0.86, 1.57, -0.51}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "esquinero_1", {0.14, 2, 0.14}, {0.86, 1.57, -0.51}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "esquinero_2", {0.14, 2, 0.14}, {-0.86, 1.57, 1.01}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "esquinero_3", {0.14, 2, 0.14}, {0.86, 1.57, 1.01}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "placa", {1, 0.42, 0.05}, {0, 1.95, -0.58}, {0, 0, 0}, {201, 160, 74}, "Metal", "base", texto = "CIELO" },
	{ "remache_0", {0.07, 0.07, 0.04}, {-0.42, 1.95, -0.61}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "remache_1", {0.07, 0.07, 0.04}, {0.42, 1.95, -0.61}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "moldura", {1.9, 0.18, 1.7}, {0, 2.6, 0.25}, {0, 0, 0}, {122, 78, 46}, "Wood", "base" },
	{ "consola", {2.8, 0.34, 1.9}, {0, 2.82, 0.1}, {-14, 0, -0}, {122, 78, 46}, "Wood", "base" },
	{ "consola_aro", {2.92, 0.1, 2.02}, {0, 2.684, 0.134}, {-14, 0, -0}, {140, 106, 44}, "Metal", "base" },
	{ "ranura", {0.3, 0.06, 1.1}, {-0.85, 2.956, -0.14}, {-14, 0, -0}, {52, 48, 46}, "Metal", "base" },
	{ "placa_consola", {0.9, 0.05, 0.42}, {0.62, 2.92, -0.286}, {-14, 0, -0}, {201, 160, 74}, "Metal", "base", texto = "◀ ▶" },
	{ "respaldo", {2.6, 2.1, 0.36}, {0, 3.85, 1.1}, {0, 0, 0}, {62, 38, 24}, "Wood", "base" },
	{ "marco_sup", {2.74, 0.16, 0.44}, {0, 4.92, 1.1}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "marco_lado_L", {0.15, 2.1, 0.44}, {-1.34, 3.85, 1.1}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "marco_lado_R", {0.15, 2.1, 0.44}, {1.34, 3.85, 1.1}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "dial_aro_0", {1.56, 1.56, 0.06}, {0, 3.95, 0.92}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "dial_cara_0", {1.3, 1.3, 0.06}, {0, 3.95, 0.88}, {0, 0, 0}, {237, 224, 196}, "SmoothPlastic", "base" },
	{ "dial_aro_1", {1.56, 1.56, 0.06}, {0, 3.95, 0.914}, {0, 0, 45}, {201, 160, 74}, "Metal", "base" },
	{ "dial_cara_1", {1.3, 1.3, 0.06}, {0, 3.95, 0.874}, {0, 0, 45}, {237, 224, 196}, "SmoothPlastic", "base" },
	{ "icono", {0.9, 0.9, 0.02}, {0, 3.95, 0.84}, {0, 0, 0}, {237, 224, 196}, "SmoothPlastic", "base", t = 1, pantalla = true },
	{ "pip_1", {0.14, 0.14, 0.05}, {0.000, 4.510, 0.835}, {0, 0, 0}, {232, 150, 96}, "SmoothPlastic", "base" },
	{ "pip_2", {0.14, 0.14, 0.05}, {-0.360, 4.379, 0.835}, {0, 0, 0}, {158, 216, 204}, "SmoothPlastic", "base" },
	{ "pip_3", {0.14, 0.14, 0.05}, {-0.551, 4.047, 0.835}, {0, 0, 0}, {242, 185, 160}, "SmoothPlastic", "base" },
	{ "pip_4", {0.14, 0.14, 0.05}, {-0.485, 3.670, 0.835}, {0, 0, 0}, {127, 182, 230}, "SmoothPlastic", "base" },
	{ "pip_5", {0.14, 0.14, 0.05}, {-0.192, 3.424, 0.835}, {0, 0, 0}, {240, 154, 92}, "SmoothPlastic", "base" },
	{ "pip_6", {0.14, 0.14, 0.05}, {0.192, 3.424, 0.835}, {0, 0, 0}, {42, 52, 102}, "SmoothPlastic", "base" },
	{ "pip_7", {0.14, 0.14, 0.05}, {0.485, 3.670, 0.835}, {0, 0, 0}, {92, 224, 164}, "SmoothPlastic", "base" },
	{ "pip_8", {0.14, 0.14, 0.05}, {0.551, 4.047, 0.835}, {0, 0, 0}, {110, 118, 132}, "SmoothPlastic", "base" },
	{ "pip_9", {0.14, 0.14, 0.05}, {0.360, 4.379, 0.835}, {0, 0, 0}, {154, 90, 200}, "SmoothPlastic", "base" },
	{ "aguja_punta", {0.1, 0.22, 0.04}, {0, 4.31, 0.81}, {0, 0, 0}, {122, 35, 51}, "SmoothPlastic", "aguja" },
	{ "aguja_base", {0.18, 0.08, 0.04}, {0, 4.21, 0.81}, {0, 0, 0}, {140, 106, 44}, "Metal", "aguja" },
	{ "orbe_pie", {0.66, 0.2, 0.66}, {0, 5.1, 1.1}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "orbe_vidrio_0", {0.62, 0.62, 0.62}, {0, 5.52, 1.1}, {0, 0, 0}, {207, 230, 240}, "Glass", "base", t = 0.55 },
	{ "orbe_vidrio_1", {0.62, 0.62, 0.62}, {0, 5.52, 1.1}, {45, 0, 0}, {207, 230, 240}, "Glass", "base", t = 0.55 },
	{ "orbe_vidrio_2", {0.62, 0.62, 0.62}, {0, 5.52, 1.1}, {0, 45, 0}, {207, 230, 240}, "Glass", "base", t = 0.55 },
	{ "orbe_nucleo", {0.3, 0.3, 0.3}, {0, 5.52, 1.1}, {0, 45, 0}, {158, 216, 204}, "Neon", "base" },
	{ "orbe_tapa", {0.3, 0.1, 0.3}, {0, 5.88, 1.1}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "eje", {0.5, 0.26, 0.26}, {-0.85, 3.05, -0.15}, {0, 0, 0}, {201, 160, 74}, "Metal", "base" },
	{ "eje_tapa_L", {0.06, 0.34, 0.34}, {-1.13, 3.05, -0.15}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "eje_tapa_R", {0.06, 0.34, 0.34}, {-0.57, 3.05, -0.15}, {0, 0, 0}, {140, 106, 44}, "Metal", "base" },
	{ "brazo", {0.14, 1.55, 0.14}, {-0.85, 3.763, 0.167}, {24, 0, -0}, {52, 48, 46}, "Metal", "palanca" },
	{ "collar", {0.22, 0.12, 0.22}, {-0.85, 4.347, 0.428}, {24, 0, -0}, {201, 160, 74}, "Metal", "palanca" },
	{ "pomo_0", {0.4, 0.4, 0.4}, {-0.85, 4.585, 0.533}, {24, 0, -0}, {122, 35, 51}, "Wood", "palanca" },
	{ "pomo_1", {0.4, 0.4, 0.4}, {-0.85, 4.585, 0.533}, {69, 0, -0}, {122, 35, 51}, "Wood", "palanca" },
	{ "pomo_2", {0.4, 0.4, 0.4}, {-0.85, 4.585, 0.533}, {24, 45, -0}, {122, 35, 51}, "Wood", "palanca" },
	{ "pomo_brillo", {0.12, 0.06, 0.12}, {-0.85, 4.786, 0.623}, {24, 0, -0}, {160, 56, 74}, "Wood", "palanca" },
}

local function cf(centro, rot)
	return CFrame.new(centro[1], centro[2], centro[3]) * CFrame.Angles(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
end

local function texto(part, cara, txt, escala)
	local gui = Instance.new("SurfaceGui")
	gui.Face = cara
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 80
	gui.LightInfluence = 0.6
	gui.Parent = part
	local l = Instance.new("TextLabel")
	l.Name = "Texto"
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(58, 36, 20)
	l.Text = txt
	l.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(escala or 0.12, 0)
	pad.PaddingBottom = UDim.new(escala or 0.12, 0)
	pad.Parent = l
	return gui
end

function Palanca.construir(donde: CFrame, parent: Instance?): Model
	local model = Instance.new("Model")
	model.Name = "PalancaDomo"
	local raiz
	local pivotes = {}
	for _, g in { "palanca", "aguja" } do
		local p = Instance.new("Part")
		p.Name = g == "palanca" and "PivotePalanca" or "PivoteAguja"
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.Anchored = false
		local pos = g == "palanca" and Palanca.PIVOTE_PALANCA or Palanca.PIVOTE_AGUJA
		p.CFrame = donde * CFrame.new(pos)
		p.Parent = model
		pivotes[g] = p
	end
	for _, d in Palanca.PARTES do
		local p = Instance.new("Part")
		p.Name = d[1]
		p.Size = Vector3.new(d[2][1], d[2][2], d[2][3])
		p.CFrame = donde * cf(d[3], d[4])
		p.Color = Color3.fromRGB(d[5][1], d[5][2], d[5][3])
		p.Material = Enum.Material[d[6]]
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Transparency = d.t or 0
		p.CastShadow = d[7] == "base" and d.t == nil
		local g = d[7]
		if g == "base" then
			p.Anchored = true
		else
			p.Anchored = false
			p.CanCollide = false
			p.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = pivotes[g], p
			w.Parent = p
		end
		if d[1] == "orbe_vidrio_0" or d[1] == "orbe_vidrio_1" or d[1] == "orbe_vidrio_2" or d.pantalla then
			p.CanCollide = false
		end
		p.Parent = model
		if d[1] == "zocalo" then
			raiz = p
		end
		if d.pantalla then
			p.Name = "Icono"
			texto(p, Enum.NormalId.Front, "", 0.05)
		elseif d.texto == "CIELO" then
			p.Name = "Nombre"
			texto(p, Enum.NormalId.Front, "El campamento", 0.18)
		end
	end
	model.PrimaryPart = raiz
	-- Motor6D: Part0 anclado (zócalo), Part1 el pivote suelto con sus piezas soldadas
	for g, nombre in { palanca = "Bisagra", aguja = "Aguja" } do
		local m = Instance.new("Motor6D")
		m.Name = nombre
		m.Part0 = raiz
		m.Part1 = pivotes[g]
		m.C0 = raiz.CFrame:ToObjectSpace(pivotes[g].CFrame)
		m.C1 = CFrame.new()
		m.Parent = raiz
	end
	-- La palanca se armó ya inclinada en reposo (así está en el json); el Motor6D parte de ahí:
	-- ángulo efectivo = Palanca.REPOSO + giro aplicado en C0 (el cliente aplica giro = angulo - REPOSO).
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Prompt"
	prompt.RequiresLineOfSight = false
	prompt.Parent = model:FindFirstChild("consola")
	if parent then
		model.Parent = parent
	end
	return model
end

return Palanca
