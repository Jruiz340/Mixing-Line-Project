--!nonstrict
-- UIKit (ModuleScript en ReplicatedStorage). Construye cualquier pantalla de UIConfig.PANTALLAS solo con PNG.
-- API:
--   local ui = UIKit.construir("niveles", manejadores, padre?)  -> {gui, refs, destruir()}
--   manejadores[id] = function(valor?) ... end   (id de cada botón / toggle / slider)
--   ui.refs[nombre] = la instancia principal de cada elemento (TextLabel, ImageLabel, TextBox...)
--   UIKit.confirmar(titulo, texto, alAceptar)    -> diálogo destructivo
--   UIKit.menuOpciones(botonRef, opciones)       -> menú flotante junto al botón ⋯
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage:WaitForChild("UIConfig"))

local UIKit = {}
local DW, DH, MINW = 1920, 1080, 1440

local function asset(nombre)
	local id = C.ASSETS[nombre]
	return (id and id ~= "") and id or ""
end

local function tieneEstado(pieza, estado)
	return C.PIEZAS[pieza .. "_" .. estado] ~= nil
end

local function color(nombre)
	return C.COLORES[nombre] or C.COLORES.texto_1
end

---------------------------------------------------------------- motor de anclas y escala
-- cada instancia se guarda con su rect de diseño; relayout() recalcula offsets con k
local function nuevoMotor(gui)
	local m = { items = {}, k = 1, oy = 0 }
	function m:agregar(obj, e, rect, pad, extra)
		table.insert(self.items, { obj = obj, a = e.a, r = rect, pad = pad or 0, extra = extra, relativo = extra and extra.relativo })
	end
	function m:relayout()
		local tam = gui.AbsoluteSize
		if tam.Y <= 0 then
			return
		end
		local k = math.min(tam.Y / DH, tam.X / MINW)
		self.k = k
		self.oy = (tam.Y - DH * k) / 2
		for _, it in ipairs(self.items) do
			local o = it.obj
			if o.Parent then
				local x, y, w, h = it.r[1] - it.pad, it.r[2] - it.pad, it.r[3] + 2 * it.pad, it.r[4] + 2 * it.pad
				if it.relativo then -- dentro de un ScrollingFrame: offsets locales
					o.Position = UDim2.fromOffset(x * k, y * k)
					o.Size = UDim2.fromOffset(w * k, h * k)
				elseif it.a == "FULL" then
					o.Position = UDim2.new(0, 0, 0, y * k + self.oy)
					o.Size = UDim2.new(1, 0, 0, h * k)
					if it.r[4] >= DH then
						o.Position = UDim2.fromScale(0, 0)
						o.Size = UDim2.fromScale(1, 1)
					end
				else
					local ax = (it.a == "R") and 1 or ((it.a == "C") and 0.5 or 0)
					o.Position = UDim2.new(ax, (x - ax * DW) * k, 0, y * k + self.oy)
					o.Size = UDim2.fromOffset(w * k, h * k)
				end
				if it.extra then
					if it.extra.slice then
						o.SliceScale = k
					end
					if it.extra.texto then
						o.TextSize = math.max(8, math.floor(it.extra.texto * k + 0.5))
					end
					if it.extra.lienzo then
						o.CanvasSize = UDim2.fromOffset(0, it.extra.lienzo * k)
					end
				end
			end
		end
	end
	return m
end

---------------------------------------------------------------- constructores básicos
local function imagen(padre, pieza, z, estado)
	local info = C.PIEZAS[pieza]
	local img = Instance.new("ImageLabel")
	img.Name = pieza
	img.BackgroundTransparency = 1
	img.Image = asset(estado and (pieza .. "_" .. estado) or pieza)
	img.ZIndex = z
	if info and info.scaleType == "Slice" then
		img.ScaleType = Enum.ScaleType.Slice
		img.SliceCenter = info.slice
	elseif info and info.scaleType == "Crop" then
		img.ScaleType = Enum.ScaleType.Crop
	elseif info and info.scaleType == "Stretch" then
		img.ScaleType = Enum.ScaleType.Stretch
	else
		img.ScaleType = Enum.ScaleType.Fit
	end
	img.Parent = padre
	return img, (info and info.pad or 0), (info and info.scaleType == "Slice")
end

local function icono(padre, nombre, tinte, z)
	local i = Instance.new("ImageLabel")
	i.Name = "ic_" .. nombre
	i.BackgroundTransparency = 1
	i.Image = asset("ic_" .. nombre)
	i.ImageColor3 = color(tinte)
	i.ScaleType = Enum.ScaleType.Fit
	i.ZIndex = z
	i.Parent = padre
	return i
end

local function etiqueta(padre, texto, estilo, colorNombre, alinear, z, tamano)
	local tipo = C.TIPOS[estilo] or C.TIPOS.cuerpo
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = texto
	t.RichText = true
	t.FontFace = C.FUENTES[tipo.familia]
	t.TextColor3 = color(colorNombre)
	t.TextXAlignment = (alinear == "c") and Enum.TextXAlignment.Center or ((alinear == "r") and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left)
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.ZIndex = z
	t.Parent = padre
	return t, (tamano or tipo.tamano)
end

-- zona táctil mínima centrada
local function zona(r)
	local w = math.max(r[3], C.HIT_MIN)
	local h = math.max(r[4], C.HIT_MIN)
	return { r[1] - (w - r[3]) / 2, r[2] - (h - r[4]) / 2, w, h }
end

---------------------------------------------------------------- construir pantalla
function UIKit.construir(nombre, manejadores, padre)
	manejadores = manejadores or {}
	local datos = C.PANTALLAS[nombre]
	assert(datos, "Pantalla no existe en UIConfig: " .. tostring(nombre))
	local jugador = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "UI_" .. nombre
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local motor = nuevoMotor(gui)
	local refs = {}
	local z = 0
	local scroll -- ScrollingFrame para elementos con scroll = true
	local lienzoMax = 0

	local function contenedorPara(e)
		if not e.scroll then
			return gui, e.r, false
		end
		if not scroll then
			scroll = Instance.new("ScrollingFrame")
			scroll.Name = "Contenido"
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ScrollBarThickness = 6
			scroll.ScrollBarImageColor3 = C.COLORES.texto_3
			scroll.ScrollingDirection = Enum.ScrollingDirection.Y
			scroll.ZIndex = 100
			scroll.Parent = gui
			motor:agregar(scroll, { a = "C" }, C.CONTENIDO, 0, { lienzo = 0 })
		end
		local r = e.r
		lienzoMax = math.max(lienzoMax, r[2] + r[4] - C.CONTENIDO[2] + 24)
		return scroll, { r[1] - C.CONTENIDO[1], r[2] - C.CONTENIDO[2], r[3], r[4] }, true
	end

	local function poner(obj, e, r, pad, extra, rel)
		extra = extra or {}
		extra.relativo = rel
		motor:agregar(obj, e, r, pad, extra)
	end

	local function contenidoBoton(p, e, r, rel, zz)
		-- icono + texto dentro del rect r (mismo reparto que los mockups)
		local x, y, w, h = r[1], r[2], r[3], r[4]
		local colorTxt = e.color or "texto_1"
		local tinte = e.icon_tint or colorTxt
		if e.price then
			local s = C.TIPOS[e.style].tamano
			local slot = imagen(p, "slot_robux", zz)
			poner(slot, e, { x + w / 2 - s - 4, y + (h - s) / 2, s, s }, 0, nil, rel)
			if C.ROBUX_ICONO ~= "" then
				local ri = Instance.new("ImageLabel")
				ri.BackgroundTransparency = 1
				ri.Image = C.ROBUX_ICONO
				ri.ZIndex = zz + 1
				ri.Parent = p
				poner(ri, e, { x + w / 2 - s + 2, y + (h - s) / 2 + 6, s - 12, s - 12 }, 0, nil, rel)
			else
				local g, ts = etiqueta(p, C.ROBUX_GLIFO, e.style, colorTxt, "c", zz + 1)
				poner(g, e, { x + w / 2 - s - 4, y, s, h }, 0, { texto = ts }, rel)
			end
			local t, ts = etiqueta(p, tostring(e.price), e.style, colorTxt, "l", zz + 1)
			poner(t, e, { x + w / 2 + 4, y, w / 2 - 8, h }, 0, { texto = ts }, rel)
			return t
		end
		if e.layout == "vertical" then
			local s = math.min(48, h * 0.38)
			if e.icon then
				poner(icono(p, e.icon, tinte, zz), e, { x + (w - s) / 2, y + h * 0.18, s, s }, 0, nil, rel)
			end
			local t, ts = etiqueta(p, e.text or "", e.style, colorTxt, "c", zz)
			poner(t, e, { x + 4, y + h * 0.62, w - 8, h * 0.26 }, 0, { texto = ts }, rel)
			return t
		end
		local s = e.icon and math.min(40, h * 0.4) or 0
		local izquierda = (e.layout == "left") or e.sub or e.trail
		if e.icon then
			local ix = izquierda and (x + 20) or (x + w / 2 - (s + 12 + (e.text ~= "" and (#e.text * C.TIPOS[e.style].tamano * 0.27) or -12)))
			if e.text == "" then
				ix = x + (w - s) / 2
			end
			poner(icono(p, e.icon, tinte, zz), e, { ix, y + (h - s) / 2, s, s }, 0, nil, rel)
		end
		local t
		if e.text and e.text ~= "" then
			local ts
			if izquierda then
				t, ts = etiqueta(p, e.text, e.style, colorTxt, "l", zz)
				poner(t, e, { x + 20 + s + 12, y, w - s - 76, h }, 0, { texto = ts }, rel)
			else
				t, ts = etiqueta(p, e.text, e.style, colorTxt, "c", zz)
				poner(t, e, { x + s / 2 + 6, y, w - s - 12, h }, 0, { texto = ts }, rel)
			end
		end
		if e.sub then
			local sl, ts = etiqueta(p, e.sub, "pie", "texto_2", "r", zz)
			poner(sl, e, { x + w - 52 - 120, y, 120, h }, 0, { texto = ts }, rel)
		end
		if e.trail then
			local tr = icono(p, e.trail, "texto_2", zz)
			poner(tr, e, { x + w - 44, y + (h - 24) / 2, 24, 24 }, 0, nil, rel)
			refs[e.n .. "_flecha"] = tr
		end
		return t
	end

	for _, e in ipairs(datos) do
		z += 1
		local p, r, rel = contenedorPara(e)
		local t = e.t
		if t == "img" then
			local img, pad, slice = imagen(p, e.piece, z, e.state)
			img.Name = e.n
			poner(img, e, r, pad, { slice = slice }, rel)
			refs[e.n] = img
		elseif t == "ico" then
			local i = icono(p, e.icon, e.tint, z)
			i.Name = e.n
			poner(i, e, r, 0, nil, rel)
			refs[e.n] = i
		elseif t == "txt" then
			local s = e.text
			if e.strike then
				s = "<s>" .. s .. "</s>"
			end
			local lbl, ts = etiqueta(p, s, e.style, e.color, e.align, z, e.size)
			lbl.Name = e.n
			if e.wrap then
				lbl.TextWrapped = true
				lbl.TextTruncate = Enum.TextTruncate.None
			end
			poner(lbl, e, r, 0, { texto = ts }, rel)
			refs[e.n] = lbl
		elseif t == "btn" then
			local vis
			if e.piece then
				local pad, slice
				vis, pad, slice = imagen(p, e.piece, z, e.state)
				vis.Name = e.n .. "_Fondo"
				poner(vis, e, r, pad, { slice = slice }, rel)
			end
			z += 1
			local lbl = contenidoBoton(p, e, r, rel, z)
			z += 1
			local hit = Instance.new("TextButton")
			hit.Name = e.n
			hit.Text = ""
			hit.BackgroundTransparency = 1
			hit.AutoButtonColor = false
			hit.ZIndex = z + 50
			hit.Parent = p
			poner(hit, e, zona(r), 0, nil, rel)
			refs[e.n] = hit
			refs[e.n .. "_Texto"] = lbl
			refs[e.n .. "_Fondo"] = vis
			local presionable = e.piece and tieneEstado(e.piece, "presionado")
			local desactivado = e.state == "desactivado"
			local function marcar(on)
				if vis and presionable and not desactivado then
					vis.Image = asset(on and (e.piece .. "_presionado") or e.piece)
				end
			end
			hit.MouseButton1Down:Connect(function() marcar(true) end)
			hit.MouseButton1Up:Connect(function() marcar(false) end)
			hit.MouseLeave:Connect(function() marcar(false) end)
			hit.Activated:Connect(function()
				marcar(false)
				if desactivado then
					return
				end
				local f = manejadores[e.id]
				if f then
					f(hit)
				else
					warn("[UIKit] Sin manejador para", e.id)
				end
			end)
		elseif t == "chip" then
			local img, pad, slice = imagen(p, e.piece, z, nil)
			poner(img, e, r, pad, { slice = slice }, rel)
			local x, y, w, h = r[1], r[2], r[3], r[4]
			if e.icon then
				poner(icono(p, e.icon, e.color, z + 1), e, { x + 14, y + (h - 18) / 2, 18, 18 }, 0, nil, rel)
			end
			local lbl, ts = etiqueta(p, e.text, "pie", e.color, "c", z + 1)
			poner(lbl, e, { x + (e.icon and 20 or 0), y, w - (e.icon and 20 or 0), h }, 0, { texto = ts }, rel)
			refs[e.n] = lbl
			z += 1
		elseif t == "avatar" then
			local a = Instance.new("ImageLabel")
			a.Name = e.n
			a.BackgroundTransparency = 1
			a.Image = asset("avatar_vacio")
			a.ZIndex = z
			a.Parent = p
			local esquina = Instance.new("UICorner")
			esquina.CornerRadius = UDim.new(1, 0)
			esquina.Parent = a
			poner(a, e, { r[1] + 2, r[2] + 2, r[3] - 4, r[4] - 4 }, 0, nil, rel)
			local aro = imagen(p, "avatar_aro", z + 1)
			poner(aro, e, r, 0, nil, rel)
			refs[e.n] = a
			z += 1
			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(jugador.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if ok and a.Parent then
					a.Image = img
				end
			end)
		elseif t == "estrellas" then
			for i = 1, e.max do
				local s = r[4]
				local llena = i <= e.value
				local ic = icono(p, llena and "estrella" or "estrella_vacia", llena and "oro" or "texto_3", z)
				poner(ic, e, { r[1] + (i - 1) * (s + 4), r[2], s, s }, 0, nil, rel)
				refs[e.n .. i] = ic
			end
		elseif t == "barra" or t == "slider" then
			local pista = imagen(p, t == "barra" and "progreso_pista" or "slider_pista", z)
			poner(pista, e, r, 0, { slice = true }, rel)
			local rell = imagen(p, t == "barra" and "progreso_relleno" or "slider_relleno", z + 1)
			local rr = { r[1], r[2], math.max(r[4], r[3] * e.value), r[4] }
			poner(rell, e, rr, 0, { slice = true }, rel)
			refs[e.n] = rell
			z += 1
			if t == "slider" then
				local perilla = imagen(p, "slider_perilla", z + 1)
				local function rectPerilla(v)
					return { r[1] + r[3] * v - 20, r[2] + r[4] / 2 - 20, 40, 40 }
				end
				local itemP = { obj = perilla, a = e.a, r = rectPerilla(e.value), pad = 0, extra = { relativo = rel } }
				table.insert(motor.items, itemP)
				local itemR
				for _, it in ipairs(motor.items) do
					if it.obj == rell then
						itemR = it
					end
				end
				local hit = Instance.new("TextButton")
				hit.Text = ""
				hit.BackgroundTransparency = 1
				hit.ZIndex = z + 50
				hit.Parent = p
				poner(hit, e, zona(r), 0, nil, rel)
				local arrastrando = false
				local function aplicar(px)
					local v = math.clamp((px - pista.AbsolutePosition.X) / pista.AbsoluteSize.X, 0, 1)
					itemP.r = rectPerilla(v)
					itemR.r = { r[1], r[2], math.max(r[4], r[3] * v), r[4] }
					motor:relayout()
					local f = manejadores[e.id]
					if f then
						f(v)
					end
				end
				hit.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
						arrastrando = true
						aplicar(inp.Position.X)
					end
				end)
				UserInputService.InputChanged:Connect(function(inp)
					if arrastrando and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
						aplicar(inp.Position.X)
					end
				end)
				UserInputService.InputEnded:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
						arrastrando = false
					end
				end)
				z += 2
			end
		elseif t == "toggle" then
			local valor = e.value
			local pista = imagen(p, valor and "toggle_pista_on" or "toggle_pista_off", z)
			poner(pista, e, r, 4, { slice = true }, rel)
			local perilla = imagen(p, "toggle_perilla", z + 1)
			local kk = r[4] - 12
			local itemP = { obj = perilla, a = e.a, r = { valor and (r[1] + r[3] - 6 - kk) or (r[1] + 6), r[2] + 6, kk, kk }, pad = 6, extra = { relativo = rel } }
			table.insert(motor.items, itemP)
			local hit = Instance.new("TextButton")
			hit.Name = e.n
			hit.Text = ""
			hit.BackgroundTransparency = 1
			hit.ZIndex = z + 50
			hit.Parent = p
			poner(hit, e, zona(r), 0, nil, rel)
			refs[e.n] = hit
			hit.Activated:Connect(function()
				valor = not valor
				pista.Image = asset(valor and "toggle_pista_on" or "toggle_pista_off")
				itemP.r = { valor and (r[1] + r[3] - 6 - kk) or (r[1] + 6), r[2] + 6, kk, kk }
				motor:relayout()
				local f = manejadores[e.id]
				if f then
					f(valor)
				end
			end)
			z += 2
		elseif t == "input" then
			local tb = Instance.new("TextBox")
			tb.Name = e.n
			tb.BackgroundTransparency = 1
			tb.Text = ""
			tb.PlaceholderText = e.placeholder
			tb.PlaceholderColor3 = C.COLORES.texto_3
			tb.TextColor3 = color(e.color)
			tb.FontFace = C.FUENTES.texto
			tb.TextXAlignment = Enum.TextXAlignment.Left
			tb.ClearTextOnFocus = false
			tb.ZIndex = z + 50
			tb.Parent = p
			poner(tb, e, r, 0, { texto = C.TIPOS[e.style].tamano }, rel)
			refs[e.n] = tb
			local campo = refs.Codigo -- borde dorado al enfocar
			tb.Focused:Connect(function()
				if campo then
					campo.Image = asset("campo_texto_enfocado")
				end
			end)
			tb.FocusLost:Connect(function()
				if campo then
					campo.Image = asset("campo_texto")
				end
			end)
		elseif t == "velo" then
			local f = Instance.new("Frame")
			f.Name = e.n
			f.BackgroundColor3 = Color3.new(0, 0, 0)
			f.BackgroundTransparency = 0.35
			f.Active = true
			f.ZIndex = z
			f.Size = UDim2.fromScale(1, 1)
			f.Parent = p
			refs[e.n] = f
		elseif t == "foto" then
			local f = Instance.new("ImageLabel")
			f.Name = e.n
			f.BackgroundColor3 = C.COLORES.fondo
			f.Image = asset(e.file)
			f.ScaleType = Enum.ScaleType.Crop
			f.ZIndex = z
			f.Parent = p
			local esquina = Instance.new("UICorner")
			esquina.CornerRadius = UDim.new(0, 12)
			esquina.Parent = f
			poner(f, e, r, 0, nil, rel)
			refs[e.n] = f
		end
	end
	if scroll then
		for _, it in ipairs(motor.items) do
			if it.obj == scroll then
				it.extra.lienzo = lienzoMax
			end
		end
	end
	gui.Parent = padre or Players.LocalPlayer:WaitForChild("PlayerGui")
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() motor:relayout() end)
	motor:relayout()
	local api = { gui = gui, refs = refs, motor = motor }
	function api.destruir()
		gui:Destroy()
	end
	return api
end

---------------------------------------------------------------- superposiciones
-- Diálogo de confirmación (Cancelar = secundario, Borrar = destructivo)
function UIKit.confirmar(titulo, texto, alAceptar)
	C.PANTALLAS.__dialogo = C.DIALOGO_BORRAR
	local ui
	ui = UIKit.construir("__dialogo", {
		Cancelar = function() ui.destruir() end,
		ConfirmarBorrar = function()
			ui.destruir()
			alAceptar()
		end,
	})
	ui.gui.DisplayOrder = 50
	ui.refs.DialogoTitulo.Text = titulo
	ui.refs.DialogoTexto.Text = texto
	return ui
end

-- Menú flotante: opciones = { {texto, icono, color, fn}, ... }. Se cierra al tocar fuera.
function UIKit.menuOpciones(boton, opciones)
	local base = C.MENU_OPCIONES
	local plantilla = {}
	local fondo = { n = "Cerrar", t = "btn", a = "FULL", r = { 0, 0, 1920, 1080 }, text = "", style = "pie", color = "texto_1", id = "CerrarMenu" }
	table.insert(plantilla, fondo)
	table.insert(plantilla, base[1]) -- panel
	local man = {}
	local ui
	man.CerrarMenu = function() ui.destruir() end
	for i, op in ipairs(opciones) do
		local y = base[1].r[2] + 16 + (i - 1) * 64
		table.insert(plantilla, { n = "Op" .. i, t = "btn", a = "C", r = { base[1].r[1] + 8, y, 344, 64 }, text = op[1], icon = op[2], color = op[3] or "texto_1", icon_tint = op[3] or "texto_1", style = "cuerpo", layout = "left", id = "Op" .. i })
		man["Op" .. i] = function()
			ui.destruir()
			op[4]()
		end
	end
	plantilla[2] = table.clone(base[1])
	plantilla[2].r = { base[1].r[1], base[1].r[2], 360, 16 * 2 + 64 * #opciones }
	C.PANTALLAS.__menu = plantilla
	ui = UIKit.construir("__menu", man)
	ui.gui.DisplayOrder = 40
	-- mover el panel junto al botón ⋯ (debajo y alineado a su derecha)
	local abs = boton.AbsolutePosition + boton.AbsoluteSize
	local k = ui.motor.k
	local dx = (abs.X - ui.refs.Op1.AbsolutePosition.X) - 352 * k
	local dy = (abs.Y - ui.refs.Op1.AbsolutePosition.Y) + 24 * k
	for _, it in ipairs(ui.motor.items) do
		if it.a ~= "FULL" then
			it.r = { it.r[1] + dx / k, it.r[2] + dy / k, it.r[3], it.r[4] }
		end
	end
	ui.motor:relayout()
	return ui
end

return UIKit
