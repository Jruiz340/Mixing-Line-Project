--[[
	LA TIENDA PREMIUM v3 (15/11/2026): el "escaparate ilustrado" del dueño
	(zip tienda-premium-v3, copiado en assets/tienda-premium-v3: diseño,
	maquetas, piezas y arte de Blender). "Necesito que añadas esto ya".

	Sus maquetas se construyen tal cual con su Kit3 (DancingLine/UIv3:
	Kit3 + TiendaConfig, con las imágenes subidas), pero con NUESTROS datos
	(lo que traían eran de ejemplo):
	  Destacado      el Pack Premium (249 R$) y el VIP (299 R$), los pases de
	                 verdad (Premium.PASSES).
	  Potenciadores  los nuestros: Notas x2 y Suerte de pesca x3 (30 min);
	                 su tiempo activo es el real (GetPremium).
	  Accesorios     los del Pack: Corona de diamante, Alas de oro y la
	                 línea Nebulosa (se equipan; si no los tienes, llevan
	                 al Pack). Los de ejemplo que no vendemos no salen.
	  Títulos        los nuestros (Titles): los tuyos se equipan, los de
	                 notas se compran aquí con notas, los demás dicen cómo
	                 se consiguen.
	  Notas          nuestros 3 paquetes (500 / 1500 / 5000) con el extra
	                 calculado de verdad sobre el paquete de 500.
	Lo que no existe de verdad no se enseña (sin precios inventados).

	Misma API que PremiumShop: build(gui, ctx) -> { open(tab), close(),
	isOpen(), onClose }.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Premium = require(Modules:WaitForChild("Premium"))
local Titles = require(Modules:WaitForChild("Titles"))
local Config = require(Modules:WaitForChild("Config"))
local V3 = Modules:WaitForChild("UIv3")

local PremiumShopV3 = {}

local function deep(t)
	if typeof(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in pairs(t) do
		out[k] = deep(v)
	end
	return out
end

-- cambia un texto (también dentro de grupos)
local function setText(list, old, new)
	for _, e in ipairs(list) do
		if e.t == "txt" and e.s == old then
			e.s = new
		end
		if e.hijos then
			setText(e.hijos, old, new)
		end
	end
end
local function indexOf(list, id)
	for i, e in ipairs(list) do
		if e.id == id then
			return i
		end
	end
	return nil
end
-- quita todo lo que cae en una columna (x de su centro) por debajo de y0
local function dropColumn(list, x0, x1, y0)
	for i = #list, 1, -1 do
		local e = list[i]
		local r = e.r
		if r and not (e.id and e.id:sub(1, 8) == "Pestana_") then
			local cx, cy = r[1] + r[3] / 2, r[2] + r[4] / 2
			if cx >= x0 and cx <= x1 and cy >= y0 then
				table.remove(list, i)
			end
		end
	end
end
local function removeIds(list, ids)
	for i = #list, 1, -1 do
		if list[i].id and ids[list[i].id] then
			table.remove(list, i)
		end
	end
end

local function thousands(n)
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", ""))
end

-- Adapta las páginas de la maqueta a lo que tenemos de verdad.
local function adapt(C)
	local P = C.Paginas
	-- POTENCIADORES: fuera la primera poción; la del centro = Notas x2 (30 min),
	-- la de la derecha = Suerte de pesca x3 (30 min)
	do
		-- (la primera poción se queda de escaparate: "Pronto")
		local list = P.Potenciadores
		setText(list, "1 hora", "30 min")
		setText(list, "Triple de notas", "Suerte de pesca")
		local c = indexOf(list, "Comprar_Notas2x60")
		if c then
			list[c] = { t = "img", p = "boton_secundario", r = { 920, 940, 280, 96 }, id = "Comprar_Notas2x60" }
			if list[c + 1] and list[c + 1].t == "txt" then
				list[c + 1] = { t = "precio", r = { 996, 961, 128, 48 }, n = 49, tam = 40, col = "#E2B04A" }
			end
		end
	end
	-- ACCESORIOS: los que aún no vendemos se quedan de escaparate ("Pronto";
	-- el dueño: "déjalos pero sin nada que comprar o interactuar")
	-- NOTAS: 500, 1500 y 5000 (el cofre de 3000 queda de escaparate)
	do
		local list = P.Notas
		local base = 500 / 59
		local function bonus(n, price)
			return string.format("+%d %%", math.floor((n / price) / base * 100 - 100 + 0.5))
		end
		setText(list, "1 200", "1 500")
		setText(list, "+10 %", bonus(1500, 149))
		setText(list, "7 500", "5 000")
		setText(list, "+35 %", bonus(5000, 399))
		setText(list, "+20 %", bonus(3000, 279))
	end
end

function PremiumShopV3.build(gui0, ctx)
	local K = require(V3:WaitForChild("Kit3"))
	local C = table.clone(require(V3:WaitForChild("TiendaConfig")))
	C.Paginas = deep(C.Paginas)
	C.PaginasTuyo = deep(C.PaginasTuyo)
	adapt(C)
	K.usar(C)
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local Skins = ctx.Skins
	local self: any = {}

	local premiumIds = Config.premium or {}
	local passes = { PackPremium = Premium.pass("pack"), VIP = Premium.pass("vip") }
	local DATA = {
		ofertas = {
			{ id = "PackPremium", gamepassId = premiumIds.packPass or 0, precio = passes.PackPremium and passes.PackPremium.price or 249, key = "pack" },
			{ id = "VIP", gamepassId = premiumIds.vipPass or 0, precio = passes.VIP and passes.VIP.price or 299, key = "vip" },
		},
		potenciadores = {
			{ id = "Notas2x15", product = Premium.product("notas2corto"), boost = "notas2" },
			{ id = "Notas2x60", product = Premium.product("notas2"), boost = "notas2" },
			{ id = "Notas3x30", product = Premium.product("luck"), boost = "luck" },
		},
		accesorios = {
			{ id = "CoronaDiamante", skin = "coronadiamante", nombre = "Corona de diamante" },
			{ id = "AlasOro", skin = "alasoro", nombre = "Alas de oro" },
			{ id = "LineaNebulosa", skin = "nebulosa", nombre = "Línea Nebulosa" },
			-- (18/11/2026) ya se venden: cada uno con su pase (LineDecosPremium)
			{ id = "AuraDorada", skin = "auradorada", nombre = "Aura dorada", pass = "aura" },
			{ id = "Halo", skin = "haloluz", nombre = "Halo de luz", pass = "halo" },
			{ id = "CapaReal", skin = "capareal", nombre = "Capa real", pass = "capa" },
			{ id = "GafasEstrella", skin = "gafasestrella", nombre = "Gafas estrella", pass = "gafas" },
			{ id = "EstelaNotas", skin = "estelanotas", nombre = "Estela de notas", pass = "notas" },
		},
		notas = {
			{ id = "Notas500", product = Premium.product("notas500") },
			{ id = "Notas1200", product = Premium.product("notas1500") },
			{ id = "Notas3000", product = Premium.product("notas3000") },
			{ id = "Notas7500", product = Premium.product("notas5000") },
		},
		titulos = {},
	}
	for _, list in pairs({ DATA.potenciadores, DATA.notas }) do
		for _, it in ipairs(list) do
			it.productId = it.product and it.product.id or 0
			it.precio = it.product and it.product.price
		end
	end
	for _, it in ipairs(DATA.accesorios) do
		local pass = it.pass and Premium.pass(it.pass)
		if pass then
			it.gamepassId = pass.id
			it.precio = pass.price
		end
	end
	-- las 7 placas de la maqueta (la última es la "bloqueada")
	local PLAQUES = { "VIP", "MaestroRitmo", "ReyBosque", "NotaPerfecta", "Imparable", "Leyenda", "Explorador" }
	local PLAQUE_TEXT = { VIP = "VIP", MaestroRitmo = "Maestro del Ritmo", ReyBosque = "Rey del Bosque", NotaPerfecta = "Nota Perfecta", Imparable = "Imparable", Leyenda = "Leyenda", Explorador = "Explorador" }

	------------------------------------------------------------------ estado real
	local data = nil
	local fetchedAt = os.clock()
	local function fetch()
		local ok, result = pcall(function()
			return remotes:WaitForChild("GetPremium"):InvokeServer()
		end)
		if ok and typeof(result) == "table" then
			data = result
			fetchedAt = os.clock()
		end
		return data
	end
	local function ownsSkin(id)
		local skin = Skins.byId(id)
		return skin ~= nil and Skins.owns(ctx.wallet(), skin, nil, player.UserId)
	end
	local function equippedSkin(id)
		local skin = Skins.byId(id)
		if not skin then
			return false
		end
		local slot = Skins.SLOTS[Skins.kindOf(skin)]
		local w = ctx.wallet()
		return slot ~= nil and w ~= nil and w[slot.field] == id
	end
	-- el orden de los títulos en las placas: tuyos, luego de notas, luego el resto
	local function pickTitles()
		local equipped = data and data.equipped
		local mine, buy, other = {}, {}, {}
		for _, t in ipairs(Titles.LIST) do
			if t.id ~= equipped then
				if data and data.titles and data.titles[t.id] then
					table.insert(mine, t)
				elseif t.how == "notas" then
					table.insert(buy, t)
				else
					table.insert(other, t)
				end
			end
		end
		table.sort(buy, function(a, b)
			return (a.price or 0) < (b.price or 0)
		end)
		local order = {}
		for _, l in ipairs({ mine, buy }) do
			for _, t in ipairs(l) do
				if #order < 6 then
					table.insert(order, t)
				end
			end
		end
		for _, t in ipairs(other) do
			if #order < 6 then
				table.insert(order, t)
			end
		end
		DATA.titulos = {}
		for i, slot in ipairs(PLAQUES) do
			local t = (i == 7) and other[#other] or order[i]
			if t then
				table.insert(DATA.titulos, { id = slot, title = t })
			end
		end
	end

	local estado = { saldo = 0, multiplicador = "x1", tuyos = {}, equipado = {}, activos = {}, bloqueados = {} }
	local function rebuildState()
		local now = workspace:GetServerTimeNow()
		local e = { saldo = player:GetAttribute("Notas") or (ctx.wallet() or {}).notas or 0, tuyos = {}, equipado = {}, activos = {}, bloqueados = {} }
		local mult = data and data.multiplier or 1
		e.multiplicador = "x" .. ((mult % 1 == 0) and tostring(math.floor(mult)) or string.format("%.1f", mult))
		local tester = Skins.isTester(player.UserId)
		for _, o in ipairs(DATA.ofertas) do
			if tester or (data and data.passes and data.passes[o.key]) then
				e.tuyos[o.id] = true
			end
		end
		local elapsed = os.clock() - fetchedAt
		for _, p in ipairs(DATA.potenciadores) do
			local left = data and data.boosts and (data.boosts[p.boost] or 0) - elapsed or 0
			if left > 0 then
				e.activos[p.id] = now + left
			end
		end
		for _, a in ipairs(DATA.accesorios) do
			if a.pronto then
				continue
			end
			if ownsSkin(a.skin) then
				e.tuyos[a.id] = true
			end
			if equippedSkin(a.skin) then
				e.equipado.accesorio = a.id
			end
		end
		pickTitles()
		for _, t in ipairs(DATA.titulos) do
			if data and data.titles and data.titles[t.title.id] then
				e.tuyos[t.id] = true
			elseif t.title.how ~= "notas" then
				e.bloqueados[t.id] = true
			end
			if data and data.equipped == t.title.id then
				e.equipado.titulo = t.id
			end
		end
		estado = e
	end

	------------------------------------------------------------------ interfaz
	local gui = Instance.new("ScreenGui")
	gui.Name = "TiendaPremiumV3"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local fondo = Instance.new("Frame")
	fondo.Name = "Fondo"
	fondo.BackgroundTransparency = 1
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.Active = true
	fondo.Parent = gui
	local function capa(nombre, pieza, z)
		local o = Instance.new("ImageLabel")
		o.Name = nombre
		o.BackgroundTransparency = 1
		o.BackgroundColor3 = Color3.fromRGB(20, 14, 10)
		o.Size = UDim2.fromScale(1, 1)
		o.Image = C.Imagenes[pieza] or ""
		local p = C.Piezas[pieza]
		if p and p.tipo == "Tile" then
			o.ScaleType = Enum.ScaleType.Tile
			o.TileSize = UDim2.fromOffset(p.w, p.h)
		else
			o.ScaleType = Enum.ScaleType.Stretch
		end
		o.ZIndex = z
		o.Parent = fondo
		return o
	end
	local base = capa("Base", "velo", 0)
	base.Image = ""
	base.BackgroundTransparency = 0.08
	local pared = capa("Pared", "pared", 1)
	capa("Velo", "velo", 2)
	local viga = capa("Viga", "viga", 3)
	viga.ScaleType = Enum.ScaleType.Tile
	viga.TileSize = UDim2.fromOffset(C.Piezas.viga and C.Piezas.viga.w or 512, 56)
	local marco, escala = K.marcoEscalado(gui, "Marco")
	marco.ZIndex = 5
	local function ajustarViga()
		viga.Size = UDim2.new(1, 0, 0, 56 * escala.Scale)
	end
	escala:GetPropertyChangedSignal("Scale"):Connect(ajustarViga)
	ajustarViga()
	local function contenedor(nombre, z)
		local f = Instance.new("Frame")
		f.Name = nombre
		f.BackgroundTransparency = 1
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = z
		f.Parent = marco
		return f
	end
	local capaPagina = contenedor("Pagina", 1)
	local capaMarco = contenedor("MarcoFijo", 2)
	local capaPestanas = contenedor("Pestanas", 3)
	local capaRevelacion = contenedor("Revelacion", 4)
	capaRevelacion.Visible = false

	local paginaActual = "Destacado"
	local mapaPagina = {}
	local pararLatido = function() end
	local mapaMarco = K.construir(capaMarco, C.Marco, function(e)
		return e.p ~= "viga"
	end)

	local function datosDe(pagina)
		if pagina == "Destacado" then
			return DATA.ofertas, "oferta"
		elseif pagina == "Potenciadores" then
			return DATA.potenciadores, "potenciador"
		elseif pagina == "Accesorios" then
			return DATA.accesorios, "accesorio"
		elseif pagina == "Títulos" then
			return DATA.titulos, "titulo"
		end
		return DATA.notas, "notas"
	end
	local function estadoItem(tipo, it)
		if tipo == "potenciador" then
			local fin = estado.activos[it.id]
			return (fin and fin > workspace:GetServerTimeNow()) and "activo" or "comprar"
		end
		if tipo == "notas" then
			return "comprar"
		end
		if estado.equipado[tipo] == it.id then
			return "equipado"
		end
		if estado.tuyos[it.id] then
			return "tuyo"
		end
		if estado.bloqueados[it.id] then
			return "bloqueado"
		end
		return "comprar"
	end
	local function restante(it)
		local s = math.max(0, math.floor((estado.activos[it.id] or 0) - workspace:GetServerTimeNow()))
		return string.format("%02d:%02d", s // 60, s % 60)
	end
	local function verde()
		return C.Colores and C.Colores.verde or Color3.fromRGB(94, 154, 75)
	end

	local function refrescar()
		local lista, tipo = datosDe(paginaActual)
		for _, it in ipairs(lista) do
			local cta = mapaPagina["Comprar_" .. it.id]
			if cta and it.pronto then
				-- de escaparate: aún no se vende
				K.ponerTexto(cta, "Pronto")
				cta:SetAttribute("SinPrecio", true)
			elseif cta then
				local st = estadoItem(tipo, it)
				if tipo == "titulo" then
					local t = it.title
					if st == "equipado" then
						K.ponerTexto(cta, "Equipado")
					elseif st == "tuyo" then
						K.ponerTexto(cta, "Equipar")
					elseif t.how == "notas" then
						K.ponerTexto(cta, "♪ " .. thousands(t.price or 0))
					else
						K.ponerTexto(cta, "Cómo")
					end
				elseif tipo == "accesorio" and it.pass and st == "comprar" then
					-- (18/11/2026) los de pase propio: su precio de verdad
					task.spawn(function()
						-- sin pase creado en Roblox (id 0): "Pronto", no un precio
						local n = (it.gamepassId or 0) ~= 0 and K.precioReal(it.gamepassId, "pase", it.precio) or nil
						K.ponerTexto(cta, n and (C.ROBUX .. " " .. tostring(n)) or "Pronto")
						cta:SetAttribute("SinPrecio", n == nil)
					end)
				elseif tipo == "accesorio" then
					K.ponerTexto(cta, st == "equipado" and "PUESTO" or (st == "tuyo" and "TUYO" or "PACK"), (st == "tuyo" or st == "equipado") and verde() or nil)
				elseif st == "comprar" then
					task.spawn(function()
						local esPase = tipo == "oferta"
						local n = K.precioReal(esPase and it.gamepassId or it.productId, esPase and "pase" or "producto", it.precio)
						K.ponerTexto(cta, n and (C.ROBUX .. " " .. tostring(n)) or "…")
						cta:SetAttribute("SinPrecio", n == nil)
					end)
				elseif st == "activo" then
					K.ponerTexto(cta, "ACTIVO · " .. restante(it))
				elseif st == "tuyo" then
					K.ponerTexto(cta, "Tuyo")
				end
			end
		end
		if mapaMarco.Saldo then
			mapaMarco.Saldo.Text = thousands(estado.saldo or 0)
		end
		if mapaPagina.Multiplicador then
			mapaPagina.Multiplicador.Text = estado.multiplicador
		end
		-- los nombres de verdad en las placas de títulos y en el estandarte
		if paginaActual == "Títulos" then
			for _, it in ipairs(DATA.titulos) do
				local placa = mapaPagina["Placa_" .. it.id]
				if placa then
					local siblings = placa.Parent and placa.Parent:GetChildren() or {}
					local _ = siblings
				end
			end
			local eq = data and data.equipped and Titles.byId(data.equipped)
			if mapaPagina.Nombre_TituloEquipado then
				mapaPagina.Nombre_TituloEquipado.Text = eq and eq.text or "Sin título"
			end
			if mapaPagina.Vista_Titulo then
				mapaPagina.Vista_Titulo.Text = eq and eq.text or ""
			end
		end
		if mapaPagina.Nombre_Equipado then
			-- el maniquí lleva la corona: su placa dice la corona
			mapaPagina.Nombre_Equipado.Text = "Corona de diamante"
		end
	end
	task.spawn(function()
		while true do
			task.wait(1)
			if gui.Enabled and paginaActual == "Potenciadores" then
				refrescar()
			end
		end
	end)

	local function say(text)
		if ctx.toast then
			ctx.toast(text)
		end
	end

	local mostrar
	local function revelar()
		for _, c in ipairs(capaRevelacion:GetChildren()) do
			c:Destroy()
		end
		local m, anims = K.construir(capaRevelacion, C.Revelacion)
		capaRevelacion.Visible = true
		K.entrada(anims)
		K.alPulsar(m.EquiparAhora, function()
			capaRevelacion.Visible = false
			if ctx.equip then
				ctx.equip("coronadiamante")
			end
			mostrar("Accesorios")
		end)
	end

	local function pulsarItem(it, tipo)
		if it.pronto then
			return
		end
		local st = estadoItem(tipo, it)
		local cta = mapaPagina["Comprar_" .. it.id]
		if tipo == "titulo" then
			local t = it.title
			if st == "tuyo" then
				remotes:WaitForChild("EquipTitle"):FireServer(t.id)
				if data then
					data.equipped = t.id
				end
			elseif st == "comprar" and t.how == "notas" then
				local ok, result = pcall(function()
					return remotes:WaitForChild("BuyTitle"):InvokeServer(t.id)
				end)
				if ok and typeof(result) == "table" and result.ok then
					fetch()
				else
					say(ok and typeof(result) == "table" and tostring(result.error or "No se pudo") or "No se pudo")
				end
			else
				say(Titles.howText(t) or "Se consigue jugando")
			end
			rebuildState()
			mostrar(paginaActual)
			return
		end
		if tipo == "accesorio" then
			if st == "tuyo" then
				ctx.equip(it.skin)
				rebuildState()
				mostrar(paginaActual)
			elseif st == "comprar" and it.pass then
				if (it.gamepassId or 0) == 0 or (cta and cta:GetAttribute("SinPrecio")) then
					say("Pronto: aún no está a la venta.")
				else
					pcall(function()
						MarketplaceService:PromptGamePassPurchase(player, it.gamepassId)
					end)
				end
			elseif st == "comprar" then
				mostrar("Destacado")
			end
			return
		end
		if st ~= "comprar" or (cta and cta:GetAttribute("SinPrecio")) then
			return
		end
		local esPase = tipo == "oferta"
		local id = esPase and it.gamepassId or it.productId
		if not id or id == 0 then
			say("Pronto: aún no está a la venta.")
			return
		end
		pcall(function()
			if esPase then
				MarketplaceService:PromptGamePassPurchase(player, id)
			else
				MarketplaceService:PromptProductPurchase(player, id)
			end
		end)
	end

	mostrar = function(nombre)
		local cambio = nombre ~= paginaActual or #capaPagina:GetChildren() == 0
		paginaActual = nombre
		pararLatido()
		for _, c in ipairs(capaPagina:GetChildren()) do
			c:Destroy()
		end
		for _, c in ipairs(capaPestanas:GetChildren()) do
			c:Destroy()
		end
		local fuente = C.Paginas[nombre]
		if nombre == "Destacado" and estado.tuyos.PackPremium and estado.tuyos.VIP and C.PaginasTuyo.Destacado then
			fuente = C.PaginasTuyo.Destacado
		end
		-- las placas de títulos con los nombres de verdad
		if nombre == "Títulos" then
			fuente = deep(fuente)
			for _, it in ipairs(DATA.titulos) do
				setText(fuente, PLAQUE_TEXT[it.id], it.title.text)
			end
			setText(fuente, "Atheus", player.DisplayName)
			-- la placa apagada: el título que falta y cómo se consigue (o nada)
			local locked = DATA.titulos[7]
			setText(fuente, "Se desbloquea: 10 niveles", locked and (Titles.howText(locked.title) or "") or "")
			if not locked then
				setText(fuente, "Explorador", "")
				for i = #fuente, 1, -1 do
					if fuente[i].p == "arte_candado" then
						table.remove(fuente, i)
					end
				end
			end
			for i = #DATA.titulos + 1, #PLAQUES do
				local slot = PLAQUES[i]
				removeIds(fuente, { ["Placa_" .. slot] = true, ["Comprar_" .. slot] = true })
			end
		end
		-- la cinta del maniquí dice cómo está la corona de verdad
		if nombre == "Accesorios" then
			fuente = deep(fuente)
			local st = estadoItem("accesorio", DATA.accesorios[1])
			setText(fuente, "EQUIPADA", st == "equipado" and "EQUIPADA" or (st == "tuyo" and "TUYA" or "EN EL PACK"))
		end
		local anims
		mapaPagina, anims = K.construir(capaPagina, fuente)
		--[[
			(18/11/2026) LO QUE SE VENDE, TAL CUAL ES (el dueño: "una imagen
			semejante no es lo mismo: estaríamos estafando a la gente"): los
			dibujos de la maqueta se cambian por la vista 3D del objeto real
			(Vitrina3D, con el mismo LineLook del juego).
		]]
		pcall(function()
			local V = require(script.Parent:WaitForChild("Vitrina3D"))
			local M = mapaPagina
			if nombre == "Accesorios" then
				V.sobre(M.Arte_Equipado, { head = "coronadiamante", dist = 15, focoY = 2.6, alto = 0.22 })
				V.sobre(M.Arte_AlasOro, { head = "alasoro", dist = 21, focoY = 1.6, mira = 0.35, agrandar = 1.5 })
				V.sobre(M.Arte_LineaNebulosa, { line = "nebulosa", dist = 22, agrandar = 1.5 })
				V.sobre(M.Arte_AuraDorada, { head = "auradorada", dist = 12, focoY = 0.4, agrandar = 1.5 })
				V.sobre(M.Arte_Halo, { head = "haloluz", dist = 10, focoY = 2.4, agrandar = 1.5 })
				V.sobre(M.Arte_CapaReal, { head = "capareal", dist = 10, focoY = 0.2, mira = 0.5, agrandar = 1.5 })
				V.sobre(M.Arte_GafasEstrella, { head = "gafasestrella", dist = 7, focoY = 0.3, mira = math.pi, alto = 0.12, agrandar = 1.6 })
				V.sobre(M.Arte_EstelaNotas, { head = "estelanotas", dist = 17, focoY = 1, agrandar = 1.6 })
			elseif nombre == "Títulos" and M.Vista_Avatar then
				-- tu personaje, no el muñeco de la maqueta
				V.avatar(M.Vista_Avatar, player.UserId)
			elseif nombre == "Destacado" and M.Heroe_PackPremium then
				-- el Pack: sus tres piezas, una tras otra
				V.sobre(M.Heroe_PackPremium, { cada = 3.2, ciclo = {
					{ head = "coronadiamante", dist = 15, focoY = 2.6, alto = 0.22 },
					{ head = "alasoro", dist = 15, focoY = 1.6 },
					{ line = "nebulosa", dist = 20 },
				} })
			end
		end)
		-- tocar el maniquí: ponerse (o ir al Pack) la corona
		if nombre == "Accesorios" and mapaPagina.Arte_Equipado then
			local hit = Instance.new("TextButton")
			hit.Name = "Pulsar"
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.Size = UDim2.fromScale(1, 1)
			hit.Parent = mapaPagina.Arte_Equipado
			hit.Activated:Connect(function()
				pulsarItem(DATA.accesorios[1], "accesorio")
			end)
		end
		local mapaP, animsP = K.construir(capaPestanas, C.Pestanas[nombre])
		pared.ImageTransparency = 1 - (C.FondoPared[nombre] or 0.55)
		if cambio then
			K.entrada(anims)
			K.entrada(animsP)
		end
		for id, o in pairs(mapaPagina) do
			if typeof(id) == "string" and id:sub(1, 8) == "Comprar_" and o:IsA("ImageButton") and o.Image == (C.Imagenes.boton_primario or "?") then
				pararLatido = K.latido(o)
			end
		end
		local lista, tipo = datosDe(nombre)
		for _, it in ipairs(lista) do
			K.alPulsar(mapaPagina["Comprar_" .. it.id], function()
				pulsarItem(it, tipo)
			end)
		end
		for _, n in ipairs(C.PESTANAS) do
			K.alPulsar(mapaP["Pestana_" .. n], function()
				if n ~= paginaActual then
					mostrar(n)
				end
			end)
		end
		refrescar()
	end

	------------------------------------------------------------------ abrir / cerrar
	local blur = Instance.new("BlurEffect")
	blur.Name = "TiendaPremiumV3Blur"
	blur.Size = 0
	blur.Enabled = false
	blur.Parent = Lighting
	local abierta = false
	function self.close()
		if not abierta then
			return
		end
		abierta = false
		pararLatido()
		ContextActionService:UnbindAction("CerrarTiendaV3")
		K.tween(blur, "cerrar", { Size = 0 })
		K.tween(marco, "cerrar", { Position = UDim2.new(0.5, 0, 0.5, 40) })
		task.delay(K.reducido() and 0 or 0.22, function()
			if abierta then
				return
			end
			gui.Enabled = false
			blur.Enabled = false
			marco.Position = UDim2.fromScale(0.5, 0.5)
		end)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
		end)
		local tg = player.PlayerGui:FindFirstChild("TouchGui")
		if tg then
			tg.Enabled = true
		end
		if self.onClose then
			self.onClose()
		end
	end
	local TAB = { destacado = "Destacado", boosts = "Potenciadores", accesorios = "Accesorios", titulos = "Títulos", notas = "Notas" }
	function self.open(tabId)
		fetch()
		rebuildState()
		abierta = true
		gui.Enabled = true
		blur.Enabled = true
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		end)
		local tg = player.PlayerGui:FindFirstChild("TouchGui")
		if tg then
			tg.Enabled = false
		end
		marco.Position = UDim2.new(0.5, 0, 0.5, -40)
		K.tween(blur, "velo", { Size = 18 })
		K.tween(marco, "marco", { Position = UDim2.fromScale(0.5, 0.5) })
		for _, c in ipairs(capaPagina:GetChildren()) do
			c:Destroy()
		end
		mostrar(TAB[tabId or ""] or tabId or "Destacado")
		ContextActionService:BindAction("CerrarTiendaV3", function(_, st)
			if st == Enum.UserInputState.Begin then
				self.close()
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonB, Enum.KeyCode.Escape)
	end
	function self.isOpen()
		return abierta
	end
	K.alPulsar(mapaMarco.Cerrar, function()
		self.close()
	end)
	K.alPulsar(mapaMarco.MasNotas, function()
		mostrar("Notas")
	end)
	player:GetAttributeChangedSignal("Notas"):Connect(function()
		if abierta then
			estado.saldo = player:GetAttribute("Notas") or estado.saldo
			if mapaMarco.Saldo then
				mapaMarco.Saldo.Text = thousands(estado.saldo)
			end
		end
	end)

	-- lo que pasa al comprar de verdad
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(who, id, ok)
		if who ~= player or not ok then
			return
		end
		task.wait(1)
		fetch()
		rebuildState()
		if abierta then
			if id == (premiumIds.packPass or -1) then
				revelar()
			end
			mostrar(paginaActual)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(uid, _, ok)
		if uid ~= player.UserId or not ok then
			return
		end
		task.wait(1.2)
		fetch()
		rebuildState()
		if abierta then
			mostrar(paginaActual)
		end
	end)

	return self
end

return PremiumShopV3
