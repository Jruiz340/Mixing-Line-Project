--[[
	Groups
	Los grupos de una pieza. Como en Geometry Dash, una pieza puede estar
	en hasta MAX grupos a la vez: un trigger que apunte a cualquiera de
	ellos la anima.

	En la instancia:  Group  = numero (el principal, el de siempre)
	                  Groups = "3,7,12" (los demas; un atributo de Roblox no
	                           puede ser una lista)
	En los datos:     g  = numero,  gs = { 3, 7, 12 }   (ver LevelData)

	Un nivel viejo solo tiene Group / g y sigue igual.
]]

local Groups = {}

Groups.MAX = 10
Groups.MAX_ID = 9999

local function valid(n)
	return typeof(n) == "number" and n == n and n >= 1 and n <= Groups.MAX_ID and math.floor(n) == n
end

--[[
	Una lista limpia de grupos extra: numeros enteros 1..MAX_ID, sin
	repetir, sin `primary`, como mucho MAX - 1. Acepta texto ("3, 7 12")
	o una lista de numeros.
]]
function Groups.clean(value, primary)
	local out, seen = {}, {}
	if primary then
		seen[primary] = true
	end
	local function add(n)
		n = tonumber(n)
		if valid(n) and not seen[n] and #out < Groups.MAX - 1 then
			seen[n] = true
			table.insert(out, n)
		end
	end
	if typeof(value) == "string" then
		for digits in string.gmatch(value, "%d+") do
			add(digits)
		end
	elseif typeof(value) == "table" then
		for _, n in ipairs(value) do
			if typeof(n) == "number" then
				add(n)
			end
		end
	end
	return out
end

function Groups.format(list)
	local parts = {}
	for _, n in ipairs(list or {}) do
		table.insert(parts, tostring(n))
	end
	return table.concat(parts, ",")
end

-- Todos los grupos de una instancia: el principal primero.
function Groups.of(instance)
	local list = {}
	local primary = instance:GetAttribute("Group")
	if valid(primary) then
		table.insert(list, primary)
	else
		primary = nil
	end
	for _, n in ipairs(Groups.clean(instance:GetAttribute("Groups"), primary)) do
		table.insert(list, n)
	end
	return list
end

-- Si la instancia tiene algun grupo.
function Groups.any(instance)
	return instance:GetAttribute("Group") ~= nil or instance:GetAttribute("Groups") ~= nil
end

function Groups.has(instance, n)
	for _, g in ipairs(Groups.of(instance)) do
		if g == n then
			return true
		end
	end
	return false
end

return Groups
