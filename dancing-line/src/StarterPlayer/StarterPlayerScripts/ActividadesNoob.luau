--[[
	ActividadesNoob (22/11/2026): LA VIDA DE CADA ZONA.

	El dueño: "quiero que se sienta vivo... noobs llevando carretillas,
	cultivando, haciendo pruebas de tiro en el oeste... muy buenas actividades,
	bien animadas, en todos los biomas; que no sean siempre las mismas, que no
	se repitan a cada rato, que cada zona sea como su mini pueblito con vida".

	Cada zona tiene su lista de ACTIVIDADES. Los noobs de oficio (6 por zona)
	van eligiendo: la que no han hecho hace poco y que no esté haciendo ya otro
	de la zona (si se puede). Los TIPOS:
	  fijo      en un sitio (a `r` studs de él), con el movimiento `clip`
	            (tiro al blanco, guitarra, pescar, cocinar, pintar la valla...)
	  ruta      va y viene entre `de` y `a` con el movimiento de cargar
	            (carretilla, sacos, cubos, leña, tablones, jarras), parando en
	            cada punta; `viajes` veces
	  pareja    dos noobs juntos (charlar, regatear, guerra de bolas de nieve):
	            se busca compañero entre los demás de la zona
	  circuito  da vueltas alrededor de un sitio (patinar en el lago helado)
	Los SITIOS: un sitio de Lobby.LANDMARKS o una escena de BiomasVida (sus
	posiciones las publica el servidor en ReplicatedStorage.LobbySitiosVida).
	`mira`: "sitio" (de cara a él, por defecto) o "fuera" (de espaldas: el
	tiro al blanco, con sus dianas delante).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lobby = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Lobby"))

local A = {}

A.ZONAS = {
	granja = {
		{ id = "carretilla_heno", tipo = "ruta", clip = "push", carga = "heno", de = "barn", a = "fields", viajes = 2, peso = 3 },
		{ id = "rastrillar", tipo = "fijo", clip = "rake", sitio = "fields", r = 9 },
		{ id = "cavar", tipo = "fijo", clip = "hoe", sitio = "fields", r = 10 },
		{ id = "regar", tipo = "fijo", clip = "water", sitio = "fields", r = 8 },
		{ id = "grano", tipo = "fijo", clip = "seed", sitio = "coop", r = 6 },
		{ id = "fruta", tipo = "fijo", clip = "pick", sitio = "HuertoValla", r = 7 },
		{ id = "pintar", tipo = "fijo", clip = "paint", sitio = "Establo", r = 10 },
		{ id = "cubos", tipo = "ruta", clip = "carry_cubos", de = "Pozo", a = "Establo", viajes = 2 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "farmhouse", r = 9 },
		{ id = "martillo", tipo = "fijo", clip = "hammer", sitio = "barn", r = 13 },
		{ id = "leer", tipo = "fijo", clip = "read", sitio = "farmhouse", r = 10 },
		{ id = "carretilla_fruta", tipo = "ruta", clip = "push", carga = "fruta", de = "HuertoValla", a = "farmhouse", viajes = 2 },
	},
	otono = {
		{ id = "lena", tipo = "fijo", clip = "chop", sitio = "cabin", r = 9, peso = 2 },
		{ id = "cargar_lena", tipo = "ruta", clip = "carry_lena", de = "cabin", a = "camp", viajes = 2 },
		{ id = "hojas", tipo = "fijo", clip = "rake", sitio = "camp", r = 9 },
		{ id = "malvavisco", tipo = "fijo", clip = "marshmallow", sitio = "camp", r = 4 },
		{ id = "guitarra", tipo = "fijo", clip = "guitar", sitio = "camp", r = 5 },
		{ id = "pescar", tipo = "fijo", clip = "fish", sitio = "lakeOtono", r = 21 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "camp", r = 8 },
		{ id = "dibujar", tipo = "fijo", clip = "sketch", sitio = "SetasMagicas", r = 7 },
		{ id = "mapa", tipo = "fijo", clip = "map", sitio = "RuinasOtono", r = 7 },
		{ id = "carretilla_lena", tipo = "ruta", clip = "push", carga = "lena", de = "cabin", a = "TroncoHueco", viajes = 2 },
	},
	bambu = {
		{ id = "barrer", tipo = "fijo", clip = "sweep", sitio = "pagoda", r = 12 },
		{ id = "zen", tipo = "fijo", clip = "rake", sitio = "zen", r = 8 },
		{ id = "taichi", tipo = "fijo", clip = "taichi", sitio = "zen", r = 15, peso = 2 },
		{ id = "meditar", tipo = "fijo", clip = "meditate", sitio = "PuertaLuna", r = 4 },
		{ id = "te", tipo = "fijo", clip = "drink", sitio = "CasaTe", r = 2 },
		{ id = "pescar", tipo = "fijo", clip = "fish", sitio = "koi", r = 26 },
		{ id = "regar", tipo = "fijo", clip = "water", sitio = "Bonsai", r = 3 },
		{ id = "dibujar", tipo = "fijo", clip = "sketch", sitio = "koi", r = 30 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "torii", r = 7 },
		{ id = "cubos", tipo = "ruta", clip = "carry_cubos", de = "koi", a = "CasaTe", viajes = 2, rDe = 25 },
	},
	selva = {
		{ id = "machete", tipo = "fijo", clip = "machete", sitio = "ArcoRaices", r = 7 },
		{ id = "excavar", tipo = "fijo", clip = "excavar", sitio = "CabezaPiedra", r = 4 },
		{ id = "mapa", tipo = "fijo", clip = "map", sitio = "temple", r = 26 },
		{ id = "foto", tipo = "fijo", clip = "photo", sitio = "falls", r = 18 },
		{ id = "fruta", tipo = "fijo", clip = "pick", sitio = "falls", r = 20 },
		{ id = "prismaticos", tipo = "fijo", clip = "binoculars", sitio = "temple", r = 28 },
		{ id = "sacos", tipo = "ruta", clip = "carry_saco", de = "temple", a = "falls", viajes = 2, rDe = 24, rA = 17 },
		{ id = "dibujar", tipo = "fijo", clip = "sketch", sitio = "ColumnaCaida", r = 6 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "ArcoRaices", r = 10 },
		{ id = "tambor", tipo = "fijo", clip = "drum", sitio = "temple", r = 30 },
	},
	oeste = {
		{ id = "tiro", tipo = "fijo", clip = "shoot", sitio = "tower", r = 9, mira = "fuera", peso = 3 },
		{ id = "tiro2", tipo = "fijo", clip = "shoot", sitio = "ranch", r = 16, mira = "fuera", peso = 2 },
		{ id = "lazo", tipo = "fijo", clip = "lasso", sitio = "ranch", r = 13 },
		{ id = "guitarra", tipo = "fijo", clip = "guitar", sitio = "saloon", r = 11 },
		{ id = "mina", tipo = "ruta", clip = "push", carga = "piedra", de = "Mina", a = "store", viajes = 2, rDe = 11 },
		{ id = "oro", tipo = "fijo", clip = "pan", sitio = "trough", r = 9 },
		{ id = "palear", tipo = "fijo", clip = "shovel", sitio = "Mina", r = 10 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "CasaSHERIFF", r = 10 },
		{ id = "barrer", tipo = "fijo", clip = "sweep", sitio = "saloon", r = 12 },
		{ id = "tablones", tipo = "ruta", clip = "carry_tablones", de = "wagon", a = "CasaHOTEL", viajes = 2, rA = 11 },
		{ id = "sentarse", tipo = "fijo", clip = "sit", sitio = "CasaBANCO", r = 11 },
	},
	desierto = {
		{ id = "jarras", tipo = "ruta", clip = "carry_jarra", de = "oasis", a = "Bazar", viajes = 2, rDe = 16, rA = 9, peso = 2 },
		{ id = "regatear", tipo = "pareja", clip = "talk", sitio = "Bazar", r = 9, peso = 2 },
		{ id = "esqueleto", tipo = "fijo", clip = "excavar", sitio = "Esqueleto", r = 4 },
		{ id = "ruinas", tipo = "fijo", clip = "excavar", sitio = "RuinasDesierto", r = 9 },
		{ id = "palear", tipo = "fijo", clip = "shovel", sitio = "pyramid", r = 27 },
		{ id = "prismaticos", tipo = "fijo", clip = "binoculars", sitio = "pyramid", r = 31 },
		{ id = "tambor", tipo = "fijo", clip = "drum", sitio = "tents", r = 11 },
		{ id = "mapa", tipo = "fijo", clip = "map", sitio = "RuinasDesierto", r = 13 },
		{ id = "cocinar", tipo = "fijo", clip = "stir", sitio = "tents", r = 12 },
		{ id = "sacos", tipo = "ruta", clip = "carry_saco", de = "tents", a = "Bazar", viajes = 2, rDe = 11, rA = 10 },
	},
	sabana = {
		{ id = "prismaticos", tipo = "fijo", clip = "binoculars", sitio = "Mirador", r = 5, peso = 2 },
		{ id = "foto", tipo = "fijo", clip = "photo", sitio = "waterhole", r = 21, peso = 2 },
		{ id = "dibujar", tipo = "fijo", clip = "sketch", sitio = "waterhole", r = 23 },
		{ id = "guia", tipo = "fijo", clip = "point", sitio = "bigRock", r = 18 },
		{ id = "charla", tipo = "pareja", clip = "talk", sitio = "Mirador", r = 8 },
		{ id = "cocinar", tipo = "fijo", clip = "stir", sitio = "bigRock", r = 19 },
		{ id = "tambor", tipo = "fijo", clip = "drum", sitio = "bigRock", r = 20 },
		{ id = "cubos", tipo = "ruta", clip = "carry_cubos", de = "waterhole", a = "Mirador", viajes = 2, rDe = 19, rA = 6 },
		{ id = "mapa", tipo = "fijo", clip = "map", sitio = "bigRock", r = 17 },
		{ id = "bailar", tipo = "fijo", clip = "dance", sitio = "bigRock", r = 21 },
	},
	invierno = {
		{ id = "cascada", tipo = "fijo", clip = "icepick", sitio = "CascadaHelada", r = 6 },
		{ id = "picar", tipo = "fijo", clip = "icepick", sitio = "frozenLake", r = 9 },
		{ id = "pesca_hielo", tipo = "fijo", clip = "fish", sitio = "frozenLake", r = 11 },
		{ id = "patinar", tipo = "circuito", clip = "skate", sitio = "frozenLake", r = 12, peso = 3 },
		{ id = "bolas", tipo = "pareja", clip = "snowball", sitio = "igloo", r = 12, sep = 9, peso = 2 },
		{ id = "nieve", tipo = "ruta", clip = "push", carga = "nieve", de = "igloo", a = "igloo2", viajes = 2, rDe = 11, rA = 10 },
		{ id = "lena", tipo = "fijo", clip = "chop", sitio = "CabanaInvierno", r = 9 },
		{ id = "cargar_lena", tipo = "ruta", clip = "carry_lena", de = "CabanaInvierno", a = "igloo", viajes = 2, rDe = 9, rA = 11 },
		{ id = "cocinar", tipo = "fijo", clip = "stir", sitio = "igloo", r = 11 },
		{ id = "palear", tipo = "fijo", clip = "shovel", sitio = "igloo2", r = 10 },
	},
}

--[[
	(22/11/2026) LA VIDA DEL PUEBLITO de cada zona (PueblosZonas): la mina,
	las vetas, el montón, el mercado, la plaza, los oficios (yunque, horno,
	leñera, mesa de la taberna) y los campos de las afueras. Las mismas para
	todas las zonas, con la carga y la música de cada una; las que no tengan
	su sitio en una zona no salen (A.elegir mira que exista).
]]

local CARGA_CAMPO = { granja = "fruta", otono = "fruta", selva = "fruta", desierto = "fruta", bambu = "tierra", oeste = "heno", sabana = "heno", invierno = "lena" }
local MUSICA = { granja = "guitar", otono = "guitar", bambu = "taichi", selva = "drum", oeste = "guitar", desierto = "drum", sabana = "drum", invierno = "guitar" }
-- lo del fondo de cada pueblo (PueblosZonas: la mina solo en el oeste)
local REMATE_ACT = {
	oeste = {
		{ id = "vagoneta", tipo = "ruta", clip = "push", carga = "piedra", de = "Mina", a = "Monton", viajes = 2, rDe = 3, rA = 4, peso = 3 },
		{ id = "picar_veta", tipo = "fijo", clip = "icepick", sitio = "Vetas", r = 3.5, peso = 2 },
		{ id = "palear_monton", tipo = "fijo", clip = "shovel", sitio = "Monton", r = 4 },
	},
	granja = {
		{ id = "sacos_silo", tipo = "ruta", clip = "carry_saco", de = "Sacos", a = "Mercado", viajes = 2, rDe = 3, rA = 3, peso = 3 },
		{ id = "silo_palear", tipo = "fijo", clip = "shovel", sitio = "Silos", r = 4, peso = 2 },
		{ id = "heno_silo", tipo = "ruta", clip = "push", carga = "heno", de = "Campo", a = "Silos", viajes = 2, rDe = 15, rA = 4 },
	},
	otono = {
		{ id = "troncos", tipo = "fijo", clip = "chop", sitio = "Troncos", r = 3.5, peso = 3 },
		{ id = "tablones_mercado", tipo = "ruta", clip = "carry_tablones", de = "Tablones", a = "Mercado", viajes = 2, rDe = 3, rA = 3, peso = 2 },
		{ id = "aserradero", tipo = "fijo", clip = "hammer", sitio = "Aserradero", r = 4 },
	},
	bambu = {
		{ id = "santuario_meditar", tipo = "fijo", clip = "meditate", sitio = "Santuario", r = 5, peso = 2 },
		{ id = "santuario_barrer", tipo = "fijo", clip = "sweep", sitio = "Santuario", r = 8, peso = 2 },
		{ id = "gong", tipo = "fijo", clip = "drum", sitio = "Gong", r = 2.5 },
	},
	selva = {
		{ id = "arbol_prismaticos", tipo = "fijo", clip = "binoculars", sitio = "ArbolGigante", r = 9, peso = 2 },
		{ id = "arbol_fruta", tipo = "fijo", clip = "pick", sitio = "ArbolGigante", r = 7, peso = 2 },
		{ id = "arbol_sacos", tipo = "ruta", clip = "carry_saco", de = "Escalera", a = "Mercado", viajes = 2, rDe = 3, rA = 3 },
	},
	desierto = {
		{ id = "noria_jarras", tipo = "ruta", clip = "carry_jarra", de = "Alberca", a = "Mercado", viajes = 2, rDe = 3, rA = 3, peso = 3 },
		{ id = "noria", tipo = "fijo", clip = "water", sitio = "Noria", r = 3 },
		{ id = "caravana", tipo = "pareja", clip = "talk", sitio = "Caravana", r = 2, sep = 3.6, peso = 2 },
	},
	sabana = {
		{ id = "lapa_tambores", tipo = "fijo", clip = "drum", sitio = "Tambores", r = 4, peso = 2 },
		{ id = "lapa_baile", tipo = "fijo", clip = "dance", sitio = "Lapa", r = 7, peso = 2 },
		{ id = "lapa_charla", tipo = "pareja", clip = "talk", sitio = "Lapa", r = 3, sep = 4 },
	},
	invierno = {
		{ id = "termas", tipo = "fijo", clip = "drink", sitio = "Termas", r = 8, peso = 2 },
		{ id = "termas_charla", tipo = "pareja", clip = "talk", sitio = "Termas", r = 10, sep = 3.8, peso = 2 },
		{ id = "sauna_lena", tipo = "fijo", clip = "chop", sitio = "Sauna", r = 3 },
	},
}
for zona, lista in pairs(A.ZONAS) do
	for _, act in ipairs(REMATE_ACT[zona] or {}) do
		table.insert(lista, act)
	end
	-- (22/11/2026) entrar en casa: a la suya (descansar, comer) o de visita a
	-- otra (la panadería, la herrería, un vecino)
	table.insert(lista, { id = "casa", tipo = "casa", peso = 3 })
	table.insert(lista, { id = "visita", tipo = "casa", visita = true, peso = 2 })
	for _, act in ipairs({
		{ id = "mercado", tipo = "pareja", clip = "talk", sitio = "Mercado", r = 2, sep = 3.6, peso = 2 },
		{ id = "mercado2", tipo = "pareja", clip = "talk", sitio = "Mercado2", r = 2, sep = 3.6 },
		{ id = "plaza_charla", tipo = "pareja", clip = "talk", sitio = "Plaza", r = 8, peso = 2 },
		{ id = "plaza_musica", tipo = "fijo", clip = MUSICA[zona], sitio = "Plaza", r = 9 },
		{ id = "plaza_baile", tipo = "fijo", clip = "dance", sitio = "Plaza", r = 7 },
		{ id = "plaza_barrer", tipo = "fijo", clip = "sweep", sitio = "Plaza", r = 11 },
		{ id = "yunque", tipo = "fijo", clip = "hammer", sitio = "Yunque", r = 2.2, peso = 2 },
		{ id = "horno", tipo = "fijo", clip = "stir", sitio = "Horno", r = 2.6, peso = 2 },
		{ id = "lenera", tipo = "fijo", clip = "chop", sitio = "Lenera", r = 2.6 },
		{ id = "taberna", tipo = "fijo", clip = "drink", sitio = "Mesa", r = 2.4 },
		{ id = "huerto", tipo = "fijo", clip = "hoe", sitio = "Campo", r = 5, peso = 2 },
		{ id = "huerto_regar", tipo = "fijo", clip = "water", sitio = "Campo2", r = 5 },
		{ id = "huerto_semilla", tipo = "fijo", clip = "seed", sitio = "Campo3", r = 5 },
		{ id = "cosecha", tipo = "ruta", clip = "push", carga = CARGA_CAMPO[zona], de = "Campo4", a = "Mercado2", viajes = 2, rDe = 15, rA = 3 },
		{ id = "sacos_mercado", tipo = "ruta", clip = "carry_saco", de = "Campo", a = "Mercado", viajes = 2, rDe = 15, rA = 3 },
	}) do
		table.insert(lista, act)
	end
end

-- (22/11/2026) Las casas de un pueblo con puerta (los nombres, sin prefijo).
local casasGuardadas = {}
function A.casas(zona)
	local c = casasGuardadas[zona]
	if c then
		return c
	end
	local f = ReplicatedStorage:FindFirstChild("LobbySitiosVida")
	if not f then
		return {}
	end
	c = {}
	local pre = zona .. "_Puerta_"
	for k in pairs(f:GetAttributes()) do
		if k:sub(1, #pre) == pre then
			table.insert(c, k:sub(#pre + 1))
		end
	end
	table.sort(c)
	if #c > 0 then
		casasGuardadas[zona] = c
	end
	return c
end

-- Dónde está un sitio (escena de BiomasVida o sitio de LANDMARKS), o nil.
function A.donde(zona, nombre)
	local f = ReplicatedStorage:FindFirstChild("LobbySitiosVida")
	local v = f and f:GetAttribute(zona .. "_" .. nombre)
	if typeof(v) == "Vector3" then
		return v
	end
	if Lobby.LANDMARKS[nombre] and Lobby.LANDMARKS[nombre][1] == zona then
		return Lobby.landmark(nombre)
	end
	return nil
end

-- Elige la siguiente actividad de un noob: no las últimas que hizo y, si se
-- puede, no una que ya esté haciendo otro de la zona. `ocupadas`: id -> true.
function A.elegir(zona, recientes, ocupadas, rng)
	local lista = A.ZONAS[zona]
	if not lista then
		return nil
	end
	local function candidatas(estricto)
		local c, total = {}, 0
		for _, act in ipairs(lista) do
			local reciente = false
			for _, r in ipairs(recientes) do
				if r == act.id then
					reciente = true
				end
			end
			local ok = not reciente and (not estricto or not ocupadas[act.id])
			-- (que exista su sitio)
			local sitio = act.sitio or act.de
			if ok and act.tipo == "casa" then
				ok = #A.casas(zona) > 0
				if ok then
					table.insert(c, act)
					total += act.peso or 1
				end
			elseif ok and A.donde(zona, sitio) and (not act.a or A.donde(zona, act.a)) then
				table.insert(c, act)
				total += act.peso or 1
			end
		end
		return c, total
	end
	local c, total = candidatas(true)
	if #c == 0 then
		c, total = candidatas(false)
	end
	if #c == 0 then
		return nil
	end
	local x = rng:NextNumber() * total
	for _, act in ipairs(c) do
		x -= act.peso or 1
		if x <= 0 then
			return act
		end
	end
	return c[#c]
end

return A
