--!strict
--[[
	AnimalesMenuV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/AnimalesMenuV4               · Mixing Line · v4 (D)
	Menú al lado del animal: retrato + nombre arriba, abanico de acciones bajo el pulgar derecho.
	El marco se ancla a la DERECHA de la pantalla (en móviles anchos el abanico sigue bajo el pulgar).

	local Menu = require(KitV4.AnimalesMenuV4)
	Menu.abrir(gui, {
		especie = "Caballo",            -- "Caballo" | "Vaca" | "Oveja" | "Perro"
		nombre = "Canela",              -- nombre REAL del animal
		esperas = { Cepillar = 42 },    -- segundos de espera que manda el SERVIDOR (nil = disponible)
		hechas = { Comer = true },      -- acciones ya hechas hoy (insignia verde)
		evento = true,                  -- false/nil -> se oculta la acción de evento
	}, function(accion: string) ... end, function() ... end)   -- alElegir(accion), alCerrar()
	Menu.cerrar()
]]
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("AnimalesMenuV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any
local K = require(KitV4:WaitForChild("Kit3")) :: any

local Menu = {}
local actual: any = nil
local vivo = 0

local function mmss(s: number): string
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", s // 60, s % 60)
end

function Menu.cerrar()
	vivo += 1
	if actual then P.cerrar(actual); actual = nil end
end

function Menu.abrir(gui: ScreenGui, d: any, alElegir: (string) -> (), alCerrar: (() -> ())?)
	Menu.cerrar()
	local sec = C[d.especie]
	if not sec then warn("[AnimalesMenuV4] especie sin menú:", d.especie); return end
	local h = P.abrir(gui, C, sec, { blur = false, nombre = "AnimalMenuV4" })
	actual = h
	-- anclar a la derecha
	h.marco.AnchorPoint = Vector2.new(1, 0.5)
	h.marco.Position = UDim2.new(1, 0, 0.5, 0)
	P.texto(h, "Nombre", d.nombre or "")
	P.texto(h, "Especie", d.especie)
	local info = C.Datos.Animales[d.especie]
	local todas = table.clone(info.acciones)
	table.insert(todas, info.principal)
	local yo = vivo
	for _, a in todas do
		local id = "Accion_" .. a
		-- (Mixing Line) d.ocultas: lo que este animal no tiene de verdad
		if (a == "Evento" and not d.evento) or (d.ocultas or {})[a] then
			for _, k in { id, "Arte_" .. a, "Texto_" .. a } do P.visible(h, k, false) end
			continue
		end
		local disco = h.mapa[id]
		local tam = a == info.principal and "Principal" or "Disco"
		-- quita estados dibujados en el mockup y pone los reales con las plantillas (mismas piezas y números)
		for _, k in { "Hecho_", "Espera_", "Tiempo_" } do P.visible(h, k .. a, false) end
		if (d.hechas or {})[a] and disco then K.construir(disco, C["Plantilla_Hecho_" .. tam]) end
		local espera = (d.esperas or {})[a]
		local arte = h.mapa["Arte_" .. a]
		if espera and disco then
			local m = K.construir(disco, C["Plantilla_Espera_" .. tam])
			if arte then arte.ImageColor3 = Color3.fromRGB(115, 115, 115) end
			task.spawn(function()
				local fin = os.clock() + espera
				while vivo == yo and os.clock() < fin do
					local t = m["Tiempo"]
					if t then t.Text = mmss(fin - os.clock()) end
					task.wait(0.25)
				end
				if vivo ~= yo then return end
				for _, o in { m["Espera"], m["Tiempo"] } do if o then o:Destroy() end end
				if arte then arte.ImageColor3 = Color3.new(1, 1, 1) end
				espera = nil
			end)
		end
		P.alPulsar(h, id, function()
			if espera then return end
			alElegir(a)
		end)
	end
	-- (Mixing Line) los rótulos sueltos del evento ("FAROLILLO" / "Evento"):
	-- fuera si no hay evento; si lo hay, con su nombre de verdad
	for _, o in h.marco:GetDescendants() do
		if o:IsA("TextLabel") and (o.Text == "FAROLILLO" or o.Text == "Evento") then
			if not d.evento then
				o.Visible = false
			elseif o.Text == "FAROLILLO" and d.eventoTexto then
				o.Text = string.upper(d.eventoTexto)
			end
		end
	end
	P.alPulsar(h, "Cerrar", function()
		Menu.cerrar()
		if alCerrar then alCerrar() end
	end)
end

return Menu
