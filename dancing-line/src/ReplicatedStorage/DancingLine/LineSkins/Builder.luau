--!nonstrict
--[[
	LineSkins / Builder
	-------------------
	Construye la geometría de una skin en "espacio unidad":
	  * La línea de Dancing Line mide 1 x 1 de sección.
	  * El origen (0,0,0) es el CENTRO de la cabeza de la línea.
	  * El suelo está en y = -0.5 y la cara superior de la línea en y = +0.5.
	  * La skin "mira" hacia -Z (LookVector de Roblox). +X es la derecha.

	Todo lo que se crea aquí se escala automáticamente con `scale`
	(tamaños, posiciones, partículas, luces y trails).

	Las piezas se agrupan en "huesos" (bones). Cada hueso tiene una
	transformación de reposo relativa a su padre; la animación procedural
	mueve los huesos y el Runtime recoloca todas las piezas con BulkMoveTo.
	Todas las piezas son Anchored, sin colisión ni consultas (CanQuery=false):
	son 100 % cosméticas.
]]

local Builder = {}
Builder.__index = Builder

local V3 = Vector3.new
local CF = CFrame.new
local rad = math.rad

Builder.TEXTURES = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
	spark = "rbxasset://textures/particles/fire_sparks_main.dds",
}

---------------------------------------------------------------- utilidades

-- Ángulos en grados -> CFrame (orden XYZ, igual que CFrame.Angles).
function Builder.A(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end
local A = Builder.A

-- "#RRGGBB" o Color3 -> Color3
local colorCache = {}
local function col(c)
	if typeof(c) == "Color3" then
		return c
	end
	if type(c) == "string" then
		local cached = colorCache[c]
		if cached then
			return cached
		end
		local hex = c:gsub("#", "")
		if #hex == 3 then
			hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2)
		end
		local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
		assert(r and g and b, "Color hex inválido: " .. c)
		local out = Color3.fromRGB(r, g, b)
		colorCache[c] = out
		return out
	end
	error("Color inválido: " .. tostring(c))
end
Builder.col = col

local function toCF(x)
	if x == nil then
		return CFrame.identity
	end
	if typeof(x) == "Vector3" then
		return CF(x)
	end
	return x
end
Builder.toCF = toCF

-- Base ortonormal cuyo eje X apunta en `dir`.
local function frameX(pos, dir)
	dir = dir.Unit
	local hint = math.abs(dir.Y) > 0.98 and V3(0, 0, 1) or V3(0, 1, 0)
	local z = dir:Cross(hint).Unit
	local y = z:Cross(dir)
	return CFrame.fromMatrix(pos, dir, y, z)
end
Builder.frameX = frameX

-- Curva de Bézier cúbica: devuelve n+1 puntos.
function Builder.bezier(p0, p1, p2, p3, n)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local u = 1 - t
		pts[#pts + 1] = p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
	end
	return pts
end

local function shade(c, k)
	c = col(c)
	if k >= 0 then
		return c:Lerp(Color3.new(1, 1, 1), k)
	end
	return c:Lerp(Color3.new(0, 0, 0), -k)
end
Builder.shade = shade

---------------------------------------------------------------- creación

function Builder.new(scale, model)
	local self = setmetatable({}, Builder)
	self.scale = scale or 1
	self.model = model
	self.bones = { { name = "root", parent = 0, rest = CFrame.identity } }
	self.boneIndex = { root = 1 }
	self.parts = {}
	self.refs = {}
	self.collecting = {}
	self.count = 0
	self.matDefault = "SmoothPlastic"
	return self
end

-- Escala la traslación de un CFrame en espacio unidad.
function Builder:sc(cf)
	if self.scale == 1 then
		return cf
	end
	return CF(cf.Position * self.scale) * cf.Rotation
end

--[[ Crea un hueso.
	name    : nombre único
	parent  : nombre del hueso padre (nil = "root")
	rest    : Vector3 o CFrame de reposo relativo al padre ]]
function Builder:bone(name, parent, rest)
	assert(self.boneIndex[name] == nil, "Hueso duplicado: " .. name)
	local pIdx = self.boneIndex[parent or "root"]
	assert(pIdx, "Hueso padre inexistente: " .. tostring(parent))
	local idx = #self.bones + 1
	self.bones[idx] = { name = name, parent = pIdx, rest = self:sc(toCF(rest)) }
	self.boneIndex[name] = idx
	return name
end

function Builder:ref(name, obj)
	local list = self.refs[name]
	if not list then
		list = {}
		self.refs[name] = list
	end
	list[#list + 1] = obj
	return obj
end

-- Todo lo creado dentro de fn queda registrado bajo la referencia `name`.
function Builder:collect(name, fn)
	table.insert(self.collecting, name)
	fn()
	table.remove(self.collecting)
end

function Builder:_register(obj)
	for _, name in ipairs(self.collecting) do
		self:ref(name, obj)
	end
end

local SURF = Enum.SurfaceType.Smooth

function Builder:_part(boneName, className, shape, size, cf, color, mat, alpha, hidden)
	local bIdx = self.boneIndex[boneName or "root"]
	assert(bIdx, "Hueso inexistente: " .. tostring(boneName))
	cf = toCF(cf)
	local s = self.scale
	local p = Instance.new(className)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = SURF
	p.BottomSurface = SURF
	if shape == "Ball" or shape == "Cylinder" then
		p.Shape = Enum.PartType[shape]
	end
	local scaled = size * s
	p.Size = scaled
	p.Color = col(color or "#ffffff")
	local m = mat or self.matDefault
	-- (12/11/2026) sin neón: el dueño, "algunas líneas y personajes generan
	-- efectos de luz o neón que afectan el gameplay y la tienda física,
	-- quita esos efectos de luz". Las piezas de neón quedan con su color, mate.
	if m == "Neon" then
		m = "SmoothPlastic"
	end
	p.Material = Enum.Material[m]
	p.Transparency = hidden and 1 or (alpha or 0)
	p.CastShadow = (not hidden) and (alpha or 0) < 0.5 and m ~= "Neon" and size.Magnitude > 0.45
	self.count += 1
	p.Name = (boneName or "root") .. "_" .. self.count
	if shape == "Mesh" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.Parent = self.model
	local rot = cf.Rotation
	local rec = {
		inst = p,
		bone = bIdx,
		cf = self:sc(cf),
		pos = cf.Position * s,
		rot = rot,
		ax = rot.RightVector,
		ay = rot.UpVector,
		az = rot.ZVector,
		size = scaled,
		shape = shape or "Block",
		alpha = hidden and 1 or (alpha or 0),
		hidden = hidden or false,
	}
	self.parts[#self.parts + 1] = rec
	self:_register(p)
	return p
end

---------------------------------------------------------------- primitivas

-- Caja. size: Vector3; cf: Vector3|CFrame
function Builder:box(bone, size, cf, color, mat, alpha)
	return self:_part(bone, "Part", nil, size, cf, color, mat, alpha)
end

-- Esfera perfecta (Part Ball). d = diámetro
function Builder:ball(bone, d, pos, color, mat, alpha)
	return self:_part(bone, "Part", "Ball", V3(d, d, d), pos, color, mat, alpha)
end

-- Elipsoide (SpecialMesh Sphere). Admite estiramiento no uniforme.
function Builder:ellipsoid(bone, size, cf, color, mat, alpha)
	return self:_part(bone, "Part", "Mesh", size, cf, color, mat, alpha)
end

-- Cilindro: eje a lo largo del X local de cf. len = largo, d = diámetro
function Builder:cyl(bone, len, d, cf, color, mat, alpha)
	return self:_part(bone, "Part", "Cylinder", V3(len, d, d), cf, color, mat, alpha)
end

-- Disco plano centrado en pos, con su cara mirando hacia `normal`.
function Builder:disc(bone, pos, normal, d, thick, color, mat, alpha)
	return self:_part(bone, "Part", "Cylinder", V3(thick or 0.02, d, d), frameX(pos, normal), color, mat, alpha)
end

-- Cuña (WedgePart). Cara vertical en +Z, rampa subiendo hacia +Z.
function Builder:wedge(bone, size, cf, color, mat, alpha)
	return self:_part(bone, "WedgePart", nil, size, cf, color, mat, alpha)
end

-- Barra cilíndrica entre dos puntos.
function Builder:rod(bone, p0, p1, d, color, mat, alpha)
	local dir = p1 - p0
	local len = dir.Magnitude
	if len < 1e-4 then
		return self:ball(bone, d, p0, color, mat, alpha)
	end
	return self:_part(bone, "Part", "Cylinder", V3(len, d, d), frameX((p0 + p1) / 2, dir), color, mat, alpha)
end

-- Cápsula (barra + esferas en los extremos). Ideal para extremidades.
function Builder:capsule(bone, p0, p1, d, color, mat, alpha)
	self:rod(bone, p0, p1, d, color, mat, alpha)
	self:ball(bone, d, p0, color, mat, alpha)
	return self:ball(bone, d, p1, color, mat, alpha)
end

-- Tubo suave por una lista de puntos. d puede ser número o función(t 0..1)
function Builder:tube(bone, pts, d, color, mat, alpha, caps)
	local n = #pts
	for i = 1, n - 1 do
		local d0 = type(d) == "function" and d((i - 1) / (n - 1)) or d
		local d1 = type(d) == "function" and d(i / (n - 1)) or d
		local dm = (d0 + d1) / 2
		self:rod(bone, pts[i], pts[i + 1], dm, color, mat, alpha)
		if i > 1 or caps ~= false then
			self:ball(bone, d0, pts[i], color, mat, alpha)
		end
	end
	if caps ~= false then
		local dl = type(d) == "function" and d(1) or d
		self:ball(bone, dl, pts[n], color, mat, alpha)
	end
end

-- Cono afilado/tronco con cilindros apilados (cuernos, picos, garras).
function Builder:taper(bone, p0, p1, d0, d1, steps, color, mat, alpha)
	steps = steps or 4
	for i = 0, steps - 1 do
		local t0, t1 = i / steps, (i + 1) / steps
		local a, b = p0:Lerp(p1, t0), p0:Lerp(p1, t1)
		local dd = d0 + (d1 - d0) * ((t0 + t1) / 2)
		self:rod(bone, a, b, math.max(dd, 0.01), color, mat, alpha)
	end
end

-- Triángulo con 2 WedgeParts (algoritmo clásico). thick = grosor
function Builder:tri(bone, a, b, c, color, mat, alpha, thick)
	thick = thick or 0.03
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local cr = ac:Cross(ab)
	if cr.Magnitude < 1e-6 or bc.Magnitude < 1e-6 then
		return nil
	end
	local right = cr.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local w1 = self:_part(bone, "WedgePart", nil, V3(thick, height, math.abs(ab:Dot(back))),
		CFrame.fromMatrix((a + b) / 2, right, up, back), color, mat, alpha)
	local w2 = self:_part(bone, "WedgePart", nil, V3(thick, height, math.abs(ac:Dot(back))),
		CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, mat, alpha)
	return w1, w2
end

-- Cuadrilátero (a,b,c,d en orden) = 2 triángulos
function Builder:quad(bone, a, b, c, d, color, mat, alpha, thick)
	self:tri(bone, a, b, c, color, mat, alpha, thick)
	self:tri(bone, a, c, d, color, mat, alpha, thick)
end

-- Polígono en abanico desde un centro.
function Builder:fan(bone, center, pts, color, mat, alpha, thick, closed)
	local n = #pts
	local last = closed == false and n - 1 or n
	for i = 1, last do
		local j = i % n + 1
		self:tri(bone, center, pts[i], pts[j], color, mat, alpha, thick)
	end
end

-- Cono real hecho de triángulos (base circular -> punta).
function Builder:cone(bone, base, tip, radius, sides, color, mat, alpha, capColor)
	sides = sides or 8
	local cfb = frameX(base, tip - base)
	local ring = {}
	for i = 1, sides do
		local a = (i - 1) / sides * math.pi * 2
		ring[i] = cfb * V3(0, math.cos(a) * radius, math.sin(a) * radius)
	end
	for i = 1, sides do
		self:tri(bone, ring[i], ring[i % sides + 1], tip, color, mat, alpha)
	end
	if capColor ~= false then
		self:fan(bone, base, ring, capColor or color, mat, alpha)
	end
end

-- Prisma / cristal: columna de `sides` lados con punta piramidal.
function Builder:crystal(bone, base, dir, radius, height, tipH, sides, color, mat, alpha, bottomTip)
	sides = sides or 6
	local cfb = frameX(base, dir)
	local axis = cfb.RightVector
	local lo, hi = {}, {}
	for i = 1, sides do
		local a = (i - 1) / sides * math.pi * 2
		local off = cfb.UpVector * (math.cos(a) * radius) + cfb.ZVector * (math.sin(a) * radius)
		lo[i] = base + off
		hi[i] = base + off + axis * height
	end
	local tip = base + axis * (height + tipH)
	for i = 1, sides do
		local j = i % sides + 1
		local c = shade(color, (i % 2 == 0) and 0.12 or -0.05)
		self:quad(bone, lo[i], lo[j], hi[j], hi[i], c, mat, alpha)
		self:tri(bone, hi[i], hi[j], tip, shade(color, 0.2), mat, alpha)
	end
	if bottomTip then
		local btip = base - axis * bottomTip
		for i = 1, sides do
			self:tri(bone, lo[i], lo[i % sides + 1], btip, shade(color, -0.12), mat, alpha)
		end
	elseif bottomTip ~= false then
		self:fan(bone, base, lo, shade(color, -0.15), mat, alpha)
	end
	return tip
end

-- Anillo / toroide hecho de segmentos. El anillo vive en el plano XZ de cf.
function Builder:ring(bone, cf, radius, thick, segs, color, mat, alpha, a0, a1)
	cf = toCF(cf)
	segs = segs or 16
	a0 = a0 or 0
	a1 = a1 or 360
	local full = (a1 - a0) >= 359.9
	local pts = {}
	for i = 0, segs do
		local a = rad(a0 + (a1 - a0) * i / segs)
		pts[#pts + 1] = cf * V3(math.cos(a) * radius, 0, math.sin(a) * radius)
	end
	for i = 1, segs do
		self:rod(bone, pts[i], pts[i + 1], thick, color, mat, alpha)
		self:ball(bone, thick, pts[i], color, mat, alpha)
	end
	if not full then
		self:ball(bone, thick, pts[segs + 1], color, mat, alpha)
	end
	return pts
end

--[[ Ojo detallado: esclerótica, iris, pupila y brillo.
	opts = { iris, pupil, white, look (Vector3 dirección), highlight=true, lid (color párpado) } ]]
function Builder:eye(bone, pos, d, opts)
	opts = opts or {}
	local look = (opts.look or V3(0, 0, -1)).Unit
	self:ball(bone, d, pos, opts.white or "#fbfbf6", "SmoothPlastic")
	local front = pos + look * (d * 0.47)
	self:disc(bone, front, look, d * 0.62, d * 0.06, opts.iris or "#3a2a1a", "SmoothPlastic")
	self:disc(bone, front + look * (d * 0.02), look, d * 0.36, d * 0.05, opts.pupil or "#0d0d10", "SmoothPlastic")
	if opts.highlight ~= false then
		local up = V3(0, 1, 0)
		local side = look:Cross(up)
		if side.Magnitude < 0.01 then
			side = V3(1, 0, 0)
		end
		side = side.Unit
		self:ball(bone, d * 0.18, front + look * (d * 0.05) + up * (d * 0.16) + side * (d * 0.12), "#ffffff", "Neon")
		self:ball(bone, d * 0.08, front + look * (d * 0.05) - up * (d * 0.12) - side * (d * 0.1), "#ffffff", "Neon")
	end
	if opts.lid then
		self:ellipsoid(bone, V3(d * 1.08, d * 0.55, d * 1.08), CF(pos + V3(0, d * 0.28, 0)), opts.lid, opts.lidMat or "SmoothPlastic")
	end
end

---------------------------------------------------------------- pixel art / vóxel

--[[ Dibuja una imagen de píxeles sobre una superficie plana.
	cf    : CFrame del centro de la imagen. X = derecha de la imagen, Y = arriba,
	        Z = normal hacia afuera (la imagen se pega en +Z).
	px    : tamaño de un píxel (espacio unidad)
	rows  : lista de strings, la primera es la fila de ARRIBA. "." = vacío.
	pal   : char -> color "#hex" | Color3 | { color, material }
	skip  : char que NO se dibuja (normalmente el color base de la caja)
	Los píxeles iguales se fusionan en rectángulos (menos piezas). ]]
function Builder:pixels(bone, cf, px, rows, pal, skip, depth, mat)
	depth = depth or px * 0.12
	local H = #rows
	local W = 0
	for _, r in ipairs(rows) do
		W = math.max(W, #r)
	end
	local used = {}
	local function at(x, y)
		local r = rows[y]
		if not r or x > #r then
			return "."
		end
		return r:sub(x, x)
	end
	for y = 1, H do
		for x = 1, W do
			local c = at(x, y)
			local key = y * 1000 + x
			if c ~= "." and c ~= skip and c ~= " " and not used[key] then
				local w = 1
				while x + w <= W and at(x + w, y) == c and not used[y * 1000 + x + w] do
					w += 1
				end
				local h = 1
				local grow = true
				while grow and y + h <= H do
					for k = 0, w - 1 do
						if at(x + k, y + h) ~= c or used[(y + h) * 1000 + x + k] then
							grow = false
							break
						end
					end
					if grow then
						h += 1
					end
				end
				for yy = y, y + h - 1 do
					for xx = x, x + w - 1 do
						used[yy * 1000 + xx] = true
					end
				end
				local entry = pal[c]
				assert(entry, "pixels: color sin paleta para '" .. c .. "'")
				local color, m = entry, mat or "SmoothPlastic"
				if type(entry) == "table" then
					color, m = entry[1], entry[2] or m
				end
				local cx = (x - 1 + w / 2 - W / 2) * px
				local cy = (H / 2 - (y - 1) - h / 2) * px
				self:box(bone, V3(w * px, h * px, depth), cf * CF(cx, cy, depth / 2), color, m)
			end
		end
	end
end

local function mirrorRows(rows)
	local out = {}
	for i, r in ipairs(rows) do
		out[i] = r:reverse()
	end
	return out
end
Builder.mirrorRows = mirrorRows

--[[ Caja vóxel con texturas de píxeles en sus caras.
	center : posición del centro (espacio del hueso)
	sizePx : Vector3 en píxeles (ancho X, alto Y, fondo Z)
	px     : tamaño del píxel
	base   : char del color base (pal[base]); la caja se crea de ese color
	faces  : { front=rows, back=rows, left=rows, right=rows, top=rows, bottom=rows }
	         front = cara -Z vista desde delante; left = cara -X (la primera
	         columna es la parte delantera); si falta right se usa left en
	         espejo (y viceversa).
	El frente de la skin mira a -Z. ]]
function Builder:pixelBox(bone, center, sizePx, px, pal, base, faces, mat)
	local S = sizePx * px
	local entry = pal[base]
	local color, m = entry, mat or "SmoothPlastic"
	if type(entry) == "table" then
		color, m = entry[1], entry[2] or m
	end
	local part = self:box(bone, S, CF(center), color, m)
	self:pixelFaces(bone, center, sizePx, px, pal, base, faces, mat)
	return part
end

-- Igual que pixelBox pero solo dibuja las texturas (sin la caja base).
-- Útil para meter los detalles en una referencia (p. ej. manchas que brillan).
function Builder:pixelFaces(bone, center, sizePx, px, pal, base, faces, mat)
	faces = faces or {}
	local S = sizePx * px
	local d = px * 0.12
	local right = faces.right or (faces.left and mirrorRows(faces.left))
	local left = faces.left or (faces.right and mirrorRows(faces.right))
	local defs = {
		{ faces.front, center + V3(0, 0, -S.Z / 2), V3(-1, 0, 0), V3(0, 1, 0) },
		{ faces.back, center + V3(0, 0, S.Z / 2), V3(1, 0, 0), V3(0, 1, 0) },
		{ right, center + V3(S.X / 2, 0, 0), V3(0, 0, -1), V3(0, 1, 0) },
		{ left, center + V3(-S.X / 2, 0, 0), V3(0, 0, 1), V3(0, 1, 0) },
		{ faces.top, center + V3(0, S.Y / 2, 0), V3(1, 0, 0), V3(0, 0, -1) },
		{ faces.bottom, center + V3(0, -S.Y / 2, 0), V3(1, 0, 0), V3(0, 0, 1) },
	}
	for _, f in ipairs(defs) do
		if f[1] then
			self:pixels(bone, CFrame.fromMatrix(f[2], f[3], f[4]), px, f[1], pal, base, d, mat)
		end
	end
end

-- Rellena una cuadrícula w x h con un char (útil para generar texturas).
function Builder.grid(w, h, ch)
	local rows = {}
	for y = 1, h do
		rows[y] = string.rep(ch, w)
	end
	return rows
end

-- Pone un char en (x, y) de una cuadrícula (1-indexado, y = 1 arriba).
function Builder.setPx(rows, x, y, ch)
	local r = rows[y]
	if r and x >= 1 and x <= #r then
		rows[y] = r:sub(1, x - 1) .. ch .. r:sub(x + 1)
	end
end

-- Escribe un string a partir de (x, y), ignorando los "."
function Builder.stamp(rows, x, y, str)
	for i = 1, #str do
		local c = str:sub(i, i)
		if c ~= "." then
			Builder.setPx(rows, x + i - 1, y, c)
		end
	end
end

---------------------------------------------------------------- efectos

local function ns(v)
	if typeof(v) == "NumberSequence" then
		return v
	end
	if type(v) == "number" then
		return NumberSequence.new(v)
	end
	if type(v) == "table" then
		local kps = {}
		local n = #v
		for i, val in ipairs(v) do
			kps[i] = NumberSequenceKeypoint.new((i - 1) / (n - 1), val)
		end
		return NumberSequence.new(kps)
	end
	error("NumberSequence inválida")
end
Builder.ns = ns

local function cs(v)
	if typeof(v) == "ColorSequence" then
		return v
	end
	if typeof(v) == "Color3" or type(v) == "string" then
		return ColorSequence.new(col(v))
	end
	if type(v) == "table" then
		local kps = {}
		local n = #v
		for i, c in ipairs(v) do
			kps[i] = ColorSequenceKeypoint.new((i - 1) / (n - 1), col(c))
		end
		return ColorSequence.new(kps)
	end
	error("ColorSequence inválida")
end
Builder.cs = cs

local function nr(v)
	if typeof(v) == "NumberRange" then
		return v
	end
	if type(v) == "number" then
		return NumberRange.new(v)
	end
	return NumberRange.new(v[1], v[2])
end

local function scaleNS(seq, s)
	if s == 1 then
		return seq
	end
	local kps = {}
	for i, kp in ipairs(seq.Keypoints) do
		kps[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * s, kp.Envelope * s)
	end
	return NumberSequence.new(kps)
end

-- Presets de partículas en espacio unidad (se escalan solos).
Builder.PRESETS = {
	sparkle = {
		Texture = "sparkle", Rate = 10, Lifetime = { 0.5, 1 }, Speed = { 0.3, 1 }, SpreadAngle = { 180, 180 },
		Size = { 0.25, 0.18, 0 }, Transparency = { 0, 0.2, 1 }, LightEmission = 1, RotSpeed = { -90, 90 }, Rotation = { 0, 360 },
	},
	glow = {
		Texture = "sparkle", Rate = 6, Lifetime = { 0.3, 0.6 }, Speed = 0, Size = { 0.9, 1.1 },
		Transparency = { 0.6, 1 }, LightEmission = 1, LockedToPart = true,
	},
	smoke = {
		Texture = "smoke", Rate = 14, Lifetime = { 0.8, 1.4 }, Speed = { 0.4, 1 }, SpreadAngle = { 15, 15 },
		Size = { 0.25, 0.7, 1.1 }, Transparency = { 0.35, 0.6, 1 }, RotSpeed = { -40, 40 }, Rotation = { 0, 360 },
		LightInfluence = 1, Acceleration = { 0, 0.4, 0 },
	},
	fire = {
		Texture = "fire", Rate = 30, Lifetime = { 0.25, 0.5 }, Speed = { 1, 2 }, SpreadAngle = { 12, 12 },
		Size = { 0.35, 0.25, 0 }, Transparency = { 0.1, 0.4, 1 }, LightEmission = 1, RotSpeed = { -120, 120 },
		Rotation = { 0, 360 }, Color = { "#fff3a0", "#ff9a2a", "#d1330e" },
	},
	ember = {
		Texture = "spark", Rate = 8, Lifetime = { 0.6, 1.2 }, Speed = { 0.6, 1.6 }, SpreadAngle = { 35, 35 },
		Size = { 0.08, 0.05, 0 }, Transparency = { 0, 1 }, LightEmission = 1, Acceleration = { 0, 1, 0 },
		Color = { "#ffe27a", "#ff6b1a" },
	},
	dust = {
		Texture = "smoke", Rate = 0, Lifetime = { 0.4, 0.7 }, Speed = { 0.6, 1.2 }, SpreadAngle = { 70, 20 },
		Size = { 0.2, 0.45 }, Transparency = { 0.5, 1 }, LightInfluence = 1, Drag = 4, Color = "#d8c8aa",
	},
	snow = {
		Texture = "sparkle", Rate = 8, Lifetime = { 1, 1.6 }, Speed = { 0.2, 0.5 }, SpreadAngle = { 180, 180 },
		Size = { 0.12, 0.08 }, Transparency = { 0, 1 }, LightEmission = 0.6, Acceleration = { 0, -0.6, 0 },
		Color = "#e8f6ff", RotSpeed = { -60, 60 },
	},
	bubble = {
		Texture = "sparkle", Rate = 6, Lifetime = { 0.8, 1.4 }, Speed = { 0.3, 0.6 }, SpreadAngle = { 25, 25 },
		Size = { 0.08, 0.16 }, Transparency = { 0.2, 1 }, LightEmission = 0.5, Acceleration = { 0, 0.8, 0 },
	},
	burst = {
		Texture = "sparkle", Rate = 0, Lifetime = { 0.6, 1.1 }, Speed = { 3, 7 }, SpreadAngle = { 180, 180 },
		Size = { 0.35, 0.2, 0 }, Transparency = { 0, 0.2, 1 }, LightEmission = 1, Drag = 3,
		RotSpeed = { -200, 200 }, Rotation = { 0, 360 },
	},
}

local SEQ_NS = { Size = true, Transparency = true, Squash = true }
local SEQ_NR = { Lifetime = true, Speed = true, Rotation = true, RotSpeed = true }

-- Partículas. preset = nombre en PRESETS o nil; props sobreescribe.
function Builder:emitter(bone, cf, preset, props)
	local base = preset and Builder.PRESETS[preset]
	assert(preset == nil or base, "Preset de partículas desconocido: " .. tostring(preset))
	local merged = {}
	for k, v in pairs(base or {}) do
		merged[k] = v
	end
	for k, v in pairs(props or {}) do
		merged[k] = v
	end
	local anchor = self:_part(bone, "Part", nil, V3(0.05, 0.05, 0.05), cf, "#ffffff", "SmoothPlastic", 1, true)
	local att = Instance.new("Attachment")
	att.Parent = anchor
	local pe = Instance.new("ParticleEmitter")
	local s = self.scale
	for k, v in pairs(merged) do
		if k == "Texture" then
			pe.Texture = Builder.TEXTURES[v] or v
		elseif SEQ_NS[k] then
			local seq = ns(v)
			pe[k] = k == "Size" and scaleNS(seq, s) or seq
		elseif SEQ_NR[k] then
			local r = nr(v)
			if k == "Speed" then
				r = NumberRange.new(r.Min * s, r.Max * s)
			end
			pe[k] = r
		elseif k == "Color" then
			pe.Color = cs(v)
		elseif k == "SpreadAngle" then
			pe.SpreadAngle = Vector2.new(v[1], v[2])
		elseif k == "Acceleration" then
			pe.Acceleration = (typeof(v) == "Vector3" and v or V3(v[1], v[2], v[3])) * s
		elseif k == "Burst" then
			-- solo marca: se emite manualmente con fx:emit
		else
			pe[k] = v
		end
	end
	pe.LightEmission = 0 -- (12/11/2026) las partículas no brillan
	pe.Parent = att
	self:_register(pe)
	return pe
end

-- Luz puntual.
function Builder:light(bone, pos, color, range, brightness, shadows)
	local anchor = self:_part(bone, "Part", nil, V3(0.05, 0.05, 0.05), pos, "#ffffff", "SmoothPlastic", 1, true)
	-- (12/11/2026) sin luces: se devuelve, pero no se pone en el personaje
	local l = Instance.new("PointLight")
	l.Color = col(color)
	l.Range = (range or 6) * self.scale
	l.Brightness = brightness or 1.5
	l.Shadows = shadows or false
	return l
end

--[[ Estela (Trail de Roblox) que se dibuja detrás de un punto del modelo.
	cf: posición/orientación del emisor; el ancho va sobre el X local.
	props: Lifetime, Color, Transparency, WidthScale, LightEmission ... ]]
function Builder:ribbon(bone, cf, width, props)
	local anchor = self:_part(bone, "Part", nil, V3(0.05, 0.05, 0.05), cf, "#ffffff", "SmoothPlastic", 1, true)
	local a0 = Instance.new("Attachment")
	a0.Position = V3(-width / 2 * self.scale, 0, 0)
	a0.Parent = anchor
	local a1 = Instance.new("Attachment")
	a1.Position = V3(width / 2 * self.scale, 0, 0)
	a1.Parent = anchor
	local tr = Instance.new("Trail")
	tr.Attachment0 = a0
	tr.Attachment1 = a1
	tr.FaceCamera = false
	tr.Lifetime = 0.4
	tr.MinLength = 0.05 * self.scale
	for k, v in pairs(props or {}) do
		if k == "Color" then
			tr.Color = cs(v)
		elseif k == "Transparency" or k == "WidthScale" then
			tr[k] = ns(v)
		else
			tr[k] = v
		end
	end
	tr.Parent = anchor
	self:_register(tr)
	return tr
end

return Builder
