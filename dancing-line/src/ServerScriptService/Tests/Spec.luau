--[[
	Spec
	Una libreria de pruebas minima, sin dependencias, que corre igual en
	Studio (RunTests) y fuera de Studio (tools/test.luau, con Lune).

	Un archivo de pruebas es un ModuleScript cuyo nombre termina en ".spec"
	y que devuelve una funcion. La funcion recibe `t`:

	    return function(t)
	        t.test("la linea sigue la ruta", function()
	            t.eq(1 + 1, 2)
	            t.near(0.1 + 0.2, 0.3)
	        end)
	    end

	Comprobaciones: eq, near (numeros o Vector3), ok, no, fails.
]]

local Spec = {}

local EPSILON = 1e-4

local function describe(v)
	if typeof(v) == "string" then
		return string.format("%q", v)
	end
	return tostring(v)
end

local function fail(message, level)
	error(message, (level or 1) + 2)
end

local function context(results, file)
	local t = {}

	function t.test(name, fn)
		results.total += 1
		local ok, err = pcall(fn)
		if ok then
			results.passed += 1
		else
			results.failed += 1
			table.insert(results.failures, string.format("%s > %s\n      %s", file, name, tostring(err)))
		end
	end

	function t.eq(actual, expected, message)
		if actual ~= expected then
			fail(string.format("%sse esperaba %s y salio %s", message and (message .. ": ") or "", describe(expected), describe(actual)))
		end
	end

	-- Numeros o Vector3, con tolerancia.
	function t.near(actual, expected, tolerance, message)
		tolerance = tolerance or EPSILON
		local distance
		if typeof(actual) == "Vector3" and typeof(expected) == "Vector3" then
			distance = (actual - expected).Magnitude
		elseif typeof(actual) == "number" and typeof(expected) == "number" then
			distance = math.abs(actual - expected)
		else
			fail(string.format("%sno se pueden comparar %s y %s", message and (message .. ": ") or "", typeof(actual), typeof(expected)))
		end
		if distance > tolerance then
			fail(string.format("%sse esperaba %s y salio %s (diferencia %.5f)", message and (message .. ": ") or "", describe(expected), describe(actual), distance))
		end
	end

	function t.ok(value, message)
		if not value then
			fail(message or "se esperaba algo verdadero y salio " .. describe(value))
		end
	end

	function t.no(value, message)
		if value then
			fail(message or "se esperaba falso/nil y salio " .. describe(value))
		end
	end

	-- La funcion tiene que fallar (y, si se da, con ese texto dentro).
	function t.fails(fn, contains)
		local ok, err = pcall(fn)
		if ok then
			fail("se esperaba un error y no hubo")
		end
		if contains and not string.find(tostring(err), contains, 1, true) then
			fail(string.format("el error no menciona %q: %s", contains, tostring(err)))
		end
	end

	return t
end

--[[
	Corre todos los *.spec de una carpeta (en orden alfabetico). requireFn
	es `require` en Studio y el require propio del ejecutor de Lune.
]]
-- `pausa` (opcional): se llama entre archivo y archivo. En Studio es
-- task.wait (18/11/2026: con tantas pruebas, todas de un tirón pasaban del
-- tiempo máximo de un script y Studio las cortaba).
function Spec.runAll(folder, requireFn, pausa)
	local results = { total = 0, passed = 0, failed = 0, failures = {}, files = 0 }
	local modules = {}
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("ModuleScript") and string.sub(child.Name, -5) == ".spec" then
			table.insert(modules, child)
		end
	end
	table.sort(modules, function(a, b) return a.Name < b.Name end)

	for _, module in ipairs(modules) do
		if pausa then
			pausa()
		end
		local file = string.sub(module.Name, 1, -6)
		results.files += 1
		local ok, err = pcall(function()
			requireFn(module)(context(results, file))
		end)
		if not ok then
			-- El archivo entero no cargo: cuenta como una prueba fallida.
			results.total += 1
			results.failed += 1
			table.insert(results.failures, string.format("%s (no cargo)\n      %s", file, tostring(err)))
		end
	end
	return results
end

function Spec.report(results)
	local lines = {}
	if results.failed == 0 then
		table.insert(lines, string.format("[Pruebas] %d/%d bien, en %d archivos.", results.passed, results.total, results.files))
	else
		table.insert(lines, string.format("[Pruebas] %d FALLAN de %d:", results.failed, results.total))
		for _, failure in ipairs(results.failures) do
			table.insert(lines, "  x " .. failure)
		end
	end
	return table.concat(lines, "\n")
end

return Spec
