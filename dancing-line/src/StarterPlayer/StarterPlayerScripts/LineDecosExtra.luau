--[[
	LineDecosExtra (14/11/2026) — LOS 102 ADORNOS NUEVOS.

	Hechos por el otro Claude del dueño con el encargo de
	TAREA_PARA_OTRO_CLAUDE.md (el dueño: "deja todos los adornos que hizo"),
	revisados aquí: cargan sin errores, 8-57 piezas cada uno, ningún id choca
	con los adornos que ya había. LineLook llama a esta función con su tabla
	DECOS y sus piezas (vox, piece, pixels) para añadirlos. Sus fichas de la
	tienda están en ReplicatedStorage/DancingLine/SkinsAdornos.luau.
]]
return function(DECOS, vox, piece, pixels, rgb, INK, BRASS, CREAM)
-- AdornosTodos.luau — Mixing Line (14/11/2026)
-- TODOS los adornos nuevos en un solo archivo: 102 adornos + una sola tabla
-- de fichas de tienda al final. Sustituye a AdornosNuevos.luau y
-- AdornosExtra.luau (aquí están los mismos, sin cambios, más 70 nuevos).
--
--   Parte 1 · los 12 de la tarea (boina … fader)
--   Parte 2 · 20 extra
--   Parte 3 · 70 más: sombreros (17), cara y cuello (10), compañeros (8),
--             naturaleza (9), música (10), universo (9) y la línea que se
--             transforma (7)
--
-- Reglas que cumplen todos: solo vox, piece, pixels, rgb, INK, BRASS, CREAM
-- (CFrame/Vector3/Enum como en la firma de piece); entre 8 y 60 piezas;
-- colores apagados, sin texto ni emojis.
--   Puestos -> la punta es un cubo de 2.8: arriba y = 1.4, delante z = -1.4.
--   Flotan  -> armados alrededor de (0, 0, 0), caben en un cubo de 2.2.
--
-- NOTAS PARA EL CLAUDE DEL PROYECTO (probado con un simulador de vox/piece/
-- pixels en Lua: el archivo carga sin errores ni globales extra, ids únicos,
-- 8-57 piezas cada uno, 1954 piezas en total, medidas dentro de límites,
-- nada se mete dentro del cubo y nada toca la cara de atrás ni el rastro):
--   1. Revisa que ningún id choque con los que ya hay en DECOS.
--   2. Flotan (6): farolillo, satelite, metronomo, diapason, clavesol,
--      luciernagas. Los otros 96 van puestos.
--   3. Casi todos los puestos se apoyan en y = 1.4. Estos 43 además van en
--      la cara de delante o bajan por los lados, siempre por fuera del cubo
--      (como las gafas): antifaz, bocina, jardin, medusa, pentagrama,
--      pajarita, lampara, fragmento, aviador, cascovikingo, tiarahielo,
--      coronasol, panoleta, monoculo, bigote, barba, corbata, collarperlas,
--      medalla, estetoscopio, bufanda, orejascocker, lineapulso, carambanos,
--      lava, hojasotono, enredadera, micro, campanillas, cables, vumetro,
--      radio, guitarra, engranajes, relojbolsillo, libro, regalo, pastel,
--      dado, cofre, casita, robot, confeti. Nada baja de y = -1.4 (el suelo).
--   4. blink = true (11): casco, farolillo, satelite, vela, medusa,
--      fragmento, luciernagas, lineapulso, lava, pastel, robot. Su pieza
--      "Blink" es su única pieza Neon, y es pequeña. Luz Neon fija (sin
--      parpadeo), también una sola y pequeña: lampara y cometa.
--   5. Glass con Transparency = 0.1 en: turbante, hojagrande, farolillo,
--      antifaz, nube, jardin, medusa, aviador, tiarahielo, monoculo,
--      caracol, ranita, abeja, brote, nenufar, carambanos, vumetro, radio,
--      aurora.
--   6. Enum.PartType.Ball en collarperlas (perlas) y pastel (cereza).
--   7. Se usan bucles y tablas de números para repetir piezas, y CFrame
--      compuestos (cf * CFrame.new(...)) en piece. Ninguna función propia.
--   8. Cada DECOS es independiente: si prefieres meterlos por partes, puedes
--      copiar los bloques que quieras con su ficha.
--   9. Guiños del creador (con cariño): Morita en panoleta, monorosado y
--      orejascocker; su abuelo en cascoobra; Enfermería en cofia (sin cruz),
--      estetoscopio y lineapulso; Colombia en vueltiao.

--==============================================================================
-- PARTE 1 · LOS 12 DE LA TAREA (boina … fader)
--==============================================================================

--------------------------------------------------------------------------------
-- PUESTOS (7)
--------------------------------------------------------------------------------

-- Boina de pintor (Primavera): paño granate apagado que cae hacia un lado,
-- rabito arriba, tres manchas de pintura y un pincel metido en la cinta.
-- Cada capa son dos losas cruzadas: así las esquinas quedan redondeadas.
-- 18 piezas.
DECOS.boina = { float = false, build = function(m)
	local felt, felt2, band = rgb(124, 58, 72), rgb(100, 46, 60), rgb(70, 34, 44)
	local fab = Enum.Material.Fabric
	-- cinta (apoya en la cabeza)
	vox(m, 0, 1.47, 0, 2.56, 0.14, 2.56, band, fab)
	-- cuerpo: capas que se abren y se van hacia la derecha
	vox(m, 0.06, 1.63, 0, 2.86, 0.2, 2.5, felt2, fab)
	vox(m, 0.06, 1.63, 0, 2.5, 0.2, 2.86, felt2, fab)
	vox(m, 0.16, 1.82, 0.04, 3.08, 0.22, 2.64, felt, fab)
	vox(m, 0.16, 1.82, 0.04, 2.72, 0.22, 3.0, felt, fab)
	vox(m, 0.24, 2.0, 0.04, 2.84, 0.16, 2.36, felt, fab)
	vox(m, 0.24, 2.0, 0.04, 2.44, 0.16, 2.76, felt, fab)
	vox(m, 0.3, 2.12, 0.04, 2.2, 0.1, 1.7, felt2, fab)
	vox(m, 0.3, 2.12, 0.04, 1.8, 0.1, 2.1, felt2, fab)
	-- la caída del paño por el lado derecho
	vox(m, 1.6, 1.68, 0.04, 0.22, 0.28, 2.2, felt2, fab)
	-- rabito
	vox(m, 0.3, 2.24, 0.04, 0.16, 0.16, 0.16, band, fab)
	-- manchas de pintura: verde salvia, ocre y rosa cerezo
	vox(m, -0.45, 2.185, -0.55, 0.34, 0.03, 0.28, rgb(126, 156, 104))
	vox(m, 0.75, 2.095, -1.2, 0.28, 0.03, 0.22, rgb(204, 160, 78))
	vox(m, -0.98, 2.095, 0.3, 0.2, 0.03, 0.3, rgb(222, 160, 170))
	-- pincel metido en la cinta, inclinado hacia fuera y hacia atrás
	local brush = CFrame.new(-1.32, 2.13, 0.55) * CFrame.Angles(0.3, 0, 0.3)
	piece(m, Vector3.new(0.12, 1.0, 0.12), brush * CFrame.new(0, -0.25, 0), rgb(150, 106, 64), Enum.Material.Wood)
	piece(m, Vector3.new(0.15, 0.2, 0.15), brush * CFrame.new(0, 0.35, 0), BRASS, Enum.Material.Metal)
	piece(m, Vector3.new(0.17, 0.18, 0.17), brush * CFrame.new(0, 0.54, 0), rgb(72, 54, 42))
	piece(m, Vector3.new(0.12, 0.14, 0.12), brush * CFrame.new(0, 0.69, 0), rgb(126, 156, 104))
end }

-- Turbante del desierto (Desierto): vueltas de tela arena, franja terracota,
-- pliegues en V que bajan hacia una gema de ámbar con engaste de latón,
-- una pluma y la punta de la tela anudada por detrás (sin bajar de 1.4,
-- para no tocar el rastro). Vueltas redondeadas con losas cruzadas.
-- 21 piezas.
DECOS.turbante = { float = false, build = function(m)
	local cloth, cloth2, terra = rgb(214, 198, 164), rgb(188, 170, 134), rgb(166, 98, 70)
	local fab, metal = Enum.Material.Fabric, Enum.Material.Metal
	-- vueltas de tela, cada una un poco más estrecha
	vox(m, 0, 1.6, 0, 3.0, 0.4, 2.6, cloth2, fab)
	vox(m, 0, 1.6, 0, 2.6, 0.4, 3.0, cloth2, fab)
	vox(m, 0, 1.97, 0, 2.84, 0.36, 2.4, cloth, fab)
	vox(m, 0, 1.97, 0, 2.4, 0.36, 2.84, cloth, fab)
	vox(m, 0, 2.3, 0, 2.5, 0.32, 2.06, cloth2, fab)
	vox(m, 0, 2.3, 0, 2.06, 0.32, 2.5, cloth2, fab)
	vox(m, 0, 2.56, 0, 2.0, 0.22, 1.56, cloth, fab)
	vox(m, 0, 2.56, 0, 1.56, 0.22, 2.0, cloth, fab)
	vox(m, 0, 2.7, 0, 1.3, 0.1, 0.9, cloth2, fab)
	vox(m, 0, 2.7, 0, 0.9, 0.1, 1.3, cloth2, fab)
	-- franja terracota en la vuelta de abajo
	vox(m, 0, 1.72, 0, 3.04, 0.08, 2.64, terra, fab)
	vox(m, 0, 1.72, 0, 2.64, 0.08, 3.04, terra, fab)
	-- pliegues en V sobre la frente
	piece(m, Vector3.new(1.1, 0.16, 0.06), CFrame.new(-0.64, 1.99, -1.45) * CFrame.Angles(0, 0, -0.21), cloth2, fab)
	piece(m, Vector3.new(1.1, 0.16, 0.06), CFrame.new(0.64, 1.99, -1.45) * CFrame.Angles(0, 0, 0.21), cloth2, fab)
	-- engaste de latón, gema de ámbar y su brillo
	vox(m, 0, 1.98, -1.47, 0.56, 0.62, 0.08, BRASS, metal)
	local gem = vox(m, 0, 1.98, -1.535, 0.36, 0.44, 0.1, rgb(214, 136, 46), Enum.Material.Glass)
	gem.Transparency = 0.1
	vox(m, -0.08, 2.1, -1.595, 0.1, 0.1, 0.02, rgb(255, 228, 170))
	-- pluma que sale de la gema, un poco echada hacia atrás
	local plume = CFrame.new(0.04, 2.6, -1.42) * CFrame.Angles(0.38, 0, -0.1)
	piece(m, Vector3.new(0.16, 0.7, 0.06), plume, CREAM, fab)
	piece(m, Vector3.new(0.12, 0.2, 0.05), plume * CFrame.new(0, 0.42, 0), terra, fab)
	-- la punta de la tela, anudada por detrás
	vox(m, 0.45, 1.66, 1.53, 0.5, 0.5, 0.1, cloth2, fab)
	vox(m, 0.45, 1.47, 1.535, 0.52, 0.08, 0.11, terra, fab)
end }

-- Gorro de lana (Invierno): vuelta clara con canalé en las cuatro caras,
-- cuerpo azul pizarra con dos rayas, pompón de cubitos y un alfiler con
-- forma de copo. 38 piezas.
DECOS.gorrolana = { float = false, build = function(m)
	local wool, wool2 = rgb(82, 102, 130), rgb(66, 84, 110)
	local cuff, rib, pom = rgb(222, 212, 190), rgb(198, 188, 166), rgb(232, 224, 206)
	local fab = Enum.Material.Fabric
	-- vuelta (apoya en la cabeza)
	vox(m, 0, 1.62, 0, 2.96, 0.44, 2.96, cuff, fab)
	-- canalé de la vuelta
	for i = -2, 2 do
		local a = i * 0.5
		vox(m, a, 1.62, -1.49, 0.16, 0.4, 0.04, rib, fab)
		vox(m, a, 1.62, 1.49, 0.16, 0.4, 0.04, rib, fab)
		vox(m, -1.49, 1.62, a, 0.04, 0.4, 0.16, rib, fab)
		vox(m, 1.49, 1.62, a, 0.04, 0.4, 0.16, rib, fab)
	end
	-- cuerpo del gorro
	vox(m, 0, 2.1, 0, 2.72, 0.52, 2.32, wool, fab)
	vox(m, 0, 2.1, 0, 2.32, 0.52, 2.72, wool, fab)
	vox(m, 0, 2.5, 0, 2.4, 0.3, 2.0, wool, fab)
	vox(m, 0, 2.5, 0, 2.0, 0.3, 2.4, wool, fab)
	vox(m, 0, 2.76, 0, 1.9, 0.24, 1.9, wool2, fab)
	vox(m, 0, 2.93, 0, 1.2, 0.12, 1.2, wool2, fab)
	-- dos rayas claras
	vox(m, 0, 2.06, 0, 2.76, 0.1, 2.36, cuff, fab)
	vox(m, 0, 2.06, 0, 2.36, 0.1, 2.76, cuff, fab)
	vox(m, 0, 2.48, 0, 2.44, 0.08, 2.04, cuff, fab)
	vox(m, 0, 2.48, 0, 2.04, 0.08, 2.44, cuff, fab)
	-- pompón
	vox(m, 0, 3.24, 0, 0.56, 0.56, 0.56, pom, fab)
	vox(m, 0, 3.24, 0, 0.74, 0.4, 0.4, pom, fab)
	vox(m, 0, 3.24, 0, 0.4, 0.74, 0.4, pom, fab)
	vox(m, 0, 3.24, 0, 0.4, 0.4, 0.74, pom, fab)
	-- alfiler de copo de nieve en la vuelta
	local silver, metal = rgb(200, 206, 216), Enum.Material.Metal
	vox(m, 0.75, 1.62, -1.53, 0.05, 0.34, 0.03, silver, metal)
	piece(m, Vector3.new(0.05, 0.34, 0.03), CFrame.new(0.75, 1.62, -1.53) * CFrame.Angles(0, 0, 1.047), silver, metal)
	piece(m, Vector3.new(0.05, 0.34, 0.03), CFrame.new(0.75, 1.62, -1.53) * CFrame.Angles(0, 0, -1.047), silver, metal)
end }

-- Casco de la fragua (Volcán): cúpula de hierro escalonada con cresta,
-- correa de cuero, remaches de latón, visera corta y, en la frente, una
-- brasa en su marco que respira despacio (Blink). 21 piezas.
DECOS.casco = { float = false, blink = true, build = function(m)
	local iron, iron2, leather = rgb(74, 72, 78), rgb(56, 54, 60), rgb(104, 70, 48)
	local metal = Enum.Material.Metal
	-- reborde y correa
	vox(m, 0, 1.48, 0, 3.0, 0.16, 3.0, iron2, metal)
	vox(m, 0, 1.67, 0, 2.84, 0.22, 2.5, leather, Enum.Material.Fabric)
	vox(m, 0, 1.67, 0, 2.5, 0.22, 2.84, leather, Enum.Material.Fabric)
	-- cúpula
	vox(m, 0, 1.98, 0, 2.7, 0.4, 2.3, iron, metal)
	vox(m, 0, 1.98, 0, 2.3, 0.4, 2.7, iron, metal)
	vox(m, 0, 2.3, 0, 2.36, 0.26, 1.96, iron, metal)
	vox(m, 0, 2.3, 0, 1.96, 0.26, 2.36, iron, metal)
	vox(m, 0, 2.5, 0, 1.86, 0.16, 1.46, iron, metal)
	vox(m, 0, 2.5, 0, 1.46, 0.16, 1.86, iron, metal)
	vox(m, 0, 2.62, 0, 1.1, 0.1, 1.1, iron2, metal)
	-- cresta de delante a atrás
	vox(m, 0, 2.5, 0, 0.24, 0.36, 2.2, iron2, metal)
	-- visera corta
	vox(m, 0, 1.5, -1.66, 2.3, 0.08, 0.42, iron2, metal)
	-- remaches
	vox(m, -0.9, 1.86, -1.37, 0.12, 0.12, 0.12, BRASS, metal)
	vox(m, 0.9, 1.86, -1.37, 0.12, 0.12, 0.12, BRASS, metal)
	vox(m, -1.37, 1.86, 0, 0.12, 0.12, 0.12, BRASS, metal)
	vox(m, 1.37, 1.86, 0, 0.12, 0.12, 0.12, BRASS, metal)
	vox(m, -0.9, 1.86, 1.37, 0.12, 0.12, 0.12, BRASS, metal)
	vox(m, 0.9, 1.86, 1.37, 0.12, 0.12, 0.12, BRASS, metal)
	-- la brasa: marco de latón, hueco de carbón y la luz (única pieza Neon)
	vox(m, 0, 1.98, -1.38, 0.6, 0.36, 0.06, BRASS, metal)
	vox(m, 0, 1.98, -1.42, 0.42, 0.22, 0.04, rgb(36, 30, 30))
	local ember = vox(m, 0, 1.98, -1.445, 0.26, 0.12, 0.03, rgb(226, 104, 44), Enum.Material.Neon)
	ember.Name = "Blink"
end }

-- Hoja de selva (Selva): un tallo que sale de la cabeza y una hoja grande
-- como paraguas. Filas de delante (punta caída) a atrás, con los bordes un
-- poco más bajos, nervio central y una gota de lluvia. 31 piezas.
DECOS.hojagrande = { float = false, build = function(m)
	local g1, g2, edge = rgb(66, 114, 74), rgb(76, 126, 82), rgb(52, 94, 62)
	local rib, stem = rgb(150, 176, 104), rgb(96, 120, 70)
	-- tallo
	vox(m, 0, 1.47, 0.45, 0.34, 0.14, 0.34, edge)
	vox(m, 0, 2.235, 0.45, 0.18, 1.67, 0.18, stem)
	-- la hoja, fila a fila: { z, ancho, altura }
	local rows = {
		{ -1.52, 0.5, 2.88 },
		{ -1.14, 1.5, 3.0 },
		{ -0.76, 2.3, 3.08 },
		{ -0.38, 2.8, 3.12 },
		{ 0, 3.1, 3.14 },
		{ 0.38, 3.0, 3.13 },
		{ 0.76, 2.6, 3.1 },
		{ 1.14, 1.8, 3.05 },
		{ 1.48, 0.8, 3.0 },
	}
	for i = 1, #rows do
		local z, w, y = rows[i][1], rows[i][2], rows[i][3]
		local d = 0.38
		if i == #rows then
			d = 0.3
		end
		local c = g2
		if i % 2 == 0 then
			c = g1
		end
		if w >= 2.2 then
			vox(m, 0, y, z, w - 0.7, 0.12, d, c)
			vox(m, -(w / 2 - 0.175), y - 0.1, z, 0.35, 0.12, d, edge)
			vox(m, w / 2 - 0.175, y - 0.1, z, 0.35, 0.12, d, edge)
		else
			vox(m, 0, y, z, w, 0.12, d, c)
		end
		-- nervio central
		vox(m, 0, y + 0.075, z, 0.1, 0.03, d, rib)
	end
	-- una gota de lluvia sobre la hoja
	local drop = vox(m, 0.45, 3.21, -0.76, 0.14, 0.14, 0.14, rgb(190, 214, 226), Enum.Material.Glass)
	drop.Transparency = 0.1
end }

-- Batuta (universo): batuta de director cruzada en diagonal sobre la cabeza,
-- con el mango de madera un poco más alto, virola de latón y un lazo de raso
-- con las dos puntas caídas. 11 piezas.
DECOS.batuta = { float = false, build = function(m)
	local wood, wood2 = rgb(96, 62, 44), rgb(72, 46, 34)
	local stick, silk = rgb(238, 232, 216), rgb(150, 28, 44)
	local W, metal = Enum.Material.Wood, Enum.Material.Metal
	-- eje de la batuta (el largo va en X)
	local axis = CFrame.new(0.05, 1.565, 0.05) * CFrame.Angles(0, 0.62, 0) * CFrame.Angles(0, 0, -0.067)
	piece(m, Vector3.new(0.08, 0.38, 0.38), axis * CFrame.new(-1.53, 0, 0), BRASS, metal)
	piece(m, Vector3.new(0.4, 0.46, 0.46), axis * CFrame.new(-1.29, 0, 0), wood, W)
	piece(m, Vector3.new(0.26, 0.34, 0.34), axis * CFrame.new(-0.96, 0, 0), wood2, W)
	piece(m, Vector3.new(0.08, 0.28, 0.28), axis * CFrame.new(-0.79, 0, 0), BRASS, metal)
	piece(m, Vector3.new(0.9, 0.24, 0.24), axis * CFrame.new(-0.3, 0, 0), stick)
	piece(m, Vector3.new(0.8, 0.18, 0.18), axis * CFrame.new(0.55, 0, 0), stick)
	piece(m, Vector3.new(0.5, 0.13, 0.13), axis * CFrame.new(1.2, 0, 0), stick)
	piece(m, Vector3.new(0.08, 0.09, 0.09), axis * CFrame.new(1.49, 0, 0), stick)
	-- lazo de raso junto al mango y sus dos puntas sobre la cabeza
	piece(m, Vector3.new(0.14, 0.3, 0.34), axis * CFrame.new(-0.62, 0, 0), silk, Enum.Material.Fabric)
	piece(m, Vector3.new(0.14, 0.04, 0.55), CFrame.new(-0.62, 1.42, 0.72) * CFrame.Angles(0, 0.35, 0), silk, Enum.Material.Fabric)
	piece(m, Vector3.new(0.14, 0.04, 0.5), CFrame.new(-0.28, 1.42, 0.74) * CFrame.Angles(0, -0.3, 0), silk, Enum.Material.Fabric)
end }

-- Fader de mezclas (la Mesa Mayor): base sobre la cabeza y una placa de pie
-- con marco de aluminio, raíl, escala y el tapón rojo SUBIDO (la música
-- vuelve). Se ve igual por delante y por detrás. 21 piezas.
DECOS.fader = { float = false, build = function(m)
	local alu, panel = rgb(150, 150, 158), rgb(52, 52, 60)
	local cap, cap2 = rgb(150, 28, 44), rgb(112, 20, 34)
	local metal = Enum.Material.Metal
	-- base sobre la cabeza
	vox(m, 0, 1.47, 0, 1.9, 0.14, 1.0, alu, metal)
	vox(m, 0, 1.6, 0, 1.4, 0.12, 0.62, panel, metal)
	-- placa de pie con marco
	vox(m, 0, 2.5, 0, 1.0, 1.7, 0.3, panel)
	vox(m, -0.53, 2.5, 0, 0.08, 1.74, 0.34, alu, metal)
	vox(m, 0.53, 2.5, 0, 0.08, 1.74, 0.34, alu, metal)
	vox(m, 0, 3.39, 0, 1.14, 0.08, 0.34, alu, metal)
	-- raíl (se ve por las dos caras)
	vox(m, 0, 2.5, 0, 0.1, 1.36, 0.34, INK)
	-- marcas de la escala a los dos lados del raíl
	for i = 0, 4 do
		if i ~= 3 then
			local y = 1.92 + i * 0.3
			vox(m, -0.38, y, 0, 0.16, 0.04, 0.33, CREAM)
			vox(m, 0.38, y, 0, 0.16, 0.04, 0.33, CREAM)
		end
	end
	-- la marca de arriba, en latón
	vox(m, -0.38, 2.86, 0, 0.18, 0.06, 0.335, BRASS, metal)
	vox(m, 0.38, 2.86, 0, 0.18, 0.06, 0.335, BRASS, metal)
	-- tapón con su línea clara y dos estrías
	vox(m, 0, 2.86, 0, 0.6, 0.3, 0.6, cap)
	vox(m, 0, 2.86, 0, 0.62, 0.05, 0.62, CREAM)
	vox(m, 0, 2.99, 0, 0.62, 0.04, 0.62, cap2)
	vox(m, 0, 2.73, 0, 0.62, 0.04, 0.62, cap2)
end }

--------------------------------------------------------------------------------
-- FLOTAN (5)
--------------------------------------------------------------------------------

-- Farolillo del bosque (Bosque de Otoño): asa de latón, tejadito
-- escalonado, marco de hierro, cristal ámbar, una vela con su llama (Blink)
-- y una hoja de otoño caída sobre el tejado. Se mece. 18 piezas.
DECOS.farolillo = { float = true, sway = true, blink = true, build = function(m)
	local iron, iron2 = rgb(62, 58, 60), rgb(46, 42, 44)
	local metal = Enum.Material.Metal
	-- asa
	vox(m, 0, 0.8, 0, 0.42, 0.08, 0.08, BRASS, metal)
	vox(m, -0.19, 0.71, 0, 0.08, 0.18, 0.08, BRASS, metal)
	vox(m, 0.19, 0.71, 0, 0.08, 0.18, 0.08, BRASS, metal)
	-- tejadito
	vox(m, 0, 0.57, 0, 0.42, 0.1, 0.42, iron2, metal)
	vox(m, 0, 0.46, 0, 0.8, 0.12, 0.8, iron, metal)
	vox(m, 0, 0.35, 0, 1.12, 0.1, 1.12, iron2, metal)
	-- cuatro postes
	vox(m, -0.46, -0.14, -0.46, 0.1, 0.88, 0.1, iron, metal)
	vox(m, 0.46, -0.14, -0.46, 0.1, 0.88, 0.1, iron, metal)
	vox(m, -0.46, -0.14, 0.46, 0.1, 0.88, 0.1, iron, metal)
	vox(m, 0.46, -0.14, 0.46, 0.1, 0.88, 0.1, iron, metal)
	-- cristal ámbar
	local glass = vox(m, 0, -0.14, 0, 0.84, 0.86, 0.84, rgb(232, 196, 128), Enum.Material.Glass)
	glass.Transparency = 0.1
	-- base y pie
	vox(m, 0, -0.63, 0, 1.04, 0.12, 1.04, iron2, metal)
	vox(m, 0, -0.76, 0, 0.7, 0.14, 0.7, iron, metal)
	-- platito, vela y llama
	vox(m, 0, -0.545, 0, 0.4, 0.05, 0.4, BRASS, metal)
	vox(m, 0, -0.35, 0, 0.22, 0.34, 0.22, CREAM)
	local flame = vox(m, 0, -0.08, 0, 0.12, 0.2, 0.12, rgb(255, 176, 92), Enum.Material.Neon)
	flame.Name = "Blink"
	-- hoja de otoño sobre el tejado
	vox(m, 0.31, 0.54, -0.26, 0.22, 0.04, 0.2, rgb(178, 86, 50))
	piece(m, Vector3.new(0.2, 0.04, 0.12), CFrame.new(0.31, 0.545, -0.26) * CFrame.Angles(0, 0.7, 0), rgb(196, 120, 56))
end }

-- Mini satélite (Órbita): cuerpo de lámina dorada con franja crema, dos
-- paneles solares con su rejilla, antena de plato con una luz que late
-- despacio, como un reloj (Blink), y una antena fina. 24 piezas.
DECOS.satelite = { float = true, spin = 0.7, blink = true, build = function(m)
	local foil, foil2 = rgb(188, 154, 86), rgb(160, 126, 66)
	local panel, line, strut = rgb(44, 58, 92), rgb(118, 134, 166), rgb(150, 152, 160)
	local metal = Enum.Material.Metal
	-- cuerpo
	vox(m, 0, -0.13, 0, 0.62, 0.7, 0.62, foil, metal)
	vox(m, 0, -0.13, 0, 0.66, 0.12, 0.66, CREAM)
	vox(m, 0, -0.53, 0, 0.44, 0.1, 0.44, foil2, metal)
	vox(m, 0, -0.63, 0, 0.18, 0.12, 0.18, strut, metal)
	-- brazos
	vox(m, -0.38, -0.13, 0, 0.14, 0.08, 0.08, strut, metal)
	vox(m, 0.38, -0.13, 0, 0.14, 0.08, 0.08, strut, metal)
	-- paneles solares con su rejilla
	for s = -1, 1, 2 do
		local x = s * 0.76
		vox(m, x, -0.13, 0, 0.64, 0.6, 0.05, panel)
		vox(m, x, -0.13, 0, 0.66, 0.04, 0.07, line, metal)
		vox(m, x - 0.16, -0.13, 0, 0.04, 0.6, 0.07, line, metal)
		vox(m, x + 0.16, -0.13, 0, 0.04, 0.6, 0.07, line, metal)
		vox(m, x, 0.17, 0, 0.66, 0.04, 0.07, line, metal)
		vox(m, x, -0.43, 0, 0.66, 0.04, 0.07, line, metal)
	end
	-- mástil, plato inclinado, receptor y luz
	vox(m, 0, 0.29, 0, 0.08, 0.14, 0.08, strut, metal)
	local dish = CFrame.new(0, 0.42, 0) * CFrame.Angles(0.35, 0, 0)
	piece(m, Vector3.new(0.34, 0.06, 0.34), dish * CFrame.new(0, -0.05, 0), strut, metal)
	piece(m, Vector3.new(0.56, 0.06, 0.56), dish, CREAM)
	piece(m, Vector3.new(0.04, 0.24, 0.04), dish * CFrame.new(0, 0.12, 0), strut, metal)
	local light = piece(m, Vector3.new(0.08, 0.08, 0.08), dish * CFrame.new(0, 0.26, 0), rgb(150, 210, 168), Enum.Material.Neon)
	light.Name = "Blink"
	-- antena fina
	piece(m, Vector3.new(0.03, 0.4, 0.03), CFrame.new(0.36, -0.64, 0.12) * CFrame.Angles(0.5, 0, 0.6), strut, metal)
end }

-- Metrónomo (El Núcleo): pirámide de nogal en capas, escala crema por
-- delante, aguja de latón con su pesa, peana oscura y la llave de cuerda en
-- un lado. Se mece como su aguja. 20 piezas.
DECOS.metronomo = { float = true, sway = true, build = function(m)
	local wood, wood2, dark = rgb(118, 78, 52), rgb(96, 62, 42), rgb(70, 46, 32)
	local W, metal = Enum.Material.Wood, Enum.Material.Metal
	-- peana
	vox(m, 0, -0.77, 0, 1.24, 0.16, 0.96, dark, W)
	-- pirámide en capas
	vox(m, 0, -0.54, 0, 1.06, 0.3, 0.84, wood, W)
	vox(m, 0, -0.25, 0, 0.92, 0.28, 0.74, wood, W)
	vox(m, 0, 0.03, 0, 0.78, 0.28, 0.64, wood, W)
	vox(m, 0, 0.31, 0, 0.64, 0.28, 0.54, wood, W)
	vox(m, 0, 0.56, 0, 0.5, 0.22, 0.44, wood2, W)
	vox(m, 0, 0.73, 0, 0.34, 0.12, 0.32, wood2, W)
	vox(m, 0, 0.82, 0, 0.18, 0.06, 0.18, BRASS, metal)
	-- escala crema por delante
	vox(m, 0, -0.25, -0.385, 0.26, 0.24, 0.03, CREAM)
	vox(m, 0, 0.03, -0.335, 0.26, 0.24, 0.03, CREAM)
	vox(m, 0, 0.31, -0.285, 0.26, 0.24, 0.03, CREAM)
	vox(m, 0, 0.56, -0.235, 0.26, 0.18, 0.03, CREAM)
	-- marquitas de la escala
	vox(m, 0.07, -0.25, -0.405, 0.09, 0.03, 0.01, INK)
	vox(m, 0.07, 0.03, -0.355, 0.09, 0.03, 0.01, INK)
	vox(m, 0.07, 0.31, -0.305, 0.09, 0.03, 0.01, INK)
	-- aguja con su pesa (el eje está abajo, en el pivote)
	local needle = CFrame.new(0, -0.51, -0.5) * CFrame.Angles(0.17, 0, 0.2)
	vox(m, 0, -0.51, -0.53, 0.14, 0.14, 0.04, BRASS, metal)
	piece(m, Vector3.new(0.09, 1.3, 0.04), needle * CFrame.new(0, 0.65, 0), BRASS, metal)
	piece(m, Vector3.new(0.24, 0.16, 0.08), needle * CFrame.new(0, 0.92, 0), BRASS, metal)
	-- llave de cuerda
	vox(m, 0.52, -0.25, 0, 0.12, 0.06, 0.06, BRASS, metal)
	vox(m, 0.6, -0.25, 0, 0.04, 0.2, 0.14, BRASS, metal)
end }

-- Diapasón (el de Aria, la Afinadora): latón, U escalonada, mango con bola,
-- un brillo, dos ondas de sonido a los lados de las púas y la cinta verde
-- azulada de Aria atada al mango. 15 piezas.
DECOS.diapason = { float = true, spin = 1.1, build = function(m)
	local brass2, pale, ribbon = rgb(170, 128, 58), rgb(230, 214, 176), rgb(80, 128, 130)
	local metal = Enum.Material.Metal
	-- púas y curva
	vox(m, -0.27, 0.38, 0, 0.18, 1.16, 0.18, BRASS, metal)
	vox(m, 0.27, 0.38, 0, 0.18, 1.16, 0.18, BRASS, metal)
	vox(m, 0, -0.27, 0, 0.42, 0.16, 0.18, BRASS, metal)
	-- mango y bola
	vox(m, 0, -0.6, 0, 0.14, 0.5, 0.14, brass2, metal)
	vox(m, 0, -0.92, 0, 0.24, 0.16, 0.24, BRASS, metal)
	-- brillo
	vox(m, -0.37, 0.5, 0, 0.03, 0.5, 0.1, rgb(240, 214, 150))
	-- ondas: ")" a la derecha y "(" a la izquierda
	vox(m, 0.6, 0.66, 0, 0.06, 0.16, 0.06, pale)
	piece(m, Vector3.new(0.06, 0.16, 0.06), CFrame.new(0.56, 0.81, 0) * CFrame.Angles(0, 0, 0.55), pale)
	piece(m, Vector3.new(0.06, 0.16, 0.06), CFrame.new(0.56, 0.51, 0) * CFrame.Angles(0, 0, -0.55), pale)
	vox(m, -0.6, 0.66, 0, 0.06, 0.16, 0.06, pale)
	piece(m, Vector3.new(0.06, 0.16, 0.06), CFrame.new(-0.56, 0.81, 0) * CFrame.Angles(0, 0, -0.55), pale)
	piece(m, Vector3.new(0.06, 0.16, 0.06), CFrame.new(-0.56, 0.51, 0) * CFrame.Angles(0, 0, 0.55), pale)
	-- cinta de Aria
	vox(m, 0, -0.52, 0, 0.22, 0.12, 0.22, ribbon, Enum.Material.Fabric)
	piece(m, Vector3.new(0.1, 0.3, 0.04), CFrame.new(0.11, -0.68, 0) * CFrame.Angles(0, 0, 0.35), ribbon, Enum.Material.Fabric)
	piece(m, Vector3.new(0.1, 0.3, 0.04), CFrame.new(-0.09, -0.7, 0) * CFrame.Angles(0, 0, -0.35), ribbon, Enum.Material.Fabric)
end }

-- Clave de sol (universo): dibujo de píxeles en dos capas, como la
-- estrella: cara marfil delante y latón detrás, y un brillo arriba.
-- 28 + 28 + 1 = 57 piezas.
DECOS.clavesol = { spin = 1.0, float = true, build = function(m)
	local shape = {
		"...##..",
		"...#.#.",
		"...##..",
		"...#...",
		"..##...",
		".#.#...",
		"#..###.",
		"#..#..#",
		".#.#.#.",
		"..###..",
		"...#...",
		".#.#...",
		"..#....",
	}
	pixels(m, shape, 0.16, 0.28, { ["#"] = rgb(238, 228, 204) }, Enum.Material.SmoothPlastic, -0.08)
	pixels(m, shape, 0.16, 0.2, { ["#"] = rgb(176, 138, 70) }, Enum.Material.SmoothPlastic, 0.16)
	vox(m, 0.06, 0.98, -0.235, 0.12, 0.06, 0.03, rgb(255, 250, 236))
end }

--==============================================================================
-- PARTE 2 · 20 EXTRA (pensados para la línea)
--==============================================================================

--------------------------------------------------------------------------------
-- PUESTOS (8): sobre la cabeza
--------------------------------------------------------------------------------

-- Astas del bosque (Bosque de Otoño): dos astas de ciervo en escalera, con
-- puntas más claras y una hoja de otoño enganchada en una de ellas.
DECOS.astas = { float = false, build = function(m)
	local burr, bone, tip = rgb(150, 128, 100), rgb(200, 182, 150), rgb(228, 216, 192)
	-- un asta (lado derecho); el otro lado es su espejo
	local parts = {
		{ 0.7, 1.48, 0.1, 0.44, 0.16, 0.44, burr },
		{ 0.78, 1.8, 0.1, 0.28, 0.5, 0.28, bone },
		{ 0.92, 2.2, 0.15, 0.26, 0.4, 0.26, bone },
		{ 1.08, 2.55, 0.2, 0.24, 0.36, 0.24, bone },
		{ 1.2, 2.88, 0.25, 0.2, 0.34, 0.2, tip },
		{ 0.8, 1.95, -0.22, 0.2, 0.2, 0.42, bone },
		{ 0.8, 2.17, -0.38, 0.18, 0.3, 0.18, tip },
		{ 0.95, 2.62, -0.07, 0.18, 0.18, 0.38, bone },
		{ 0.95, 2.84, -0.2, 0.16, 0.3, 0.16, tip },
		{ 1.15, 2.3, 0.15, 0.38, 0.18, 0.18, bone },
		{ 1.3, 2.52, 0.15, 0.16, 0.3, 0.16, tip },
	}
	for s = -1, 1, 2 do
		for i = 1, #parts do
			local p = parts[i]
			vox(m, s * p[1], p[2], p[3], p[4], p[5], p[6], p[7])
		end
	end
	-- hoja enganchada en el asta izquierda
	vox(m, -0.95, 2.73, 0.05, 0.22, 0.04, 0.2, rgb(178, 86, 50))
	piece(m, Vector3.new(0.2, 0.04, 0.12), CFrame.new(-0.95, 2.735, 0.05) * CFrame.Angles(0, 0.7, 0), rgb(196, 120, 56))
end }

-- Cresta de dragón (Volcán): fila de púas de basalto que se echan hacia
-- atrás, con la punta color brasa (sin luz), sobre una tira de escamas.
DECOS.crestadragon = { float = false, build = function(m)
	local basalt, mid, ember = rgb(58, 50, 52), rgb(110, 58, 46), rgb(196, 110, 58)
	-- tira de escamas
	vox(m, 0, 1.46, 0, 0.62, 0.12, 2.6, basalt)
	vox(m, 0, 1.47, 0, 0.9, 0.06, 2.2, mid)
	-- púas: { z, alto }
	local spikes = { { -0.95, 0.8 }, { -0.48, 1.1 }, { 0, 1.25 }, { 0.48, 1.0 }, { 0.95, 0.65 } }
	for i = 1, #spikes do
		local z, h = spikes[i][1], spikes[i][2]
		local y0 = 1.52
		vox(m, 0, y0 + 0.2 * h, z, 0.44, 0.4 * h, 0.44, basalt)
		vox(m, 0, y0 + 0.4 * h + 0.175 * h, z + 0.06, 0.3, 0.35 * h, 0.3, mid)
		vox(m, 0, y0 + 0.75 * h + 0.15 * h, z + 0.12, 0.16, 0.3 * h, 0.16, ember)
	end
	-- dos pequeñas púas laterales delante, como cuernitos
	vox(m, -0.5, 1.6, -1.0, 0.18, 0.28, 0.18, basalt)
	vox(m, 0.5, 1.6, -1.0, 0.18, 0.28, 0.18, basalt)
	vox(m, -0.5, 1.8, -0.96, 0.1, 0.14, 0.1, ember)
	vox(m, 0.5, 1.8, -0.96, 0.1, 0.14, 0.1, ember)
end }

-- Corona ecualizador (la Mesa Mayor): un aro oscuro y doce barras de nivel
-- alrededor de la cabeza, de verde a ámbar a rojo, como si la punta sonara.
DECOS.coronaeq = { float = false, build = function(m)
	local green, amber, red = rgb(122, 160, 110), rgb(214, 168, 84), rgb(178, 76, 64)
	-- aro
	vox(m, 0, 1.46, -1.2, 2.72, 0.12, 0.32, INK)
	vox(m, 0, 1.46, 1.2, 2.72, 0.12, 0.32, INK)
	vox(m, -1.2, 1.46, 0, 0.32, 0.12, 2.08, INK)
	vox(m, 1.2, 1.46, 0, 0.32, 0.12, 2.08, INK)
	-- barras: { x, z, nivel }
	local bars = {
		{ -1.2, -1.2, 3 }, { -0.4, -1.2, 5 }, { 0.4, -1.2, 4 }, { 1.2, -1.2, 2 },
		{ 1.2, -0.4, 3 }, { 1.2, 0.4, 5 }, { 1.2, 1.2, 3 },
		{ 0.4, 1.2, 2 }, { -0.4, 1.2, 4 }, { -1.2, 1.2, 5 },
		{ -1.2, 0.4, 3 }, { -1.2, -0.4, 2 },
	}
	for i = 1, #bars do
		local x, z, n = bars[i][1], bars[i][2], bars[i][3]
		for k = 1, n do
			local c = green
			if k >= 5 then
				c = red
			elseif k >= 3 then
				c = amber
			end
			vox(m, x, 1.52 + (k - 0.5) * 0.19, z, 0.32, 0.14, 0.32, c)
		end
	end
end }

-- Corona de teclas (universo): un teclado de piano que rodea la cabeza,
-- sobre un aro de latón, con cuatro postes y remates en rombo.
DECOS.coronateclas = { float = false, build = function(m)
	local ivory, metal = rgb(236, 230, 214), Enum.Material.Metal
	-- aro de latón
	vox(m, 0, 1.48, -1.28, 2.76, 0.16, 0.2, BRASS, metal)
	vox(m, 0, 1.48, 1.28, 2.76, 0.16, 0.2, BRASS, metal)
	vox(m, -1.28, 1.48, 0, 0.2, 0.16, 2.36, BRASS, metal)
	vox(m, 1.28, 1.48, 0, 0.2, 0.16, 2.36, BRASS, metal)
	-- cuatro lados: { dirección a lo largo (x, z), hacia fuera (x, z) }
	local sides = { { 1, 0, 0, -1 }, { -1, 0, 0, 1 }, { 0, 1, -1, 0 }, { 0, -1, 1, 0 } }
	local blacks = { -0.84, -0.42, 0.42, 0.84 }
	for s = 1, 4 do
		local ax, az, nx, nz = sides[s][1], sides[s][2], sides[s][3], sides[s][4]
		local wx, wz, bx, bz = 0.4, 0.12, 0.22, 0.1
		if ax == 0 then
			wx, wz, bx, bz = 0.12, 0.4, 0.1, 0.22
		end
		for i = 1, 6 do
			local t = -1.05 + (i - 1) * 0.42
			vox(m, ax * t + nx * 1.28, 1.92, az * t + nz * 1.28, wx, 0.72, wz, ivory)
		end
		for i = 1, 4 do
			local t = blacks[i]
			vox(m, ax * t + nx * 1.36, 2.07, az * t + nz * 1.36, bx, 0.42, bz, INK)
		end
	end
	-- postes en las esquinas con remate en rombo
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			vox(m, sx * 1.29, 1.98, sz * 1.29, 0.18, 0.84, 0.18, BRASS, metal)
			piece(m, Vector3.new(0.14, 0.14, 0.14), CFrame.new(sx * 1.29, 2.5, sz * 1.29) * CFrame.Angles(0.6, 0.785, 0), BRASS, metal)
		end
	end
end }

-- Pájaro cantor (Primavera): un petirrojo posado en la cabeza, con el pico
-- abierto y dos notas que se le escapan hacia delante.
DECOS.pajaro = { float = false, build = function(m)
	local body, wing, breast = rgb(98, 106, 120), rgb(76, 82, 96), rgb(186, 106, 68)
	local beak, leg = rgb(214, 160, 72), rgb(70, 56, 48)
	-- patas
	vox(m, 0.22, 1.415, -0.02, 0.1, 0.03, 0.2, leg)
	vox(m, 0.48, 1.415, -0.02, 0.1, 0.03, 0.2, leg)
	vox(m, 0.22, 1.5, 0.05, 0.07, 0.16, 0.07, leg)
	vox(m, 0.48, 1.5, 0.05, 0.07, 0.16, 0.07, leg)
	-- cuerpo (redondeado), pecho y alas
	vox(m, 0.35, 1.94, 0.12, 0.86, 0.56, 1.0, body)
	vox(m, 0.35, 1.94, 0.12, 0.7, 0.72, 0.86, body)
	vox(m, 0.35, 1.9, -0.3, 0.74, 0.56, 0.3, breast)
	vox(m, -0.12, 2.0, 0.22, 0.08, 0.46, 0.74, wing)
	vox(m, 0.82, 2.0, 0.22, 0.08, 0.46, 0.74, wing)
	-- cola levantada
	piece(m, Vector3.new(0.5, 0.08, 0.56), CFrame.new(0.35, 2.1, 0.82) * CFrame.Angles(-0.45, 0, 0), wing)
	-- cabeza, cara, ojos y copete
	vox(m, 0.35, 2.5, -0.2, 0.58, 0.5, 0.56, body)
	vox(m, 0.35, 2.5, -0.2, 0.46, 0.58, 0.46, body)
	vox(m, 0.35, 2.38, -0.49, 0.48, 0.22, 0.04, breast)
	vox(m, 0.045, 2.56, -0.3, 0.03, 0.1, 0.1, INK)
	vox(m, 0.655, 2.56, -0.3, 0.03, 0.1, 0.1, INK)
	vox(m, 0.35, 2.82, -0.14, 0.12, 0.1, 0.2, wing)
	-- pico abierto
	vox(m, 0.35, 2.52, -0.6, 0.16, 0.08, 0.24, beak)
	piece(m, Vector3.new(0.14, 0.06, 0.22), CFrame.new(0.35, 2.43, -0.57) * CFrame.Angles(-0.35, 0, 0), beak)
	-- dos notas que se escapan
	vox(m, 0.35, 2.74, -1.0, 0.14, 0.11, 0.08, CREAM)
	vox(m, 0.41, 2.86, -1.0, 0.03, 0.24, 0.03, CREAM)
	vox(m, 0.5, 3.04, -1.3, 0.12, 0.09, 0.07, CREAM)
	vox(m, 0.55, 3.14, -1.3, 0.03, 0.2, 0.03, CREAM)
end }

-- Gato dormido (Bosque de Otoño): un gato rojizo enroscado sobre la cabeza,
-- con la cara apoyada en las patas y la cola dando la vuelta por delante.
DECOS.gatodormido = { float = false, build = function(m)
	local fur, stripe, white = rgb(200, 138, 86), rgb(160, 100, 60), rgb(236, 226, 210)
	local fab = Enum.Material.Fabric
	-- cuerpo enroscado (redondeado con losas cruzadas)
	vox(m, 0, 1.66, 0.05, 1.8, 0.52, 1.2, fur, fab)
	vox(m, 0, 1.66, 0.05, 1.4, 0.52, 1.5, fur, fab)
	vox(m, 0.1, 1.98, 0.1, 1.3, 0.14, 1.0, fur, fab)
	-- rayas del lomo
	vox(m, -0.3, 2.06, 0.1, 0.12, 0.03, 0.9, stripe, fab)
	vox(m, 0.1, 2.06, 0.1, 0.12, 0.03, 0.9, stripe, fab)
	vox(m, 0.5, 2.06, 0.1, 0.12, 0.03, 0.9, stripe, fab)
	-- patas delanteras y cabeza apoyada
	vox(m, -0.3, 1.47, -0.88, 0.5, 0.14, 0.3, white, fab)
	vox(m, -0.55, 1.78, -0.62, 0.66, 0.5, 0.56, fur, fab)
	-- orejas
	vox(m, -0.75, 2.1, -0.6, 0.16, 0.16, 0.12, fur, fab)
	vox(m, -0.38, 2.1, -0.6, 0.16, 0.16, 0.12, fur, fab)
	vox(m, -0.75, 2.2, -0.6, 0.08, 0.06, 0.08, stripe, fab)
	vox(m, -0.38, 2.2, -0.6, 0.08, 0.06, 0.08, stripe, fab)
	-- ojos cerrados, hocico y nariz
	vox(m, -0.68, 1.84, -0.905, 0.14, 0.03, 0.02, INK)
	vox(m, -0.42, 1.84, -0.905, 0.14, 0.03, 0.02, INK)
	vox(m, -0.55, 1.68, -0.91, 0.26, 0.14, 0.04, white, fab)
	vox(m, -0.55, 1.74, -0.935, 0.06, 0.04, 0.02, rgb(196, 130, 130))
	-- cola que da la vuelta por delante
	vox(m, 0.85, 1.52, 0.55, 0.22, 0.22, 0.5, fur, fab)
	vox(m, 0.95, 1.52, 0.0, 0.22, 0.22, 0.7, stripe, fab)
	vox(m, 0.75, 1.52, -0.72, 0.5, 0.22, 0.22, fur, fab)
	vox(m, 0.3, 1.5, -0.95, 0.5, 0.2, 0.2, stripe, fab)
	vox(m, 0.05, 1.5, -1.0, 0.16, 0.18, 0.18, fur, fab)
end }

-- Vela de la vigilia (universo): una vela con gotas de cera en una palmatoria
-- de latón con asa; la llama respira despacio (Blink).
DECOS.vela = { float = false, blink = true, build = function(m)
	local wax, metal = rgb(236, 228, 208), Enum.Material.Metal
	-- palmatoria
	vox(m, 0, 1.46, 0, 1.4, 0.12, 1.0, BRASS, metal)
	vox(m, 0, 1.46, 0, 1.0, 0.12, 1.4, BRASS, metal)
	vox(m, 0, 1.62, 0, 0.6, 0.2, 0.6, BRASS, metal)
	-- asa
	vox(m, 0.85, 1.55, 0, 0.3, 0.1, 0.12, BRASS, metal)
	vox(m, 0.98, 1.66, 0, 0.08, 0.26, 0.12, BRASS, metal)
	vox(m, 0.85, 1.76, 0, 0.3, 0.08, 0.12, BRASS, metal)
	-- vela, borde derretido y gotas
	vox(m, 0, 2.17, 0, 0.44, 0.9, 0.44, wax)
	vox(m, 0, 2.6, 0, 0.48, 0.06, 0.48, wax)
	vox(m, -0.23, 2.42, -0.1, 0.06, 0.3, 0.1, wax)
	vox(m, 0.23, 2.3, 0.12, 0.06, 0.44, 0.1, wax)
	vox(m, 0.05, 2.45, -0.23, 0.12, 0.26, 0.06, wax)
	vox(m, 0.3, 1.74, -0.25, 0.14, 0.04, 0.14, wax)
	-- mecha y llama
	vox(m, 0, 2.69, 0, 0.04, 0.1, 0.04, INK)
	vox(m, 0, 2.79, 0, 0.16, 0.08, 0.16, rgb(214, 150, 70))
	local flame = vox(m, 0, 2.88, 0, 0.12, 0.22, 0.12, rgb(255, 186, 104), Enum.Material.Neon)
	flame.Name = "Blink"
end }

-- Antifaz de gala (el Campamento, para bailar): va en la CARA de delante
-- (como las gafas), terciopelo azul noche con ribete de latón, una gema en
-- el centro y una pluma ciruela que asoma por encima de la cabeza.
DECOS.antifaz = { float = false, build = function(m)
	local velvet, plum, plum2 = rgb(46, 52, 84), rgb(110, 60, 96), rgb(150, 96, 130)
	local fab, metal = Enum.Material.Fabric, Enum.Material.Metal
	local z, zt = -1.47, -1.54
	-- máscara (huecos de los ojos entre las piezas)
	vox(m, 0, 0.3, z, 2.3, 0.3, 0.12, velvet, fab)
	vox(m, -0.6, -0.25, z, 1.0, 0.2, 0.12, velvet, fab)
	vox(m, 0.6, -0.25, z, 1.0, 0.2, 0.12, velvet, fab)
	vox(m, 0, 0, z, 0.7, 0.3, 0.12, velvet, fab)
	vox(m, -1.0, 0, z, 0.4, 0.3, 0.12, velvet, fab)
	vox(m, 1.0, 0, z, 0.4, 0.3, 0.12, velvet, fab)
	-- puntas que se levantan
	vox(m, -1.18, 0.55, z, 0.24, 0.3, 0.12, velvet, fab)
	vox(m, 1.18, 0.55, z, 0.24, 0.3, 0.12, velvet, fab)
	vox(m, -1.3, 0.72, z, 0.14, 0.16, 0.12, velvet, fab)
	vox(m, 1.3, 0.72, z, 0.14, 0.16, 0.12, velvet, fab)
	-- ribete de latón alrededor de los ojos y por arriba
	for s = -1, 1, 2 do
		vox(m, s * 0.575, 0.17, zt, 0.5, 0.04, 0.02, BRASS, metal)
		vox(m, s * 0.575, -0.17, zt, 0.5, 0.04, 0.02, BRASS, metal)
		vox(m, s * 0.33, 0, zt, 0.04, 0.3, 0.02, BRASS, metal)
		vox(m, s * 0.82, 0, zt, 0.04, 0.3, 0.02, BRASS, metal)
	end
	vox(m, 0, 0.455, zt, 2.3, 0.04, 0.02, BRASS, metal)
	-- gema en el centro
	local gem = vox(m, 0, 0.06, -1.565, 0.14, 0.14, 0.04, rgb(150, 70, 100), Enum.Material.Glass)
	gem.Transparency = 0.1
	-- pluma que sube por el lado izquierdo
	local f = CFrame.new(-1.3, 1.1, -1.52) * CFrame.Angles(0, 0, 0.29)
	piece(m, Vector3.new(0.04, 1.05, 0.04), f, BRASS, metal)
	piece(m, Vector3.new(0.2, 0.8, 0.03), f * CFrame.new(0, 0.1, -0.02), plum, fab)
	piece(m, Vector3.new(0.16, 0.26, 0.03), f * CFrame.new(0, 0.55, -0.02), plum2, fab)
end }

--------------------------------------------------------------------------------
-- MÁS PUESTOS (11): cosas que se vuelven parte de la línea
--------------------------------------------------------------------------------

-- Globo atado (universo): un globo pequeño atado con su cordel a una
-- argollita de latón en la cabeza; se queda un poco atrás, como si la
-- línea lo llevara al avanzar.
DECOS.globoatado = { float = false, build = function(m)
	local red, red2, string = rgb(170, 70, 72), rgb(140, 54, 58), rgb(222, 214, 196)
	-- argolla en la cabeza
	vox(m, 0.55, 1.44, 0.55, 0.2, 0.08, 0.2, BRASS, Enum.Material.Metal)
	vox(m, 0.55, 1.5, 0.55, 0.1, 0.06, 0.1, BRASS, Enum.Material.Metal)
	-- cordel en dos tramos
	piece(m, Vector3.new(0.03, 0.566, 0.03), CFrame.new(0.625, 1.785, 0.615) * CFrame.Angles(0.241, 0, -0.268), string)
	piece(m, Vector3.new(0.03, 0.616, 0.03), CFrame.new(0.77, 2.325, 0.8) * CFrame.Angles(0.411, 0, -0.229), string)
	-- nudo y globo redondeado
	vox(m, 0.84, 2.64, 0.92, 0.14, 0.08, 0.14, red2)
	vox(m, 0.84, 2.72, 0.92, 0.4, 0.12, 0.4, red2)
	vox(m, 0.84, 3.2, 0.92, 0.8, 0.86, 0.8, red)
	vox(m, 0.84, 3.2, 0.92, 1.0, 0.66, 0.6, red)
	vox(m, 0.84, 3.2, 0.92, 0.6, 0.66, 1.0, red)
	vox(m, 0.84, 3.68, 0.92, 0.5, 0.1, 0.5, red)
	-- brillo
	vox(m, 0.62, 3.42, 0.505, 0.12, 0.2, 0.03, rgb(236, 200, 196))
end }

-- Nube de lluvia (universo): una nube pequeña que va encima de la línea y
-- le llueve; en la cabeza queda un charquito con dos salpicaduras.
DECOS.nube = { float = false, build = function(m)
	local cloud, under = rgb(214, 220, 230), rgb(176, 186, 202)
	-- nube
	vox(m, 0, 3.1, 0.1, 2.0, 0.42, 1.2, cloud)
	vox(m, -0.5, 3.38, 0.1, 1.0, 0.44, 1.0, cloud)
	vox(m, 0.4, 3.45, 0.15, 1.1, 0.56, 1.0, cloud)
	vox(m, -1.05, 3.12, 0.1, 0.6, 0.34, 0.7, cloud)
	vox(m, 1.05, 3.15, 0.1, 0.65, 0.38, 0.8, cloud)
	vox(m, 0, 2.87, 0.1, 2.1, 0.06, 1.1, under)
	-- gotas: { x, y, z }
	local drops = {
		{ -0.7, 2.55, 0.3 }, { -0.25, 2.2, -0.1 }, { 0.2, 2.5, 0.35 }, { 0.65, 2.1, 0.0 },
		{ -0.5, 1.8, -0.25 }, { 0.4, 1.7, 0.4 }, { 0.0, 1.95, 0.05 },
	}
	for i = 1, #drops do
		local d = vox(m, drops[i][1], drops[i][2], drops[i][3], 0.07, 0.16, 0.07, rgb(170, 196, 220), Enum.Material.Glass)
		d.Transparency = 0.1
	end
	-- charquito en la cabeza y salpicaduras
	local puddle = vox(m, 0.05, 1.41, 0.1, 1.4, 0.02, 1.0, rgb(170, 196, 220), Enum.Material.Glass)
	puddle.Transparency = 0.1
	vox(m, -0.15, 1.47, 0.0, 0.05, 0.05, 0.05, rgb(196, 214, 230))
	vox(m, 0.1, 1.5, 0.12, 0.05, 0.05, 0.05, rgb(196, 214, 230))
end }

-- Bocina de fonógrafo (universo): una bocina de flor que sale de la cabeza
-- y se abre hacia delante, y una manivela en el costado derecho. La línea
-- entera se vuelve un fonógrafo.
DECOS.bocina = { float = false, build = function(m)
	local brass2, metal = rgb(170, 128, 58), Enum.Material.Metal
	-- base en la cabeza
	vox(m, 0, 1.46, 0.3, 0.8, 0.12, 0.6, BRASS, metal)
	vox(m, 0, 1.46, 0.3, 0.6, 0.12, 0.8, BRASS, metal)
	-- cuello que sube y se inclina hacia delante
	piece(m, Vector3.new(0.2, 0.3, 0.2), CFrame.new(0, 1.7, 0.3), BRASS, metal)
	piece(m, Vector3.new(0.22, 0.28, 0.22), CFrame.new(0, 1.93, 0.22) * CFrame.Angles(-0.35, 0, 0), BRASS, metal)
	piece(m, Vector3.new(0.26, 0.26, 0.26), CFrame.new(0, 2.12, 0.06) * CFrame.Angles(-0.7, 0, 0), BRASS, metal)
	-- flor de ocho pétalos
	local horn = CFrame.new(0, 2.25, -0.1) * CFrame.Angles(-0.9, 0, 0)
	for k = 0, 7 do
		local c = BRASS
		if k % 2 == 1 then
			c = brass2
		end
		piece(m, Vector3.new(0.44, 0.05, 0.8), horn * CFrame.Angles(0, k * 0.785, 0) * CFrame.new(0, 0.26, -0.43) * CFrame.Angles(0.7, 0, 0), c, metal)
	end
	piece(m, Vector3.new(0.28, 0.03, 0.28), horn * CFrame.new(0, 0.05, 0), INK)
	-- manivela en el costado derecho
	vox(m, 1.42, 0.3, 0.3, 0.04, 0.3, 0.3, BRASS, metal)
	vox(m, 1.5, 0.3, 0.3, 0.2, 0.08, 0.08, BRASS, metal)
	vox(m, 1.63, 0.46, 0.3, 0.06, 0.4, 0.06, BRASS, metal)
	vox(m, 1.63, 0.7, 0.3, 0.12, 0.12, 0.12, rgb(84, 54, 36), Enum.Material.Wood)
end }

-- Llave de cuerda (universo): una llave de latón clavada en la cabeza, como
-- en los juguetes de cuerda y las cajas de música. Se ve entera desde atrás.
DECOS.llavecuerda = { float = false, build = function(m)
	local brass2, metal = rgb(170, 128, 58), Enum.Material.Metal
	-- placa con el ojo de la cerradura
	vox(m, 0, 1.42, 0, 0.6, 0.04, 0.6, brass2, metal)
	vox(m, 0, 1.445, 0, 0.12, 0.01, 0.3, INK)
	-- caña, collar, centro y remate
	vox(m, 0, 1.62, 0, 0.26, 0.1, 0.26, BRASS, metal)
	vox(m, 0, 1.75, 0, 0.16, 0.66, 0.16, brass2, metal)
	vox(m, 0, 2.2, 0, 0.36, 0.3, 0.2, BRASS, metal)
	vox(m, 0, 2.42, 0, 0.16, 0.16, 0.16, BRASS, metal)
	-- las dos orejas de la llave (anillos con las esquinas recortadas)
	for s = -1, 1, 2 do
		vox(m, s * 0.5, 2.79, 0, 0.6, 0.12, 0.14, BRASS, metal)
		vox(m, s * 0.5, 2.11, 0, 0.6, 0.12, 0.14, BRASS, metal)
		vox(m, s * 0.86, 2.45, 0, 0.12, 0.56, 0.14, BRASS, metal)
		vox(m, s * 0.24, 2.45, 0, 0.12, 0.56, 0.14, BRASS, metal)
	end
end }

-- Jardín en la cabeza (Primavera): la cabeza cubierta de césped, un cerezo
-- en flor, piedritas, flores y un estanque que cae en cascada por la cara.
DECOS.jardin = { float = false, build = function(m)
	local grass, grass2 = rgb(108, 140, 86), rgb(84, 112, 68)
	local pink, pink2, water = rgb(224, 176, 186), rgb(206, 150, 164), rgb(170, 200, 220)
	local G = Enum.Material.Glass
	-- césped y el borde que cae un poco por delante y por los lados
	vox(m, 0, 1.46, 0, 2.84, 0.12, 2.84, grass)
	vox(m, 0, 1.34, -1.445, 2.84, 0.16, 0.05, grass2)
	vox(m, -1.445, 1.34, -0.04, 0.05, 0.16, 2.76, grass2)
	vox(m, 1.445, 1.34, -0.04, 0.05, 0.16, 2.76, grass2)
	vox(m, -0.8, 1.2, -1.445, 0.3, 0.2, 0.05, grass2)
	vox(m, 0.1, 1.22, -1.445, 0.2, 0.16, 0.05, grass2)
	-- cerezo
	vox(m, -0.55, 1.92, 0.35, 0.2, 0.8, 0.2, rgb(100, 70, 52), Enum.Material.Wood)
	vox(m, -0.55, 2.62, 0.35, 1.2, 0.5, 1.0, pink)
	vox(m, -0.55, 2.62, 0.35, 1.0, 0.5, 1.2, pink)
	vox(m, -0.5, 2.95, 0.3, 0.7, 0.24, 0.7, pink2)
	vox(m, -0.05, 2.5, 0.1, 0.5, 0.36, 0.5, pink2)
	vox(m, -1.0, 2.45, 0.6, 0.4, 0.3, 0.4, pink)
	-- pétalos caídos
	vox(m, 0.2, 1.53, 0.9, 0.1, 0.02, 0.1, pink)
	vox(m, -0.3, 1.53, -0.4, 0.1, 0.02, 0.1, pink)
	vox(m, 0.9, 1.53, 0.2, 0.1, 0.02, 0.1, pink2)
	-- estanque, canal y cascada por la cara de delante
	local pond = vox(m, 0.6, 1.53, -0.95, 0.7, 0.03, 0.6, water, G)
	pond.Transparency = 0.1
	local channel = vox(m, 0.6, 1.53, -1.33, 0.36, 0.03, 0.2, water, G)
	channel.Transparency = 0.1
	local fall = vox(m, 0.6, 0.97, -1.47, 0.36, 1.12, 0.04, water, G)
	fall.Transparency = 0.1
	vox(m, 0.52, 0.42, -1.5, 0.12, 0.08, 0.06, CREAM)
	vox(m, 0.7, 0.38, -1.5, 0.08, 0.06, 0.06, CREAM)
	-- piedritas y flores
	vox(m, 0.95, 1.59, 0.6, 0.3, 0.14, 0.24, rgb(110, 102, 96))
	vox(m, 1.1, 1.57, 0.85, 0.16, 0.1, 0.16, rgb(96, 88, 84))
	vox(m, 0.25, 1.56, 0.45, 0.08, 0.08, 0.08, CREAM)
	vox(m, -0.2, 1.56, -0.75, 0.08, 0.08, 0.08, rgb(222, 196, 110))
	vox(m, 1.0, 1.56, -0.3, 0.08, 0.08, 0.08, pink)
end }

-- Medusa (universo): una medusa de cristal lila sentada en la cabeza como
-- un sombrero, con una luz rosada que respira (Blink) y los tentáculos
-- cayendo por delante y por los lados (por detrás no, para no tapar el rastro).
DECOS.medusa = { float = false, blink = true, build = function(m)
	local bell, frill, tent = rgb(196, 176, 214), rgb(168, 140, 196), rgb(214, 196, 226)
	local G = Enum.Material.Glass
	-- campana (dos losas cruzadas por capa)
	local layers = {
		{ 1.47, 0.12, 2.9, 2.5 },
		{ 1.68, 0.3, 2.6, 2.2 },
		{ 1.97, 0.28, 2.1, 1.7 },
		{ 2.21, 0.2, 1.4, 1.1 },
	}
	for i = 1, #layers do
		local y, h, a, b = layers[i][1], layers[i][2], layers[i][3], layers[i][4]
		local g1 = vox(m, 0, y, 0, a, h, b, bell, G)
		g1.Transparency = 0.1
		local g2 = vox(m, 0, y, 0, b, h, a, bell, G)
		g2.Transparency = 0.1
	end
	local top = vox(m, 0, 2.36, 0, 0.7, 0.1, 0.7, bell, G)
	top.Transparency = 0.1
	local glow = vox(m, 0, 1.9, 0, 0.3, 0.2, 0.3, rgb(232, 170, 200), Enum.Material.Neon)
	glow.Name = "Blink"
	-- volante del borde (delante y lados)
	vox(m, 0, 1.36, -1.47, 2.6, 0.08, 0.06, frill)
	vox(m, -1.47, 1.36, -0.1, 0.06, 0.08, 2.4, frill)
	vox(m, 1.47, 1.36, -0.1, 0.06, 0.08, 2.4, frill)
	-- tentáculos por delante
	local front = { -0.9, -0.3, 0.3, 0.9 }
	for i = 1, #front do
		local x = front[i]
		vox(m, x, 1.12, -1.47, 0.06, 0.4, 0.05, tent)
		vox(m, x + 0.07, 0.74, -1.47, 0.06, 0.4, 0.05, tent)
		if i % 2 == 1 then
			vox(m, x, 0.38, -1.47, 0.06, 0.34, 0.05, tent)
		end
	end
	-- tentáculos por los lados
	local side = { -0.8, 0, 0.8 }
	for s = -1, 1, 2 do
		for i = 1, #side do
			local z = side[i]
			vox(m, s * 1.47, 1.12, z, 0.05, 0.4, 0.06, tent)
			vox(m, s * 1.47, 0.74, z + 0.07, 0.05, 0.4, 0.06, tent)
			if i == 2 then
				vox(m, s * 1.47, 0.38, z, 0.05, 0.34, 0.06, tent)
			end
		end
	end
end }

-- Cinta del Pentagrama (el Núcleo): los cinco hilos de luz cruzan la cabeza
-- de atrás hacia delante y caen por la cara, con notas encima, la barra de
-- inicio arriba y la doble barra final abajo.
DECOS.pentagrama = { float = false, build = function(m)
	local gold, metal = rgb(236, 214, 150), Enum.Material.Metal
	for i = 1, 5 do
		local x = (i - 3) * 0.15
		vox(m, x, 1.42, -0.1, 0.06, 0.04, 2.6, gold)
		vox(m, x, 0.82, -1.42, 0.06, 1.24, 0.04, gold)
	end
	-- barra de inicio (arriba, atrás) y doble barra final (abajo, en la cara)
	vox(m, 0, 1.425, 1.22, 0.66, 0.05, 0.06, BRASS, metal)
	vox(m, 0, 0.2, -1.43, 0.66, 0.06, 0.05, BRASS, metal)
	vox(m, 0, 0.11, -1.43, 0.66, 0.1, 0.05, BRASS, metal)
	-- notas sobre la cabeza (la plica va de lado, como en la partitura)
	vox(m, -0.075, 1.45, 0.45, 0.14, 0.06, 0.12, INK)
	vox(m, 0.1, 1.45, 0.42, 0.3, 0.03, 0.03, INK)
	vox(m, 0.15, 1.45, -0.35, 0.14, 0.06, 0.12, INK)
	vox(m, 0.33, 1.45, -0.38, 0.3, 0.03, 0.03, INK)
	-- notas en la cara
	vox(m, 0.225, 0.95, -1.455, 0.14, 0.12, 0.05, INK)
	vox(m, 0.05, 0.92, -1.455, 0.3, 0.03, 0.03, INK)
	vox(m, -0.075, 0.55, -1.455, 0.14, 0.12, 0.05, INK)
	vox(m, -0.25, 0.52, -1.455, 0.3, 0.03, 0.03, INK)
end }

-- Pajarita de gala (el Campamento): va en la cara de delante, abajo, con el
-- cuello de la camisa encima y un alfiler de latón en el nudo.
DECOS.pajarita = { float = false, build = function(m)
	local satin, fold = rgb(40, 44, 70), rgb(62, 66, 94)
	local fab = Enum.Material.Fabric
	-- nudo y las dos alas
	vox(m, 0, -0.75, -1.48, 0.3, 0.3, 0.14, satin, fab)
	vox(m, -0.33, -0.75, -1.46, 0.36, 0.42, 0.1, satin, fab)
	vox(m, 0.33, -0.75, -1.46, 0.36, 0.42, 0.1, satin, fab)
	vox(m, -0.64, -0.75, -1.46, 0.3, 0.64, 0.1, satin, fab)
	vox(m, 0.64, -0.75, -1.46, 0.3, 0.64, 0.1, satin, fab)
	-- pliegues
	vox(m, -0.49, -0.75, -1.515, 0.04, 0.36, 0.02, fold, fab)
	vox(m, 0.49, -0.75, -1.515, 0.04, 0.36, 0.02, fold, fab)
	-- cuello de la camisa
	piece(m, Vector3.new(0.6, 0.2, 0.04), CFrame.new(-0.42, -0.45, -1.43) * CFrame.Angles(0, 0, 0.5), CREAM, fab)
	piece(m, Vector3.new(0.6, 0.2, 0.04), CFrame.new(0.42, -0.45, -1.43) * CFrame.Angles(0, 0, -0.5), CREAM, fab)
	-- alfiler
	vox(m, 0, -0.75, -1.56, 0.1, 0.1, 0.02, BRASS, Enum.Material.Metal)
end }

-- Lámpara de minero (Desierto, por el Robot Monociclo): correa de cuero que
-- abraza la cabeza y una lámpara en la frente con luz cálida (la única
-- pieza Neon). La línea se alumbra el camino.
DECOS.lampara = { float = false, build = function(m)
	local leather, iron, metal = rgb(104, 70, 48), rgb(70, 68, 72), Enum.Material.Metal
	local fab = Enum.Material.Fabric
	-- correa: delante, lados, subida y el tramo que pasa por encima
	vox(m, 0, 1.1, -1.42, 2.86, 0.22, 0.04, leather, fab)
	vox(m, -1.42, 1.1, -0.42, 0.04, 0.22, 2.0, leather, fab)
	vox(m, 1.42, 1.1, -0.42, 0.04, 0.22, 2.0, leather, fab)
	vox(m, -1.42, 1.3, 0.45, 0.04, 0.22, 0.26, leather, fab)
	vox(m, 1.42, 1.3, 0.45, 0.04, 0.22, 0.26, leather, fab)
	vox(m, 0, 1.42, 0.45, 2.86, 0.04, 0.26, leather, fab)
	-- hebilla en el lado derecho
	vox(m, 1.45, 1.1, -0.1, 0.05, 0.26, 0.2, BRASS, metal)
	vox(m, 1.46, 1.1, -0.1, 0.06, 0.14, 0.1, leather, fab)
	-- lámpara
	vox(m, 0, 1.1, -1.47, 0.62, 0.62, 0.06, BRASS, metal)
	vox(m, 0, 1.1, -1.63, 0.48, 0.48, 0.26, iron, metal)
	vox(m, 0, 1.38, -1.63, 0.2, 0.08, 0.16, iron, metal)
	vox(m, 0, 1.1, -1.77, 0.54, 0.54, 0.04, BRASS, metal)
	vox(m, 0, 1.1, -1.795, 0.32, 0.32, 0.03, rgb(255, 226, 170), Enum.Material.Neon)
end }

-- Fragmento del Silencio (lo que queda del Silencio): trozos de bruma gris
-- pegados a la cabeza que se están rompiendo, con luz cálida saliendo por
-- las grietas (Blink) y cubitos grises que se van soltando hacia arriba.
DECOS.fragmento = { float = false, blink = true, build = function(m)
	local g1, g2, g3 = rgb(128, 128, 132), rgb(108, 108, 114), rgb(150, 150, 154)
	local amber = rgb(214, 150, 70)
	-- trozos sobre la cabeza
	vox(m, -0.85, 1.62, -0.7, 0.9, 0.44, 1.0, g1)
	vox(m, 0.8, 1.56, 0.5, 1.0, 0.32, 1.1, g2)
	vox(m, -0.75, 1.53, 0.85, 0.8, 0.26, 0.7, g3)
	vox(m, 0.55, 1.72, -0.85, 0.6, 0.64, 0.7, g1)
	vox(m, -0.05, 1.5, 0.15, 0.5, 0.2, 0.5, g2)
	-- trozos que cuelgan por la cara y por el lado derecho
	vox(m, -0.55, 1.2, -1.47, 0.8, 0.6, 0.14, g3)
	vox(m, 1.47, 1.15, 0.2, 0.14, 0.5, 0.8, g2)
	-- grietas con luz
	vox(m, -0.25, 1.415, -0.6, 0.12, 0.03, 0.9, amber)
	vox(m, 0.1, 1.415, 0.75, 0.9, 0.03, 0.1, amber)
	vox(m, 0.55, 1.415, -0.3, 0.6, 0.03, 0.1, amber)
	local light = vox(m, -0.25, 1.43, -0.12, 0.16, 0.05, 0.16, rgb(255, 196, 120), Enum.Material.Neon)
	light.Name = "Blink"
	-- cubitos que se sueltan, cada vez más pequeños
	local bits = {
		{ 0.2, 2.2, -0.2, 0.2 }, { -0.5, 2.5, 0.3, 0.16 }, { 0.7, 2.75, 0.1, 0.13 },
		{ -0.1, 3.0, -0.5, 0.1 }, { 0.35, 3.25, 0.4, 0.08 },
	}
	for i = 1, #bits do
		local b = bits[i]
		vox(m, b[1], b[2], b[3], b[4], b[4], b[4], g3)
	end
end }

-- Altavoces (la Mesa Mayor): dos bafles de madera en las esquinas de
-- delante, mirando hacia donde va la línea, unidos por un cable.
DECOS.altavoces = { float = false, build = function(m)
	local wood, cone = rgb(70, 50, 40), rgb(84, 84, 90)
	local W, metal = Enum.Material.Wood, Enum.Material.Metal
	for s = -1, 1, 2 do
		local x = s * 0.95
		vox(m, x, 1.82, -0.95, 0.72, 0.84, 0.6, wood, W)
		vox(m, x, 1.72, -1.27, 0.5, 0.5, 0.04, INK)
		vox(m, x, 1.72, -1.29, 0.34, 0.34, 0.04, cone)
		vox(m, x, 1.72, -1.31, 0.12, 0.12, 0.04, INK)
		vox(m, x, 2.06, -1.27, 0.16, 0.16, 0.04, INK)
		vox(m, x, 2.06, -1.29, 0.08, 0.08, 0.03, BRASS, metal)
		vox(m, x, 2.28, -0.95, 0.12, 0.08, 0.12, BRASS, metal)
	end
	vox(m, 0, 1.43, -0.75, 1.18, 0.05, 0.05, INK)
end }

--------------------------------------------------------------------------------
-- FLOTA (1): un enjambre que da vueltas alrededor de la línea
--------------------------------------------------------------------------------

-- Luciérnagas (Bosque de Otoño): siete luciérnagas en corro que giran
-- despacio alrededor de la punta; una brilla y respira (Blink).
DECOS.luciernagas = { float = true, spin = 0.5, blink = true, build = function(m)
	local glowCol, bodyCol = rgb(226, 222, 160), rgb(60, 54, 50)
	local flies = {
		{ 0.95, 0.1, 0 }, { 0.535, -0.25, 0.66 }, { -0.225, 0.4, 0.974 }, { -0.809, -0.1, 0.394 },
		{ -0.899, 0.3, -0.438 }, { -0.191, -0.35, -0.828 }, { 0.598, 0.2, -0.738 },
	}
	for i = 1, #flies do
		local x, y, z = flies[i][1], flies[i][2], flies[i][3]
		if i == 1 then
			local bright = vox(m, x, y, z, 0.16, 0.14, 0.16, rgb(220, 230, 140), Enum.Material.Neon)
			bright.Name = "Blink"
		else
			vox(m, x, y, z, 0.14, 0.12, 0.14, glowCol)
		end
		vox(m, x, y + 0.1, z, 0.1, 0.08, 0.14, bodyCol)
	end
end }

--==============================================================================
-- PARTE 3 · 70 MÁS (pensados para la línea)
--==============================================================================

--------------------------------------------------------------------------------
-- SOMBREROS Y TOCADOS (17)
--------------------------------------------------------------------------------

-- Bombín (universo): ala estrecha con los lados levantados, copa redonda,
-- cinta granate y una florecita crema en un lado.
DECOS.bombin = { float = false, build = function(m)
	local felt, felt2, band = rgb(64, 56, 54), rgb(80, 70, 66), rgb(120, 44, 52)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.44, 0, 2.9, 0.08, 2.5, felt2, fab)
	vox(m, 0, 1.44, 0, 2.5, 0.08, 2.9, felt2, fab)
	vox(m, -1.4, 1.52, 0, 0.1, 0.12, 2.1, felt2, fab)
	vox(m, 1.4, 1.52, 0, 0.1, 0.12, 2.1, felt2, fab)
	vox(m, 0, 1.68, 0, 2.1, 0.4, 1.9, felt, fab)
	vox(m, 0, 1.68, 0, 1.9, 0.4, 2.1, felt, fab)
	vox(m, 0, 2.03, 0, 1.9, 0.3, 1.6, felt, fab)
	vox(m, 0, 2.03, 0, 1.6, 0.3, 1.9, felt, fab)
	vox(m, 0, 2.28, 0, 1.5, 0.2, 1.2, felt, fab)
	vox(m, 0, 2.28, 0, 1.2, 0.2, 1.5, felt, fab)
	vox(m, 0, 2.42, 0, 0.9, 0.08, 0.9, felt, fab)
	vox(m, 0, 1.58, 0, 2.14, 0.16, 1.94, band, fab)
	vox(m, 0, 1.58, 0, 1.94, 0.16, 2.14, band, fab)
	-- florecita en la cinta
	vox(m, -1.09, 1.6, -0.3, 0.06, 0.24, 0.24, CREAM, fab)
	vox(m, -1.1, 1.6, -0.3, 0.06, 0.14, 0.36, CREAM, fab)
	vox(m, -1.12, 1.6, -0.3, 0.04, 0.1, 0.1, BRASS, Enum.Material.Metal)
end }

-- Fedora de jazz (universo): ala ancha, copa con el pliegue en el centro,
-- cinta oscura y una pluma verde azulada metida en la cinta.
DECOS.fedora = { float = false, build = function(m)
	local felt, felt2, band, plume = rgb(150, 118, 84), rgb(132, 102, 72), rgb(52, 40, 34), rgb(70, 110, 110)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.44, 0, 3.0, 0.08, 2.6, felt2, fab)
	vox(m, 0, 1.44, 0, 2.6, 0.08, 3.0, felt2, fab)
	vox(m, 0, 1.78, 0.05, 2.0, 0.6, 1.8, felt, fab)
	vox(m, 0, 1.78, 0.05, 1.8, 0.6, 2.0, felt, fab)
	-- el pliegue: dos lomos con un surco en medio
	vox(m, -0.55, 2.14, 0.05, 0.86, 0.14, 1.7, felt, fab)
	vox(m, 0.55, 2.14, 0.05, 0.86, 0.14, 1.7, felt, fab)
	vox(m, 0, 1.58, 0.05, 2.04, 0.16, 1.84, band, fab)
	vox(m, 0, 1.58, 0.05, 1.84, 0.16, 2.04, band, fab)
	-- pluma
	local p = CFrame.new(1.04, 1.86, 0.4) * CFrame.Angles(0.4, 0, -0.3)
	piece(m, Vector3.new(0.08, 0.62, 0.04), p, plume, fab)
	piece(m, Vector3.new(0.06, 0.2, 0.03), p * CFrame.new(0, 0.38, 0), CREAM, fab)
end }

-- Sombrero de paja (Primavera): ala muy ancha, copa baja, cinta azul cielo
-- apagado con su lazo a un lado.
DECOS.sombreropaja = { float = false, build = function(m)
	local straw, straw2, ribbon = rgb(214, 186, 128), rgb(190, 160, 104), rgb(110, 140, 168)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.43, 0, 3.34, 0.06, 2.9, straw2, fab)
	vox(m, 0, 1.43, 0, 2.9, 0.06, 3.34, straw2, fab)
	vox(m, 0, 1.465, 0, 2.6, 0.02, 2.6, straw, fab)
	vox(m, 0, 1.71, 0, 2.0, 0.5, 1.7, straw, fab)
	vox(m, 0, 1.71, 0, 1.7, 0.5, 2.0, straw, fab)
	vox(m, 0, 1.99, 0, 1.5, 0.06, 1.5, straw2, fab)
	vox(m, 0, 1.56, 0, 2.04, 0.14, 1.74, ribbon, fab)
	vox(m, 0, 1.56, 0, 1.74, 0.14, 2.04, ribbon, fab)
	-- lazo a la izquierda
	vox(m, -1.04, 1.58, 0.2, 0.08, 0.16, 0.16, ribbon, fab)
	piece(m, Vector3.new(0.14, 0.03, 0.5), CFrame.new(-1.25, 1.475, 0.36) * CFrame.Angles(0, 0.5, 0), ribbon, fab)
	piece(m, Vector3.new(0.14, 0.03, 0.46), CFrame.new(-1.3, 1.475, 0.05) * CFrame.Angles(0, -0.4, 0), ribbon, fab)
end }

-- Sombrero vueltiao (Colombia): ala ancha y copa redonda tejidas en crema,
-- con franjas negras y su dibujo de cuadritos.
DECOS.vueltiao = { float = false, build = function(m)
	local cream, black = rgb(232, 222, 198), rgb(36, 32, 30)
	local fab = Enum.Material.Fabric
	-- ala: anillos alternos (cada uno, dos losas cruzadas)
	local rings = {
		{ 1.430, 3.3, 2.9, cream }, { 1.432, 3.0, 2.6, black }, { 1.434, 2.76, 2.36, cream },
		{ 1.436, 2.5, 2.1, black }, { 1.438, 2.3, 1.9, cream },
	}
	for i = 1, #rings do
		local y, a, b, c = rings[i][1], rings[i][2], rings[i][3], rings[i][4]
		local h = 0.06 + (i - 1) * 0.004
		vox(m, 0, y, 0, a, h, b, c, fab)
		vox(m, 0, y, 0, b, h, a, c, fab)
	end
	-- cuadritos negros sobre el anillo crema de fuera
	local dots = { { 0, -1.38 }, { 0, 1.38 }, { -1.38, 0 }, { 1.38, 0 }, { -0.7, -1.3 }, { 0.7, -1.3 }, { -1.3, 0.7 }, { 1.3, -0.7 } }
	for i = 1, #dots do
		vox(m, dots[i][1], 1.465, dots[i][2], 0.12, 0.01, 0.12, black, fab)
	end
	-- copa con dos franjas negras y su tapa con dibujo
	vox(m, 0, 1.81, 0, 1.7, 0.7, 1.5, cream, fab)
	vox(m, 0, 1.81, 0, 1.5, 0.7, 1.7, cream, fab)
	vox(m, 0, 1.62, 0, 1.72, 0.12, 1.52, black, fab)
	vox(m, 0, 1.62, 0, 1.52, 0.12, 1.72, black, fab)
	vox(m, 0, 1.94, 0, 1.72, 0.1, 1.52, black, fab)
	vox(m, 0, 1.94, 0, 1.52, 0.1, 1.72, black, fab)
	vox(m, 0, 2.19, 0, 1.3, 0.06, 1.3, cream, fab)
	vox(m, 0, 2.225, 0, 0.7, 0.01, 0.7, black, fab)
	vox(m, 0, 2.235, 0, 0.4, 0.015, 0.4, cream, fab)
end }

-- Sombrero del Grimorio (Bosque de Otoño): sombrero picudo índigo con la
-- punta doblada, cinta ámbar, una página que asoma y dos estrellitas.
DECOS.sombrerogrimorio = { float = false, build = function(m)
	local ind, ind2, amber = rgb(58, 52, 92), rgb(46, 42, 76), rgb(176, 132, 70)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.44, 0, 3.0, 0.08, 2.6, ind2, fab)
	vox(m, 0, 1.44, 0, 2.6, 0.08, 3.0, ind2, fab)
	local cone = {
		{ 0, 1.63, 0, 1.9 }, { 0, 1.93, 0, 1.6 }, { 0, 2.23, 0, 1.3 },
		{ 0, 2.52, 0.05, 1.0 }, { 0, 2.79, 0.12, 0.7 }, { 0.05, 3.04, 0.24, 0.46 },
	}
	for i = 1, #cone do
		local c = cone[i]
		vox(m, c[1], c[2], c[3], c[4], 0.3, c[4], ind, fab)
	end
	vox(m, 0.1, 3.24, 0.45, 0.34, 0.2, 0.4, ind, fab)
	vox(m, 0.18, 3.3, 0.7, 0.24, 0.16, 0.3, ind2, fab)
	vox(m, 0, 1.6, 0, 1.94, 0.16, 1.94, amber, fab)
	-- página que asoma de la cinta y su cinta marcapáginas
	vox(m, 0.98, 1.78, -0.2, 0.04, 0.5, 0.3, CREAM)
	vox(m, 0.99, 1.54, -0.02, 0.05, 0.14, 0.06, rgb(150, 28, 44), fab)
	-- estrellitas
	vox(m, -0.3, 2.3, -0.66, 0.12, 0.12, 0.04, BRASS, Enum.Material.Metal)
	piece(m, Vector3.new(0.12, 0.12, 0.04), CFrame.new(-0.3, 2.3, -0.665) * CFrame.Angles(0, 0, 0.785), BRASS, Enum.Material.Metal)
end }

-- Gorro de aviador (Órbita): gorro de cuero con orejeras forradas y gafas
-- de vuelo apoyadas en la frente.
DECOS.aviador = { float = false, build = function(m)
	local leather, fleece, metal = rgb(110, 74, 50), rgb(226, 214, 192), Enum.Material.Metal
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.55, 0.1, 2.86, 0.3, 2.6, leather, fab)
	vox(m, 0, 1.8, 0.1, 2.4, 0.2, 2.2, leather, fab)
	vox(m, 0, 1.96, 0.1, 1.6, 0.12, 1.4, leather, fab)
	vox(m, 0, 1.43, -1.22, 2.88, 0.08, 0.06, fleece, fab)
	-- orejeras con su borde de lana
	vox(m, -1.45, 1.05, 0, 0.06, 0.8, 1.0, leather, fab)
	vox(m, 1.45, 1.05, 0, 0.06, 0.8, 1.0, leather, fab)
	vox(m, -1.46, 0.67, 0, 0.08, 0.1, 1.0, fleece, fab)
	vox(m, 1.46, 0.67, 0, 0.08, 0.1, 1.0, fleece, fab)
	-- gafas
	for s = -1, 1, 2 do
		vox(m, s * 0.38, 1.96, -0.95, 0.6, 0.5, 0.18, BRASS, metal)
		local lens = vox(m, s * 0.38, 1.96, -1.05, 0.42, 0.34, 0.04, rgb(140, 170, 150), Enum.Material.Glass)
		lens.Transparency = 0.1
		vox(m, s * 1.22, 1.8, -0.15, 0.04, 0.1, 1.6, rgb(60, 44, 34), fab)
	end
	vox(m, 0, 1.96, -0.95, 0.2, 0.08, 0.08, BRASS, metal)
end }

-- Gorra de marinero (universo): gorra azul marino de copa plana, franja
-- blanca, pompón rojo apagado y un ancla de latón.
DECOS.marinero = { float = false, build = function(m)
	local navy, navy2, red = rgb(44, 54, 84), rgb(36, 44, 70), rgb(160, 60, 58)
	local fab, metal = Enum.Material.Fabric, Enum.Material.Metal
	vox(m, 0, 1.5, 0, 2.4, 0.2, 2.4, navy2, fab)
	vox(m, 0, 1.52, 0, 2.42, 0.06, 2.42, CREAM, fab)
	vox(m, 0, 1.68, 0, 2.8, 0.16, 2.5, navy, fab)
	vox(m, 0, 1.68, 0, 2.5, 0.16, 2.8, navy, fab)
	vox(m, 0, 1.79, 0, 2.2, 0.06, 2.2, navy, fab)
	vox(m, 0, 1.94, 0, 0.36, 0.24, 0.36, red, fab)
	vox(m, 0, 1.94, 0, 0.46, 0.16, 0.24, red, fab)
	vox(m, 0, 1.94, 0, 0.24, 0.16, 0.46, red, fab)
	-- ancla
	vox(m, 0, 1.5, -1.215, 0.05, 0.16, 0.02, BRASS, metal)
	vox(m, 0, 1.56, -1.215, 0.14, 0.03, 0.02, BRASS, metal)
	vox(m, 0, 1.44, -1.215, 0.16, 0.03, 0.02, BRASS, metal)
end }

-- Gorra (universo): gorra de visera verde azulado, con costuras, botón
-- arriba y un parche con una nota en la frente.
DECOS.gorra = { float = false, build = function(m)
	local cap, cap2, seam = rgb(66, 104, 108), rgb(56, 88, 92), rgb(48, 76, 80)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.65, 0.1, 2.6, 0.5, 2.4, cap, fab)
	vox(m, 0, 1.65, 0.1, 2.3, 0.5, 2.7, cap, fab)
	vox(m, 0, 1.97, 0.1, 1.8, 0.14, 1.8, cap, fab)
	vox(m, 0, 2.08, 0.1, 0.2, 0.08, 0.2, cap2, fab)
	vox(m, 0, 1.46, -1.5, 2.1, 0.06, 0.8, cap2, fab)
	vox(m, 0, 1.43, -1.45, 2.0, 0.02, 0.7, rgb(40, 60, 62), fab)
	vox(m, -0.5, 2.05, 0.1, 0.03, 0.02, 1.7, seam, fab)
	vox(m, 0.5, 2.05, 0.1, 0.03, 0.02, 1.7, seam, fab)
	-- parche con una nota
	vox(m, 0, 1.7, -1.255, 0.44, 0.36, 0.02, CREAM, fab)
	vox(m, -0.04, 1.62, -1.27, 0.12, 0.09, 0.02, INK)
	vox(m, 0.02, 1.72, -1.27, 0.03, 0.2, 0.02, INK)
end }

-- Gorro de fiesta (universo): cono de rayas mostaza y verde azulado, un
-- poco a un lado, con pompón y confeti alrededor.
DECOS.gorrofiesta = { float = false, build = function(m)
	local a, b = rgb(206, 170, 88), rgb(96, 140, 142)
	local fab = Enum.Material.Fabric
	local cone = { 1.4, 1.16, 0.94, 0.74, 0.56, 0.4, 0.26 }
	for i = 1, #cone do
		local c = a
		if i % 2 == 0 then
			c = b
		end
		vox(m, 0.35, 1.52 + (i - 1) * 0.24, 0.1, cone[i], 0.24, cone[i], c, fab)
	end
	vox(m, 0.35, 3.2, 0.1, 0.36, 0.24, 0.36, CREAM, fab)
	vox(m, 0.35, 3.2, 0.1, 0.46, 0.16, 0.24, CREAM, fab)
	vox(m, 0.35, 3.2, 0.1, 0.24, 0.16, 0.46, CREAM, fab)
	-- confeti
	vox(m, -0.8, 1.41, -0.6, 0.12, 0.02, 0.12, rgb(196, 124, 120))
	vox(m, -0.5, 1.41, 0.8, 0.12, 0.02, 0.12, b)
	vox(m, 1.1, 1.41, -0.9, 0.12, 0.02, 0.12, a)
	vox(m, -1.1, 1.41, 0.2, 0.12, 0.02, 0.12, rgb(160, 140, 200))
end }

-- Casco del norte (Invierno): casco de hierro con nasal y remaches, y dos
-- cuernos color hueso que suben y se curvan hacia dentro.
DECOS.cascovikingo = { float = false, build = function(m)
	local iron, iron2, horn = rgb(86, 84, 90), rgb(66, 64, 70), rgb(214, 200, 170)
	local metal = Enum.Material.Metal
	vox(m, 0, 1.5, 0, 2.9, 0.2, 2.9, iron2, metal)
	vox(m, 0, 1.8, 0, 2.6, 0.4, 2.2, iron, metal)
	vox(m, 0, 1.8, 0, 2.2, 0.4, 2.6, iron, metal)
	vox(m, 0, 2.15, 0, 2.0, 0.3, 1.6, iron, metal)
	vox(m, 0, 2.15, 0, 1.6, 0.3, 2.0, iron, metal)
	vox(m, 0, 2.4, 0, 1.2, 0.2, 1.2, iron, metal)
	vox(m, 0, 2.3, 0, 0.2, 0.3, 2.0, iron2, metal)
	-- nasal (baja por la cara)
	vox(m, 0, 1.25, -1.43, 0.2, 0.6, 0.06, iron2, metal)
	-- cuernos
	local hornParts = { { 1.25, 1.85, 0.42, 0.32, 0.4 }, { 1.5, 2.06, 0.32, 0.3, 0.32 }, { 1.55, 2.35, 0.26, 0.32, 0.26 }, { 1.53, 2.65, 0.2, 0.3, 0.2 }, { 1.44, 2.9, 0.14, 0.22, 0.14 } }
	for s = -1, 1, 2 do
		for i = 1, #hornParts do
			local h = hornParts[i]
			vox(m, s * h[1], h[2], 0, h[3], h[4], h[5], horn)
		end
	end
	-- remaches
	vox(m, -0.7, 1.5, -1.46, 0.1, 0.1, 0.04, BRASS, metal)
	vox(m, 0.7, 1.5, -1.46, 0.1, 0.1, 0.04, BRASS, metal)
	vox(m, -1.46, 1.5, -0.6, 0.04, 0.1, 0.1, BRASS, metal)
	vox(m, 1.46, 1.5, -0.6, 0.04, 0.1, 0.1, BRASS, metal)
end }

-- Casco de obra (Desierto, el del Abuelo Obrero): casco ocre con visera,
-- tres nervios, una pegatina y su palustre apoyado en el ala.
DECOS.cascoobra = { float = false, build = function(m)
	local hat, hat2, steel = rgb(206, 168, 64), rgb(182, 146, 52), rgb(170, 170, 176)
	vox(m, 0, 1.44, 0, 2.9, 0.08, 2.7, hat2)
	vox(m, 0, 1.44, 0, 2.6, 0.08, 3.0, hat2)
	vox(m, 0, 1.46, -1.5, 2.2, 0.06, 0.5, hat2)
	vox(m, 0, 1.69, 0, 2.5, 0.42, 2.3, hat)
	vox(m, 0, 1.69, 0, 2.2, 0.42, 2.6, hat)
	vox(m, 0, 2.04, 0, 2.0, 0.3, 1.8, hat)
	vox(m, 0, 2.04, 0, 1.8, 0.3, 2.0, hat)
	vox(m, 0, 2.24, 0, 1.3, 0.14, 1.2, hat)
	vox(m, 0, 2.3, 0, 0.24, 0.12, 2.0, hat2)
	vox(m, -0.45, 2.22, 0, 0.14, 0.1, 1.9, hat2)
	vox(m, 0.45, 2.22, 0, 0.14, 0.1, 1.9, hat2)
	vox(m, 0.5, 1.75, -1.31, 0.3, 0.2, 0.02, CREAM)
	-- palustre
	piece(m, Vector3.new(0.3, 0.03, 0.46), CFrame.new(1.2, 1.5, 0.55) * CFrame.Angles(0, 0.4, 0), steel, Enum.Material.Metal)
	piece(m, Vector3.new(0.08, 0.08, 0.3), CFrame.new(1.08, 1.53, 0.9) * CFrame.Angles(0, 0.4, 0), rgb(110, 72, 48), Enum.Material.Wood)
end }

-- Tiara de hielo (Invierno): una diadema de plata que cruza la cabeza y siete
-- cristales de hielo, el del centro más alto, con una gema de cristal.
DECOS.tiarahielo = { float = false, build = function(m)
	local silver, ice, ice2 = rgb(200, 206, 216), rgb(200, 224, 236), rgb(226, 240, 246)
	local metal = Enum.Material.Metal
	vox(m, 0, 1.45, -0.9, 2.84, 0.1, 0.16, silver, metal)
	vox(m, -1.43, 1.3, -0.9, 0.06, 0.3, 0.16, silver, metal)
	vox(m, 1.43, 1.3, -0.9, 0.06, 0.3, 0.16, silver, metal)
	local shards = { { -1.0, 0.3 }, { -0.66, 0.5 }, { -0.33, 0.42 }, { 0, 0.82 }, { 0.33, 0.42 }, { 0.66, 0.5 }, { 1.0, 0.3 } }
	for i = 1, #shards do
		local x, h = shards[i][1], shards[i][2]
		vox(m, x, 1.5 + h / 2, -0.9, 0.2, h, 0.16, ice)
		vox(m, x, 1.5 + h + 0.08, -0.9, 0.12, 0.16, 0.1, ice2)
	end
	local gem = piece(m, Vector3.new(0.18, 0.18, 0.06), CFrame.new(0, 1.72, -0.99) * CFrame.Angles(0, 0, 0.785), rgb(150, 196, 220), Enum.Material.Glass)
	gem.Transparency = 0.1
end }

-- Corona de laurel (universo): dos ramas de hojas doradas que rodean la
-- cabeza por los lados y se juntan delante.
DECOS.laurel = { float = false, build = function(m)
	local gold, gold2, metal = BRASS, rgb(170, 128, 58), Enum.Material.Metal
	-- tallos
	vox(m, -1.3, 1.44, 0, 0.06, 0.06, 2.4, gold2, metal)
	vox(m, 1.3, 1.44, 0, 0.06, 0.06, 2.4, gold2, metal)
	vox(m, -0.7, 1.44, -1.3, 1.2, 0.06, 0.06, gold2, metal)
	vox(m, 0.7, 1.44, -1.3, 1.2, 0.06, 0.06, gold2, metal)
	-- hojas: { x, z, giro } a lo largo de cada rama (izquierda; la derecha es espejo)
	local leaves = {
		{ -1.3, 1.0, 0 }, { -1.3, 0.55, 0 }, { -1.3, 0.1, 0 }, { -1.3, -0.35, 0 }, { -1.3, -0.8, 0 },
		{ -1.05, -1.3, 1.571 }, { -0.65, -1.3, 1.571 }, { -0.25, -1.3, 1.571 },
	}
	for s = -1, 1, 2 do
		for i = 1, #leaves do
			local x, z, ry = s * leaves[i][1], leaves[i][2], leaves[i][3] * s
			local c = gold
			if i % 2 == 0 then
				c = gold2
			end
			local base = CFrame.new(x, 1.5, z) * CFrame.Angles(0, ry, 0)
			piece(m, Vector3.new(0.22, 0.05, 0.44), base * CFrame.new(-0.12, 0, -0.08) * CFrame.Angles(0.35, 0.5, 0), c, metal)
			piece(m, Vector3.new(0.22, 0.05, 0.44), base * CFrame.new(0.12, 0, -0.08) * CFrame.Angles(0.35, -0.5, 0), c, metal)
		end
	end
	-- dos bayas donde se juntan
	vox(m, -0.06, 1.5, -1.36, 0.1, 0.1, 0.1, rgb(150, 70, 60))
	vox(m, 0.08, 1.52, -1.32, 0.1, 0.1, 0.1, rgb(150, 70, 60))
end }

-- Corona de sol (universo): un aro dorado en el borde de la cabeza con rayos
-- que se abren hacia fuera (delante y a los lados) y un sol en la frente.
DECOS.coronasol = { float = false, build = function(m)
	local amber, metal = rgb(214, 150, 70), Enum.Material.Metal
	vox(m, 0, 1.47, -1.3, 2.8, 0.14, 0.2, BRASS, metal)
	vox(m, 0, 1.47, 1.3, 2.8, 0.14, 0.2, BRASS, metal)
	vox(m, -1.3, 1.47, 0, 0.2, 0.14, 2.4, BRASS, metal)
	vox(m, 1.3, 1.47, 0, 0.2, 0.14, 2.4, BRASS, metal)
	-- rayos delante: { x, largo }
	local front = { { -1.1, 0.5 }, { -0.55, 0.8 }, { 0, 1.0 }, { 0.55, 0.8 }, { 1.1, 0.5 } }
	for i = 1, #front do
		local x, h = front[i][1], front[i][2]
		piece(m, Vector3.new(0.14, h, 0.08), CFrame.new(x, 1.54 + h / 2 * 0.94, -1.3 - h / 2 * 0.34) * CFrame.Angles(-0.35, 0, 0), BRASS, metal)
	end
	-- rayos a los lados: { z, largo }
	local side = { { -0.55, 0.7 }, { 0, 0.55 }, { 0.55, 0.7 } }
	for s = -1, 1, 2 do
		for i = 1, #side do
			local z, h = side[i][1], side[i][2]
			piece(m, Vector3.new(0.08, h, 0.14), CFrame.new(s * (1.3 + h / 2 * 0.34), 1.54 + h / 2 * 0.94, z) * CFrame.Angles(0, 0, -0.35 * s), BRASS, metal)
		end
	end
	-- sol en la frente
	vox(m, 0, 1.47, -1.42, 0.4, 0.4, 0.06, amber)
	vox(m, 0, 1.47, -1.46, 0.24, 0.24, 0.04, BRASS, metal)
end }

-- Cofia de enfermería (universo, por el creador): cofia blanca almidonada
-- con sus pliegues, una franja azul y dos horquillas. Sin cruz.
DECOS.cofia = { float = false, build = function(m)
	local white, stripe, pin = rgb(240, 238, 232), rgb(60, 70, 110), rgb(196, 200, 206)
	local fab = Enum.Material.Fabric
	-- base, banda delantera levantada con su franja, parte de arriba y pliegue de atrás
	vox(m, 0, 1.57, -0.2, 2.2, 0.34, 1.3, white, fab)
	local band = CFrame.new(0, 1.84, -0.9) * CFrame.Angles(0.3, 0, 0)
	piece(m, Vector3.new(2.4, 0.62, 0.12), band, white, fab)
	piece(m, Vector3.new(2.4, 0.08, 0.02), band * CFrame.new(0, 0.18, -0.07), stripe, fab)
	vox(m, 0, 1.78, -0.15, 2.0, 0.08, 1.2, white, fab)
	piece(m, Vector3.new(2.0, 0.4, 0.1), CFrame.new(0, 1.62, 0.48) * CFrame.Angles(-0.2, 0, 0), white, fab)
	-- alas de los lados
	piece(m, Vector3.new(0.1, 0.42, 1.2), CFrame.new(-1.16, 1.62, -0.2) * CFrame.Angles(0, 0, 0.25), white, fab)
	piece(m, Vector3.new(0.1, 0.42, 1.2), CFrame.new(1.16, 1.62, -0.2) * CFrame.Angles(0, 0, -0.25), white, fab)
	-- horquillas
	vox(m, -0.95, 1.44, 0.3, 0.06, 0.04, 0.4, pin, Enum.Material.Metal)
	vox(m, 0.95, 1.44, 0.3, 0.06, 0.04, 0.4, pin, Enum.Material.Metal)
end }

-- Pañoleta rosada (el Campamento, la de Morita): pañoleta atada sobre la
-- cabeza, con lunares crema, el nudo y las dos puntas en el lado derecho.
DECOS.panoleta = { float = false, build = function(m)
	local pink, pink2 = rgb(214, 156, 170), rgb(190, 132, 148)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.43, -0.1, 2.84, 0.06, 2.6, pink, fab)
	vox(m, 0, 1.33, -1.42, 2.84, 0.18, 0.04, pink, fab)
	vox(m, -1.42, 1.33, -0.1, 0.04, 0.18, 2.6, pink, fab)
	vox(m, 1.42, 1.33, -0.3, 0.04, 0.18, 2.2, pink, fab)
	vox(m, 1.5, 1.3, 0.3, 0.18, 0.24, 0.3, pink2, fab)
	piece(m, Vector3.new(0.04, 0.5, 0.18), CFrame.new(1.46, 1.0, 0.18) * CFrame.Angles(0.3, 0, 0), pink, fab)
	piece(m, Vector3.new(0.04, 0.44, 0.18), CFrame.new(1.46, 1.03, 0.45) * CFrame.Angles(-0.3, 0, 0), pink2, fab)
	-- lunares
	local dots = { { -0.9, -0.8 }, { -0.2, -0.3 }, { 0.6, -0.9 }, { 0.9, 0.2 }, { -0.7, 0.5 }, { 0.2, 0.7 } }
	for i = 1, #dots do
		vox(m, dots[i][1], 1.465, dots[i][2], 0.12, 0.01, 0.12, CREAM, fab)
	end
end }

-- Moño rosado (el Campamento, como los de Morita): un moño grande de raso
-- sobre la cabeza, con sus dos puntas y una perlita en el centro.
DECOS.monorosado = { float = false, build = function(m)
	local pink, pink2 = rgb(214, 156, 170), rgb(186, 120, 140)
	local fab = Enum.Material.Fabric
	vox(m, 0.6, 1.66, -0.5, 0.3, 0.3, 0.3, pink2, fab)
	piece(m, Vector3.new(0.7, 0.42, 0.24), CFrame.new(0.15, 1.76, -0.5) * CFrame.Angles(0, 0, -0.3), pink, fab)
	piece(m, Vector3.new(0.7, 0.42, 0.24), CFrame.new(1.05, 1.76, -0.5) * CFrame.Angles(0, 0, 0.3), pink, fab)
	piece(m, Vector3.new(0.36, 0.2, 0.26), CFrame.new(0.2, 1.76, -0.5) * CFrame.Angles(0, 0, -0.3), pink2, fab)
	piece(m, Vector3.new(0.36, 0.2, 0.26), CFrame.new(1.0, 1.76, -0.5) * CFrame.Angles(0, 0, 0.3), pink2, fab)
	piece(m, Vector3.new(0.18, 0.04, 0.6), CFrame.new(0.45, 1.42, -0.05) * CFrame.Angles(0, 0.3, 0), pink, fab)
	piece(m, Vector3.new(0.18, 0.04, 0.6), CFrame.new(0.8, 1.42, -0.05) * CFrame.Angles(0, -0.3, 0), pink, fab)
	vox(m, 0.6, 1.68, -0.67, 0.1, 0.1, 0.06, CREAM)
end }

--------------------------------------------------------------------------------
-- CARA Y CUELLO (10): en la cara de delante y los lados, nunca detrás
--------------------------------------------------------------------------------

-- Monóculo (universo): aro de latón en el ojo derecho, cristal y una
-- cadenita que baja hasta el lado.
DECOS.monoculo = { float = false, build = function(m)
	local metal = Enum.Material.Metal
	local z = -1.45
	vox(m, 0.55, 0.55, z, 0.56, 0.08, 0.06, BRASS, metal)
	vox(m, 0.55, 0.05, z, 0.56, 0.08, 0.06, BRASS, metal)
	vox(m, 0.31, 0.3, z, 0.08, 0.46, 0.06, BRASS, metal)
	vox(m, 0.79, 0.3, z, 0.08, 0.46, 0.06, BRASS, metal)
	local lens = vox(m, 0.55, 0.3, -1.43, 0.42, 0.42, 0.02, rgb(200, 214, 220), Enum.Material.Glass)
	lens.Transparency = 0.1
	-- cadenita
	local chain = { { 0.85, 0.0 }, { 0.92, -0.16 }, { 1.0, -0.3 }, { 1.1, -0.42 }, { 1.2, -0.5 }, { 1.3, -0.55 } }
	for i = 1, #chain do
		vox(m, chain[i][1], chain[i][2], -1.44, 0.06, 0.06, 0.04, BRASS, metal)
	end
	vox(m, 1.43, -0.55, -1.3, 0.06, 0.12, 0.16, BRASS, metal)
end }

-- Bigote de director (universo): bigote de manubrio castaño con las puntas
-- enroscadas hacia arriba, en el centro de la cara.
DECOS.bigote = { float = false, build = function(m)
	local hair, hair2 = rgb(70, 50, 40), rgb(88, 64, 50)
	local z = -1.46
	vox(m, 0, -0.2, z, 0.5, 0.18, 0.1, hair)
	for s = -1, 1, 2 do
		vox(m, s * 0.42, -0.24, z, 0.42, 0.22, 0.1, hair)
		vox(m, s * 0.78, -0.2, z, 0.36, 0.18, 0.1, hair2)
		vox(m, s * 1.02, -0.08, z, 0.2, 0.16, 0.1, hair2)
		vox(m, s * 1.08, 0.08, z, 0.12, 0.14, 0.1, hair)
	end
end }

-- Barba de sabio (Invierno, como el Oso Polar): cejas pobladas, bigote y una
-- barba blanca larga que baja por la cara sin tocar el suelo.
DECOS.barba = { float = false, build = function(m)
	local white, grey = rgb(232, 230, 224), rgb(196, 194, 190)
	local fab = Enum.Material.Fabric
	local layers = { { -0.1, 2.2 }, { -0.4, 2.0 }, { -0.7, 1.6 }, { -1.0, 1.1 } }
	for i = 1, #layers do
		vox(m, 0, layers[i][1], -1.46, layers[i][2], 0.3, 0.1, white, fab)
	end
	vox(m, 0, -1.2, -1.46, 0.5, 0.2, 0.1, white, fab)
	vox(m, 0, 0.08, -1.48, 1.4, 0.16, 0.12, white, fab)
	-- mechones
	vox(m, -0.6, -0.4, -1.52, 0.04, 0.5, 0.02, grey, fab)
	vox(m, -0.2, -0.6, -1.52, 0.04, 0.6, 0.02, grey, fab)
	vox(m, 0.25, -0.55, -1.52, 0.04, 0.6, 0.02, grey, fab)
	vox(m, 0.65, -0.35, -1.52, 0.04, 0.4, 0.02, grey, fab)
	-- cejas
	vox(m, -0.55, 0.62, -1.46, 0.5, 0.14, 0.08, white, fab)
	vox(m, 0.55, 0.62, -1.46, 0.5, 0.14, 0.08, white, fab)
end }

-- Corbata (universo): corbata granate con rayas de latón, nudo y cuello de
-- camisa, en la cara de delante.
DECOS.corbata = { float = false, build = function(m)
	local wine, wine2 = rgb(120, 40, 52), rgb(100, 32, 44)
	local fab = Enum.Material.Fabric
	vox(m, 0, -0.25, -1.48, 0.3, 0.28, 0.12, wine2, fab)
	vox(m, 0, -0.65, -1.46, 0.36, 0.52, 0.08, wine, fab)
	vox(m, 0, -1.02, -1.46, 0.42, 0.3, 0.08, wine, fab)
	piece(m, Vector3.new(0.3, 0.3, 0.08), CFrame.new(0, -1.17, -1.46) * CFrame.Angles(0, 0, 0.785), wine, fab)
	for i = 0, 2 do
		piece(m, Vector3.new(0.44, 0.04, 0.02), CFrame.new(0, -0.55 - i * 0.24, -1.505) * CFrame.Angles(0, 0, 0.6), BRASS, Enum.Material.Metal)
	end
	piece(m, Vector3.new(0.6, 0.2, 0.04), CFrame.new(-0.36, -0.08, -1.43) * CFrame.Angles(0, 0, 0.5), CREAM, fab)
	piece(m, Vector3.new(0.6, 0.2, 0.04), CFrame.new(0.36, -0.08, -1.43) * CFrame.Angles(0, 0, -0.5), CREAM, fab)
end }

-- Collar de perlas (el Campamento, para el baile): una vuelta de perlas que
-- cuelga en la cara de delante y sigue por los dos lados, con un colgante.
DECOS.collarperlas = { float = false, build = function(m)
	local pearl, ball = rgb(236, 228, 214), Enum.PartType.Ball
	local front = {
		{ -1.2, 0.6 }, { -1.0, 0.233 }, { -0.8, -0.067 }, { -0.6, -0.3 }, { -0.4, -0.467 }, { -0.2, -0.567 }, { 0.0, -0.6 },
		{ 0.2, -0.567 }, { 0.4, -0.467 }, { 0.6, -0.3 }, { 0.8, -0.067 }, { 1.0, 0.233 }, { 1.2, 0.6 },
	}
	for i = 1, #front do
		piece(m, Vector3.new(0.16, 0.16, 0.16), CFrame.new(front[i][1], front[i][2], -1.48), pearl, Enum.Material.SmoothPlastic, ball)
	end
	local side = { -1.2, -0.85, -0.5, -0.15 }
	for s = -1, 1, 2 do
		for i = 1, #side do
			piece(m, Vector3.new(0.16, 0.16, 0.16), CFrame.new(s * 1.48, 0.6, side[i]), pearl, Enum.Material.SmoothPlastic, ball)
		end
	end
	-- colgante
	vox(m, 0, -0.76, -1.47, 0.06, 0.12, 0.04, BRASS, Enum.Material.Metal)
	piece(m, Vector3.new(0.24, 0.24, 0.24), CFrame.new(0, -0.94, -1.5), pearl, Enum.Material.SmoothPlastic, ball)
end }

-- Medalla de oro (universo): cinta verde azulada con franja crema que sale
-- de la cabeza y una medalla de latón con una nota grabada.
DECOS.medalla = { float = false, build = function(m)
	local ribbon, gold2, metal = rgb(58, 96, 104), rgb(170, 128, 58), Enum.Material.Metal
	local fab = Enum.Material.Fabric
	vox(m, -0.6, 1.42, -1.2, 0.3, 0.04, 0.4, ribbon, fab)
	vox(m, 0.6, 1.42, -1.2, 0.3, 0.04, 0.4, ribbon, fab)
	piece(m, Vector3.new(0.3, 1.25, 0.04), CFrame.new(-0.32, 0.45, -1.43) * CFrame.Angles(0, 0, 0.48), ribbon, fab)
	piece(m, Vector3.new(0.3, 1.25, 0.04), CFrame.new(0.32, 0.45, -1.43) * CFrame.Angles(0, 0, -0.48), ribbon, fab)
	piece(m, Vector3.new(0.08, 1.25, 0.02), CFrame.new(-0.32, 0.45, -1.46) * CFrame.Angles(0, 0, 0.48), CREAM, fab)
	piece(m, Vector3.new(0.08, 1.25, 0.02), CFrame.new(0.32, 0.45, -1.46) * CFrame.Angles(0, 0, -0.48), CREAM, fab)
	vox(m, 0, -0.12, -1.46, 0.14, 0.1, 0.04, BRASS, metal)
	vox(m, 0, -0.45, -1.47, 0.6, 0.5, 0.06, BRASS, metal)
	vox(m, 0, -0.45, -1.47, 0.5, 0.6, 0.06, BRASS, metal)
	vox(m, 0, -0.45, -1.505, 0.36, 0.36, 0.02, gold2, metal)
	vox(m, -0.03, -0.53, -1.52, 0.1, 0.08, 0.01, BRASS, metal)
	vox(m, 0.02, -0.43, -1.52, 0.03, 0.2, 0.01, BRASS, metal)
end }

-- Estetoscopio (universo, por el creador; para escuchar el Pulso): tubo
-- oscuro que cuelga por encima de la cabeza y baja por la cara, con la
-- campana plateada a un lado y las olivas al otro.
DECOS.estetoscopio = { float = false, build = function(m)
	local tube, silver, metal = rgb(40, 46, 66), rgb(196, 200, 206), Enum.Material.Metal
	-- por encima de la cabeza
	vox(m, -0.9, 1.43, -0.4, 0.07, 0.06, 2.0, tube)
	vox(m, 0.9, 1.43, -0.4, 0.07, 0.06, 2.0, tube)
	vox(m, 0, 1.43, 0.6, 1.87, 0.06, 0.07, tube)
	-- bajando por la cara
	vox(m, -0.9, 0.82, -1.43, 0.07, 1.24, 0.06, tube)
	vox(m, 0.9, 1.0, -1.43, 0.07, 0.88, 0.06, tube)
	-- campana (lado izquierdo)
	vox(m, -0.78, 0.18, -1.44, 0.08, 0.1, 0.06, silver, metal)
	vox(m, -0.75, -0.05, -1.47, 0.5, 0.42, 0.08, silver, metal)
	vox(m, -0.75, -0.05, -1.47, 0.42, 0.5, 0.08, silver, metal)
	vox(m, -0.75, -0.05, -1.515, 0.32, 0.32, 0.02, rgb(150, 154, 160), metal)
	-- olivas (lado derecho)
	piece(m, Vector3.new(0.05, 0.4, 0.05), CFrame.new(0.82, 0.4, -1.45) * CFrame.Angles(0, 0, -0.35), silver, metal)
	piece(m, Vector3.new(0.05, 0.4, 0.05), CFrame.new(1.0, 0.4, -1.45) * CFrame.Angles(0, 0, 0.35), silver, metal)
	vox(m, 0.74, 0.2, -1.46, 0.1, 0.1, 0.08, INK)
	vox(m, 1.08, 0.2, -1.46, 0.1, 0.1, 0.08, INK)
end }

-- Bufanda (Invierno): bufanda de punto granate con dos rayas crema que
-- abraza la parte de arriba (delante y lados), con el nudo y las dos puntas
-- cayendo a la derecha.
DECOS.bufanda = { float = false, build = function(m)
	local wool, wool2 = rgb(140, 60, 64), rgb(118, 48, 54)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.15, -1.45, 2.9, 0.5, 0.1, wool, fab)
	vox(m, -1.45, 1.15, -0.15, 0.1, 0.5, 2.6, wool, fab)
	vox(m, 1.45, 1.15, -0.15, 0.1, 0.5, 2.6, wool, fab)
	for i = 0, 1 do
		local y = 1.02 + i * 0.26
		vox(m, 0, y, -1.505, 2.92, 0.06, 0.02, CREAM, fab)
		vox(m, -1.505, y, -0.15, 0.02, 0.06, 2.62, CREAM, fab)
		vox(m, 1.505, y, -0.15, 0.02, 0.06, 2.62, CREAM, fab)
	end
	vox(m, 1.25, 1.0, -1.55, 0.4, 0.4, 0.3, wool2, fab)
	piece(m, Vector3.new(0.34, 0.9, 0.08), CFrame.new(1.2, 0.35, -1.56) * CFrame.Angles(0, 0, -0.1), wool, fab)
	vox(m, 1.52, 0.4, -1.1, 0.08, 0.8, 0.34, wool2, fab)
	piece(m, Vector3.new(0.34, 0.1, 0.08), CFrame.new(1.25, -0.13, -1.56) * CFrame.Angles(0, 0, -0.1), CREAM, fab)
	vox(m, 1.52, -0.05, -1.1, 0.08, 0.1, 0.34, CREAM, fab)
end }

-- Orejas de cocker (el Campamento, como las de Morita): orejas largas,
-- cobrizas y crespas que caen por los dos lados, con un moñito rosado.
DECOS.orejascocker = { float = false, build = function(m)
	local copper, copper2, dark, pink = rgb(150, 82, 46), rgb(176, 104, 62), rgb(118, 62, 36), rgb(214, 156, 170)
	local fab = Enum.Material.Fabric
	for s = -1, 1, 2 do
		local x = s * 1.46
		vox(m, s * 1.2, 1.46, -0.3, 0.3, 0.12, 0.6, copper, fab)
		vox(m, x, 1.2, -0.3, 0.12, 0.4, 0.7, copper, fab)
		vox(m, x, 0.78, -0.3, 0.14, 0.5, 0.86, copper, fab)
		vox(m, x, 0.3, -0.3, 0.14, 0.5, 0.8, copper2, fab)
		vox(m, x, -0.08, -0.3, 0.12, 0.3, 0.6, copper, fab)
		-- rizos
		local curls = { { 1.0, -0.55 }, { 0.7, -0.05 }, { 0.45, -0.6 }, { 0.15, -0.1 }, { -0.05, -0.45 } }
		for i = 1, #curls do
			vox(m, s * 1.55, curls[i][1], curls[i][2], 0.06, 0.14, 0.14, dark, fab)
		end
		-- moñito
		vox(m, s * 1.25, 1.56, -0.3, 0.12, 0.12, 0.12, pink, fab)
		vox(m, s * 1.25, 1.56, -0.3, 0.1, 0.1, 0.34, pink, fab)
	end
end }

-- Línea de pulso (el Núcleo, el Pulso): una pantallita en la cara con el
-- trazo de un latido y un punto de luz que respira al final (Blink).
DECOS.lineapulso = { float = false, blink = true, build = function(m)
	local screen, frame, trace = rgb(30, 36, 44), rgb(70, 76, 84), rgb(120, 190, 160)
	local metal = Enum.Material.Metal
	vox(m, 0, 0.3, -1.43, 2.4, 1.4, 0.04, screen)
	vox(m, 0, 1.03, -1.44, 2.5, 0.06, 0.06, frame, metal)
	vox(m, 0, -0.43, -1.44, 2.5, 0.06, 0.06, frame, metal)
	vox(m, -1.22, 0.3, -1.44, 0.06, 1.5, 0.06, frame, metal)
	vox(m, 1.22, 0.3, -1.44, 0.06, 1.5, 0.06, frame, metal)
	-- el trazo: plano, subida, bajada, vuelta, ondita y plano
	local z = -1.46
	vox(m, -0.78, 0.2, z, 0.7, 0.05, 0.02, trace)
	piece(m, Vector3.new(0.05, 0.6, 0.02), CFrame.new(-0.36, 0.48, z) * CFrame.Angles(0, 0, -0.27), trace)
	piece(m, Vector3.new(0.05, 0.98, 0.02), CFrame.new(-0.2, 0.28, z) * CFrame.Angles(0, 0, 0.16), trace)
	piece(m, Vector3.new(0.05, 0.4, 0.02), CFrame.new(-0.05, -0.03, z) * CFrame.Angles(0, 0, -0.5), trace)
	vox(m, 0.2, 0.2, z, 0.3, 0.05, 0.02, trace)
	piece(m, Vector3.new(0.24, 0.05, 0.02), CFrame.new(0.43, 0.26, z) * CFrame.Angles(0, 0, 0.5), trace)
	piece(m, Vector3.new(0.24, 0.05, 0.02), CFrame.new(0.63, 0.26, z) * CFrame.Angles(0, 0, -0.5), trace)
	vox(m, 0.9, 0.2, z, 0.3, 0.05, 0.02, trace)
	local dot = vox(m, 1.07, 0.2, -1.465, 0.1, 0.1, 0.02, rgb(170, 236, 200), Enum.Material.Neon)
	dot.Name = "Blink"
end }

--------------------------------------------------------------------------------
-- COMPAÑEROS (8): animalitos que viajan sobre la línea
--------------------------------------------------------------------------------

-- Caracol (Selva): un caracol que avanza sobre la cabeza, con su concha en
-- espiral, los ojos en las antenas y un rastro brillante detrás.
DECOS.caracol = { float = false, build = function(m)
	local body, shell, spiral = rgb(196, 170, 130), rgb(176, 110, 70), rgb(130, 76, 48)
	vox(m, 0.3, 1.5, -0.1, 0.5, 0.2, 1.4, body)
	vox(m, 0.3, 1.66, -0.82, 0.42, 0.36, 0.34, body)
	vox(m, 0.2, 1.97, -0.9, 0.05, 0.36, 0.05, body)
	vox(m, 0.4, 1.97, -0.9, 0.05, 0.36, 0.05, body)
	vox(m, 0.2, 2.18, -0.9, 0.1, 0.1, 0.1, INK)
	vox(m, 0.4, 2.18, -0.9, 0.1, 0.1, 0.1, INK)
	vox(m, 0.3, 1.98, 0.15, 0.5, 0.8, 0.8, shell)
	vox(m, 0.3, 1.98, 0.15, 0.5, 0.64, 0.96, shell)
	-- la espiral en los dos lados de la concha
	for s = -1, 1, 2 do
		local x = 0.3 + s * 0.26
		vox(m, x, 2.2, 0.15, 0.02, 0.06, 0.56, spiral)
		vox(m, x, 1.98, 0.4, 0.02, 0.44, 0.06, spiral)
		vox(m, x, 1.78, 0.2, 0.02, 0.06, 0.4, spiral)
		vox(m, x, 1.92, 0.02, 0.02, 0.24, 0.06, spiral)
	end
	local trail = vox(m, 0.3, 1.405, 0.95, 0.24, 0.01, 0.8, rgb(206, 214, 220), Enum.Material.Glass)
	trail.Transparency = 0.1
end }

-- Mariposa (Primavera): una mariposa azul apagado posada en la cabeza, con
-- las alas abiertas hacia arriba y manchas crema.
DECOS.mariposa = { float = false, build = function(m)
	local wing, edge, bodyC = rgb(70, 104, 150), rgb(46, 64, 96), rgb(50, 42, 40)
	local cx, cz = -0.4, -0.5
	vox(m, cx, 1.46, cz, 0.12, 0.12, 0.6, bodyC)
	for s = -1, 1, 2 do
		local up = CFrame.new(cx + s * 0.4, 1.7, cz - 0.12) * CFrame.Angles(0, 0, s * 0.5)
		piece(m, Vector3.new(0.8, 0.04, 0.6), up, wing)
		piece(m, Vector3.new(0.8, 0.05, 0.12), up * CFrame.new(0, 0, -0.28), edge)
		piece(m, Vector3.new(0.18, 0.05, 0.18), up * CFrame.new(s * 0.16, 0, 0.05), CREAM)
		local low = CFrame.new(cx + s * 0.3, 1.6, cz + 0.28) * CFrame.Angles(0, 0, s * 0.4)
		piece(m, Vector3.new(0.56, 0.04, 0.4), low, wing)
		piece(m, Vector3.new(0.12, 0.05, 0.4), low * CFrame.new(s * 0.24, 0, 0), edge)
		piece(m, Vector3.new(0.03, 0.03, 0.4), CFrame.new(cx + s * 0.08, 1.6, cz - 0.45) * CFrame.Angles(0.5, s * 0.3, 0), bodyC)
		vox(m, cx + s * 0.13, 1.7, cz - 0.62, 0.06, 0.06, 0.06, bodyC)
	end
end }

-- Búho (Bosque de Otoño): un búho sentado en la cabeza, con sus orejitas
-- de plumas, la cara clara y unos ojos ámbar muy abiertos.
DECOS.buho = { float = false, build = function(m)
	local brown, light, amber = rgb(120, 92, 66), rgb(200, 180, 150), rgb(214, 160, 64)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.92, 0.2, 0.9, 1.0, 0.8, brown, fab)
	vox(m, 0, 1.92, 0.2, 0.76, 1.0, 0.94, brown, fab)
	vox(m, 0, 1.85, -0.27, 0.6, 0.7, 0.04, light, fab)
	vox(m, 0, 2.7, 0.15, 1.0, 0.6, 0.8, brown, fab)
	vox(m, -0.38, 3.1, 0.15, 0.16, 0.24, 0.14, brown, fab)
	vox(m, 0.38, 3.1, 0.15, 0.16, 0.24, 0.14, brown, fab)
	vox(m, 0, 2.68, -0.27, 0.8, 0.5, 0.04, light, fab)
	vox(m, -0.2, 2.72, -0.3, 0.2, 0.2, 0.03, amber)
	vox(m, 0.2, 2.72, -0.3, 0.2, 0.2, 0.03, amber)
	vox(m, -0.2, 2.72, -0.32, 0.1, 0.1, 0.02, INK)
	vox(m, 0.2, 2.72, -0.32, 0.1, 0.1, 0.02, INK)
	vox(m, 0, 2.56, -0.32, 0.1, 0.14, 0.08, rgb(150, 110, 60))
	vox(m, -0.48, 1.95, 0.25, 0.08, 0.8, 0.7, rgb(100, 76, 54), fab)
	vox(m, 0.48, 1.95, 0.25, 0.08, 0.8, 0.7, rgb(100, 76, 54), fab)
	vox(m, -0.18, 1.43, -0.1, 0.12, 0.06, 0.16, amber)
	vox(m, 0.18, 1.43, -0.1, 0.12, 0.06, 0.16, amber)
	for i = 0, 2 do
		vox(m, 0, 2.05 - i * 0.2, -0.3, 0.14, 0.04, 0.02, brown, fab)
	end
end }

-- Ardilla (Bosque de Otoño): una ardilla sentada con su bellota entre las
-- patas y la cola esponjosa curvándose por encima.
DECOS.ardilla = { float = false, build = function(m)
	local fur, light, tail = rgb(170, 100, 60), rgb(230, 210, 180), rgb(186, 116, 72)
	local fab = Enum.Material.Fabric
	vox(m, 0.3, 1.8, 0.0, 0.6, 0.7, 0.6, fur, fab)
	vox(m, 0.3, 1.75, -0.31, 0.4, 0.5, 0.04, light, fab)
	vox(m, 0.3, 2.35, -0.1, 0.5, 0.46, 0.5, fur, fab)
	vox(m, 0.15, 2.66, -0.05, 0.12, 0.2, 0.1, fur, fab)
	vox(m, 0.45, 2.66, -0.05, 0.12, 0.2, 0.1, fur, fab)
	vox(m, 0.18, 2.4, -0.36, 0.06, 0.08, 0.02, INK)
	vox(m, 0.42, 2.4, -0.36, 0.06, 0.08, 0.02, INK)
	vox(m, 0.3, 2.28, -0.37, 0.08, 0.06, 0.04, rgb(80, 50, 40))
	-- bellota y patitas
	vox(m, 0.3, 1.92, -0.42, 0.22, 0.24, 0.22, rgb(150, 110, 60))
	vox(m, 0.3, 2.06, -0.42, 0.26, 0.1, 0.26, rgb(100, 72, 46))
	vox(m, 0.16, 1.94, -0.36, 0.12, 0.1, 0.1, fur, fab)
	vox(m, 0.44, 1.94, -0.36, 0.12, 0.1, 0.1, fur, fab)
	-- cola
	vox(m, 0.3, 1.7, 0.55, 0.4, 0.4, 0.5, tail, fab)
	vox(m, 0.3, 2.1, 0.75, 0.46, 0.5, 0.46, tail, fab)
	vox(m, 0.3, 2.55, 0.7, 0.46, 0.5, 0.4, tail, fab)
	vox(m, 0.3, 2.9, 0.5, 0.4, 0.36, 0.36, tail, fab)
	vox(m, 0.3, 3.1, 0.3, 0.3, 0.24, 0.3, light, fab)
	-- pies
	vox(m, 0.15, 1.44, -0.2, 0.16, 0.08, 0.24, fur, fab)
	vox(m, 0.45, 1.44, -0.2, 0.16, 0.08, 0.24, fur, fab)
end }

-- Mariquita (Primavera): una mariquita grande en la cabeza, con su
-- caparazón rojo apagado, los puntos negros y las antenitas.
DECOS.mariquita = { float = false, build = function(m)
	local red = rgb(170, 62, 56)
	local cx, cz = -0.4, 0.1
	vox(m, cx, 1.58, cz, 0.9, 0.36, 0.7, red)
	vox(m, cx, 1.58, cz, 0.7, 0.36, 0.9, red)
	vox(m, cx, 1.8, cz, 0.6, 0.08, 0.6, red)
	vox(m, cx, 1.6, cz + 0.05, 0.04, 0.42, 0.86, INK)
	local spots = { { -0.22, -0.18 }, { 0.22, -0.18 }, { -0.25, 0.2 }, { 0.25, 0.2 }, { -0.12, 0.38 }, { 0.12, 0.38 } }
	for i = 1, #spots do
		vox(m, cx + spots[i][1], 1.85, cz + spots[i][2], 0.16, 0.02, 0.14, INK)
	end
	vox(m, cx, 1.54, cz - 0.55, 0.44, 0.26, 0.24, INK)
	vox(m, cx - 0.12, 1.6, cz - 0.675, 0.08, 0.08, 0.02, CREAM)
	vox(m, cx + 0.12, 1.6, cz - 0.675, 0.08, 0.08, 0.02, CREAM)
	piece(m, Vector3.new(0.03, 0.3, 0.03), CFrame.new(cx - 0.12, 1.75, cz - 0.72) * CFrame.Angles(-0.5, 0, 0.3), INK)
	piece(m, Vector3.new(0.03, 0.3, 0.03), CFrame.new(cx + 0.12, 1.75, cz - 0.72) * CFrame.Angles(-0.5, 0, -0.3), INK)
end }

-- Ranita del charco (Selva, como la Rana Saltarina): una ranita sentada en
-- un charquito sobre la cabeza, con los ojos saltones.
DECOS.ranita = { float = false, build = function(m)
	local green, belly, spot = rgb(108, 140, 86), rgb(196, 206, 150), rgb(84, 112, 68)
	local puddle = vox(m, 0.2, 1.41, 0.0, 1.4, 0.02, 1.2, rgb(170, 200, 220), Enum.Material.Glass)
	puddle.Transparency = 0.1
	vox(m, 0.2, 1.62, 0, 0.7, 0.4, 0.6, green)
	vox(m, 0.2, 1.56, -0.31, 0.5, 0.24, 0.04, belly)
	vox(m, 0.0, 1.88, -0.18, 0.18, 0.18, 0.18, green)
	vox(m, 0.4, 1.88, -0.18, 0.18, 0.18, 0.18, green)
	vox(m, 0.0, 1.9, -0.28, 0.08, 0.1, 0.02, INK)
	vox(m, 0.4, 1.9, -0.28, 0.08, 0.1, 0.02, INK)
	vox(m, 0.2, 1.64, -0.31, 0.4, 0.02, 0.02, INK)
	vox(m, -0.18, 1.52, 0.1, 0.2, 0.2, 0.4, green)
	vox(m, 0.58, 1.52, 0.1, 0.2, 0.2, 0.4, green)
	vox(m, 0.02, 1.43, -0.35, 0.12, 0.06, 0.12, green)
	vox(m, 0.38, 1.43, -0.35, 0.12, 0.06, 0.12, green)
	vox(m, 0.1, 1.83, 0.1, 0.12, 0.02, 0.12, spot)
	vox(m, 0.32, 1.83, 0.2, 0.1, 0.02, 0.1, spot)
end }

-- Abejita (Primavera): una flor que crece en la cabeza y una abejita
-- rayada que vuela a su lado.
DECOS.abeja = { float = false, build = function(m)
	local stem, petal, yellow = rgb(108, 140, 86), rgb(232, 210, 214), rgb(214, 172, 70)
	vox(m, -0.5, 2.0, 0.2, 0.08, 1.2, 0.08, stem)
	piece(m, Vector3.new(0.4, 0.05, 0.2), CFrame.new(-0.68, 1.85, 0.2) * CFrame.Angles(0, 0, -0.4), stem)
	piece(m, Vector3.new(0.4, 0.05, 0.2), CFrame.new(-0.32, 2.1, 0.2) * CFrame.Angles(0, 0, 0.4), stem)
	vox(m, -0.5, 2.66, 0.2, 0.28, 0.16, 0.28, yellow)
	local petals = { { 0.28, 0 }, { -0.28, 0 }, { 0, 0.28 }, { 0, -0.28 }, { 0.2, 0.2 }, { -0.2, -0.2 }, { 0.2, -0.2 }, { -0.2, 0.2 } }
	for i = 1, #petals do
		vox(m, -0.5 + petals[i][1], 2.64, 0.2 + petals[i][2], 0.26, 0.08, 0.26, petal)
	end
	-- abejita
	local bx, by, bz = 0.35, 2.6, -0.45
	vox(m, bx, by, bz, 0.4, 0.32, 0.52, yellow)
	vox(m, bx, by, bz - 0.08, 0.42, 0.34, 0.08, INK)
	vox(m, bx, by, bz + 0.12, 0.42, 0.34, 0.08, INK)
	vox(m, bx, by, bz - 0.36, 0.26, 0.26, 0.2, INK)
	local w1 = piece(m, Vector3.new(0.32, 0.02, 0.22), CFrame.new(bx - 0.24, by + 0.21, bz) * CFrame.Angles(0, 0, 0.4), rgb(220, 228, 236), Enum.Material.Glass)
	w1.Transparency = 0.1
	local w2 = piece(m, Vector3.new(0.32, 0.02, 0.22), CFrame.new(bx + 0.24, by + 0.21, bz) * CFrame.Angles(0, 0, -0.4), rgb(220, 228, 236), Enum.Material.Glass)
	w2.Transparency = 0.1
	vox(m, bx, by, bz + 0.3, 0.05, 0.05, 0.1, INK)
end }

-- Nido (Bosque de Otoño): un nido de ramitas en la cabeza con tres huevos
-- azul pálido y una pluma apoyada en el borde.
DECOS.nido = { float = false, build = function(m)
	local twig, twig2, egg = rgb(130, 96, 64), rgb(104, 76, 52), rgb(186, 214, 220)
	vox(m, 0, 1.45, 0, 1.0, 0.1, 1.0, twig2)
	-- anillo de ramitas
	vox(m, 0, 1.56, -0.55, 1.3, 0.16, 0.18, twig)
	vox(m, 0, 1.56, 0.55, 1.3, 0.16, 0.18, twig)
	vox(m, -0.55, 1.56, 0, 0.18, 0.16, 1.3, twig)
	vox(m, 0.55, 1.56, 0, 0.18, 0.16, 1.3, twig)
	vox(m, 0, 1.68, -0.5, 1.1, 0.1, 0.16, twig2)
	vox(m, 0, 1.68, 0.5, 1.1, 0.1, 0.16, twig2)
	vox(m, -0.5, 1.68, 0, 0.16, 0.1, 1.1, twig2)
	vox(m, 0.5, 1.68, 0, 0.16, 0.1, 1.1, twig2)
	-- ramitas sueltas
	piece(m, Vector3.new(0.05, 0.05, 0.5), CFrame.new(0.7, 1.6, -0.5) * CFrame.Angles(0, 0.7, 0.2), twig)
	piece(m, Vector3.new(0.05, 0.05, 0.5), CFrame.new(-0.7, 1.62, 0.4) * CFrame.Angles(0, -0.5, -0.2), twig)
	piece(m, Vector3.new(0.05, 0.05, 0.4), CFrame.new(-0.4, 1.7, -0.72) * CFrame.Angles(0, 1.2, 0.3), twig2)
	-- huevos
	local eggs = { { -0.15, -0.1 }, { 0.17, -0.05 }, { 0.0, 0.2 } }
	for i = 1, #eggs do
		local x, z = eggs[i][1], eggs[i][2]
		vox(m, x, 1.65, z, 0.24, 0.3, 0.24, egg)
		vox(m, x, 1.65, z, 0.3, 0.22, 0.3, egg)
	end
	vox(m, -0.2, 1.75, -0.22, 0.04, 0.04, 0.02, rgb(120, 140, 150))
	vox(m, 0.22, 1.72, -0.18, 0.04, 0.04, 0.02, rgb(120, 140, 150))
	-- pluma
	piece(m, Vector3.new(0.04, 0.04, 0.5), CFrame.new(0.4, 1.78, 0.6) * CFrame.Angles(0.2, 0.9, 0), CREAM)
	piece(m, Vector3.new(0.16, 0.03, 0.4), CFrame.new(0.4, 1.78, 0.6) * CFrame.Angles(0.2, 0.9, 0), rgb(160, 140, 120))
end }

--------------------------------------------------------------------------------
-- NATURALEZA (9): cosas que crecen, caen o se derriten sobre la línea
--------------------------------------------------------------------------------

-- Cactus en maceta (Desierto): maceta de barro con un cactus de dos brazos,
-- sus espinas y una flor rosada arriba.
DECOS.cactus = { float = false, build = function(m)
	local clay, clay2, green, green2 = rgb(176, 104, 72), rgb(150, 86, 60), rgb(96, 128, 88), rgb(78, 108, 72)
	vox(m, 0.3, 1.65, 0.1, 0.8, 0.5, 0.8, clay)
	vox(m, 0.3, 1.92, 0.1, 0.9, 0.12, 0.9, clay2)
	vox(m, 0.3, 1.97, 0.1, 0.7, 0.04, 0.7, rgb(90, 66, 48))
	vox(m, 0.3, 2.48, 0.1, 0.4, 1.0, 0.4, green)
	vox(m, 0.3, 3.04, 0.1, 0.3, 0.12, 0.3, green)
	vox(m, 0.0, 2.4, 0.1, 0.3, 0.2, 0.24, green)
	vox(m, -0.08, 2.7, 0.1, 0.24, 0.5, 0.24, green)
	vox(m, 0.6, 2.25, 0.1, 0.26, 0.18, 0.24, green)
	vox(m, 0.68, 2.48, 0.1, 0.22, 0.36, 0.22, green)
	vox(m, 0.22, 2.5, -0.105, 0.03, 0.9, 0.02, green2)
	vox(m, 0.38, 2.5, -0.105, 0.03, 0.9, 0.02, green2)
	vox(m, 0.3, 3.14, 0.1, 0.2, 0.1, 0.2, rgb(214, 150, 160))
	vox(m, 0.3, 3.2, 0.1, 0.08, 0.04, 0.08, rgb(222, 196, 110))
	local spines = { { 0.1, 2.3, -0.11 }, { 0.5, 2.7, -0.11 }, { -0.21, 2.7, 0.1 }, { 0.8, 2.5, 0.1 } }
	for i = 1, #spines do
		vox(m, spines[i][1], spines[i][2], spines[i][3], 0.04, 0.04, 0.04, CREAM)
	end
end }

-- Setas del bosque (Bosque de Otoño): un manchón de musgo con cuatro setas
-- de sombrero castaño y puntos crema.
DECOS.setas = { float = false, build = function(m)
	local moss, stem, cap, cap2 = rgb(96, 124, 80), rgb(226, 214, 192), rgb(140, 96, 64), rgb(120, 80, 54)
	vox(m, 0, 1.42, 0, 1.8, 0.04, 1.5, moss)
	-- { x, z, alto, ancho }
	local shrooms = { { -0.4, 0.2, 0.7, 1.0 }, { 0.5, -0.3, 0.5, 0.8 }, { 0.25, 0.65, 0.32, 0.56 }, { -0.85, -0.55, 0.22, 0.4 } }
	for i = 1, #shrooms do
		local x, z, h, w = shrooms[i][1], shrooms[i][2], shrooms[i][3], shrooms[i][4]
		vox(m, x, 1.44 + h / 2, z, w * 0.3, h, w * 0.3, stem)
		vox(m, x, 1.44 + h + 0.08, z, w, 0.2, w * 0.78, cap)
		vox(m, x, 1.44 + h + 0.08, z, w * 0.78, 0.2, w, cap)
		vox(m, x, 1.44 + h + 0.22, z, w * 0.56, 0.08, w * 0.56, cap2)
		if i <= 2 then
			vox(m, x - w * 0.22, 1.44 + h + 0.18, z - w * 0.2, w * 0.14, 0.03, w * 0.14, CREAM)
			vox(m, x + w * 0.24, 1.44 + h + 0.18, z + w * 0.1, w * 0.12, 0.03, w * 0.12, CREAM)
		end
	end
end }

-- Brote (Primavera): un brote verde que sale de un montoncito de tierra en
-- la cabeza, con dos hojas abiertas, un botón y una gota de rocío.
DECOS.brote = { float = false, build = function(m)
	local soil, stem, leaf, leaf2 = rgb(110, 80, 58), rgb(140, 176, 104), rgb(120, 164, 96), rgb(100, 140, 80)
	vox(m, 0, 1.45, 0, 0.6, 0.1, 0.6, soil)
	vox(m, 0, 1.52, 0, 0.36, 0.06, 0.36, soil)
	vox(m, 0, 1.97, 0, 0.14, 0.9, 0.14, stem)
	for s = -1, 1, 2 do
		local l = CFrame.new(s * 0.38, 2.34, 0) * CFrame.Angles(0, 0, -s * 0.35)
		piece(m, Vector3.new(0.7, 0.06, 0.4), l, leaf)
		piece(m, Vector3.new(0.5, 0.06, 0.52), l * CFrame.new(s * 0.04, 0, 0), leaf)
		piece(m, Vector3.new(0.5, 0.07, 0.03), l, leaf2)
	end
	vox(m, 0, 2.5, 0, 0.2, 0.16, 0.2, rgb(160, 196, 120))
	local drop = vox(m, 0.5, 2.26, -0.1, 0.08, 0.08, 0.08, rgb(190, 214, 226), Enum.Material.Glass)
	drop.Transparency = 0.1
end }

-- Nenúfar (Selva): una hoja de nenúfar redonda sobre la cabeza con una
-- flor de loto rosada abierta y una gota de agua.
DECOS.nenufar = { float = false, build = function(m)
	local pad, vein, pink, pink2 = rgb(96, 132, 92), rgb(120, 156, 110), rgb(226, 186, 196), rgb(240, 214, 220)
	vox(m, 0.1, 1.42, 0.1, 2.0, 0.04, 1.6, pad)
	vox(m, 0.1, 1.42, 0.1, 1.6, 0.04, 2.0, pad)
	vox(m, 0.1, 1.445, 0.1, 1.7, 0.01, 0.04, vein)
	vox(m, 0.1, 1.445, 0.1, 0.04, 0.01, 1.7, vein)
	local cx, cz = 0.0, 0.0
	for k = 0, 3 do
		local base = CFrame.new(cx, 1.5, cz) * CFrame.Angles(0, k * 1.571 + 0.785, 0)
		piece(m, Vector3.new(0.32, 0.06, 0.52), base * CFrame.new(0, 0.1, -0.26) * CFrame.Angles(0.5, 0, 0), pink)
		piece(m, Vector3.new(0.24, 0.06, 0.38), CFrame.new(cx, 1.5, cz) * CFrame.Angles(0, k * 1.571, 0) * CFrame.new(0, 0.2, -0.16) * CFrame.Angles(0.9, 0, 0), pink2)
	end
	vox(m, cx, 1.62, cz, 0.22, 0.12, 0.22, rgb(222, 196, 110))
	local drop = vox(m, 0.7, 1.48, 0.5, 0.1, 0.08, 0.1, rgb(190, 214, 226), Enum.Material.Glass)
	drop.Transparency = 0.1
end }

-- Cristales de amatista (Volcán, como la Geoda): un racimo de cristales
-- morados que crece de una roca sobre la cabeza.
DECOS.cristales = { float = false, build = function(m)
	local rock, rock2, am, am2 = rgb(96, 90, 92), rgb(80, 76, 78), rgb(150, 112, 176), rgb(196, 170, 214)
	vox(m, 0, 1.48, 0, 1.4, 0.16, 1.2, rock)
	vox(m, 0, 1.48, 0, 1.1, 0.18, 1.4, rock2)
	-- { x, z, alto, ancho, rx, rz }
	local cr = {
		{ 0, 0, 1.1, 0.36, 0, 0 }, { -0.4, 0.15, 0.8, 0.3, 0, 0.3 }, { 0.4, -0.1, 0.75, 0.3, 0, -0.32 },
		{ 0.1, 0.42, 0.6, 0.26, 0.35, 0 }, { -0.15, -0.4, 0.55, 0.24, -0.35, 0.1 },
	}
	for i = 1, #cr do
		local c = cr[i]
		local base = CFrame.new(c[1], 1.5, c[2]) * CFrame.Angles(c[5], 0, c[6])
		piece(m, Vector3.new(c[4], c[3], c[4]), base * CFrame.new(0, c[3] / 2, 0), am)
		piece(m, Vector3.new(c[4] * 0.66, 0.22, c[4] * 0.66), base * CFrame.new(0, c[3] + 0.08, 0) * CFrame.Angles(0, 0.785, 0), am2)
	end
	vox(m, 0.6, 1.62, 0.4, 0.14, 0.2, 0.14, am2)
	vox(m, -0.62, 1.6, -0.35, 0.12, 0.16, 0.12, am)
	vox(m, 0.55, 1.6, -0.48, 0.1, 0.14, 0.1, am2)
end }

-- Carámbanos (Invierno): nieve en la cabeza y carámbanos de hielo colgando
-- de los bordes de delante y de los lados.
DECOS.carambanos = { float = false, build = function(m)
	local snow, ice = rgb(236, 240, 244), rgb(196, 222, 236)
	local G = Enum.Material.Glass
	vox(m, 0, 1.48, 0, 2.9, 0.16, 2.84, snow)
	vox(m, -0.4, 1.62, 0.2, 1.2, 0.12, 0.9, snow)
	vox(m, 0.6, 1.6, -0.5, 0.9, 0.1, 0.7, snow)
	vox(m, 0, 1.37, -1.46, 2.9, 0.12, 0.08, snow)
	vox(m, -1.46, 1.37, -0.05, 0.08, 0.12, 2.7, snow)
	vox(m, 1.46, 1.37, -0.05, 0.08, 0.12, 2.7, snow)
	-- delante: { x, largo }
	local front = { { -1.15, 0.5 }, { -0.8, 0.3 }, { -0.45, 0.8 }, { -0.1, 0.45 }, { 0.25, 0.65 }, { 0.6, 0.35 }, { 0.95, 0.7 }, { 1.25, 0.3 } }
	for i = 1, #front do
		local x, h = front[i][1], front[i][2]
		local a = vox(m, x, 1.31 - h * 0.35, -1.46, 0.14, h * 0.7, 0.1, ice, G)
		a.Transparency = 0.1
		local b = vox(m, x, 1.31 - h * 0.85, -1.46, 0.07, h * 0.3, 0.06, ice, G)
		b.Transparency = 0.1
	end
	-- lados: { z, largo }
	local side = { { -1.1, 0.55 }, { -0.6, 0.35 }, { -0.1, 0.7 }, { 0.4, 0.4 } }
	for s = -1, 1, 2 do
		for i = 1, #side do
			local z, h = side[i][1], side[i][2]
			local a = vox(m, s * 1.46, 1.31 - h * 0.35, z, 0.1, h * 0.7, 0.14, ice, G)
			a.Transparency = 0.1
			local b = vox(m, s * 1.46, 1.31 - h * 0.85, z, 0.06, h * 0.3, 0.07, ice, G)
			b.Transparency = 0.1
		end
	end
end }

-- Lava derramada (Volcán): un charco de lava sobre la cabeza con costra de
-- basalto, chorreando por delante y por los lados; el centro respira (Blink).
DECOS.lava = { float = false, blink = true, build = function(m)
	local lava, crust = rgb(196, 96, 48), rgb(60, 50, 50)
	vox(m, 0, 1.44, -0.8, 2.9, 0.08, 1.3, lava)
	vox(m, -0.2, 1.44, -0.1, 1.2, 0.08, 2.4, lava)
	vox(m, 0.6, 1.44, 0.3, 0.8, 0.08, 0.9, lava)
	vox(m, 0, 1.43, -1.43, 2.2, 0.1, 0.06, lava)
	vox(m, -1.43, 1.43, -0.3, 0.06, 0.1, 1.6, lava)
	vox(m, 1.43, 1.43, -0.3, 0.06, 0.1, 1.6, lava)
	local crusts = { { -0.6, -0.5, 0.6, 0.4 }, { 0.5, 0.3, 0.5, 0.5 }, { -0.4, 0.55, 0.4, 0.3 }, { 0.65, -0.6, 0.3, 0.3 } }
	for i = 1, #crusts do
		local c = crusts[i]
		vox(m, c[1], 1.5, c[2], c[3], 0.06, c[4], crust)
	end
	-- chorreones por delante: { x, largo }
	local front = { { -0.9, 0.7 }, { -0.2, 0.4 }, { 0.6, 0.9 }, { 1.0, 0.3 } }
	for i = 1, #front do
		local x, h = front[i][1], front[i][2]
		vox(m, x, 1.4 - h / 2, -1.43, 0.2, h, 0.06, lava)
		vox(m, x, 1.4 - h - 0.06, -1.43, 0.14, 0.12, 0.08, lava)
	end
	-- por los lados: { z, largo }
	local side = { { -0.9, 0.5 }, { 0.1, 0.8 } }
	for s = -1, 1, 2 do
		for i = 1, #side do
			local z, h = side[i][1], side[i][2]
			vox(m, s * 1.43, 1.4 - h / 2, z, 0.06, h, 0.2, lava)
			vox(m, s * 1.43, 1.4 - h - 0.06, z, 0.08, 0.12, 0.14, lava)
		end
	end
	local core = vox(m, -0.05, 1.49, 0.05, 0.24, 0.03, 0.24, rgb(255, 170, 90), Enum.Material.Neon)
	core.Name = "Blink"
end }

-- Hojas de otoño (Bosque de Otoño): un montoncito de hojas en la cabeza,
-- otras que van cayendo y una pegada en la cara.
DECOS.hojasotono = { float = false, build = function(m)
	local cols = { rgb(178, 86, 50), rgb(196, 120, 56), rgb(206, 160, 70), rgb(150, 70, 50) }
	-- { x, y, z, giro, inclinación, color }
	local leaves = {
		{ -0.6, 1.42, -0.4, 0.3, 0, 1 }, { -0.2, 1.42, 0.3, 1.2, 0, 2 }, { 0.4, 1.42, -0.2, 2.1, 0, 3 },
		{ 0.7, 1.42, 0.6, 0.8, 0, 4 }, { -0.9, 1.42, 0.7, 2.6, 0, 3 }, { 0.1, 1.42, -0.9, 1.7, 0, 1 },
		{ -0.3, 1.46, -0.2, 2.4, 0.15, 3 }, { 0.2, 1.46, 0.1, 0.5, -0.15, 1 }, { -0.5, 1.46, 0.35, 1.0, 0.12, 4 },
		{ 0.5, 1.46, 0.25, 2.9, -0.1, 2 }, { 0.0, 1.5, -0.1, 1.4, 0.1, 2 }, { -0.1, 1.54, 0.15, 0.2, -0.12, 3 },
		{ 0.6, 1.9, -0.3, 0.9, 0.6, 1 }, { -0.5, 2.25, 0.2, 2.2, -0.5, 3 }, { 0.2, 2.55, -0.5, 1.6, 0.7, 2 },
	}
	for i = 1, #leaves do
		local l = leaves[i]
		local cf = CFrame.new(l[1], l[2], l[3]) * CFrame.Angles(0, l[4], l[5])
		piece(m, Vector3.new(0.34, 0.03, 0.26), cf, cols[l[6]])
		piece(m, Vector3.new(0.04, 0.035, 0.16), cf * CFrame.new(0, 0, 0.18), rgb(110, 72, 48))
	end
	piece(m, Vector3.new(0.34, 0.26, 0.03), CFrame.new(-0.6, 0.6, -1.42) * CFrame.Angles(0, 0, 0.4), cols[1])
end }

-- Enredadera (Selva): una hiedra que sube por la esquina de delante y por el
-- lado izquierdo y llega hasta la cabeza, con dos florecitas.
DECOS.enredadera = { float = false, build = function(m)
	local vine, leaf, leaf2 = rgb(76, 100, 62), rgb(96, 132, 80), rgb(120, 156, 96)
	-- tallo por la cara de delante (zigzag) y por arriba
	local stem = {
		{ -1.0, -1.0, 0.1 }, { -0.95, -0.6, -0.15 }, { -1.0, -0.2, 0.1 }, { -0.95, 0.2, -0.15 },
		{ -1.0, 0.6, 0.1 }, { -0.95, 1.0, -0.12 },
	}
	for i = 1, #stem do
		piece(m, Vector3.new(0.06, 0.44, 0.04), CFrame.new(stem[i][1], stem[i][2], -1.43) * CFrame.Angles(0, 0, stem[i][3]), vine)
	end
	vox(m, -0.8, 1.42, -0.8, 0.06, 0.04, 1.2, vine)
	piece(m, Vector3.new(0.06, 0.04, 0.8), CFrame.new(-0.45, 1.42, -0.05) * CFrame.Angles(0, -0.7, 0), vine)
	vox(m, -1.43, 0.4, -0.6, 0.04, 1.2, 0.06, vine)
	-- hojas: { a, b, cara }: delante (x, y), arriba (x, z) o en el lado izquierdo (z, y)
	local leaves = {
		{ -0.8, -0.85, 1 }, { -1.15, -0.45, 1 }, { -0.8, -0.05, 1 }, { -1.15, 0.35, 1 }, { -0.8, 0.75, 1 }, { -1.15, 1.1, 1 },
		{ -0.65, -0.5, 2 }, { -0.95, -1.1, 2 }, { -0.3, 0.2, 2 }, { -0.6, 0.05, 2 },
		{ -0.1, 0.0, 3 }, { 0.5, -0.3, 3 }, { 0.9, -0.85, 3 }, { 0.3, -1.0, 3 },
	}
	for i = 1, #leaves do
		local l = leaves[i]
		local c = leaf
		if i % 2 == 0 then
			c = leaf2
		end
		if l[3] == 1 then
			vox(m, l[1], l[2], -1.45, 0.3, 0.26, 0.04, c)
		elseif l[3] == 2 then
			vox(m, l[1], 1.44, l[2], 0.3, 0.04, 0.26, c)
		else
			vox(m, -1.45, l[2], l[1], 0.04, 0.26, 0.3, c)
		end
	end
	vox(m, -0.75, 0.42, -1.47, 0.12, 0.12, 0.03, rgb(232, 210, 214))
	vox(m, -1.47, -0.1, -0.3, 0.03, 0.12, 0.12, CREAM)
end }

--------------------------------------------------------------------------------
-- MÚSICA (10): instrumentos y aparatos que van con la línea
--------------------------------------------------------------------------------

-- Micrófono (universo): un micrófono antiguo colgado de un brazo que sale
-- de la cabeza y queda delante de la cara, como si la línea cantara.
DECOS.micro = { float = false, build = function(m)
	local silver, dark, metal = rgb(196, 200, 206), rgb(60, 62, 68), Enum.Material.Metal
	vox(m, 1.05, 1.48, -0.9, 0.3, 0.16, 0.3, dark, metal)
	vox(m, 1.05, 1.75, -0.9, 0.08, 0.5, 0.08, silver, metal)
	piece(m, Vector3.new(0.07, 0.07, 1.27), CFrame.new(0.575, 2.0, -1.325) * CFrame.Angles(0, 0.84, 0), silver, metal)
	vox(m, 0.1, 1.6, -1.75, 0.06, 0.8, 0.06, silver, metal)
	-- horquilla y cápsula
	vox(m, 0.1, 1.22, -1.75, 0.5, 0.06, 0.06, silver, metal)
	vox(m, -0.13, 1.0, -1.75, 0.06, 0.4, 0.06, silver, metal)
	vox(m, 0.33, 1.0, -1.75, 0.06, 0.4, 0.06, silver, metal)
	vox(m, 0.1, 0.95, -1.75, 0.38, 0.5, 0.3, silver, metal)
	for i = 0, 2 do
		vox(m, 0.1, 1.1 - i * 0.14, -1.75, 0.4, 0.04, 0.32, dark)
	end
	-- cable
	vox(m, 1.12, 1.75, -0.86, 0.03, 0.5, 0.03, INK)
end }

-- Violín (universo): un violín tumbado en diagonal sobre la cabeza, con su
-- arco cruzado debajo.
DECOS.violin = { float = false, build = function(m)
	local wood, dark, stick = rgb(150, 82, 44), rgb(70, 40, 26), rgb(96, 62, 44)
	local v = CFrame.new(-0.1, 1.46, 0.05) * CFrame.Angles(0, 0.5, 0)
	-- arco (debajo)
	local b = CFrame.new(0.05, 1.42, 0.0) * CFrame.Angles(0, -0.65, 0)
	piece(m, Vector3.new(0.05, 0.04, 2.6), b, stick, Enum.Material.Wood)
	piece(m, Vector3.new(0.03, 0.02, 2.4), b * CFrame.new(0.07, -0.01, 0), CREAM)
	piece(m, Vector3.new(0.1, 0.08, 0.18), b * CFrame.new(0.02, 0.02, 1.2), INK)
	-- cuerpo
	piece(m, Vector3.new(0.9, 0.12, 0.7), v * CFrame.new(0, 0, 0.42), wood, Enum.Material.Wood)
	piece(m, Vector3.new(0.6, 0.12, 0.4), v * CFrame.new(0, 0, -0.05), wood, Enum.Material.Wood)
	piece(m, Vector3.new(0.74, 0.12, 0.56), v * CFrame.new(0, 0, -0.45), wood, Enum.Material.Wood)
	-- efes, cordal, puente y cuerdas
	piece(m, Vector3.new(0.03, 0.01, 0.24), v * CFrame.new(-0.2, 0.065, 0.1), INK)
	piece(m, Vector3.new(0.03, 0.01, 0.24), v * CFrame.new(0.2, 0.065, 0.1), INK)
	piece(m, Vector3.new(0.16, 0.02, 0.24), v * CFrame.new(0, 0.07, 0.62), INK)
	piece(m, Vector3.new(0.3, 0.06, 0.03), v * CFrame.new(0, 0.09, 0.15), CREAM)
	piece(m, Vector3.new(0.08, 0.01, 1.4), v * CFrame.new(0, 0.085, -0.3), rgb(214, 210, 200))
	-- mástil, diapasón y voluta
	piece(m, Vector3.new(0.14, 0.08, 0.9), v * CFrame.new(0, 0.02, -1.15), dark, Enum.Material.Wood)
	piece(m, Vector3.new(0.12, 0.02, 0.9), v * CFrame.new(0, 0.07, -1.0), INK)
	piece(m, Vector3.new(0.14, 0.14, 0.16), v * CFrame.new(0, 0.05, -1.66), dark, Enum.Material.Wood)
end }

-- Tambor (Desierto, el Ritmo): un tambor de madera con parche crema, aros
-- de latón, cuerdas en zigzag y dos baquetas cruzadas encima.
DECOS.tambor = { float = false, build = function(m)
	local wood, head, rope, metal = rgb(140, 96, 60), rgb(232, 220, 196), rgb(214, 196, 160), Enum.Material.Metal
	vox(m, 0, 1.7, 0.1, 1.4, 0.6, 1.2, wood, Enum.Material.Wood)
	vox(m, 0, 1.7, 0.1, 1.2, 0.6, 1.4, wood, Enum.Material.Wood)
	vox(m, 0, 2.02, 0.1, 1.3, 0.04, 1.1, head)
	vox(m, 0, 2.02, 0.1, 1.1, 0.04, 1.3, head)
	vox(m, 0, 1.97, 0.1, 1.44, 0.08, 1.24, BRASS, metal)
	vox(m, 0, 1.97, 0.1, 1.24, 0.08, 1.44, BRASS, metal)
	vox(m, 0, 1.44, 0.1, 1.44, 0.08, 1.24, BRASS, metal)
	vox(m, 0, 1.44, 0.1, 1.24, 0.08, 1.44, BRASS, metal)
	-- cuerdas en zigzag delante y a los lados
	piece(m, Vector3.new(0.04, 0.6, 0.02), CFrame.new(-0.35, 1.7, -0.61) * CFrame.Angles(0, 0, 0.5), rope)
	piece(m, Vector3.new(0.04, 0.6, 0.02), CFrame.new(0.0, 1.7, -0.61) * CFrame.Angles(0, 0, -0.5), rope)
	piece(m, Vector3.new(0.04, 0.6, 0.02), CFrame.new(0.35, 1.7, -0.61) * CFrame.Angles(0, 0, 0.5), rope)
	piece(m, Vector3.new(0.02, 0.6, 0.04), CFrame.new(-0.71, 1.7, 0.1) * CFrame.Angles(0.5, 0, 0), rope)
	piece(m, Vector3.new(0.02, 0.6, 0.04), CFrame.new(0.71, 1.7, 0.1) * CFrame.Angles(-0.5, 0, 0), rope)
	-- baquetas
	piece(m, Vector3.new(0.06, 0.06, 1.3), CFrame.new(0, 2.08, 0.1) * CFrame.Angles(0, 0.6, 0), rgb(200, 170, 120), Enum.Material.Wood)
	piece(m, Vector3.new(0.06, 0.06, 1.3), CFrame.new(0, 2.12, 0.1) * CFrame.Angles(0, -0.6, 0), rgb(200, 170, 120), Enum.Material.Wood)
	vox(m, 0.36, 2.08, -0.43, 0.1, 0.1, 0.1, CREAM)
	vox(m, -0.36, 2.12, -0.43, 0.1, 0.1, 0.1, CREAM)
end }

-- Campanillas de viento (universo): un brazo que sale de la cabeza y deja
-- colgando delante un disco de madera con cinco tubos y su vela.
DECOS.campanillas = { float = false, build = function(m)
	local wood, silver, metal = rgb(110, 72, 48), rgb(196, 200, 206), Enum.Material.Metal
	vox(m, 1.0, 1.85, -0.8, 0.08, 0.9, 0.08, wood, Enum.Material.Wood)
	vox(m, 1.0, 2.3, -1.25, 0.08, 0.08, 0.9, wood, Enum.Material.Wood)
	vox(m, 0.6, 2.3, -1.7, 0.88, 0.08, 0.08, wood, Enum.Material.Wood)
	vox(m, 0.3, 2.17, -1.7, 0.02, 0.18, 0.02, INK)
	vox(m, 0.3, 2.05, -1.7, 0.6, 0.06, 0.6, wood, Enum.Material.Wood)
	-- tubos: { dx, dz, largo }
	local tubes = { { 0.22, 0, 0.8 }, { 0.07, 0.21, 0.65 }, { -0.18, 0.13, 0.55 }, { -0.18, -0.13, 0.7 }, { 0.07, -0.21, 0.5 } }
	for i = 1, #tubes do
		local t = tubes[i]
		vox(m, 0.3 + t[1], 2.0 - t[3] / 2, -1.7 + t[2], 0.08, t[3], 0.08, silver, metal)
	end
	vox(m, 0.3, 1.55, -1.7, 0.02, 0.9, 0.02, INK)
	vox(m, 0.3, 1.6, -1.7, 0.14, 0.04, 0.14, wood, Enum.Material.Wood)
	vox(m, 0.3, 1.0, -1.7, 0.22, 0.3, 0.02, CREAM)
end }

-- Consola de mezcla (la Mesa Mayor): la cabeza se vuelve una mesa de mezclas
-- con perillas, cuatro faders y una tira de luces de nivel.
DECOS.consola = { float = false, build = function(m)
	local panel, knob, metal = rgb(52, 52, 60), rgb(70, 72, 80), Enum.Material.Metal
	vox(m, 0, 1.43, 0, 2.6, 0.06, 2.4, panel, metal)
	-- perillas: dos filas de cuatro
	for row = 0, 1 do
		for i = 0, 3 do
			local x, z = -0.9 + i * 0.6, 0.75 - row * 0.5
			vox(m, x, 1.52, z, 0.18, 0.12, 0.18, knob)
			vox(m, x, 1.585, z - 0.04, 0.03, 0.01, 0.08, CREAM)
		end
	end
	-- faders
	for i = 0, 3 do
		local x = -0.9 + i * 0.6
		vox(m, x, 1.465, -0.5, 0.06, 0.01, 0.8, INK)
		vox(m, x, 1.51, -0.3 - i * 0.12, 0.2, 0.1, 0.12, CREAM)
	end
	-- luces de nivel
	local leds = { rgb(122, 160, 110), rgb(122, 160, 110), rgb(122, 160, 110), rgb(214, 168, 84), rgb(178, 76, 64) }
	for i = 1, #leds do
		vox(m, 1.1, 1.475, 0.9 - i * 0.22, 0.12, 0.03, 0.12, leds[i])
	end
end }

-- Cables de parcheo (la Mesa Mayor): un panel de clavijas en la cara con
-- tres cables de colores apagados colgando en curva entre ellas.
DECOS.cables = { float = false, build = function(m)
	local panel, metal = rgb(60, 62, 70), Enum.Material.Metal
	vox(m, 0, 0.9, -1.43, 2.4, 0.6, 0.06, panel, metal)
	for i = 0, 7 do
		vox(m, -1.05 + i * 0.3, 0.9, -1.465, 0.12, 0.12, 0.02, INK)
	end
	-- cables: { x1, x2, fondo, color }
	local cables = { { -1.05, -0.15, 0.25, rgb(58, 120, 124) }, { -0.45, 0.75, 0.0, rgb(206, 170, 88) }, { 0.45, 1.05, 0.45, rgb(150, 40, 54) } }
	for i = 1, #cables do
		local x1, x2, low, c = cables[i][1], cables[i][2], cables[i][3], cables[i][4]
		local top = 0.9
		vox(m, x1, 0.95, -1.5, 0.1, 0.1, 0.08, BRASS, metal)
		vox(m, x2, 0.95, -1.5, 0.1, 0.1, 0.08, BRASS, metal)
		vox(m, x1, (top + low) / 2, -1.52, 0.06, top - low, 0.05, c)
		vox(m, x2, (top + low) / 2, -1.52, 0.06, top - low, 0.05, c)
		vox(m, (x1 + x2) / 2, low, -1.52, x2 - x1 + 0.06, 0.06, 0.05, c)
	end
end }

-- Vúmetro (la Mesa Mayor): un medidor de aguja en la cara, con su esfera
-- crema, escala, zona roja, aguja y cristal.
DECOS.vumetro = { float = false, build = function(m)
	local frame, metal, red = rgb(110, 72, 48), Enum.Material.Metal, rgb(178, 76, 64)
	vox(m, 0, 0.5, -1.43, 1.7, 1.1, 0.06, frame, Enum.Material.Wood)
	vox(m, 0, 0.52, -1.465, 1.4, 0.8, 0.02, rgb(236, 226, 196))
	-- escala en arco: { x, y, giro, roja }
	local ticks = {
		{ -0.5, 0.62, 0.55, false }, { -0.36, 0.72, 0.4, false }, { -0.2, 0.78, 0.2, false }, { 0, 0.8, 0, false },
		{ 0.2, 0.78, -0.2, false }, { 0.36, 0.72, -0.4, true }, { 0.5, 0.62, -0.55, true },
	}
	for i = 1, #ticks do
		local t = ticks[i]
		local c = INK
		if t[4] then
			c = red
		end
		piece(m, Vector3.new(0.03, 0.1, 0.01), CFrame.new(t[1], t[2], -1.48) * CFrame.Angles(0, 0, t[3]), c)
	end
	vox(m, 0.43, 0.6, -1.48, 0.24, 0.03, 0.01, red)
	-- aguja y pivote
	piece(m, Vector3.new(0.025, 0.6, 0.01), CFrame.new(0.08, 0.45, -1.485) * CFrame.Angles(0, 0, -0.3), INK)
	vox(m, 0, 0.18, -1.48, 0.1, 0.1, 0.02, BRASS, metal)
	local glass = vox(m, 0, 0.52, -1.49, 1.4, 0.8, 0.01, rgb(214, 224, 230), Enum.Material.Glass)
	glass.Transparency = 0.1
	vox(m, -0.75, 0.05, -1.465, 0.06, 0.06, 0.02, BRASS, metal)
	vox(m, 0.75, 0.05, -1.465, 0.06, 0.06, 0.02, BRASS, metal)
end }

-- Radio antigua (universo): la cara se vuelve una radio de madera con su
-- rejilla de tela, la ventanita del dial, dos perillas y un asa arriba.
DECOS.radio = { float = false, build = function(m)
	local wood, cloth, metal = rgb(118, 76, 48), rgb(196, 176, 140), Enum.Material.Metal
	local W = Enum.Material.Wood
	vox(m, 0, 1.15, -1.44, 2.6, 0.2, 0.08, wood, W)
	vox(m, 0, -1.15, -1.44, 2.6, 0.2, 0.08, wood, W)
	vox(m, -1.2, 0, -1.44, 0.2, 2.5, 0.08, wood, W)
	vox(m, 1.2, 0, -1.44, 0.2, 2.5, 0.08, wood, W)
	vox(m, 0, 0.4, -1.42, 2.2, 1.3, 0.04, cloth, Enum.Material.Fabric)
	for i = -2, 2 do
		vox(m, i * 0.4, 0.4, -1.46, 0.08, 1.3, 0.04, wood, W)
	end
	local dial = vox(m, 0, -0.55, -1.45, 0.9, 0.3, 0.04, rgb(236, 220, 180), Enum.Material.Glass)
	dial.Transparency = 0.1
	vox(m, 0.1, -0.55, -1.475, 0.02, 0.24, 0.01, rgb(178, 76, 64))
	vox(m, -0.8, -0.6, -1.48, 0.26, 0.26, 0.1, rgb(70, 50, 40))
	vox(m, 0.8, -0.6, -1.48, 0.26, 0.26, 0.1, rgb(70, 50, 40))
	vox(m, -0.8, -0.6, -1.535, 0.14, 0.14, 0.02, BRASS, metal)
	vox(m, 0.8, -0.6, -1.535, 0.14, 0.14, 0.02, BRASS, metal)
	-- asa
	vox(m, -0.5, 1.55, 0, 0.1, 0.3, 0.12, BRASS, metal)
	vox(m, 0.5, 1.55, 0, 0.1, 0.3, 0.12, BRASS, metal)
	vox(m, 0, 1.72, 0, 1.1, 0.08, 0.14, wood, W)
end }

-- Guitarra (universo): una guitarra acústica colgada en diagonal del lado
-- derecho, con su correa pasando por encima de la cabeza.
DECOS.guitarra = { float = false, build = function(m)
	local spruce, wood, dark = rgb(214, 180, 120), rgb(110, 72, 48), rgb(60, 40, 30)
	local W = Enum.Material.Wood
	local g = CFrame.new(1.52, -0.1, 0.0) * CFrame.Angles(-0.6, 0, 0)
	piece(m, Vector3.new(0.18, 0.6, 0.8), g * CFrame.new(0, -0.6, 0), spruce, W)
	piece(m, Vector3.new(0.18, 0.2, 0.56), g * CFrame.new(0, -0.22, 0), spruce, W)
	piece(m, Vector3.new(0.18, 0.44, 0.66), g * CFrame.new(0, 0.05, 0), spruce, W)
	piece(m, Vector3.new(0.02, 0.24, 0.24), g * CFrame.new(0.1, -0.3, 0), dark)
	piece(m, Vector3.new(0.02, 0.06, 0.3), g * CFrame.new(0.1, -0.66, 0), dark)
	piece(m, Vector3.new(0.12, 1.0, 0.16), g * CFrame.new(0, 0.75, 0), wood, W)
	piece(m, Vector3.new(0.02, 1.0, 0.12), g * CFrame.new(0.07, 0.75, 0), dark)
	piece(m, Vector3.new(0.12, 0.26, 0.22), g * CFrame.new(0, 1.37, 0), dark, W)
	piece(m, Vector3.new(0.01, 1.7, 0.1), g * CFrame.new(0.095, 0.2, 0), rgb(220, 214, 200))
	piece(m, Vector3.new(0.06, 0.06, 0.32), g * CFrame.new(0, 1.37, 0), BRASS, Enum.Material.Metal)
	-- correa: sube por el lado derecho y cruza la cabeza
	vox(m, 1.43, 1.22, -0.55, 0.04, 0.36, 0.16, rgb(120, 44, 52), Enum.Material.Fabric)
	vox(m, 0, 1.42, -0.55, 2.86, 0.04, 0.16, rgb(120, 44, 52), Enum.Material.Fabric)
end }

-- Trompeta (universo): una trompeta de latón apoyada en la cabeza, con la
-- campana asomando por delante y sus tres pistones.
DECOS.trompeta = { float = false, build = function(m)
	local metal, brass2 = Enum.Material.Metal, rgb(170, 128, 58)
	local t = CFrame.new(0.2, 1.67, -0.2) * CFrame.Angles(0, -0.5, 0)
	piece(m, Vector3.new(0.52, 0.38, 0.1), t * CFrame.new(0, 0, -1.25), BRASS, metal)
	piece(m, Vector3.new(0.38, 0.52, 0.1), t * CFrame.new(0, 0, -1.25), BRASS, metal)
	piece(m, Vector3.new(0.3, 0.3, 0.02), t * CFrame.new(0, 0, -1.31), rgb(120, 92, 50), metal)
	piece(m, Vector3.new(0.38, 0.38, 0.14), t * CFrame.new(0, 0, -1.13), BRASS, metal)
	piece(m, Vector3.new(0.26, 0.26, 0.18), t * CFrame.new(0, 0, -0.98), BRASS, metal)
	piece(m, Vector3.new(0.16, 0.16, 0.4), t * CFrame.new(0, 0, -0.7), BRASS, metal)
	piece(m, Vector3.new(0.12, 0.12, 1.2), t * CFrame.new(0, 0, 0), BRASS, metal)
	piece(m, Vector3.new(0.12, 0.12, 0.9), t * CFrame.new(0, -0.18, 0.15), brass2, metal)
	piece(m, Vector3.new(0.12, 0.3, 0.12), t * CFrame.new(0, -0.09, 0.6), brass2, metal)
	piece(m, Vector3.new(0.12, 0.3, 0.12), t * CFrame.new(0, -0.09, -0.3), brass2, metal)
	for i = 0, 2 do
		piece(m, Vector3.new(0.12, 0.34, 0.12), t * CFrame.new(0, 0.14, -0.1 + i * 0.15), brass2, metal)
		piece(m, Vector3.new(0.16, 0.04, 0.16), t * CFrame.new(0, 0.33, -0.1 + i * 0.15), CREAM)
	end
	piece(m, Vector3.new(0.08, 0.08, 0.2), t * CFrame.new(0, 0, 0.7), BRASS, metal)
	piece(m, Vector3.new(0.14, 0.14, 0.06), t * CFrame.new(0, 0, 0.82), BRASS, metal)
end }

--------------------------------------------------------------------------------
-- UNIVERSO (9)
--------------------------------------------------------------------------------

-- Cola de cometa (Órbita): una cabeza de luz en la frente de la línea y una
-- cola que se va apagando hacia atrás, por encima del rastro.
DECOS.cometa = { float = false, build = function(m)
	local c1, c2, c3, c4 = rgb(250, 236, 206), rgb(232, 196, 130), rgb(206, 150, 110), rgb(170, 160, 186)
	local cols = { c1, c2, c3, c4 }
	vox(m, 0, 1.68, -1.05, 0.56, 0.56, 0.5, c1)
	vox(m, 0, 1.73, -1.05, 0.46, 0.66, 0.4, c1)
	vox(m, 0, 1.68, -1.31, 0.24, 0.24, 0.04, rgb(255, 240, 210), Enum.Material.Neon)
	-- cola: { x, y, z, lado, color }
	local tail = {
		{ 0, 1.78, -0.6, 0.44, 1 }, { 0.15, 1.85, -0.2, 0.38, 2 }, { -0.12, 1.92, 0.15, 0.34, 2 },
		{ 0.22, 1.98, 0.45, 0.3, 3 }, { -0.2, 2.04, 0.75, 0.26, 3 }, { 0.1, 2.12, 1.0, 0.22, 4 },
		{ -0.15, 2.2, 1.25, 0.18, 4 }, { 0.18, 2.26, 1.45, 0.14, 4 }, { -0.05, 2.32, 1.62, 0.1, 4 },
		{ 0.45, 1.95, -0.1, 0.12, 2 }, { -0.42, 2.0, 0.3, 0.1, 2 }, { 0.4, 2.15, 0.9, 0.08, 3 }, { -0.38, 2.25, 1.1, 0.08, 4 },
	}
	for i = 1, #tail do
		local t = tail[i]
		vox(m, t[1], t[2], t[3], t[4], t[4], t[4], cols[t[5]])
	end
end }

-- Aurora (Invierno): cortinas de luz de cristal en zigzag sobre la cabeza,
-- verdes abajo y violetas arriba, con tres estrellitas.
DECOS.aurora = { float = false, build = function(m)
	local green, violet = rgb(140, 200, 170), rgb(160, 140, 200)
	local G = Enum.Material.Glass
	-- { x, z, alto, giro }
	local panels = {
		{ -1.2, 0.1, 0.9, 0.5 }, { -0.8, 0.4, 1.2, -0.5 }, { -0.4, 0.1, 1.0, 0.5 }, { 0, 0.4, 1.4, -0.5 },
		{ 0.4, 0.1, 1.1, 0.5 }, { 0.8, 0.4, 1.3, -0.5 }, { 1.2, 0.1, 0.9, 0.5 },
	}
	for i = 1, #panels do
		local x, z, h, ry = panels[i][1], panels[i][2], panels[i][3], panels[i][4]
		local lo = piece(m, Vector3.new(0.5, h * 0.55, 0.04), CFrame.new(x, 1.4 + h * 0.275, z) * CFrame.Angles(0, ry, 0), green, G)
		lo.Transparency = 0.1
		local hi = piece(m, Vector3.new(0.5, h * 0.45, 0.04), CFrame.new(x, 1.4 + h * 0.775, z) * CFrame.Angles(0, ry, 0), violet, G)
		hi.Transparency = 0.1
	end
	vox(m, -0.6, 3.0, 0.3, 0.08, 0.08, 0.08, CREAM)
	vox(m, 0.5, 3.15, 0.1, 0.06, 0.06, 0.06, CREAM)
	vox(m, 1.1, 2.6, 0.4, 0.06, 0.06, 0.06, CREAM)
end }

-- Arcoíris (universo): un arcoíris pequeño de colores apagados que cruza
-- la cabeza de lado a lado, con una nubecita en cada pie.
DECOS.arcoiris = { float = false, build = function(m)
	local bandCols = { rgb(196, 124, 120), rgb(214, 168, 112), rgb(150, 178, 128), rgb(120, 146, 180) }
	-- cada banda: cinco tramos { x, y, largo, giro }
	local bands = {
		{ { 1.141, 1.821, 0.792, 1.885 }, { 0.705, 2.421, 0.792, 2.513 }, { 0.0, 2.65, 0.792, 3.142 }, { -0.705, 2.421, 0.792, 3.77 }, { -1.141, 1.821, 0.792, 4.398 } },
		{ { 1.008, 1.778, 0.705, 1.885 }, { 0.623, 2.308, 0.705, 2.513 }, { 0.0, 2.51, 0.705, 3.142 }, { -0.623, 2.308, 0.705, 3.77 }, { -1.008, 1.778, 0.705, 4.398 } },
		{ { 0.875, 1.734, 0.619, 1.885 }, { 0.541, 2.194, 0.619, 2.513 }, { 0.0, 2.37, 0.619, 3.142 }, { -0.541, 2.194, 0.619, 3.77 }, { -0.875, 1.734, 0.619, 4.398 } },
		{ { 0.742, 1.691, 0.532, 1.885 }, { 0.458, 2.081, 0.532, 2.513 }, { 0.0, 2.23, 0.532, 3.142 }, { -0.458, 2.081, 0.532, 3.77 }, { -0.742, 1.691, 0.532, 4.398 } },
	}
	for b = 1, #bands do
		for i = 1, 5 do
			local t = bands[b][i]
			piece(m, Vector3.new(t[3], 0.14, 0.3), CFrame.new(t[1], t[2], 0.3) * CFrame.Angles(0, 0, t[4]), bandCols[b])
		end
	end
	for s = -1, 1, 2 do
		vox(m, s * 1.2, 1.55, 0.3, 0.56, 0.3, 0.5, CREAM)
		vox(m, s * 1.1, 1.75, 0.3, 0.36, 0.2, 0.36, CREAM)
	end
end }

-- Luna en la cabeza (Órbita): una luna creciente apoyada como una barquita,
-- con dos cráteres y una estrellita de latón colgando de su punta.
DECOS.luna = { float = false, build = function(m)
	local moon, crater, metal = rgb(232, 222, 190), rgb(200, 190, 160), Enum.Material.Metal
	-- tramos de la luna: { x, y, grosor, giro }
	local segs = {
		{ -0.724, 2.13, 0.14, 4.974 }, { -0.53, 1.794, 0.24, 5.498 }, { -0.194, 1.6, 0.3, 6.021 },
		{ 0.194, 1.6, 0.3, 6.545 }, { 0.53, 1.794, 0.24, 7.069 }, { 0.724, 2.13, 0.14, 7.592 },
	}
	for i = 1, #segs do
		local t = segs[i]
		piece(m, Vector3.new(0.42, t[3], 0.36), CFrame.new(t[1], t[2], 0.2) * CFrame.Angles(0, 0, t[4]), moon)
	end
	vox(m, -0.15, 1.61, 0.01, 0.08, 0.08, 0.02, crater)
	vox(m, 0.3, 1.67, 0.01, 0.1, 0.1, 0.02, crater)
	-- estrellita colgando
	vox(m, 0.84, 2.35, 0.2, 0.18, 0.03, 0.03, BRASS, metal)
	vox(m, 0.92, 2.17, 0.2, 0.02, 0.36, 0.02, CREAM)
	vox(m, 0.92, 1.91, 0.2, 0.2, 0.2, 0.06, BRASS, metal)
	piece(m, Vector3.new(0.2, 0.2, 0.06), CFrame.new(0.92, 1.91, 0.2) * CFrame.Angles(0, 0, 0.785), BRASS, metal)
end }

-- Engranajes (Órbita, el reloj del universo): tres engranajes de latón,
-- cobre y hierro en el lado derecho, en la cara y encima de la cabeza.
DECOS.engranajes = { float = false, build = function(m)
	local copper, iron, metal = rgb(176, 112, 70), rgb(110, 110, 118), Enum.Material.Metal
	local eight = { 0, 0.785, 1.571, 2.356, 3.142, 3.927, 4.712, 5.498 }
	local six = { 0, 1.047, 2.094, 3.142, 4.189, 5.236 }
	-- grande, en el lado derecho (centro 1.46, 0.2, 0.1)
	vox(m, 1.46, 0.2, 0.1, 0.08, 1.0, 0.7, BRASS, metal)
	vox(m, 1.46, 0.2, 0.1, 0.08, 0.7, 1.0, BRASS, metal)
	local eightPos = { { 1, 0 }, { 0.707, 0.707 }, { 0, 1 }, { -0.707, 0.707 }, { -1, 0 }, { -0.707, -0.707 }, { 0, -1 }, { 0.707, -0.707 } }
	for i = 1, #eight do
		local a = eight[i]
		local c, s = eightPos[i][1], eightPos[i][2]
		piece(m, Vector3.new(0.08, 0.2, 0.18), CFrame.new(1.46, 0.2 + 0.58 * s, 0.1 + 0.58 * c) * CFrame.Angles(1.571 - a, 0, 0), BRASS, metal)
	end
	vox(m, 1.5, 0.2, 0.1, 0.1, 0.24, 0.24, iron, metal)
	-- mediano, en la cara (centro 0.75, -0.55)
	vox(m, 0.75, -0.55, -1.46, 0.6, 0.46, 0.08, copper, metal)
	vox(m, 0.75, -0.55, -1.46, 0.46, 0.6, 0.08, copper, metal)
	local sixPos = { { 1, 0 }, { 0.5, 0.866 }, { -0.5, 0.866 }, { -1, 0 }, { -0.5, -0.866 }, { 0.5, -0.866 } }
	for i = 1, #six do
		local c, s = sixPos[i][1], sixPos[i][2]
		piece(m, Vector3.new(0.16, 0.16, 0.08), CFrame.new(0.75 + 0.38 * c, -0.55 + 0.38 * s, -1.46) * CFrame.Angles(0, 0, six[i] - 1.571), copper, metal)
	end
	vox(m, 0.75, -0.55, -1.51, 0.14, 0.14, 0.04, iron, metal)
	-- pequeño, tumbado encima de la cabeza (centro 0.6, -0.6)
	vox(m, 0.6, 1.43, -0.6, 0.6, 0.06, 0.46, iron, metal)
	vox(m, 0.6, 1.43, -0.6, 0.46, 0.06, 0.6, iron, metal)
	for i = 1, #six do
		local c, s = sixPos[i][1], sixPos[i][2]
		piece(m, Vector3.new(0.16, 0.06, 0.14), CFrame.new(0.6 + 0.36 * c, 1.43, -0.6 + 0.36 * s) * CFrame.Angles(0, -six[i], 0), iron, metal)
	end
	vox(m, 0.6, 1.48, -0.6, 0.14, 0.06, 0.14, BRASS, metal)
end }

-- Reloj de bolsillo (Órbita, el Tempo): un reloj de latón colgado en la
-- cara de su cadena, que pasa por encima de la cabeza.
DECOS.relojbolsillo = { float = false, build = function(m)
	local metal = Enum.Material.Metal
	vox(m, 0.6, 1.42, -1.0, 0.06, 0.04, 0.8, BRASS, metal)
	vox(m, 0.6, 1.05, -1.43, 0.06, 0.7, 0.04, BRASS, metal)
	vox(m, 0.6, 0.72, -1.47, 0.16, 0.12, 0.04, BRASS, metal)
	vox(m, 0.6, 0.64, -1.47, 0.12, 0.08, 0.1, BRASS, metal)
	vox(m, 0.6, 0.3, -1.47, 0.7, 0.6, 0.1, BRASS, metal)
	vox(m, 0.6, 0.3, -1.47, 0.6, 0.7, 0.1, BRASS, metal)
	vox(m, 0.6, 0.3, -1.53, 0.52, 0.44, 0.03, CREAM)
	vox(m, 0.6, 0.3, -1.53, 0.44, 0.52, 0.03, CREAM)
	piece(m, Vector3.new(0.04, 0.16, 0.01), CFrame.new(0.55, 0.35, -1.55) * CFrame.Angles(0, 0, 0.6), INK)
	piece(m, Vector3.new(0.03, 0.22, 0.01), CFrame.new(0.63, 0.4, -1.55) * CFrame.Angles(0, 0, -0.3), INK)
	vox(m, 0.6, 0.3, -1.555, 0.04, 0.04, 0.01, BRASS, metal)
	vox(m, 0.6, 0.52, -1.55, 0.04, 0.06, 0.01, INK)
	vox(m, 0.82, 0.3, -1.55, 0.06, 0.04, 0.01, INK)
	vox(m, 0.6, 0.08, -1.55, 0.04, 0.06, 0.01, INK)
	vox(m, 0.38, 0.3, -1.55, 0.06, 0.04, 0.01, INK)
end }

-- Banderín (universo): un mástil en la cabeza con un banderín verde azulado
-- que ondea hacia atrás, por encima del rastro, con una nota bordada.
DECOS.banderin = { float = false, build = function(m)
	local flag, metal = rgb(66, 104, 108), Enum.Material.Metal
	local fab = Enum.Material.Fabric
	vox(m, 1.0, 1.46, 0.6, 0.24, 0.12, 0.24, rgb(70, 50, 40), Enum.Material.Wood)
	vox(m, 1.0, 2.1, 0.6, 0.08, 1.4, 0.08, rgb(110, 72, 48), Enum.Material.Wood)
	vox(m, 1.0, 2.86, 0.6, 0.14, 0.14, 0.14, BRASS, metal)
	vox(m, 1.0, 2.5, 0.84, 0.04, 0.5, 0.4, flag, fab)
	vox(m, 1.0, 2.47, 1.2, 0.04, 0.42, 0.36, flag, fab)
	vox(m, 1.0, 2.44, 1.52, 0.04, 0.26, 0.3, flag, fab)
	vox(m, 1.0, 2.68, 1.0, 0.045, 0.06, 0.76, CREAM, fab)
	vox(m, 1.0, 2.3, 1.0, 0.045, 0.06, 0.76, CREAM, fab)
	vox(m, 1.0, 2.5, 0.92, 0.05, 0.1, 0.1, INK)
	vox(m, 1.0, 2.58, 0.97, 0.05, 0.18, 0.02, INK)
end }

-- Molinillo de viento (Primavera): un molinillo de cuatro aspas de colores
-- apagados en un palito, mirando hacia delante.
DECOS.molinillo = { float = false, build = function(m)
	local cols = { rgb(96, 140, 142), rgb(206, 170, 88), rgb(196, 124, 120), CREAM }
	vox(m, -0.9, 1.9, -0.9, 0.06, 1.0, 0.06, rgb(200, 170, 120), Enum.Material.Wood)
	vox(m, -0.9, 2.42, -0.98, 0.1, 0.1, 0.12, BRASS, Enum.Material.Metal)
	local hub = CFrame.new(-0.9, 2.42, -1.04)
	for k = 0, 3 do
		local arm = hub * CFrame.Angles(0, 0, k * 1.571 + 0.3)
		piece(m, Vector3.new(0.4, 0.18, 0.03), arm * CFrame.new(0.25, 0, 0), cols[k + 1])
		piece(m, Vector3.new(0.2, 0.2, 0.03), arm * CFrame.new(0.4, 0.1, 0) * CFrame.Angles(0, 0, 0.785), cols[k + 1])
	end
end }

-- Libro del Grimorio (Bosque de Otoño): un libro abierto sobre la cabeza,
-- con sus renglones y la cinta roja que cae por la cara.
DECOS.libro = { float = false, build = function(m)
	local cover, page, page2 = rgb(110, 40, 52), rgb(236, 228, 208), rgb(220, 210, 186)
	vox(m, 0, 1.43, 0, 2.0, 0.06, 1.4, cover)
	piece(m, Vector3.new(0.92, 0.14, 1.3), CFrame.new(-0.48, 1.53, 0) * CFrame.Angles(0, 0, -0.08), page)
	piece(m, Vector3.new(0.92, 0.14, 1.3), CFrame.new(0.48, 1.53, 0) * CFrame.Angles(0, 0, 0.08), page)
	vox(m, 0, 1.5, 0, 0.06, 0.1, 1.32, page2)
	vox(m, -0.95, 1.5, 0, 0.04, 0.08, 1.3, page2)
	vox(m, 0.95, 1.5, 0, 0.04, 0.08, 1.3, page2)
	for s = -1, 1, 2 do
		for i = 0, 2 do
			piece(m, Vector3.new(0.6, 0.01, 0.03), CFrame.new(s * 0.48, 1.605, -0.35 + i * 0.3) * CFrame.Angles(0, 0, s * 0.08), rgb(90, 80, 70))
		end
	end
	vox(m, 0.05, 1.62, -0.35, 0.08, 0.02, 0.7, rgb(150, 28, 44))
	vox(m, 0.05, 1.41, -1.05, 0.08, 0.02, 0.7, rgb(150, 28, 44))
	vox(m, 0.05, 1.15, -1.42, 0.08, 0.5, 0.02, rgb(150, 28, 44))
end }

--------------------------------------------------------------------------------
-- LA LÍNEA SE TRANSFORMA (7): el cubo entero se vuelve otra cosa
--------------------------------------------------------------------------------

-- Lazo de regalo (universo): cintas granate que cruzan la cabeza y bajan
-- por la cara y los lados, con un gran lazo arriba y una tarjetita.
DECOS.regalo = { float = false, build = function(m)
	local ribbon, ribbon2 = rgb(150, 40, 54), rgb(176, 64, 76)
	local fab = Enum.Material.Fabric
	vox(m, 0, 1.42, 0, 2.84, 0.04, 0.4, ribbon, fab)
	vox(m, 0, 1.42, -0.02, 0.4, 0.04, 2.8, ribbon, fab)
	vox(m, 0, 0, -1.42, 0.4, 2.8, 0.04, ribbon, fab)
	vox(m, -1.42, 0, 0, 0.04, 2.8, 0.4, ribbon, fab)
	vox(m, 1.42, 0, 0, 0.04, 2.8, 0.4, ribbon, fab)
	-- lazo
	vox(m, 0, 1.58, 0, 0.3, 0.3, 0.3, ribbon2, fab)
	piece(m, Vector3.new(0.7, 0.4, 0.22), CFrame.new(-0.42, 1.72, 0) * CFrame.Angles(0, 0, -0.45), ribbon, fab)
	piece(m, Vector3.new(0.7, 0.4, 0.22), CFrame.new(0.42, 1.72, 0) * CFrame.Angles(0, 0, 0.45), ribbon, fab)
	piece(m, Vector3.new(0.22, 0.4, 0.7), CFrame.new(0, 1.72, -0.42) * CFrame.Angles(0.45, 0, 0), ribbon2, fab)
	piece(m, Vector3.new(0.22, 0.4, 0.7), CFrame.new(0, 1.72, 0.42) * CFrame.Angles(-0.45, 0, 0), ribbon2, fab)
	-- tarjetita colgando en la cinta de delante
	vox(m, 0.2, 0.9, -1.45, 0.02, 0.3, 0.02, CREAM)
	vox(m, 0.3, 0.6, -1.46, 0.36, 0.26, 0.02, CREAM)
	vox(m, 0.3, 0.6, -1.475, 0.2, 0.03, 0.01, ribbon)
end }

-- Glaseado de cumpleaños (universo): la línea se vuelve un pastel: glaseado
-- rosado con chorreones, grageas, una vela encendida (Blink) y una cereza.
DECOS.pastel = { float = false, blink = true, build = function(m)
	local icing = rgb(226, 186, 192)
	vox(m, 0, 1.47, 0, 2.86, 0.14, 2.86, icing)
	-- chorreones por delante: { x, largo }
	local front = { { -1.15, 0.4 }, { -0.75, 0.6 }, { -0.35, 0.3 }, { 0.05, 0.55 }, { 0.45, 0.25 }, { 0.85, 0.5 }, { 1.2, 0.3 } }
	for i = 1, #front do
		local x, h = front[i][1], front[i][2]
		vox(m, x, 1.4 - h / 2, -1.44, 0.24, h, 0.06, icing)
	end
	-- por los lados: { z, largo }
	local side = { { -1.0, 0.45 }, { -0.4, 0.3 }, { 0.2, 0.55 }, { 0.8, 0.3 } }
	for s = -1, 1, 2 do
		for i = 1, #side do
			local z, h = side[i][1], side[i][2]
			vox(m, s * 1.44, 1.4 - h / 2, z, 0.06, h, 0.24, icing)
		end
	end
	-- grageas
	local sprinkles = {
		{ -0.8, -0.7, rgb(150, 178, 128) }, { -0.3, -0.9, rgb(214, 168, 112) }, { 0.5, -0.6, rgb(120, 146, 180) },
		{ 0.9, 0.2, rgb(150, 178, 128) }, { -0.9, 0.4, rgb(120, 146, 180) }, { -0.4, 0.8, rgb(214, 168, 112) },
		{ 0.4, 0.9, rgb(196, 124, 120) }, { 1.0, -1.0, rgb(196, 124, 120) },
	}
	for i = 1, #sprinkles do
		local t = sprinkles[i]
		vox(m, t[1], 1.55, t[2], 0.12, 0.03, 0.05, t[3])
	end
	-- vela y llama
	vox(m, 0, 1.84, 0, 0.16, 0.6, 0.16, CREAM)
	vox(m, 0, 1.84, 0, 0.17, 0.08, 0.17, rgb(120, 146, 180))
	vox(m, 0, 2.18, 0, 0.03, 0.08, 0.03, INK)
	local flame = vox(m, 0, 2.3, 0, 0.1, 0.16, 0.1, rgb(255, 186, 104), Enum.Material.Neon)
	flame.Name = "Blink"
	-- cereza
	piece(m, Vector3.new(0.28, 0.28, 0.28), CFrame.new(0.6, 1.68, 0.5), rgb(150, 40, 54), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	piece(m, Vector3.new(0.03, 0.24, 0.03), CFrame.new(0.65, 1.9, 0.5) * CFrame.Angles(0, 0, -0.4), rgb(96, 120, 70))
end }

-- Puntos de dado (universo): la línea se vuelve un dado: cinco arriba, uno
-- en la cara, tres a la derecha y cuatro a la izquierda.
DECOS.dado = { float = false, build = function(m)
	local d = 0.75
	-- arriba: cinco
	local top = { { 0, 0 }, { -d, -d }, { d, -d }, { -d, d }, { d, d } }
	for i = 1, #top do
		vox(m, top[i][1], 1.42, top[i][2], 0.42, 0.04, 0.42, INK)
	end
	-- delante: uno
	vox(m, 0, 0, -1.42, 0.56, 0.56, 0.04, INK)
	-- derecha: tres
	vox(m, 1.42, d, -d, 0.04, 0.42, 0.42, INK)
	vox(m, 1.42, 0, 0, 0.04, 0.42, 0.42, INK)
	vox(m, 1.42, -d, d, 0.04, 0.42, 0.42, INK)
	-- izquierda: cuatro
	vox(m, -1.42, d, -d, 0.04, 0.42, 0.42, INK)
	vox(m, -1.42, d, d, 0.04, 0.42, 0.42, INK)
	vox(m, -1.42, -d, -d, 0.04, 0.42, 0.42, INK)
	vox(m, -1.42, -d, d, 0.04, 0.42, 0.42, INK)
end }

-- Cofre del tesoro (universo): la línea se vuelve un cofre: flejes de
-- hierro, la ranura de la tapa, cantoneras de latón y la cerradura.
DECOS.cofre = { float = false, build = function(m)
	local iron, metal = rgb(70, 66, 70), Enum.Material.Metal
	-- flejes que pasan por encima y bajan por delante
	for s = -1, 1, 2 do
		vox(m, s * 0.8, 1.42, -0.02, 0.24, 0.04, 2.8, iron, metal)
		vox(m, s * 0.8, 0, -1.42, 0.24, 2.8, 0.04, iron, metal)
		vox(m, s * 0.8, 1.45, -0.6, 0.08, 0.04, 0.08, BRASS, metal)
		vox(m, s * 0.8, 1.45, 0.6, 0.08, 0.04, 0.08, BRASS, metal)
		vox(m, s * 0.8, -0.8, -1.45, 0.08, 0.08, 0.04, BRASS, metal)
	end
	-- ranura de la tapa (delante y lados)
	vox(m, 0, 0.7, -1.42, 2.86, 0.08, 0.04, rgb(60, 40, 30))
	vox(m, -1.42, 0.7, -0.02, 0.04, 0.08, 2.8, rgb(60, 40, 30))
	vox(m, 1.42, 0.7, -0.02, 0.04, 0.08, 2.8, rgb(60, 40, 30))
	-- cantoneras de las esquinas de delante
	vox(m, -1.37, 1.35, -1.43, 0.16, 0.16, 0.06, BRASS, metal)
	vox(m, 1.37, 1.35, -1.43, 0.16, 0.16, 0.06, BRASS, metal)
	vox(m, -1.37, -1.3, -1.43, 0.16, 0.16, 0.06, BRASS, metal)
	vox(m, 1.37, -1.3, -1.43, 0.16, 0.16, 0.06, BRASS, metal)
	-- cerradura
	vox(m, 0, 0.45, -1.45, 0.5, 0.6, 0.06, BRASS, metal)
	vox(m, 0, 0.82, -1.47, 0.2, 0.3, 0.06, BRASS, metal)
	vox(m, 0, 0.42, -1.485, 0.08, 0.2, 0.02, INK)
	vox(m, 0, 0.55, -1.485, 0.12, 0.08, 0.02, INK)
end }

-- Tejado de casita (Bosque de Otoño): la línea se vuelve una casita, con
-- tejado de tejas, chimenea con humo, una ventana con luz, maceta y puerta.
DECOS.casita = { float = false, build = function(m)
	local tile, tile2, wall, wood = rgb(166, 92, 70), rgb(140, 74, 56), rgb(236, 226, 206), rgb(110, 72, 48)
	local W = Enum.Material.Wood
	-- tejado de dos aguas
	piece(m, Vector3.new(3.1, 0.12, 1.64), CFrame.new(0, 1.89, -0.71) * CFrame.Angles(-0.523, 0, 0), tile)
	piece(m, Vector3.new(3.1, 0.12, 1.64), CFrame.new(0, 1.89, 0.71) * CFrame.Angles(0.523, 0, 0), tile)
	vox(m, 0, 2.32, 0, 3.1, 0.12, 0.16, tile2)
	for i = 0, 2 do
		piece(m, Vector3.new(3.12, 0.02, 0.06), CFrame.new(0, 1.66 + i * 0.22, -1.05 + i * 0.38) * CFrame.Angles(-0.523, 0, 0), tile2)
		piece(m, Vector3.new(3.12, 0.02, 0.06), CFrame.new(0, 1.66 + i * 0.22, 1.05 - i * 0.38) * CFrame.Angles(0.523, 0, 0), tile2)
	end
	-- frontones a los lados
	for s = -1, 1, 2 do
		vox(m, s * 1.44, 1.55, 0, 0.06, 0.25, 2.3, wall)
		vox(m, s * 1.44, 1.8, 0, 0.06, 0.25, 1.5, wall)
		vox(m, s * 1.44, 2.05, 0, 0.06, 0.25, 0.7, wall)
	end
	-- chimenea y humo
	vox(m, 0.8, 2.2, 0.4, 0.36, 0.7, 0.36, rgb(140, 84, 66))
	vox(m, 0.8, 2.58, 0.4, 0.44, 0.08, 0.44, rgb(110, 66, 52))
	local smoke = { { 0.85, 2.78, 0.5, 0.24 }, { 0.95, 3.05, 0.65, 0.3 }, { 1.0, 3.36, 0.85, 0.34 }, { 1.05, 3.68, 1.05, 0.28 } }
	for i = 1, #smoke do
		local t = smoke[i]
		vox(m, t[1], t[2], t[3], t[4], t[4], t[4], rgb(206, 206, 210))
	end
	-- ventana con luz cálida
	vox(m, 0.5, 0.45, -1.43, 0.8, 0.7, 0.04, wood, W)
	vox(m, 0.5, 0.45, -1.455, 0.64, 0.54, 0.02, rgb(232, 190, 120))
	vox(m, 0.5, 0.45, -1.47, 0.04, 0.54, 0.02, wood, W)
	vox(m, 0.5, 0.45, -1.47, 0.64, 0.04, 0.02, wood, W)
	-- maceta bajo la ventana
	vox(m, 0.5, 0.0, -1.5, 0.8, 0.14, 0.14, wood, W)
	vox(m, 0.3, 0.12, -1.5, 0.1, 0.1, 0.1, rgb(196, 124, 120))
	vox(m, 0.5, 0.12, -1.5, 0.1, 0.1, 0.1, CREAM)
	vox(m, 0.7, 0.12, -1.5, 0.1, 0.1, 0.1, rgb(196, 124, 120))
	-- puerta
	vox(m, -0.6, -0.85, -1.43, 0.6, 1.1, 0.04, wood, W)
	vox(m, -0.6, -0.85, -1.455, 0.46, 0.96, 0.02, rgb(130, 86, 58), W)
	vox(m, -0.42, -0.85, -1.475, 0.06, 0.06, 0.02, BRASS, Enum.Material.Metal)
end }

-- Cara de robot (Desierto, como el Robot Monociclo): una pantalla con dos
-- ojos claros, rejilla de boca, tornillos a los lados y una antena con una
-- lucecita que respira (Blink).
DECOS.robot = { float = false, blink = true, build = function(m)
	local screen, frame, eye, metal = rgb(34, 40, 56), rgb(150, 150, 158), rgb(150, 210, 200), Enum.Material.Metal
	vox(m, 0, 0.4, -1.43, 2.0, 1.0, 0.04, screen)
	vox(m, 0, 0.4, -1.42, 2.14, 1.14, 0.03, frame, metal)
	vox(m, -0.45, 0.45, -1.46, 0.4, 0.3, 0.02, eye)
	vox(m, 0.45, 0.45, -1.46, 0.4, 0.3, 0.02, eye)
	for i = 0, 3 do
		vox(m, 0, -0.45 - i * 0.14, -1.43, 1.0, 0.06, 0.04, frame, metal)
	end
	-- tornillos de las orejas
	for s = -1, 1, 2 do
		vox(m, s * 1.45, 0.4, 0, 0.06, 0.5, 0.5, frame, metal)
		vox(m, s * 1.5, 0.4, 0, 0.06, 0.2, 0.2, BRASS, metal)
	end
	-- antena
	vox(m, 0, 1.46, 0, 0.3, 0.12, 0.3, frame, metal)
	vox(m, 0, 1.8, 0, 0.06, 0.56, 0.06, frame, metal)
	local light = vox(m, 0, 2.14, 0, 0.14, 0.14, 0.14, rgb(150, 220, 200), Enum.Material.Neon)
	light.Name = "Blink"
	-- tornillos de la pantalla
	vox(m, -0.95, 0.85, -1.45, 0.06, 0.06, 0.02, BRASS, metal)
	vox(m, 0.95, 0.85, -1.45, 0.06, 0.06, 0.02, BRASS, metal)
	vox(m, -0.95, -0.05, -1.45, 0.06, 0.06, 0.02, BRASS, metal)
	vox(m, 0.95, -0.05, -1.45, 0.06, 0.06, 0.02, BRASS, metal)
end }

-- Confeti (universo): confeti de colores apagados sobre la cabeza, otros
-- papelitos cayendo y dos serpentinas que bajan por la cara y un lado.
DECOS.confeti = { float = false, build = function(m)
	local cols = { rgb(196, 124, 120), rgb(206, 170, 88), rgb(96, 140, 142), CREAM, rgb(160, 140, 200) }
	-- en la cabeza: { x, z, giro }
	local flat = {
		{ -1.0, -0.9, 0.3 }, { -0.4, -1.1, 1.0 }, { 0.3, -0.8, 0.5 }, { 1.0, -1.0, 1.3 }, { -0.8, -0.2, 0.8 }, { 0.0, -0.3, 0.2 },
		{ 0.8, -0.1, 1.1 }, { -1.1, 0.5, 0.6 }, { -0.3, 0.6, 1.4 }, { 0.5, 0.5, 0.4 }, { 1.1, 0.8, 0.9 }, { -0.6, 1.1, 0.1 },
	}
	for i = 1, #flat do
		local t = flat[i]
		piece(m, Vector3.new(0.14, 0.02, 0.1), CFrame.new(t[1], 1.41, t[2]) * CFrame.Angles(0, t[3], 0), cols[(i % 5) + 1])
	end
	-- cayendo: { x, y, z }
	local falling = { { -0.6, 1.9, -0.5 }, { 0.4, 2.2, 0.2 }, { 0.9, 1.8, -0.7 }, { -0.2, 2.5, 0.6 }, { -1.0, 2.3, 0.3 }, { 0.2, 2.8, -0.3 } }
	for i = 1, #falling do
		local t = falling[i]
		piece(m, Vector3.new(0.14, 0.02, 0.1), CFrame.new(t[1], t[2], t[3]) * CFrame.Angles(0.6 * i, 0.4 * i, 0.3), cols[(i % 5) + 1])
	end
	-- serpentinas
	local front = { { -0.7, 1.2, 0.4 }, { -0.6, 0.85, -0.4 }, { -0.7, 0.5, 0.4 }, { -0.6, 0.15, -0.4 } }
	for i = 1, #front do
		piece(m, Vector3.new(0.06, 0.38, 0.02), CFrame.new(front[i][1], front[i][2], -1.42) * CFrame.Angles(0, 0, front[i][3]), cols[3])
	end
	local side = { { -0.4, 1.2, 0.4 }, { -0.3, 0.85, -0.4 }, { -0.4, 0.5, 0.4 }, { -0.3, 0.15, -0.4 } }
	for i = 1, #side do
		piece(m, Vector3.new(0.02, 0.38, 0.06), CFrame.new(1.42, side[i][2], side[i][1]) * CFrame.Angles(side[i][3], 0, 0), cols[2])
	end
end }
end
