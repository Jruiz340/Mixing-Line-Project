--[[
	TIRA DE FOTOGRAMAS DE UN NIVEL, SIN STUDIO (11/11/2026).

	El dueño, tras varias vueltas a Ruta de Ámbar: "el nivel es una completa
	mierda... sal de esa zona de confort y busca soluciones". El fallo de
	fondo: diseñaba a ciegas (un cuaderno, 15 minutos de espera y tres
	capturas sueltas de Studio, cuando Studio quería). Esto me da ojos: lee
	el nivel (los DATOS), corre la simulación del juego (Run) con su
	solución, coloca la cámara como el juego (claves CameraKey) y DIBUJA
	cada fotograma con un rasterizador propio. Sale una hoja PNG con N
	fotogramas seguidos, en el formato del móvil del dueño (apaisado 2,2:1).

	No es Studio: las piezas son cajas con sombreado por cara y bruma; los
	modelos (prefabs) salen como una caja de su tamaño; cuñas, cilindros y
	bolas, como cajas. Lo que se forma por cercanía (Area) aparece cuando la
	línea está a esa distancia; lo que sale por tiempo (At), cuando toca.
	Para juzgar ritmo, composición, densidad, color y cámara, vale.

	Uso, desde dancing-line:
	  lune run tools/ver/tira.luau RutaDeAmbar            (24 fotogramas, todo el nivel)
	  lune run tools/ver/tira.luau RutaDeAmbar 12 30 16   (del segundo 12 al 30, 16 fotogramas)
	  lune run tools/ver/tira.luau ruta/al/archivo.luau ...
	Escribe tools/ver/salida/tira_<nombre>.png.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3

local args = process.args
local id = args[1] or "RutaDeAmbar"
local path = fs.isFile(id) and id or ("src/ReplicatedStorage/DancingLine/Levels/" .. id .. ".luau")
local name = string.match(id, "([%w_]+)%.luau$") or id
local level = luau.load(fs.readFile(path), { debugName = name })()
local Run = luau.load(fs.readFile("src/ReplicatedStorage/DancingLine/Run.luau"), { environment = { Vector3 = Vector3 } })()
local T0 = tonumber(args[2]) or 1
local T1 = tonumber(args[3]) or ((level.length or 120) - 1)
local N = tonumber(args[4]) or 24
local COLS = tonumber(args[5]) or 6
local FW, FH = tonumber(args[6]) or 440, tonumber(args[7]) or 200

local MODELS = {}
pcall(function()
	MODELS = serde.decode("json", fs.readFile("tools/levels/modelos/modelos.json"))
end)

----------------------------------------------------------------------
-- El nivel: piezas, mundo para la simulación, claves
----------------------------------------------------------------------

local parts = {} -- { p, s, r, c, tr, a (anim efectiva), solid }
local world = {
	start = { x = 0, z = 0, y = 1, dir = Vector3.new(1, 0, 0) }, finishes = {}, speed = (level.studsPerBeat or 12) * (level.bpm or 120) / 60,
	floors = {}, solids = {}, turns = {}, turnTimes = {}, boosts = {}, jumps = {}, times = {},
	diamonds = {}, crowns = {}, hearts = {}, deathY = -1000,
}
local camKeys, skyKeys = {}, {}
local lowest = 0
local function addPart(o, inherited)
	local a = o.a or {}
	if a.CameraKey then
		table.insert(camKeys, { t = a.At or 0, offset = a.Offset, fov = a.Fov, look = a.LookAhead, blend = a.Blend or 1, roll = a.Roll or 0 })
		return
	end
	if a.SkyKey then
		table.insert(skyKeys, { t = a.At or 0, fog = a.Fog, blend = a.Blend or 1 })
		return
	end
	local hx, hz = o.s[1] / 2, o.s[3] / 2
	local box = { x0 = o.p[1] - hx, x1 = o.p[1] + hx, z0 = o.p[3] - hz, z1 = o.p[3] + hz, y = o.p[2] + o.s[2] / 2, y0 = o.p[2] - o.s[2] / 2 }
	if a.Floor then
		table.insert(world.floors, box)
		lowest = math.min(lowest, box.y)
	end
	if a.Solid then
		table.insert(world.solids, box)
	end
	if a.Finish then
		table.insert(world.finishes, box)
	end
	if a.Jump then
		box.rise = a.Rise or 14
		table.insert(world.jumps, box)
	end
	if a.TurnHere then
		local tb = table.clone(box)
		tb.side = a.TurnHere
		table.insert(world.turns, tb)
	end
	if a.SpeedWhen then
		table.insert(world.times, { t = a.At or 0, speed = a.SpeedWhen })
	end
	if a.Diamond then
		table.insert(world.diamonds, { x = o.p[1], z = o.p[3], y = o.p[2] })
	end
	if a.Crown then
		table.insert(world.crowns, { x = o.p[1], z = o.p[3], y = o.p[2] })
	end
	local marker = a.Start or a.Finish or a.Jump == nil and (a.TurnHere or a.SpeedWhen or a.Checkpoint or a.Emit or a.Sfx or a.Text or a.Target ~= nil)
	if a.Backdrop or marker or (o.tr or 0) >= 0.95 then
		return
	end
	local anim = (a.Anim and a) or inherited
	local c = o.c or { 200, 200, 200 }
	if a.Diamond then
		c = { 255, 196, 70 }
	elseif a.Crown then
		c = { 255, 220, 60 }
	end
	table.insert(parts, { p = o.p, s = o.s, r = o.r or { 0, 0, 0 }, c = c, anim = anim, gem = a.Diamond or a.Crown })
end
for _, o in ipairs(level.scene.objects) do
	if o.t == "model" then
		for _, q in ipairs(o.parts) do
			addPart(q, o.a and o.a.Anim and o.a or nil)
		end
	elseif o.t == "prefab" then
		local m = MODELS[o.name]
		local sc = o.sc or 1
		local size = m and m.size or { 6, 6, 6 }
		-- (un modelo: una caja de su tamaño, con rayas para distinguirla)
		table.insert(parts, { p = { o.p[1], o.p[2] + size[2] * sc / 2, o.p[3] }, s = { size[1] * sc, size[2] * sc, size[3] * sc }, r = o.r or { 0, 0, 0 },
			c = { 236, 120, 150 }, anim = o.a and o.a.Anim and o.a or nil, prefab = true })
	else
		addPart(o)
	end
end
table.sort(world.times, function(a, b)
	return a.t < b.t
end)
table.sort(camKeys, function(a, b)
	return a.t < b.t
end)
table.sort(skyKeys, function(a, b)
	return a.t < b.t
end)
world.deathY = lowest - Run.FALL_OUT
print(string.format("%s: %d piezas que se ven, %d suelos, %d claves de cámara, %d de cielo", name, #parts, #world.floors, #camKeys, #skyKeys))

local function lerp(a, b, k)
	return a + (b - a) * k
end
-- El valor de una clave en t: la última que empezó, llegando desde la anterior en `blend` s.
local function keyAt(keys, t, get, base)
	local value = base
	for _, k in ipairs(keys) do
		local v = get(k)
		if v ~= nil then
			if t >= k.t + k.blend then
				value = v
			elseif t >= k.t then
				local f = (t - k.t) / math.max(k.blend, 1e-3)
				if type(v) == "table" then
					local out = {}
					for i = 1, #v do
						out[i] = lerp((value or v)[i], v[i], f)
					end
					value = out
				else
					value = lerp(value or v, v, f)
				end
			end
		end
	end
	return value
end

----------------------------------------------------------------------
-- El rasterizador
----------------------------------------------------------------------

local W, H = FW, FH
local color = buffer.create(W * H * 3)
local depth = table.create(W * H, math.huge)
local function clear(sky)
	for i = 0, W * H - 1 do
		buffer.writeu8(color, i * 3, sky[1])
		buffer.writeu8(color, i * 3 + 1, sky[2])
		buffer.writeu8(color, i * 3 + 2, sky[3])
		depth[i + 1] = math.huge
	end
end
-- un triángulo en pantalla (x, y en píxeles; z = profundidad), color plano
local function tri(x0, y0, z0, x1, y1, z1, x2, y2, z2, r, g, b)
	local minX = math.max(0, math.floor(math.min(x0, x1, x2)))
	local maxX = math.min(W - 1, math.ceil(math.max(x0, x1, x2)))
	local minY = math.max(0, math.floor(math.min(y0, y1, y2)))
	local maxY = math.min(H - 1, math.ceil(math.max(y0, y1, y2)))
	if minX > maxX or minY > maxY then
		return
	end
	local area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
	if math.abs(area) < 1e-6 then
		return
	end
	local inv = 1 / area
	for y = minY, maxY do
		local py = y + 0.5
		local row = y * W
		for x = minX, maxX do
			local px = x + 0.5
			local w0 = ((x1 - px) * (y2 - py) - (x2 - px) * (y1 - py)) * inv
			local w1 = ((x2 - px) * (y0 - py) - (x0 - px) * (y2 - py)) * inv
			local w2 = 1 - w0 - w1
			if w0 >= 0 and w1 >= 0 and w2 >= 0 then
				local z = w0 * z0 + w1 * z1 + w2 * z2
				local i = row + x
				if z < depth[i + 1] then
					depth[i + 1] = z
					buffer.writeu8(color, i * 3, r)
					buffer.writeu8(color, i * 3 + 1, g)
					buffer.writeu8(color, i * 3 + 2, b)
				end
			end
		end
	end
end

local NEAR = 0.6
local LIGHT = Vector3.new(-0.45, 0.8, -0.3).Unit
local cam = { pos = Vector3.zero, right = Vector3.xAxis, up = Vector3.yAxis, fwd = Vector3.zAxis, f = 1 }
local function setCamera(pos, target, fovDeg, rollDeg)
	local fwd = (target - pos).Unit
	local right = fwd:Cross(Vector3.yAxis).Unit
	local up = right:Cross(fwd).Unit
	if rollDeg and rollDeg ~= 0 then
		local a = math.rad(rollDeg)
		local c, s = math.cos(a), math.sin(a)
		right, up = right * c + up * s, up * c - right * s
	end
	cam.pos, cam.right, cam.up, cam.fwd = pos, right, up, fwd
	cam.f = (H / 2) / math.tan(math.rad(fovDeg) / 2)
end
-- una cara (4 vértices del mundo) con su color: recorte contra el plano cercano y a triángulos
local function quad(v, r, g, b)
	local pts = {}
	for i = 1, 4 do
		local d = v[i] - cam.pos
		pts[i] = { d:Dot(cam.right), d:Dot(cam.up), d:Dot(cam.fwd) }
	end
	local out = {}
	for i = 1, 4 do
		local a, c = pts[i], pts[i % 4 + 1]
		local ina, inc = a[3] >= NEAR, c[3] >= NEAR
		if ina then
			table.insert(out, a)
		end
		if ina ~= inc then
			local k = (NEAR - a[3]) / (c[3] - a[3])
			table.insert(out, { a[1] + (c[1] - a[1]) * k, a[2] + (c[2] - a[2]) * k, NEAR })
		end
	end
	if #out < 3 then
		return
	end
	local sx, sy, sz = {}, {}, {}
	for i, p in ipairs(out) do
		sx[i] = W / 2 + p[1] / p[3] * cam.f
		sy[i] = H / 2 - p[2] / p[3] * cam.f
		sz[i] = p[3]
	end
	for i = 2, #out - 1 do
		tri(sx[1], sy[1], sz[1], sx[i], sy[i], sz[i], sx[i + 1], sy[i + 1], sz[i + 1], r, g, b)
	end
end

local FACES = { -- (eje, signo, los 4 vértices en signos de (x, y, z))
	{ 2, 1, { { -1, 1, -1 }, { 1, 1, -1 }, { 1, 1, 1 }, { -1, 1, 1 } } },
	{ 2, -1, { { -1, -1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { 1, -1, -1 } } },
	{ 1, 1, { { 1, -1, -1 }, { 1, -1, 1 }, { 1, 1, 1 }, { 1, 1, -1 } } },
	{ 1, -1, { { -1, -1, -1 }, { -1, 1, -1 }, { -1, 1, 1 }, { -1, -1, 1 } } },
	{ 3, 1, { { -1, -1, 1 }, { -1, 1, 1 }, { 1, 1, 1 }, { 1, -1, 1 } } },
	{ 3, -1, { { -1, -1, -1 }, { 1, -1, -1 }, { 1, 1, -1 }, { -1, 1, -1 } } },
}
local function axes(r)
	if r[1] == 0 and r[2] == 0 and r[3] == 0 then
		return Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	end
	local cf = roblox.CFrame.fromOrientation(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
	return cf.XVector, cf.YVector, cf.ZVector
end
local function drawBox(center, size, r, c, fog, fogColor)
	local ax, ay, az = axes(r)
	local hx, hy, hz = ax * (size[1] / 2), ay * (size[2] / 2), az * (size[3] / 2)
	local normals = { ax, ay, az }
	for _, face in ipairs(FACES) do
		local n = normals[face[1]] * face[2]
		local half = (face[1] == 1 and hx or (face[1] == 2 and hy or hz)) * face[2]
		if (cam.pos - (center + half)):Dot(n) > 0 then
			local v = {}
			for i, sgn in ipairs(face[3]) do
				v[i] = center + hx * sgn[1] + hy * sgn[2] + hz * sgn[3]
			end
			local shade = 0.52 + 0.5 * math.max(0, n:Dot(LIGHT)) + (n.Y < -0.5 and -0.1 or 0)
			local k = fog
			quad(v,
				math.clamp(math.floor(lerp(c[1] * shade, fogColor[1], k)), 0, 255),
				math.clamp(math.floor(lerp(c[2] * shade, fogColor[2], k)), 0, 255),
				math.clamp(math.floor(lerp(c[3] * shade, fogColor[3], k)), 0, 255))
		end
	end
end

----------------------------------------------------------------------
-- Un fotograma
----------------------------------------------------------------------

local theme = { fog = { 214, 232, 240 } }
local ENTRY = { rise = true, appear = true, slide = true, grow = true, move = false }
local function visible(q, t, head)
	local a = q.anim
	if not a then
		return true
	end
	if a.Area then
		-- (se forma al acercarse: ya está cuando la línea está a menos de Area - Spread)
		local d = math.sqrt((q.p[1] - head.X) ^ 2 + (q.p[3] - head.Z) ^ 2)
		return d < a.Area - (a.Spread or a.Area / 2) * 0.5
	end
	if a.Anim == "drop" or a.Anim == "vanish" then
		return t < (a.At or 0) + (a.Duration or 0.6) * 0.6
	end
	if ENTRY[a.Anim] then
		return t >= (a.At or 0) + (a.Duration or 0.6) * 0.5
	end
	return true
end
local function frame(t)
	local s = Run.new(world)
	Run.advance(s, t, level.solution)
	local head = Vector3.new(s.pos.X, s.y or 0, s.pos.Z)
	local look = (s.dir + Run.rotate(s.dir, s.side or 1)).Unit
	local offset = keyAt(camKeys, t, function(k)
		return k.offset
	end, { -17, 34, -17 })
	local fov = keyAt(camKeys, t, function(k)
		return k.fov
	end, 60)
	local ahead = keyAt(camKeys, t, function(k)
		return k.look
	end, 4)
	local roll = keyAt(camKeys, t, function(k)
		return k.roll
	end, 0)
	local sky = keyAt(skyKeys, t, function(k)
		return k.fog
	end, theme.fog)
	-- el offset está pensado para la diagonal (1,0,1): se gira con el rumbo
	local a = math.atan2(look.X, look.Z) - math.atan2(1, 1)
	local c, sn = math.cos(a), math.sin(a)
	local off = Vector3.new(offset[1] * c + offset[3] * sn, offset[2], offset[3] * c - offset[1] * sn)
	setCamera(head + off, head + look * ahead, fov, roll)
	clear(sky)
	for _, q in ipairs(parts) do
		local dx, dz = q.p[1] - head.X, q.p[3] - head.Z
		local d2 = dx * dx + dz * dz
		local reach = math.max(q.s[1], q.s[3]) / 2
		if d2 < (430 + reach) ^ 2 and visible(q, t, head) then
			local dist = math.sqrt(d2)
			local fog = math.clamp((dist - 90) / 310, 0, 1) * 0.92
			drawBox(Vector3.new(q.p[1], q.p[2], q.p[3]), q.s, q.r, q.c, fog, sky)
		end
	end
	-- la estela y la cabeza (lo único de color fuerte)
	local TRAIL = { 36, 190, 168 }
	local prev = nil
	for _, p in ipairs(s.path) do
		if prev and prev.kind ~= "air" and (p.kind == "turn" or p.kind == "air" or p.kind == "step") then
			local a0, b0 = prev.pos, p.pos
			local mid = (a0 + b0) / 2
			local len = (b0 - a0).Magnitude
			if len > 0.05 then
				local alongX = math.abs(b0.X - a0.X) > math.abs(b0.Z - a0.Z)
				drawBox(Vector3.new(mid.X, (prev.y or 0) + 0.7, mid.Z), alongX and { len + 2.8, 1.4, 2.8 } or { 2.8, 1.4, len + 2.8 }, { 0, 0, 0 }, TRAIL, 0, sky)
			end
		end
		if p.kind == "start" or p.kind == "turn" or p.kind == "land" or p.kind == "step" or p.kind == "air" then
			prev = p
		end
	end
	if prev and not s.air then
		local a0 = prev.pos
		local mid = (a0 + s.pos) / 2
		local len = (s.pos - a0).Magnitude
		local alongX = math.abs(s.pos.X - a0.X) > math.abs(s.pos.Z - a0.Z)
		drawBox(Vector3.new(mid.X, (s.y or 0) + 0.7, mid.Z), alongX and { len + 2.8, 1.4, 2.8 } or { 2.8, 1.4, len + 2.8 }, { 0, 0, 0 }, TRAIL, 0, sky)
	end
	drawBox(Vector3.new(head.X, (s.y or 0) + 1.4, head.Z), { 2.8, 2.8, 2.8 }, { 0, 0, 0 }, { 60, 220, 196 }, 0, sky)
	return s.over
end

----------------------------------------------------------------------
-- La hoja y el PNG
----------------------------------------------------------------------

local ROWS = math.ceil(N / COLS)
local GAP = 4
local SW, SH = COLS * (W + GAP) - GAP, ROWS * (H + GAP) - GAP
local sheet = buffer.create(SW * SH * 3)
buffer.fill(sheet, 0, 17)
local t00 = os.clock()
for i = 0, N - 1 do
	local t = N == 1 and T0 or (T0 + (T1 - T0) * i / (N - 1))
	local over = frame(t)
	local ox, oy = (i % COLS) * (W + GAP), math.floor(i / COLS) * (H + GAP)
	for y = 0, H - 1 do
		buffer.copy(sheet, ((oy + y) * SW + ox) * 3, color, y * W * 3, W * 3)
	end
	-- una marca del tiempo: una barra de 1 px por segundo (blanca; cada 10 s, un corte)
	local secs = math.floor(t)
	for x = 0, math.min(secs * 2, W - 1) do
		if (x // 2) % 10 ~= 9 then
			local at = ((oy + H - 3) * SW + ox + x) * 3
			for yy = 0, 1 do
				buffer.writeu8(sheet, at + yy * SW * 3, 255)
				buffer.writeu8(sheet, at + yy * SW * 3 + 1, 255)
				buffer.writeu8(sheet, at + yy * SW * 3 + 2, over and 60 or 255)
			end
		end
	end
	print(string.format("  fotograma %d/%d  t=%.1f s%s", i + 1, N, t, over and ("  (" .. tostring(over) .. ")") or ""))
end

local function crc32(str)
	local crc = 0xFFFFFFFF
	for i = 1, #str do
		crc = bit32.bxor(crc, string.byte(str, i))
		for _ = 1, 8 do
			local mask = bit32.band(crc, 1) ~= 0 and 0xEDB88320 or 0
			crc = bit32.bxor(bit32.rshift(crc, 1), mask)
		end
	end
	return bit32.bxor(crc, 0xFFFFFFFF)
end
local function chunk(kind, data)
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end
local raw = buffer.create(SH * (SW * 3 + 1))
for y = 0, SH - 1 do
	buffer.writeu8(raw, y * (SW * 3 + 1), 0)
	buffer.copy(raw, y * (SW * 3 + 1) + 1, sheet, y * SW * 3, SW * 3)
end
local png = "\137PNG\r\n\26\n"
	.. chunk("IHDR", string.pack(">I4I4BBBBB", SW, SH, 8, 2, 0, 0, 0))
	.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
	.. chunk("IEND", "")
fs.writeDir("tools/ver/salida")
local out = "tools/ver/salida/tira_" .. name .. ".png"
fs.writeFile(out, png)
print(string.format("%s  (%dx%d, %d fotogramas, %.1f s)", out, SW, SH, N, os.clock() - t00))
