--[[
	Cuenta los ESCALONES que da la línea en un nivel (marca "step" de Run) y
	de qué altura: los pequeños son los que hacen que no se vea fluida.
	Uso: lune run tools/ver/escalones.luau <nivel|ruta> [...]
]]
local process = require("@lune/process")
local Raster = require("./Raster")
for _, id in ipairs(process.args) do
	local r = Raster.open(id)
	local Run, world, level = r.Run, r.world, r.level
	local s = Run.new(world)
	Run.advance(s, (level.length or 120) + 2, level.solution)
	local prevY = nil
	local bins = { small = 0, mid = 0, big = 0, up = 0, down = 0 }
	local ups = {}
	for _, p in ipairs(s.path) do
		if p.kind == "step" and prevY then
			local d = p.y - prevY
			local a = math.abs(d)
			if a < 0.5 then
				bins.small += 1
			elseif a < 1 then
				bins.mid += 1
			else
				bins.big += 1
			end
			if d > 0 then
				bins.up += 1
				if #ups < 8 then
					table.insert(ups, string.format("%.1fs +%.2f", p.t, d))
				end
			else
				bins.down += 1
			end
		end
		prevY = p.y
	end
	print(string.format("%-16s fin=%s t=%.1f  escalones: <0.5=%d 0.5-1=%d >1=%d (suben %d, bajan %d)  %s",
		r.name, tostring(s.over), s.t, bins.small, bins.mid, bins.big, bins.up, bins.down, table.concat(ups, ", ")))
end
