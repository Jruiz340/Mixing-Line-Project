--!strict
--[[
	CelebracionesV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/CelebracionesV4               · Mixing Line · v4 (B)
	Sustituye home.achievementToast y LobbyGames.celebrate.

	local Cel = require(KitV4.CelebracionesV4)
	Cel.logro(gui, { nombre = "Primer perfecto", notas = 50 })            -- banner arriba: entra, espera, sale
	Cel.recompensa(gui, "Cofre", { titulo = "+25 notas", sub = "Día 3 de tu racha…", racha = 3 }, alCerrar?)
	   -- tipos: "Cofre" | "Desafio" | "Minijuego" | "Titulo" | "Linea"
	   -- datos: titulo, sub, categoria?, cinta?, arte? (clave de C.Imagenes, p. ej. el render de la línea real), racha? (Cofre, 1..7)
	Los banners se encolan (uno cada vez). La tarjeta dura C.DuracionTarjeta s o se cierra al tocar.
]]
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("CelebracionesV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any
local K = require(KitV4:WaitForChild("Kit3")) :: any

local Cel = {}
local cola: { any } = {}
local mostrando = false

local function siguienteBanner(gui: ScreenGui)
	if mostrando or #cola == 0 then return end
	mostrando = true
	local d = table.remove(cola, 1)
	local h = P.abrir(gui, C, C.Banner, { nombre = "LogroV4", entrada = false })
	-- (tipografía v5) premios y récords en latón
	pcall(function()
		require(script.Parent:WaitForChild("BitmapText")).reestilo(h.marco, "laton")
	end)
	P.texto(h, "Banner_Nombre", d.nombre or "")
	if d.notas then P.texto(h, "Banner_Premio", "+" .. tostring(d.notas)) end
	P.visible(h, "Banner_Premio", d.notas ~= nil)
	local m = h.marco
	local esc = m:FindFirstChildOfClass("UIScale")
	local k = esc and esc.Scale or 1
	-- (Mixing Line) con la barra de un minijuego arriba, el banner baja para no taparla
	local bajo = gui:FindFirstChild("MinijuegoHUD") and 150 * k or 0
	m.Position = UDim2.new(0.5, 0, 0.5, C.BannerEntraDesde * k)
	K.tween(m, "deslizar", { Position = UDim2.new(0.5, 0, 0.5, bajo) })
	task.delay(C.DuracionBanner, function()
		K.tween(m, "salir", { Position = UDim2.new(0.5, 0, 0.5, C.BannerEntraDesde * k) })
		task.delay(0.3, function()
			m:Destroy()
			mostrando = false
			siguienteBanner(gui)
		end)
	end)
end

function Cel.logro(gui: ScreenGui, d: any)
	table.insert(cola, d)
	siguienteBanner(gui)
end

function Cel.recompensa(gui: ScreenGui, tipo: string, d: any, alCerrar: (() -> ())?)
	local elems = C.Tarjetas[tipo]
	if not elems then return end
	local h = P.abrir(gui, C, elems, { blur = true, velo = 0.4, nombre = "RecompensaV4" })
	-- (tipografía v5) premios y récords en latón
	pcall(function()
		require(script.Parent:WaitForChild("BitmapText")).reestilo(h.marco, "laton")
	end)
	if d.categoria then P.texto(h, "Categoria", d.categoria) end
	if d.cinta then P.texto(h, "Cinta", d.cinta) end
	if d.titulo then P.texto(h, "Titulo", d.titulo) end
	if d.sub then P.texto(h, "Detalle", d.sub) end
	if d.arte then P.imagen(h, "Objeto", d.arte) end
	if tipo == "Cofre" and d.racha then
		for i = 1, 6 do
			local o = h.mapa["Racha_" .. i]
			if o then
				local pieza = i <= d.racha and "chip_oro_lleno" or "chip_numero"
				o.Image = C.Imagenes[pieza] or o.Image
				o.ImageTransparency = i <= d.racha and 0 or 0.45
				-- (Mixing Line) cada pieza con su recorte: si no, la de latón
				-- se dibujaba con el corte en 9 de la dorada y salía rota
				local pz = C.Piezas[pieza]
				if pz and pz.tipo == "Slice" and pz.slice then
					o.ScaleType = Enum.ScaleType.Slice
					o.SliceCenter = pz.slice
				else
					o.ScaleType = Enum.ScaleType.Fit
				end
			end
		end
	end
	-- tocar en cualquier sitio cierra
	local capa = Instance.new("TextButton")
	capa.Name = "TocarParaCerrar"
	capa.BackgroundTransparency = 1
	capa.Text = ""
	capa.Size = UDim2.fromScale(1, 1)
	capa.ZIndex = 1000
	capa.Parent = h.marco
	local cerrado = false
	local function cerrar()
		if cerrado then return end
		cerrado = true
		P.cerrar(h)
		if alCerrar then alCerrar() end
	end
	task.delay(0.35, function() capa.Activated:Connect(cerrar) end) -- evita cerrar con el mismo toque que la abrió
	task.delay(C.DuracionTarjeta, cerrar)
	-- la pista "Toca para continuar" respira
	local pista = h.mapa.Pista
	if pista and pista:IsA("TextLabel") then K.tween(pista, "latido", { TextTransparency = 0.5 }, 0.6, -1, true) end
end

return Cel
