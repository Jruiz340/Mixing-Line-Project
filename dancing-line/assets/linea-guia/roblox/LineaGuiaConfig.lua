--[[
	LineaGuiaConfig (ModuleScript)  ->  ReplicatedStorage/DancingLine/LineaGuiaConfig          · Mixing Line
	TODOS los números de la línea guía en un sitio. Tamaños en studs, tiempos en segundos.
	Las imágenes están en rbxassetid://0 hasta que se suban los PNG de png/ (ver PLAN_LINEA_GUIA.md).
]]
local C = {}

-- Cómo entra el jugador por defecto (el juego ya guarda settings.guide en el servidor: manda ese valor).
C.activaPorDefecto = true

C.imagenes = {
	-- mundo
	trazo = "rbxassetid://0", -- png/mundo/trazo_guia.png
	trazoDiamantes = "rbxassetid://0", -- png/mundo/trazo_diamantes.png (opcional)
	-- recuadro de partida (por defecto): solo cuatro esquinas finas
	marca = "rbxassetid://0", -- png/mundo/marca_simple_normal.png
	marcaAcierto = "rbxassetid://0", -- png/mundo/marca_simple_acierto.png
	marcaFallo = "rbxassetid://0", -- png/mundo/marca_simple_fallo.png
	-- recuadro detallado (preset "completo", o para el Tutorial si se quiere)
	marcaDetallada = "rbxassetid://0", -- png/mundo/marca_giro_normal.png
	marcaDetalladaAcierto = "rbxassetid://0", -- png/mundo/marca_giro_acierto.png
	marcaDetalladaFallo = "rbxassetid://0", -- png/mundo/marca_giro_fallo.png
	marcaInicio = "rbxassetid://0", -- png/mundo/marca_giro_inicio.png
	etiqueta = "rbxassetid://0", -- png/mundo/etiqueta_toca.png
	etiquetaDedo = "rbxassetid://0", -- png/mundo/etiqueta_toca_dedo.png
	etiquetaTarde = "rbxassetid://0", -- png/mundo/etiqueta_tarde.png
	etiquetaPronto = "rbxassetid://0", -- png/mundo/etiqueta_pronto.png
	-- efectos
	destello = "rbxassetid://0", -- png/efectos/destello.png
	destelloHoja = "rbxassetid://0", -- png/efectos/destello_hoja.png (flipbook 4x4)
	anillo = "rbxassetid://0", -- png/efectos/anillo.png
	chispa = "rbxassetid://0", -- png/efectos/chispa.png
	puntoLuz = "rbxassetid://0", -- png/efectos/punto_luz.png
	fragmento = "rbxassetid://0", -- png/efectos/fragmento.png
	humo = "rbxassetid://0", -- png/efectos/humo_fallo.png
	-- interfaz
	botonSi = "rbxassetid://0", -- png/ui/guia_boton_si.png
	botonSiHover = "rbxassetid://0", -- png/ui/guia_boton_si_hover.png
	botonSiPresionado = "rbxassetid://0", -- png/ui/guia_boton_si_presionado.png
	botonNo = "rbxassetid://0", -- png/ui/guia_boton_no.png
	botonNoHover = "rbxassetid://0", -- png/ui/guia_boton_no_hover.png
	botonNoPresionado = "rbxassetid://0", -- png/ui/guia_boton_no_presionado.png
	insigniaNotas = "rbxassetid://0", -- png/ui/guia_insignia_notas.png
	insigniaAnuncio = "rbxassetid://0", -- png/ui/guia_insignia_anuncio.png
	costeNotas = "rbxassetid://0", -- png/ui/guia_coste_notas.png
	costeAnuncio = "rbxassetid://0", -- png/ui/guia_coste_anuncio.png
	interruptorSi = "rbxassetid://0", -- png/ui/interruptor_si.png
	interruptorNo = "rbxassetid://0", -- png/ui/interruptor_no.png
	icono = "rbxassetid://0", -- png/ui/ic_guia.png
	filaAjustes = "rbxassetid://0", -- png/ui/fila_ajustes.png
	tooltip = "rbxassetid://0", -- png/ui/guia_tooltip.png
}

--[[
	POR DEFECTO = modo "equilibrado": pensado para NO estorbar al jugar (petición de Juan).
	  · trazo fino al ~65 % que se apaga a lo lejos · solo los 3 próximos giros · TOCA solo en el Tutorial
	    (y solo en el giro siguiente) · esquinas simples · acierto corto (0.35 s, 7 chispas, sin destello) · fallo casi invisible.
	Presets: C.aplicar("minimo") (aún más discreto) o C.aplicar("completo") (el look rico de la hoja). Ver al final.
]]
C.modo = "equilibrado"

-- Trazo punteado: una Part plana e invisible por tramo recto, con un Texture en la cara de arriba.
-- (1 instancia por tramo, no una por guion: es lo más barato que hay.)
C.trazo = {
	ancho = 0.7, -- studs (la línea mide 2.8 y lo tapa al pasar)
	periodo = 2.6, -- studs de guion + hueco (StudsPerTile a lo largo)
	sobreSuelo = 0.06,
	color = Color3.fromRGB(255, 255, 255), -- tinte del Texture (blanco = colores del PNG)
	transparencia = 0.35, -- cerca: 65 % opaco
	transparenciaLejos = 0.9, -- lejos: casi invisible
	desvanecerDe = 2, -- s por delante: a partir de aquí empieza a apagarse…
	desvanecerA = 5, -- …y aquí ya está en transparenciaLejos
	intercambiarUV = false, -- si en Studio los guiones salen atravesados, ponlo en true
	ocultarTras = 0.35, -- s después de terminar el tramo, se esconde
}

C.marca = {
	lado = 4.6, -- studs (asoma alrededor de la línea de 2.8)
	sobreSuelo = 0.09,
	transparencia = 0.1,
	visibles = 3, -- solo los N próximos giros tienen recuadro
	aparecer = 0.25, -- s de fundido al aparecer
	detallada = false, -- true = recuadro con borde punteado y relleno (marcaDetallada*)
	mostrarInicio = true, -- recuadro con mariquita en la salida (no se toca: el primer toque arranca)
	ocultarTras = 0.6,
}

C.etiqueta = {
	usar = true,
	siempre = false, -- true = en todos los niveles
	niveles = { Tutorial = true }, -- ids de nivel con TOCA (añadid los primeros niveles aquí)
	soloLaSiguiente = true, -- solo sobre el giro que toca ahora
	estilo = "texto", -- "texto" (TOCA) o "dedo" (icono sin idioma)
	tamano = Vector2.new(3.4, 2.0), -- studs
	altura = 3.3, -- studs por encima del recuadro
	distanciaMax = 140,
}

-- Cuánto se ve por delante (pool: el coste no crece con el nivel).
C.adelante = {
	segundos = 6,
	maxMarcas = 6,
	maxTramos = 16,
}

-- El juez de la guía (solo efectos: el veredicto de verdad sigue siendo Run.judge en el servidor).
C.juez = {
	ventana = 0.2, -- = Config.hitWindow del juego
	perfecto = 0.07,
}

C.acierto = {
	duracion = 0.35,
	escala = 1.35, -- el recuadro crece hasta esto mientras se desvanece
	anilloDe = 3, anilloA = 8, anilloDuracion = 0.35, anilloOpacidad = 0.6,
	destello = false, -- sin destello grande (nada que tape la pantalla)
	destelloTam = 6,
	chispas = 7, motas = 0, fragmentos = 0,
	colorPerfecto = Color3.fromRGB(255, 226, 140),
	colorBien = Color3.fromRGB(232, 190, 120),
	sonido = "",
	volumen = 0.3,
}

C.fallo = {
	duracion = 0.3, -- el recuadro se apaga y se va; nada más
	sacudida = 0,
	humo = 0,
	etiquetas = false,
}

-- Monetización opcional. "gratis" | "notas" (la moneda del juego) | "anuncio". El cobro lo hace el juego
-- (servidor, ver PLAN): aquí solo se pinta la insignia con el precio.
C.coste = {
	tipo = "gratis",
	notas = 150,
}

C.tooltip = {
	vecesMax = 2, -- se enseña las 2 primeras veces que entra al menú
	texto = "La guía marca el camino y dónde tocar. ¡Acierta en el recuadro!",
	duracion = 5,
}

-- Tinte del trazo y de los recuadros por tema (opcional). Clave = nombre del tema (Config.themes).
C.tintes = {
	-- ciudad_neon = Color3.fromRGB(255, 236, 200),
}

-- Presets: se aplican encima de lo de arriba con C.aplicar(nombre) ANTES de crear la guía.
C.presets = {
	-- modo_minimo: solo el trazo cercano y el recuadro del giro siguiente; acierto = un pulso del recuadro.
	minimo = {
		trazo = { ancho = 0.55, transparencia = 0.5, transparenciaLejos = 1, desvanecerDe = 1, desvanecerA = 3 },
		marca = { visibles = 1, lado = 4.2, mostrarInicio = false },
		etiqueta = { usar = false },
		adelante = { segundos = 3.5, maxMarcas = 3, maxTramos = 8 },
		acierto = { duracion = 0.25, escala = 1.2, anilloOpacidad = 0, chispas = 0, motas = 0, fragmentos = 0, destello = false },
		fallo = { duracion = 0.2 },
	},
	-- completo: el look rico de la hoja (para capturas, el Tutorial o quien lo pida).
	completo = {
		trazo = { ancho = 1.0, transparencia = 0.05, transparenciaLejos = 0.4 },
		marca = { visibles = 8, lado = 5.0, detallada = true },
		etiqueta = { siempre = true, soloLaSiguiente = false },
		adelante = { segundos = 7, maxMarcas = 16, maxTramos = 24 },
		acierto = { duracion = 0.38, escala = 1.55, anilloA = 11, anilloDuracion = 0.45, anilloOpacidad = 1, destello = true, destelloTam = 9, chispas = 14, motas = 8, fragmentos = 4 },
		fallo = { duracion = 0.5, sacudida = 0.22, humo = 5, etiquetas = true },
	},
}

function C.aplicar(nombre: string)
	local p = C.presets[nombre]
	if not p then
		return
	end
	for seccion, valores in pairs(p) do
		for k, v in pairs(valores) do
			C[seccion][k] = v
		end
	end
	C.modo = nombre
end

return C
