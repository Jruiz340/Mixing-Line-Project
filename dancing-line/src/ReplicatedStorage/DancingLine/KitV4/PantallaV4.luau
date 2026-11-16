--!strict
--[[
	PantallaV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/PantallaV4                         · Mixing Line · kit v4
	Ayudante común para TODAS las pantallas v4 (resultados, celebraciones, diario, diálogos…). Usa Kit3 + BitmapText.

	local P = require(KitV4.PantallaV4)
	local h = P.abrir(screenGui, Config, Config.Resultados.Completado, { blur = true, velo = 0.45 })
	P.texto(h, "Titulo", "¡Perfecto!")         -- TextLabel, botón con texto o título BitmapText (t="bmp")
	P.imagen(h, "Corona_2", "corona_vacia")    -- cambia la pieza/arte de un ImageLabel por su nombre en C.Imagenes
	P.barra(h, "Progreso", 0.64)               -- barra_pista + Progreso_Relleno (0..1)
	P.visible(h, "Boton_Continuar", false)     -- oculta un elemento (y su texto hijo)
	P.alPulsar(h, "Boton_Reintentar", function() … end)
	P.cerrar(h)                                -- salida suave + destruye + quita el desenfoque
]]
local Lighting = game:GetService("Lighting")
local KitV4 = script.Parent
local K = require(KitV4:WaitForChild("Kit3")) :: any
local BT = require(KitV4:WaitForChild("BitmapText")) :: any

local P = {}

export type Handle = { C: any, marco: Frame, mapa: { [string]: any }, anims: { any }, blur: BlurEffect?, velo: Frame?, rellenos: { [string]: number } }

function P.abrir(gui: ScreenGui, C: any, elementos: { any }, op: any?): Handle
	op = op or {}
	K.usar(C)
	local blur: BlurEffect? = nil
	if op.blur then
		local b = Instance.new("BlurEffect")
		b.Name = "PantallaV4Blur"
		b.Size = 0
		b.Parent = Lighting
		K.tween(b, "velo", { Size = C.Blur or 18 })
		blur = b
	end
	local velo: Frame? = nil
	if op.velo then
		local v = Instance.new("Frame")
		v.Name = "Velo"
		v.BackgroundColor3 = Color3.fromRGB(12, 8, 5)
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.Size = UDim2.fromScale(1, 1)
		v.ZIndex = 0
		v.Parent = gui
		K.tween(v, "velo", { BackgroundTransparency = op.velo })
		velo = v
	end
	local marco = K.marcoEscalado(gui, op.nombre or "PantallaV4")
	local mapa, anims = K.construir(marco, elementos)
	-- anchura completa de cada relleno de barra (para P.barra)
	local rellenos = {}
	for id, o in mapa do
		if id:sub(-8) == "_Relleno" and o:IsA("GuiObject") then
			local pista = mapa[id:sub(1, -9)]
			if pista then
				local ins = math.max(6, math.floor(pista.Size.Y.Offset * 0.2))
				rellenos[id] = pista.Size.X.Offset - 2 * ins
			end
		end
	end
	if op.entrada ~= false then K.entrada(anims) end
	return { C = C, marco = marco, mapa = mapa, anims = anims, blur = blur, velo = velo, rellenos = rellenos }
end

function P.texto(h: Handle, id: string, s: string, color: Color3?)
	local o = h.mapa[id]
	if not o then return end
	if o:IsA("Frame") and o:GetAttribute("BitmapText") then
		BT.cambiar(o, s)
	elseif o:IsA("TextLabel") then
		o.Text = s
		if color then o.TextColor3 = color end
	else
		K.ponerTexto(o, s, color)
	end
end

function P.imagen(h: Handle, id: string, nombre: string)
	local o = h.mapa[id]
	if o and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
		o.Image = h.C.Imagenes[nombre] or o.Image
		-- (Mixing Line) con el recorte de SU pieza (Slice/Fit), no el de la anterior
		local pz = h.C.Piezas and h.C.Piezas[nombre]
		if pz then
			if pz.tipo == "Slice" and pz.slice then
				o.ScaleType = Enum.ScaleType.Slice
				o.SliceCenter = pz.slice
			elseif pz.tipo == "Fit" then
				o.ScaleType = Enum.ScaleType.Fit
			elseif pz.tipo == "Stretch" then
				o.ScaleType = Enum.ScaleType.Stretch
			end
		end
	end
end

function P.barra(h: Handle, id: string, frac: number)
	local r = h.mapa[id .. "_Relleno"]
	local total = h.rellenos[id .. "_Relleno"]
	if not r or not total then return end
	local f = math.clamp(frac, 0, 1)
	r.Visible = f > 0.02
	K.tween(r, "contar", { Size = UDim2.fromOffset(math.max(total * f, r.Size.Y.Offset), r.Size.Y.Offset) })
end

function P.visible(h: Handle, id: string, v: boolean)
	local o = h.mapa[id]
	if o then o.Visible = v end
end

function P.alPulsar(h: Handle, id: string, fn: () -> ())
	K.alPulsar(h.mapa[id], fn)
end

function P.cerrar(h: Handle)
	local m: any = h.marco
	local esc = m:FindFirstChildOfClass("UIScale")
	if esc then K.tween(esc, "cerrar", { Scale = esc.Scale * 0.96 }) end
	if h.blur then K.tween(h.blur, "cerrar", { Size = 0 }) end
	if h.velo then K.tween(h.velo, "cerrar", { BackgroundTransparency = 1 }) end
	task.delay(0.25, function()
		m:Destroy()
		if h.blur then h.blur:Destroy() end
		if h.velo then h.velo:Destroy() end
	end)
end

return P
