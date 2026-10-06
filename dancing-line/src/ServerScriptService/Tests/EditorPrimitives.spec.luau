-- Los primitivos del editor (Editor/Catalog, 10/10/2026): que cada forma
-- quede bien armada y apoyada, aunque no se pueda mirar en Studio.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Catalog = require(Editor:WaitForChild("Catalog"))

-- Las 8 esquinas de una parte, en el mundo.
local function corners(part)
	local cf, s = part.CFrame, part.Size / 2
	local list = {}
	for _, x in ipairs({ -1, 1 }) do
		for _, y in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				table.insert(list, cf * Vector3.new(x * s.X, y * s.Y, z * s.Z))
			end
		end
	end
	return list
end

local function built(piece)
	local model = Instance.new("Model")
	piece.build(model, Vector3.zero, Random.new(1), {})
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	return parts
end

local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 0.05)
end

return function(t)
	t.test("primitivos: muchos, en sus categorias y sin nombres repetidos", function()
		local seen, total = {}, 0
		for _, category in ipairs(Catalog.CATEGORIES) do
			for _, item in ipairs(category.dynamic and {} or category.items) do
				t.ok(not seen[item.id], "id repetido: " .. tostring(item.id))
				seen[item.id] = true
			end
		end
		for _, category in ipairs(Catalog.PRIMITIVE_CATEGORIES) do
			total += #category.items
		end
		t.ok(total >= 70, "hay muchos primitivos (" .. total .. ")")
		t.eq(Catalog.CATEGORIES[2].id, Catalog.PRIMITIVE_CATEGORIES[1].id, "van justo despues de Basicos")
	end)

	t.test("primitivos simples: apoyados en el suelo, giren como giren", function()
		for _, category in ipairs(Catalog.PRIMITIVE_CATEGORIES) do
			for _, piece in ipairs(category.items) do
				if piece.shape then
					local part = Catalog.newPart(piece.shape)
					part.Size = piece.size
					part.CFrame = CFrame.new(0, Catalog.footprint(piece).Y / 2, 0) * Catalog.pieceRot(piece)
					local low = math.huge
					for _, p in ipairs(corners(part)) do
						low = math.min(low, p.Y)
					end
					t.ok(near(low, 0), piece.id .. " se apoya en el suelo (" .. low .. ")")
					if piece.shape == "Ball" then
						t.ok(piece.size.X == piece.size.Y and piece.size.Y == piece.size.Z, piece.id .. ": las esferas de Roblox son redondas")
					end
				end
			end
		end
	end)

	t.test("primitivos compuestos: no se hunden ni se salen de su caja", function()
		for _, category in ipairs(Catalog.PRIMITIVE_CATEGORIES) do
			for _, piece in ipairs(category.items) do
				if piece.build then
					local parts = built(piece)
					t.ok(#parts >= 2 and #parts <= 40, piece.id .. " tiene un numero razonable de partes (" .. #parts .. ")")
					local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
					for _, part in ipairs(parts) do
						for _, p in ipairs(corners(part)) do
							lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
							hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
						end
					end
					t.ok(lo.Y > -0.6, piece.id .. " no se hunde (" .. lo.Y .. ")")
					local box = hi - lo
					t.ok(box.X <= piece.size.X * 1.35 + 1 and box.Y <= piece.size.Y * 1.35 + 1 and box.Z <= piece.size.Z * 1.35 + 1,
						piece.id .. " cabe en su caja: " .. tostring(box))
				end
			end
		end
	end)

	t.test("piramide y tejado: las puntas se juntan en el centro", function()
		local pyramid = Catalog.findItem("pPyramid")
		for _, part in ipairs(built(pyramid)) do
			-- La punta de la cuña de esquina esta en (+X, arriba, -Z).
			local s = part.Size / 2
			local tip = part.CFrame * Vector3.new(s.X, s.Y, -s.Z)
			t.ok(near(tip.X, 0) and near(tip.Z, 0) and near(tip.Y, pyramid.size.Y), "la punta va al centro: " .. tostring(tip))
		end
		local roof = Catalog.findItem("pRoof")
		for _, part in ipairs(built(roof)) do
			-- La cuña es alta por detras (+Z): ahi esta la cumbrera.
			local s = part.Size / 2
			local ridge = part.CFrame * Vector3.new(0, s.Y, s.Z)
			t.ok(near(ridge.Z, 0) and near(ridge.Y, roof.size.Y), "la cumbrera va en medio: " .. tostring(ridge))
		end
	end)

	t.test("prismas: las esquinas de cada rectangulo caen en el poligono", function()
		local hex = Catalog.findItem("pHex")
		for _, part in ipairs(built(hex)) do
			for _, p in ipairs(corners(part)) do
				t.ok(near(Vector3.new(p.X, 0, p.Z).Magnitude, 4), "hexagono de lado 4: radio 4")
			end
		end
		local oct = Catalog.findItem("pOct")
		local radius = 3 / math.cos(math.rad(22.5))
		for _, part in ipairs(built(oct)) do
			for _, p in ipairs(corners(part)) do
				t.ok(near(Vector3.new(p.X, 0, p.Z).Magnitude, radius), "octogono de ancho 6")
			end
		end
	end)

	t.test("cubo de punta: la diagonal queda de pie", function()
		local tip = Catalog.findItem("pCubeTip")
		local up = (Catalog.pieceRot(tip) * Vector3.new(1, 1, 1)).Unit
		t.ok(near(up.X, 0, 0.01) and near(up.Z, 0, 0.01), "la diagonal es vertical: " .. tostring(up))
	end)
end
