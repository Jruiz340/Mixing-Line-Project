--[[
	DomoCielos / Logica
	Cuentas puras (sin servicios), para que se puedan probar fuera de Studio con Lune:
	orden de los cielos, reloj por el camino corto, retrasos de la ola, mezcla de colores y revisión de la Config.
]]

local Logica = {}

-- Índice del cielo con ese id (o nil).
function Logica.indice(cielos, id)
	for i, c in cielos do
		if c.id == id then
			return i
		end
	end
	return nil
end

-- El siguiente al tirar la palanca: 1, 2, ..., n, 1, ...
function Logica.siguiente(i, n)
	return (i % n) + 1
end

--[[
	ClockTime de a hacia b por el camino más corto (para que de la tarde a la noche no se pase por el mediodía).
	Devuelve la hora en la fracción u (0..1), siempre dentro de 0..24.
]]
function Logica.reloj(a, b, u)
	local d = ((b - a + 12) % 24) - 12
	return (a + d * u) % 24
end

--[[
	(18/11/2026, visto en Studio) Roblox OSCURECE el skybox con la hora: de noche
	(antes de ~6,6 o después de ~17,6) el cielo pintado sale negro. La hora que se
	pone en Lighting se lleva a la más cercana de esa ventana; lo oscuro de un cielo
	de noche lo da su luz (Brightness, Ambient...), no la hora.
]]
Logica.HORA_MIN, Logica.HORA_MAX = 6.6, 17.6
function Logica.relojVisible(h)
	if h >= Logica.HORA_MIN and h <= Logica.HORA_MAX then
		return h
	end
	local function dist(a, b)
		local d = math.abs(a - b) % 24
		return math.min(d, 24 - d)
	end
	return dist(h, Logica.HORA_MAX) <= dist(h, Logica.HORA_MIN) and Logica.HORA_MAX or Logica.HORA_MIN
end

function Logica.suave(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Logica.mezclar(c1, c2, u)
	return c1:Lerp(c2, u)
end

--[[
	Retrasos de la ola: cada panel cambia cuando le llega el frente, que avanza por el domo desde `origen`
	(un vector unitario desde el centro del domo). `posiciones` son los centros de los paneles.
	Devuelve una lista de retrasos en segundos (0 .. duracion), en el mismo orden.
]]
function Logica.retrasosOla(posiciones, centro, origen, duracion)
	local out = {}
	for i, p in posiciones do
		local d = p - centro
		if d.Magnitude < 1e-6 then
			out[i] = 0
		else
			local cosang = math.clamp(d.Unit:Dot(origen), -1, 1)
			out[i] = math.acos(cosang) / math.pi * duracion
		end
	end
	return out
end

-- Los 6 ids del skybox están puestos (si falta alguno no se cambia el skybox: quedaría una cara gris).
function Logica.skyboxCompleto(sb)
	if typeof(sb) ~= "table" then
		return false
	end
	for _, k in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do
		if typeof(sb[k]) ~= "string" or sb[k] == "" then
			return false
		end
	end
	return true
end

-- Un id de asset utilizable ("rbxassetid://123" o "rbxasset://...") o "" (sin poner).
function Logica.idValido(s)
	return typeof(s) == "string" and (s == "" or s:match("^rbxassetid://%d+$") ~= nil or s:match("^rbxasset://") ~= nil or s:match("^https?://") ~= nil)
end

--[[
	Revisa la Config y devuelve { errores = {...}, pendientes = {...} }.
	Errores: cosas que romperían el cambio de cielo. Pendientes: ids que Juan todavía tiene que poner.
]]
function Logica.revisar(Config)
	local errores, pendientes = {}, {}
	local vistos = {}
	if typeof(Config.cielos) ~= "table" or #Config.cielos == 0 then
		table.insert(errores, "no hay cielos")
		return { errores = errores, pendientes = pendientes }
	end
	for i, c in Config.cielos do
		local nombre = tostring(c.id or ("#" .. i))
		if typeof(c.id) ~= "string" or c.id == "" then
			table.insert(errores, "cielo " .. i .. " sin id")
		elseif vistos[c.id] then
			table.insert(errores, "id repetido: " .. c.id)
		end
		vistos[c.id or i] = true
		if typeof(c.luz) ~= "table" or typeof(c.luz.ClockTime) ~= "number" then
			table.insert(errores, nombre .. ": luz.ClockTime")
		end
		local v = c.vidrio
		if typeof(v) ~= "table" or typeof(v.Color) ~= "Color3" or typeof(v.Transparency) ~= "number" then
			table.insert(errores, nombre .. ": vidrio")
		elseif v.Transparency < 0 or v.Transparency > 1 then
			table.insert(errores, nombre .. ": vidrio.Transparency fuera de 0..1")
		end
		if v and v.textura and v.textura ~= "" and Config.texturas[v.textura] == nil then
			table.insert(errores, nombre .. ": textura desconocida " .. tostring(v.textura))
		end
		for k, id in (c.skybox or {}) do
			if not Logica.idValido(id) then
				table.insert(errores, nombre .. ": skybox." .. k .. " no parece un id")
			end
		end
		-- (Mixing Line) el cielo con `tema` es el de siempre del lobby: no lleva skybox propio
		if not c.tema and not Logica.skyboxCompleto(c.skybox) then
			table.insert(pendientes, nombre .. ": faltan ids del skybox")
		end
		if not Logica.idValido(c.musica) then
			table.insert(errores, nombre .. ": musica no parece un id")
		elseif c.musica == "" then
			table.insert(pendientes, nombre .. ": falta la música")
		end
	end
	if Config.cieloInicial and not vistos[Config.cieloInicial] then
		table.insert(errores, "cieloInicial no existe: " .. tostring(Config.cieloInicial))
	end
	for k, id in Config.texturas or {} do
		if not Logica.idValido(id) then
			table.insert(errores, "textura " .. k .. " no parece un id")
		elseif id == "" then
			table.insert(pendientes, "textura de vidrio " .. k)
		end
	end
	return { errores = errores, pendientes = pendientes }
end

-- Ángulo de la aguja del dial para el cielo i de n (0 = arriba, gira a la derecha visto de frente).
function Logica.anguloAguja(i, n)
	return (i - 1) * 360 / n -- positivo en Z = sentido horario visto de frente (los pips van así)
end

return Logica
