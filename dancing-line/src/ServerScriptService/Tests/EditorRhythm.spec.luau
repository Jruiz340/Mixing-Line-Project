-- La pestana Ritmo del editor (Editor/Rhythm): las funciones puras sobre
-- la lista de giros.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Rhythm = require(Editor:WaitForChild("Rhythm"))

return function(t)
	t.test("quantize: al beat, al medio beat, con desfase; 0 no toca", function()
		-- 120 bpm: un beat es 0.5 s.
		t.near(Rhythm.quantize(1.12, 120, 0, 1), 1.0)
		t.near(Rhythm.quantize(1.12, 120, 0, 2), 1.0)
		t.near(Rhythm.quantize(1.2, 120, 0, 4), 1.25)
		t.near(Rhythm.quantize(1.12, 120, 0.1, 1), 1.1)
		t.near(Rhythm.quantize(1.12, 120, 0, 0), 1.12)
		t.near(Rhythm.quantize(1.12, nil, 0, 2), 1.12, 1e-6, "sin bpm no hay rejilla")
	end)

	--[[
		Giros libres: el sentido de cada giro. Sin lista, alterna como
		siempre; la lista solo existe si dice algo distinto.
	]]
	t.test("spinList: rellena con la alternancia de siempre", function()
		local lista = Rhythm.spinList(nil, 4)
		t.eq(table.concat(lista, ","), "1,-1,1,-1")
		local mezcla = Rhythm.spinList({ [2] = 1 }, 3)
		t.eq(table.concat(mezcla, ","), "1,1,1")
	end)

	t.test("spinsOrNil: la alternancia pura no se guarda", function()
		t.no(Rhythm.spinsOrNil({ 1, -1, 1 }), "es lo de siempre: nil")
		t.ok(Rhythm.spinsOrNil({ 1, 1, 1 }), "dice algo distinto: se guarda")
	end)

	t.test("flipSpin: cambia de lado un giro y deja los demas", function()
		local lista = Rhythm.flipSpin(nil, 2, 3)
		t.eq(table.concat(lista, ","), "1,1,1")
		-- Volver a cambiarlo deja la alternancia, o sea nil.
		t.no(Rhythm.flipSpin(lista, 2, 3))
	end)

	t.test("spinsInsert / spinsRemove: los sentidos se corren con los giros", function()
		-- Sin lista propia no hay nada que correr.
		t.no(Rhythm.spinsInsert(nil, 2, 4))
		local lista = { 1, 1, 1 }
		local conNuevo = Rhythm.spinsInsert(lista, 2, 4)
		t.eq(#conNuevo, 4)
		t.eq(conNuevo[1], 1)
		t.eq(conNuevo[3], 1, "lo que estaba en 2 se corrio a 3")
		local sinEl = Rhythm.spinsRemove(conNuevo, 2, 3)
		t.eq(table.concat(sinEl, ","), "1,1,1")
	end)

	t.test("insert: en orden, sin dobles toques ni segundos invalidos", function()
		local turns = { 1, 3 }
		t.eq(Rhythm.insert(turns, 2), 2)
		t.eq(Rhythm.insert(turns, 0.5), 1)
		t.eq(Rhythm.insert(turns, 5), 5)
		t.eq(table.concat(turns, ","), "0.5,1,2,3,5")
		t.no(Rhythm.insert(turns, 2.02), "a 0.02 s de otro: doble toque")
		t.no(Rhythm.insert(turns, 0))
		t.no(Rhythm.insert(turns, -1))
		t.no(Rhythm.insert(turns, 0 / 0))
		t.eq(#turns, 5)
	end)

	t.test("nearest: el mas cercano, dentro del radio", function()
		local turns = { 1, 2, 3 }
		t.eq(Rhythm.nearest(turns, 2.1, 0.3), 2)
		t.eq(Rhythm.nearest(turns, 2.9, 0.3), 3)
		t.no(Rhythm.nearest(turns, 2.5, 0.3))
		t.no(Rhythm.nearest({}, 1, 1))
	end)

	t.test("move: entre sus vecinos y nunca antes de 0", function()
		local turns = { 1, 2, 3 }
		t.ok(Rhythm.move(turns, 2, 2.5))
		t.eq(turns[2], 2.5)
		t.no(Rhythm.move(turns, 2, 3.5), "no salta al siguiente")
		t.no(Rhythm.move(turns, 1, 0), "no a 0")
		t.eq(table.concat(turns, ","), "1,2.5,3")
	end)

	t.test("quantizeAll: los que caen juntos se funden", function()
		local list, merged = Rhythm.quantizeAll({ 0.98, 1.02, 1.49, 2.2 }, 120, 0, 2)
		t.eq(merged, 1)
		t.eq(#list, 3)
		t.near(list[1], 1)
		t.near(list[2], 1.5)
		t.near(list[3], 2.25, 1e-6, "medio beat a 120 bpm es 0.25 s")
	end)

	t.test("tap tempo: la mediana de los intervalos; una pausa larga empieza de nuevo", function()
		local taps = {}
		t.no(Rhythm.tap(taps, 0))
		t.no(Rhythm.tap(taps, 0.5))
		t.no(Rhythm.tap(taps, 1.0))
		t.near(Rhythm.tap(taps, 1.5), 120)
		-- Un toque torpe no tuerce la medida.
		t.near(Rhythm.tap(taps, 1.9), 120)
		t.near(Rhythm.tap(taps, 2.5), 120)
		t.no(Rhythm.tap(taps, 10), "despues de 2 s sin tocar, medicion nueva")
		t.eq(#taps, 1)
	end)

	t.test("beats: desde el desfase, hasta el final, con tope", function()
		local beats = Rhythm.beats(2, 120, 0.25)
		t.eq(#beats, 4)
		t.near(beats[1], 0.25)
		t.near(beats[4], 1.75)
		t.eq(#Rhythm.beats(1000, 120, 0, 10), 10)
		t.eq(#Rhythm.beats(10, nil, 0), 0)
		t.near(Rhythm.beats(1, 120, -0.75)[1], 0.25, 1e-6, "un desfase negativo empieza en el primer beat positivo")
	end)

	t.test("crowded: los que llegan demasiado pronto tras el anterior", function()
		local list = Rhythm.crowded({ 1, 1.1, 2, 2.2, 2.3 }, 0.25)
		t.eq(table.concat(list, ","), "2,4,5")
	end)

	t.test("songId: solo los digitos del audio, pegues lo que pegues", function()
		t.eq(Rhythm.songId("91109027785901"), "rbxassetid://91109027785901")
		t.eq(Rhythm.songId("rbxassetid://123"), "rbxassetid://123")
		t.eq(Rhythm.songId("https://create.roblox.com/store/asset/456/mi-cancion"), "rbxassetid://456")
		t.eq(Rhythm.songId(""), "")
		t.eq(Rhythm.songId("sin numero"), "")
		t.eq(Rhythm.songId(nil), "")
	end)

	t.test("detectOnsets: encuentra los golpes de un volumen que late", function()
		-- 60 muestras por segundo durante 4 s; un golpe fuerte cada 0.5 s.
		local samples = {}
		for i = 0, 240 do
			local t = i / 60
			local phase = t % 0.5
			local v = phase < 1 / 60 and 200 or 40
			table.insert(samples, { t, v })
		end
		local found = Rhythm.detectOnsets(samples)
		t.ok(#found >= 6 and #found <= 8, tostring(#found))
		for i = 2, #found do
			t.near(found[i] - found[i - 1], 0.5, 0.05)
		end
		-- Silencio o volumen plano: nada.
		local flat = {}
		for i = 0, 120 do
			table.insert(flat, { i / 60, 50 })
		end
		t.eq(#Rhythm.detectOnsets(flat), 0)
	end)
end
