--[[
	BitmapText  (ModuleScript)  ->  ReplicatedStorage/KitV4/BitmapText                        · KIT UNIVERSAL v4
	Dibuja títulos con la fuente en mapa de bits "Madera y Oro" (FuenteMaderaOro): letras talladas en oro o crema.
	Roblox no carga TTF propios, así que cada letra es un ImageLabel recortado del atlas (ImageRectOffset/Size).

	local BT = require(ReplicatedStorage.KitV4.BitmapText)
	local t = BT.crear(parent, "¡Nuevo récord!", {
		alto = 64,               -- altura de la MAYÚSCULA en px (de diseño)
		estilo = "oro",          -- "oro" | "crema"
		alin = "centro",         -- "izq" | "centro" | "der"   (respecto a 'pos')
		pos = UDim2.fromOffset(960, 200),  -- punto de anclaje: x según alin, y = centro vertical de las mayúsculas
		tracking = 0,            -- px extra entre letras
		maxAncho = 900,          -- si no cabe, encoge (nunca corta)
	})
	BT.cambiar(t, "98 %")       -- reutiliza el mismo marco
	BT.medir("Texto", 64)       -- ancho en px
	Solo mayúsculas (convierte á→Á, ñ→Ñ…). "x" minúscula existe para "x2". Caracteres sin glifo se omiten.
	Accesibilidad: el marco lleva Name = texto para lectores; el texto que se lee es corto (títulos), el cuerpo usa BuilderSans.
]]
--[[
	(16/11/2026) TIPOGRAFÍA v5 de Grok: ahora dibuja con "Mixing Rótulo"
	(FuenteRotulo, letras de cartel con el canal de "la pista") y su regla
	para no saturar de dorado:
	  crema  (la blanca)  en casi todo: títulos, botones, números;
	  laton  (la dorada)  SOLO en premios y récords (BT.reestilo);
	  tinta               sobre pergamino.
	"oro" (el estilo de la fuente vieja, que usan los configs v4) pasa a
	crema.
]]
local F = require(script.Parent:WaitForChild("FuenteRotulo")) :: any
local function estiloReal(e: string?): string
	if e == "laton" or e == "tinta" or e == "crema" then
		return e
	end
	return "crema"
end

local BT = {}
local MAYUS: { [string]: string } = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü" }

local function normalizar(s: string): { string }
	local out = {}
	for _, cp in utf8.codes(s) do
		local ch = utf8.char(cp)
		if ch ~= "x" then
			ch = MAYUS[ch] or string.upper(ch)
		end
		table.insert(out, ch)
	end
	return out
end

local function anchoCrudo(chars: { string }, estilo: string, tracking: number): number
	local g = F.estilos[estilo].glifos
	local w, prev = 0, nil
	for _, ch in chars do
		local e = g[ch]
		if e then
			if prev then w += (F.kerning[prev .. ch] or 0) end
			w += e.avance + tracking
			prev = ch
		end
	end
	return w
end

function BT.medir(s: string, alto: number, estilo: string?, tracking: number?): number
	local k = alto / F.ascendente
	return anchoCrudo(normalizar(s), estiloReal(estilo), (tracking or 0) / k) * k
end

local function dibujar(marco: Frame, s: string, o: any)
	for _, c in marco:GetChildren() do
		if c:IsA("ImageLabel") then c:Destroy() end
	end
	local estilo = estiloReal(o.estilo)
	local est = F.estilos[estilo]
	local paginas = F.Imagenes[estilo] or {}
	local chars = normalizar(s)
	local k = (o.alto or 64) / F.ascendente
	local tr = (o.tracking or 0) / k
	local ancho = anchoCrudo(chars, estilo, tr) * k
	if o.maxAncho and ancho > o.maxAncho then
		k *= o.maxAncho / ancho
		ancho = o.maxAncho
	end
	local altoMarco = F.altoLinea * k
	marco.Size = UDim2.fromOffset(ancho, altoMarco)
	local ax = (o.alin == "izq" and 0) or (o.alin == "der" and 1) or 0.5
	marco.AnchorPoint = Vector2.new(ax, (F.ascendente * 0.6) / F.altoLinea)
	if o.pos then marco.Position = o.pos end
	marco.Name = s
	local x, prev, z = 0, nil, 1
	for _, ch in chars do
		local e = est.glifos[ch]
		if not e then continue end
		if prev then x += (F.kerning[prev .. ch] or 0) * k end
		if ch ~= " " then
			local im = Instance.new("ImageLabel")
			im.Name = ch
			im.BackgroundTransparency = 1
			im.Image = paginas[e.pagina] or ""
			im.ImageRectOffset = Vector2.new(e.x, e.y)
			im.ImageRectSize = Vector2.new(e.w, e.h)
			im.Position = UDim2.fromOffset(x - F.margen * k, -F.margen * k)
			im.Size = UDim2.fromOffset(e.w * k, e.h * k)
			im.ZIndex = z
			im.Parent = marco
			z += 1
			if im.Image == "" then -- sin subir: hueco visible para probar en Studio
				im.BackgroundTransparency = 0.8
				im.BackgroundColor3 = Color3.fromRGB(242, 192, 78)
			end
		end
		x += (e.avance + tr) * k
		prev = ch
	end
end

function BT.crear(parent: Instance, s: string, opciones: any?): Frame
	local o = opciones or {}
	local marco = Instance.new("Frame")
	marco.BackgroundTransparency = 1
	marco:SetAttribute("BitmapText", true)
	dibujar(marco, s, o)
	marco.Parent = parent
	-- (16/11/2026) tabla normal (las claves débiles se perdían); se limpia al destruirse
	BT._opc = BT._opc or {}
	BT._opc[marco] = o
	marco.Destroying:Connect(function()
		BT._opc[marco] = nil
	end)
	return marco
end

-- (16/11/2026) cambia el acabado de todos los títulos en mapa de bits que
-- haya dentro de `raiz` (p. ej. "laton" en una pantalla de premio)
function BT.reestilo(raiz: Instance, estilo: string)
	for _, d in raiz:GetDescendants() do
		if d:IsA("Frame") and d:GetAttribute("BitmapText") and BT._opc and BT._opc[d] then
			local o = table.clone(BT._opc[d])
			o.estilo = estilo
			o.pos = d.Position
			BT.cambiar(d, d.Name, o)
		end
	end
end

function BT.cambiar(marco: Frame, s: string, opciones: any?)
	local o = opciones or (BT._opc and BT._opc[marco]) or {}
	if BT._opc then BT._opc[marco] = o end
	dibujar(marco, s, o)
end

return BT
