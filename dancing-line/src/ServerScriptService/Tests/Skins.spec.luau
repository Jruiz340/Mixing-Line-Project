-- Skins: las lineas, la cartera de notas, comprar y los logros.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))

return function(t)
	t.test("wallet: limpia lo guardado y empieza con la Clasica", function()
		local w = Skins.wallet(nil)
		t.eq(w.notas, 0)
		t.eq(w.equipped, Skins.DEFAULT)
		w = Skins.wallet({ notas = 12.7, skins = { neon = true, inventada = true, oro = "si" }, equipped = "nada" })
		t.eq(w.notas, 12)
		t.ok(w.skins.neon)
		t.no(w.skins.inventada)
		t.no(w.skins.oro)
		t.eq(w.equipped, Skins.DEFAULT)
		t.eq(Skins.wallet({ notas = 0 / 0 }).notas, 0)
	end)

	t.test("buy: cobra, no deja comprar dos veces ni sin notas", function()
		local stats = { crowns = 0, worlds = {} }
		local w = Skins.wallet({ notas = 400 })
		local after, why = Skins.buy(w, "neon", stats)
		t.ok(after, why)
		t.eq(after.notas, 400 - Skins.byId("neon").price)
		t.ok(after.skins.neon)
		t.eq(w.notas, 400, "no toca la cartera que recibe")
		t.eq(select(2, Skins.buy(after, "neon", stats)), "ya es tuya")
		t.eq(select(2, Skins.buy(after, "arcoiris", stats)), "te faltan notas")
		t.eq(select(2, Skins.buy(after, "avatar", stats)), "es de Robux", "el avatar no se compra con notas")
		t.eq(select(2, Skins.buy(after, "clasica", stats)), "ya es tuya")
		t.eq(Skins.buy(after, "no-existe", stats), nil)
	end)

	t.test("catálogo 03/11: líneas baratas, por familia; lo retirado se cambia", function()
		for _, skin in ipairs(Skins.LIST) do
			if Skins.kindOf(skin) == "line" and skin.tab == "lineas" and not skin.retired then
				t.ok(table.find(Skins.LINE_FAMILIES, skin.family), skin.id .. ": tiene familia")
				t.ok(skin.price == nil or skin.price <= 700, skin.id .. ": es barata")
				t.ok(skin.material ~= "ForceField", skin.id .. ": sin campo de fuerza (no se veía)")
			end
			if Skins.kindOf(skin) == "head" and not skin.retired and skin.deco then
				t.ok(skin.price == nil or skin.price <= 700, skin.id .. ": adorno barato")
			end
		end
		-- Degradado: pasa de un color a otro poco a poco y vuelve.
		local sunset = Skins.byId("atardecer")
		t.eq(Skins.lineColor(sunset, nil, 1), sunset.gradient[1])
		t.eq(Skins.lineColor(sunset, nil, 1 + sunset.period), sunset.gradient[#sunset.gradient])
		t.eq(Skins.lineColor(sunset, nil, 1 + 2 * sunset.period), sunset.gradient[1])
		-- Quien tenía lo retirado recibe su reemplazo, y si lo llevaba puesto
		-- lleva el reemplazo.
		local w = Skins.wallet({ skins = { toxica = true, gorro = true, confeti = true }, equipped = "toxica", head = "gorro", trail = "confeti" })
		t.ok(w.skins.pixel and w.skins.copa and w.skins.vinilo)
		t.eq(w.equipped, "pixel")
		t.eq(w.head, "copa")
		t.eq(w.trail, "sinestela")
		t.eq(select(2, Skins.buy(Skins.wallet({ notas = 9999 }), "humo", {})), "ya no se vende")
	end)

	t.test("logros: la Lava se reclama con su logro, gratis", function()
		local levels = { cueva = { "a", "b" }, bosque = {} }
		local stats = Skins.stats({ a = { done = true, crowns = 2 }, b = { done = false, crowns = 1 } }, levels)
		t.eq(stats.crowns, 3)
		t.no(stats.worlds.cueva)
		t.no(stats.worlds.bosque, "un mundo sin niveles no cuenta como completado")
		local w = Skins.wallet({ notas = 5 })
		t.no(Skins.owns(w, Skins.byId("lava"), stats))
		t.eq(Skins.buy(w, "lava", stats), nil)
		stats = Skins.stats({ _achievements = { ["ritmo-puro"] = true } }, levels)
		t.ok(Skins.owns(w, Skins.byId("lava"), stats))
		local after = Skins.buy(w, "lava", stats)
		t.ok(after and after.skins.lava)
		t.eq(after.notas, 5)
	end)

	t.test("el dueño lo tiene todo para probar, sin tocar su cartera", function()
		local owner = next(require(Modules:WaitForChild("Config")).editors)
		local w = Skins.wallet({ notas = 0 })
		local stats = { crowns = 0, worlds = {}, achievements = {} }
		for _, skin in ipairs(Skins.LIST) do
			t.ok(Skins.owns(w, skin, stats, owner), skin.id)
		end
		t.no(Skins.owns(w, Skins.byId("avatar"), stats, 1), "otra cuenta, no")
		t.no(Skins.owns(w, Skins.byId("neon"), stats), "y sin cuenta, tampoco")
		t.eq(next(w.skins), nil, "nada se apunta en la cartera")
	end)

	t.test("rareza: sale del precio, y logro y Robux tienen la suya", function()
		t.eq(Skins.rarity(Skins.byId("clasica")), "gratis")
		t.eq(Skins.rarity(Skins.byId("menta")), "comun")
		t.eq(Skins.rarity(Skins.byId("arcoiris")), "legendaria")
		t.eq(Skins.rarity(Skins.byId("halo")), "especial")
		t.eq(Skins.rarity(Skins.byId("avatar")), "premium")
		for _, skin in ipairs(Skins.LIST) do
			t.ok(Skins.RARITY[Skins.rarity(skin)], skin.id)
		end
	end)

	t.test("reward: completar paga mas que morir, y suman diamantes y coronas", function()
		t.eq(Skins.reward(true, 1, 0, 0), 20)
		t.eq(Skins.reward(true, 1, 10, 3), 20 + 30 + 18)
		t.eq(Skins.reward(false, 0.01, 0, 0), 0, "morir enseguida no da nada")
		t.eq(Skins.reward(false, 0.5, 2, 1), 6 + 4 + 4)
		t.ok(Skins.reward(true, 1, 0, 0) > Skins.reward(false, 0.99, 0, 0))
	end)

	t.test("como se ve: Clasica = color del mundo, Arcoiris cambia por tramo", function()
		local theme = { trail = Color3.fromRGB(1, 2, 3) }
		t.eq(Skins.lineColor(Skins.byId("clasica"), theme, 1), theme.trail)
		t.eq(Skins.lineColor(Skins.byId("neon"), theme, 1), Skins.byId("neon").color)
		local rainbow = Skins.byId("arcoiris")
		t.ok(Skins.lineColor(rainbow, theme, 1) ~= Skins.lineColor(rainbow, theme, 2))
		local part = Instance.new("Part")
		Skins.apply(part, Skins.byId("cristal"), theme, 1)
		t.eq(part.Material, Enum.Material.Glass)
		t.near(part.Transparency, Skins.byId("cristal").transparency)
		t.near(part.Reflectance, Skins.byId("cristal").reflectance)
		Skins.apply(part, Skins.byId("neon"), theme, 1)
		-- (12/11/2026) sin neón: las líneas "neón" ya no brillan (el dueño)
		t.eq(part.Material, Enum.Material.SmoothPlastic)
		t.eq(part.Transparency, 0)
	end)

	t.test("cada linea tiene pestana valida y una forma de conseguirse", function()
		local tabs = {}
		for _, tab in ipairs(Skins.TABS) do
			tabs[tab.id] = true
		end
		for _, skin in ipairs(Skins.LIST) do
			t.ok(tabs[skin.tab], skin.id)
			local slot = Skins.SLOTS[Skins.kindOf(skin)]
			t.ok(slot, skin.id .. ": parte valida")
			t.ok(skin.id == slot.default or skin.price or skin.unlock or skin.robux, skin.id)
		end
	end)

	t.test("partes: linea, estela y cabeza se llevan a la vez; las gratis son de todos", function()
		local w = Skins.wallet({ equipped = "neon", trail = "fuego", head = "neon" })
		t.eq(w.equipped, "neon")
		t.eq(w.trail, "sinestela", "las estelas se quitaron: lo puesto vuelve a nada")
		t.eq(w.head, Skins.SLOTS.head.default, "una linea no va en la cabeza")
		-- Tu avatar es un diseño de LINEA: la reemplaza, no va encima.
		t.eq(Skins.kindOf(Skins.byId("avatar")), "line")
		t.eq(Skins.wallet({ equipped = "avatar" }).equipped, "avatar")
		local part = Instance.new("Part")
		Skins.apply(part, Skins.byId("avatar"), nil, 1)
		t.eq(part.Transparency, 1, "con el avatar la linea no se ve")
		local stats = { crowns = 0, worlds = {}, achievements = {} }
		t.ok(Skins.owns(w, Skins.byId("sinestela"), stats))
		t.no(Skins.owns(w, Skins.byId("confeti"), stats))
		stats.achievements.perfecto = true
		t.ok(Skins.owns(w, Skins.byId("confeti"), stats), "se gana con su logro")
		t.eq(Skins.lineColor(Skins.byId("caramelo"), nil, 1), Skins.byId("caramelo").palette[1])
		t.eq(Skins.lineColor(Skins.byId("caramelo"), nil, 2), Skins.byId("caramelo").palette[2])
		for _, skin in ipairs(Skins.LIST) do
			if skin.fx then
				t.ok(Skins.FX[skin.fx], skin.id .. " tiene estela")
				t.ok(Skins.TEXTURES[Skins.FX[skin.fx].texture], skin.id .. " tiene textura")
			end
			if Skins.kindOf(skin) == "trail" then
				t.ok(skin.retired, skin.id .. ": las estelas están retiradas")
			end
			if skin.replacedBy then
				local new = Skins.byId(skin.replacedBy)
				t.ok(new and not new.retired, skin.id .. ": su reemplazo existe y se ve")
			end
			if skin.material then
				t.ok(Enum.Material[skin.material], skin.id .. ": material")
			end
		end
	end)
end
