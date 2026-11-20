--[[
	TamborFrases (ModuleScript) · frases del Golem Metrónomo.
	Cada frase es una lista de pasos de corchea (medio golpe = 0.3 s a 100 bpm): "P" = PUM, "T" = TAC, "." = silencio.
	La frase se toca en 4 golpes (8 corcheas) y el jugador la repite en los 4 golpes siguientes (eco).
	F.frase(n, rng) -> { pasos = {...}, golpes = { {t = golpe_relativo, golpe = "PUM"|"TAC"} } }
]]
local F = {}
F.PASOS = 8           -- corcheas por frase
F.CORCHEA = 0.5       -- en golpes

-- Niveles por frase (1..12). Las primeras sólo negras; luego corcheas y síncopas.
F.NIVELES = {
	{ "P...P...", "P...T...", "T...P...", "P.P.P..." },
	{ "P.T.P...", "P.P.T...", "T.T.P...", "P...T.T." },
	{ "P.T.P.T.", "P.P.T.T.", "T.P.T.P.", "P.T.T.P." },
	{ "PP..T...", "P.TT....", "P...PT..", "T.PP...." },
	{ "PP.TP...", "P.TTP...", "PT.PT...", "P..TP.T." },
	{ "PPT.P.T.", "P.TPT...", "TTP.P...", "PT..PTP." },
	{ "PTPTP...", "PPTTP...", "P.TPTP..", "PT.TPT.." },
	{ "PPTPT.T.", "PTTPP.T.", "P.PTTPT.", "TPPT.PT." },
}
F.NIVEL_DE_FRASE = { 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 7, 8 }
F.TOTAL = #F.NIVEL_DE_FRASE

function F.parsear(s: string)
	local pasos, golpes = {}, {}
	for i = 1, #s do
		local c = s:sub(i, i)
		table.insert(pasos, c)
		if c == "P" or c == "T" then
			table.insert(golpes, { t = (i - 1) * F.CORCHEA, golpe = if c == "P" then "PUM" else "TAC" })
		end
	end
	return { texto = s, pasos = pasos, golpes = golpes }
end

function F.frase(n: number, rng: Random?)
	local nivel = F.NIVELES[F.NIVEL_DE_FRASE[math.clamp(n, 1, F.TOTAL)]]
	local r = rng or Random.new()
	return F.parsear(nivel[r:NextInteger(1, #nivel)])
end

-- Para la UI de cuentas (8 casillas): "pum" | "tac" | "silencio"
function F.cuentas(fr: any): { string }
	local out = {}
	for _, c in fr.pasos do
		table.insert(out, if c == "P" then "pum" elseif c == "T" then "tac" else "silencio")
	end
	return out
end

return F
