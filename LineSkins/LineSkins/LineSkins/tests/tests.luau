-- Test + export harness (concatenated after bundle preamble; ROOT = LineSkins module node)
local LineSkins = require(ROOT)
local Builder = LineSkins.Builder
local Runtime = LineSkins.Runtime
local stats = __MOCK.stats

local ONLY = nil -- set by sed for single-skin runs
local EXPORT = false -- false: only run the tests
local FPS = 30
local FRAMES = 120
local SPEED = 9

local function r4(x)
	local s = string.format("%.4f", x)
	s = s:gsub("0+$", ""):gsub("%.$", "")
	if s == "-0" then
		s = "0"
	end
	return s
end

local function enc(v)
	local t = typeof(v)
	if t == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			error("non-finite number in export")
		end
		return r4(v)
	elseif t == "string" then
		return string.format("%q", v):gsub("\\\n", "\\n")
	elseif t == "boolean" then
		return tostring(v)
	elseif t == "nil" then
		return "null"
	elseif t == "table" then
		if #v > 0 or next(v) == nil then
			local out = {}
			for i, x in ipairs(v) do
				out[i] = enc(x)
			end
			return "[" .. table.concat(out, ",") .. "]"
		end
		local keys = {}
		for k in pairs(v) do
			table.insert(keys, k)
		end
		table.sort(keys)
		local out = {}
		for _, k in ipairs(keys) do
			table.insert(out, string.format("%q", k) .. ":" .. enc(v[k]))
		end
		return "{" .. table.concat(out, ",") .. "}"
	end
	error("cannot encode " .. t)
end

local function cf12(c)
	return { c:GetComponents() }
end
local function c3(c)
	return { c.R, c.G, c.B }
end

local function seqNS(s)
	local o = {}
	for _, kp in ipairs(s.Keypoints) do
		table.insert(o, { kp.Time, kp.Value })
	end
	return o
end
local function seqCS(s)
	local o = {}
	for _, kp in ipairs(s.Keypoints) do
		table.insert(o, { kp.Time, kp.Value.R, kp.Value.G, kp.Value.B })
	end
	return o
end

local function partInfo(rec, bonesInv)
	local p = rec.inst
	local kind = rec.shape
	if p.ClassName == "WedgePart" then
		kind = "Wedge"
	end
	local info = {
		k = kind,
		s = { rec.size.X, rec.size.Y, rec.size.Z },
		c = c3(p.Color),
		m = p.Material.Name,
		a = rec.alpha,
		b = rec.bone - 1,
		cf = cf12(rec.cf),
	}
	if rec.hidden then
		info.h = true
		-- effects on anchor
		for _, ch in ipairs(p:GetDescendants()) do
			if ch.ClassName == "ParticleEmitter" then
				info.pe = {
					col = ch.Color and seqCS(ch.Color) or { { 0, 1, 1, 1 }, { 1, 1, 1, 1 } },
					size = ch.Size and seqNS(ch.Size) or { { 0, 1 }, { 1, 1 } },
					tr = ch.Transparency and seqNS(ch.Transparency) or { { 0, 0 }, { 1, 0 } },
					rate = ch.Rate or 5,
					life = { ch.Lifetime and ch.Lifetime.Min or 1, ch.Lifetime and ch.Lifetime.Max or 1 },
					spd = { ch.Speed and ch.Speed.Min or 1, ch.Speed and ch.Speed.Max or 1 },
					spread = { ch.SpreadAngle and ch.SpreadAngle.X or 0, ch.SpreadAngle and ch.SpreadAngle.Y or 0 },
					acc = ch.Acceleration and { ch.Acceleration.X, ch.Acceleration.Y, ch.Acceleration.Z } or { 0, 0, 0 },
					drag = ch.Drag or 0,
					le = ch.LightEmission or 0,
					tex = ch.Texture or "",
					locked = ch.LockedToPart or false,
				}
			elseif ch.ClassName == "PointLight" then
				info.pl = { c = c3(ch.Color), r = ch.Range, br = ch.Brightness }
			elseif ch.ClassName == "Trail" then
				info.tr = {
					col = ch.Color and seqCS(ch.Color) or { { 0, 1, 1, 1 }, { 1, 1, 1, 1 } },
					tr = ch.Transparency and seqNS(ch.Transparency) or { { 0, 0 }, { 1, 1 } },
					life = ch.Lifetime or 0.4,
					w = (ch.Attachment1.Position - ch.Attachment0.Position).Magnitude,
					le = ch.LightEmission or 0,
					ws = ch.WidthScale and seqNS(ch.WidthScale) or { { 0, 1 }, { 1, 1 } },
				}
			end
		end
	end
	return info
end

local function checkFinite(inst, label)
	for i, rec in ipairs(inst.rig.parts) do
		local c = rec.inst.CFrame
		for k = 1, 12 do
			if c[k] ~= c[k] then
				error(label .. ": NaN CFrame on part " .. rec.inst.Name)
			end
		end
	end
end

local results = {}
local exportSkins = {}
local headCF = CFrame.new(0, 0.5, 0)

for _, info in ipairs(LineSkins.list()) do
	if ONLY == nil or ONLY == info.id then
		local def = LineSkins.get(info.id)
		local t0 = os.clock()
		------------------------------------------------ functional test
		local inst = LineSkins.create(info.id, { debug = true, scale = 1 })
		local pos = Vector3.new(0, 0.5, 0)
		local dir = Vector3.new(0, 0, -1)
		local dt = 1 / 60
		for f = 1, 240 do
			if f == 80 then
				dir = Vector3.new(1, 0, 0)
			elseif f == 140 then
				dir = Vector3.new(0, 0, -1)
			end
			local air = f > 170 and f < 200
			pos = pos + dir * (10 * dt) + (air and Vector3.new(0, -0.3, 0) or Vector3.new())
			inst:update(dt, CFrame.new(pos), {})
			checkFinite(inst, info.id .. " f" .. f)
		end
		assert(inst.state.turns >= 2, info.id .. ": turns not detected")
		local seg = Instance.new("Part")
		inst:styleSegment(seg)
		inst:die()
		for f = 1, 90 do
			inst:update(dt, CFrame.new(pos), {})
		end
		inst:revive()
		for f = 1, 30 do
			pos = pos + dir * (10 * dt)
			inst:update(dt, CFrame.new(pos), {})
			checkFinite(inst, info.id .. " revive")
		end
		-- scaled instance
		local big = LineSkins.create(info.id, { debug = true, scale = 2.5 })
		for f = 1, 30 do
			big:update(dt, CFrame.new(0, 1.25, -f * 0.3), {})
			checkFinite(big, info.id .. " scaled")
		end
		-- shop preview (stationary, forced speed)
		local shop = LineSkins.create(info.id, { debug = true, decor = false })
		for f = 1, 30 do
			shop:update(dt, CFrame.new(5, 0.5, 5), { speed = 8, direction = Vector3.new(0, 0, -1) })
		end
		local vf = Instance.new("Folder")
		local vp = LineSkins.create(info.id, { debug = true, parent = vf })
		assert(vp.rig.bulk == false, "viewport mode not detected")
		for f = 1, 10 do
			vp:update(dt, CFrame.new(0, 0.5, 0), { speed = 6 })
			checkFinite(vp, info.id .. " viewport")
		end
		vp:destroy()
		local decorLive = #inst.decorLive
		big:destroy()
		shop:destroy()

		------------------------------------------------ export run (root fixed, forced speed)
		local parts, bones, peIndex
		local function capture(speed)
			local ex = LineSkins.create(info.id, { decor = false })
			local rig = ex.rig
			local emits = {}
			stats.onEmit = function(pe, n)
				table.insert(emits, { pe = pe, n = n })
			end
			for f = 1, 30 do
				ex:update(1 / FPS, headCF, { speed = speed, direction = Vector3.new(0, 0, -1) })
			end
			if not parts then
				parts, peIndex = {}, {}
				for i, rec in ipairs(rig.parts) do
					parts[i] = partInfo(rec)
					parts[i].a = rec.alpha
					parts[i].c = c3(rec.inst.Color)
				end
				bones = {}
				for i, bn in ipairs(rig.bones) do
					bones[i] = { n = bn.name, p = bn.parent - 1 }
				end
			end
			local pe2idx = {}
			for i, rec in ipairs(rig.parts) do
				for _, ch in ipairs(rec.inst:GetDescendants()) do
					if ch.ClassName == "ParticleEmitter" then
						pe2idx[ch] = i - 1
					end
				end
			end
			local frames = {}
			local prevA, prevC = {}, {}
			for i, rec in ipairs(rig.parts) do
				prevA[i] = parts[i].a
				prevC[i] = Color3.new(parts[i].c[1], parts[i].c[2], parts[i].c[3])
			end
			local inv = headCF:Inverse()
			local first = {}
			for f = 1, FRAMES do
				table.clear(emits)
				ex:update(1 / FPS, headCF, { speed = speed, direction = Vector3.new(0, 0, -1) })
				local fr = { w = {}, st = {}, d = {}, e = {}, r = {} }
				for bi = 1, #rig.bones do
					table.insert(fr.w, cf12(inv * rig.world[bi]))
				end
				for name, v in pairs(rig.stretch) do
					fr.st[tostring(rig.boneIndex[name] - 1)] = { v.X, v.Y, v.Z }
				end
				for i, rec in ipairs(rig.parts) do
					local a, c = rec.inst.Transparency, rec.inst.Color
					if f == 1 or a ~= prevA[i] or c ~= prevC[i] then
						if f > 1 or a ~= parts[i].a or c.R ~= parts[i].c[1] or c.G ~= parts[i].c[2] or c.B ~= parts[i].c[3] then
							table.insert(fr.d, { i - 1, a, c.R, c.G, c.B })
						end
						prevA[i], prevC[i] = a, c
					end
					for _, ch in ipairs(rec.inst:GetDescendants()) do
						if ch.ClassName == "ParticleEmitter" then
							fr.r[tostring(i - 1)] = ch.Rate
						end
					end
				end
				for _, e in ipairs(emits) do
					local idx = pe2idx[e.pe]
					if idx then
						table.insert(fr.e, { idx, e.n })
					end
				end
				if next(fr.st) == nil then fr.st = nil end
				if next(fr.r) == nil then fr.r = nil end
				if #fr.d == 0 then fr.d = nil end
				if #fr.e == 0 then fr.e = nil end
				frames[f] = fr
			end
			stats.onEmit = nil
			ex:destroy()
			return frames, rig
		end
		local frames, rig = capture(SPEED)
		local idle = capture(0)
		-- decor export
		local decorEx = nil
		if def.decor then
			decorEx = { every = def.decor.every, life = def.decor.life or 3, variants = {} }
			local nv = def.decor.variants or 1
			for v = 1, nv do
				local folder = Instance.new("Folder")
				local b = Builder.new(1, folder)
				def.decor.build(b, v, v)
				local drig = Runtime.Rig.new(b, true)
				local dfx = Runtime.Fx.new(drig)
				local vp = {}
				for i, rec in ipairs(drig.parts) do
					vp[i] = partInfo(rec)
				end
				local dbones = {}
				for i, bn in ipairs(drig.bones) do
					dbones[i] = { n = bn.name, p = bn.parent - 1 }
				end
				local dframes = nil
				if def.decor.animate then
					dframes = {}
					local nfr = math.ceil(decorEx.life * 15)
					for f = 0, nfr - 1 do
						table.clear(drig.pose)
						table.clear(drig.stretch)
						def.decor.animate(drig.pose, f / 15, v, dfx)
						drig:solve(CFrame.new(0, -1, 0), 1)
						local fr = { w = {} }
						for bi = 1, #drig.bones do
							table.insert(fr.w, cf12(drig.world[bi]))
						end
						local st = {}
						for name, sv in pairs(drig.stretch) do
							st[tostring(drig.boneIndex[name] - 1)] = { sv.X, sv.Y, sv.Z }
						end
						if next(st) then
							fr.st = st
						end
						dframes[f + 1] = fr
					end
				else
					drig:solve(CFrame.new(0, -1, 0), 1)
					local fr = { w = {} }
					for bi = 1, #drig.bones do
						table.insert(fr.w, cf12(drig.world[bi]))
					end
					dframes = { fr }
				end
				decorEx.variants[v] = { parts = vp, bones = dbones, frames = dframes }
			end
		end
		local line = def.line or {}
		local lineC = Builder.col(line.color or "#ffffff")
		table.insert(exportSkins, {
			id = def.id,
			name = def.name,
			theme = def.theme,
			rarity = def.rarity or "Común",
			description = def.description or "",
			line = { c = c3(lineC), m = line.material or "SmoothPlastic", a = line.transparency or 0 },
			bones = bones,
			parts = parts,
			frames = frames,
			idle = idle,
			decor = decorEx,
		})
		local visible = 0
		for _, rec in ipairs(rig.parts) do
			if not rec.hidden then
				visible += 1
			end
		end
		table.insert(results, string.format("OK  %-18s %-12s bones=%3d parts=%4d visible=%4d decorLive=%d  %.0fms",
			info.id, info.theme, #rig.bones, #rig.parts, visible, decorLive, (os.clock() - t0) * 1000))
		inst:destroy()
	end
end

for _, r in ipairs(results) do
	print(r)
end
print("SKINS", #results, "instances", stats.created, "emitted", stats.emitted, "warnings", #WARNINGS)
if EXPORT then
	print("@@JSON@@" .. enc(exportSkins))
end
