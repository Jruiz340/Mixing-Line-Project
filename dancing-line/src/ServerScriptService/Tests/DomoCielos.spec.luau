-- DomoCielos: la Config de los cielos, el orden de la palanca, el reloj por el camino corto y la ola del domo.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("DomoCielos")
local Config = require(Carpeta:WaitForChild("Config"))
local Logica = require(Carpeta:WaitForChild("Logica"))
local Palanca = require(Carpeta:WaitForChild("Palanca"))

return function(t)
	t.test("config: sin errores, ids únicos y el inicial existe", function()
		local r = Logica.revisar(Config)
		t.eq(#r.errores, 0, table.concat(r.errores, "; "))
		t.ok(#Config.cielos >= 6, "al menos 6 cielos")
		t.ok(Logica.indice(Config.cielos, Config.cieloInicial) ~= nil)
	end)

	t.test("config: vidrios dentro de rango y texturas conocidas", function()
		for _, c in Config.cielos do
			t.ok(c.vidrio.Transparency >= 0.7 and c.vidrio.Transparency <= 0.95, c.id .. ": el vidrio debe dejar ver el cielo")
			t.ok(c.vidrio.Reflectance >= 0 and c.vidrio.Reflectance <= 0.3, c.id .. ": reflejo")
			t.ok(c.vidrio.textura == "" or Config.texturas[c.vidrio.textura] ~= nil, c.id .. ": textura")
			t.ok(c.atmosfera.Density > 0 and c.atmosfera.Density < Config.transicion.nieblaPico, c.id .. ": la niebla de la transición debe ser más densa")
		end
	end)

	t.test("reloj visible: el skybox no se apaga de noche", function()
		t.eq(Logica.relojVisible(13.5), 13.5)
		t.eq(Logica.relojVisible(0), Logica.HORA_MAX)
		t.eq(Logica.relojVisible(22), Logica.HORA_MAX)
		t.eq(Logica.relojVisible(6.4), Logica.HORA_MIN)
		t.eq(Logica.relojVisible(17.75), Logica.HORA_MAX)
		t.eq(Logica.relojVisible(3), Logica.HORA_MIN)
	end)

	t.test("palanca: da la vuelta", function()
		t.eq(Logica.siguiente(1, 8), 2)
		t.eq(Logica.siguiente(8, 8), 1)
	end)

	t.test("reloj: por el camino corto y dentro de 0..24", function()
		t.near(Logica.reloj(17.75, 0, 1), 0)
		t.near(Logica.reloj(17.75, 0, 0.5), 20.875)
		t.near(Logica.reloj(0, 22, 0.5), 23)
		t.near(Logica.reloj(13.5, 6.4, 0.5), 9.95)
		for u = 0, 1, 0.1 do
			local h = Logica.reloj(22, 15, u)
			t.ok(h >= 0 and h < 24)
		end
	end)

	t.test("ola: empieza en el origen y termina en el lado opuesto", function()
		local c = Vector3.new(0, 0, 0)
		local r = Logica.retrasosOla({ Vector3.new(10, 0, 0), Vector3.new(0, 10, 0), Vector3.new(-10, 0, 0) }, c, Vector3.new(1, 0, 0), 3)
		t.near(r[1], 0)
		t.near(r[2], 1.5)
		t.near(r[3], 3)
	end)

	t.test("skybox: solo cuenta si están las 6 caras", function()
		t.no(Logica.skyboxCompleto({ Bk = "", Dn = "", Ft = "", Lf = "", Rt = "", Up = "" }))
		local s = {}
		for _, k in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do
			s[k] = "rbxassetid://1"
		end
		t.ok(Logica.skyboxCompleto(s))
		t.ok(Logica.idValido("rbxassetid://123"))
		t.no(Logica.idValido("123"))
	end)

	t.test("dial: un pip por cielo y la aguja reparte la vuelta", function()
		local pips = 0
		for _, d in Palanca.PARTES do
			if string.match(d[1], "^pip_%d+$") then
				pips += 1
			end
		end
		t.eq(pips, #Config.cielos, "el dial tiene un pip por cielo")
		t.near(Logica.anguloAguja(1, 8), 0)
		t.near(Logica.anguloAguja(3, 8), 90)
	end)
end
