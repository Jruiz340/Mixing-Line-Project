--[[
	ShareCode
	Los codigos para compartir un nivel del editor: 6 letras y numeros,
	sin los que se confunden al dictarlos o copiarlos a mano (0/O, 1/I/L).
	El servidor (EditorService) los reparte y guarda; aqui solo se crean y
	se limpian los que escribe el jugador.
]]

local ShareCode = {}

ShareCode.ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
ShareCode.LENGTH = 6

-- Un codigo nuevo. rng: un Random (para poder probarlo).
function ShareCode.make(rng)
	local out = table.create(ShareCode.LENGTH)
	for i = 1, ShareCode.LENGTH do
		local k = rng:NextInteger(1, #ShareCode.ALPHABET)
		out[i] = ShareCode.ALPHABET:sub(k, k)
	end
	return table.concat(out)
end

--[[
	Lo que escribe el jugador, limpio: mayusculas, sin espacios ni guiones.
	Devuelve el codigo, o nil si no es valido (largo distinto o letras que
	no existen en los codigos, como la O o la I).
]]
function ShareCode.normalize(text)
	if typeof(text) ~= "string" or #text > 40 then
		return nil
	end
	local code = text:upper():gsub("[%s%-_]", "")
	if #code ~= ShareCode.LENGTH then
		return nil
	end
	for i = 1, #code do
		if not ShareCode.ALPHABET:find(code:sub(i, i), 1, true) then
			return nil
		end
	end
	return code
end

-- Para mostrarlo: ABC-DEF.
function ShareCode.pretty(code)
	return code:sub(1, 3) .. "-" .. code:sub(4)
end

return ShareCode
