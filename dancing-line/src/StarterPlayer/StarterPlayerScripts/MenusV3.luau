--[[
	MenusV3 (16/11/2026): los menús del paquete ui-juego-v3 del dueño (el
	diseño de Grok: Niveles con el diorama en un escenario y postales,
	Récords con podio, Comunidad con vitrinas, Editor con el banco y los
	planos, Perfil como sala de trofeos), con NUESTROS datos y nuestras
	acciones. Se construye con UIv3/Kit3Juego y UIv3/JuegoConfig
	(C.Pantallas, C.Capas).

	Va ENCIMA del menú de siempre (Home), que sigue debajo con todo lo que
	estas pantallas no tienen (el mapa de las Pistas, abrir un código,
	enviar a revisión, calibrar, modo oscuro...): los chips "Pistas",
	"Abrir un código", "Ver todos" y "Más ajustes" cierran esto y dejan el
	de siempre en esa pestaña.

	Datos reales y nada inventado: el podio solo tiene el récord que guarda
	el servidor (el mejor de cada nivel); los otros dos puestos quedan "—".

	MenusV3.build(deps) -> api { open(tab), close(), isOpen(), gui }
	tab: "niveles" | "records" | "comunidad" | "perfil" | "editor"
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local V3 = Modules:WaitForChild("UIv3")

local MenusV3 = {}

local TAB_TO = { niveles = "Niveles", records = "Records", comunidad = "Comunidad", perfil = "Perfil", editor = "Editor" }
local TO_TAB = { Niveles = "niveles", Records = "records", Comunidad = "comunidad", Perfil = "perfil", Editor = "editor" }
-- los botones de la barra, por su id en el config
local TAB_IDS = { Tab_Niveles = "niveles", ["Tab_Récords"] = "records", Tab_Comunidad = "comunidad", Tab_Perfil = "perfil", Tab_Editor = "editor" }
-- las 4 postales y los 3 planos que dibuja el config (huecos fijos)
local POSTALES = { "Postal_PrimeraLuz", "Postal_RutaAmbar", "Postal_SendaEscarcha", "Postal_LaFragua" }
local PLANOS = { "n1", "n2", "n3" }
local PASO_PLANO = 330

local function textos(o)
	local out = {}
	if not o then
		return out
	end
	for _, d in ipairs(o:GetDescendants()) do
		if d:IsA("TextLabel") then
			table.insert(out, d)
		end
	end
	return out
end

local function cambiarTexto(root, viejo, nuevo)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text == viejo then
			d.Text = nuevo
			return d
		end
	end
	return nil
end

local function mayus(t)
	t = string.upper(tostring(t or ""))
	for a, b in pairs({ ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü" }) do
		t = t:gsub(a, b)
	end
	return t
end

local function miles(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^ ", ""))
end

-- el diorama que mejor le va a un nivel (los cuatro del paquete)
local DIORAMAS = { "arte_diorama_primavera", "arte_diorama_ambar", "arte_diorama_escarcha", "arte_diorama_fragua" }
local function esDiorama(C, img)
	for _, k in ipairs(DIORAMAS) do
		if C.Imagenes[k] == img then
			return true
		end
	end
	return false
end

local function dioramaDe(lvl)
	local theme = tostring(lvl.theme or "")
	local world = tostring(lvl.world or "")
	if theme == "fragua" or world == "volcan" then
		return "arte_diorama_fragua"
	elseif world == "desierto" or theme == "ambar" then
		return "arte_diorama_ambar"
	elseif world == "nieve" or world == "invierno" or theme == "escarcha" then
		return "arte_diorama_escarcha"
	end
	return "arte_diorama_primavera"
end

function MenusV3.build(deps)
	local K = require(V3:WaitForChild("Kit3Juego"))
	local C = require(V3:WaitForChild("JuegoConfig"))
	local Chart = deps.Chart
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "MenusV3"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 10
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local fondo = Instance.new("Frame")
	fondo.Name = "Fondo"
	-- (16/11/2026) base marrón cálida (no negra) y la pared de tablones entera
	fondo.BackgroundColor3 = Color3.fromRGB(46, 31, 21)
	fondo.BorderSizePixel = 0
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.Parent = gui
	local function capaFondo(nombre, pieza, z, alfa)
		local o = Instance.new("ImageLabel")
		o.Name = nombre
		o.BackgroundTransparency = 1
		o.Size = UDim2.fromScale(1, 1)
		o.Image = C.Imagenes[pieza] or ""
		local p = C.Piezas[pieza]
		if p and p.tipo == "Tile" then
			o.ScaleType = Enum.ScaleType.Tile
			o.TileSize = UDim2.fromOffset(p.w, p.h)
		else
			o.ScaleType = Enum.ScaleType.Stretch
		end
		o.ImageTransparency = 1 - alfa
		o.ZIndex = z
		o.Parent = fondo
		return o
	end
	capaFondo("Pared", "pared", 1, 1)
	-- la viñeta de Grok, más suave: oscurece los bordes sin apagar la madera
	capaFondo("Velo", "velo", 2, 0.55)
	local viga = capaFondo("Viga", "viga", 3, 1)
	viga.ScaleType = Enum.ScaleType.Tile
	viga.TileSize = UDim2.fromOffset(C.Piezas.viga and C.Piezas.viga.w or 512, 56)

	K.usar(C)
	local marco, escala = K.marcoEscalado(gui, "Marco")
	local function ajustarViga()
		viga.Size = UDim2.new(1, 0, 0, 56 * escala.Scale)
	end
	escala:GetPropertyChangedSignal("Scale"):Connect(ajustarViga)
	ajustarViga()
	local capa = Instance.new("Frame")
	capa.Name = "Pantalla"
	capa.BackgroundTransparency = 1
	capa.Size = UDim2.fromScale(1, 1)
	capa.Parent = marco
	local encima = Instance.new("Frame")
	encima.Name = "Encima"
	encima.BackgroundTransparency = 1
	encima.Size = UDim2.fromScale(1, 1)
	encima.ZIndex = 10
	encima.Parent = marco

	-- un aviso corto (el código para compartir, "borrado"...)
	local aviso = Instance.new("TextLabel")
	aviso.Name = "Aviso"
	aviso.AnchorPoint = Vector2.new(0.5, 0)
	aviso.Position = UDim2.fromOffset(960, 150)
	aviso.Size = UDim2.fromOffset(900, 64)
	aviso.BackgroundColor3 = Color3.fromRGB(42, 29, 21)
	aviso.BackgroundTransparency = 0.08
	aviso.TextColor3 = Color3.fromRGB(244, 230, 204)
	aviso.Font = Enum.Font.FredokaOne
	aviso.TextSize = 30
	aviso.TextWrapped = true
	aviso.Visible = false
	aviso.ZIndex = 60
	aviso.Parent = marco
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 18)
		c.Parent = aviso
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(226, 176, 74)
		s.Thickness = 2
		s.Parent = aviso
	end
	local avisoN = 0
	local function avisar(t, segundos)
		avisoN += 1
		local yo = avisoN
		aviso.Text = t
		aviso.Visible = true
		task.delay(segundos or 3.5, function()
			if avisoN == yo then
				aviso.Visible = false
			end
		end)
	end

	--[[
		(16/11/2026) NUESTRAS ISLAS DINÁMICAS en el escenario de Niveles (el
		dueño: "que esté todo el modelo de Grok, pero con nuestras islas"):
		un visor fuera de la página (no se rehace al cambiar de pestaña)
		donde LevelSelect.buildDiorama arma la isla del nivel (su portada si
		la tiene) y la cámara gira despacio, como en el menú de antes.
	]]
	local LevelSelect = require(script.Parent:WaitForChild("LevelSelect"))
	local RunService = game:GetService("RunService")
	local isla = Instance.new("ViewportFrame")
	isla.Name = "Isla"
	isla.BackgroundTransparency = 1
	-- (proporción de las portadas, 632x354; centrada sobre la tarima)
	isla.Position = UDim2.fromOffset(290, 300)
	isla.Size = UDim2.fromOffset(620, 348)
	isla.ZIndex = 2
	isla.Visible = false
	isla.Parent = marco
	local islaCam = Instance.new("Camera")
	islaCam.FieldOfView = 32
	islaCam.Parent = isla
	isla.CurrentCamera = islaCam
	local islaCentro, islaRadio, islaPortada = Vector3.zero, 60, nil
	local function construirIsla(id)
		if isla:GetAttribute("Nivel") == id then
			return
		end
		isla:SetAttribute("Nivel", id)
		local ok, c, r, info = pcall(LevelSelect.buildDiorama, isla, id)
		if ok then
			islaCentro, islaRadio, islaPortada = c or Vector3.zero, r or 60, info
		end
		if islaPortada then
			isla.Ambient = Color3.fromRGB(178, 170, 178)
			isla.LightColor = Color3.fromRGB(255, 244, 228)
			isla.LightDirection = Vector3.new(-0.7, -1.2, 0.4)
		else
			isla.Ambient = Color3.fromRGB(150, 146, 150)
			isla.LightColor = Color3.fromRGB(255, 240, 220)
			isla.LightDirection = Vector3.new(-1, -1.6, -0.5)
		end
	end
	RunService.RenderStepped:Connect(function()
		if not (gui.Enabled and isla.Visible) then
			return
		end
		if islaPortada then
			local yaw = (islaPortada.yaw or 0) + math.sin(os.clock() * 0.35) * 0.1
			local r = islaRadio * 2.4
			local eye = islaCentro + Vector3.new(math.cos(yaw) * r, r * 0.5, math.sin(yaw) * r)
			islaCam.CFrame = CFrame.lookAt(eye, islaCentro + Vector3.new(0, 3 + math.sin(os.clock() * 0.6) * 0.4, 0))
		else
			local angle = os.clock() * 0.18 + 0.6
			local r = islaRadio * 2.75
			local eye = islaCentro + Vector3.new(math.cos(angle) * r, r * 0.58, math.sin(angle) * r)
			islaCam.CFrame = CFrame.lookAt(eye, islaCentro + Vector3.new(0, 6, 0))
		end
	end)

	local blur = Instance.new("BlurEffect")
	blur.Name = "MenusV3Blur"
	blur.Size = 0
	blur.Enabled = false
	blur.Parent = Lighting

	local api = { gui = gui }
	local actual = nil
	local mapa = {}
	local pararLatido = function() end
	local pagina = 0 -- página de postales (de 4 en 4)
	local mostrar

	local function vaciar(f)
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
	end

	-- un chip pequeño (como los de Ajustes del Perfil) que hace `fn`
	local function chip(n, texto, icono, fn)
		-- (por debajo de los botones de Roblox, que tapan la esquina de arriba)
		local y = 210 + (n - 1) * 70
		local m = K.construir(capa, {
			{ t = "img", p = "hud_pildora", r = { 40, y, 280, 60 }, id = "Boton_Chip" .. n },
			{ t = "icono", p = icono, r = { 58, y + 14, 32, 32 }, col = "#C4AE90" },
			{ t = "txt", s = texto, r = { 96, y + 20, 200, 27 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		})
		K.alPulsar(m["Boton_Chip" .. n], fn)
	end

	-- dejar este y quedarse en el menú de siempre en esa pestaña
	local function alDeSiempre(tab)
		api.close(true)
		if deps.openOld then
			deps.openOld(tab)
		end
	end

	----------------------------------------------------------------
	-- NIVELES

	local function infoNivel(id, i)
		local lvl = Chart.getLevel(id)
		local entry = deps.progressOf(id)
		local total = 0
		for _, obj in ipairs((typeof(lvl.scene) == "table" and lvl.scene.objects) or {}) do
			if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a.Diamond == true then
				total += 1
			end
		end
		local seconds = deps.lengthOf(lvl)
		local pct = entry.done and 1 or math.clamp(entry.best or 0, 0, 1)
		local estado
		if entry.done and total > 0 and entry.diamonds >= total and (entry.crowns or 0) >= 3 then
			estado = "perfecto: todo recogido"
		elseif entry.done then
			estado = "Completado"
		elseif pct > 0 then
			estado = "Aún sin completar"
		else
			estado = "Sin jugar"
		end
		local d = tonumber(lvl.difficulty)
		if not d then
			local taps = lvl.solution and #lvl.solution or nil
			local perMinute = (seconds and taps) and taps / math.max(seconds / 60, 0.1) or nil
			d = not perMinute and 0 or perMinute < 40 and 1 or perMinute < 60 and 2 or perMinute < 85 and 3 or perMinute < 110 and 4 or 5
		end
		local world = deps.worldLabel(lvl.world or lvl.theme)
		local author = deps.authorOf(id)
		return {
			lvl = lvl,
			nombre = lvl.name or id,
			zona = author and ("COMUNIDAD · DE " .. mayus(author))
				or string.format("NIVEL %d%s", i, world and (" · " .. mayus(world)) or ""),
			desc = lvl.subtitle or "",
			dif = math.clamp(math.floor(d + 0.5), 0, 5),
			dur = seconds and string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60)) or "—",
			bpm = lvl.bpm and string.format("%d BPM", math.floor(lvl.bpm + 0.5)) or "—",
			diamantes = string.format("%d / %d", entry.diamonds or 0, total),
			coronas = entry.crowns or 0,
			estado = estado,
			hecho = entry.done == true,
			pct = math.floor(pct * 100 + 0.5),
			arte = dioramaDe(lvl),
		}
	end

	local function pintarNivel()
		local list = deps.levels()
		local sel = deps.index()
		local id = list[sel]
		if not id then
			return
		end
		local info = infoNivel(id, sel)
		local function poner(k, v)
			local o = mapa[k]
			if o and o:IsA("TextLabel") then
				o.Text = v
			end
		end
		poner("Nivel_Zona", info.zona)
		poner("Nivel_Nombre", info.nombre)
		poner("Nivel_Desc", info.desc)
		poner("Nivel_Duración", info.dur)
		poner("Nivel_Ritmo", info.bpm)
		poner("Nivel_Coronas", info.diamantes)
		-- la imagen de Grok se esconde: va nuestra isla dinámica
		if mapa.Diorama then
			mapa.Diorama.Visible = false
		end
		construirIsla(id)
		-- lo que en la maqueta eran textos fijos
		for _, t in ipairs(textos(capa)) do
			if t:GetAttribute("V3") == "estado" or t.Text == "coronas · perfecto: todo recogido" then
				t:SetAttribute("V3", "estado")
				t.Text = string.format("diamantes · %d/3 coronas · %s", info.coronas, info.estado)
				t.TextColor3 = info.hecho and Color3.fromRGB(94, 154, 75) or Color3.fromRGB(196, 174, 144)
			elseif t:GetAttribute("V3") == "pct" or t.Text == "100 %" then
				t:SetAttribute("V3", "pct")
				t.Text = string.format("%d %%", info.pct)
			end
		end
		-- estrellas de dificultad, en el orden en que se dibujaron
		local n = 0
		for _, o in ipairs(capa:GetChildren()) do
			if o:IsA("ImageLabel") and (o.Image == C.Imagenes.ic_estrella or o.Image == C.Imagenes.ic_estrella_vacia) then
				n += 1
				local on = n <= info.dif
				o.Image = on and C.Imagenes.ic_estrella or C.Imagenes.ic_estrella_vacia
				o.ImageColor3 = on and Color3.fromRGB(226, 176, 74) or Color3.fromRGB(140, 120, 100)
			end
		end
		-- el récord
		local run = deps.bestRun(id, function()
			if actual == "Niveles" then
				pintarNivel()
			end
		end)
		local quien = run and tostring(run.name or "") or ""
		if #quien > 12 then
			quien = string.sub(quien, 1, 11) .. "…"
		end
		poner("Nivel_Record", run and string.format("Récord: %s · precisión %.0f ms", quien, (run.accuracy or 0) * 1000)
			or (run == false and "Sin récord: ¿serás el primero?" or "Récord: …"))
		poner("Guias_Valor", deps.guideOn() and "Guías: sí" or "Guías: no")
		-- bloqueado (una Pista cerrada): JUGAR lleva al de siempre, que lo explica
		local locked = deps.locked and deps.locked(id)
		for _, t in ipairs(textos(mapa.Boton_Jugar)) do
			if t.Text == "JUGAR" or t.Text == "CERRADO" then
				t.Text = locked and "CERRADO" or "JUGAR"
			end
		end
		-- las postales de esta página
		for k, pid in ipairs(POSTALES) do
			local p = mapa[pid]
			local idx = pagina * 4 + k
			local lid = list[idx]
			if p then
				p.Visible = lid ~= nil
				if lid then
					local li = infoNivel(lid, idx)
					local t = textos(p)
					if t[1] then t[1].Text = string.format("%02d", idx) end
					if t[2] then t[2].Text = li.nombre end
					if t[3] then
						t[3].Text = li.hecho and "Completado" or (li.pct > 0 and string.format("%d %%", li.pct) or "Nuevo")
					end
					for _, d in ipairs(p:GetDescendants()) do
						if d:IsA("ImageLabel") then
							if d.Image == C.Imagenes.postal or d.Image == C.Imagenes.postal_sel then
								d.Image = C.Imagenes[idx == sel and "postal_sel" or "postal"] or d.Image
							elseif d.Image == C.Imagenes.ic_check then
								d.Visible = li.hecho
							elseif esDiorama(C, d.Image) then
								d.Image = C.Imagenes[li.arte] or d.Image
							end
						end
					end
					local s = p:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
					s.Parent = p
					K.tween(s, "pop", { Scale = idx == sel and 1.06 or 1 })
				end
			end
		end
		if mapa.Boton_PaginaAnterior then
			mapa.Boton_PaginaAnterior.Visible = pagina > 0
		end
		if mapa.Boton_PaginaSiguiente then
			mapa.Boton_PaginaSiguiente.Visible = (pagina + 1) * 4 < #list
		end
	end

	----------------------------------------------------------------
	-- RÉCORDS

	local function pintarRecords()
		local list = deps.levels()
		local sel = deps.index()
		local id = list[sel]
		if not id then
			return
		end
		local info = infoNivel(id, sel)
		local postal = mapa.Postal_Records
		if postal then
			for _, d in ipairs(postal:GetDescendants()) do
				if d:IsA("TextLabel") then
					d.Text = info.nombre
				elseif d:IsA("ImageLabel") and esDiorama(C, d.Image) then
					d.Image = C.Imagenes[info.arte] or d.Image
				end
			end
		end
		local run = deps.bestRun(id, function()
			if actual == "Records" then
				mostrar("Records", true)
			end
		end)
		for i = 1, 3 do
			local placa = mapa["Placa_" .. i]
			local t = textos(placa)
			local mine = i == 1 and run
			if t[1] then t[1].Text = mine and run.name or "—" end
			if t[2] then t[2].Text = mine and string.format("%.0f ms", (run.accuracy or 0) * 1000) or "" end
			if i > 1 and mapa["Medalla_" .. i] then
				mapa["Medalla_" .. i].ImageTransparency = 0.6
			end
		end
		-- TU MEJOR: tu precisión si el récord es tuyo; si no, hasta dónde llegaste
		local entry = deps.progressOf(id)
		local yo = run and run.userId == player.UserId
		for _, t in ipairs(textos(capa)) do
			if t.Text:match("^%d+ ms$") and not t:IsDescendantOf(mapa.Placa_1 or capa) and t:GetAttribute("V3") == nil and not (t.Parent and t.Parent.Name:find("Placa")) then
				t:SetAttribute("V3", "mejor")
			end
			local tag = t:GetAttribute("V3")
			if tag == "mejor" then
				t.Text = yo and string.format("%.0f ms", run.accuracy * 1000) or string.format("%d %%", entry.done and 100 or math.floor((entry.best or 0) * 100 + 0.5))
			elseif tag == "mejorTxt" or t.Text:find("^#1 en ") then
				t:SetAttribute("V3", "mejorTxt")
				t.Text = yo and ("#1 en " .. info.nombre) or ("Tu mejor avance en " .. info.nombre)
			elseif tag == "mejorSub" or t.Text == "precisión media de tus giros" then
				t:SetAttribute("V3", "mejorSub")
				t.Text = yo and "precisión media de tus giros" or (entry.done and "completado" or "lo más lejos que llegaste")
			end
		end
	end

	----------------------------------------------------------------
	-- EDITOR

	local enviarRevision, abrirCodigo -- (más abajo)
	local planos = {} -- entradas de los 3 planos que se ven
	local todos = {}

	local function cargar(entry)
		local ok, data = pcall(function()
			return deps.remotes.load:InvokeServer(entry.id)
		end)
		if not ok or typeof(data) ~= "table" then
			avisar("No se pudo cargar el nivel.")
			return nil
		end
		return data
	end

	local function confirmarBorrar(entry)
		vaciar(encima)
		local m, anims = K.construir(encima, C.Capas.ConfirmarBorrar)
		K.entrada(anims)
		for _, d in ipairs(encima:GetDescendants()) do
			if d:IsA("TextLabel") and string.find(d.Text, "Borrar «", 1, true) then
				d.Text = "¿Borrar «" .. entry.name .. "»?"
			end
		end
		K.alPulsar(m.Accion_Cancelar, function()
			vaciar(encima)
		end)
		K.alPulsar(m.Accion_Borrar, function()
			vaciar(encima)
			local ok, result = pcall(function()
				return deps.remotes.delete:InvokeServer(entry.id)
			end)
			if ok and typeof(result) == "table" and result.ok then
				avisar("Borrado: " .. entry.name)
				if deps.onOfficialsChanged then
					deps.onOfficialsChanged()
				end
			else
				avisar("No se pudo borrar.")
			end
			mostrar("Editor", true)
		end)
	end

	local function pulsable(o)
		if o and o:IsA("TextLabel") and not o:FindFirstChild("Pulsar") then
			local b = Instance.new("TextButton")
			b.Name = "Pulsar"
			b.BackgroundTransparency = 1
			b.Text = ""
			b.Size = UDim2.fromScale(1, 1)
			b.Parent = o
		end
		return o
	end

	-- un tablón de Grok con filas que se pueden tocar (y "tocar fuera" cierra)
	local function tablonFilas(x, y, titulo, filas)
		vaciar(encima)
		local alto = 90 + #filas * 58
		local elems = {
			{ t = "img", p = "tablon", r = { x, y, 400, alto } },
			{ t = "txt", s = titulo, r = { x + 30, y + 28, 340, 30 }, tam = 26, fuente = "titulo", col = "#E2B04A", alin = "izq" },
		}
		for k, f in ipairs(filas) do
			table.insert(elems, { t = "txt", s = f.texto, r = { x + 40, y + 70 + (k - 1) * 58, 320, 30 }, tam = 24, fuente = "texto", col = f.color or "#F4E6CC", alin = "izq", id = "Fila_" .. k })
		end
		local fuera = Instance.new("TextButton")
		fuera.BackgroundTransparency = 1
		fuera.Text = ""
		fuera.Size = UDim2.fromScale(1, 1)
		fuera.ZIndex = 0
		fuera.Parent = encima
		fuera.Activated:Connect(function()
			vaciar(encima)
		end)
		local m, anims = K.construir(encima, elems)
		K.entrada(anims)
		for k, f in ipairs(filas) do
			K.alPulsar(pulsable(m["Fila_" .. k]), function()
				vaciar(encima)
				f.fn()
			end)
		end
		return m
	end

	-- LAS PISTAS (Niveles): elegir de qué Pista son las postales, y si la
	-- del nivel está cerrada, abrirla (notas o Fast Pass), sin el menú de antes
	local Pistas = nil
	pcall(function()
		Pistas = require(Modules:WaitForChild("Pistas"))
	end)
	local function elegirPista()
		if not (Pistas and deps.setPista) then
			alDeSiempre("niveles")
			return
		end
		local filas = {}
		for _, p in ipairs(Pistas.LIST) do
			local open = deps.pistaOpen and deps.pistaOpen(p.id)
			local ready = Pistas.ready and Pistas.ready(p)
			local estado = (not ready) and " · pronto" or ((not open) and " · cerrada" or "")
			local actualP = deps.pista and deps.pista() == p.id
			table.insert(filas, {
				texto = string.format("%d · %s%s", p.n, p.name, estado),
				color = actualP and "#E2B04A" or ((ready and open) and "#F4E6CC" or "#9C8C7C"),
				fn = function()
					deps.setPista(p.id)
					pagina = 0
					mostrar("Niveles", true)
				end,
			})
		end
		table.insert(filas, { texto = "Todos los niveles", color = (deps.pista and deps.pista()) and "#F4E6CC" or "#E2B04A", fn = function()
			deps.setPista(nil)
			pagina = 0
			mostrar("Niveles", true)
		end })
		tablonFilas(40, 280, "Las Pistas", filas)
	end
	local function pistaCerrada(id)
		local p = Pistas and (Pistas.pistaOfLevel(id or "") or (deps.pista and deps.pista() and Pistas.byId(deps.pista())))
		if not p then
			alDeSiempre("niveles")
			return
		end
		local _, why = deps.pistaOpen(p.id)
		local filas = {
			{ texto = string.format("Abrir con %d notas", Pistas.NOTES_PRICE or 4000), fn = function()
				local result = deps.buyPista and deps.buyPista(p.id)
				if result and result.ok then
					avisar("¡Abierta! Ya puedes jugar sus niveles.", 4)
					mostrar("Niveles", true)
				else
					avisar((result and result.why) or "No se pudo abrir.", 4)
				end
			end },
			{ texto = "Fast Pass (Robux)", color = "#9BD08A", fn = function()
				if not (deps.fastPass and deps.fastPass("siguiente")) then
					avisar("El Fast Pass llega muy pronto.", 4)
				end
			end },
		}
		-- (18/11/2026) LOS CUBOS: un intento de este nivel sin abrir la Pista
		if deps.useCube and id then
			local n = deps.cubes and deps.cubes() or 0
			table.insert(filas, 1, { texto = string.format("Probar con un cubo (tienes %d)", n), color = "#E2B04A", fn = function()
				local result = deps.useCube(id)
				if result and result.ok then
					avisar(result.how == "abierta" and "¡A jugar!" or "Un intento con tu cubo: ¡suerte!", 3)
					deps.play()
				else
					avisar((result and result.why) or "No se pudo.", 4)
				end
			end })
			table.insert(filas, 2, { texto = string.format("Comprar un cubo (%d notas)", deps.cubePrice and deps.cubePrice() or 300), fn = function()
				local result = deps.buyCube and deps.buyCube()
				if result and result.ok then
					avisar(string.format("Cubo comprado: tienes %d.", result.cubes or 0), 4)
					pistaCerrada(id)
				else
					avisar((result and result.why) or "No se pudo.", 4)
				end
			end })
		end
		tablonFilas(1080, 300, why and (tostring(why)) or (p.name .. ": cerrada"), filas)
	end

	-- ENVIAR A REVISIÓN (los jugadores): la dificultad que crees que tiene
	local Submissions = nil
	pcall(function()
		Submissions = require(Modules:WaitForChild("Submissions"))
	end)
	enviarRevision = function(entry)
		if not (Submissions and deps.remotes.submit) then
			alDeSiempre("editor")
			return
		end
		local pending = entry.review and entry.review.status == "pending"
		local function send(difficulty)
			avisar(difficulty == "cancel" and "Retirando…" or ("Enviando " .. tostring(entry.name) .. "…"), 10)
			local ok, result = pcall(function()
				return deps.remotes.submit:InvokeServer(entry.id, difficulty)
			end)
			if ok and typeof(result) == "table" and result.ok then
				avisar(difficulty == "cancel" and "Retirado de la revisión." or "¡Enviado! El dueño lo jugará y te dirá qué le parece.", 5)
				mostrar("Editor", true)
			else
				avisar((ok and typeof(result) == "table" and result.error) or "No se pudo enviar.", 5)
			end
		end
		local filas = {}
		for _, d in ipairs(Submissions.DIFFICULTIES) do
			table.insert(filas, { texto = d.text, fn = function()
				send(d.id)
			end })
		end
		if pending then
			table.insert(filas, { texto = "Retirar de la revisión", color = "#E2504F", fn = function()
				send("cancel")
			end })
		end
		tablonFilas(1000, 300, pending and "En revisión: ¿cambiar?" or "¿Qué dificultad tiene?", filas)
	end

	-- ABRIR UN CÓDIGO (Comunidad): la caja para escribirlo y el botón dorado
	abrirCodigo = function()
		vaciar(encima)
		local fuera = Instance.new("TextButton")
		fuera.BackgroundTransparency = 1
		fuera.Text = ""
		fuera.Size = UDim2.fromScale(1, 1)
		fuera.ZIndex = 0
		fuera.Parent = encima
		fuera.Activated:Connect(function()
			vaciar(encima)
		end)
		local m, anims = K.construir(encima, {
			{ t = "img", p = "tablon", r = { 40, 280, 460, 300 } },
			{ t = "txt", s = "Abrir un código", r = { 75, 310, 380, 32 }, tam = 28, fuente = "titulo", col = "#E2B04A", alin = "izq" },
			{ t = "txt", s = "Te llega una copia del nivel para tu Editor", r = { 75, 350, 390, 26 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "izq" },
			{ t = "img", p = "boton_primario", r = { 150, 480, 240, 76 }, id = "Boton_AbrirCodigo" },
			{ t = "txt", s = "Abrir", r = { 215, 497, 110, 40 }, tam = 36, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		})
		K.entrada(anims)
		local caja = Instance.new("TextBox")
		caja.Name = "Codigo"
		caja.PlaceholderText = "ABC-123"
		caja.Text = ""
		caja.ClearTextOnFocus = false
		caja.Font = Enum.Font.FredokaOne
		caja.TextSize = 34
		caja.TextColor3 = Color3.fromRGB(42, 29, 21)
		caja.PlaceholderColor3 = Color3.fromRGB(140, 120, 100)
		caja.BackgroundColor3 = Color3.fromRGB(244, 230, 204)
		caja.Position = UDim2.fromOffset(80, 395)
		caja.Size = UDim2.fromOffset(380, 64)
		caja.ZIndex = 300
		caja.Parent = encima
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 14)
		c.Parent = caja
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(226, 176, 74)
		s.Thickness = 2
		s.Parent = caja
		K.alPulsar(m.Boton_AbrirCodigo, function()
			local code = deps.ShareCode.normalize(caja.Text)
			if not code then
				avisar("Escribe un código de 6 letras y números (sin O ni I).", 4)
				return
			end
			avisar("Buscando " .. deps.ShareCode.pretty(code) .. "…", 10)
			local ok, result = pcall(function()
				return deps.remotes.import:InvokeServer(code)
			end)
			if ok and typeof(result) == "table" and result.ok then
				vaciar(encima)
				avisar("Listo: " .. tostring(result.name or "el nivel") .. " está en tu Editor.", 5)
			else
				avisar((ok and typeof(result) == "table" and result.error) or "No se pudo abrir el código.", 5)
			end
		end)
	end

	local function menuOpciones(i, entry)
		vaciar(encima)
		local m = K.construir(encima, C.Capas.EditorOpciones)
		local menu = m.Menu_Opciones
		if menu then
			menu.Position += UDim2.fromOffset((i - 2) * PASO_PLANO, 0)
		end
		local fuera = Instance.new("TextButton")
		fuera.BackgroundTransparency = 1
		fuera.Text = ""
		fuera.Size = UDim2.fromScale(1, 1)
		fuera.ZIndex = 0
		fuera.Parent = encima
		fuera.Activated:Connect(function()
			vaciar(encima)
		end)
		-- "Hacer oficial" es del dueño; los demás lo ENVÍAN a revisión (en el de siempre, con la dificultad)
		if m.Menu_Oficial then
			m.Menu_Oficial.Text = deps.canMarkOfficial and (entry.official and "Quitar oficial" or "Hacer oficial") or "Enviar a revisión"
		end
		K.alPulsar(pulsable(m.Menu_Oficial), function()
			vaciar(encima)
			if not deps.canMarkOfficial then
				enviarRevision(entry)
				return
			end
			local ok, result = pcall(function()
				return deps.remotes.official:InvokeServer(entry.id, not entry.official, nil)
			end)
			if ok and typeof(result) == "table" and result.ok then
				avisar(entry.official and "Quitado de oficiales." or "Ahora es oficial: sale en Niveles.")
				if deps.onOfficialsChanged then
					deps.onOfficialsChanged()
				end
				mostrar("Editor", true)
			else
				avisar((ok and typeof(result) == "table" and result.error) or "No se pudo cambiar.")
			end
		end)
		-- Roblox no deja copiar al portapapeles: se enseña el código
		if m.Menu_Copiar then
			m.Menu_Copiar.Text = "Ver código"
		end
		K.alPulsar(pulsable(m.Menu_Copiar), function()
			vaciar(encima)
			avisar("Creando el código…", 10)
			local ok, result = pcall(function()
				return deps.remotes.share:InvokeServer(entry.id)
			end)
			if ok and typeof(result) == "table" and result.ok then
				avisar("Código de " .. entry.name .. ":  " .. deps.ShareCode.pretty(result.code), 12)
			else
				avisar((ok and typeof(result) == "table" and result.error) or "No se pudo crear el código.")
			end
		end)
		K.alPulsar(pulsable(m.Menu_Borrar), function()
			confirmarBorrar(entry)
		end)
	end

	-- (16/11/2026) MÁS AJUSTES del Perfil, sin salir al menú de antes: el
	-- tablón de opciones de Grok (el mismo del ⋯ del Editor) con Calibrar
	-- ritmo (tu retraso de verdad), Modo oscuro y Ver el prólogo, y sus
	-- iconos del paquete v4.
	local ICONOS_V4 = nil
	pcall(function()
		ICONOS_V4 = require(Modules:WaitForChild("KitV4"):WaitForChild("IconosV4Config")).Imagenes
	end)
	local function menuAjustes()
		vaciar(encima)
		local m = K.construir(encima, C.Capas.EditorOpciones)
		local menu = m.Menu_Opciones
		if menu then
			menu.Position = UDim2.fromOffset(40, 420)
		end
		local fuera = Instance.new("TextButton")
		fuera.BackgroundTransparency = 1
		fuera.Text = ""
		fuera.Size = UDim2.fromScale(1, 1)
		fuera.ZIndex = 0
		fuera.Parent = encima
		fuera.Activated:Connect(function()
			vaciar(encima)
		end)
		local crema = Color3.fromRGB(244, 230, 204)
		local function textos3()
			if m.Menu_Oficial then
				m.Menu_Oficial.Text = string.format("Calibrar (%d ms)", deps.offsetMs and deps.offsetMs() or 0)
			end
			if m.Menu_Copiar then
				m.Menu_Copiar.Text = (deps.darkOn and deps.darkOn()) and "Modo oscuro: sí" or "Modo oscuro: no"
			end
			if m.Menu_Borrar then
				m.Menu_Borrar.Text = "Ver el prólogo"
				m.Menu_Borrar.TextColor3 = crema
			end
		end
		textos3()
		-- los iconos de cada fila, los del paquete v4
		local cambio = { [C.Imagenes.ic_estrella or ""] = "ic_calibrar", [C.Imagenes.ic_copiar or ""] = "ic_modo_oscuro", [C.Imagenes.ic_papelera or ""] = "ic_historia" }
		if menu and ICONOS_V4 then
			for _, d in ipairs(menu:GetDescendants()) do
				if d:IsA("ImageLabel") and cambio[d.Image] and ICONOS_V4[cambio[d.Image]] then
					d.Image = ICONOS_V4[cambio[d.Image]]
					d.ImageColor3 = crema
				end
			end
		end
		K.alPulsar(pulsable(m.Menu_Oficial), function()
			vaciar(encima)
			if deps.calibrate then
				deps.calibrate(gui)
			end
		end)
		K.alPulsar(pulsable(m.Menu_Copiar), function()
			if deps.toggleDark then
				deps.toggleDark()
			end
			textos3()
		end)
		K.alPulsar(pulsable(m.Menu_Borrar), function()
			vaciar(encima)
			if deps.story then
				deps.story()
			end
		end)
	end

	local function pintarEditor()
		for i, slot in ipairs(PLANOS) do
			local entry = planos[i]
			for _, pref in ipairs({ "Plano_", "Accion_Editar_", "Accion_Jugar_", "Accion_Mas_" }) do
				local o = mapa[pref .. slot]
				if o then
					o.Visible = entry ~= nil
				end
			end
			local plano = mapa["Plano_" .. slot]
			if plano and entry then
				local t = textos(plano)
				if t[1] then t[1].Text = entry.name or "Nivel" end
				if t[2] then
					t[2].Text = (entry.official and "OFICIAL · " or "") .. (entry.updated and os.date("%d/%m/%Y · %H:%M", entry.updated) or "")
				end
			end
		end
	end

	----------------------------------------------------------------
	-- PERFIL

	local function pintarPerfil()
		local p = deps.profile()
		for lab, v in pairs({ Logros = p.logros, Coronas = p.coronas, Diamantes = p.diamantes, Fama = p.fama }) do
			local t = textos(mapa["Dato_" .. lab])
			if t[1] then t[1].Text = tostring(v) end
		end
		local function poner(k, v)
			local o = mapa[k]
			if o and o:IsA("TextLabel") then
				o.Text = tostring(v)
			end
		end
		poner("Dato_Partidas", miles(p.partidas))
		poner("Dato_Completadas", miles(p.completadas))
		poner("Dato_Caídas", miles(p.caidas))
		poner("Dato_Notas ganadas", miles(p.notas))
		poner("Perfil_Titulo", p.titulo)
		poner("Perfil_Resumen", string.format("Niveles completados: %d de %d   ·   Racha del cofre: %d", p.hechos, p.total, p.racha))
		cambiarTexto(capa, "Atheus", player.DisplayName)
		local guia = cambiarTexto(capa, "Guía de giros: sí", deps.guideOn() and "Guía de giros: sí" or "Guía de giros: no")
		if guia then
			guia:SetAttribute("V3", "guia")
		end
		for _, t in ipairs(textos(capa)) do
			if t.Text:find("^Música") then
				t.Text = string.format("Música %d %%", math.floor(deps.music() * 100 + 0.5))
			end
		end
		-- tu avatar de verdad sobre el pedestal
		local av = mapa.Avatar
		if av and av:IsA("ImageLabel") then
			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420)
				end)
				if ok and img and av.Parent then
					av.Image = img
					av.ScaleType = Enum.ScaleType.Fit
					-- la foto es cuadrada: más grande y con los pies sobre el pedestal
					if not av:GetAttribute("V3Ajustado") then
						av:SetAttribute("V3Ajustado", true)
						local bottom = av.Position.Y.Offset + av.Size.Y.Offset
						local cx = av.Position.X.Offset + av.Size.X.Offset / 2
						local lado = 420
						av.Size = UDim2.fromOffset(lado, lado)
						av.Position = UDim2.fromOffset(cx - lado / 2, bottom - lado + 70)
					end
				end
			end)
		end
	end

	----------------------------------------------------------------

	mostrar = function(nombre, sinEntrada)
		pararLatido()
		pararLatido = function() end
		vaciar(encima)
		local cambio = nombre ~= actual
		actual = nombre
		isla.Visible = nombre == "Niveles"
		gui.Enabled = true
		blur.Enabled = true
		K.tween(blur, "velo", { Size = 18 })
		vaciar(capa)
		local fuente = nombre
		if nombre == "Records" then
			local id = deps.levels()[deps.index()]
			local run = id and deps.bestRun(id, function()
				if actual == "Records" then
					mostrar("Records", true)
				end
			end)
			if not run then
				fuente = "RecordsVacio"
			end
		end
		local anims
		mapa, anims = K.construir(capa, C.Pantallas[fuente])
		if cambio and not sinEntrada then
			K.entrada(anims)
		end
		for id, tab in pairs(TAB_IDS) do
			local b = mapa[id]
			if b then
				if tab == "editor" and not deps.isEditor then
					b.Visible = false
				end
				K.alPulsar(b, function()
					if TAB_TO[tab] ~= actual then
						if deps.setTab then deps.setTab(tab) end
						mostrar(TAB_TO[tab])
					end
				end)
			end
		end
		K.alPulsar(mapa.Boton_Plaza, function()
			deps.plaza()
		end)

		if fuente == "RecordsVacio" then
			local id = deps.levels()[deps.index()]
			local nom = id and (Chart.getLevel(id).name or id) or ""
			cambiarTexto(capa, "La Fragua todavía", nom .. " todavía")
			for _, d in ipairs(capa:GetDescendants()) do
				if d:IsA("TextLabel") and d.Text == "Primera Luz" and d:FindFirstAncestor("Postal_Records") then
					d.Text = nom
				end
			end
		end
		if nombre == "Niveles" then
			local list = deps.levels()
			pagina = math.floor((math.max(deps.index(), 1) - 1) / 4)
			if #list > 4 then
				local m = K.construir(capa, {
					{ t = "img", p = "boton_disco", r = { 40, 838, 76, 76 }, id = "Boton_PaginaAnterior" },
					{ t = "icono", p = "ic_chevron_izq", r = { 60, 858, 36, 36 }, col = "#F4E6CC" },
					{ t = "img", p = "boton_disco", r = { 1024, 838, 76, 76 }, id = "Boton_PaginaSiguiente" },
					{ t = "icono", p = "ic_chevron_der", r = { 1044, 858, 36, 36 }, col = "#F4E6CC" },
				}, nil, mapa)
				K.alPulsar(m.Boton_PaginaAnterior, function()
					pagina = math.max(0, pagina - 1)
					pintarNivel()
				end)
				K.alPulsar(m.Boton_PaginaSiguiente, function()
					pagina += 1
					pintarNivel()
				end)
			end
			pintarNivel()
			for k, pid in ipairs(POSTALES) do
				K.alPulsar(mapa[pid], function()
					local idx = pagina * 4 + k
					if deps.levels()[idx] then
						deps.setIndex(idx)
						pintarNivel()
					end
				end)
			end
			K.alPulsar(mapa.Boton_Jugar, function()
				local id = deps.levels()[deps.index()]
				if id and deps.locked and deps.locked(id) then
					pistaCerrada(id)
					return
				end
				deps.play()
			end)
			K.alPulsar(mapa.Boton_Guias, function()
				deps.toggleGuide()
				pintarNivel()
			end)
			K.alPulsar(mapa.Boton_Linea, function()
				deps.openLine(gui)
			end)
			pararLatido = K.latido(mapa.Boton_Jugar)
			local pid = deps.pista and deps.pista()
			local pp = pid and Pistas and Pistas.byId(pid)
			chip(1, pp and pp.name or "Las Pistas", "ic_bandera", function()
				elegirPista()
			end)
		elseif nombre == "Records" then
			pintarRecords()
			local function mover(d)
				local n = #deps.levels()
				if n > 0 then
					deps.setIndex((deps.index() - 1 + d) % n + 1)
				end
				mostrar("Records", true)
			end
			K.alPulsar(mapa.Boton_NivelAnterior, function()
				mover(-1)
			end)
			K.alPulsar(mapa.Boton_NivelSiguiente, function()
				mover(1)
			end)
			K.alPulsar(mapa.Boton_Jugar, function()
				deps.play()
			end)
		elseif nombre == "Comunidad" then
			K.alPulsar(mapa.Boton_IrEditor, function()
				if deps.isEditor then
					if deps.setTab then deps.setTab("editor") end
					mostrar("Editor")
				end
			end)
			pararLatido = K.latido(mapa.Boton_IrEditor)
			chip(1, "Abrir un código", "ic_codigo", function()
				abrirCodigo()
			end)
		elseif nombre == "Editor" then
			planos = {}
			pintarEditor()
			K.alPulsar(mapa.Boton_CrearNivel, function()
				avisar("Guardando…")
				local ok, result = pcall(function()
					return deps.remotes.save:InvokeServer(nil, deps.LevelData.new(nil, { userId = player.UserId, name = player.DisplayName }))
				end)
				if ok and typeof(result) == "table" and result.ok then
					avisar("Nivel nuevo creado: tócalo en Editar.")
				else
					avisar((ok and typeof(result) == "table" and result.error) or "No se pudo guardar.")
				end
				mostrar("Editor", true)
			end)
			for i, slot in ipairs(PLANOS) do
				K.alPulsar(mapa["Accion_Editar_" .. slot], function()
					local entry = planos[i]
					local data = entry and cargar(entry)
					if data then
						api.close()
						deps.edit(entry.id, data)
					end
				end)
				K.alPulsar(mapa["Accion_Jugar_" .. slot], function()
					local entry = planos[i]
					local data = entry and cargar(entry)
					if data then
						api.close()
						deps.playEditor(entry.id, deps.LevelData.toLevel(data, entry.id))
					end
				end)
				K.alPulsar(mapa["Accion_Mas_" .. slot], function()
					if planos[i] then
						menuOpciones(i, planos[i])
					end
				end)
			end
			local yo = mapa
			task.spawn(function()
				local ok, list = pcall(function()
					return deps.remotes.list:InvokeServer()
				end)
				if mapa ~= yo then
					return
				end
				todos = (ok and typeof(list) == "table") and list or {}
				local orden = table.clone(todos)
				table.sort(orden, function(a, b)
					return (a.updated or 0) > (b.updated or 0)
				end)
				-- (16/11/2026) todos tus niveles, de 3 en 3 con flechas (sin
				-- salir al menú de antes)
				local paginaEd = 0
				local function ponerPagina()
					planos = { orden[paginaEd * 3 + 1], orden[paginaEd * 3 + 2], orden[paginaEd * 3 + 3] }
					pintarEditor()
					if mapa.Boton_EdAnterior then
						mapa.Boton_EdAnterior.Visible = paginaEd > 0
					end
					if mapa.Boton_EdSiguiente then
						mapa.Boton_EdSiguiente.Visible = (paginaEd + 1) * 3 < #orden
					end
					if mapa.Ed_Pagina then
						mapa.Ed_Pagina.Text = #orden > 3 and string.format("%d / %d", paginaEd + 1, math.ceil(#orden / 3)) or ""
					end
				end
				if #orden > 3 then
					local m = K.construir(capa, {
						{ t = "img", p = "boton_disco", r = { 800, 470, 72, 72 }, id = "Boton_EdAnterior" },
						{ t = "icono", p = "ic_chevron_izq", r = { 818, 488, 36, 36 }, col = "#F4E6CC" },
						{ t = "img", p = "boton_disco", r = { 1846, 470, 72, 72 }, id = "Boton_EdSiguiente" },
						{ t = "icono", p = "ic_chevron_der", r = { 1864, 488, 36, 36 }, col = "#F4E6CC" },
						{ t = "txt", s = "", r = { 1290, 720, 160, 30 }, tam = 24, fuente = "texto", col = "#C4AE90", alin = "centro", id = "Ed_Pagina" },
					}, nil, mapa)
					K.alPulsar(m.Boton_EdAnterior, function()
						paginaEd = math.max(0, paginaEd - 1)
						ponerPagina()
					end)
					K.alPulsar(m.Boton_EdSiguiente, function()
						paginaEd += 1
						ponerPagina()
					end)
				end
				ponerPagina()
			end)
		elseif nombre == "Perfil" then
			-- los ajustes, por debajo de los botones de Roblox
			for _, k in ipairs({ "Ajuste_Guia", "Ajuste_Musica" }) do
				if mapa[k] then
					mapa[k].Position += UDim2.fromOffset(0, 130)
				end
			end
			pintarPerfil()
			K.alPulsar(mapa.Ajuste_Guia, function()
				deps.toggleGuide()
				for _, t in ipairs(textos(capa)) do
					if t:GetAttribute("V3") == "guia" then
						t.Text = deps.guideOn() and "Guía de giros: sí" or "Guía de giros: no"
					end
				end
			end)
			K.alPulsar(mapa.Ajuste_Musica, function()
				-- de 25 en 25: 0 · 25 · 50 · 75 · 100
				local v = math.floor(deps.music() * 4 + 0.5) / 4 + 0.25
				if v > 1.01 then
					v = 0
				end
				deps.setMusic(v)
				for _, t in ipairs(textos(capa)) do
					if t.Text:find("^Música") then
						t.Text = string.format("Música %d %%", math.floor(v * 100 + 0.5))
					end
				end
			end)
			chip(3, "Más ajustes", "ic_ajustes", function()
				-- (18/11/2026) los Ajustes v5; al cerrarlos, el perfil se repinta
				if deps.ajustesV5 then
					deps.ajustesV5(function()
						if actual == "Perfil" then
							mostrar("Perfil")
						end
					end)
				else
					menuAjustes()
				end
			end)
			task.spawn(function()
				if deps.refreshProgress then
					deps.refreshProgress()
				end
				if actual == "Perfil" then
					pintarPerfil()
				end
			end)
		end
	end

	function api.open(tab)
		local nombre = TAB_TO[tab or "niveles"] or "Niveles"
		if nombre == "Editor" and not deps.isEditor then
			nombre = "Niveles"
		end
		mostrar(nombre)
	end

	function api.close()
		pararLatido()
		pararLatido = function() end
		actual = nil
		vaciar(encima)
		gui.Enabled = false
		blur.Size = 0
		blur.Enabled = false
	end

	function api.isOpen()
		return gui.Enabled
	end

	function api.refresh()
		if actual then
			mostrar(actual, true)
		end
	end

	return api
end

return MenusV3
