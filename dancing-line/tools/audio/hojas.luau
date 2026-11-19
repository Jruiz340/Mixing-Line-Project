--[[
	Hojas de sonido: junta muchos .ogg (Vorbis, mismos ajustes) en UN solo
	.ogg sin volver a codificar (copia los paquetes de audio en un único
	flujo, con sus tiempos y CRC rehechos), y apunta dónde empieza y cuánto
	dura cada uno. En el juego, un Sound con PlaybackRegion toca solo su trozo.

	lune run tools/audio/hojas.luau <carpeta raíz> <salida> <plan.json>
	plan.json: { "hojas": [ { "nombre": "golem_arrecife", "prefijos": ["golems/arrecife/"] }, ... ] }
	Escribe <salida>/<nombre>.ogg y <salida>/indice.json
	({ hojas = { nombre = { archivos = { [clave] = {ini, dur} } } } }).
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

-- CRC de Ogg (polinomio 0x04C11DB7, sin reflejar)
local CRC = {}
for i = 0, 255 do
	local r = bit32.lshift(i, 24)
	for _ = 1, 8 do
		if bit32.band(r, 0x80000000) ~= 0 then
			r = bit32.bxor(bit32.lshift(r, 1), 0x04C11DB7)
		else
			r = bit32.lshift(r, 1)
		end
	end
	CRC[i] = r
end
local function crc(s: string): number
	local c = 0
	for i = 1, #s do
		c = bit32.bxor(bit32.lshift(c, 8), CRC[bit32.bxor(bit32.rshift(c, 24), string.byte(s, i))])
	end
	return c
end

-- lee las páginas y arma los paquetes
local function paquetes(s: string)
	local out = {}
	local cur = {}
	local i = 1
	local ultimoGranulo = 0
	while i <= #s do
		assert(s:sub(i, i + 3) == "OggS", "página rota en " .. i)
		local granulo = string.unpack("<i8", s, i + 6)
		local nseg = string.byte(s, i + 26)
		local p = i + 27 + nseg
		for k = 1, nseg do
			local l = string.byte(s, i + 26 + k)
			table.insert(cur, s:sub(p, p + l - 1))
			p += l
			if l < 255 then
				table.insert(out, table.concat(cur))
				cur = {}
			end
		end
		if granulo >= 0 then
			ultimoGranulo = granulo
		end
		i = p
	end
	return out, ultimoGranulo
end

-- lector de bits (LSB primero, como Vorbis)
local function bits(s: string)
	local pos = 0
	return function(n: number): number
		local v = 0
		for k = 0, n - 1 do
			local byte = string.byte(s, pos // 8 + 1) or 0
			local b = bit32.band(bit32.rshift(byte, pos % 8), 1)
			v += b * 2 ^ k
			pos += 1
		end
		return v
	end
end

local function ilog(x: number): number
	local n = 0
	while x > 0 do
		n += 1
		x //= 2
	end
	return n
end

-- los "modos" del setup, leídos de atrás hacia delante (como el analizador de ffmpeg)
local function modos(setup: string): { boolean }
	local nb = #setup * 8
	local function bit(p: number): number
		local byte = string.byte(setup, p // 8 + 1)
		return bit32.band(bit32.rshift(byte, p % 8), 1)
	end
	local function leer(p: number, n: number): number
		local v = 0
		for k = 0, n - 1 do
			v += bit(p + k) * 2 ^ k
		end
		return v
	end
	-- el último bit a 1 es el "framing"
	local p = nb - 1
	while p >= 0 and bit(p) == 0 do
		p -= 1
	end
	p -= 1 -- justo antes del framing
	-- cada modo: blockflag(1) windowtype(16)=0 transformtype(16)=0 mapping(8); antes, count-1 en 6 bits
	local flags = {}
	local cuenta = 0
	local pos = p + 1
	while pos - 41 >= 0 do
		local ini = pos - 41
		if leer(ini + 1, 16) ~= 0 or leer(ini + 17, 16) ~= 0 then
			break
		end
		table.insert(flags, 1, bit(ini) == 1)
		cuenta += 1
		pos = ini
		-- ¿los 6 bits de antes dicen exactamente cuántos modos llevamos? y que no se pueda seguir
		if pos - 6 >= 0 and leer(pos - 6, 6) + 1 == cuenta then
			local ini2 = pos - 41
			local otro = ini2 >= 0 and leer(ini2 + 1, 16) == 0 and leer(ini2 + 17, 16) == 0
			if not otro then
				break
			end
		end
	end
	assert(cuenta > 0, "sin modos")
	return flags
end

type Archivo = { clave: string, pk: { string }, granulo: number, tam: { number } }

local function analizar(ruta: string, clave: string)
	local s = fs.readFile(ruta)
	local pk, gran = paquetes(s)
	local id = pk[1]
	assert(id:sub(2, 7) == "vorbis")
	local canales = string.byte(id, 12)
	local rate = string.unpack("<I4", id, 13)
	local bsb = string.byte(id, 29)
	local bs0, bs1 = 2 ^ bit32.band(bsb, 15), 2 ^ bit32.rshift(bsb, 4)
	local m = modos(pk[3])
	local nbits = ilog(#m - 1)
	local tam = {}
	for k = 4, #pk do
		local r = bits(pk[k])
		assert(r(1) == 0, "no es audio")
		local modo = r(nbits) + 1
		tam[k - 3] = if m[modo] then bs1 else bs0
	end
	-- comprobar: lo que da la cuenta de bloques alcanza el último gránulo (y poco más)
	local total = 0
	for k = 2, #tam do
		total += tam[k - 1] / 4 + tam[k] / 4
	end
	assert(total >= gran and total - gran <= bs1, string.format("%s: cuenta %d vs gránulo %d", clave, total, gran))
	return {
		clave = clave,
		cab = { pk[1], pk[2], pk[3] },
		audio = { table.unpack(pk, 4) },
		tam = tam,
		granulo = gran,
		rate = rate,
		canales = canales,
		ajustes = pk[1]:sub(1, 30) .. pk[3],
	}
end

-- arma páginas Ogg
local function escritor(serial: number)
	local partes = {}
	local seq = 0
	local function pagina(pks: { string }, granulo: number, tipo: number)
		local lacing = {}
		local cuerpo = {}
		for _, p in pks do
			local l = #p
			while l >= 255 do
				table.insert(lacing, 255)
				l -= 255
			end
			table.insert(lacing, l)
			table.insert(cuerpo, p)
		end
		assert(#lacing <= 255)
		local cab = "OggS" .. string.char(0, tipo) .. string.pack("<i8", granulo) .. string.pack("<I4", serial) .. string.pack("<I4", seq) .. string.pack("<I4", 0) .. string.char(#lacing)
		local lac = {}
		for _, v in lacing do
			table.insert(lac, string.char(v))
		end
		local pag = cab .. table.concat(lac) .. table.concat(cuerpo)
		local c = crc(pag)
		pag = pag:sub(1, 22) .. string.pack("<I4", c) .. pag:sub(27)
		table.insert(partes, pag)
		seq += 1
	end
	return pagina, function()
		return table.concat(partes)
	end
end

local raiz, salida, planRuta = process.args[1], process.args[2], process.args[3]
local plan = serde.decode("json", fs.readFile(planRuta))

local todos = {}
local function walk(dir: string, rel: string)
	for _, name in fs.readDir(dir) do
		local full = dir .. "/" .. name
		if fs.isDir(full) then
			walk(full, rel .. name .. "/")
		elseif name:sub(-4) == ".ogg" then
			table.insert(todos, { ruta = full, clave = rel .. name:sub(1, -5) })
		end
	end
end
walk(raiz, "")
table.sort(todos, function(a, b)
	return a.clave < b.clave
end)

if not fs.isDir(salida) then
	fs.writeDir(salida)
end
local indice = { hojas = {} }
local usados = {}
local serial = 0x4D4C0000
for _, h in plan.hojas do
	local lista = {}
	for _, t in todos do
		for _, pre in h.prefijos do
			if t.clave:sub(1, #pre) == pre and not usados[t.clave] then
				usados[t.clave] = true
				table.insert(lista, analizar(t.ruta, t.clave))
				break
			end
		end
	end
	assert(#lista > 0, "hoja vacía: " .. h.nombre)
	-- todos con los mismos ajustes (si no, no se pueden juntar sin recodificar)
	local base = lista[1]
	for _, a in lista do
		assert(a.ajustes == base.ajustes, h.nombre .. ": ajustes distintos en " .. a.clave)
	end
	serial += 1
	local pagina, fin = escritor(serial)
	pagina({ base.cab[1] }, 0, 2)
	pagina({ base.cab[2], base.cab[3] }, 0, 0)
	local pos = 0 -- muestras ya sacadas
	local prev = nil
	local archivos = {}
	local buf, bufTam = {}, 0
	local function vaciar(granulo: number, ultima: boolean)
		if #buf > 0 then
			pagina(buf, granulo, if ultima then 4 else 0)
			buf, bufTam = {}, 0
		end
	end
	for _, a in lista do
		for k, p in a.audio do
			if k == 2 then
				archivos[a.clave] = { ini = pos / a.rate, dur = a.granulo / a.rate }
			end
			local t = a.tam[k]
			-- el paquete cabe en la página (tope de 255 trozos y ~4 KB); si no,
			-- se cierra la página con el gránulo = muestras hasta su último paquete
			local segs = #p // 255 + 1
			local usadosSeg = 0
			for _, q in buf do
				usadosSeg += #q // 255 + 1
			end
			if usadosSeg + segs > 255 or bufTam + #p > 4096 then
				vaciar(pos, false)
			end
			if prev then
				pos += prev / 4 + t / 4
			end
			prev = t
			table.insert(buf, p)
			bufTam += #p
		end
	end
	vaciar(pos, true)
	fs.writeFile(salida .. "/" .. h.nombre .. ".ogg", fin())
	local seg = pos / base.rate
	indice.hojas[h.nombre] = { archivos = archivos, duracion = seg }
	local n = 0
	for _ in archivos do
		n += 1
	end
	print(string.format("%-22s %3d sonidos  %6.1f s", h.nombre, n, seg))
end
local sobran = 0
for _, t in todos do
	if not usados[t.clave] then
		sobran += 1
		print("SIN HOJA: " .. t.clave)
	end
end
fs.writeFile(salida .. "/indice.json", serde.encode("json", indice, true))
print("sin hoja:", sobran)
