--!nonstrict
--[[
	LineSkins — 36 skins detalladas para la cabeza de la línea (estilo Dancing Line)
	==============================================================================

	API pública:
		LineSkins.list()                      -> { {id, name, theme, rarity, description, lineColor, glow}, ... }
		LineSkins.get(id)                     -> definición completa de la skin
		LineSkins.themes()                    -> { "Animales", "Personajes", "Naturaleza", "Fantasía", "Sci-Fi", "Abstractas" }
		LineSkins.create(id, opts)            -> instancia (ver Runtime.luau)
			inst:update(dt, headCFrame, input?)
			inst:styleSegment(segmentPart)    -- pinta un segmento del rastro de la línea
			inst:die() / inst:revive()
			inst:setVisible(bool) / inst:destroy()
		LineSkins.lineStyle(id)               -> { color: Color3, material: Enum.Material, transparency, reflectance }

	Todo es cosmético y está pensado para ejecutarse en el CLIENTE (LocalScript).
]]

local Runtime = require(script.Runtime)
local Builder = require(script.Builder)

local Skins = script.Skins

-- Orden de la tienda: { carpeta, módulo }
local ORDER = {
	{ "Animales", "OsoExplorador" },
	{ "Animales", "ZorroArtico" },
	{ "Animales", "Pinguino" },
	{ "Animales", "Colibri" },
	{ "Animales", "Rana" },
	{ "Animales", "OsoPolar" },
	{ "Animales", "ChivaPatinadora" },
	{ "Animales", "GatoRaton" },
	{ "Animales", "Chiguiro" },
	{ "Animales", "Tucan" },
	{ "Animales", "Ajolote" },
	{ "Animales", "TRex" },
	{ "Personajes", "Morita" },
	{ "Personajes", "ParejaGala" },
	{ "Personajes", "AbueloObrero" },
	{ "Personajes", "Astronauta" },
	{ "Naturaleza", "FlorCerezo" },
	{ "Naturaleza", "HojaArce" },
	{ "Naturaleza", "CristalCueva" },
	{ "Naturaleza", "CopoNieve" },
	{ "Naturaleza", "SetaLuminosa" },
	{ "Fantasia", "DragonBebe" },
	{ "Fantasia", "Fenix" },
	{ "Fantasia", "Fantasmita" },
	{ "Fantasia", "ReySlime" },
	{ "Fantasia", "Grimorio" },
	{ "SciFi", "Platillo" },
	{ "SciFi", "Cohete" },
	{ "SciFi", "RobotMonociclo" },
	{ "SciFi", "NucleoAtomico" },
	{ "SciFi", "Satelite" },
	{ "Abstractas", "Tesseracto" },
	{ "Abstractas", "HeliceADN" },
	{ "Abstractas", "Galaxia" },
	{ "Abstractas", "Ecualizador" },
	{ "Abstractas", "Giroscopio" },
}

local LineSkins = {}
LineSkins.Builder = Builder
LineSkins.Runtime = Runtime

local defs = {}
local byId = {}

local REQUIRED = { "id", "name", "theme", "build", "animate" }

for _, entry in ipairs(ORDER) do
	local folder = Skins:FindFirstChild(entry[1])
	local mod = folder and folder:FindFirstChild(entry[2])
	if not mod then
		warn("[LineSkins] Falta el módulo " .. entry[1] .. "/" .. entry[2])
	else
		local ok, def = pcall(require, mod)
		if not ok then
			warn("[LineSkins] Error cargando " .. entry[2] .. ": " .. tostring(def))
		else
			for _, key in ipairs(REQUIRED) do
				assert(def[key] ~= nil, "[LineSkins] " .. entry[2] .. " no define '" .. key .. "'")
			end
			assert(not byId[def.id], "[LineSkins] id duplicado: " .. def.id)
			def.order = #defs + 1
			defs[#defs + 1] = def
			byId[def.id] = def
		end
	end
end

function LineSkins.list()
	local out = {}
	for i, def in ipairs(defs) do
		local line = def.line or {}
		out[i] = {
			id = def.id,
			name = def.name,
			theme = def.theme,
			rarity = def.rarity or "Común",
			description = def.description or "",
			lineColor = Builder.col(line.color or "#ffffff"),
			glow = line.material == "Neon",
		}
	end
	return out
end

function LineSkins.themes()
	local seen, out = {}, {}
	for _, def in ipairs(defs) do
		if not seen[def.theme] then
			seen[def.theme] = true
			out[#out + 1] = def.theme
		end
	end
	return out
end

function LineSkins.get(id)
	return byId[id]
end

function LineSkins.create(id, opts)
	local def = byId[id]
	assert(def, "[LineSkins] skin desconocida: " .. tostring(id))
	return Runtime.new(def, opts)
end

function LineSkins.lineStyle(id)
	local def = byId[id]
	assert(def, "[LineSkins] skin desconocida: " .. tostring(id))
	local line = def.line or {}
	return {
		color = Builder.col(line.color or "#ffffff"),
		-- (12/11/2026) sin neón
		material = Enum.Material[(line.material == "Neon" and "SmoothPlastic") or line.material or "SmoothPlastic"],
		transparency = line.transparency or 0,
		reflectance = line.reflectance or 0,
	}
end

return LineSkins
