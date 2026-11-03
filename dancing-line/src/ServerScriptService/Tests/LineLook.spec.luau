--[[
	LineLook: lo que se ve encima y detras de la linea (estela, adorno,
	avatar). Es todo visual y del cliente, asi que aqui no se mira si se ve
	bonito: se mira que CADA diseño se arme y se mueva sin romperse, en el
	juego y en la vista previa de la tienda (que lo imita con piezas).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))
local LineLook = require(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("LineLook"))

-- Fuera de Roblox (Lune) no todo existe: mover y escalar modelos.
local function canMoveModels()
	local ok = pcall(function()
		local m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Parent = m
		m.WorldPivot = CFrame.new()
		m:PivotTo(CFrame.new(1, 2, 3))
		m:ScaleTo(0.5)
	end)
	return ok
end

local function each(kind)
	local out = {}
	for _, skin in ipairs(Skins.LIST) do
		if Skins.kindOf(skin) == kind then
			table.insert(out, skin)
		end
	end
	return out
end

return function(t)
	t.test("cada adorno tiene con que armarse", function()
		for _, skin in ipairs(each("head")) do
			if skin.deco then
				t.ok(LineLook.DECOS[skin.deco], skin.id)
			end
		end
	end)

	t.test("cada estela, adorno y el avatar se arman y se mueven (juego y vista previa)", function()
		t.ok(canMoveModels(), "hace falta poder mover y escalar modelos (en Lune, ver tools/test)")
		local holder = Instance.new("Folder")
		for _, viewport in ipairs({ false, true }) do
			for _, trail in ipairs(each("trail")) do
				for _, head in ipairs(each("head")) do
					local look = LineLook.new(holder, {
						line = Skins.byId(head.id == "cubo" and "avatar" or "neon"), trail = trail, head = head,
						viewport = viewport, scale = viewport and 0.43 or 1,
					})
					for k = 1, 3 do
						look:update(Vector3.new(k, 1.4, 0), Vector3.new(1, 0, 0), k == 2)
					end
					look:destroy()
				end
			end
		end
		t.eq(#holder:GetChildren(), 0, "destroy no deja nada")
	end)

	-- Los personajes 3D (LineSkins, 03/11/2026) en la punta: en el juego y
	-- en la vista previa; pintan los tramos, estallan y vuelven.
	t.test("personaje grande: huella del ancho de la linea; los quietos no giran", function()
		local holder = Instance.new("Folder")
		local look = LineLook.new(holder, { figure = Skins.byId("galaxia_espiral"), scale = 1, figureScale = 1.75 })
		t.ok(look.footprint ~= nil, "lleva huella")
		t.ok(math.abs(look.figureWidth - 2.8 * 1.75) < 1e-6, "se dibuja 1.75 veces la linea")
		look:update(Vector3.new(0, 1.4, 0), Vector3.new(1, 0, 0), false)
		local first = look.lastCF.LookVector
		look:update(Vector3.new(0, 1.4, 1), Vector3.new(0, 0, 1), false)
		t.ok((look.lastCF.LookVector - first).Magnitude < 1e-4, "la galaxia no gira al girar la linea")
		look:destroy()
		local bear = LineLook.new(holder, { figure = Skins.byId("oso_explorador"), scale = 1, figureScale = 1.75 })
		bear:update(Vector3.new(0, 1.4, 0), Vector3.new(1, 0, 0), false)
		local a = bear.lastCF.LookVector
		bear:update(Vector3.new(0, 1.4, 1), Vector3.new(0, 0, 1), false)
		t.ok((bear.lastCF.LookVector - a).Magnitude > 0.5, "el osito si gira")
		bear:destroy()
		t.eq(#holder:GetChildren(), 0)
	end)

	t.test("un personaje 3D ES la linea: esconde los tramos, estalla y vuelve", function()
		local holder = Instance.new("Folder")
		for _, viewport in ipairs({ false, true }) do
			for _, id in ipairs({ "morita", "dragon_bebe", "teseracto" }) do
				local look = LineLook.new(holder, {
					line = Skins.byId("neon"), trail = Skins.byId("fuego"), head = Skins.byId("alas"),
					figure = Skins.byId(id), viewport = viewport, scale = viewport and 0.43 or 1,
				})
				t.ok(look.figure ~= nil, id .. ": se arma el personaje")
				t.ok(look.deco == nil and look.holder == nil, id .. ": sin adorno ni estela encima")
				for k = 1, 4 do
					look:update(Vector3.new(k, 1.4, 0), Vector3.new(1, 0, 0), k == 3)
				end
				local seg = Instance.new("Part")
				look:styleSegment(seg)
				t.eq(seg.Transparency, 1, id .. ": el personaje ES la linea, los tramos no se ven")
				look:die()
				look:revive()
				look:update(Vector3.new(5, 1.4, 0), Vector3.new(0, 0, 1), false)
				look:destroy()
				seg:Destroy()
			end
		end
		t.eq(#holder:GetChildren(), 0, "destroy no deja nada")
	end)
end
