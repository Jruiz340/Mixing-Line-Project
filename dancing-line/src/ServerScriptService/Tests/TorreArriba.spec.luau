-- TorreArriba: la torre que sigue subiendo. Cada salto se puede hacer, nada
-- se pisa, cada tramo sube y las notas premian subir.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local T = require(Modules:WaitForChild("TorreArriba"))

return function(t)
	local datos = T.pasos()
	local function pos(p)
		return T.local_(p.ang, p.y, p.r)
	end

	t.test("torre arriba: nueve tramos, diez puestos y muy alta", function()
		t.eq(#T.TRAMOS, 9)
		t.eq(#datos.puestos, 10)
		t.ok(datos.cumbre > 400, "cumbre a " .. datos.cumbre)
		for i = 2, #datos.puestos do
			t.ok(datos.puestos[i].y > datos.puestos[i - 1].y, "sube: puesto " .. i)
		end
	end)

	t.test("torre arriba: cada salto se puede hacer", function()
		local pasos = datos.pasos
		local antes = { tipo = "puesto", ang = 0, y = T.BASE_Y, r = 0, tam = 18 } -- el disco
		for i, p in ipairs(pasos) do
			local a, b = pos(antes), pos(p)
			local plano = ((b - a) * Vector3.new(1, 0, 1)).Magnitude
			local mitadA = antes.r == 0 and 9 or T.mitad(antes)
			local hueco = plano - mitadA - T.mitad(p)
			local sube = b.Y - a.Y
			t.ok(hueco < 9.5, string.format("paso %d (%s): hueco de %.1f", i, p.tipo, hueco))
			if p.tipo ~= "rejilla" then
				local tope = antes.tipo == "trampolin" and 13.5 or 5
				t.ok(sube <= tope, string.format("paso %d (%s): sube %.1f", i, p.tipo, sube))
			end
			t.ok(p.r - T.mitad(p) > 4.6 or p.tipo == "cuerda" or p.tipo == "cinta", "fuera de la columna: " .. i)
			antes = p
		end
	end)

	t.test("torre arriba: nada se pisa (hay sitio para la cabeza)", function()
		local pasos = datos.pasos
		for i, a in ipairs(pasos) do
			for j = i + 1, #pasos do
				local b = pasos[j]
				local pa, pb = pos(a), pos(b)
				local plano = ((pb - pa) * Vector3.new(1, 0, 1)).Magnitude
				if plano < T.mitad(a) + T.mitad(b) + 1 then
					t.ok(math.abs(pb.Y - pa.Y) > 7.5, string.format("pasos %d y %d", i, j))
				end
			end
		end
	end)

	t.test("torre arriba: más alto, más notas; la primera vez, mucho más", function()
		t.ok(T.premio(9, true, true) > T.premio(3, true, true))
		t.ok(T.premio(5, false, true) > 0)
		t.eq(T.premio(5, false, false), 0)
		t.ok(T.premio(10, true, true) >= T.CUMBRE_PRIMERA)
		local r, n1 = T.llegar(nil, 1, 100, 5)
		t.ok(n1 > 0)
		local r2, n2 = T.llegar(r, 1, 100, 6)
		t.eq(n2, 0, "el mismo día, nada")
		local _, n3, info = T.llegar(r2, 1, 101, 7)
		t.ok(n3 > 0 and not info.vida and info.hoy, "otro día, algo")
		local r4 = T.llegar(nil, 10, 1, 9)
		t.eq(r4.count, 1, "la cumbre cuenta para el título")
	end)

	t.test("torre arriba: no se puede saltar puestos ni subir de golpe", function()
		local ok, s = T.valePuesto(nil, 1, 100)
		t.ok(ok)
		t.no((T.valePuesto(s, 3, 110)), "saltarse el 2")
		t.no((T.valePuesto(s, 2, 101)), "demasiado deprisa")
		local ok2, s2 = T.valePuesto(s, 2, 110)
		t.ok(ok2)
		t.no((T.valePuesto(s2, 2, 130)), "repetir no da")
		t.no((T.valePuesto(nil, 4, 100)), "sin subida")
	end)
end
