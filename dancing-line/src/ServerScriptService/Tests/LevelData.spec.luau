-- LevelData: el formato de los niveles del editor. sanitize es la frontera
-- (lo que llega de un cliente no se cree); buildModel y objectsFromModel
-- convierten entre datos e instancias.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local LevelData = require(Modules:WaitForChild("LevelData"))

local function raw(fields)
	local data = { meta = { name = "Prueba", theme = Config.defaultTheme }, turns = { 1, 2 }, objects = {} }
	for k, v in pairs(fields or {}) do
		data[k] = v
	end
	return data
end

local function block(extra)
	local obj = { t = "part", shape = "Block", p = { 1, 2, 3 }, r = { 0, 90, 0 }, s = { 4, 1, 4 }, c = { 10, 20, 30 }, m = "Neon", tr = 0.5 }
	for k, v in pairs(extra or {}) do
		obj[k] = v
	end
	return obj
end

return function(t)
	t.test("new: un nivel vacio valido, con plantilla", function()
		local piece = { t = "part", shape = "Block", p = { 0, 0, 0 }, r = { 0, 0, 0 }, s = { 4, 1, 4 }, c = { 1, 2, 3 }, m = "SmoothPlastic", tr = 0, a = { Start = true } }
		local data = LevelData.new({ name = "X", bpm = 100, turns = { 1, 2 }, objects = { piece } })
		t.eq(data.version, LevelData.VERSION)
		t.eq(data.meta.name, "X")
		t.eq(data.meta.bpm, 100)
		t.eq(#data.turns, 0, "los giros marcados ya no existen: no se copian")
		t.eq(#data.objects, 1, "las piezas de la plantilla, si")
		t.ok(data.objects[1] ~= piece and data.objects[1].a ~= piece.a, "y cada una es una copia propia")
		t.ok(LevelData.sanitize(data), "lo que crea new pasa la frontera")
	end)

	t.test("toLevel: la tabla que entiende Chart, con el escenario colgado", function()
		local data = LevelData.new({ bpm = 128, studsPerBeat = 8, turns = { 1 } })
		local level = LevelData.toLevel(data, "abc")
		t.eq(level.bpm, 128)
		t.eq(level.studsPerBeat, 8)
		t.eq(level.turns, data.turns)
		t.eq(level.scene, data)
		t.eq(level.dataId, "abc")
	end)

	t.test("sanitize: devuelve una tabla NUEVA, nunca la original", function()
		local input = raw()
		local clean = LevelData.sanitize(input)
		t.ok(clean ~= input)
		t.ok(clean.meta ~= input.meta)
		t.ok(clean.turns ~= input.turns)
	end)

	t.test("sanitize: rechaza lo que no es un nivel", function()
		t.no(LevelData.sanitize(nil))
		t.no(LevelData.sanitize("hola"))
		t.no(LevelData.sanitize({ turns = {} }))
	end)

	t.test("sanitize: giros invalidos o demasiados", function()
		t.eq(select(2, LevelData.sanitize(raw({ turns = { 2, 1 } }))), "giros invalidos")
		t.eq(select(2, LevelData.sanitize(raw({ turns = { 1, 0 / 0 } }))), "giros invalidos")
		t.eq(select(2, LevelData.sanitize(raw({ turns = { 4000 } }))), "giros invalidos")
		t.eq(select(2, LevelData.sanitize(raw({ turns = { "1" } }))), "giros invalidos")
		local many = {}
		for i = 1, LevelData.MAX_TURNS + 1 do
			many[i] = i * 0.1
		end
		t.eq(select(2, LevelData.sanitize(raw({ turns = many }))), "demasiados giros")
	end)

	t.test("sanitize: el audio se rearma desde sus digitos", function()
		local clean = LevelData.sanitize(raw({ meta = { audioId = "rbxassetid://123<script>" } }))
		t.eq(clean.meta.audioId, "rbxassetid://123")
		clean = LevelData.sanitize(raw({ meta = { audioId = "nada" } }))
		t.eq(clean.meta.audioId, "")
	end)

	t.test("sanitize: nombre recortado, tema desconocido al de por defecto, numeros acotados", function()
		local clean = LevelData.sanitize(raw({ meta = { name = string.rep("a", 100), theme = "marte", bpm = 99999, studsPerBeat = -3 } }))
		t.eq(#clean.meta.name, LevelData.MAX_NAME)
		t.eq(clean.meta.theme, Config.defaultTheme)
		t.eq(clean.meta.bpm, 400)
		t.eq(clean.meta.studsPerBeat, 1)
	end)

	t.test("sanitize: partes limpias (forma, material, atributos que no existen)", function()
		local clean = LevelData.sanitize(raw({ objects = {
			block({ shape = "Torus", m = "NoExiste", a = { Anim = "explotar", Easing = "inout", Solid = "si", Hack = 1, At = 3 } }),
			block({ p = { 0 / 0, 0, 0 } }),
		} }))
		t.eq(#clean.objects, 1, "la parte sin posicion valida se descarta")
		local obj = clean.objects[1]
		t.eq(obj.shape, "Block")
		t.eq(obj.m, "SmoothPlastic")
		t.no(obj.a.Anim, "animacion desconocida")
		t.eq(obj.a.Easing, "inout")
		t.no(obj.a.Solid, "Solid tiene que ser true, no un texto")
		t.no(obj.a.Hack)
		t.eq(obj.a.At, 3)
	end)

	t.test("sanitize: tope de objetos", function()
		local objects = {}
		for i = 1, LevelData.MAX_OBJECTS + 1 do
			objects[i] = block()
		end
		t.eq(select(2, LevelData.sanitize(raw({ objects = objects }))), "demasiados objetos")
	end)

	t.test("buildModel -> objectsFromModel conserva el escenario", function()
		local data = LevelData.sanitize(raw({ objects = {
			block({ n = "Bloque", g = 4, a = { Anim = "rise", At = 2.5, Solid = true, Offset = { 1, 2, 3 }, Fog = { 9, 8, 7 } } }),
			{ t = "model", n = "Arbol", g = 2, a = { Anim = "bob" }, parts = { block({ shape = "Ball" }), block({ shape = "Wedge", p = { 5, 5, 5 } }) } },
		} }))
		local model = LevelData.buildModel(data, "Escena")
		t.eq(model.Name, "Escena")
		local back = LevelData.objectsFromModel(model)
		t.eq(#back, 2)

		local a, b = back[1], data.objects[1]
		t.eq(a.t, "part")
		t.eq(a.n, "Bloque")
		t.eq(a.g, 4)
		t.eq(a.shape, b.shape)
		t.eq(a.m, "Neon")
		t.near(a.tr, 0.5)
		for i = 1, 3 do
			t.near(a.p[i], b.p[i], 1e-3, "posicion")
			t.near(a.s[i], b.s[i], 1e-3, "tamano")
			t.eq(a.c[i], b.c[i], "color")
		end
		t.near(a.r[2], 90, 1e-2, "rotacion")
		t.eq(a.a.Anim, "rise")
		t.eq(a.a.At, 2.5)
		t.eq(a.a.Solid, true)
		t.eq(a.a.Offset[2], 2)
		t.eq(a.a.Fog[1], 9)

		local m = back[2]
		t.eq(m.t, "model")
		t.eq(m.n, "Arbol")
		t.eq(m.g, 2)
		t.eq(m.a.Anim, "bob")
		t.eq(#m.parts, 2)
		t.eq(m.parts[2].shape, "Wedge")
		model:Destroy()
	end)

	t.test("el escenario guardado en assets/ (Level01.json) pasa la frontera", function()
		-- Copia minima del formato de assets/scenes: un model con partes.
		local data = LevelData.sanitize({
			version = 1, meta = { name = "Level01" }, turns = {},
			objects = { { t = "model", n = "huevo", a = { At = 0, Duration = 0.6, Anim = "grow", Easing = "inout" },
				parts = { { tr = 0, p = { 8.7, 0.5, 22.3 }, s = { 4, 1, 4.2 }, r = { 0, 90, 0 }, t = "part", m = "Plastic", c = { 212, 144, 189 }, shape = "Block" } } } },
		})
		t.ok(data)
		t.eq(data.objects[1].a.Anim, "grow")
		t.eq(data.objects[1].parts[1].m, "Plastic")
	end)

	t.test("verificar: solo vale para el guardado que se completo", function()
		local data = LevelData.sanitize(raw({ meta = { name = "V", updated = 100, verifiedAt = 100 } }))
		t.eq(data.meta.verifiedAt, 100)
		t.ok(LevelData.isVerified(data))
		-- Un guardado nuevo (otro updated) lo deja sin verificar.
		data.meta.updated = 101
		t.no(LevelData.isVerified(data))
		-- Sin la marca, o con basura, no esta verificado.
		t.no(LevelData.isVerified(LevelData.sanitize(raw({ meta = { name = "V", updated = 100 } }))))
		t.eq(LevelData.sanitize(raw({ meta = { name = "V", verifiedAt = "100" } })).meta.verifiedAt, nil)
		t.no(LevelData.isVerified(nil))
		t.no(LevelData.isVerified({}))
	end)

	t.test("marcas de golpe: en orden, sin repetir, dentro de la cancion", function()
		local data = LevelData.sanitize(raw({ meta = { name = "B", beats = { 3, 1.0004, 1, -2, "x", 5000, 0 / 0, 2 } } }))
		t.eq(table.concat(data.meta.beats, ","), "1,2,3")
		t.eq(LevelData.sanitize(raw({ meta = { name = "B", beats = {} } })).meta.beats, nil)
		t.eq(LevelData.sanitize(raw({ meta = { name = "B" } })).meta.beats, nil)
	end)

	-- (06/11/2026) Los % pintados en el decorado y el sello de corona.
	t.test("el texto pintado lleva su color y su cara, y el sello de corona su dibujo", function()
		local data = LevelData.sanitize(raw({ objects = {
			block({ a = { Label = "40%", LabelColor = { 90, 80, 120 }, LabelFace = "Front" } }),
			block({ a = { Emblem = { 10, 2, 30 } } }),
		} }))
		t.eq(#data.objects, 2, "pasan la frontera")
		t.eq(data.objects[1].a.LabelFace, "Front")
		t.eq(data.objects[2].a.Emblem[3], 30)
		local model = LevelData.buildModel(data, "Escena")
		local label, emblem = nil, nil
		for _, d in ipairs(model:GetDescendants()) do
			if d.Name == "DL_Label" then
				label = d
			elseif d.Name == "DL_Emblem" then
				emblem = d
			end
		end
		t.ok(label ~= nil, "el texto pintado")
		t.eq(label.Face, Enum.NormalId.Front, "en la cara que se pidió")
		local text = label:FindFirstChildOfClass("TextLabel")
		t.eq(text.Text, "40%")
		t.ok(math.abs(text.TextColor3.R * 255 - 90) < 1, "del color que se pidió")
		t.ok(emblem ~= nil, "el sello de corona")
		t.ok(emblem:FindFirstChild("Crown") ~= nil, "con su dibujo")
	end)
end
