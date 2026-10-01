--[[
	Skins
	Las lineas (disenos de la linea) y las NOTAS, la moneda que se gana
	jugando. Es datos y reglas, sin interfaz: lo usan el servidor (que
	guarda la cartera, cobra y da notas) y el cliente (que pinta la linea,
	la tienda y el selector). Ver README, Fase V.

	Como se consigue una linea:
	  - price: se compra con notas en la tienda;
	  - unlock: se gana por un logro (completar un mundo, juntar coronas);
	    no se gasta nada, se "reclama";
	  - robux: de pago con Robux (por ahora "pronto": no se vende).
	La Clasica es de todos y usa el color de la linea de cada mundo.

	La cartera, en el registro del jugador (ProgressService):
	  _wallet = { notas = n, skins = { [id] = true }, equipped = id }
]]

local Skins = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

Skins.DEFAULT = "clasica"

--[[
	tab: en que pestana de la tienda va (colores, brillos, estelas,
	especiales). color: el de la linea (sin color = el del mundo).
	neon/material/transparency: como se ve. burst: el color de las chispas
	al girar (sin el, el de la linea). rainbow: cambia de color en cada
	tramo.
]]
Skins.LIST = {
	-- LINEAS: como se ve la linea (color, material, patron).
	{ id = "clasica", name = "Clásica", desc = "El color de cada mundo", tab = "lineas" },
	{ id = "menta", name = "Menta", desc = "Fresca y suave", tab = "lineas", color = rgb(124, 207, 188), price = 300 },
	{ id = "hielo", name = "Hielo", desc = "Deja escarcha al girar", tab = "lineas",
		color = rgb(90, 200, 255), burst = rgb(214, 244, 255), price = 400 },
	{ id = "noche", name = "Noche", desc = "Del color del cielo de noche", tab = "lineas", color = rgb(75, 70, 140), price = 500 },
	{ id = "oro", name = "Oro", desc = "Brilla como un diamante", tab = "lineas",
		color = rgb(255, 200, 70), material = "Metal", burst = rgb(255, 236, 160), price = 600 },
	{ id = "caramelo", name = "Caramelo", desc = "Rayas rojas y blancas, tramo a tramo", tab = "lineas",
		palette = { rgb(235, 60, 70), rgb(255, 255, 255) }, price = 700 },
	{ id = "neon", name = "Neón", desc = "Luz pura", tab = "lineas", color = rgb(255, 74, 216), neon = true, price = 800 },
	{ id = "fantasma", name = "Fantasma", desc = "Casi invisible: ¿te atreves?", tab = "lineas",
		color = rgb(235, 240, 255), material = "Glass", transparency = 0.6, price = 900 },
	{ id = "electrica", name = "Eléctrica", desc = "Chispazos azules y blancos", tab = "lineas",
		palette = { rgb(80, 220, 255), rgb(230, 250, 255) }, neon = true, burst = rgb(200, 245, 255), price = 1100 },
	{ id = "pixel", name = "Píxel", desc = "De los juegos de antes", tab = "lineas", color = rgb(46, 204, 113), price = 1200 },
	{ id = "cristal", name = "Cristal", desc = "Se ve el camino a través", tab = "lineas",
		color = rgb(191, 243, 255), material = "Glass", transparency = 0.25, price = 1500 },
	{ id = "galaxia", name = "Galaxia", desc = "Violeta, azul y rosa, como el espacio", tab = "lineas",
		palette = { rgb(70, 40, 140), rgb(40, 90, 200), rgb(220, 80, 200) }, neon = true, burst = rgb(255, 255, 255), price = 1800 },
	{ id = "arcoiris", name = "Arcoíris", desc = "Un color en cada tramo", tab = "especiales", rainbow = true, price = 2500 },
	{ id = "lava", name = "Lava", desc = "Completa la Cueva", tab = "especiales",
		color = rgb(255, 106, 0), neon = true, burst = rgb(255, 200, 80), unlock = { kind = "world", id = "cueva" } },
	{ id = "estrellas", name = "Estrellas", desc = "Junta 30 coronas", tab = "especiales",
		color = rgb(139, 123, 255), burst = rgb(255, 255, 255), unlock = { kind = "crowns", count = 30 } },
	{ id = "avatar", name = "Tu avatar corriendo", desc = "Corre tu avatar con la animación clásica de Roblox", tab = "especiales",
		robux = 199, soon = true },

	-- ESTELAS: particulas que deja la punta de la linea al avanzar.
	{ id = "sinestela", kind = "trail", name = "Sin estela", desc = "Solo la línea", tab = "estelas" },
	{ id = "chispas", kind = "trail", name = "Chispas", desc = "Chispas doradas detrás de ti", tab = "estelas", fx = "chispas", price = 500 },
	{ id = "nieve", kind = "trail", name = "Nieve", desc = "Copos que caen a tu paso", tab = "estelas", fx = "nieve", price = 600 },
	{ id = "fuego", kind = "trail", name = "Fuego", desc = "Una estela en llamas, con luz", tab = "estelas", fx = "fuego", price = 1200 },
	{ id = "confeti", kind = "trail", name = "Confeti", desc = "Logro: Perfecto", tab = "estelas", fx = "confeti",
		unlock = { kind = "achievement", id = "perfecto" } },
	{ id = "polvo", kind = "trail", name = "Polvo de estrellas", desc = "Logro: Maratonista", tab = "estelas", fx = "polvo",
		unlock = { kind = "achievement", id = "maratonista" } },

	-- CABEZAS: algo que flota sobre la punta de la linea.
	{ id = "sincabeza", kind = "head", name = "Sin adorno", desc = "Solo la línea", tab = "cabezas" },
	{ id = "cubo", kind = "head", name = "Cubo", desc = "Un cubito que gira", tab = "cabezas", deco = "cubo", price = 400 },
	{ id = "gema", kind = "head", name = "Diamante", desc = "Un diamante dorado girando", tab = "cabezas", deco = "gema", price = 800 },
	{ id = "halo", kind = "head", name = "Halo", desc = "Logro: Con estilo", tab = "cabezas", deco = "halo",
		unlock = { kind = "achievement", id = "estiloso" } },
	{ id = "corona", kind = "head", name = "Corona", desc = "Logro: Realeza", tab = "cabezas", deco = "corona",
		unlock = { kind = "achievement", id = "rey" } },
}

Skins.TABS = {
	{ id = "todo", label = "Todo" }, { id = "lineas", label = "Líneas" }, { id = "estelas", label = "Estelas" },
	{ id = "cabezas", label = "Cabezas" }, { id = "especiales", label = "Especiales" },
}

-- Que se puede llevar a la vez: una linea, una estela y una cabeza; la
-- pieza gratis de cada parte, donde se guarda en la cartera y el atributo
-- del jugador que la dice.
Skins.SLOTS = {
	line = { field = "equipped", default = "clasica", attribute = "Skin" },
	trail = { field = "trail", default = "sinestela", attribute = "Trail" },
	head = { field = "head", default = "sincabeza", attribute = "Head" },
}

function Skins.kindOf(skin)
	return (skin and skin.kind) or "line"
end

local byId = {}
for _, skin in ipairs(Skins.LIST) do
	byId[skin.id] = skin
end

function Skins.byId(id)
	return byId[id]
end

----------------------------------------------------------------------
-- Cartera y logros
----------------------------------------------------------------------

-- Una cartera limpia a partir de lo guardado (o de nada).
function Skins.wallet(raw)
	local w = { notas = 0, skins = {}, equipped = Skins.DEFAULT, trail = Skins.SLOTS.trail.default, head = Skins.SLOTS.head.default }
	if typeof(raw) ~= "table" then
		return w
	end
	if typeof(raw.notas) == "number" and raw.notas == raw.notas then
		w.notas = math.clamp(math.floor(raw.notas), 0, 1e9)
	end
	if typeof(raw.skins) == "table" then
		for id, owned in pairs(raw.skins) do
			if owned == true and byId[id] then
				w.skins[id] = true
			end
		end
	end
	for kind, slot in pairs(Skins.SLOTS) do
		local id = raw[slot.field]
		if typeof(id) == "string" and byId[id] and Skins.kindOf(byId[id]) == kind then
			w[slot.field] = id
		end
	end
	return w
end

--[[
	Lo que cuenta para los logros, a partir del progreso del jugador y de
	los niveles de cada mundo ({ [mundo] = { ids } }):
	{ crowns = total de coronas, worlds = { [mundo] = true si completo todos } }
]]
function Skins.stats(progress, levelsByWorld)
	local stats = { crowns = 0, worlds = {}, achievements = {} }
	if progress and typeof(progress._achievements) == "table" then
		stats.achievements = progress._achievements
	end
	for id, entry in pairs(progress or {}) do
		if typeof(entry) == "table" and typeof(id) == "string" and id:sub(1, 1) ~= "_" then
			stats.crowns += typeof(entry.crowns) == "number" and entry.crowns or 0
		end
	end
	for world, ids in pairs(levelsByWorld or {}) do
		local all = #ids > 0
		for _, id in ipairs(ids) do
			local entry = progress and progress[id]
			local done = entry == true or (typeof(entry) == "table" and entry.done == true)
			if not done then
				all = false
			end
		end
		stats.worlds[world] = all
	end
	return stats
end

function Skins.unlocked(skin, stats)
	local u = skin and skin.unlock
	if not u then
		return false
	end
	if u.kind == "world" then
		return stats.worlds[u.id] == true
	elseif u.kind == "crowns" then
		return stats.crowns >= u.count
	elseif u.kind == "achievement" then
		return stats.achievements ~= nil and stats.achievements[u.id] == true
	end
	return false
end

-- Si la linea es del jugador (para usarla).
function Skins.owns(wallet, skin, stats)
	if not skin or skin.soon then
		return false
	end
	local slot = Skins.SLOTS[Skins.kindOf(skin)]
	if skin.id == Skins.DEFAULT or (slot and skin.id == slot.default) then
		return true
	end
	if wallet.skins[skin.id] then
		return true
	end
	return skin.unlock ~= nil and Skins.unlocked(skin, stats)
end

--[[
	Comprar (o reclamar, si es de logro). Devuelve la cartera nueva (no
	toca la que recibe) o nil y el motivo. La usa el servidor; el cliente
	la usa solo para saber que boton mostrar.
]]
function Skins.buy(wallet, id, stats)
	local skin = byId[id]
	if not skin then
		return nil, "no existe"
	end
	if skin.soon then
		return nil, "pronto"
	end
	local slot = Skins.SLOTS[Skins.kindOf(skin)]
	if wallet.skins[id] or id == Skins.DEFAULT or (slot and id == slot.default) then
		return nil, "ya es tuya"
	end
	local out = table.clone(wallet)
	out.skins = table.clone(wallet.skins)
	if skin.unlock then
		if not Skins.unlocked(skin, stats) then
			return nil, skin.desc
		end
	elseif skin.price then
		if wallet.notas < skin.price then
			return nil, "te faltan notas"
		end
		out.notas -= skin.price
	else
		return nil, "no se vende"
	end
	out.skins[id] = true
	return out
end

--[[
	Cuantas notas da una corrida aceptada. Completar paga mas; morir paga
	por lo recorrido. Diamantes y coronas suman. Ninguna corrida da mucho:
	se juntan jugando, no repitiendo el primer segundo.
]]
function Skins.reward(finished, fraction, diamonds, crowns)
	diamonds = diamonds or 0
	crowns = crowns or 0
	if finished then
		return 20 + 3 * diamonds + 6 * crowns
	end
	return math.floor(math.clamp(fraction or 0, 0, 1) * 12) + 2 * diamonds + 4 * crowns
end

----------------------------------------------------------------------
-- Como se ve
----------------------------------------------------------------------

-- El color del tramo numero `index` de la linea (theme: el del mundo).
function Skins.lineColor(skin, theme, index)
	if skin and skin.rainbow then
		return Color3.fromHSV(((index or 0) * 0.085) % 1, 0.72, 1)
	end
	if skin and skin.palette then
		return skin.palette[((index or 1) - 1) % #skin.palette + 1]
	end
	return (skin and skin.color) or (theme and theme.trail) or rgb(240, 82, 66)
end

-- Pinta un tramo de la linea.
function Skins.apply(part, skin, theme, index)
	part.Color = Skins.lineColor(skin, theme, index)
	if skin and skin.neon then
		part.Material = Enum.Material.Neon
	elseif skin and skin.material then
		part.Material = Enum.Material[skin.material]
	else
		part.Material = Enum.Material.SmoothPlastic
	end
	part.Transparency = (skin and skin.transparency) or 0
end

-- El color de las chispas al girar.
function Skins.burstColor(skin, theme, index)
	return (skin and skin.burst) or Skins.lineColor(skin, theme, index)
end

----------------------------------------------------------------------
-- Estelas y cabezas (el cliente las pega a la punta de la linea)
----------------------------------------------------------------------

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

-- Como es cada estela: el ParticleEmitter (y una luz si brilla).
Skins.FX = {
	chispas = { texture = SPARKLE, rate = 35, life = { 0.4, 0.8 }, speed = { 2, 5 }, size = { 0.5, 0 }, color = rgb(255, 220, 110), spread = 180 },
	nieve = { texture = SPARKLE, rate = 30, life = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 0.3, 0.2 }, color = rgb(255, 255, 255), spread = 180, accel = Vector3.new(0, -4, 0) },
	fuego = { texture = FIRE, rate = 45, life = { 0.3, 0.6 }, speed = { 1, 3 }, size = { 1.4, 0.2 }, color = rgb(255, 140, 40), spread = 25, accel = Vector3.new(0, 8, 0), light = rgb(255, 150, 60) },
	confeti = { texture = SPARKLE, rate = 40, life = { 0.8, 1.4 }, speed = { 4, 8 }, size = { 0.4, 0.3 }, color = rgb(255, 120, 200), spread = 90, accel = Vector3.new(0, -14, 0), rainbow = true },
	polvo = { texture = SPARKLE, rate = 50, life = { 1, 2 }, speed = { 0.2, 1 }, size = { 0.35, 0 }, color = rgb(200, 180, 255), spread = 180, light = rgb(170, 140, 255) },
}

-- Arma la estela en `part` (que seguira a la punta). nil si no hay.
function Skins.buildFx(part, skin)
	local fx = skin and skin.fx and Skins.FX[skin.fx]
	if not fx then
		return nil
	end
	local e = Instance.new("ParticleEmitter")
	e.Texture = fx.texture
	e.Rate = fx.rate
	e.Lifetime = NumberRange.new(fx.life[1], fx.life[2])
	e.Speed = NumberRange.new(fx.speed[1], fx.speed[2])
	e.Size = NumberSequence.new(fx.size[1], fx.size[2])
	e.SpreadAngle = Vector2.new(fx.spread, fx.spread)
	e.Acceleration = fx.accel or Vector3.zero
	e.LightEmission = 0.8
	e.Transparency = NumberSequence.new(0.1, 1)
	if fx.rainbow then
		e.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 80, 80)), ColorSequenceKeypoint.new(0.33, rgb(255, 210, 70)),
			ColorSequenceKeypoint.new(0.66, rgb(80, 220, 140)), ColorSequenceKeypoint.new(1, rgb(110, 140, 255)),
		})
	else
		e.Color = ColorSequence.new(fx.color)
	end
	e.Parent = part
	if fx.light then
		local light = Instance.new("PointLight")
		light.Color = fx.light
		light.Range = 12
		light.Brightness = 1.6
		light.Parent = part
	end
	return e
end

--[[
	Arma el adorno de una cabeza dentro de `parent` y devuelve el Model,
	con el pivote en su centro: el cliente lo pone sobre la punta y lo
	hace girar. color: el de la linea (el cubo lo usa).
]]
function Skins.buildHead(parent, skin, color)
	local deco = skin and skin.deco
	if not deco then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "HeadDeco"
	local function part(size, cf, c, material, shape)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = false
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cf
		p.Color = c
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	local gold = rgb(255, 200, 70)
	if deco == "cubo" then
		part(Vector3.new(0.8, 0.8, 0.8), CFrame.Angles(math.rad(45), 0, math.rad(35)), color or rgb(240, 82, 66))
	elseif deco == "gema" then
		part(Vector3.new(0.75, 0.75, 0.75), CFrame.Angles(math.rad(45), 0, math.rad(45)), gold, Enum.Material.Neon)
	elseif deco == "halo" then
		part(Vector3.new(0.12, 1.6, 1.6), CFrame.Angles(0, 0, math.rad(90)), rgb(255, 245, 190), Enum.Material.Neon, Enum.PartType.Cylinder)
	elseif deco == "corona" then
		part(Vector3.new(1.1, 0.35, 1.1), CFrame.new(0, -0.2, 0), gold, Enum.Material.Metal)
		for k = 0, 3 do
			local a = k * math.pi / 2
			part(Vector3.new(0.25, 0.45, 0.25), CFrame.new(math.cos(a) * 0.42, 0.15, math.sin(a) * 0.42) * CFrame.Angles(math.rad(45), a, 0), gold, Enum.Material.Metal)
		end
	end
	model.WorldPivot = CFrame.new()
	model.Parent = parent
	return model
end

return Skins

