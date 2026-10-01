-- ShareCode: los codigos para compartir niveles.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local ShareCode = require(Modules:WaitForChild("ShareCode"))

return function(t)
	t.test("make: 6 letras validas y distintos entre si", function()
		local rng = Random.new(7)
		local seen = {}
		for _ = 1, 50 do
			local code = ShareCode.make(rng)
			t.eq(#code, ShareCode.LENGTH)
			t.eq(ShareCode.normalize(code), code)
			seen[code] = true
		end
		local count = 0
		for _ in pairs(seen) do
			count += 1
		end
		t.ok(count > 45)
	end)

	t.test("normalize: acepta minusculas, espacios y guion; rechaza lo demas", function()
		t.eq(ShareCode.normalize(" abc-def "), "ABCDEF")
		t.eq(ShareCode.normalize("ab c2 3d"), "ABC23D")
		t.eq(ShareCode.normalize("ABCDE"), nil, "corto")
		t.eq(ShareCode.normalize("ABCDEFG"), nil, "largo")
		t.eq(ShareCode.normalize("ABCDE0"), nil, "el 0 no existe")
		t.eq(ShareCode.normalize("ABCDEO"), nil, "la O no existe")
		t.eq(ShareCode.normalize(nil), nil)
		t.eq(ShareCode.pretty("ABCDEF"), "ABC-DEF")
	end)
end
