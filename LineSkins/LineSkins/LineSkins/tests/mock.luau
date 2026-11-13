-- Minimal Roblox API mock for offline testing of LineSkins (Luau CLI).
-- Implements the subset the library uses, with strict property validation
-- so typos in property names or enum values fail loudly.

local sqrt, sin, cos, abs, atan2 = math.sqrt, math.sin, math.cos, math.abs, math.atan2

local TYPE = setmetatable({}, { __mode = "k" })

local function mtypeof(v)
	local t = type(v)
	if t == "table" then
		local mt = getmetatable(v)
		if mt and TYPE[mt] then
			return TYPE[mt]
		end
	end
	return t
end

---------------------------------------------------------------- Vector3
local Vector3 = {}
local V3 = {}
TYPE[V3] = "Vector3"
local function v3(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V3)
end
local V3methods = {}
V3.__index = function(t, k)
	if k == "Magnitude" then
		return sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
	elseif k == "Unit" then
		local m = sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
		if m == 0 then
			return v3(0 / 0, 0 / 0, 0 / 0)
		end
		return v3(t.X / m, t.Y / m, t.Z / m)
	end
	local f = V3methods[k]
	if f == nil then
		error("Vector3 has no member " .. tostring(k), 2)
	end
	return f
end
V3.__newindex = function()
	error("Vector3 is immutable", 2)
end
local function chk(v, name)
	if mtypeof(v) ~= "Vector3" then
		error("expected Vector3 in " .. name .. ", got " .. mtypeof(v), 3)
	end
end
V3.__add = function(a, b)
	chk(a, "+")
	chk(b, "+")
	return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3.__sub = function(a, b)
	chk(a, "-")
	chk(b, "-")
	return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V3.__mul = function(a, b)
	if type(a) == "number" then
		return v3(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return v3(a.X * b, a.Y * b, a.Z * b)
	end
	chk(a, "*")
	chk(b, "*")
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b)
	if type(b) == "number" then
		return v3(a.X / b, a.Y / b, a.Z / b)
	end
	return v3(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
V3.__unm = function(a)
	return v3(-a.X, -a.Y, -a.Z)
end
V3.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
V3.__tostring = function(a)
	return string.format("%g, %g, %g", a.X, a.Y, a.Z)
end
function V3methods.Dot(a, b)
	chk(b, "Dot")
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end
function V3methods.Cross(a, b)
	chk(b, "Cross")
	return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
end
function V3methods.Lerp(a, b, t)
	return v3(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t, a.Z + (b.Z - a.Z) * t)
end
function V3methods.Abs(a)
	return v3(abs(a.X), abs(a.Y), abs(a.Z))
end
function V3methods.Min(a, b)
	return v3(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
end
function V3methods.Max(a, b)
	return v3(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
end
function V3methods.FuzzyEq(a, b, eps)
	eps = eps or 1e-5
	return (a - b).Magnitude <= eps
end
function Vector3.new(x, y, z)
	x, y, z = x or 0, y or 0, z or 0
	if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
		error("Vector3.new expects numbers", 2)
	end
	return v3(x, y, z)
end
Vector3.zero = v3(0, 0, 0)
Vector3.one = v3(1, 1, 1)
Vector3.xAxis = v3(1, 0, 0)
Vector3.yAxis = v3(0, 1, 0)
Vector3.zAxis = v3(0, 0, 1)

---------------------------------------------------------------- Vector2
local Vector2 = {}
local V2 = {}
TYPE[V2] = "Vector2"
V2.__index = V2
function Vector2.new(x, y)
	return setmetatable({ X = x or 0, Y = y or 0 }, V2)
end

---------------------------------------------------------------- CFrame
local CFrame = {}
local CF = {}
TYPE[CF] = "CFrame"
local CFmethods = {}
local function cf(x, y, z, a, b, c, d, e, f, g, h, i)
	return setmetatable({ x, y, z, a, b, c, d, e, f, g, h, i }, CF)
end
CF.__index = function(t, k)
	if k == "Position" or k == "p" then
		return v3(t[1], t[2], t[3])
	elseif k == "X" then
		return t[1]
	elseif k == "Y" then
		return t[2]
	elseif k == "Z" then
		return t[3]
	elseif k == "LookVector" then
		return v3(-t[6], -t[9], -t[12])
	elseif k == "RightVector" or k == "XVector" then
		return v3(t[4], t[7], t[10])
	elseif k == "UpVector" or k == "YVector" then
		return v3(t[5], t[8], t[11])
	elseif k == "ZVector" then
		return v3(t[6], t[9], t[12])
	elseif k == "Rotation" then
		return cf(0, 0, 0, t[4], t[5], t[6], t[7], t[8], t[9], t[10], t[11], t[12])
	end
	local m = CFmethods[k]
	if m == nil then
		error("CFrame has no member " .. tostring(k), 2)
	end
	return m
end
CF.__newindex = function()
	error("CFrame is immutable", 2)
end
local function cfmul(A, B)
	local a, b, c, d, e, f, g, h, i = A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12]
	local x, y, z = B[1], B[2], B[3]
	return cf(
		A[1] + a * x + b * y + c * z,
		A[2] + d * x + e * y + f * z,
		A[3] + g * x + h * y + i * z,
		a * B[4] + b * B[7] + c * B[10],
		a * B[5] + b * B[8] + c * B[11],
		a * B[6] + b * B[9] + c * B[12],
		d * B[4] + e * B[7] + f * B[10],
		d * B[5] + e * B[8] + f * B[11],
		d * B[6] + e * B[9] + f * B[12],
		g * B[4] + h * B[7] + i * B[10],
		g * B[5] + h * B[8] + i * B[11],
		g * B[6] + h * B[9] + i * B[12]
	)
end
CF.__mul = function(A, B)
	if mtypeof(A) ~= "CFrame" then
		error("CFrame * : left operand is " .. mtypeof(A), 2)
	end
	local tb = mtypeof(B)
	if tb == "CFrame" then
		return cfmul(A, B)
	elseif tb == "Vector3" then
		return v3(
			A[1] + A[4] * B.X + A[5] * B.Y + A[6] * B.Z,
			A[2] + A[7] * B.X + A[8] * B.Y + A[9] * B.Z,
			A[3] + A[10] * B.X + A[11] * B.Y + A[12] * B.Z
		)
	end
	error("CFrame * " .. tb .. " not supported", 2)
end
CF.__add = function(A, B)
	chk(B, "CFrame+")
	return cf(A[1] + B.X, A[2] + B.Y, A[3] + B.Z, A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12])
end
CF.__sub = function(A, B)
	chk(B, "CFrame-")
	return cf(A[1] - B.X, A[2] - B.Y, A[3] - B.Z, A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12])
end
CF.__tostring = function(A)
	return table.concat(A, ", ")
end
local function inverse(A)
	-- orthonormal rotation: inverse = transpose
	local a, b, c, d, e, f, g, h, i = A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12]
	local x, y, z = A[1], A[2], A[3]
	return cf(-(a * x + d * y + g * z), -(b * x + e * y + h * z), -(c * x + f * y + i * z), a, d, g, b, e, h, c, f, i)
end
CFmethods.Inverse = inverse
function CFmethods.GetComponents(A)
	return table.unpack(A)
end
CFmethods.components = CFmethods.GetComponents
function CFmethods.ToWorldSpace(A, B)
	return cfmul(A, B)
end
function CFmethods.ToObjectSpace(A, B)
	return cfmul(inverse(A), B)
end
function CFmethods.PointToWorldSpace(A, v)
	return A * v
end
function CFmethods.PointToObjectSpace(A, v)
	return inverse(A) * v
end
function CFmethods.VectorToWorldSpace(A, v)
	return A.Rotation * v
end
function CFmethods.VectorToObjectSpace(A, v)
	return inverse(A.Rotation) * v
end

local function toQuat(A)
	local m00, m01, m02, m10, m11, m12, m20, m21, m22 = A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12]
	local tr = m00 + m11 + m22
	local qw, qx, qy, qz
	if tr > 0 then
		local s = sqrt(tr + 1) * 2
		qw = 0.25 * s
		qx = (m21 - m12) / s
		qy = (m02 - m20) / s
		qz = (m10 - m01) / s
	elseif m00 > m11 and m00 > m22 then
		local s = sqrt(1 + m00 - m11 - m22) * 2
		qw = (m21 - m12) / s
		qx = 0.25 * s
		qy = (m01 + m10) / s
		qz = (m02 + m20) / s
	elseif m11 > m22 then
		local s = sqrt(1 + m11 - m00 - m22) * 2
		qw = (m02 - m20) / s
		qx = (m01 + m10) / s
		qy = 0.25 * s
		qz = (m12 + m21) / s
	else
		local s = sqrt(1 + m22 - m00 - m11) * 2
		qw = (m10 - m01) / s
		qx = (m02 + m20) / s
		qy = (m12 + m21) / s
		qz = 0.25 * s
	end
	return qx, qy, qz, qw
end
local function fromQuat(px, py, pz, x, y, z, w)
	local n = sqrt(x * x + y * y + z * z + w * w)
	x, y, z, w = x / n, y / n, z / n, w / n
	return cf(
		px,
		py,
		pz,
		1 - 2 * (y * y + z * z),
		2 * (x * y - z * w),
		2 * (x * z + y * w),
		2 * (x * y + z * w),
		1 - 2 * (x * x + z * z),
		2 * (y * z - x * w),
		2 * (x * z - y * w),
		2 * (y * z + x * w),
		1 - 2 * (x * x + y * y)
	)
end
function CFmethods.Lerp(A, B, t)
	local ax, ay, az, aw = toQuat(A)
	local bx, by, bz, bw = toQuat(B)
	local dot = ax * bx + ay * by + az * bz + aw * bw
	if dot < 0 then
		bx, by, bz, bw = -bx, -by, -bz, -bw
		dot = -dot
	end
	local x, y, z, w
	if dot > 0.9995 then
		x, y, z, w = ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t, aw + (bw - aw) * t
	else
		local th = math.acos(dot)
		local s0 = sin((1 - t) * th) / sin(th)
		local s1 = sin(t * th) / sin(th)
		x, y, z, w = ax * s0 + bx * s1, ay * s0 + by * s1, az * s0 + bz * s1, aw * s0 + bw * s1
	end
	return fromQuat(A[1] + (B[1] - A[1]) * t, A[2] + (B[2] - A[2]) * t, A[3] + (B[3] - A[3]) * t, x, y, z, w)
end
function CFmethods.ToEulerAnglesXYZ(A)
	local m02 = A[6]
	local ry = math.asin(math.clamp(m02, -1, 1))
	local rx = atan2(-A[9], A[12])
	local rz = atan2(-A[5], A[4])
	return rx, ry, rz
end
function CFmethods.ToAxisAngle(A)
	local x, y, z, w = toQuat(A)
	local ang = 2 * math.acos(math.clamp(w, -1, 1))
	local s = sqrt(1 - w * w)
	if s < 1e-6 then
		return v3(1, 0, 0), 0
	end
	return v3(x / s, y / s, z / s), ang
end

local function rx(a)
	local c, s = cos(a), sin(a)
	return cf(0, 0, 0, 1, 0, 0, 0, c, -s, 0, s, c)
end
local function ry(a)
	local c, s = cos(a), sin(a)
	return cf(0, 0, 0, c, 0, s, 0, 1, 0, -s, 0, c)
end
local function rz(a)
	local c, s = cos(a), sin(a)
	return cf(0, 0, 0, c, -s, 0, s, c, 0, 0, 0, 1)
end

local function lookAt(at, target, up)
	up = up or v3(0, 1, 0)
	local back = (at - target).Unit
	local right = up:Cross(back)
	if right.Magnitude < 1e-6 then
		right = v3(0, 0, 1):Cross(back)
	end
	right = right.Unit
	local u = back:Cross(right).Unit
	return cf(at.X, at.Y, at.Z, right.X, u.X, back.X, right.Y, u.Y, back.Y, right.Z, u.Z, back.Z)
end

function CFrame.new(...)
	local n = select("#", ...)
	local a = { ... }
	if n == 0 then
		return cf(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	elseif n == 1 then
		chk(a[1], "CFrame.new")
		return cf(a[1].X, a[1].Y, a[1].Z, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	elseif n == 2 then
		chk(a[1], "CFrame.new")
		chk(a[2], "CFrame.new")
		return lookAt(a[1], a[2])
	elseif n == 3 then
		for k = 1, 3 do
			if type(a[k]) ~= "number" then
				error("CFrame.new(x,y,z) expects numbers", 2)
			end
		end
		return cf(a[1], a[2], a[3], 1, 0, 0, 0, 1, 0, 0, 0, 1)
	elseif n == 7 then
		return fromQuat(a[1], a[2], a[3], a[4], a[5], a[6], a[7])
	elseif n == 12 then
		return cf(table.unpack(a))
	end
	error("CFrame.new: bad argument count " .. n, 2)
end
function CFrame.Angles(x, y, z)
	return cfmul(cfmul(rx(x), ry(y)), rz(z))
end
CFrame.fromEulerAnglesXYZ = CFrame.Angles
function CFrame.fromEulerAnglesYXZ(x, y, z)
	return cfmul(cfmul(ry(y), rx(x)), rz(z))
end
CFrame.fromOrientation = CFrame.fromEulerAnglesYXZ
function CFrame.fromAxisAngle(axis, ang)
	axis = axis.Unit
	local s = sin(ang / 2)
	return fromQuat(0, 0, 0, axis.X * s, axis.Y * s, axis.Z * s, cos(ang / 2))
end
function CFrame.lookAt(at, target, up)
	return lookAt(at, target, up)
end
function CFrame.fromMatrix(pos, vx, vy, vz)
	chk(pos, "fromMatrix")
	chk(vx, "fromMatrix")
	chk(vy, "fromMatrix")
	vz = vz or vx:Cross(vy).Unit
	return cf(pos.X, pos.Y, pos.Z, vx.X, vy.X, vz.X, vx.Y, vy.Y, vz.Y, vx.Z, vy.Z, vz.Z)
end
CFrame.identity = CFrame.new()

---------------------------------------------------------------- Color3
local Color3 = {}
local C3 = {}
TYPE[C3] = "Color3"
local C3m = {}
C3.__index = function(t, k)
	local f = C3m[k]
	if f == nil then
		error("Color3 has no member " .. tostring(k), 2)
	end
	return f
end
C3.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
local function c3(r, g, b)
	if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then
		error("Color3 expects numbers", 3)
	end
	if r ~= r or g ~= g or b ~= b then
		error("Color3 NaN", 3)
	end
	return setmetatable({ R = r, G = g, B = b }, C3)
end
function Color3.new(r, g, b)
	return c3(r or 0, g or 0, b or 0)
end
function Color3.fromRGB(r, g, b)
	return c3((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
function Color3.fromHSV(h, s, v)
	h = h % 1
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
	i = i % 6
	if i == 0 then
		return c3(v, t, p)
	elseif i == 1 then
		return c3(q, v, p)
	elseif i == 2 then
		return c3(p, v, t)
	elseif i == 3 then
		return c3(p, q, v)
	elseif i == 4 then
		return c3(t, p, v)
	end
	return c3(v, p, q)
end
function Color3.fromHex(hex)
	hex = hex:gsub("#", "")
	return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end
function C3m.Lerp(a, b, t)
	return c3(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end
function C3m.ToHSV(c)
	local r, g, b = c.R, c.G, c.B
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local d = mx - mn
	local h = 0
	if d > 0 then
		if mx == r then
			h = ((g - b) / d) % 6
		elseif mx == g then
			h = (b - r) / d + 2
		else
			h = (r - g) / d + 4
		end
		h = h / 6
	end
	local s = mx == 0 and 0 or d / mx
	return h, s, mx
end

---------------------------------------------------------------- Sequences
local function kpCtor(typeName, valueCheck)
	local mt = { __index = {} }
	TYPE[mt] = typeName
	return {
		new = function(t, v, env)
			valueCheck(v)
			return setmetatable({ Time = t, Value = v, Envelope = env or 0 }, mt)
		end,
	}
end
local NumberSequenceKeypoint = kpCtor("NumberSequenceKeypoint", function(v)
	assert(type(v) == "number", "NumberSequenceKeypoint value must be number")
end)
local ColorSequenceKeypoint = kpCtor("ColorSequenceKeypoint", function(v)
	assert(mtypeof(v) == "Color3", "ColorSequenceKeypoint value must be Color3")
end)
local NS = {}
TYPE[NS] = "NumberSequence"
NS.__index = NS
local NumberSequence = {}
function NumberSequence.new(a, b)
	local kps
	if type(a) == "number" then
		kps = { NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b or a) }
	elseif type(a) == "table" then
		kps = a
	else
		error("NumberSequence.new bad args", 2)
	end
	assert(#kps >= 2, "NumberSequence needs >= 2 keypoints")
	assert(kps[1].Time == 0 and kps[#kps].Time == 1, "NumberSequence must start at 0 and end at 1")
	for k = 2, #kps do
		assert(kps[k].Time >= kps[k - 1].Time, "NumberSequence keypoints must be sorted")
	end
	assert(#kps <= 20, "NumberSequence max 20 keypoints")
	return setmetatable({ Keypoints = kps }, NS)
end
local CS = {}
TYPE[CS] = "ColorSequence"
CS.__index = CS
local ColorSequence = {}
function ColorSequence.new(a, b)
	local kps
	if mtypeof(a) == "Color3" then
		kps = { ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(1, b or a) }
	elseif type(a) == "table" then
		kps = a
	else
		error("ColorSequence.new bad args", 2)
	end
	assert(#kps >= 2, "ColorSequence needs >= 2 keypoints")
	assert(kps[1].Time == 0 and kps[#kps].Time == 1, "ColorSequence must start at 0 and end at 1")
	assert(#kps <= 20, "ColorSequence max 20 keypoints")
	return setmetatable({ Keypoints = kps }, CS)
end
local NR = {}
TYPE[NR] = "NumberRange"
NR.__index = NR
local NumberRange = {}
function NumberRange.new(a, b)
	b = b or a
	assert(type(a) == "number" and type(b) == "number", "NumberRange expects numbers")
	assert(b >= a, "NumberRange max < min")
	return setmetatable({ Min = a, Max = b }, NR)
end

---------------------------------------------------------------- Enum
local VALID_ENUMS = {
	Material = {
		"Plastic", "SmoothPlastic", "Neon", "Wood", "WoodPlanks", "Marble", "Slate", "Concrete", "Granite",
		"Brick", "Pebble", "Cobblestone", "Rock", "Sandstone", "Basalt", "CrackedLava", "Limestone",
		"Pavement", "CorrodedMetal", "DiamondPlate", "Foil", "Metal", "Grass", "LeafyGrass", "Sand",
		"Fabric", "Snow", "Mud", "Ground", "Asphalt", "Salt", "Ice", "Glacier", "Glass", "ForceField",
		"Cardboard", "Carpet", "CeramicTiles", "ClayRoofTiles", "RoofShingles", "Leather", "Plaster", "Rubber",
		"Water", "Air",
	},
	PartType = { "Ball", "Block", "Cylinder", "Wedge", "CornerWedge" },
	MeshType = { "Head", "Torso", "Wedge", "Prism", "Pyramid", "ParallelRamp", "RightAngleRamp", "CornerWedge", "Brick", "Sphere", "Cylinder", "FileMesh" },
	SurfaceType = { "Smooth", "Studs", "Inlet", "Universal", "Glue", "Weld", "SmoothNoOutlines" },
	BulkMoveMode = { "FireAllEvents", "FireCFrameChanged" },
	NormalId = { "Top", "Bottom", "Front", "Back", "Left", "Right" },
	ParticleOrientation = { "FacingCamera", "FacingCameraWorldUp", "VelocityParallel", "VelocityPerpendicular" },
	ParticleEmitterShape = { "Box", "Sphere", "Cylinder", "Disc" },
	ParticleEmitterShapeInOut = { "Outward", "Inward", "InAndOut" },
	ParticleEmitterShapeStyle = { "Volume", "Surface" },
	TextureMode = { "Stretch", "Wrap", "Static" },
}
local enumCache = {}
local Enum = setmetatable({}, {
	__index = function(_, typeName)
		local valid = VALID_ENUMS[typeName]
		if not valid then
			error("Unknown Enum type " .. tostring(typeName), 2)
		end
		if not enumCache[typeName] then
			local set = {}
			for _, n in ipairs(valid) do
				set[n] = true
			end
			local items = {}
			enumCache[typeName] = setmetatable({}, {
				__index = function(_, name)
					if not set[name] then
						error("Enum." .. typeName .. "." .. tostring(name) .. " is not a valid EnumItem", 2)
					end
					if not items[name] then
						local mt = {
							__tostring = function()
								return "Enum." .. typeName .. "." .. name
							end,
						}
						TYPE[mt] = "EnumItem"
						items[name] = setmetatable({ Name = name, EnumType = typeName }, mt)
					end
					return items[name]
				end,
			})
		end
		return enumCache[typeName]
	end,
})

---------------------------------------------------------------- Instances
local BASEPART = {
	Anchored = "boolean", CanCollide = "boolean", CanQuery = "boolean", CanTouch = "boolean",
	CastShadow = "boolean", Massless = "boolean", Size = "Vector3", CFrame = "CFrame", Position = "Vector3",
	Color = "Color3", Material = "EnumItem:Material", Transparency = "number", Reflectance = "number",
	TopSurface = "EnumItem:SurfaceType", BottomSurface = "EnumItem:SurfaceType", Locked = "boolean",
	EnableFluidForces = "boolean", AudioCanCollide = "boolean",
}
local CLASS_PROPS = {
	Model = { PrimaryPart = "any", WorldPivot = "CFrame" },
	Folder = {},
	Part = BASEPART,
	WedgePart = BASEPART,
	SpecialMesh = { MeshType = "EnumItem:MeshType", Scale = "Vector3", Offset = "Vector3", MeshId = "string", TextureId = "string", VertexColor = "Vector3" },
	PointLight = { Brightness = "number", Color = "Color3", Range = "number", Shadows = "boolean", Enabled = "boolean" },
	Attachment = { CFrame = "CFrame", Position = "Vector3", Visible = "boolean" },
	ParticleEmitter = {
		Color = "ColorSequence", LightEmission = "number", LightInfluence = "number", Size = "NumberSequence",
		Texture = "string", Transparency = "NumberSequence", ZOffset = "number", EmissionDirection = "EnumItem:NormalId",
		Enabled = "boolean", Lifetime = "NumberRange", Rate = "number", Rotation = "NumberRange", RotSpeed = "NumberRange",
		Speed = "NumberRange", SpreadAngle = "Vector2", Acceleration = "Vector3", Drag = "number", LockedToPart = "boolean",
		VelocityInheritance = "number", Shape = "EnumItem:ParticleEmitterShape", ShapeInOut = "EnumItem:ParticleEmitterShapeInOut",
		ShapeStyle = "EnumItem:ParticleEmitterShapeStyle", ShapePartial = "number", Orientation = "EnumItem:ParticleOrientation",
		Squash = "NumberSequence", TimeScale = "number", Brightness = "number",
	},
	Trail = {
		Attachment0 = "any", Attachment1 = "any", Color = "ColorSequence", Transparency = "NumberSequence", Lifetime = "number",
		MinLength = "number", MaxLength = "number", WidthScale = "NumberSequence", LightEmission = "number", LightInfluence = "number",
		FaceCamera = "boolean", Texture = "string", TextureLength = "number", TextureMode = "EnumItem:TextureMode", Enabled = "boolean",
		Brightness = "number",
	},
}
local DEFAULTS = {
	Part = { Size = v3(4, 1, 2), Transparency = 0, Color = c3(0.64, 0.64, 0.64), Anchored = false, CFrame = CFrame.new(), Reflectance = 0 },
	WedgePart = { Size = v3(4, 1, 2), Transparency = 0, Color = c3(0.64, 0.64, 0.64), Anchored = false, CFrame = CFrame.new(), Reflectance = 0 },
	ParticleEmitter = { Enabled = true, Rate = 20 },
	PointLight = { Enabled = true, Brightness = 1, Range = 8 },
	Trail = { Enabled = true },
}

local Instance = {}
local INST = {}
TYPE[INST] = "Instance"
local instMethods = {}
local stats = { created = 0, emitted = 0 }

INST.__index = function(self, k)
	local raw = rawget(self, "_p")
	if k == "Parent" or k == "Name" or k == "ClassName" then
		return raw[k]
	end
	local m = instMethods[k]
	if m then
		return m
	end
	local props = CLASS_PROPS[raw.ClassName]
	if props and (props[k] or (raw.ClassName == "Part" and k == "Shape")) then
		return raw[k]
	end
	-- child lookup
	for _, ch in ipairs(rawget(self, "_c")) do
		if ch.Name == k then
			return ch
		end
	end
	error(raw.ClassName .. " has no member '" .. tostring(k) .. "'", 2)
end
local function checkValue(className, k, v, expected)
	if expected == "any" then
		return
	end
	local actual = mtypeof(v)
	local etype, enumType = expected:match("^(%w+):?(%w*)$")
	if actual ~= etype then
		error(string.format("%s.%s expects %s, got %s", className, k, expected, actual), 3)
	end
	if enumType ~= "" and v.EnumType ~= enumType then
		error(string.format("%s.%s expects Enum.%s, got Enum.%s", className, k, enumType, v.EnumType), 3)
	end
	if etype == "number" and v ~= v then
		error(className .. "." .. k .. " = NaN", 3)
	end
	if etype == "Vector3" and (v.X ~= v.X or v.Y ~= v.Y or v.Z ~= v.Z) then
		error(className .. "." .. k .. " has NaN", 3)
	end
	if etype == "CFrame" then
		for idx = 1, 12 do
			if v[idx] ~= v[idx] then
				error(className .. "." .. k .. " has NaN", 3)
			end
		end
	end
end
INST.__newindex = function(self, k, v)
	local raw = rawget(self, "_p")
	local cn = raw.ClassName
	if k == "Parent" then
		local old = raw.Parent
		if old then
			local list = rawget(old, "_c")
			for idx, ch in ipairs(list) do
				if ch == self then
					table.remove(list, idx)
					break
				end
			end
		end
		raw.Parent = v
		if v then
			table.insert(rawget(v, "_c"), self)
		end
		return
	elseif k == "Name" then
		assert(type(v) == "string", "Name must be string")
		raw.Name = v
		return
	end
	if cn == "Part" and k == "Shape" then
		checkValue(cn, k, v, "EnumItem:PartType")
		raw.Shape = v
		if v.Name == "Ball" then
			local s = raw.Size
			local m = math.min(s.X, s.Y, s.Z)
			raw.Size = v3(m, m, m)
		end
		return
	end
	local props = CLASS_PROPS[cn]
	local expected = props and props[k]
	if not expected then
		error(cn .. " has no property '" .. tostring(k) .. "'", 2)
	end
	checkValue(cn, k, v, expected)
	if (cn == "Part" or cn == "WedgePart") and k == "Size" then
		assert(v.X >= 0 and v.Y >= 0 and v.Z >= 0, "negative size")
		v = v3(math.max(v.X, 0.001), math.max(v.Y, 0.001), math.max(v.Z, 0.001))
		if cn == "Part" and raw.Shape and raw.Shape.Name == "Ball" then
			local m = math.min(v.X, v.Y, v.Z)
			v = v3(m, m, m)
		end
	end
	if k == "Transparency" and type(v) == "number" then
		v = math.clamp(v, 0, 1)
	end
	if k == "Position" and (cn == "Part" or cn == "WedgePart") then
		local c = raw.CFrame
		raw.CFrame = CFrame.new(v) * c.Rotation
		return
	end
	raw[k] = v
end

function Instance.new(className, parent)
	if not CLASS_PROPS[className] then
		error("Instance.new: unsupported class " .. tostring(className), 2)
	end
	stats.created += 1
	local raw = { ClassName = className, Name = className }
	for k, v in pairs(DEFAULTS[className] or {}) do
		raw[k] = v
	end
	local obj = setmetatable({ _p = raw, _c = {} }, INST)
	if parent then
		obj.Parent = parent
	end
	return obj
end
function instMethods.GetChildren(self)
	return table.clone(rawget(self, "_c"))
end
function instMethods.GetDescendants(self)
	local out = {}
	local function rec(o)
		for _, ch in ipairs(rawget(o, "_c")) do
			table.insert(out, ch)
			rec(ch)
		end
	end
	rec(self)
	return out
end
function instMethods.IsDescendantOf(self, other)
	local p = rawget(self, "_p").Parent
	while p do
		if p == other then
			return true
		end
		p = rawget(p, "_p").Parent
	end
	return false
end
function instMethods.FindFirstChild(self, name)
	for _, ch in ipairs(rawget(self, "_c")) do
		if ch.Name == name then
			return ch
		end
	end
	return nil
end
function instMethods.IsA(self, cn)
	local my = rawget(self, "_p").ClassName
	if cn == "BasePart" then
		return my == "Part" or my == "WedgePart"
	end
	return my == cn
end
function instMethods.Destroy(self)
	for _, ch in ipairs(table.clone(rawget(self, "_c"))) do
		ch:Destroy()
	end
	self.Parent = nil
	rawset(self, "_destroyed", true)
end
function instMethods.ClearAllChildren(self)
	for _, ch in ipairs(table.clone(rawget(self, "_c"))) do
		ch:Destroy()
	end
end
function instMethods.Emit(self, n)
	assert(rawget(self, "_p").ClassName == "ParticleEmitter", "Emit on non-emitter")
	assert(type(n) == "number", "Emit count must be number")
	stats.emitted += n
	if stats.onEmit then
		stats.onEmit(self, n)
	end
end
function instMethods.Clear(self)
	assert(rawget(self, "_p").ClassName == "Trail", "Clear on non-trail")
end
function instMethods.PivotTo(self, c)
	rawget(self, "_p").WorldPivot = c
end
function instMethods.GetPivot(self)
	return rawget(self, "_p").WorldPivot or CFrame.new()
end
function instMethods.GetAttribute(self, n)
	return (rawget(self, "_attrs") or {})[n]
end
function instMethods.SetAttribute(self, n, v)
	local a = rawget(self, "_attrs") or {}
	a[n] = v
	rawset(self, "_attrs", a)
end

local workspaceObj = Instance.new("Folder")
workspaceObj.Name = "Workspace"
stats.bulkCalls = 0
rawset(workspaceObj, "BulkMoveTo", function(_, parts, cfs, mode)
	assert(type(parts) == "table" and type(cfs) == "table", "BulkMoveTo needs arrays")
	assert(#parts == #cfs, "BulkMoveTo array length mismatch")
	if mode ~= nil then
		assert(mtypeof(mode) == "EnumItem" and mode.EnumType == "BulkMoveMode", "BulkMoveTo mode must be Enum.BulkMoveMode")
	end
	for idx = 1, #parts do
		local p = parts[idx]
		assert(mtypeof(p) == "Instance" and p:IsA("BasePart"), "BulkMoveTo: non-part in list")
		assert(mtypeof(cfs[idx]) == "CFrame", "BulkMoveTo: non-CFrame in list")
		p.CFrame = cfs[idx]
	end
	stats.bulkCalls += 1
end)

local Random = {}
local RNG = {}
RNG.__index = RNG
TYPE[RNG] = "Random"
function Random.new(seed)
	return setmetatable({ s = (seed or 12345) % 2147483647 + 1 }, RNG)
end
function RNG:_next()
	self.s = (self.s * 16807) % 2147483647
	return self.s / 2147483647
end
function RNG:NextNumber(a, b)
	a, b = a or 0, b or 1
	return a + (b - a) * self:_next()
end
function RNG:NextInteger(a, b)
	return math.floor(a + (b - a + 1) * self:_next())
end

return {
	Random = Random,
	typeof = mtypeof,
	Vector3 = Vector3,
	Vector2 = Vector2,
	CFrame = CFrame,
	Color3 = Color3,
	NumberSequence = NumberSequence,
	NumberSequenceKeypoint = NumberSequenceKeypoint,
	ColorSequence = ColorSequence,
	ColorSequenceKeypoint = ColorSequenceKeypoint,
	NumberRange = NumberRange,
	Enum = Enum,
	Instance = Instance,
	workspace = workspaceObj,
	stats = stats,
}
