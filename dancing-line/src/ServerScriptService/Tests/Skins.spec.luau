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
		local w = Skins.wallet({ notas = 1000 })
		local after, why = Skins.buy(w, "neon", stats)
		t.ok(after, why)
		t.eq(after.notas, 200)
		t.ok(after.skins.neon)
		t.eq(w.notas, 1000, "no toca la cartera que recibe")
		t.eq(select(2, Skins.buy(after, "neon", stats)), "ya es tuya")
		t.eq(select(2, Skins.buy(after, "arcoiris", stats)), "te faltan notas")
		t.eq(select(2, Skins.buy(after, "avatar", stats)), "pronto")
		t.eq(select(2, Skins.buy(after, "clasica", stats)), "ya es tuya")
		t.eq(Skins.buy(after, "no-existe", stats), nil)
	end)

	t.test("logros: la Lava se reclama al completar la Cueva, gratis", function()
		local levels = { cueva = { "a", "b" }, bosque = {} }
		local stats = Skins.stats({ a = { done = true, crowns = 2 }, b = { done = false, crowns = 1 } }, levels)
		t.eq(stats.crowns, 3)
		t.no(stats.worlds.cueva)
		t.no(stats.worlds.bosque, "un mundo sin niveles no cuenta como completado")
		local w = Skins.wallet({ notas = 5 })
		t.no(Skins.owns(w, Skins.byId("lava"), stats))
		t.eq(Skins.buy(w, "lava", stats), nil)
		stats = Skins.stats({ a = { done = true }, b = true }, levels)
		t.ok(Skins.owns(w, Skins.byId("lava"), stats))
		local after = Skins.buy(w, "lava", stats)
		t.ok(after and after.skins.lava)
		t.eq(after.notas, 5)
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
		t.near(part.Transparency, 0.25)
		Skins.apply(part, Skins.byId("neon"), theme, 1)
		t.eq(part.Material, Enum.Material.Neon)
		t.eq(part.Transparency, 0)
	end)

	t.test("cada linea tiene pestana valida y una forma de conseguirse", function()
		local tabs = {}
		for _, tab in ipairs(Skins.TABS) do
			tabs[tab.id] = true
		end
		for _, skin in ipairs(Skins.LIST) do
			t.ok(tabs[skin.tab], skin.id)
			t.ok(skin.id == Skins.DEFAULT or skin.price or skin.unlock or skin.robux, skin.id)
		end
	end)
end
