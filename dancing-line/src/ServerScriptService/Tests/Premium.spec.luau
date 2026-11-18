-- Premium y Titles: lo que se paga con Robux y los titulos.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Premium = require(Modules:WaitForChild("Premium"))
local Titles = require(Modules:WaitForChild("Titles"))
local Skins = require(Modules:WaitForChild("Skins"))

return function(t)
	t.test("premium: un registro roto se limpia", function()
		local rec = Premium.record({ boosts = { notas2 = "x", luck = 50 }, passes = { vip = true, nada = true }, receipts = { "a", 3 } })
		t.no(rec.boosts.notas2)
		t.eq(rec.boosts.luck, 50)
		t.ok(rec.passes.vip)
		t.no(rec.passes.nada)
		t.eq(#rec.receipts, 1)
	end)

	t.test("premium: los potenciadores se suman", function()
		local rec = Premium.record(nil)
		Premium.addBoost(rec, "notas2", 1800, 1000)
		t.eq(Premium.remaining(rec, "notas2", 1000), 1800)
		Premium.addBoost(rec, "notas2", 1800, 1500)
		t.eq(Premium.remaining(rec, "notas2", 1500), 3100)
		t.eq(Premium.remaining(rec, "notas2", 99999), 0)
		-- Uno vencido empieza desde ahora.
		Premium.addBoost(rec, "luck", 60, 10)
		Premium.addBoost(rec, "luck", 60, 500)
		t.eq(Premium.remaining(rec, "luck", 500), 60)
	end)

	t.test("premium: VIP y x2 multiplican las notas", function()
		local rec = Premium.record(nil)
		t.eq(Premium.notasMultiplier(rec, 0), 1)
		rec.passes.vip = true
		t.eq(Premium.notasMultiplier(rec, 0), 1.5)
		Premium.addBoost(rec, "notas2", 100, 0)
		t.eq(Premium.notasMultiplier(rec, 50), 3)
		t.eq(Premium.boosted(rec, 21, 50), 63)
		t.eq(Premium.boosted(rec, 21, 500), 32)
		t.eq(Premium.luck(rec, 0), 1)
	end)

	t.test("premium: dar un producto, y nunca dos veces la misma compra", function()
		local rec = Premium.record(nil)
		t.eq(Premium.grant(rec, "notas1500", "compra1", 0), 1500)
		t.no(Premium.grant(rec, "notas1500", "compra1", 0), "repetida")
		t.eq(Premium.grant(rec, "luck", "compra2", 0), 0)
		t.eq(Premium.luck(rec, 10), Premium.BOOST_LUCK)
		t.no(Premium.grant(rec, "nada", "compra3", 0))
		for i = 1, Premium.RECEIPTS + 10 do
			Premium.grant(rec, "notas500", "c" .. i, 0)
		end
		t.eq(#rec.receipts, Premium.RECEIPTS)
	end)

	t.test("premium: un numero 0 no es ningun pase ni producto", function()
		t.no(Premium.passById(0))
		t.no(Premium.productById(0))
		t.no(Premium.passById("x"))
	end)

	t.test("premium: los disenos de cada pase existen y dicen su pase", function()
		for _, pass in ipairs(Premium.PASSES) do
			for _, id in ipairs(pass.skins or {}) do
				local skin = Skins.byId(id)
				t.ok(skin and skin.robux, id)
				t.eq(skin.pass or "avatar", pass.key, id)
			end
			if pass.title then
				t.ok(Titles.byId(pass.title), pass.title)
			end
		end
	end)

	t.test("premium: el pececito no se vende, solo se pesca", function()
		local wallet = Skins.wallet({ notas = 99999 })
		local after, why = Skins.buy(wallet, "pez", nil)
		t.no(after)
		t.ok(why)
		t.no(Skins.owns(wallet, Skins.byId("pez"), nil, 1))
		wallet.skins.pez = true
		t.ok(Skins.owns(wallet, Skins.byId("pez"), nil, 1))
		t.eq(Skins.rarity(Skins.byId("pez")), "lago")
	end)

	t.test("titulos: cada uno tiene color y dice como se consigue", function()
		for _, title in ipairs(Titles.LIST) do
			t.ok(title.color or title.gradient, title.id)
			t.ok(Titles.howText(title) ~= "", title.id)
		end
	end)

	t.test("titulos: de quien es cada uno", function()
		local rec = Titles.record(nil)
		local function owns(id, ctx)
			return Titles.owns(rec, Titles.byId(id), ctx)
		end
		t.ok(owns("novato"))
		t.no(owns("bailarin"))
		t.no(owns("vip"))
		t.ok(owns("vip", { passes = { vip = true } }))
		t.no(owns("escalador", { parkour = 9 }))
		t.ok(owns("escalador", { parkour = 10 }))
		t.ok(owns("reylago", { fishCount = 50 }))
		t.ok(owns("perfeccionista", { achievements = { perfecto = true } }))
		t.ok(owns("leyenda", { tester = true }))
	end)

	t.test("titulos: comprar con notas", function()
		local rec = Titles.record(nil)
		local nope, why = Titles.buy(rec, 100, "bailarin")
		t.no(nope)
		t.eq(why, "te faltan notas")
		local after, left = Titles.buy(rec, 1000, "bailarin")
		t.ok(after.owned.bailarin)
		t.eq(left, 600)
		t.no(rec.owned.bailarin, "no toca el que recibe")
		t.no(Titles.buy(after, 1000, "bailarin"), "ya es tuyo")
		t.no(Titles.buy(rec, 1e6, "vip"), "los de pase no se compran con notas")
	end)

	t.test("titulos: un registro roto se limpia", function()
		local rec = Titles.record({ owned = { bailarin = true, inventado = true }, equipped = "inventado" })
		t.ok(rec.owned.bailarin)
		t.no(rec.owned.inventado)
		t.no(rec.equipped)
	end)
	t.test("premium: el Pack da +15 % de notas y suerte x1,5 para siempre (se suma al VIP)", function()
		local rec = Premium.record(nil)
		rec.passes.pack = true
		t.near(Premium.notasMultiplier(rec, 0), 1.15, 1e-9, "pack")
		t.near(Premium.luck(rec, 0), 1.5, 1e-9, "suerte")
		rec.passes.vip = true
		t.near(Premium.notasMultiplier(rec, 0), 1.5 * 1.15, 1e-9, "pack + vip")
		Premium.addBoost(rec, "luck", 100, 0)
		t.near(Premium.luck(rec, 10), Premium.BOOST_LUCK * 1.5, 1e-9, "suerte con poción")
	end)

end
